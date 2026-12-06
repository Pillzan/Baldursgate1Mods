# Elara Dawnshield – development notes

Technical reference for working on the mod. For what the mod is and how to install it, see [README.md](README.md).

The mod has two components in one installer (`ED_Elara/ED_Elara.tp2`, version v0.2.0):

- Component 0, `ED_Elara_Core` (`GAME_IS bgee`): the BG:EE Elara. Documented from "BG:EE component: resources" to "Testing" below.
- Component 1, `ED_Elara_SoA` (`GAME_IS bg2ee`): the SoA Elara, documented in "BG2:EE (Shadows of Amn) component". No ToB files, no EET.

Every new resource and global uses the prefix `ED#`. All text is in the `.tra` files, which `LANGUAGE` loads together, so string ranges must not overlap: `setup.tra` 1–99, `bg1_elara.tra` 100–199, `bg1_talks.tra` 200–299, `bg1_banters.tra` 300–399, `bg1_interjections.tra` 400–499, `bg2_setup.tra` 1000–1099, `bg2_elara.tra` 1100–1299, `bg2_quest.tra` 1300–1499, `bg2_friendship.tra` 1500–1799, `bg2_romance.tra` 1800–2499, `bg2_banters.tra` 2500–2999, `bg2_interjections.tra` 3000–3199.

