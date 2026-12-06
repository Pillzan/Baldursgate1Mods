# Elara Dawnshield – NPC mod for Baldur's Gate: Enhanced Edition

Elara Dawnshield is a joinable level 1 human Paladin of Torm from Elturel. She waits outside the Candlekeep Inn at the start of a new game. You can recruit her, dismiss her and recruit her again.

This is version 0.1.0. It is a small, working base for future custom NPCs.

## Contents

| Resource | Purpose |
|---|---|
| `ED#ELARA.CRE` | Elara (Paladin 1, LG, 12 HP, STR 17 DEX 15 CON 16 INT 12 WIS 14 CHA 17) |
| `ED#ELARA.DLG` | First meeting and recruitment |
| `ED#ELARP.DLG` | Dismissal and re-recruitment |
| `ED#ELARJ.DLG` | Joined dialogue: 8 talks with the player and 8 interjections |
| `ED#ELARB.DLG` | Banter file: Elara's side of 8 banters with companions |
| `ED#ELARA.BCS` | Override script: schedules her talks with the player |
| `ED#ELARD.BCS` | Dream script. Empty placeholder. |
| `ED#DAWN.ITM` | Dawn's Promise +1 |
| `ED#DAWN.EFF` | +2 slashing damage, applied only to undead |
| `ED#ELARL/M/S.BMP` | Portraits: 210×330, 169×266 and 54×84, all 24-bit BMP |

The mod patches existing files and does not replace them:

- `PDIALOG.2DA`: one row appended. This registers Elara's post, join and dream files.
- `INTERDIA.2DA`: one row appended. This registers her banter file.
- `AR2600.BCS`: one spawn block prepended.
- `BIMOEN`, `BKHALI`, `BJAHEI`, `BAJANT`, `BMINSC`, `BVICON`, `BEDWIN`: banter states appended. Vanilla states are untouched.
- `TARNES`, `BASSIL`, `BRAGE`, `MULAHE`, `NEB`, `TRANZI`, `TAZOK`, `DAVAEO`: one interjection each. The original transitions are kept.

All of the content is text only. The mod adds no sounds.

Every new resource and global uses the prefix `ED#`. The globals are:

- `ED#ElaraSpawned`
- `ED#ElaraMet`
- `ED#ElaraKickedOut`
- `ED#ElaraTalk`, `ED#ElaraTalkTimer`, `ED#ElaraTalkTimerStarted` for the talks
- `ED#ElaraB<Name>` for banters, for example `ED#ElaraBKhalid`
- `ED#Elara<Name>` for interjections, for example `ED#ElaraTarnes`

## Requirements

