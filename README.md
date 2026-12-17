# NeoBulk

[Native Linux preview](https://github.com/SeirVed/NeoUtils/releases/tag/native-linux-preview-1) builds both mods into the original Linux projector. Live Linux testing is pending.

[Linux and Steam Deck preview](https://github.com/SeirVed/NeoUtils/releases/tag/linux-preview-1) installs both mods with Python. It uses the Windows NSE 7.4.7 game through Wine or Proton.

[Full A4 reference guide (PDF)](docs/NeoBulk-A4-Reference.pdf)

## Install on NSE 7.4.7 for Windows

Install the NSE 7.4.7 engine changes, extract the [NeoBulk v0.2.2 Windows ZIP](https://raw.githubusercontent.com/SeirVed/NeoBulk/main/downloads/NeoBulk-0.2.2-Windows.zip), then run the included installer in PowerShell with your game path.

```powershell
.\Install-NeoBulk.ps1 -GameDirectory 'C:\Games\NEO Scavenger'
```

The ZIP supports final NSE 7.4.7 and the older 7.4.7 test build. If you use the Field Journal, [NeoUtils v0.2.7](https://github.com/SeirVed/NeoUtils/releases/tag/v0.2.7) supports both engines.

**Updating an unmodified v0.2.1 install:** With the game closed, back up `Mods/NeoBulk/neogame.xml` and `Mods/NeoBulk/neoutils-update.json`, then replace just those two files from the ZIP. Do not rerun the first-install script. If you have local edits, use the [one-line patch](patches/folded-cardboard-label.patch) instead of replacing your XML. The v0.2.2 ZIP is a manual download; release-based updaters do not see it yet.

## Install both mods on the older NSE test build for Windows

[Download the combined installer CMD](https://raw.githubusercontent.com/SeirVed/NeoUtils/main/Install-NeoUtils-and-NeoBulk.cmd). Save it as `Install-NeoUtils-and-NeoBulk.cmd` and run it from the folder containing `NEOScavenger.exe` with NSE 7.4.7 already installed. It downloads both release ZIPs, enables all three NeoUtils features, and registers NeoBulk. Start `NEOScavenger-NeoUtils.exe` when it finishes.

NeoBulk for NEO Scavenger Extended

## Windows installer refresh

See the [changelog](CHANGELOG.md) for package changes. TrainingMod is separate. This update does not migrate older saves.
