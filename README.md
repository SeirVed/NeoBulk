# NeoBulk

[Full feature changelist](CHANGELOG.md)

Use the English or Español flags in NeoUtils 0.2.9 to change NeoBulk text. The mod uses one set of item and recipe IDs in both languages.

[Native Linux preview](https://github.com/SeirVed/NeoUtils/releases/tag/native-linux-preview-1) builds both mods into the original Linux projector. Live Linux testing is pending.

[Linux and Steam Deck preview](https://github.com/SeirVed/NeoUtils/releases/tag/linux-preview-1) installs both mods with Python. It uses the Windows NSE 7.4.7 game through Wine or Proton.

[Full A4 reference guide (PDF)](docs/NeoBulk-A4-Reference.pdf)

## Install on NSE 7.4.7 for Windows

For the three vehicle-slot storage items, use the combined installer below. The standalone install keeps normal furniture behaviour.

Install the NSE 7.4.7 engine changes, extract the [NeoBulk v0.2.3 Windows ZIP](https://raw.githubusercontent.com/SeirVed/NeoBulk/main/downloads/NeoBulk-0.2.3-Windows.zip), then run the included installer in PowerShell with your game path.

```powershell
.\Install-NeoBulk.ps1 -GameDirectory 'C:\Games\NEO Scavenger'
```

The ZIP supports final NSE 7.4.7 and the older 7.4.7 test build. If you use the Field Journal, [NeoUtils v0.2.9](https://github.com/SeirVed/NeoUtils/releases/tag/v0.2.9) supports both engines.

**Upgrading from 0.2.2** — Install NeoUtils 0.2.9 first. Use Mods and Updates on the title screen and quit to apply the update. The launcher checks the installed catalogs and four tool entries before writing. The PowerShell installer is for fresh installs. [Changes](CHANGELOG.md)

## Combined installer for both NSE 7.4.7 versions

[Download the combined installer CMD](https://raw.githubusercontent.com/SeirVed/NeoUtils/main/Install-NeoUtils-and-NeoBulk.cmd). Save it as `Install-NeoUtils-and-NeoBulk.cmd` and run it from the folder containing `NEOScavenger.exe` with NSE 7.4.7 already installed. It downloads both release ZIPs, enables all three NeoUtils features, and registers NeoBulk. Start `NEOScavenger-NeoUtils.exe` when it finishes.

NeoBulk for NEO Scavenger Extended

## Previous Windows installer refresh

See the [changelog](CHANGELOG.md) for package changes. TrainingMod is separate. This update does not migrate older saves.
