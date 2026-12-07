// Ammon Varrel (ED#VARR.DLG), act 2 of the caravan quest. He waits in his
// warehouse in the Docks (AR0318, created by bg2/baf/warehouse.baf) and starts
// this dialogue himself when he sees the party (bg2/baf/varrel.baf). Needs
// ED#E2J (bg2/dlg/ED#E2.d). Text: bg2_caravan.tra @3400-@3469.
//
// He offers gold for Elara's silence. Before the choice Elara says one line
// that depends on what became of Corvin Hask (ED#E2Hask 1-5). The player's
// reply sets ED#E2Varrel:
//   1 kill       Varrel turns hostile; his men follow (bg2/baf/varrelm.baf)
//   2 guard      his men fight, he gives himself up and leaves once they are
//                dead (bg2/baf/varrel.baf); ReputationInc(1)
//   3 spare      Elara objects, then accepts; he hands over the shield, and he
//                and his men leave without a fight
// The shield itself (ED#BULWK) is given only by Elara's close in ED#E2J
// (bg2/dlg/caravan.d), in every outcome; his outcome-3 line only describes
// handing it over. Every line of Elara's here needs IsValidForPartyDialogue.

BEGIN ~ED#VARR~

// --- Opening: he knows of the paladin from the toll house -------------------
CHAIN IF ~Global("ED#E2Varrel","GLOBAL",0)
IsValidForPartyDialogue("%ed_dv%")~ THEN ~ED#VARR~ v_open
  @3401
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3402
  == ~ED#VARR~ @3403
END
  IF ~~ THEN REPLY @3404 EXTERN ~ED#VARR~ v_offer
  IF ~~ THEN REPLY @3405 EXTERN ~ED#VARR~ v_offer

// --- Elara before the choice: one line per ED#E2Hask --------------------------
CHAIN ~ED#E2J~ ed_v_hask1
  @3412
EXTERN ~ED#VARR~ v_choice

CHAIN ~ED#E2J~ ed_v_hask2
  @3413
EXTERN ~ED#VARR~ v_choice

CHAIN ~ED#E2J~ ed_v_hask3
  @3414
EXTERN ~ED#VARR~ v_choice

CHAIN ~ED#E2J~ ed_v_hask4
  @3415
EXTERN ~ED#VARR~ v_choice

CHAIN ~ED#E2J~ ed_v_hask5
  @3416
EXTERN ~ED#VARR~ v_choice

// --- Spare: Elara objects, then accepts; he hands the shield over -----------
CHAIN ~ED#E2J~ ed_v_spare
  @3425
END
  IF ~!NumDeadGT("ED#VARRM",4)~ THEN EXTERN ~ED#VARR~ v_spare_give
  IF ~NumDeadGT("ED#VARRM",4)~ THEN EXTERN ~ED#VARR~ v_spare_give_nomen

APPEND ~ED#VARR~

// Opening when Elara cannot talk (the player clicks him without her).
IF ~Global("ED#E2Varrel","GLOBAL",0)
!IsValidForPartyDialogue("%ed_dv%")~ THEN BEGIN v_open_alone
  SAY @3406
  IF ~~ THEN REPLY @3404 GOTO v_offer
  IF ~~ THEN REPLY @3405 GOTO v_offer
END

// The buy-off, then Elara's line (mutually exclusive transitions).
IF ~~ THEN BEGIN v_offer
  SAY @3410 = @3411
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Hask","GLOBAL",1)~ THEN EXTERN ~ED#E2J~ ed_v_hask1
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Hask","GLOBAL",2)~ THEN EXTERN ~ED#E2J~ ed_v_hask2
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Hask","GLOBAL",3)~ THEN EXTERN ~ED#E2J~ ed_v_hask3
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Hask","GLOBAL",4)~ THEN EXTERN ~ED#E2J~ ed_v_hask4
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Hask","GLOBAL",5)~ THEN EXTERN ~ED#E2J~ ed_v_hask5
  // No Hask outcome on record (not possible once the lead was heard), or
  // Elara cannot talk: straight to the choice.
  IF ~IsValidForPartyDialogue("%ed_dv%") OR(2) !GlobalGT("ED#E2Hask","GLOBAL",0) GlobalGT("ED#E2Hask","GLOBAL",5)~ THEN GOTO v_choice
  IF ~!IsValidForPartyDialogue("%ed_dv%")~ THEN GOTO v_choice
END

// The choice: every reply sets ED#E2Varrel.
IF ~~ THEN BEGIN v_choice
  SAY @3418
  IF ~!NumDeadGT("ED#VARRM",4)~ THEN REPLY @3420 DO ~SetGlobal("ED#E2Varrel","GLOBAL",1)~ GOTO v_kill
  IF ~NumDeadGT("ED#VARRM",4)~ THEN REPLY @3420 DO ~SetGlobal("ED#E2Varrel","GLOBAL",1)~ GOTO v_kill_nomen
  IF ~!NumDeadGT("ED#VARRM",4)~ THEN REPLY @3421 DO ~SetGlobal("ED#E2Varrel","GLOBAL",2)~ GOTO v_guard
  IF ~NumDeadGT("ED#VARRM",4)~ THEN REPLY @3421 DO ~SetGlobal("ED#E2Varrel","GLOBAL",2)~ GOTO v_guard_nomen
  IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN REPLY @3422 DO ~SetGlobal("ED#E2Varrel","GLOBAL",3)~ EXTERN ~ED#E2J~ ed_v_spare
  IF ~!IsValidForPartyDialogue("%ed_dv%") !NumDeadGT("ED#VARRM",4)~ THEN REPLY @3422 DO ~SetGlobal("ED#E2Varrel","GLOBAL",3)~ GOTO v_spare_go
  IF ~!IsValidForPartyDialogue("%ed_dv%") NumDeadGT("ED#VARRM",4)~ THEN REPLY @3422 DO ~SetGlobal("ED#E2Varrel","GLOBAL",3)~ GOTO v_spare_go_nomen
END

IF ~~ THEN BEGIN v_kill
  SAY @3423
  IF ~~ THEN DO ~Enemy()~ EXIT
END

IF ~~ THEN BEGIN v_guard
  SAY @3424
  IF ~~ THEN DO ~ReputationInc(1)~ EXIT
END

// Spared, Elara present: he hands the shield to her.
IF ~~ THEN BEGIN v_spare_give
  SAY @3426
  IF ~~ THEN EXIT
END

// The outcomes when the party has already killed all five of his men (they
// turn hostile on their own when attacked, varrelm.baf): the lines do not
// describe men he can call off or send in.
IF ~~ THEN BEGIN v_kill_nomen
  SAY @3432
  IF ~~ THEN DO ~Enemy()~ EXIT
END

IF ~~ THEN BEGIN v_guard_nomen
  SAY @3433
  IF ~~ THEN DO ~ReputationInc(1)~ EXIT
END

IF ~~ THEN BEGIN v_spare_give_nomen
  SAY @3434
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN v_spare_go_nomen
  SAY @3435
  IF ~~ THEN EXIT
END

// Spared while Elara cannot talk: he leaves the shield for her.
IF ~~ THEN BEGIN v_spare_go
  SAY @3427
  IF ~~ THEN EXIT
END

// Talked to again after the choice.
IF ~Global("ED#E2Varrel","GLOBAL",2)~ THEN BEGIN v_after_guard
  SAY @3428
  IF ~~ THEN EXIT
END

IF ~Global("ED#E2Varrel","GLOBAL",3)~ THEN BEGIN v_after_spare
  SAY @3429
  IF ~~ THEN EXIT
END

END