## BG:EE component: resources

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
  ED_Elara.tp2                   installer, two components
  lib/config.tpa                 spawn points, voices, timers (ed_* settings for both games)
  lib/shared.tpa                 ED_DAWN_ITEM (Dawn's Promise ITM/EFF, parameterised) and the portraits
  lib/bg1.tpa                    BG:EE component: scripts, dialogue, creature, spawn
  lib/bg2.tpa                    BG2:EE component: creature, NPC registration, spawn, page and accuser creatures
  tra/english/setup.tra          component names, requirement message, BG1 name, biography, item text
  tra/english/bg1_*.tra          elara, talks, banters, interjections
  tra/english/bg2_*.tra          setup, elara, friendship, quest, romance, banters, interjections
  bg1/dlg/ED#ELARA.d             ED#ELARA, ED#ELARP and ED#ELARJ
  bg1/dlg/talks.d                talks (appended to ED#ELARJ)
  bg1/dlg/banters.d              ED#ELARB and companion banters (CHAIN)
  bg1/dlg/interjections.d        interjections (I_C_T)
  bg1/baf/                       spawn block, override and dream scripts
  bg2/dlg/ED#E2.d                ED#E2 (first meeting, reunion), ED#E2P (post) and ED#E2J (joined)
  bg2/dlg/friendship.d           friendship talks 1-10 (appended to ED#E2J)
  bg2/dlg/quest.d                page, hearing, fall, aftermath; patches HPRELATE and KELDORJ; creates ED#MSGR and ED#ACCU dialogues
  bg2/dlg/romance.d              romance talks 1-18 (appended to ED#E2J)
  bg2/dlg/banters.d              ED#E2B and companion banters (CHAIN)
  bg2/dlg/interjections.d        interjections (I_C_T)
  bg2/baf/ED#E2.baf              override script: talk scheduling, page, hearing set-up, deaths (compiled with EVALUATE_BUFFER)
  bg2/baf/ED#E2D.baf             dream script, empty
  bg2/baf/msgr.baf               the page's script (ED#MSGR)
  bg2/baf/accu.baf               the accuser's script (ED#ACCU)
  bg2/baf/spawn.baf              spawn block for AR0903.BCS
  portraits/                     generated BMPs (shared by both components)
tools/
  weidu/weidu                    WeiDU v251 for macOS ARM64 (GPL, see tools/weidu/COPYING)
  dev-install.sh                 copy the mod into a game folder and (re)install it
  tests/check-install.sh         install/uninstall check against a file list, restores the game
  tests/bg1-files.txt            files the BG:EE component creates and patches
  tests/bg2-files.txt            files the BG2:EE component creates and patches
  tests/bg2-checks.sh            structural checks of the installed BG2:EE component (run by check-install.sh)
  tests/cre.py                   assert CRE fields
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
tools/tests/check-install.sh "/path/to/Baldur's Gate II Enhanced Edition" tools/tests/bg2-files.txt tools/tests/bg2-checks.sh
python3 tools/tests/cre.py "/path/to/game/override/ED#E2.CRE" level=9 thac0=12 saves=6/8/7/7/9 hp_max=68 class=6 alignment=0x11 script_name=ED#E2
ED_CHECK_KEEP=/some/dir tools/tests/check-install.sh ...   # keep decompiled files and the WeiDU debug log
```

```bash
python3 tools/make_portraits.py
```

```bash
tools/package.sh
```

- `dev-install.sh` also accepts `install` and `uninstall`. You can give the game folder in `BGEE_DIR` instead of the first argument.
- `check-install.sh` is the only way to touch a game folder in tests. It installs, checks, uninstalls, restores `dialog.tlk` and removes install leftovers. If the game was installed at the start it reinstalls from the current repo (after a version bump that puts the new version in place of the old).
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

## BG2:EE (Shadows of Amn) component

### Resources

| Resource | Purpose |
|---|---|
| `ED#E2.CRE` (script name `ED#E2`) | Elara: Paladin 9, LG, 68 HP in the CRE (86 in game with the CON 16 bonus), THAC0 12, saves 6/8/7/7/9, STR 17 DEX 15 CON 16 INT 12 WIS 14 CHA 17 |
| `ED#E2.DLG` | First meeting, reunion with the player, recruitment |
| `ED#E2P.DLG` | Dismissal and re-recruitment (`PDIALOG.2DA` post file) |
| `ED#E2J.DLG` | Joined: friendship talks, quest, aftermath, romance, interjection lines |
| `ED#E2B.DLG` | Banter file (`INTERDIA.2DA`): Elara's side of her banters |
| `ED#E2.BCS` | Override script: talk scheduling, page, hearing set-up, death checks |
| `ED#E2D.BCS` | Dream script, empty |
| `ED#DAWN2.ITM` | Dawn's Promise, restricted by opcode 319 to script name `ED#E2`; shares `ED#DAWN.EFF` |
| `ED#MSGR.CRE/.DLG/.BCS` | Page Tomas, the order's messenger (copy of `HMELVIN`) |
| `ED#ACCU.CRE/.DLG/.BCS` | Ser Aldric Vane, the accusing knight (copy of `HEARTG1`) |
| `ED#ELARL/M/S.BMP` | Portraits, the BG1 ones |

Patched vanilla resources (patched in place, restored on uninstall; `tools/tests/bg2-files.txt` lists them as `# patched:`):

- `PDIALOG.2DA` and `INTERDIA.2DA`: one row each. The Throne of Bhaal (25*) columns are left empty.
- `AR0903.BCS` (Order of the Radiant Heart): the spawn block is prepended (`EXTEND_TOP`), guarded by `ED#E2Spawned`.
- `HPRELATE.DLG`: the hearing states (`EXTERN` into them) and one interjection. `KELDORJ.DLG`: Keldorn's lines in the hearing and aftermath.
- Banter files (`CHAIN`): `BKELDOR`, `BJAHEIR`, `BMINSC`, `BIMOEN2`, `BAERIE`, `BANOMEN`, `BVICONI`, `BEDWIN`.
- Interjections (`I_C_T`, one each): `BODHI` 0, `GAELAN` 26, `ARAN` 1, `PPIRENI2` 35, `HENDAK` 14, `MARIA` 5, `HPRELATE` 4, `PPSAEM2` 0.

### Globals

All globals use the `GLOBAL` scope except two `LOCALS` on the mod's own creatures: `ED#MsgrLeaving` (Page Tomas) and `ED#AccuLeaving` (Ser Aldric), each 1 once he has started to walk out of the area.

| Global | Meaning |
|---|---|
| `ED#E2Spawned` | 1 once she has been created in `AR0903` |
| `ED#E2Met` | 1 after the first conversation |
| `ED#E2Reunion` | 1 if the player said they travelled with her in BG1 |
| `ED#E2KickedOut` | 1 while she is dismissed |
| `ED#E2Friend` | Friendship counter: even = waiting, odd = talk ready, 10 = talks 1–5 done (waits for the quest), 20 = all done |
| `ED#E2Rom` | Romance counter: even = waiting, odd = talk ready, 26 = talks 1–13 done (talk 14 waits for the hearing, then for a rest), 28 = after the invitation, 36 = all done |
| `ED#E2RomActive` | 0 not started, 1 active, 2 ended by the player, 3 withdrawn (another romance became active) |
| `ED#E2RomWait` | 1 after "Not tonight" to talk 14: a friendship talk plays before the invitation returns |
| `ED#E2RomNight` | 1 while talk 14 has been started after a rest; its dialogue state needs it, and every reply (or dropping the talk) sets it back to 0 |
| `ED#E2RomBye` | 1 = her withdrawal line is ready, 2 = said |
| `ED#E2TalkTimer`, `ED#E2TalkTimerStarted` | Real-time delay between talks (`ed_bg2_talk_delay`) |
| `ED#E2Quest` | 0 none, 1 summoned, 2 hearing won, 3 hearing lost (fallen) |
| `ED#E2Score` | Hearing score; 3 or more wins |
| `ED#E2After` | Aftermath talks counter: even = waiting, odd = ready, 6 = done (also set to 6 when the hearing never happens) |
| `ED#E2PageSent`, `ED#E2PageTimer` | One page at a time; a stale page is replaced after 180 real seconds out of her area |
| `ED#E2Hearing` | 1 once Ser Aldric has been created (he is recreated if he vanishes without dying) |
| `ED#E2AccuDead`, `ED#E2PrelateDead` | 1 if Ser Aldric or Prelate Wessalen died before the hearing: the quest ends as a quiet win; `ED#E2PrelateDead` 3 if the Prelate died before the summons (no page comes, same quiet ending, no journal entry); 2 once her line has been said |
| `ED#MsgrLeaving`, `ED#AccuLeaving` (`LOCALS`) | 1 once Page Tomas or Ser Aldric has started to leave the area |
| `ED#E2B<Name>` | Banter played: `Keldorn1`, `Keldorn2`, `Keldorn3`, `Jaheira`, `Minsc`, `Imoen`, `Aerie`, `Anomen`, `Viconia`, `Edwin` |
| `ED#E2I1` to `ED#E2I8` | Interjection played |

Vanilla globals read, never written: `PaladinOrder` (1 = the player is a knight of the order), the `<Name>RomanceActive` globals of Aerie, Anomen, Jaheira, Viconia, Neera, Rasaad, Dorn and Hexxat, and `Chapter`.

### Implementation notes

- **Creature.** Built with `CREATE CRE`, like the BG:EE one, but at level 9: THAC0, saves and HP follow Keldorn's `KELDOR9.CRE`. Priest spell: Bless. Innates: Lay on Hands 1, Detect Evil 12, Protection from Evil 9 (`CLABPA01.2DA`).
- **Voice.** Soundset strrefs from the `ed_bg2_voice` column of BG2:EE's `CHARSND.2DA` (default `FEMALE`; BG2:EE has no FEMALE5–8).
- **Spawn.** `AR0903` `[1150.1000]` facing east, towards the Guardian of Torm statue. She waits in the Temple District (`AR0900` `[3150.3350]`) once the hall option is no longer offered.
- **Dismissal.** Never changes romance, quest or fallen state; only `ED#E2KickedOut`. "Go back to the hall" is replaced by "wait in the Temple District" only once she has been cast out (`ED#E2Quest` 3). "Wait here" is not offered in Chapters 4 and 5 (Brynnlaw and Spellhold, the Underdark), which have no way back.
- **Talk engine.** One timer drives three tracks, and the first that is ready wins: aftermath (`ED#E2After`) > romance (`ED#E2Rom`) > friendship (`ED#E2Friend`). A ready romance talk stops the friendship counter from rising. A talk starts only when Elara and the player pass `IsValidForPartyDialogue`, with no combat and no enemy in sight. Friendship talks 6–10 wait for `ED#E2Quest` 1 or more; romance talk 14 onward waits for `ED#E2Quest` 2 or more (and `ED#E2After` 6).
- **Talk 14 after a rest.** The timer raises `ED#E2Rom` to 27 as usual, so the invitation waits ready and blocks the other tracks, but it starts only when the party has rested: the first block of `ED#E2.BCS` checks `PartyRested()` (first, so no other block can run in its place in that pass), sets `ED#E2RomNight` 1 and starts the talk. The general romance start block leaves 27 out, and talk 14's state needs `ED#E2RomNight` 1, so clicking on her does not start it either. "Not tonight", "stay as we are" and the fade clear the latch; the `ED#E2RomWait` rules are unchanged. Its text is set in the dark hour before dawn, after the rest.
- **Quest.** At `ED#E2Friend` 8 or more, or `ED#E2Rom` 8 or more (and `ED#E2Quest` 0), entering an Athkatla exterior brings Page Tomas to the party, unless Prelate Wessalen is dead; afterwards `ED#E2Quest` is 1. If the Prelate is dead at that point, no page comes and the quest ends quietly instead (`ED#E2Quest` 2, `ED#E2After` 6, `ED#E2PrelateDead` 3: she says one line, no journal entry). In `AR0903` the script creates Ser Aldric beside the Prelate; the hearing starts when the player walks up to the Prelate, and only with Elara in the party.
- **Hearing.** The score is Reputation (14 or more = 2, 10–13 = 1), calm replies (+1 each), threatening or arrogant replies (−2 each), Keldorn in the party and able to speak (`InParty` and `IsValidForPartyDialogue`, the same triggers as his lines) or a knight of the order (`PaladinOrder` 1; counted once, +1), and wins at 3 or more. The rule is internal to the dialogue and is not described in the README.
- **Fall.** `ActionOverride("ED#E2",RemovePaladinHood())`, the engine action vanilla BG2:EE uses for the player (`AR2901-AR2905.BCS`). It sets bit 0x200 of the CRE flags; `FallenPaladin("ED#E2")` becomes true, and her innates and Bless are gone. She stays in the party and nobody turns hostile.
- **Knight global.** `PaladinOrder` is the only vanilla knight global read. Keldorn adds to the score and speaks in the hearing and aftermath through patched `KELDORJ.DLG` states.
- **Romance.** Offered in friendship talk 1 for any player character, unless a vanilla romance is already committed. The conflict check is only on a value of 2 in another `<Name>RomanceActive` global (committed); 1 ("possible") does not count. If one becomes 2 mid-romance, she withdraws once (`ED#E2RomActive` 3) and the vanilla global is untouched. No explicit content: the bedroll scene fades to black.
- **Banters.** Banters that open with a companion's line are appended to that companion's banter file with `CHAIN`; hers use `ED#E2B`. Keldorn has three (he opens, she opens, one depends on the hearing outcome).
- **Interjections.** Each vanilla state gains one transition into states of `ED#E2J`; every line checks that she is in the party and can talk.

### Tests

Checked automatically with WeiDU v251 on macOS:

- `check-install.sh` passes for both games: install, all files in `bg1-files.txt` / `bg2-files.txt` exist, uninstall removes them, patched vanilla files have the same SHA-1 afterwards, `dialog.tlk` is restored.
- `bg2-checks.sh` decompiles `ED#E2.BCS`, `ED#MSGR.BCS`, `ED#ACCU.BCS` and `ED#E2J.DLG` from the installed game and asserts the structure the checklist depends on.
- `cre.py` on `ED#E2.CRE`.

`check-install.sh` has no `INT`/`TERM` trap: stopping it with Ctrl-C mid-run can leave the mod installed (and `dialog.tlk` changed) in the game folder. Let it finish; if it was interrupted, uninstall by hand and compare `dialog.tlk` against a clean copy.

### Still to test in-game (BG2:EE)

A first play test on 2026-12-06 (new SoA game, Story Mode, Abdel pregen, debug console) saw the items ticked below, plus these parts of unticked items: Elara stands at [1150.1000] on open floor and only one was created on the first visit; her record screen shows the portrait, Paladin 9, 86 HP (68 + 2 per level for CON 16) and saves 6/8/7/7/9; friendship talk 1 started on its own once `ED#E2Friend` was 1 and offered the romance reply to a male human PC; with `ED#E2Quest` 1 Ser Aldric appeared beside the Prelate and the hearing opened; with the romance active his charge mentioned it and Elara answered; Reputation 11 plus three calm replies won, and the journal entry closed. The same test found that her CRE had DPLAYER2 as default script, which started the leave-party dialogue (ED#E2P) before she ever joined; fixed in 6dff43f. Not confirmed: that clicking her starts the first meeting (the test's synthetic clicks missed every actor, so it was started with `ActionOverride("ED#E2",StartDialogueNoSet(Player1))`).

Set `ed_bg2_talk_delay` and `ed_bg2_quest_delay` low in `lib/config.tpa` for the timed checks, and use the console for globals. Tick an item only after seeing it in the game.

- [ ] Task 2: Elara stands at AR0903 [1150.1000] facing east on open floor, not inside a statue or wall; the Temple District wait point AR0900 [3150.3350] is walkable and reachable (walkability was inferred from search-map indices).
- [ ] Task 3: on a new SoA game, entering AR0903 creates exactly one Elara at [1150.1000] facing the Guardian of Torm statue; after save/reload and leaving and re-entering the hall there is still only one.
- [x] Task 3: the reunion reply ("We travelled together on the Sword Coast") plays the reunion lines and ends in a join offer; accepting recruits her (`ED#E2Reunion` = 1).
- [ ] Task 3: the first-meeting reply plays the introduction and recruits her; the rude reply ends the talk, and talking to her again offers recruitment; declining lets her wait and she can be talked to again.
- [ ] Task 3: in the party she shows the BG1 portraits, the FEMALE voice, level 9 Paladin, 86 HP (68 + CON bonus), Dawn's Promise equipped, Plate Mail, Large Shield, Helmet, 3 Potions of Extra Healing, Bless memorized and the innates (Lay on Hands 1, Detect Evil 12, Protection from Evil 9).
- [ ] Task 3: dismissal: "stay" keeps her; "wait here" leaves her in place; "go back to the order's hall" moves her to AR0903 [1150.1000]; talking to her rejoins her. With `C:SetGlobal("ED#E2Quest","GLOBAL",3)` the hall option is replaced by "wait in the Temple District" and she appears at AR0900 [3150.3350]. With `C:SetGlobal("Chapter","GLOBAL",4)` "wait here" is not offered. Only `ED#E2KickedOut` changes.
- [ ] Task 3: PDIALOG.2DA row without the 25* columns works: dismissing and re-recruiting Elara uses ED#E2P; Bless is castable; kit field 0 shows "Paladin" on the record screen.
- [ ] Task 4: with `ed_bg2_talk_delay` = 60 (lib/config.tpa), friendship talks 1-5 play in order about a minute apart once Elara has joined (`ED#E2Friend` 1,3,5,7,9 when ready, 10 after talk 5); no talk starts in combat, with an enemy in sight, or while Elara or the player cannot talk.
- [ ] Task 4: with `ED#E2Friend` at 10 and `ED#E2Quest` 0 no talk plays; after `C:SetGlobal("ED#E2Quest","GLOBAL",1)` talks 6-10 play in order and `ED#E2Friend` ends at 20; after that no further friendship talk starts.
- [ ] Task 4: dismissing and re-recruiting Elara mid-track keeps `ED#E2Friend`; a talk that was ready when she left plays once she is back.
- [ ] Task 4: closing lines: talks 1-5 give the paladin line with `ED#E2Quest` 0-2 and the fallen line with 3; talks 6-10 give the summoned, won and fallen lines with 1, 2 and 3. Talk 5 offers the "road north" reply only with `ED#E2Reunion` = 1. Talk 3's "Not now, Elara." skips the talk and still advances the counter.
- [ ] Task 4: `C:SetGlobal("ED#E2Rom","GLOBAL",1)` (a fake ready romance talk) stops the friendship counter from rising when the timer expires; setting it back to 0 lets it rise again.
- [ ] Task 4: a ready talk does not start during combat or with an enemy in sight, and starts once the field is clear.
- [ ] Task 5: summons: with Elara in the party, `ED#E2Friend` 8 and `ED#E2Quest` 0, entering an Athkatla exterior (AR0020, AR0300, AR0400, AR0500, AR0700, AR0900, AR1000) brings Page Tomas (ED#MSGR) in from off screen; he talks to the player, Elara answers; afterwards `ED#E2Quest` = 1, the journal has "The order's summons", he walks out of the area, and friendship talk 6 does not start at once (the talk timer was restarted). Not in AR0903 or interiors; never twice.
- [ ] Task 5: the page never appears while Elara is out of the party; dismissing her while he is walking up makes him leave; once she rejoins in an Athkatla exterior a new page comes.
- [ ] Task 5: entering AR0903 with `ED#E2Quest` 1 and Elara in the party creates Ser Aldric Vane at [1960.620] beside the Prelate (open floor, not inside furniture); walking up to the Prelate starts the hearing. With Elara out of the party or dead the hearing does not start and `ED#E2Quest` stays 1; it starts once she is back in the party in AR0903.
- [ ] Task 5: score boundaries, set with `C:ReputationSet` before walking up (no Keldorn, no `PaladinOrder`): Reputation 14 + one calm reply, the rest neutral, wins (2+1 = 3, exactly 3 → `ED#E2Quest` 2). Reputation 13 + one calm reply falls (1+1 = 2). Reputation 10 + two calm replies wins (exactly 3); Reputation 10 + one calm reply falls. Reputation 9 + three calm replies wins (exactly 3); Reputation 9 + a threatening reply falls. Check `ED#E2Score` after each with the console (`C:GetGlobal`) against the rule.
- [ ] Task 5: Keldorn in the party adds 1 (Reputation 10 + one calm reply now wins) and he speaks in the hearing (after Ser Aldric's first retort, and in the judgment); with `C:SetGlobal("PaladinOrder","GLOBAL",1)` the "I am a knight of this order" reply appears and the Prelate answers it; with both Keldorn and `PaladinOrder` 1 the bonus is still only 1.
- [ ] Task 5: with `C:SetGlobal("ED#E2RomActive","GLOBAL",1)` Ser Aldric's charge mentions the romance ("bewitched by Bhaal's blood") and Elara answers it twice; with 0 neither line appears. The Prelate's line on the city's opinion matches Reputation (14+, 10-13, below 10).
- [ ] Task 5: fall: after a lost hearing Elara is still in the party, the record screen shows Fallen Paladin, her innates and Bless are gone; after save/reload this still holds (her CRE in the save has flags bit 0x200; `FallenPaladin("ED#E2")` is true). After a won hearing she is unchanged. In both cases Ser Aldric walks out of the hall and nobody turns hostile.
- [ ] Task 5: dismissing Elara after the fall offers "wait in the Temple District", not the order's hall.
- [ ] Task 5: aftermath: with `ed_bg2_quest_delay` / `ed_bg2_talk_delay` lowered, the three aftermath talks play in order (`ED#E2After` 1,3,5 when ready, 6 at the end), the won set for `ED#E2Quest` 2 and the fallen set for 3, before any further friendship talk; Keldorn adds one closing line to each when he is in the party.
- [ ] Task 6 (Task 5 fix 4a): with `ED#E2Quest` 1, killing Ser Aldric (ED#ACCU) in AR0903 before the hearing sets `ED#E2Quest` 2 and `ED#E2After` 6, Elara stays a paladin, says her one line about his death once combat is over, and the journal entry closes ("Ser Aldric Vane is dead..."); no aftermath talks follow. If he is removed without dying (`C:ActionOverride("ED#ACCU",DestroySelf())` while in AR0903), leaving and re-entering the hall with Elara creates him again at [1960.620].
- [ ] Task 6 (Task 5 fix 4b): with `ED#E2Quest` 0 and `ED#E2Friend` 8, enter an Athkatla exterior and leave it before Page Tomas reaches the party; in another exterior no second page appears for about 3 real minutes (`ED#E2PageSent` 1), then one does. Returning to the first exterior, the old page either delivers the summons (if still undelivered) or walks out; never two pages talking.
- [ ] Task 6: romance start: friendship talk 1 offers "Say them aloud, then. I could listen to you all night, Elara." for any player character (try a female and a non-human PC) while no vanilla romance is committed; choosing it sets `ED#E2RomActive` 1 and `ED#E2Friend` 2. With `C:SetGlobal("AerieRomanceActive","GLOBAL",2)` before talk 1 the reply is not offered; with `AerieRomanceActive` 1 (vanilla's "possible") it still is.
- [ ] Task 6: with `ed_bg2_talk_delay` = 60, romance talks 1-13 play in order about a minute apart (`ED#E2Rom` 1,3,...,25 when ready), before any further friendship talk; no talk starts in combat or with an enemy in sight. With `ED#E2Rom` 26 and `ED#E2Quest` 0 or 1 talk 14 does not come (friendship talks play instead); after `C:SetGlobal("ED#E2Quest","GLOBAL",2)` (and `ED#E2After` 6) talks 14-18 play in order and `ED#E2Rom` ends at 36.
- [ ] Task 6: talk 14 (the invitation): "(Take her hand.)" and "Are you sure, Elara?" fade the screen to black and back with no explicit text, and `ED#E2Rom` becomes 28; "Not tonight." sets it to 26 (the return of the invitation is checked in the Task 7 fix line below). Elara is not stuck afterwards (she moves and fights normally).
- [ ] Task 6: closing lines: talks 1-6 and 15-18 give the paladin line with `ED#E2Quest` 2 and the fallen line with 3 (talk 14's opening also changes); talks 7-13 give the before / won / fallen lines with `ED#E2Quest` 0-1, 2 and 3.
- [ ] Task 6: in each of talks 1-6 the last reply ends the romance kindly: `ED#E2RomActive` 2, no more romance talks, friendship talks continue.
- [ ] Task 6: withdrawal: mid-romance (`ED#E2RomActive` 1) `C:SetGlobal("AerieRomanceActive","GLOBAL",1)` changes nothing; `C:SetGlobal("AerieRomanceActive","GLOBAL",2)` makes Elara say her withdrawal line once (`ED#E2RomActive` 3, `ED#E2RomBye` 2); `AerieRomanceActive` is unchanged; no further romance talk; friendship talks continue. Repeat with a romance talk ready (`ED#E2Rom` odd): it becomes even and does not play.
- [ ] Task 6: dismissing and re-recruiting Elara mid-romance keeps `ED#E2Rom` and `ED#E2RomActive`; a romance talk ready when she left plays once she is back; she never leaves the party because of the romance.
- [ ] Task 6 (fix): with `ED#E2Quest` 1, killing Prelate Wessalen (HPRELATE) before the hearing sets `ED#E2Quest` 2 and `ED#E2After` 6, Elara stays a paladin, says her one line about his death once combat is over, the journal entry closes ("Prelate Wessalen is dead..."), Ser Aldric (if present) walks out, and no aftermath talks follow.
- [ ] Task 7 (Task 6 fix 3a): talk 14 "Not tonight." sets `ED#E2Rom` 26 and `ED#E2RomWait` 1; at the next delay a friendship talk plays (if one is left, `ED#E2Friend` < 20), and only at the delay after it does the invitation return. With `ED#E2Friend` 20 the invitation returns after two delays. The third reply "Elara... I would rather we stayed as we are." plays her kind answer, sets `ED#E2RomActive` 2 and `ED#E2Rom` 28; no more romance talks, friendship talks continue.
- [ ] Task 7 (Task 6 fix 3c): with `ED#E2Quest` 1 and Prelate Wessalen dead (`C:ActionOverride("hprelate",Kill(Myself))` before entering AR0903 with Elara, or kill him there), Ser Aldric is not created in the hall; the Prelate-death ending plays.
- [ ] Task 7: Keldorn banters: with Elara and Keldorn in the party (`C:SetGlobal("ED#E2BKeldorn1","GLOBAL",0)`, wait or rest for banters), Keldorn opens "Squire Dawnshield..." (`ED#E2BKeldorn1` 1); later Elara opens "You have a family in the city" (`ED#E2BKeldorn2` 1). With `ED#E2Quest` 2 (and `ED#E2AccuDead`/`ED#E2PrelateDead` 0) Keldorn's "I have been thinking on your hearing" plays the won lines; with 3 the fallen lines (`ED#E2BKeldorn3` 1). Each plays once.
- [ ] Task 7: one banter each with Jaheira, Minsc, Imoen (after Spellhold), Aerie, Anomen (before his knighthood, Elara not fallen), Viconia and Edwin plays once (`ED#E2B<Name>` 1); Imoen's third line changes with `ED#E2Quest` 3; Viconia adds two lines with `ED#E2RomActive` 1.
- [ ] Final review fix 1: with `ED#E2Rom` 26, `ED#E2RomActive` 1, `ED#E2Quest` 2 and `ED#E2After` 6, once the timer raises `ED#E2Rom` to 27 talk 14 does not start while walking around or when clicking on Elara (the invitation does not play), and no other talk starts; after a completed rest it starts at once, set before dawn (try a rest in the open and one in an inn room). "Not tonight" and "stay as we are" still work as above, and `ED#E2RomNight` is 0 after each reply.
- [ ] Final review fix 4: with `ED#E2Quest` 0 and `ED#E2Friend` 8, kill Prelate Wessalen (`C:ActionOverride("hprelate",Kill(Myself))`) before the page comes: entering an Athkatla exterior brings no page; `ED#E2Quest` becomes 2, `ED#E2After` 6, Elara says her one line about his death (no journal entry), and friendship talks 6-10 follow. With the Prelate alive the page still comes.
- [ ] Final review fix 5: with Keldorn in the party but unable to speak when the hearing opens (any state that fails `IsValidForPartyDialogue`, for example asleep or held), `ED#E2Score` gets no +1 for him and he has no lines; with Keldorn able to speak he adds 1 and speaks.
- [ ] Task 7: interjections (teleport with `C:MoveToPointObject`/`CLUAConsole:MoveToArea` and set the vanilla globals named in bg2/dlg/interjections.d): Gaelan Bayle's 20,000 gold line (GAELAN 26) is followed by Elara's line and then his normal replies (`ED#E2I2` 1); Bodhi's greeting (BODHI 0) is followed by Elara's warning and Bodhi's conversation continues (`ED#E2I1` 1). Neither plays again on a second talk, nor when Elara is out of the party.

## Before a public release

- Register the `ED#` prefix on the Gibberlings3 prefix list.
- Play through the BG2:EE checklist above and tick it.
- Compare her armour, skin and hair colours in-game against the portrait.
