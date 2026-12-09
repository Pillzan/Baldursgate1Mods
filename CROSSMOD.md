# Elara Dawnshield: notes for other mods (crossmod)

This file is for modders who want to write content that involves Elara, for example a banter, a romance or an interjection from another companion. It describes the names you can rely on. The names are stable: a later version of Elara will not rename them.

## Which names exist where

Elara has one script name in every game and campaign, but her dialogue files differ per game. The table lists them as they are on disk **before `EET_end` runs**.

| | BG:EE (component 0) | BG2:EE (components 1, 2) | EET (component 3) |
|---|---|---|---|
| Script name | `ED#ELARA` | `ED#E2` | `ED#ELARA` in every campaign |
| First meeting, reunion | `ED#ELARA` | `ED#E2` | `ED#ELARA` (BG1), `ED#E2` (SoA) |
| Post (dismissed) | `ED#ELARP` | `ED#E2P` (SoA), `ED#E25P` (ToB) | all of these |
| Joined (talks, interjections) | `ED#ELARJ` | `ED#E2J` (SoA), `ED#E25J` (ToB) | all of these |
| Banter | `ED#ELARB` | `ED#E2B` (SoA), `ED#E25B` (ToB) | all of these |

On BG:EE with Siege of Dragonspear merged, her SoD interjection states are in `ED#ELARJ`. On EET they are states of `ED#E2J` (her SoD join file there), added only on EET; they are not part of the names you can rely on, and nothing outside this mod should refer to them.

The creature resources are `ED#ELARA.CRE` (BG1), `ED#E2.CRE` (SoA) and `ED#E2T.CRE` (ToB, if she is summoned for the first time). On EET the script name of all of them is `ED#ELARA`, so `InParty("ED#ELARA")`, `Dead("ED#ELARA")` and `ActionOverride("ED#ELARA", ...)` work in every campaign. On BG2:EE (not EET) her script name is `ED#E2`.

## What `EET_end` does to the dialogue names

`EET_end` reads `CAMPAIGN.2DA` and merges the join dialogues that share a script name into the first one it finds, which for Elara is `ED#E2J`:

- `ED#ELARJ` and `ED#E25J` are appended to `ED#E2J`, each once.
- The join column of the dialogue tables (`BGDIALOG`, `BDDIALOG`, `PDIALOG`, `25DIALOG`) and every transfer into the merged files are rewritten to point at `ED#E2J`.
- The banter tables (`BGBANTER`, `BDBANTER`, `INTERDIA`, `25BANTER`) are not rewritten: `EET_end` only adds a row for a script name that a table lacks, copied from another table. Elara has her own row in each (`ED#ELARB`, `ED#ELARB`, `ED#E2B`, `ED#E25B`), so her banter files keep their names.

So the names in the table are valid before `EET_end` runs, and only then. Your mod must install **before `EET_end`**. Then your `EXTERN`, `I_C_T`, `CHAIN` and `ADD_TRANS_TARGET` references to `ED#ELARJ` and `ED#E25J` are rewritten together with ours. Reach BG1 content through `ED#ELARJ`, never through `ED#E2J`: after the merge, its states sit in `ED#E2J` under other numbers. The state numbers of `ED#E2J`'s own SoA states stay as they are, so references to those are stable.

Elara's own component 3 refuses to install if `EET_end` is already installed.

## Globals you can read

All globals use the `GLOBAL` scope. Read them, do not write them.

