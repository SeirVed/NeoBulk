param([Parameter(Mandatory=$true)][string]$GameDirectory, [switch]$ValidateOnly, [switch]$StationaryStorage)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $GameDirectory).Path
$exe = Join-Path $root 'NEOScavenger.exe'
# The executable hash identifies known NSE releases but does not grant permission to
# edit the catalogs. Every edit is validated against the installed XML first.
$stream = [IO.File]::OpenRead($exe)
$sha = [Security.Cryptography.SHA256]::Create()
try {
    if ($stream.Length -lt 64 -or $stream.ReadByte() -ne 77 -or $stream.ReadByte() -ne 90) { throw 'Select a game folder containing a Windows NEOScavenger.exe.' }
    $stream.Position = 0
    $hash = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','').ToLowerInvariant()
}
finally { $sha.Dispose(); $stream.Dispose() }
$known = @{
    'bdb753867d215da13aaca33fcedc6ac97458dae781d179642d232be92c75419f' = 'nse-edits-748.json'
    'f671f359aca817844ded813f4b68a0cafc675d315599628af99af6e556c2715b' = 'nse-edits.json'
    'fafee594c5426bfa148da657c11bd51abd6eb1be47c1da3657a9e101876a443e' = 'nse-edits-test-747.json'
}
$profiles = @{
    'nse-edits-748.json' = 'NSE 7.4.8'
    'nse-edits.json' = 'NSE 7.4.7 final'
    'nse-edits-test-747.json' = 'NSE 7.4.7 test'
}
$source = Join-Path $PSScriptRoot 'Mods/NeoBulk'
$dest = Join-Path $root 'Mods/NeoBulk'
if (Test-Path -LiteralPath $dest) { throw 'NeoBulk is already installed. This script is for first installs.' }
if (-not (Test-Path -LiteralPath $source -PathType Container)) { throw 'NeoBulk package content is missing.' }
$registration = Join-Path $root 'getmods.php'
$rows = Get-Content -LiteralPath $registration
if ($rows[0] -notmatch '^nRows=(\d+)$') { throw 'Unrecognized getmods.php header.' }
$lastIndex = [int]$Matches[1]
if ($lastIndex -gt 9999 -or $rows.Count -lt ($lastIndex+2)) { throw 'Incomplete getmods.php registration.' }
$entries = @()
for ($i = 0; $i -le $lastIndex; $i++) {
    if ($rows[$i+1] -notmatch "^&strModName${i}=([^&]+)&strModURL${i}=([^&]+)$") { throw 'Unrecognized getmods.php row.' }
    $entries += ,@($Matches[1], $Matches[2])
}
$overrides = @()
for ($i = 0; $i -lt $entries.Count; $i++) {
    if ($entries[$i][0] -eq 'NeoBulk' -or $entries[$i][1] -eq 'Mods/NeoBulk') { throw 'NeoBulk is already registered.' }
    if ($entries[$i][0] -eq '0' -and $entries[$i][1] -eq 'Mods/NeoScavExtended/NSEoverride') { $overrides += $i }
}
if ($overrides.Count -ne 1) { throw 'Exactly one NSE override registration is required in getmods.php.' }
$override = $overrides[0]
$registered = @("nRows=$($lastIndex+1)")
for ($i = 0; $i -le $lastIndex; $i++) {
    $index = $i
    if ($i -ge $override) { $index++ }
    if ($i -eq $override) { $registered += "&strModName${i}=NeoBulk&strModURL${i}=Mods/NeoBulk" }
    $registered += "&strModName${index}=$($entries[$i][0])&strModURL${index}=$($entries[$i][1])"
}
foreach ($line in @($rows | Select-Object -Skip ($lastIndex+2))) {
    if ($line -match '^&strModName') { throw 'Unexpected extra getmods.php registration.' }
    $registered += $line
}
function Test-Profile([string]$manifestName) {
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
        $xml.XmlResolver = $null
        $settings = New-Object System.Xml.XmlReaderSettings
        $settings.DtdProcessing = [System.Xml.DtdProcessing]::Prohibit
        $settings.XmlResolver = $null
        $reader = [System.Xml.XmlReader]::Create($path, $settings)
        try { $xml.Load($reader) } finally { $reader.Dispose() }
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
    return $documents
}
$documents = $null
$manifestName = $null
if ($known.ContainsKey($hash)) {
    # A recognized executable coupled with another release's data is a mixed installation.
    $manifestName = $known[$hash]
    try { $documents = Test-Profile $manifestName }
    catch { throw "Known $($profiles[$manifestName]) executable, but installed data failed compatibility validation: $($_.Exception.Message). No game files changed." }
} else {
    $matchesFound = @()
    $errorsFound = @()
    foreach ($candidate in @('nse-edits-748.json', 'nse-edits.json', 'nse-edits-test-747.json')) {
        try {
            $candidateDocuments = Test-Profile $candidate
            $matchesFound += [pscustomobject]@{ Name=$candidate; Documents=$candidateDocuments }
        } catch { $errorsFound += "$($profiles[$candidate]): $($_.Exception.Message)" }
    }
    if ($matchesFound.Count -ne 1) {
        throw "Unknown executable $hash; expected one compatible NSE data profile, found $($matchesFound.Count). $($errorsFound -join '; '). No game files changed."
    }
    $manifestName = $matchesFound[0].Name
    $documents = $matchesFound[0].Documents
    Write-Host "Unknown executable hash; validated $($profiles[$manifestName]) data. NeoBulk does not patch the executable."
}
Write-Host "Validated $($profiles[$manifestName]) data profile."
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
