# Changelog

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
