// Elara's new talks in Throne of Bhaal (v0.13.0), appended to ED#E25J after the
// lance (tob/dlg/lance.d) and the letters (tob/dlg/letters.d). Compiled from
// lib/tob.tpa with EVALUATE_BUFFER (%ed_tob_talk_delay%). Text: tob_talks2.tra
// (@8200-@8399). Scheduling: tob/baf/ED#E225.baf ("THE NEW TALKS").
//
//   aftermath  ED#E2LanceAfter 1 (0, 1 ready, 2 heard): she stayed in Saradush
//              (ED#E2Lance 2) or the player refused (3). The closing line
//              echoes her father's letter only if it was read
//              (ED#E2TobLetter 2 or more), as an exclusive variant.
//   soul       ED#E2TobT1: the player has their soul back; by ED#E2SoulStance
//              (1 supportive, 2 cold, anything else)
//   knight/fall ED#E2TobT2: by her status (knighted, fallen, redeemed, plain)
//   after the war ED#E2TobT3: the lance only if ED#E2Lance 2
//   quiet      ED#E2TobT4: Chapter 10, the night before the Throne
//
// ED#E2TobT1-T4: 0 not yet, 1 ready, 2 heard. Every opening state carries the
// start block's guards (no mature talk pending, no rivalry freeze), so a click
// on her cannot open it early, and every reply of a talk sets its global to 2
// and restarts ED#E2TobTimer. Romance lines need the ToB romance predicate
// (ED#E2RomActive 1, IS#RivFreeze 0); their complements use OR(2).
//
// Status predicates (shared):
//   knighted  ED#E2Knight 1
//   fallen    ED#E2Quest 3, not ED#E2Redeemed 1
//   redeemed  ED#E2Redeemed 1
//   plain     none of these

APPEND ~ED#E25J~

