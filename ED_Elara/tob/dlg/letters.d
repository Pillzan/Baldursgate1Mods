// Letters from Elturel, ToB half (v0.13.0): the courier from Elturel (ED#ELTM)
// brings her father's reply, Elara reads it with the player (states of
// ED#E25J), and a closing talk lets her write back. Compiled from lib/tob.tpa
// with EVALUATE_BUFFER (%ed_dv%, %ed_tob_talk_delay%). Text: tob_letters.tra
// (@8400-@8499). The courier is created by tob/baf/ED#E225.baf and led by
// tob/baf/eltm.baf. The queue and the guards are described there.
//
//   ED#E2TobLetter  0 not yet, 1 the courier is spawned, 2 the letter is read,
//                   3 the closing talk is ready, 4 closed
//   ED#E2Letter     the SoA half: 2 sent, 3 the worry line played, 9 never
//                   sent (old saves: ED#E225 sets it in ToB if still 0 or 1).
//                   The opening is exclusive: she wrote (2 or 3), or this is
//                   the first word in years (anything else).
//   ED#E2LetterTone 1 plain, 2 warm, 3 defiant: one line of the reply, none
//                   when she never wrote (0).
//
// The father's reply has four exclusive bodies (the shared status predicates):
//   knighted  ED#E2Knight 1
//   fallen    ED#E2Quest 3, not ED#E2Redeemed 1
//   redeemed  ED#E2Redeemed 1
//   plain     none of these
// The lines about the player need the ToB romance predicate: ED#E2RomActive 1
// and IS#RivFreeze 0 (tob/dlg/arc.d). The rest of the talks never ask for it.

// --- The courier (ED#ELTM) ---------------------------------------------------
BEGIN ~ED#ELTM~

// She stands in front of Elara and the player, when Elara can take part. The
// state carries the start block's guards, so a click cannot open it during a
// rivalry freeze or a pending mature talk.
CHAIN IF ~Global("ED#E2TobLetter","GLOBAL",1)
IsValidForPartyDialogue("%ed_dv%")
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN ~ED#ELTM~ ed_eltm
  @8401
  == ~ED#E25J~ @8402
  == ~ED#ELTM~ @8403
END
  IF ~OR(2)
