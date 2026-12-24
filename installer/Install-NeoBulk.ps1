param([Parameter(Mandatory=$true)][string]$GameDirectory, [switch]$ValidateOnly, [switch]$StationaryStorage)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $GameDirectory).Path
$exe = Join-Path $root 'NEOScavenger.exe'
$stream = [IO.File]::OpenRead($exe)
$sha = [Security.Cryptography.SHA256]::Create()
try { $hash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','') }
finally { $sha.Dispose(); $stream.Dispose() }
switch ($hash.ToLowerInvariant()) {
    'f671f359aca817844ded813f4b68a0cafc675d315599628af99af6e556c2715b' { $manifestName = 'nse-edits.json' }
    'fafee594c5426bfa148da657c11bd51abd6eb1be47c1da3657a9e101876a443e' { $manifestName = 'nse-edits-test-747.json' }
    default { throw 'Select a game folder with the NSE 7.4.7 engine changes installed.' }
}
$source = Join-Path $PSScriptRoot 'Mods/NeoBulk'
$dest = Join-Path $root 'Mods/NeoBulk'
if (Test-Path -LiteralPath $dest) { throw 'NeoBulk is already installed. This script is for first installs.' }
$registration = Join-Path $root 'getmods.php'
$rows = Get-Content -LiteralPath $registration
if ($rows[0] -notmatch '^nRows=(\d+)$') { throw 'Unrecognized getmods.php header.' }
$count = [int]$Matches[1]
$entries = @()
for ($i = 0; $i -lt $count; $i++) {
    if ($rows[$i+1] -notmatch "^&strModName${i}=([^&]+)&strModURL${i}=([^&]+)$") { throw 'Unrecognized getmods.php row.' }
    $entries += ,@($Matches[1], $Matches[2])
}
$override = -1
for ($i = 0; $i -lt $entries.Count; $i++) {
    if ($entries[$i][0] -eq 'NeoBulk' -or $entries[$i][1] -eq 'Mods/NeoBulk') { throw 'NeoBulk is already registered.' }
    if ($entries[$i][0] -eq '0' -and $entries[$i][1] -eq 'Mods/NeoScavExtended/NSEoverride') { $override = $i }
}
if ($override -lt 0) { throw 'NSE 7.4.7 override is missing from getmods.php.' }
$registered = @("nRows=$($count+1)")
for ($i = 0; $i -lt $count; $i++) {
    $index = $i
    if ($i -ge $override) { $index++ }
    if ($i -eq $override) { $registered += "&strModName${i}=NeoBulk&strModURL${i}=Mods/NeoBulk" }
    $registered += "&strModName${index}=$($entries[$i][0])&strModURL${index}=$($entries[$i][1])"
}
foreach ($line in @($rows | Select-Object -Skip ($count+1))) {
    if ($line -match '^&strModName(\d+)=([^&]+)&strModURL\d+=([^&]+)$') {
        $index = [int]$Matches[1]+1
        $registered += "&strModName${index}=$($Matches[2])&strModURL${index}=$($Matches[3])"
    } else { $registered += $line }
}
$patches = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot $manifestName) -Encoding UTF8 | ConvertFrom-Json
if ($StationaryStorage) {
    $catalog = @($patches | Where-Object { $_.path -like '*/NSExtended/neogame.xml' })
    if ($catalog.Count -ne 1) { throw 'Missing NSE storage catalog.' }
    $ids = if ($manifestName -like '*test*') { 15,99,295 } else { 13,84,276 }
    foreach ($itemId in $ids) {
        $catalog[0].edits += [pscustomobject]@{
            table='itemtypes'; key='id'; id=[string]$itemId; column='vEquipSlots'
            before=''; after='207=0=0'
        }
    }
}
$documents = @{}
foreach ($patch in $patches) {
    $path = Join-Path $root $patch.path
    $xml = New-Object System.Xml.XmlDocument
    $xml.PreserveWhitespace = $true
    $xml.Load($path)
    foreach ($edit in $patch.edits) {
        $nodes = $xml.SelectNodes("//table[@name='$($edit.table)'][column[@name='$($edit.key)' and text()='$($edit.id)']]")
        if ($edit.insert) {
            if ($nodes.Count -ne 0) { throw "ID conflict at $($patch.path), $($edit.table) $($edit.id)." }
            $fragment = $xml.CreateDocumentFragment()
            $fragment.InnerXml = $edit.insert
            [void]$xml.SelectSingleNode('//database').AppendChild($fragment)
        } else {
            if ($nodes.Count -ne 1) { throw "Missing or duplicate row in $($patch.path)." }
            $col = $nodes[0].SelectSingleNode("column[@name='$($edit.column)']")
            if ($null -eq $col -or ($col.InnerText -cne $edit.before -and (
                $null -eq $edit.alsoAcceptBefore -or $col.InnerText -cne $edit.alsoAcceptBefore))) { throw "Conflicting NSE edit in $($patch.path), $($edit.table) $($edit.id), $($edit.column)." }
            $col.InnerText = $edit.after
        }
    }
    $documents[$patch.path] = $xml
}
if ($ValidateOnly) { return }
$backup = Join-Path $root ('NeoBulk-install-backup-' + [guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $backup)
$paths = @($documents.Keys) + @('getmods.php')
foreach ($relative in $paths) {
    $saved = Join-Path $backup $relative
    [void](New-Item -ItemType Directory -Force -Path (Split-Path -Parent $saved))
    Copy-Item -LiteralPath (Join-Path $root $relative) -Destination $saved
}
try {
    Copy-Item -LiteralPath $source -Destination $dest -Recurse
    foreach ($relative in $documents.Keys) { $documents[$relative].Save((Join-Path $root $relative)) }
    Set-Content -LiteralPath $registration -Value $registered -Encoding ASCII
} catch {
    foreach ($relative in $paths) { Copy-Item -LiteralPath (Join-Path $backup $relative) -Destination (Join-Path $root $relative) -Force }
    if (Test-Path -LiteralPath $dest) {
        $created = (Resolve-Path -LiteralPath $dest).Path
        if ($created -eq [IO.Path]::GetFullPath((Join-Path $root 'Mods/NeoBulk'))) { Remove-Item -LiteralPath $created -Recurse -Force }
    }
    throw
}
Write-Host "NeoBulk installed. Backups: $backup"
