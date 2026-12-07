// Siege of Dragonspear: Elara's interjections in SoD scenes the party cannot
// miss. Compiled by lib/sod.tpa with EVALUATE_BUFFER. Her lines go into her
// SoD join file %ed_sod_join% (BDDIALOG.2DA row): ED#ELARJ on BG:EE, ED#E2J on
// EET (lib/eet.tpa explains why). Text in tra/english/sod.tra (@850-@855).
//
// INTERJECT_COPY_TRANS inserts her line after the state and copies the state's
// transitions, so the scene goes on unchanged; on a state with replies, she
// speaks before the player answers. Each plays once (ED#SoDI1-ED#SoDI6) and only
// while she is in the party and can talk. State numbers were read from the
// decompiled dialogues of BG:EE with SoD and of EET; they are the same on both.

// 1. Ducal Palace: Liia Jannath opens the dukes' briefing (bd0102).
I_C_T ~BDLIIA~ 9 ED#SoDI1
  == ~%ed_sod_join%~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA")~ THEN @850
END

// 2. Boareskyr Bridge (bd2000): after Bridgefort, Bence Duncan asks the hero to
//    lead the way across. Reached from both endings of the Bridgefort battle.
I_C_T ~BDBENCE~ 32 ED#SoDI2
  == ~%ed_sod_join%~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA")~ THEN @851
END

// 3. Coalition camp (bd3000): presented to the commanders, General Stonehand
//    throws the Bhaal symbol on Boareskyr Bridge at the hero.
I_C_T ~BDSTONEH~ 16 ED#SoDI3
  == ~%ed_sod_join%~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA")~ THEN @852
END

// 4. Caelar's parley before Dragonspear Castle (bd4000): "Join me!"
I_C_T ~BDCAELAR~ 46 ED#SoDI4
  == ~%ed_sod_join%~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA")~ THEN @853
END

// 5. Dragonspear's vault (bd4300): Hephernaan turns on Caelar and opens the
//    portal to Avernus with the hero's blood.
I_C_T ~BDHEPHER~ 16 ED#SoDI5
  == ~%ed_sod_join%~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA")~ THEN @854
END

// 6. Skie's death: Bence Duncan arrests the hero for her murder. State 68 is
//    reached at any reputation (67 leads to it; at reputation below 10 it opens
//    the talk), before the player answers.
I_C_T ~BDBENCE~ 68 ED#SoDI6
  == ~%ed_sod_join%~ IF ~InParty("ED#ELARA") IsValidForPartyDialogue("ED#ELARA")~ THEN @855
END
