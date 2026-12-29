# Installer regression tests

Requires Python 3 and Windows PowerShell. Use only game data you are authorized to use. The repository intentionally does not include NSE or game binaries.

Create a private fixture directory with `clean-747`, `clean-747test`, and `clean-748` subdirectories. Each fixture needs the corresponding official NSE-patched `NEOScavenger.exe`, original `getmods.php`, and the eight XML files named in that release's `installer/nse-edits*.json`. Use the official 7.4.7 final, 7.4.7 test, and 7.4.8 installers or reconstruct from their verified manifests. Verify hashes against each official manifest before running.

Extract the new NeoBulk ZIP into a separate package directory, then run:

```powershell
python tests/test_installer.py C:\Fixtures\NSE C:\Fixtures\NeoBulk
```

The tests copy private fixtures into an isolated temporary directory and print its location. They exercise the actual PowerShell entry point, both with and without stationary storage; check exact field changes and backups; test modified wrapper hash, mixed builds, an ingredient ID conflict, extra registration preservation, and duplicate registration rejection. They do not launch the game or access saves. Delete only the reported test directory when no longer needed.
