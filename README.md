# NeoBulk

[Native Linux preview](https://github.com/SeirVed/NeoUtils/releases/tag/native-linux-preview-1) builds both mods into the original Linux projector. Live Linux testing is pending.

[Linux and Steam Deck preview](https://github.com/SeirVed/NeoUtils/releases/tag/linux-preview-1) installs both mods with Python. It uses the Windows NSE 7.4.7 game through Wine or Proton.

[Full A4 reference guide (PDF)](docs/NeoBulk-A4-Reference.pdf)

## Install on final NSE 7.4.7 for Windows

Install the NSE 7.4.7 engine changes, extract the [NeoBulk v0.2.1 Windows ZIP](https://github.com/SeirVed/NeoBulk/releases/download/v0.2.1/NeoBulk-0.2.1-Windows.zip), then run the included installer in PowerShell with your game path.

```powershell
.\Install-NeoBulk.ps1 -GameDirectory 'C:\Games\NEO Scavenger'
```

The current NeoUtils 0.2.6 requires the older NSE test engine. Use the final NSE executable to launch NeoBulk on final 7.4.7.

## Install both mods on the older NSE test build for Windows

[Download the combined installer CMD](https://raw.githubusercontent.com/SeirVed/NeoUtils/main/Install-NeoUtils-and-NeoBulk.cmd). Save it as `Install-NeoUtils-and-NeoBulk.cmd` and run it from the folder containing `NEOScavenger.exe` with NSE 7.4.7 already installed. It downloads both release ZIPs, enables all three NeoUtils features, and registers NeoBulk. Start `NEOScavenger-NeoUtils.exe` when it finishes.

NeoBulk for NEO Scavenger Extended

## Windows installer refresh

The v0.2.1 ZIP supports a clean installation on final NSE 7.4.7 and includes bottle storage. See the [changelog](CHANGELOG.md) for the compatibility changes and current NeoUtils requirement.
