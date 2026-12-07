// EET only: the caravan opener (act 2) when BG1 has already answered how it
// ended with Corvin Hask. Appended to ED#E2J; compiled in the same COMPILE as
// bg2/dlg/caravan.d (lib/bg2_caravan.tpa), so it can GOTO that file's states.
// Text: bg2_eet.tra.
//
// On EET BG1's ED#E1Hask (act 1, bg1/dlg/hask.d) is still set in SoA, so the
// opener does not ask the player (caravan.d's ed_c1_ask). This state carries a
// WEIGHT below caravan.d's ed_c1, which has the same trigger, so ed_c1 never
// runs on EET. ED#E2Hask is set from ED#E1Hask:
//   1 killed (ED#E1HaskMute 1: before he could speak)   -> 1
//   2 handed to the Flaming Fist                          -> 2
//   3 spared                                              -> 3
//   0 act 1 not done: she found him alone (ed_c1_alone)   -> 4
// ED#E2Hask 5 (the Fist caught him later) is not used on EET.

APPEND ~ED#E2J~

IF WEIGHT #-1 ~Global("ED#E2Caravan","GLOBAL",1)~ THEN BEGIN ed_c1_eet
  SAY @3200
  IF ~GlobalLT("ED#E2Friend","GLOBAL",10)~ THEN GOTO ed_c1_eet_retell
  IF ~GlobalGT("ED#E2Friend","GLOBAL",9) Global("ED#E1Hask","GLOBAL",1) !Global("ED#E1HaskMute","GLOBAL",1)~ THEN DO ~SetGlobal("ED#E2Hask","GLOBAL",1) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_eet_killed
  IF ~GlobalGT("ED#E2Friend","GLOBAL",9) Global("ED#E1Hask","GLOBAL",1) Global("ED#E1HaskMute","GLOBAL",1)~ THEN DO ~SetGlobal("ED#E2Hask","GLOBAL",1) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_eet_killed_mute
  IF ~GlobalGT("ED#E2Friend","GLOBAL",9) Global("ED#E1Hask","GLOBAL",2)~ THEN DO ~SetGlobal("ED#E2Hask","GLOBAL",2) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_eet_fist
  IF ~GlobalGT("ED#E2Friend","GLOBAL",9) Global("ED#E1Hask","GLOBAL",3)~ THEN DO ~SetGlobal("ED#E2Hask","GLOBAL",3) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_eet_spared
  IF ~GlobalGT("ED#E2Friend","GLOBAL",9) GlobalLT("ED#E1Hask","GLOBAL",1)~ THEN GOTO ed_c1_alone
END

// Friendship talk 5 (the caravan) may not have played: she retells the ravine
// first, as in caravan.d's ed_c1_retell.
IF ~~ THEN BEGIN ed_c1_eet_retell
  SAY @3201 = @3202
  IF ~Global("ED#E1Hask","GLOBAL",1) !Global("ED#E1HaskMute","GLOBAL",1)~ THEN DO ~SetGlobal("ED#E2Hask","GLOBAL",1) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_eet_killed
  IF ~Global("ED#E1Hask","GLOBAL",1) Global("ED#E1HaskMute","GLOBAL",1)~ THEN DO ~SetGlobal("ED#E2Hask","GLOBAL",1) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_eet_killed_mute
  IF ~Global("ED#E1Hask","GLOBAL",2)~ THEN DO ~SetGlobal("ED#E2Hask","GLOBAL",2) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_eet_fist
  IF ~Global("ED#E1Hask","GLOBAL",3)~ THEN DO ~SetGlobal("ED#E2Hask","GLOBAL",3) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_eet_spared
  IF ~GlobalLT("ED#E1Hask","GLOBAL",1)~ THEN GOTO ed_c1_alone
END

IF ~~ THEN BEGIN ed_c1_eet_killed
  SAY @3530
  IF ~~ THEN GOTO ed_c1_amn
END

IF ~~ THEN BEGIN ed_c1_eet_killed_mute
  SAY @3531
  IF ~~ THEN GOTO ed_c1_amn
END

IF ~~ THEN BEGIN ed_c1_eet_fist
  SAY @3532
  IF ~~ THEN GOTO ed_c1_amn
END

IF ~~ THEN BEGIN ed_c1_eet_spared
  SAY @3533
  IF ~~ THEN GOTO ed_c1_amn
END

END
