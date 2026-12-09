// Elara's nine talks C with the player, appended to ED#ELARJ.
//
// ED#ElaraTalkC counts them: even = waiting for the timer, odd = talk ready (talk
// n is 2n-1), 18 = all nine done. Her override script (bg1/baf/ED#ELARA.baf)
// raises it on the same timer as the old talks (bg1/dlg/talks.d) and the B talks
// (bg1/dlg/talks_group.d), but never before them: a C talk is raised only once the
// old and B talks open at the current chapter have played. It starts the
// dialogue; every opening reply below makes the counter even again and restarts
// ED#ElaraTalkTimer. The talks have no flirt reply and write none of
// ED#ElaraTalk, ED#ElaraTalkB, ED#ElaraFlirt or ED#ElaraFlirtEnd. C1-C2 come in
// any chapter, C3-C4 need CHAPTER 3+, C5-C6 CHAPTER 5+, C7-C8 CHAPTER 6+, C9 CHAPTER 7 once her talk 9
// (bg1/dlg/talk9.d, ED#ElaraTalk9 2) has played. Text: bg1_talks_c.tra
// @9400-@9579, 20 numbers per talk. Compiled with EVALUATE_BUFFER
// (%ed_talk_delay% from lib/config.tpa).
//
// Each state carries the gates of the script blocks (CHAPTER below 8,
// SOD_fromimport 0) like talks_group.d does, since a player who clicks her uses
// this file directly.

APPEND ~ED#ELARJ~

// --- Talk C1: biscuit against stew --------------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc1
  SAY @9400
  IF ~~ THEN REPLY @9401 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc1_a
  IF ~~ THEN REPLY @9402 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc1_b
  IF ~~ THEN REPLY @9403 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc1_c
END

IF ~~ THEN BEGIN talkc1_a
  SAY @9404 = @9407
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc1_b
  SAY @9405 = @9407
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc1_c
  SAY @9406 = @9407
  IF ~~ THEN EXIT
END

// --- Talk C2: soldiers' superstitions -----------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc2
  SAY @9420
  IF ~~ THEN REPLY @9421 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc2_a
  IF ~~ THEN REPLY @9422 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc2_b
  IF ~~ THEN REPLY @9423 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc2_c
END

IF ~~ THEN BEGIN talkc2_a
  SAY @9424 = @9427
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc2_b
  SAY @9425 = @9427
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc2_c
  SAY @9426 = @9427
  IF ~~ THEN EXIT
END

// --- Talk C3: the dice at the Friendly Arm ------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",5) GlobalGT("CHAPTER","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc3
  SAY @9440
  IF ~~ THEN REPLY @9441 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc3_a
  IF ~~ THEN REPLY @9442 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc3_b
  IF ~~ THEN REPLY @9443 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc3_c
END

IF ~~ THEN BEGIN talkc3_a
  SAY @9444 = @9447
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc3_b
  SAY @9445 = @9447
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc3_c
  SAY @9446 = @9447
  IF ~~ THEN EXIT
END

// --- Talk C4: the miners of Nashkel -------------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",7) GlobalGT("CHAPTER","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc4
  SAY @9460
  IF ~~ THEN REPLY @9461 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc4_a
  IF ~~ THEN REPLY @9462 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc4_b
  IF ~~ THEN REPLY @9463 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc4_c
END

IF ~~ THEN BEGIN talkc4_a
  SAY @9464 = @9467
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc4_b
  SAY @9465 = @9467
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc4_c
  SAY @9466 = @9467
  IF ~~ THEN EXIT
END

// --- Talk C5: law without an oath ---------------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",9) GlobalGT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc5
  SAY @9480
  IF ~~ THEN REPLY @9481 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc5_a
  IF ~~ THEN REPLY @9482 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc5_b
  IF ~~ THEN REPLY @9483 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc5_c
END

IF ~~ THEN BEGIN talkc5_a
  SAY @9484 = @9487
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc5_b
  SAY @9485 = @9487
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc5_c
  SAY @9486 = @9487
  IF ~~ THEN EXIT
END

// --- Talk C6: tell me when I am wrong -----------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",11) GlobalGT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc6
  SAY @9500
  IF ~~ THEN REPLY @9501 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc6_a
  IF ~~ THEN REPLY @9502 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc6_b
  IF ~~ THEN REPLY @9503 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc6_c
END

IF ~~ THEN BEGIN talkc6_a
  SAY @9504 = @9507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc6_b
  SAY @9505 = @9507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc6_c
  SAY @9506 = @9507
  IF ~~ THEN EXIT
END

// --- Talk C7: looking back on the road ----------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",13) GlobalGT("CHAPTER","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc7
  SAY @9520
  IF ~~ THEN REPLY @9521 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc7_a
  IF ~~ THEN REPLY @9522 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc7_b
  IF ~~ THEN REPLY @9523 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc7_c
END

IF ~~ THEN BEGIN talkc7_a
  SAY @9524 = @9527
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc7_b
  SAY @9525 = @9527
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc7_c
  SAY @9526 = @9527
  IF ~~ THEN EXIT
END

// --- Talk C8: who she has become ----------------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",15) GlobalGT("CHAPTER","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc8
  SAY @9540
  IF ~~ THEN REPLY @9541 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc8_a
  IF ~~ THEN REPLY @9542 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc8_b
  IF ~~ THEN REPLY @9543 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc8_c
END

IF ~~ THEN BEGIN talkc8_a
  SAY @9544 = @9547
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc8_b
  SAY @9545 = @9547
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc8_c
  SAY @9546 = @9547
  IF ~~ THEN EXIT
END

// --- Talk C9: the Bhaal blood, lived with -------------------------

IF ~Global("ED#ElaraTalkC","GLOBAL",17) Global("CHAPTER","GLOBAL",7) Global("ED#ElaraTalk9","GLOBAL",2) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkc9
  SAY @9560
  IF ~~ THEN REPLY @9561 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc9_a
  IF ~~ THEN REPLY @9562 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc9_b
  IF ~~ THEN REPLY @9563 DO ~IncrementGlobal("ED#ElaraTalkC","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkc9_c
END

IF ~~ THEN BEGIN talkc9_a
  SAY @9564 = @9567
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc9_b
  SAY @9565 = @9567
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkc9_c
  SAY @9566 = @9567
  IF ~~ THEN EXIT
END

END