| Global | Game | Meaning |
|---|---|---|
| `ED#ElaraSpawned` | BG1 | 1 once she has been created in the Friendly Arm Inn temple |
| `ED#ElaraMet` | BG1 | 1 after the first conversation |
| `ED#ElaraKickedOut` | BG1, SoD | 1 while she is dismissed and waiting |
| `ED#ElaraTalk` | BG1 | Friendship talk counter: even = waiting, odd = a talk is ready, 16 = all done |
| `ED#ElaraTalk9` | BG1 | Talk 9 (Chapter 7, the Bhaal reveal): 0 not ready, 1 ready, 2 done |
| `ED#ElaraTalkTimerStarted` | BG1 | 1 = she has joined the party at least once (BG1 Elara). Set to 1 on her first pass in the party, never reset. Stable: Isolde's and Evelyn's talks about her read it as "has joined". Read it, do not write it |
| `ED#ElaraTalkB` | BG1 | Her eight talks of v0.14.0, beside `ED#ElaraTalk`: even = waiting, odd = a talk is ready, 16 = all eight done. Talk n is ready at 2n-1. The same talk timer as `ED#ElaraTalk` |
| `ED#ElaraFlirt` | BG1 | Flirt replies the player picked in her talks: 0-4 |
| `ED#ElaraFlirtTalk` | BG1 | Her four flirt conversations of v0.14.0: even = waiting, odd = one is ready (conversation n at 2n-1), 8 = all four done. It is not a count of flirt replies; `ED#ElaraFlirt` stays 0-4 and keeps its meaning |
| `ED#ElaraFlirt2` | BG1 | Times the player kept the flirt going in those conversations (once per conversation, not in the fourth): 0-3. A second flirt counter, so `ED#ElaraFlirt` can stay 0-4. A seed for later games; nothing in BG1 reads it. Read it, do not write it |
| `ED#ElaraFlirtEnd` | BG1 | The BG1 flirt track: 0 not reached, 1 confirmed (she took the player's hand), 2 kept as friendship. On EET it is still set in SoD, SoA and ToB |
| `ED#SoDFlirt` | SoD | 1 once her SoD follow-up to the flirt track has played |
| `ED#E1Quest` | BG1 | Her quest, act 1: 0 none, 1 lead given, 2 done |
| `ED#E1Hask` | BG1 | Outcome: 0 none yet, 1 killed, 2 handed to the Flaming Fist, 3 spared |
| `ED#E1Step` | BG1 | Progress of the expanded quest, before the camp: 0 none, 1 hook heard (journal open, Chapter 3), 2 the cache in Lion's Way cleared, 3 the meeting place at High Hedge cleared. The camp and Peldvale never require it. Internal helpers such as `ED#E1Recall` and the `ED#E1Say*` flags are not part of the contract |
| `ED#E1Athkatla` | BG1 | The epilogue after the caravan quest, the man from Athkatla (Chapter 5 on): 0 none, 1 started (three leads in Baldur's Gate), 2 the mercenaries' hideout is known, 3 the mercenaries are dead, 4 the widow is done |
| `ED#E1Ring` | BG1 | What the party did with Oren Talvesk's signet ring at the end of the epilogue: 1 returned to his widow, 0 kept. Only meaningful once `ED#E1Athkatla` is 4 |
| `ED#SoDMet` | SoD | 1 after the reunion in SoD, or if she was in the party when SoD began |
| `ED#SoDMoved` | SoD | 0 not placed, 1 Ducal Palace, 2-4 the camp where she was sent or waits |
| `ED#EETParting` | EET | How she left the BG1/SoD party: 1 parted after BG1, 2 left behind in SoD, 3 with the party when SoD ended |
| `ED#E2Spawned` | SoA | 1 once `AR0903` has dealt with her: created, moved there, or found dead. On EET also set when ToB's pocket plane brings the Elara who exists |
| `ED#E2Reunion` | SoA, EET | 1 if she knows the player from before: on BG2:EE the player said they travelled with her in BG1; on EET it is also set when she was met in BG1/SoD |
| `ED#E2Met` | SoA | 1 after the first conversation in SoA |
| `ED#E2KickedOut` | SoA | 1 while she is dismissed |
| `ED#E2Friend` | SoA | Friendship counter: even = waiting, odd = talk ready, 10 = talks 1-5 done, 20 = all done |
| `ED#E2Rom` | SoA | Romance counter: even = waiting, odd = talk ready, 36 = all done |
| `ED#E2RomActive` | SoA | 0 not started, 1 active, 2 ended by the player (or, in ToB, by Isolde's rivalry choice, see below), 3 withdrawn (another romance became active) |
| `ED#E2Quest` | SoA | The hearing: 0 none, 1 summoned, 2 won, 3 lost |
| `ED#E2Vigil` | SoA, ToB | The knighting vigil after a won hearing: 0 not yet, 1 the talk (or the farewell, or talk 19f after a lost hearing) is ready, 2 away at the order's hall, 3 back, the return talk ready, 4 done, 9 talk 19f heard. While it is 2 she is not in the party (never lost: she returns, or waits at the hall until Chapter 6 or ToB) |
| `ED#E2VigilTimer` | SoA | Game-time timer, two days from her leaving. Internal; do not set it |
| `ED#E2Knight` | SoA, ToB | 1 once the vigil is over: she is Ser Elara (also set when ToB begins with her still away). Never 1 without `ED#E2Quest` 2 |
| `ED#E2RomSoul` | SoA | Romance plot talks 20 and 22 (the soul): 0 none, 1 talk 20 ready, 2 heard, 3 talk 22 ready, 4 heard. `ED#E2Rom` stays at 36 |
| `ED#E2RomFear` | SoA | Romance plot talks 21 and 23 (her fear): 0 none, 1 talk 21 ready, 2 heard, 3 talk 23 ready, 4 heard, 9 talk 21 skipped (Chapter 5 missed) |
| `ED#E2FearSkip` | SoA | 1 if talk 21 was skipped |
| `ED#E2RomEve` | SoA | Romance plot talk 24 (the eve of Suldanessellar): 0 none, 1 ready, 2 heard |
| `ED#E2SoulStance` | SoA | The player's stance in talk 20: 0 unset, 1 supportive, 2 cold |
| `ED#E2Caravan` | SoA | Her quest, act 2: 0 none, 8 done (see `DEVELOPMENT.md` for the steps in between) |
| `ED#E2Varrel` | SoA | Outcome: 0 none yet, 1 killed, 2 handed to the Council's guard, 3 spared for the shield |
| `ED#E2Summoned` | ToB | 0 never, 1 once the Fate Spirit has been asked to bring her, 2 met in ToB or in a ToB party (she can no longer be summoned) |
| `ED#E2Tob` | ToB | ToB friendship talk counter: odd = a talk is ready |
| `ED#E2TobRom` | ToB | ToB romance talk counter: odd = a talk is ready |
| `ED#E2Verdict` | ToB | The order's verdict: 1 ready, 2 read |
| `ED#E2TobCar` | ToB | Her quest, act 3: 0 none, 1 lead ready, 2 lead heard, 3 done, 4 ended unfinished |
| `ED#E2Coll` | ToB | Outcome: 0 not judged, 1 killed, 2 handed to Torm's temple, 3 let go |
| `ED#E2Letter` | SoA, ToB | Her letter to her father (v0.13.0): 0 not yet, 1 the talk is ready, 2 sent, 3 sent and her second-thoughts line has played, 9 never sent (set in ToB for a save that never wrote). 2 or 3 both mean she wrote |
| `ED#E2LetterTone` | SoA, ToB | What the player helped her say: 0 unset, 1 plain, 2 warm, 3 defiant |
| `ED#E2LetterWorry` | SoA | 0, 1 her second-thoughts line is ready, 2 played. Internal helper; do not set it |
| `ED#E2TobLetter` | ToB | The reply from Elturel: 0 not yet, 1 the courier (`ED#ELTM`) is in the world, 2 the letter is read, 3 her answer is ready, 4 closed |
| `ED#E2Lance` | ToB | "Ser Elara's First Command" (Chapter 8, Saradush, only for a knighted Elara): 0 not started, 1 lead accepted, 2 the fight is won and she declined the command (she stays with the party), 3 the player refused, 4 too late (Saradush fell) |
| `ED#E2LanceFight` | ToB | 0 not yet, 1 the soldiers fight, 2 they are dead |
| `ED#E2LanceAfter` | ToB | Her aftermath talk: 0, 1 ready, 2 heard |
| `ED#E2TobT1` to `ED#E2TobT4` | ToB | The four new ToB talks (soul, knight or fall, after the war, the quiet before the Throne): 0 not yet, 1 ready, 2 heard |

`ED#ElaraTalkB`, `ED#ElaraFlirtTalk` and `ED#ElaraFlirt2` (v0.14.0) are stable names with the ranges above. `ED#ElaraFlirt` stays 0-4 and `ED#ElaraFlirtEnd` stays 0-2: the new flirt conversations never write either of them, and never write `ED#ElaraTalk` or `ED#ElaraTalk9`. A mod that wants to start its own BG1 talk with her should wait while `ED#ElaraTalk` or `ED#ElaraTalkB` is odd, or `ED#ElaraFlirtTalk` is odd, as her own blocks do. Her internal helpers `ED#ElaraFTimer`, `ED#ElaraFTimerStarted` and `ED#ElaraF4Started` are not part of the contract. The two talks about Isolde and Evelyn (`ED#ElaraTalkB` 3 and 7) read `IS#Joined` and `EM#TalkTimerStarted` (both mean "has been in her party") and are skipped, not delayed, when those are 0.

One-time reactions and banters of v0.13.0 follow the same naming as before: `ED#E2RX1` to `ED#E2RX21` (SoA interjections), `ED#E25RX1` to `ED#E25RX10` (ToB), `ED#E2BJan`, `ED#E2BNalia`, `ED#E2BValygar`, `ED#E2BHaerDalis`, `ED#E2BCernd`, `ED#E2BKorgan` (SoA banters) and `ED#E25BImoen`, `ED#E25BKeldorn`, `ED#E25BViconia` (ToB banters). Each is 0 until played, then 1.

Resources added in v0.13.0 (ToB, component 2 and 3): `ED#ELTM` (the courier), `ED#LANC` (the captain), `ED#LANK` (his knights), `ED#REFU` (refugees), `ED#LANE` and `ED#LANA` (Yaga-Shura's soldiers; all six share the script name and death variable `ED#LANS`), with the scripts `ED#LANF.BCS` and `ED#LANM.BCS`; `AR5000.BCS` (Saradush) is patched, `BIMOEN25.DLG`, `BKELDO25.DLG` and `BVICON25.DLG` gain a banter each, and nine vanilla ToB dialogues (ten hooks) and twenty-one SoA hooks get one `I_C_T` each (lists in `tools/tests/bg2-files.txt` and `eet-files.txt`).

Global names of one-time banters and interjections follow `ED#ElaraB<Name>` / `ED#Elara<Name>` (BG1), `ED#E2B<Name>` / `ED#E2I1`-`ED#E2I8` (SoA) and `ED#SoDB<Name>` / `ED#SoDI1`-`ED#SoDI6` (SoD).

For the full list and what each value means, read the source: the `.d` and `.baf` files under `ED_Elara/bg1`, `bg2` and `tob`.

## Isolde's rivalry (Isolde Ashveil, IS_Isolde v0.6.0)

Isolde's mod may set `ED#E2RomActive` to 2 (the ToB choice between Elara and Isolde, or no answer before the final battle). That only happens while both romances are active and both women are in the party (at the Throne, for the no-answer case); the freeze on her ToB romance also holds only while both are in the party, and lifts when either leaves. Elara's epilogue then shows the friendship variant, as for any other value above 1.

Isolde's mod also changes `ED#E225.BCS` (installed after Elara's component):

- It adds two blocks on top of the script (`EXTEND_TOP`, `rivals_elara.baf`). The first sets `IS#RivFreeze` to 0 when Elara is in the party and Isolde is not (dismissed, dead, left; Isolde's own script does not run then). The second holds `ED#E2TobRom` while `IS#RivFreeze` is 1, rolling a ready talk back by one, like Elara's own block that drops a ready romance talk when `ED#E2RomActive` is above 1.
- It rewrites the script in place (decompile and compile again) so that her three `ED#E2TobRom` raise blocks also require `IS#RivFreeze` 0. The install stops if it does not find exactly three.

Elara's v0.13.0 ToB threads (the courier, the lance, the aftermath and the four new talks) each use their own ready flag and wait for the talk timer, not for `ED#E2TobRom`, so Isolde's three-block rewrite still finds exactly the three romance raise blocks. Isolde's mod can read `ED#E2Letter` 2 or 3 (not 9, which means never sent) and `ED#E2TobLetter` 2 or more to know she has written to or heard from her father, and `ED#E2Lance` to know how Saradush went for a knighted Elara. A mod that wants to start its own ToB talk should wait while `ED#E2TobLetter` is 1 or 3, or any of `ED#E2TobT1` to `ED#E2TobT4`, `ED#E2LanceAfter` is 1, or `ED#E2Letter` is 1, or `ED#E2LetterWorry` is 1 (SoA; a ready talk of hers), as her own blocks do.

It also appends dialogue to `ED#E2B.DLG`, `ED#E25B.DLG` and `ED#E25J.DLG` and puts a block on top of `AR6200.BCS`. Elara's mod does not need to do anything for this. If you change those resources, or the three raise blocks, tell Isolde's author. See Isolde's `CROSSMOD.md` for the globals (`IS#Riv*`).

## Optional mature romance dialogue

Component 4 adds scenes to Elara's joined dialogues ED#E2J and ED#E25J and override scripts ED#E2 and ED#E225. The shared scene reads Isolde's romance state and invitation 3, and checks both companions' party presence. It leaves Isolde's resources and the rivalry's globals alone. Install Elara before Isolde to keep the separate rivalry integration. Component 4 can recognise Isolde at runtime even when it was installed before her.

The base Throne of Bhaal romance sets ED#E2Stay to 1 only when the player accepts the night-before-the-Throne invitation. Component 4 uses it to offer the follow-up. Other mods should leave this marker and the ED#Mature globals alone.
