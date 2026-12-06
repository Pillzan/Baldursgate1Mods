# In-game checklist

Checks for v0.2.0 that need the game itself. Task 8 folds them into DEVELOPMENT.md.

- [ ] Task 2: Elara stands at AR0903 [1150.1000] facing east on open floor, not inside a statue or wall; the Temple District wait point AR0900 [3150.3350] is walkable and reachable (walkability was inferred from search-map indices).
- [ ] Task 3: on a new SoA game, entering AR0903 creates exactly one Elara at [1150.1000] facing the Guardian of Torm statue; after save/reload and leaving and re-entering the hall there is still only one.
- [ ] Task 3: the reunion reply ("We travelled together on the Sword Coast") plays the reunion lines and ends in a join offer; accepting recruits her (`ED#E2Reunion` = 1).
- [ ] Task 3: the first-meeting reply plays the introduction and recruits her; the rude reply ends the talk, and talking to her again offers recruitment; declining lets her wait and she can be talked to again.
- [ ] Task 3: in the party she shows the BG1 portraits, the FEMALE voice, level 9 Paladin, 68 HP, Dawn's Promise equipped, Plate Mail, Large Shield, Helmet, 3 Potions of Extra Healing, Bless memorized and the innates (Lay on Hands 1, Detect Evil 12, Protection from Evil 9).
- [ ] Task 3: dismissal: "stay" keeps her; "wait here" leaves her in place; "go back to the order's hall" moves her to AR0903 [1150.1000]; talking to her rejoins her. With `C:SetGlobal("ED#E2Quest","GLOBAL",3)` the hall option is replaced by "wait in the Temple District" and she appears at AR0900 [3150.3350]. With `C:SetGlobal("Chapter","GLOBAL",4)` "wait here" is not offered. Only `ED#E2KickedOut` changes.
- [ ] Task 3: PDIALOG.2DA row without the 25* columns works: dismissing and re-recruiting Elara uses ED#E2P; Bless is castable; kit field 0 shows "Paladin" on the record screen.