// =============================================================================
// THE AFTERMATH OF "SER ELARA'S FIRST COMMAND"
// =============================================================================
IF ~Global("ED#E2LanceAfter","GLOBAL",1)
Global("ED#E2Lance","GLOBAL",2)
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_la_stay
  SAY @8200
  IF ~~ THEN REPLY @8201 DO ~SetGlobal("ED#E2LanceAfter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_la_a1
  IF ~~ THEN REPLY @8202 DO ~SetGlobal("ED#E2LanceAfter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_la_a2
  IF ~~ THEN REPLY @8203 DO ~SetGlobal("ED#E2LanceAfter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_la_a3
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN REPLY @8207 DO ~SetGlobal("ED#E2LanceAfter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_la_a4
END

IF ~~ THEN BEGIN ed_la_a1
  SAY @8204
  IF ~GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_stay_echo
  IF ~!GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_stay_plain
END

IF ~~ THEN BEGIN ed_la_a2
  SAY @8205
  IF ~GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_stay_echo
  IF ~!GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_stay_plain
END

IF ~~ THEN BEGIN ed_la_a3
  SAY @8206
  IF ~GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_stay_echo
  IF ~!GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_stay_plain
END

IF ~~ THEN BEGIN ed_la_a4
  SAY @8208
  IF ~GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_stay_echo
  IF ~!GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_stay_plain
END

IF ~~ THEN BEGIN ed_la_stay_echo
  SAY @8209
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_la_stay_plain
  SAY @8210
  IF ~~ THEN EXIT
END

IF ~Global("ED#E2LanceAfter","GLOBAL",1)
Global("ED#E2Lance","GLOBAL",3)
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_la_refused
  SAY @8211
  IF ~~ THEN REPLY @8212 DO ~SetGlobal("ED#E2LanceAfter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_la_r1
  IF ~~ THEN REPLY @8213 DO ~SetGlobal("ED#E2LanceAfter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_la_r2
  IF ~~ THEN REPLY @8214 DO ~SetGlobal("ED#E2LanceAfter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_la_r3
END

IF ~~ THEN BEGIN ed_la_r1
  SAY @8215
  IF ~GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_refused_echo
  IF ~!GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_refused_plain
END

IF ~~ THEN BEGIN ed_la_r2
  SAY @8216
  IF ~GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_refused_echo
  IF ~!GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_refused_plain
END

IF ~~ THEN BEGIN ed_la_r3
  SAY @8217
  IF ~GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_refused_echo
  IF ~!GlobalGT("ED#E2TobLetter","GLOBAL",1)~ THEN GOTO ed_la_refused_plain
END

IF ~~ THEN BEGIN ed_la_refused_echo
  SAY @8218
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_la_refused_plain
  SAY @8219
  IF ~~ THEN EXIT
END

// =============================================================================
// THE SOUL TALK (ED#E2TobT1)
// =============================================================================
IF ~Global("ED#E2TobT1","GLOBAL",1)
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_t1
  SAY @8230
  IF ~~ THEN GOTO ed_t1_mid
END

// The state that reads ED#E2SoulStance (a plot global) carries no mature or
// rivalry guard: the opener above has them (tools/tests/wave3-gate.py,
// plot_mature_free).
IF ~~ THEN BEGIN ed_t1_mid
  SAY @8241
  IF ~Global("ED#E2SoulStance","GLOBAL",1)~ THEN GOTO ed_t1_sup
  IF ~Global("ED#E2SoulStance","GLOBAL",2)~ THEN GOTO ed_t1_cold
  IF ~!Global("ED#E2SoulStance","GLOBAL",1)
!Global("ED#E2SoulStance","GLOBAL",2)~ THEN GOTO ed_t1_none
END

IF ~~ THEN BEGIN ed_t1_sup
  SAY @8231
  IF ~~ THEN GOTO ed_t1_ask
END

IF ~~ THEN BEGIN ed_t1_cold
  SAY @8232
  IF ~~ THEN GOTO ed_t1_ask
END

IF ~~ THEN BEGIN ed_t1_none
  SAY @8233
  IF ~~ THEN GOTO ed_t1_ask
END

IF ~~ THEN BEGIN ed_t1_ask
  SAY @8240
  IF ~~ THEN REPLY @8234 DO ~SetGlobal("ED#E2TobT1","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t1_a1
  IF ~~ THEN REPLY @8235 DO ~SetGlobal("ED#E2TobT1","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t1_a2
  IF ~~ THEN REPLY @8236 DO ~SetGlobal("ED#E2TobT1","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t1_a3
END

IF ~~ THEN BEGIN ed_t1_a1
  SAY @8237
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t1_a2
  SAY @8238
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t1_a3
  SAY @8239
  IF ~~ THEN EXIT
END

// =============================================================================
// THE KNIGHT/FALL TALK (ED#E2TobT2)
// =============================================================================
IF ~Global("ED#E2TobT2","GLOBAL",1)
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_t2
  SAY @8250
  IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_t2_knight
  IF ~Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_t2_fallen
  IF ~Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_t2_redeemed
  IF ~!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_t2_plain
END

IF ~~ THEN BEGIN ed_t2_knight
  SAY @8251
  IF ~~ THEN GOTO ed_t2_ask
END

IF ~~ THEN BEGIN ed_t2_fallen
  SAY @8252
  IF ~~ THEN GOTO ed_t2_ask
END

IF ~~ THEN BEGIN ed_t2_redeemed
  SAY @8253
  IF ~~ THEN GOTO ed_t2_ask
END

IF ~~ THEN BEGIN ed_t2_plain
  SAY @8254
  IF ~~ THEN GOTO ed_t2_ask
END

IF ~~ THEN BEGIN ed_t2_ask
  SAY @8255
  IF ~~ THEN REPLY @8256 DO ~SetGlobal("ED#E2TobT2","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t2_a1
  IF ~~ THEN REPLY @8257 DO ~SetGlobal("ED#E2TobT2","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t2_a2
  IF ~~ THEN REPLY @8258 DO ~SetGlobal("ED#E2TobT2","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t2_a3
END

IF ~~ THEN BEGIN ed_t2_a1
  SAY @8259
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t2_a2
  SAY @8260
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t2_a3
  SAY @8261
  IF ~~ THEN EXIT
END

// =============================================================================
// THE AFTER-THE-WAR TALK (ED#E2TobT3)
// =============================================================================
IF ~Global("ED#E2TobT3","GLOBAL",1)
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_t3
  SAY @8270
  IF ~Global("ED#E2Lance","GLOBAL",2)~ THEN GOTO ed_t3w_lance
  IF ~!Global("ED#E2Lance","GLOBAL",2)~ THEN GOTO ed_t3_nolance
END

IF ~~ THEN BEGIN ed_t3w_lance
  SAY @8271
  IF ~~ THEN GOTO ed_t3_ask
END

IF ~~ THEN BEGIN ed_t3_nolance
  SAY @8272
  IF ~~ THEN GOTO ed_t3_ask
END

IF ~~ THEN BEGIN ed_t3_ask
  SAY @8273
  IF ~~ THEN REPLY @8274 DO ~SetGlobal("ED#E2TobT3","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t3_a1
  IF ~~ THEN REPLY @8275 DO ~SetGlobal("ED#E2TobT3","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t3_a2
  IF ~~ THEN REPLY @8276 DO ~SetGlobal("ED#E2TobT3","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t3_a3
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN REPLY @8280 DO ~SetGlobal("ED#E2TobT3","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t3_a4
END

IF ~~ THEN BEGIN ed_t3_a1
  SAY @8277
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t3_a2
  SAY @8278
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t3_a3
  SAY @8279
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t3_a4
  SAY @8281
  IF ~~ THEN EXIT
END

// =============================================================================
// THE QUIET TALK BEFORE THE THRONE (ED#E2TobT4, Chapter 10)
// =============================================================================
IF ~Global("ED#E2TobT4","GLOBAL",1)
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_t4
  SAY @8290
  IF ~~ THEN REPLY @8291 DO ~SetGlobal("ED#E2TobT4","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t4_a1
  IF ~~ THEN REPLY @8292 DO ~SetGlobal("ED#E2TobT4","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t4_a2
  IF ~~ THEN REPLY @8293 DO ~SetGlobal("ED#E2TobT4","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_t4_a3
END

IF ~~ THEN BEGIN ed_t4_a1
  SAY @8294
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_t4_rom
  IF ~OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_t4_plain
END

IF ~~ THEN BEGIN ed_t4_a2
  SAY @8295
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_t4_rom
  IF ~OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_t4_plain
END

IF ~~ THEN BEGIN ed_t4_a3
  SAY @8296
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_t4_rom
  IF ~OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_t4_plain
END

IF ~~ THEN BEGIN ed_t4_rom
  SAY @8297
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_t4_plain
  SAY @8298
  IF ~~ THEN EXIT
END

END // APPEND ED#E25J
