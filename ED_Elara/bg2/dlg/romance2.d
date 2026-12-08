// Elara's romance in Shadows of Amn follows the plot: talks 20-24, appended to
// ED#E2J after romance.d. Compiled with EVALUATE_BUFFER (%ed_bg2_talk_delay%
// from lib/config.tpa). Text: bg2_romance2.tra (@7000-@7199).
//
// They do not continue ED#E2Rom (it stays 36 = talk 18 done). Each thread has
// its own global (bg2/baf/ED#E2.baf raises it when its gate is open):
//   ED#E2RomSoul     0, 1 talk 20 ready, 2 heard, 3 talk 22 ready, 4 heard
//   ED#E2RomFear     0, 1 talk 21 ready, 2 heard, 3 talk 23 ready, 4 heard,
//                    9 skipped (Chapter 5 passed without talk 21)
//   ED#E2FearSkip    1 once 21 was skipped: talk 23 plays without the callback
//   ED#E2RomEve      0, 1 talk 24 ready, 2 heard
//   ED#E2SoulStance  0 unset, 1 supportive, 2 cold (set by the talk-20 replies)
// Every reply of an opening state makes its thread "heard" (even) and restarts
// ED#E2TalkTimer. They end nothing: the romance goes on. Never reads ED#Mature*.
// Hearing: ED#E2Quest 3 = fallen; the branches use mutually exclusive triggers.
// Talk 24 names the vigil and the knighthood only when ED#E2Knight is 1.

