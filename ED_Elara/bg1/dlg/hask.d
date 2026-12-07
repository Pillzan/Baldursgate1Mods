// Corvin Hask (ED#HASK.DLG), act 1 of the caravan quest. He waits in Peldvale
// (AR2400, created by bg1/baf/hideout.baf) and starts this dialogue himself
// when he sees the party (bg1/baf/hask.baf). Needs ED#ELARJ (ED#ELARA.d).
//
// He recognises Elara and confesses that a man in Amn paid for the ambush
// before the choice, in every branch. The choice sets ED#E1Hask:
//   1 kill      Hask turns hostile; his men follow (bg1/baf/haskm.baf)
//   2 Fist      his men fight, he surrenders; ReputationInc(1)
//   3 spare     Elara objects, then accepts; his men fight anyway
// On 2 and 3 he leaves the area once his men are dead (hask.baf). Elara's
// closing words are in bg1/dlg/quest.d. Text: bg1_quest.tra @540-@599.

BEGIN ~ED#HASK~

// --- Opening: he knows Elara's face ------------------------------------------
CHAIN IF ~Global("ED#E1Hask","GLOBAL",0)
IsValidForPartyDialogue("ED#ELARA")~ THEN ~ED#HASK~ h_open
  @542
  == ~ED#ELARJ~ @543
  == ~ED#HASK~ @544
END
  IF ~~ THEN REPLY @545 EXTERN ~ED#HASK~ h_confess
  IF ~~ THEN REPLY @546 EXTERN ~ED#HASK~ h_confess

// --- The confession, then Elara, then the choice -----------------------------
CHAIN ~ED#HASK~ h_confess
  @548
  = @549
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA")~ THEN @550
END
  IF ~!NumDeadGT("ED#HASKM",3)~ THEN REPLY @551 EXTERN ~ED#HASK~ h_kill
  IF ~NumDeadGT("ED#HASKM",3)~ THEN REPLY @551 EXTERN ~ED#HASK~ h_kill_nomen
  IF ~!NumDeadGT("ED#HASKM",3)~ THEN REPLY @552 EXTERN ~ED#HASK~ h_fist
  IF ~NumDeadGT("ED#HASKM",3)~ THEN REPLY @552 EXTERN ~ED#HASK~ h_fist_nomen
  IF ~IsValidForPartyDialogue("ED#ELARA")~ THEN REPLY @553 EXTERN ~ED#ELARJ~ h_spare
  IF ~!IsValidForPartyDialogue("ED#ELARA") !NumDeadGT("ED#HASKM",3)~ THEN REPLY @553 EXTERN ~ED#HASK~ h_spare_go
  IF ~!IsValidForPartyDialogue("ED#ELARA") NumDeadGT("ED#HASKM",3)~ THEN REPLY @553 EXTERN ~ED#HASK~ h_spare_go_nomen

// --- Spare: Elara objects, then accepts --------------------------------------
CHAIN ~ED#ELARJ~ h_spare
  @556
  == ~ED#HASK~ @557
  == ~ED#ELARJ~ @558
END
  IF ~!NumDeadGT("ED#HASKM",3)~ THEN EXTERN ~ED#HASK~ h_spare_go
  IF ~NumDeadGT("ED#HASKM",3)~ THEN EXTERN ~ED#HASK~ h_spare_go_nomen

APPEND ~ED#HASK~

// Opening when Elara cannot talk (the player clicks him without her).
IF ~Global("ED#E1Hask","GLOBAL",0)
!IsValidForPartyDialogue("ED#ELARA")~ THEN BEGIN h_open_alone
  SAY @547
  IF ~~ THEN REPLY @545 GOTO h_confess
  IF ~~ THEN REPLY @546 GOTO h_confess
END

// Talked to again after the choice.
IF ~Global("ED#E1Hask","GLOBAL",2)~ THEN BEGIN h_after_fist
  SAY @560
  IF ~~ THEN EXIT
END

IF ~Global("ED#E1Hask","GLOBAL",3)~ THEN BEGIN h_after_spare
  SAY @561
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN h_kill
  SAY @554
  IF ~~ THEN DO ~SetGlobal("ED#E1Hask","GLOBAL",1)
Enemy()~ EXIT
END

IF ~~ THEN BEGIN h_fist
  SAY @555
  IF ~~ THEN DO ~SetGlobal("ED#E1Hask","GLOBAL",2)
ReputationInc(1)~ EXIT
END

IF ~~ THEN BEGIN h_spare_go
  SAY @559
  IF ~~ THEN DO ~SetGlobal("ED#E1Hask","GLOBAL",3)~ EXIT
END

// The same three outcomes when the party has already killed all four of his
// men (they turn hostile on their own when attacked, haskm.baf): the lines
// do not describe men drawing steel.
IF ~~ THEN BEGIN h_kill_nomen
  SAY @562
  IF ~~ THEN DO ~SetGlobal("ED#E1Hask","GLOBAL",1)
Enemy()~ EXIT
END

IF ~~ THEN BEGIN h_fist_nomen
  SAY @563
  IF ~~ THEN DO ~SetGlobal("ED#E1Hask","GLOBAL",2)
ReputationInc(1)~ EXIT
END

IF ~~ THEN BEGIN h_spare_go_nomen
  SAY @564
  IF ~~ THEN DO ~SetGlobal("ED#E1Hask","GLOBAL",3)~ EXIT
END

END
