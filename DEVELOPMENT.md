# Elara Dawnshield – development notes

Technical reference for working on the mod. For what the mod is and how to install it, see [README.md](README.md).

## Resources

Every new resource and global uses the prefix `ED#`.

| Resource | Purpose |
|---|---|
| `ED#ELARA.CRE` | Elara: Paladin 1, LG, 12 HP, STR 17 DEX 15 CON 16 INT 12 WIS 14 CHA 17 |
| `ED#ELARA.DLG` | First meeting and recruitment |
| `ED#ELARP.DLG` | Dismissal and re-recruitment (`PDIALOG.2DA` post file) |
| `ED#ELARJ.DLG` | Joined dialogue: 8 talks with the player and 8 interjections |
| `ED#ELARB.DLG` | Banter file: Elara's side of 8 companion banters |
| `ED#ELARA.BCS` | Override script; schedules the talks with the player |
| `ED#ELARD.BCS` | Dream script, empty |
| `ED#DAWN.ITM` | Dawn's Promise +1, a copy of `SW1H05` (Long Sword +1) |
| `ED#DAWN.EFF` | +2 slashing damage, applied by opcode 177 to `GENERAL.IDS` UNDEAD |
| `ED#ELARL/M/S.BMP` | Portraits: 210×330, 169×266 and 54×84, all 24-bit BMP |

Patched vanilla resources (patched in place, never replaced):

- `PDIALOG.2DA` and `INTERDIA.2DA`: one row each.
- `AR2304.BCS` (Friendly Arm Inn temple): created with the spawn block, guarded by `ED#ElaraSpawned`. The area has no script in vanilla; if another mod adds one, the block is prepended with `EXTEND_TOP`.
- `BIMOEN`, `BKHALI`, `BJAHEI`, `BAJANT`, `BMINSC`, `BVICON`, `BEDWIN`: banter states appended with `CHAIN`.
- `TARNES` 0, `BASSIL` 2, `BRAGE` 2, `MULAHE` 3, `NEB` 2, `TRANZI` 7, `TAZOK` 5, `DAVAEO` 0: one `I_C_T` interjection each.

Globals:

| Global | Meaning |
|---|---|
| `ED#ElaraSpawned` | 1 once she has been created |
| `ED#ElaraMet` | 1 after the first conversation |
| `ED#ElaraKickedOut` | 1 while she is dismissed and waiting |
| `ED#ElaraTalk` | Talk counter: even = waiting, odd = talk ready, 16 = all done |
| `ED#ElaraTalkTimer`, `ED#ElaraTalkTimerStarted` | Real-time delay between talks |
| `ED#ElaraB<Name>` | Banter played, for example `ED#ElaraBKhalid` |
| `ED#Elara<Name>` | Interjection played, for example `ED#ElaraTarnes` |

## Implementation notes

- **Creature.** Built with `CREATE CRE`, so nothing is inherited from another NPC.
  - Proficiencies are opcode 233: Long Sword (90) 2, Sword and Shield (112) 1, Mace (101) 1.
  - The innates come from `CLABPA01.2DA`: `SPCL211` Lay on Hands, `SPCL212` Detect Evil ×4 and `SPCL213` Protection from Evil.
  - Saves are 12/14/13/15/15: `SAVEWAR.2DA` level 1 with the Paladin +2.
- **Voice.** The soundset strrefs are copied from the `ed_voice` column of `CHARSND.2DA` (default `FEMALE8`). No sounds or strings are added.
- **Item restriction.** Opcode 319 on the item, with power 1, parameter 2 = 11 (script name) and resource `ED#ELARA`.
- **Spawn.** `AR2304`, the temple on the Friendly Arm Inn grounds, at `[520.250]` facing north towards the shrine. The point was checked against `AR2304SR.BMP` and the area's actor (Gellana at `[468.308]`), doors and entrances. The tp2 reads the area's script name from the ARE header and creates the script if it is missing.
- **Dismissal.** The post dialogue offers "wait here" or "go back to the temple" (the same point in `AR2304`). Inside Candlekeep (38 `AR26xx` areas) only the temple is offered, because Candlekeep closes behind the party.
- **Talks.**
  - The override script raises `ED#ElaraTalk` when the timer expires. Talks 4–6 need `CHAPTER` > 2 and talks 7–8 need `CHAPTER` > 4.
  - It starts the talk only when both Elara and the player pass `IsValidForPartyDialogue`, with no combat and no enemy in sight.