APPEND ~ED#E2J~
// --- Talk 20 (Chapter 5 or later): the soul --------------------
IF ~Global("ED#E2RomSoul","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_rom2_20
  SAY @7000
  IF ~~ THEN REPLY @7001 DO ~SetGlobal("ED#E2RomSoul","GLOBAL",2) SetGlobal("ED#E2SoulStance","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_20_a
  IF ~~ THEN REPLY @7002 DO ~SetGlobal("ED#E2RomSoul","GLOBAL",2) SetGlobal("ED#E2SoulStance","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_20_b
  IF ~~ THEN REPLY @7003 DO ~SetGlobal("ED#E2RomSoul","GLOBAL",2) SetGlobal("ED#E2SoulStance","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_20_c
END

IF ~~ THEN BEGIN ed_rom2_20_a
  SAY @7004
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_20_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_20_fallen
END

IF ~~ THEN BEGIN ed_rom2_20_b
  SAY @7005
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_20_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_20_fallen
END

IF ~~ THEN BEGIN ed_rom2_20_c
  SAY @7006
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_20_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_20_fallen
END

IF ~~ THEN BEGIN ed_rom2_20_paladin
  SAY @7007
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_rom2_20_fallen
  SAY @7008
  IF ~~ THEN EXIT
END

// --- Talk 21 (Chapter 5): her fear, in the Underdark -----------
IF ~Global("ED#E2RomFear","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_rom2_21
  SAY @7020
  IF ~~ THEN REPLY @7021 DO ~SetGlobal("ED#E2RomFear","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_21_a
  IF ~~ THEN REPLY @7022 DO ~SetGlobal("ED#E2RomFear","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_21_b
  IF ~~ THEN REPLY @7023 DO ~SetGlobal("ED#E2RomFear","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_21_c
END

IF ~~ THEN BEGIN ed_rom2_21_a
  SAY @7024
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_21_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_21_fallen
END

IF ~~ THEN BEGIN ed_rom2_21_b
  SAY @7025
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_21_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_21_fallen
END

IF ~~ THEN BEGIN ed_rom2_21_c
  SAY @7026
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_21_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_21_fallen
END

IF ~~ THEN BEGIN ed_rom2_21_paladin
  SAY @7027
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_rom2_21_fallen
  SAY @7028
  IF ~~ THEN EXIT
END

// --- Talk 22: the soul resolved (one line differs by stance) ---
IF ~Global("ED#E2RomSoul","GLOBAL",3)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_rom2_22
  SAY @7040
  IF ~~ THEN REPLY @7041 DO ~SetGlobal("ED#E2RomSoul","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_22_a
  IF ~~ THEN REPLY @7042 DO ~SetGlobal("ED#E2RomSoul","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_22_b
  IF ~~ THEN REPLY @7043 DO ~SetGlobal("ED#E2RomSoul","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_22_c
END

IF ~~ THEN BEGIN ed_rom2_22_a
  SAY @7044
  IF ~Global("ED#E2SoulStance","GLOBAL",2)~ THEN GOTO ed_rom2_22_cold
  IF ~!Global("ED#E2SoulStance","GLOBAL",2)~ THEN GOTO ed_rom2_22_warm
END

IF ~~ THEN BEGIN ed_rom2_22_b
  SAY @7045
  IF ~Global("ED#E2SoulStance","GLOBAL",2)~ THEN GOTO ed_rom2_22_cold
  IF ~!Global("ED#E2SoulStance","GLOBAL",2)~ THEN GOTO ed_rom2_22_warm
END

IF ~~ THEN BEGIN ed_rom2_22_c
  SAY @7046
  IF ~Global("ED#E2SoulStance","GLOBAL",2)~ THEN GOTO ed_rom2_22_cold
  IF ~!Global("ED#E2SoulStance","GLOBAL",2)~ THEN GOTO ed_rom2_22_warm
END

IF ~~ THEN BEGIN ed_rom2_22_warm
  SAY @7047
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_22_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_22_fallen
END

IF ~~ THEN BEGIN ed_rom2_22_cold
  SAY @7048
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_22_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_22_fallen
END

IF ~~ THEN BEGIN ed_rom2_22_paladin
  SAY @7049
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_rom2_22_fallen
  SAY @7050
  IF ~~ THEN EXIT
END

// --- Talk 23: the fear resolved (Chapter 6 or later) -----------
// With the callback to the Underdark (talk 21 played) ...
IF ~Global("ED#E2RomFear","GLOBAL",3)
Global("ED#E2FearSkip","GLOBAL",0)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_rom2_23
  SAY @7060
  IF ~~ THEN REPLY @7062 DO ~SetGlobal("ED#E2RomFear","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_23_a
  IF ~~ THEN REPLY @7063 DO ~SetGlobal("ED#E2RomFear","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_23_b
  IF ~~ THEN REPLY @7064 DO ~SetGlobal("ED#E2RomFear","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_23_c
END

// ... and without it (Chapter 5 was missed: ED#E2FearSkip 1).
IF ~Global("ED#E2RomFear","GLOBAL",3)
Global("ED#E2FearSkip","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_rom2_23_skip
  SAY @7061
  IF ~~ THEN REPLY @7062 DO ~SetGlobal("ED#E2RomFear","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_23_a
  IF ~~ THEN REPLY @7063 DO ~SetGlobal("ED#E2RomFear","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_23_b
  IF ~~ THEN REPLY @7064 DO ~SetGlobal("ED#E2RomFear","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_23_c
END

IF ~~ THEN BEGIN ed_rom2_23_a
  SAY @7065
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_23_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_23_fallen
END

IF ~~ THEN BEGIN ed_rom2_23_b
  SAY @7066
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_23_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_23_fallen
END

IF ~~ THEN BEGIN ed_rom2_23_c
  SAY @7067
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_23_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_23_fallen
END

IF ~~ THEN BEGIN ed_rom2_23_paladin
  SAY @7068
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_rom2_23_fallen
  SAY @7069
  IF ~~ THEN EXIT
END

// --- Talk 24: the eve of Suldanessellar (Chapter 6 or 7) -------
// Without the knighthood (she is a squire, or fallen) ...
IF ~Global("ED#E2RomEve","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)
!Global("ED#E2Knight","GLOBAL",1)~ THEN BEGIN ed_rom2_24
  SAY @7080
  IF ~~ THEN REPLY @7082 DO ~SetGlobal("ED#E2RomEve","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_24_a
  IF ~~ THEN REPLY @7083 DO ~SetGlobal("ED#E2RomEve","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_24_b
  IF ~~ THEN REPLY @7084 DO ~SetGlobal("ED#E2RomEve","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_24_c
END

// ... and with it (ED#E2Knight 1, set by the vigil).
IF ~Global("ED#E2RomEve","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)
Global("ED#E2Knight","GLOBAL",1)~ THEN BEGIN ed_rom2_24_knight
  SAY @7081
  IF ~~ THEN REPLY @7082 DO ~SetGlobal("ED#E2RomEve","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_24_a
  IF ~~ THEN REPLY @7083 DO ~SetGlobal("ED#E2RomEve","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_24_b
  IF ~~ THEN REPLY @7084 DO ~SetGlobal("ED#E2RomEve","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_rom2_24_c
END

IF ~~ THEN BEGIN ed_rom2_24_a
  SAY @7085
  IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_rom2_24_close_knight
  IF ~!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_24_close_paladin
  IF ~!Global("ED#E2Knight","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_24_close_fallen
END

IF ~~ THEN BEGIN ed_rom2_24_b
  SAY @7086
  IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_rom2_24_close_knight
  IF ~!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_24_close_paladin
  IF ~!Global("ED#E2Knight","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_24_close_fallen
END

IF ~~ THEN BEGIN ed_rom2_24_c
  SAY @7087
  IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_rom2_24_close_knight
  IF ~!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_24_close_paladin
  IF ~!Global("ED#E2Knight","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_rom2_24_close_fallen
END

IF ~~ THEN BEGIN ed_rom2_24_close_knight
  SAY @7088
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_rom2_24_close_paladin
  SAY @7089
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_rom2_24_close_fallen
  SAY @7090
  IF ~~ THEN EXIT
END

END // APPEND ED#E2J
