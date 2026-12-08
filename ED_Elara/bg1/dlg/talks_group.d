// Elara's eight newer talks with the player, appended to ED#ELARJ.
//
// ED#ElaraTalkB counts them: even = waiting for the timer, odd = talk ready (talk
// n is 2n-1), 16 = all eight done. Her override script (bg1/baf/ED#ELARA.baf)
// raises it, on the same timer as the old talks (bg1/dlg/talks.d) but never
// before them, and starts the dialogue; every opening reply below makes the counter
// even again and restarts ED#ElaraTalkTimer. The talks have no flirt reply and
// write none of ED#ElaraTalk, ED#ElaraFlirt or ED#ElaraFlirtEnd. Talk 2 is about
// Isolde and talk 4 about Evelyn: the script raises them only once IS#Joined or
// EM#TalkTimerStarted says she has been in the party, and skips them otherwise (so they are
// skipped for good when the other mod is not installed). Text: bg1_group.tra
// @9000-@9199, 20 numbers per talk. Compiled with EVALUATE_BUFFER
// (%ed_talk_delay% from lib/config.tpa).
//
// Each state carries the gates of the script blocks (CHAPTER below 8,
// SOD_fromimport 0) like talks.d does, since a player who clicks her uses this
// file directly.

APPEND ~ED#ELARJ~

// --- Talk B1: the first night on watch -------------------------------

IF ~Global("ED#ElaraTalkB","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb1
  SAY @9000
  IF ~~ THEN REPLY @9001 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb1_a
  IF ~~ THEN REPLY @9002 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb1_b
  IF ~~ THEN REPLY @9003 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb1_c
END

IF ~~ THEN BEGIN talkb1_a
  SAY @9004 = @9007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb1_b
  SAY @9005 = @9007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb1_c
  SAY @9006 = @9007
  IF ~~ THEN EXIT
END

// --- Talk B2: Isolde -------------------------------------------------

IF ~Global("ED#ElaraTalkB","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb2
  SAY @9020
  IF ~~ THEN REPLY @9021 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb2_a
  IF ~~ THEN REPLY @9022 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb2_b
  IF ~~ THEN REPLY @9023 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb2_c
END

IF ~~ THEN BEGIN talkb2_a
  SAY @9024 = @9027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb2_b
  SAY @9025 = @9027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb2_c
  SAY @9026 = @9027
  IF ~~ THEN EXIT
END

// --- Talk B3: hands and drills ---------------------------------------

IF ~Global("ED#ElaraTalkB","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb3
  SAY @9040
  IF ~~ THEN REPLY @9041 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb3_a
  IF ~~ THEN REPLY @9042 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb3_b
  IF ~~ THEN REPLY @9043 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb3_c
END

IF ~~ THEN BEGIN talkb3_a
  SAY @9044 = @9047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb3_b
  SAY @9045 = @9047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb3_c
  SAY @9046 = @9047
  IF ~~ THEN EXIT
END

// --- Talk B4: Evelyn -------------------------------------------------

IF ~Global("ED#ElaraTalkB","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb4
  SAY @9060
  IF ~~ THEN REPLY @9061 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb4_a
  IF ~~ THEN REPLY @9062 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb4_b
  IF ~~ THEN REPLY @9063 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb4_c
END

IF ~~ THEN BEGIN talkb4_a
  SAY @9064 = @9067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb4_b
  SAY @9065 = @9067
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb4_c
  SAY @9066 = @9067
  IF ~~ THEN EXIT
END

// --- Talk B5: the oath not yet taken ---------------------------------

IF ~Global("ED#ElaraTalkB","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb5
  SAY @9080
  IF ~~ THEN REPLY @9081 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb5_a
  IF ~~ THEN REPLY @9082 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb5_b
  IF ~~ THEN REPLY @9083 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb5_c
END

IF ~~ THEN BEGIN talkb5_a
  SAY @9084 = @9087
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb5_b
  SAY @9085 = @9087
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb5_c
  SAY @9086 = @9087
  IF ~~ THEN EXIT
END

// --- Talk B6: a letter home ------------------------------------------

IF ~Global("ED#ElaraTalkB","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb6
  SAY @9100
  IF ~~ THEN REPLY @9101 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb6_a
  IF ~~ THEN REPLY @9102 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb6_b
  IF ~~ THEN REPLY @9103 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb6_c
END

IF ~~ THEN BEGIN talkb6_a
  SAY @9104 = @9107
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb6_b
  SAY @9105 = @9107
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb6_c
  SAY @9106 = @9107
  IF ~~ THEN EXIT
END

// --- Talk B7: a company without a banner -----------------------------

IF ~Global("ED#ElaraTalkB","GLOBAL",13) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb7
  SAY @9120
  IF ~~ THEN REPLY @9121 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb7_a
  IF ~~ THEN REPLY @9122 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb7_b
  IF ~~ THEN REPLY @9123 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb7_c
END

IF ~~ THEN BEGIN talkb7_a
  SAY @9124 = @9127
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb7_b
  SAY @9125 = @9127
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb7_c
  SAY @9126 = @9127
  IF ~~ THEN EXIT
END

// --- Talk B8: the anvil ----------------------------------------------

IF ~Global("ED#ElaraTalkB","GLOBAL",15) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talkb8
  SAY @9140
  IF ~~ THEN REPLY @9141 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb8_a
  IF ~~ THEN REPLY @9142 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb8_b
  IF ~~ THEN REPLY @9143 DO ~IncrementGlobal("ED#ElaraTalkB","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talkb8_c
END

IF ~~ THEN BEGIN talkb8_a
  SAY @9144 = @9147
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb8_b
  SAY @9145 = @9147
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talkb8_c
  SAY @9146 = @9147
  IF ~~ THEN EXIT
END

END
