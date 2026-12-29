# NeoBulk

[Full feature changelist](CHANGELOG.md)

Use the English or Español flags in NeoUtils 0.2.9 to change NeoBulk text. The mod uses one set of item and recipe IDs in both languages.

[Native Linux preview](https://github.com/SeirVed/NeoUtils/releases/tag/native-linux-preview-1) builds both mods into the original Linux projector. Live Linux testing is pending.

[Linux and Steam Deck preview](https://github.com/SeirVed/NeoUtils/releases/tag/linux-preview-1) installs both mods with Python. It uses the Windows NSE 7.4.7 game through Wine or Proton.

[Full A4 reference guide (PDF)](docs/NeoBulk-A4-Reference.pdf)

## Install on NSE 7.4.8 or 7.4.7 for Windows

For the three vehicle-slot storage items, use the combined installer below. The standalone install keeps normal furniture behaviour.

Install the NSE engine changes, extract the [NeoBulk v0.2.4 Windows ZIP](https://raw.githubusercontent.com/SeirVed/NeoBulk/main/downloads/NeoBulk-0.2.4-Windows.zip), then run the included installer in PowerShell with your game path.

```powershell
.\Install-NeoBulk.ps1 -GameDirectory 'C:\Games\NEO Scavenger'
```

The ZIP supports NSE 7.4.8, final NSE 7.4.7 and the older 7.4.7 test build. The installer identifies known executable hashes and allows variant executables only when the installed data matches exactly one validated edit profile. It does not patch the game executable. If you use the Field Journal, use an engine-compatible [NeoUtils release](https://github.com/SeirVed/NeoUtils/releases).

**Already using 0.2.3?** This is an installer-only refresh; the NeoBulk catalog and image content are unchanged. There is no need to reinstall on a working 7.4.7 setup. For NSE 7.4.8, start with a fresh compatible NSE installation, validate before installing, back up your save, and use a compatible NeoUtils build. This installer does not migrate saves or upgrade NSE itself.

**Upgrading from 0.2.2** — Install NeoUtils 0.2.9 first. Use Mods and Updates on the title screen and quit to apply the update. The launcher checks the installed catalogs and four tool entries before writing. The PowerShell installer is for fresh installs. [Changes](CHANGELOG.md)

## Combined installer

[Download the combined installer CMD](https://raw.githubusercontent.com/SeirVed/NeoUtils/main/Install-NeoUtils-and-NeoBulk.cmd). Save it as `Install-NeoUtils-and-NeoBulk.cmd` and run it from the folder containing `NEOScavenger.exe` with a supported NSE version already installed. Check the NeoUtils release notes for engine compatibility. It downloads both release ZIPs, enables all three NeoUtils features, and registers NeoBulk. Start `NEOScavenger-NeoUtils.exe` when it finishes.

NeoBulk for NEO Scavenger Extended

## Previous Windows installer refresh

See the [changelog](CHANGELOG.md) for package changes. TrainingMod is separate. This update does not migrate older saves.
