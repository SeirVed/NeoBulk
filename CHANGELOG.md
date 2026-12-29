# Changelog

## NeoBulk v0.2.4 for Windows

- Add a validated official NSE 7.4.8 data profile while retaining both 7.4.7 profiles.
- Preserve the new NSE 7.4.8 tactical knife property and new ingredients 280–290, assigning the NeoBulk crude tool handle ingredient to 291 in 7.4.8 only.
- Treat executable hashes as identification rather than an absolute whitelist; unknown executables require exactly one matching data profile and every edit is checked before changes are written. Mixed known-engine/catalog versions are rejected.
- Validate the complete mod-registration list, including the final row.
- Standalone and optional stationary storage compatibility. No change to NeoBulk catalog or image content compared with 0.2.3; no automatic NSE or save migration.

## NeoBulk v0.2.3 for Windows

### Furniture

- The combined Windows installer enables vehicle-slot storage for the wooden crate, wooden dresser and work bench with NeoUtils Inventory. Remove the furniture to travel. Only the player can equip it.
- For standalone NeoBulk installs, furniture stays in its normal slots. The open multitool and bone recipes work independently.

### Other changes

- Both shaped bone handle recipes accept whole animal and human bones.
- The open Ravager multitool joins the three existing saws for NeoBulk sawing. Its closed form stays excluded.
- The folded cardboard box label from 0.2.2 is retained. NeoUtils 0.2.9 translates NeoBulk display text in memory when Español is active.

## v0.2.2

- Display `folded cardboard box` instead of the internal travois-cover label on the String-Tied Recipe Packet and other recipes that use the same ingredient.
- No changes to ingredient IDs, property matching, recipe requirements, or saved games.
- The Windows package passed clean installs against final NSE 7.4.7 and 7.4.7test.

## v0.2.1 Windows installer refresh

- Install NeoBulk on the final NSE 7.4.7 Windows build. The installer selects the matching data manifest by the patched game executable's SHA-256.
- Support clean NSE bottle data and the eleven known RockBottle bottle fields. Bottle storage ships with NeoBulk.
- Retarget 46 edited item fields to the correct final NSE rows. The final NSE tactical knife keeps its new property alongside NeoBulk's addition.
- Retain the older 7.4.7 test-build install profile. The NeoBulk content files and existing v0.2.0 upgrade payload are identical to the original v0.2.1 release.
- The current NeoUtils 0.2.6 Windows release requires the older NSE engine. The final NSE engine needs a compatible NeoUtils build for the Field Journal interface.