- Baldur's Gate: Enhanced Edition. The installer refuses other games.
- WeiDU. The macOS ARM64 binary (v251) is included as `setup-ED_Elara`.
- Siege of Dragonspear owners on Steam or GOG must first merge the DLC with [DLC Merger](https://github.com/Argent77/A7-DlcMerger). Otherwise the game reads `dialog.tlk` and keys from `dlc/sod-dlc.zip`, and WeiDU cannot patch those. This is required for every WeiDU mod, not only this one.

## Installation

1. Unzip the package into the game folder, the one that contains `chitin.key`. You should get the folder `ED_Elara/` and the file `setup-ED_Elara` next to `chitin.key`.
   - On macOS (Steam), the folder is `~/Library/Application Support/Steam/steamapps/common/Baldur's Gate Enhanced Edition/`.
   - On Windows or Linux, download WeiDU from <https://github.com/WeiDUorg/weidu/releases>. Rename the binary to `setup-ED_Elara.exe` on Windows, or `setup-ED_Elara` on Linux.
2. Run the installer:
   - On macOS, double-click `setup-ED_Elara.command` or run `./setup-ED_Elara` in Terminal.
   - On Windows, double-click `setup-ED_Elara.exe`.
3. Choose English, then install the component.
4. Start a **new game**. The spawn only happens in a new game.

## Uninstallation

Run `setup-ED_Elara` again and choose **Uninstall**. Alternatively, run:

```bash
./setup-ED_Elara --language 0 --force-uninstall 0
```

This removes every installed resource and restores `PDIALOG.2DA` and `AR2600.BCS` from WeiDU's backup.

As with every WeiDU mod, the strings added to `dialog.tlk` stay behind as unused entries. This is harmless.

Save games that contain Elara keep her creature data. Do not load such saves after you uninstall.

## Gameplay

**Spawn.** Elara appears at `[1330.680]` in Candlekeep (AR2600), a few steps east of the inn door where the player starts. She is placed once, guarded by `ED#ElaraSpawned`. She does not reappear after save/load, area re-entry, recruitment or death.

**Recruitment.** Talk to Elara and follow the scripted conversation. You can accept or decline. If you decline, or answer rudely, you can talk to her again later. She then asks whether you have reconsidered.

**Prologue.** The vanilla cutscene `CH1CUT01` moves Player2–6 along with the player when Gorion leaves Candlekeep. Elara therefore travels into Chapter One like any other party member.

**Dismissal.** When you remove Elara from the party, she says her farewell line. You then choose one of these:

- Keep her in the party.
- Tell her to wait where she is.
- Send her to the Friendly Arm Inn (AR2301, `[880.890]`).

If you dismiss her anywhere in Candlekeep (AR26xx), you can only send her to the inn, because Candlekeep closes after the prologue. Talk to her later to recruit her again.

**Dawn's Promise +1.** The sword is based on the vanilla Long Sword +1 (`SW1H05`):

- Damage 1d8+1, slashing
- THAC0 +1
- Speed factor 4
- Enchantment +1
- Weight 3
- On hit: +2 slashing damage against undead (opcode 177, `GENERAL.IDS` UNDEAD)

The sword uses vanilla icons, animation and sounds. Only Elara can use it: opcode 319 with power 1 matches script name `ED#ELARA`. Other characters see the message "Only Elara may wield Dawn's Promise."

**Other equipment.**

| Item | Slot |
|---|---|
| Chain Mail (`CHAN01`) | Worn |
| Medium Shield (`SHLD03`) | Worn |
| Dawn's Promise +1 | Weapon slot 1, equipped |
| Mace (`BLUN04`) | Weapon slot 2 |
| 2 × Potion of Healing (`POTN08`) | Quick item 1 |
| Antidote (`POTN20`) | Quick item 2 |

**Proficiencies.**

| Proficiency | ID | Points |
|---|---|---|
| Long Sword | 90 | 2 |
| Sword and Shield Style | 112 | 1 |
| Mace | 101 | 1 |

That is 4 points, the BG:EE Paladin first-level allowance in `PROFS.2DA`.

**Abilities.** Elara has the level 1 Paladin innates from `CLABPA01.2DA`: Lay on Hands, Detect Evil ×4 and Protection from Evil. Her saving throws are 12/14/13/15/15, which is level 1 warrior plus the Paladin bonus. THAC0 is 20. The engine applies everything else (Strength bonuses, level-up progression) as for any Paladin.

**Talks with the player.** While Elara is in the party, she starts a conversation with the player every 45 minutes of real play. The interval is `ed_talk_delay` in `lib/config.tpa`. She waits until nobody is fighting and no enemy is in sight. There are 8 talks, each with three reply choices:

1. Elturel and her father's forge
2. Torm and her vows
3. Her scar
4. The caravan she failed to protect (Chapter 3+)
5. Fear, and how the player carries Gorion's death (Chapter 3+)
6. Her terrible cooking (Chapter 3+)
7. Law against justice in Baldur's Gate (Chapter 5+)
8. Finding some peace (Chapter 5+)

**Banters.** These play through the game's normal banter system, so how often they appear follows the banter frequency in the game options. Each plays once:

- Imoen: armour polishing; later her scar (Chapter 3+)
- Khalid: courage and fear
- Jaheira: law against balance
- Ajantis: two paladins
- Minsc: Boo's approval
- Viconia: faith
- Edwin: noisy armour

**Interjections.** Elara speaks up once in each of these vanilla conversations, provided she is in the party and able to talk:

- Tarnesh at the Friendly Arm Inn
- Bassilus and his undead
- Brage when he comes to his senses
- Mulahey's surrender
- Neb in the Baldur's Gate prison
- Tranzig's surrender
- Tazok in the bandit camp
- Davaeorn in the Cloakwood mines

**Voice.** Elara uses the vanilla EE player voice `FEMALE8`. The mod copies its soundset strrefs from `CHARSND.2DA`, so no new sounds or strings are added. To pick another voice (`FEMALE`, `FEMALE1`–`FEMALE8`), change `ed_voice` in `lib/config.tpa`. You can preview the voices on the character creation Voice screen, or in Terminal with `afplay` on the files in `lang/en_US/sounds/`.

## Development

```
ED_Elara/
  ED_Elara.tp2            installer
  lib/config.tpa          spawn point, fallback point and voice (edit here)
  tra/english/setup.tra   name, biography, item text
  tra/english/elara.tra   recruitment and dismissal dialogue
  tra/english/talks.tra   talks
  tra/english/banters.tra banters
  tra/english/interjections.tra  interjections
  dlg/ED#ELARA.d          ED#ELARA, ED#ELARP and ED#ELARJ
  dlg/talks.d             talks with the player (appended to ED#ELARJ)
  dlg/banters.d           ED#ELARB and companion banters (CHAIN)
  dlg/interjections.d     interjections into vanilla dialogues (I_C_T)
  baf/                    spawn block, override and dream scripts
  portraits/              generated BMPs
tools/
  weidu/weidu             WeiDU v251 for macOS ARM64 (GPL, see tools/weidu/COPYING)
  dev-install.sh          copy the mod into a game folder and (re)install it
  make_portraits.py       rebuild portraits from Elara.png (needs Pillow)
  package.sh              build dist/ED_Elara-<version>.zip
Elara.png                 source portrait
```

Common tasks:

```bash
tools/dev-install.sh "/path/to/Baldur's Gate Enhanced Edition" reinstall
```

```bash
python3 tools/make_portraits.py
```

```bash
tools/package.sh
```

`dev-install.sh` also accepts `install` and `uninstall`. You can give the game folder in `BGEE_DIR` instead of the first argument.

To move the spawn point, edit `lib/config.tpa`. Pick coordinates on a walkable tile, away from doors and travel regions, then reinstall and start a new game.

To add text, add strings to the `.tra` files. Do not hardcode text in `.tp2` or `.d` files.

## Testing

Checked automatically during development, with WeiDU v251 on macOS with SoD merged:

- The tp2 and D files parse. Install, uninstall and reinstall succeed.
- The generated CRE has the correct fields: stats, class, alignment, levels, HP, saves, portraits, scripts, script name and dialogue. It also has its proficiency effects, innate spells and items in the right slots.
- `ED#DAWN.ITM` has the right properties, the 177 undead effect and the 319 restriction (power 1, script name `ED#ELARA`).
- The dialogue decompiles to the intended states and transitions, including the 38-area Candlekeep check.
- The spawn block sits at the top of `AR2600.BCS`. The `PDIALOG.2DA` row is present.
- The spawn and fallback coordinates are on walkable tiles of the vanilla search maps, clear of door and travel regions and of other actors. `AR2600`, `AR2301` and `CH1CUT01` are byte-identical with and without the SoD merge.
- The talks, banters and interjections decompile as intended. Interjection states were chosen from the decompiled vanilla dialogues. Companion banter files keep all their vanilla states, with Elara's appended after them (vanilla `BIMOEN` is empty in BG:EE).
- The voice soundset matches the `FEMALE8` column of `CHARSND.2DA` (45 slots).
- Uninstall removes all 30 installed files and restores the patched ones.

Still needs a manual in-game test. Start a new game and check:

- [ ] Elara stands outside the Candlekeep Inn and does not block anything.
- [ ] All dialogue branches work: accept, decline, rude answer, and talking to her again.
- [ ] Her portrait shows in the sidebar, inventory and record screens. Her biography, class, stats and equipment show correctly.
- [ ] Dawn's Promise: damage numbers, the +2 bonus against undead (skeletons in the Candlekeep catacombs, or the Nashkel mines' undead), and the refusal message for other characters.
- [ ] Moving, attacking, taking damage, innate abilities and level-up.
- [ ] Leaving Candlekeep with Gorion: she stays in the party into Chapter One, and Imoen still joins.
- [ ] Save and load in several places: no duplicates.
- [ ] Talks: to see them quickly, set `ed_talk_delay` to 60 and reinstall. Check that all 8 appear in order. Talks 4–6 need Chapter 3 and talks 7–8 need Chapter 5.
- [ ] Banters: set banter frequency to maximum. Recruit Imoen, Khalid and Jaheira early; Minsc, Ajantis, Viconia and Edwin later.
- [ ] Interjections: Tarnesh (Friendly Arm Inn), Bassilus, Brage, Mulahey, Neb, Tranzig, Tazok and Davaeorn. Check that the vanilla conversation continues normally after her line.
- [ ] Dismissing her in Candlekeep: she moves to the Friendly Arm Inn. Dismissing her elsewhere: she waits, or goes to the inn. Re-recruiting her in both cases.

## Known limitations

- She has no custom voice, quest or romance. Talks, banters and interjections are text only. Her voice is a vanilla player voice, which a player character might also use.
- Her armour and skin colours use palette values similar to vanilla Ajantis. They have not been compared in game against the blonde, blue-cloaked portrait.
- If you leave Candlekeep without recruiting her, she stays in Candlekeep. Candlekeep is closed until Chapter 6. This is acceptable for a development spawn location; `lib/config.tpa` makes it easy to move her.
- The +2 undead damage is a separate damage instance on hit. The game log shows it as its own damage line.
- Only the macOS ARM64 WeiDU binary is bundled. Other platforms need their own WeiDU binary, named as described above.
- `ED#` is not yet registered on the Gibberlings3 prefix list. Register it before public release.
