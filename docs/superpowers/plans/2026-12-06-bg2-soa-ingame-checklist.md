# In-game checklist

Checks for v0.2.0 that need the game itself. Task 8 folds them into DEVELOPMENT.md.

- [ ] Task 2: Elara stands at AR0903 [1150.1000] facing east on open floor, not inside a statue or wall; the Temple District wait point AR0900 [3150.3350] is walkable and reachable (walkability was inferred from search-map indices).
- [ ] Task 3: on a new SoA game, entering AR0903 creates exactly one Elara at [1150.1000] facing the Guardian of Torm statue; after save/reload and leaving and re-entering the hall there is still only one.
- [ ] Task 3: the reunion reply ("We travelled together on the Sword Coast") plays the reunion lines and ends in a join offer; accepting recruits her (`ED#E2Reunion` = 1).
- [ ] Task 3: the first-meeting reply plays the introduction and recruits her; the rude reply ends the talk, and talking to her again offers recruitment; declining lets her wait and she can be talked to again.
- [ ] Task 3: in the party she shows the BG1 portraits, the FEMALE voice, level 9 Paladin, 68 HP, Dawn's Promise equipped, Plate Mail, Large Shield, Helmet, 3 Potions of Extra Healing, Bless memorized and the innates (Lay on Hands 1, Detect Evil 12, Protection from Evil 9).
- [ ] Task 3: dismissal: "stay" keeps her; "wait here" leaves her in place; "go back to the order's hall" moves her to AR0903 [1150.1000]; talking to her rejoins her. With `C:SetGlobal("ED#E2Quest","GLOBAL",3)` the hall option is replaced by "wait in the Temple District" and she appears at AR0900 [3150.3350]. With `C:SetGlobal("Chapter","GLOBAL",4)` "wait here" is not offered. Only `ED#E2KickedOut` changes.
- [ ] Task 3: PDIALOG.2DA row without the 25* columns works: dismissing and re-recruiting Elara uses ED#E2P; Bless is castable; kit field 0 shows "Paladin" on the record screen.
- [ ] Task 4: with `ed_bg2_talk_delay` = 60 (lib/config.tpa), friendship talks 1-5 play in order about a minute apart once Elara has joined (`ED#E2Friend` 1,3,5,7,9 when ready, 10 after talk 5); no talk starts in combat, with an enemy in sight, or while Elara or the player cannot talk.
- [ ] Task 4: with `ED#E2Friend` at 10 and `ED#E2Quest` 0 no talk plays; after `C:SetGlobal("ED#E2Quest","GLOBAL",1)` talks 6-10 play in order and `ED#E2Friend` ends at 20; after that no further friendship talk starts.
- [ ] Task 4: dismissing and re-recruiting Elara mid-track keeps `ED#E2Friend`; a talk that was ready when she left plays once she is back.
- [ ] Task 4: closing lines: talks 1-5 give the paladin line with `ED#E2Quest` 0-2 and the fallen line with 3; talks 6-10 give the summoned, won and fallen lines with 1, 2 and 3. Talk 5 offers the "road north" reply only with `ED#E2Reunion` = 1. Talk 3's "Not now, Elara." skips the talk and still advances the counter.
- [ ] Task 4: `C:SetGlobal("ED#E2Rom","GLOBAL",1)` (a fake ready romance talk) stops the friendship counter from rising when the timer expires; setting it back to 0 lets it rise again.
- [ ] Task 4: a ready talk does not start during combat or with an enemy in sight, and starts once the field is clear.
