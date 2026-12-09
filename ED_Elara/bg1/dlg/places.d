// Elara's four place dialogues, appended to ED#ELARJ (text: bg1_places.tra
// @9600-@9679). Started by bg1/baf/ED#ELARA.baf: a raise block sets ED#WD<Name>
// to 1 on the first visit of the place, a start block runs StartDialogueNoSet(Player1)
// once it is safe to talk (and she is still there). Every way through a dialogue sets
// ED#WD<Name> to 2 on the first transition (so it never plays twice, even if the
// player closes the window) and restarts ED#WDTimer (%ed_wd_gap2% seconds), so no
// other place dialogue follows at once.
//
//   ED#WDCatacomb  Candlekeep catacombs, after the arrest (Chapter 6)
//   ED#WDUndercity the Undercity, near Sarevok (Chapter 7)
//   ED#WDUlgoth    Ulgoth's Beard
//   ED#WDIsle      Balduran's Isle
//   0 not yet, 1 ready, 2 done
//
// Each start state carries the BG1 gates (CHAPTER below 8, SOD_fromimport 0) and its
// chapter gate: a player who clicks her uses this file directly. These dialogues
// never touch ED#ElaraTalk, ED#ElaraTalkB, ED#ElaraTalkC, ED#ElaraFlirt or
// ED#ElaraFlirtEnd and no reply is a flirt. Compiled with EVALUATE_BUFFER.

APPEND ~ED#ELARJ~

// --- the Candlekeep catacombs ---
IF ~Global("ED#WDCatacomb","GLOBAL",1) Global("CHAPTER","GLOBAL",6) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_catacomb
  SAY @9600
  IF ~~ THEN REPLY @9601 DO ~SetGlobal("ED#WDCatacomb","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_catacomb_a
  IF ~~ THEN REPLY @9602 DO ~SetGlobal("ED#WDCatacomb","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_catacomb_b
  IF ~~ THEN REPLY @9603 DO ~SetGlobal("ED#WDCatacomb","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_catacomb_c
END

IF ~~ THEN BEGIN wd_catacomb_a
  SAY @9604
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_catacomb_b
  SAY @9605
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_catacomb_c
  SAY @9606
  IF ~~ THEN EXIT
END

// --- the Undercity ---
IF ~Global("ED#WDUndercity","GLOBAL",1) Global("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_undercity
  SAY @9620
  IF ~~ THEN REPLY @9621 DO ~SetGlobal("ED#WDUndercity","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_undercity_a
  IF ~~ THEN REPLY @9622 DO ~SetGlobal("ED#WDUndercity","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_undercity_b
  IF ~~ THEN REPLY @9623 DO ~SetGlobal("ED#WDUndercity","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_undercity_c
END

IF ~~ THEN BEGIN wd_undercity_a
  SAY @9624
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_undercity_b
  SAY @9625
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_undercity_c
  SAY @9626
  IF ~~ THEN EXIT
END

// --- Ulgoth's Beard ---
IF ~Global("ED#WDUlgoth","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_ulgoth
  SAY @9640
  IF ~~ THEN REPLY @9641 DO ~SetGlobal("ED#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_ulgoth_a
  IF ~~ THEN REPLY @9642 DO ~SetGlobal("ED#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_ulgoth_b
  IF ~~ THEN REPLY @9643 DO ~SetGlobal("ED#WDUlgoth","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_ulgoth_c
END

IF ~~ THEN BEGIN wd_ulgoth_a
  SAY @9644
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_ulgoth_b
  SAY @9645
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_ulgoth_c
  SAY @9646
  IF ~~ THEN EXIT
END

// --- Balduran's Isle ---
IF ~Global("ED#WDIsle","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN wd_isle
  SAY @9660
  IF ~~ THEN REPLY @9661 DO ~SetGlobal("ED#WDIsle","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_isle_a
  IF ~~ THEN REPLY @9662 DO ~SetGlobal("ED#WDIsle","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_isle_b
  IF ~~ THEN REPLY @9663 DO ~SetGlobal("ED#WDIsle","GLOBAL",2) RealSetGlobalTimer("ED#WDTimer","GLOBAL",%ed_wd_gap2%)~ GOTO wd_isle_c
END

IF ~~ THEN BEGIN wd_isle_a
  SAY @9664
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_isle_b
  SAY @9665
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN wd_isle_c
  SAY @9666
  IF ~~ THEN EXIT
END

END
