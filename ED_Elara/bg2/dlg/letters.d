// Letters from Elturel, SoA half (v0.13.0): Elara finally writes to her father
// and does not tear the letter up. Appended to ED#E2J after romance2.d.
// Compiled with EVALUATE_BUFFER (%ed_bg2_talk_delay%, %ed_soa_only%). Text:
// bg2_letters.tra (@7850-@7999). The raise, start, drop and worry blocks are in
// bg2/baf/ED#E2.baf ("LETTERS FROM ELTUREL").
//
//   ED#E2Letter      0 not yet, 1 talk ready, 2 sent, 3 worry line played,
//                    9 never sent (ToB, old saves: set there)
//   ED#E2LetterTone  0 unset, 1 plain, 2 warm, 3 defiant: what the player
//                    helped her say (read by the ToB reply)
//   ED#E2LetterWorry 0, 1 worry line ready, 2 played (this file only)
//
// The talk: five replies, each of which sets ED#E2Letter 2 and exactly one
// tone and restarts ED#E2TalkTimer (the worry line comes one talk period
// later). The body of the letter has three exclusive variants: knighted
// ("I am Ser Elara now"), fallen ("I have fallen, and I am not ashamed of
// the road"), and a plain one for every other save. The lines about the player
// need ED#E2RomActive 1. The courier of the Radiant Heart is a stage direction
// only: nothing is spawned. Status predicates are the shared ones (knighted
// ED#E2Knight 1; fallen ED#E2Quest 3 and not ED#E2Redeemed 1).

APPEND ~ED#E2J~
// --- The talk (ED#E2Letter 1) --------------------------------------------
IF ~Global("ED#E2Letter","GLOBAL",1)
%ed_soa_only%~ THEN BEGIN ed_letter_open
  SAY @7850
  IF ~~ THEN REPLY @7851 DO ~SetGlobal("ED#E2Letter","GLOBAL",2) SetGlobal("ED#E2LetterTone","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_letter_plain
  IF ~~ THEN REPLY @7852 DO ~SetGlobal("ED#E2Letter","GLOBAL",2) SetGlobal("ED#E2LetterTone","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_letter_warm
  IF ~~ THEN REPLY @7853 DO ~SetGlobal("ED#E2Letter","GLOBAL",2) SetGlobal("ED#E2LetterTone","GLOBAL",3) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_letter_defiant
  IF ~~ THEN REPLY @7854 DO ~SetGlobal("ED#E2Letter","GLOBAL",2) SetGlobal("ED#E2LetterTone","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_letter_read
  IF ~~ THEN REPLY @7855 DO ~SetGlobal("ED#E2Letter","GLOBAL",2) SetGlobal("ED#E2LetterTone","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_letter_alone
END

IF ~~ THEN BEGIN ed_letter_plain
  SAY @7856
  IF ~~ THEN GOTO ed_letter_read
END

IF ~~ THEN BEGIN ed_letter_warm
  SAY @7857
  IF ~~ THEN GOTO ed_letter_read
END

IF ~~ THEN BEGIN ed_letter_defiant
  SAY @7858
  IF ~~ THEN GOTO ed_letter_read
END

// She reads it aloud: the body by her status (three exclusive variants).
IF ~~ THEN BEGIN ed_letter_read
  SAY @7859
  IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_letter_body_knight
  IF ~!Global("ED#E2Knight","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_letter_body_fallen
  IF ~!Global("ED#E2Knight","GLOBAL",1)
OR(2)
  !Global("ED#E2Quest","GLOBAL",3)
  Global("ED#E2Redeemed","GLOBAL",1)~ THEN GOTO ed_letter_body_plain
END

IF ~~ THEN BEGIN ed_letter_body_knight
  SAY @7861
  IF ~Global("ED#E2LetterTone","GLOBAL",1)~ THEN GOTO ed_letter_close_plain
  IF ~Global("ED#E2LetterTone","GLOBAL",2)~ THEN GOTO ed_letter_close_warm
  IF ~Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_letter_close_defiant
END

IF ~~ THEN BEGIN ed_letter_body_fallen
  SAY @7862
  IF ~Global("ED#E2LetterTone","GLOBAL",1)~ THEN GOTO ed_letter_close_plain
  IF ~Global("ED#E2LetterTone","GLOBAL",2)~ THEN GOTO ed_letter_close_warm
  IF ~Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_letter_close_defiant
END

IF ~~ THEN BEGIN ed_letter_body_plain
  SAY @7863
  IF ~Global("ED#E2LetterTone","GLOBAL",1)~ THEN GOTO ed_letter_close_plain
  IF ~Global("ED#E2LetterTone","GLOBAL",2)~ THEN GOTO ed_letter_close_warm
  IF ~Global("ED#E2LetterTone","GLOBAL",3)~ THEN GOTO ed_letter_close_defiant
END

// The closing by tone; with the romance she then names the player.
IF ~~ THEN BEGIN ed_letter_close_plain
  SAY @7864
  IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN GOTO ed_letter_player
  IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN GOTO ed_letter_send
END

IF ~~ THEN BEGIN ed_letter_close_warm
  SAY @7865
  IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN GOTO ed_letter_player
  IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN GOTO ed_letter_send
END

IF ~~ THEN BEGIN ed_letter_close_defiant
  SAY @7866
  IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN GOTO ed_letter_player
  IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN GOTO ed_letter_send
END

IF ~~ THEN BEGIN ed_letter_player
  SAY @7867
  IF ~~ THEN GOTO ed_letter_send
END

// "Leave her to it": she writes alone.
IF ~~ THEN BEGIN ed_letter_alone
  SAY @7860
  IF ~~ THEN GOTO ed_letter_send
END

IF ~~ THEN BEGIN ed_letter_send
  SAY @7868
  IF ~~ THEN EXIT
END

// --- The worry line (ED#E2Letter 2, ED#E2LetterWorry 1), one talk period later ---
IF ~Global("ED#E2Letter","GLOBAL",2)
Global("ED#E2LetterWorry","GLOBAL",1)
%ed_soa_only%~ THEN BEGIN ed_letter_worry
  SAY @7870
  IF ~~ THEN REPLY @7871 DO ~SetGlobal("ED#E2Letter","GLOBAL",3) SetGlobal("ED#E2LetterWorry","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_letter_worry_a
  IF ~~ THEN REPLY @7872 DO ~SetGlobal("ED#E2Letter","GLOBAL",3) SetGlobal("ED#E2LetterWorry","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_letter_worry_b
END

IF ~~ THEN BEGIN ed_letter_worry_a
  SAY @7873
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_letter_worry_b
  SAY @7874
  IF ~~ THEN EXIT
END
END // APPEND ED#E2J
