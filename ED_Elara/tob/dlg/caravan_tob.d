// Act 2 of Elara's caravan quest carried into Throne of Bhaal, appended to
// ED#E25J. Compiled from lib/tob_collector.tpa with EVALUATE_BUFFER
// (%ed_tob_talk_delay% from lib/config.tpa). Scheduling: tob/baf/ED#E225.baf.
//
//   names talk  ED#E2Caravan 7  the seven names, left pending when SoA ended
//                               (6 or 7). Same text as bg2/dlg/caravan.d
//                               (@3260-@3271, bg2_caravan.tra); every reply
//                               ends the track (8) and restarts ED#E2TobTimer.

APPEND ~ED#E25J~

IF ~Global("ED#E2Caravan","GLOBAL",7)~ THEN BEGIN ed_tc7
  SAY @3260
  IF ~~ THEN REPLY @3261 GOTO ed_tc7_names
  IF ~~ THEN REPLY @3262 GOTO ed_tc7_sure
END

IF ~~ THEN BEGIN ed_tc7_sure
  SAY @3271
  IF ~~ THEN GOTO ed_tc7_names
END

IF ~~ THEN BEGIN ed_tc7_names
  SAY @3263 = @3264
  IF ~~ THEN REPLY @3265 DO ~SetGlobal("ED#E2Caravan","GLOBAL",8) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tc7_a
  IF ~~ THEN REPLY @3266 DO ~SetGlobal("ED#E2Caravan","GLOBAL",8) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tc7_b
  IF ~~ THEN REPLY @3267 DO ~SetGlobal("ED#E2Caravan","GLOBAL",8) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tc7_c
END

IF ~~ THEN BEGIN ed_tc7_a
  SAY @3268
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tc7_b
  SAY @3269
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tc7_c
  SAY @3270
  IF ~~ THEN EXIT
END

END
