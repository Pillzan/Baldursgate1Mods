// Life arc, stage 1 (BG1): four banters with the player in ED#ELARB, Elara's
// banter file (created by bg1/dlg/ED#ELARA.d, banters.d begins it). Text:
// tra/english/bg1_arc.tra @6000-@6099. Compiled with EVALUATE_BUFFER (%ed_dv%).
//
// The counter ED#Arc (floors in the override script) picks the banter: each
// state needs its exact value and raises it by one, so they play in order.
// Gated like her other BG1 banters (CHAPTER below 8, SOD_fromimport 0): the SoD
// floor (ED#Arc 10) keeps them out of SoD in any case. Later chapters only
// space them out. Nothing here depends on her romance or on whether the
// player has met her talks: the arc plays for every player.
// Each opening state speaks the first lines, then raises the counter and moves
// on to the question and the player's replies.

APPEND ~ED#ELARB~

IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
Global("ED#Arc","GLOBAL",0)~ THEN BEGIN ed_arc1_1
  SAY @6000
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",1)~ GOTO ed_arc1_1_q
END

IF ~~ THEN BEGIN ed_arc1_1_q
  SAY @6001 = @6002
  IF ~~ THEN REPLY @6003 GOTO ed_arc1_1_a
  IF ~~ THEN REPLY @6004 GOTO ed_arc1_1_b
  IF ~~ THEN REPLY @6005 GOTO ed_arc1_1_c
END

IF ~~ THEN BEGIN ed_arc1_1_a SAY @6006 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc1_1_b SAY @6007 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc1_1_c SAY @6008 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",1)
Global("ED#Arc","GLOBAL",1)~ THEN BEGIN ed_arc1_2
  SAY @6010
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",2)~ GOTO ed_arc1_2_q
END

IF ~~ THEN BEGIN ed_arc1_2_q
  SAY @6011 = @6012
  IF ~~ THEN REPLY @6013 GOTO ed_arc1_2_a
  IF ~~ THEN REPLY @6014 GOTO ed_arc1_2_b
  IF ~~ THEN REPLY @6015 GOTO ed_arc1_2_c
END

IF ~~ THEN BEGIN ed_arc1_2_a SAY @6016 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc1_2_b SAY @6017 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc1_2_c SAY @6018 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",2)
Global("ED#Arc","GLOBAL",2)~ THEN BEGIN ed_arc1_3
  SAY @6020
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",3)~ GOTO ed_arc1_3_q
END

IF ~~ THEN BEGIN ed_arc1_3_q
  SAY @6021 = @6022
  IF ~~ THEN REPLY @6023 GOTO ed_arc1_3_a
  IF ~~ THEN REPLY @6024 GOTO ed_arc1_3_b
  IF ~~ THEN REPLY @6025 GOTO ed_arc1_3_c
END

IF ~~ THEN BEGIN ed_arc1_3_a SAY @6026 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc1_3_b SAY @6027 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc1_3_c SAY @6028 IF ~~ THEN EXIT END

IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",4)
Global("ED#Arc","GLOBAL",3)~ THEN BEGIN ed_arc1_4
  SAY @6030
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",4)~ GOTO ed_arc1_4_q
END

IF ~~ THEN BEGIN ed_arc1_4_q
  SAY @6031 = @6032
  IF ~~ THEN REPLY @6033 GOTO ed_arc1_4_a
  IF ~~ THEN REPLY @6034 GOTO ed_arc1_4_b
  IF ~~ THEN REPLY @6035 GOTO ed_arc1_4_c
END

IF ~~ THEN BEGIN ed_arc1_4_a SAY @6036 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc1_4_b SAY @6037 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc1_4_c SAY @6038 IF ~~ THEN EXIT END

END