Global("ED#E2Letter","GLOBAL",2)
Global("ED#E2Letter","GLOBAL",3)~ THEN DO ~SetGlobal("ED#E2TobLetter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ EXTERN ~ED#E25J~ ed_tl_open_sent
  IF ~!Global("ED#E2Letter","GLOBAL",2)
!Global("ED#E2Letter","GLOBAL",3)~ THEN DO ~SetGlobal("ED#E2TobLetter","GLOBAL",2)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ EXTERN ~ED#E25J~ ed_tl_open_first

APPEND ~ED#ELTM~

// Elara cannot take part: the letter is hers alone. A state without a trigger
// is never a starting state, so this one says True().
IF ~True()~ THEN BEGIN ed_eltm_wait
  SAY @8425
  IF ~~ THEN EXIT
END

END

// --- The reading (states of ED#E25J) -----------------------------------------
APPEND ~ED#E25J~

// She wrote from SoA (the letter came back) or not (the first word in years).
IF ~~ THEN BEGIN ed_tl_open_sent
  SAY @8404
  IF ~~ THEN GOTO ed_tl_read
END

IF ~~ THEN BEGIN ed_tl_open_first
  SAY @8405
  IF ~~ THEN GOTO ed_tl_read
END

// Her father's reply: four exclusive bodies.
IF ~~ THEN BEGIN ed_tl_read
  SAY @8406
  IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_tl_body_knight
  IF ~Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_tl_body_fallen
  IF ~Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_tl_body_redeemed
  IF ~!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_tl_body_plain
END

IF ~~ THEN BEGIN ed_tl_body_knight
  SAY @8407
  IF ~Global("ED#E2LetterTone","GLOBAL",1)~ THEN GOTO ed_tl_tone_plain
  IF ~Global("ED#E2LetterTone","GLOBAL",2)~ THEN GOTO ed_tl_tone_warm
  IF ~Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_tl_tone_defiant
  IF ~!Global("ED#E2LetterTone","GLOBAL",1)
!Global("ED#E2LetterTone","GLOBAL",2)
!Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_tl_sign
END

IF ~~ THEN BEGIN ed_tl_body_fallen
  SAY @8408
  IF ~Global("ED#E2LetterTone","GLOBAL",1)~ THEN GOTO ed_tl_tone_plain
  IF ~Global("ED#E2LetterTone","GLOBAL",2)~ THEN GOTO ed_tl_tone_warm
  IF ~Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_tl_tone_defiant
  IF ~!Global("ED#E2LetterTone","GLOBAL",1)
!Global("ED#E2LetterTone","GLOBAL",2)
!Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_tl_sign
END

IF ~~ THEN BEGIN ed_tl_body_redeemed
  SAY @8409
  IF ~Global("ED#E2LetterTone","GLOBAL",1)~ THEN GOTO ed_tl_tone_plain
  IF ~Global("ED#E2LetterTone","GLOBAL",2)~ THEN GOTO ed_tl_tone_warm
  IF ~Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_tl_tone_defiant
  IF ~!Global("ED#E2LetterTone","GLOBAL",1)
!Global("ED#E2LetterTone","GLOBAL",2)
!Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_tl_sign
END

IF ~~ THEN BEGIN ed_tl_body_plain
  SAY @8410
  IF ~Global("ED#E2LetterTone","GLOBAL",1)~ THEN GOTO ed_tl_tone_plain
  IF ~Global("ED#E2LetterTone","GLOBAL",2)~ THEN GOTO ed_tl_tone_warm
  IF ~Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_tl_tone_defiant
  IF ~!Global("ED#E2LetterTone","GLOBAL",1)
!Global("ED#E2LetterTone","GLOBAL",2)
!Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_tl_sign
END

// The tone she chose in SoA: one line each.
IF ~~ THEN BEGIN ed_tl_tone_plain
  SAY @8411
  IF ~~ THEN GOTO ed_tl_sign
END

IF ~~ THEN BEGIN ed_tl_tone_warm
  SAY @8412
  IF ~~ THEN GOTO ed_tl_sign
END

IF ~~ THEN BEGIN ed_tl_tone_defiant
  SAY @8413
  IF ~~ THEN GOTO ed_tl_sign
END

// The signature; then the romance variant or not.
IF ~~ THEN BEGIN ed_tl_sign
  SAY @8414
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_tl_after_rom
  IF ~OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_tl_after
END

IF ~~ THEN BEGIN ed_tl_after
  SAY @8415
  IF ~~ THEN REPLY @8416 GOTO ed_tl_ans_tell
  IF ~~ THEN REPLY @8417 GOTO ed_tl_ans_worth
  IF ~~ THEN REPLY @8418 GOTO ed_tl_ans_time
END

IF ~~ THEN BEGIN ed_tl_after_rom
  SAY @8419
  IF ~~ THEN REPLY @8416 GOTO ed_tl_ans_tell
  IF ~~ THEN REPLY @8417 GOTO ed_tl_ans_worth
  IF ~~ THEN REPLY @8418 GOTO ed_tl_ans_time
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN REPLY @8423 GOTO ed_tl_ans_stool
END

IF ~~ THEN BEGIN ed_tl_ans_tell
  SAY @8420
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tl_ans_worth
  SAY @8421
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tl_ans_time
  SAY @8422
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tl_ans_stool
  SAY @8424
  IF ~~ THEN EXIT
END

// --- The closing talk (ED#E2TobLetter 3): she writes back ---------------------
// Two exclusive openings: the ToB romance predicate, or not. Every reply closes
// the thread (4) and restarts the talk timer.
IF ~Global("ED#E2TobLetter","GLOBAL",3)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
Global("ED#MaturePending","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_tl_close_rom
  SAY @8437
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN REPLY @8438 DO ~SetGlobal("ED#E2TobLetter","GLOBAL",4)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tl_close_yes
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN REPLY @8439 DO ~SetGlobal("ED#E2TobLetter","GLOBAL",4)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tl_close_later
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN REPLY @8440 DO ~SetGlobal("ED#E2TobLetter","GLOBAL",4)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tl_close_ink
END

IF ~~ THEN BEGIN ed_tl_close_yes
  SAY @8441
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tl_close_later
  SAY @8442
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tl_close_ink
  SAY @8443
  IF ~~ THEN EXIT
END

IF ~Global("ED#E2TobLetter","GLOBAL",3)
OR(2)
!Global("ED#E2RomActive","GLOBAL",1)
!Global("IS#RivFreeze","GLOBAL",0)
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_tl_close
  SAY @8430
  IF ~~ THEN REPLY @8431 DO ~SetGlobal("ED#E2TobLetter","GLOBAL",4)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tl_close_read
  IF ~~ THEN REPLY @8432 DO ~SetGlobal("ED#E2TobLetter","GLOBAL",4)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tl_close_short
  IF ~~ THEN REPLY @8433 DO ~SetGlobal("ED#E2TobLetter","GLOBAL",4)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_tl_close_bellows
END

IF ~~ THEN BEGIN ed_tl_close_read
  SAY @8434
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tl_close_short
  SAY @8435
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tl_close_bellows
  SAY @8436
  IF ~~ THEN EXIT
END

END // APPEND ED#E25J