- **Banters.** Banters that open with a companion's line are appended to that companion's banter file. Vanilla `BIMOEN` is empty in BG:EE.

## Layout

```
ED_Elara/
  ED_Elara.tp2                   installer
  lib/config.tpa                 spawn point, fallback point, voice, talk interval
  lib/shared.tpa                 ED_DAWN_ITEM: Dawn's Promise, its EFF and the portraits
  lib/bg1.tpa                    BG:EE component: scripts, dialogue, creature, spawn
  tra/english/setup.tra          name, biography, item text
  tra/english/bg1_elara.tra      recruitment and dismissal dialogue
  tra/english/bg1_talks.tra      talks
  tra/english/bg1_banters.tra    banters
  tra/english/bg1_interjections.tra  interjections
  bg1/dlg/ED#ELARA.d             ED#ELARA, ED#ELARP and ED#ELARJ
  bg1/dlg/talks.d                talks (appended to ED#ELARJ)
  bg1/dlg/banters.d              ED#ELARB and companion banters (CHAIN)
  bg1/dlg/interjections.d        interjections (I_C_T)
  bg1/baf/                       spawn block, override and dream scripts
  portraits/                     generated BMPs
tools/
  weidu/weidu                    WeiDU v251 for macOS ARM64 (GPL, see tools/weidu/COPYING)
  dev-install.sh                 copy the mod into a game folder and (re)install it
  tests/check-install.sh         install/uninstall check against a file list, restores the game
  tests/cre.py                   assert CRE fields
  tests/bg1-files.txt            files the BG:EE component creates and patches
  make_portraits.py              rebuild portraits from Elara.png (needs Pillow)
  package.sh                     build dist/ED_Elara-<version>.zip
Elara.png                        source portrait
```

## Common tasks

```bash
tools/dev-install.sh "/path/to/Baldur's Gate Enhanced Edition" reinstall
```

```bash
tools/tests/check-install.sh "/path/to/Baldur's Gate Enhanced Edition" tools/tests/bg1-files.txt
python3 tools/tests/cre.py "/path/to/game/override/ED#ELARA.CRE" level=1 thac0=20 saves=12/14/13/15/15
```

```bash
python3 tools/make_portraits.py
```

```bash
tools/package.sh
```

- `dev-install.sh` also accepts `install` and `uninstall`. You can give the game folder in `BGEE_DIR` instead of the first argument.
- All settings live in `lib/config.tpa`. Spawn points must be on walkable tiles, away from doors and travel regions.
- Put all text in the `.tra` files. Never hardcode text in `.tp2` or `.d` files.

## Testing

Checked automatically with WeiDU v251 on macOS, with SoD merged:

- All tp2, D and BAF files compile. Install, uninstall and reinstall succeed. Uninstall removes all 30 files and restores the patched ones.
- The CRE fields, effects, innates and item slots are correct. The item has the right properties and the 177 and 319 effects.
- All dialogue decompiles as intended. Companion banter files keep their vanilla states.
- The spawn and fallback point is on a walkable tile. `AR2304.BCS` is created with the spawn block.

Still to test in-game, on a new game:

- [ ] Spawn position, all recruitment branches, talking to her again.
- [ ] Portrait, biography, stats and equipment screens.
- [ ] Dawn's Promise: damage, the bonus against undead, and the refusal for other characters.
- [ ] Combat, innates and level-up.
- [ ] Save and load: no duplicates.
- [ ] Talks: set `ed_talk_delay` to 60 for quick testing. Banters: set banter frequency to maximum. All 8 interjections.
- [ ] Dismissal, "go back to the temple", and re-recruitment.

## Before a public release

- Register the `ED#` prefix on the Gibberlings3 prefix list.
- Compare her armour, skin and hair colours in-game against the portrait.
