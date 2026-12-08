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
//
// The knighting vigil (text @7200-@7399), see THE ORDER'S CALL in
// bg2/baf/ED#E2.baf for ED#E2Vigil, ED#E2VigilTimer and ED#E2Knight:
//   ED#E2J  ed_vigil_19 (won, romance), ed_vigil_farewell (won, no romance):
//           every reply sets ED#E2Vigil 2 and the two-day ED#E2VigilTimer;
//           the exit makes her leave the party for the order's hall. Each
//           opening has a twin for a dead Prelate Wessalen (Dead("hprelate"),
//           the vanilla HPRELATE.CRE death variable): no line names him then,
//           and the hall's senior knight gives the accolade. Talk 19's
//           Chapter 6 line names Bodhi only while she lives (Dead("c6bodhi"),
//           the Chapter 6 Bodhi's death variable, as vanilla AR0809 checks).
//           ed_vigil_19f (lost, romance): every reply sets ED#E2Vigil 9; she
//           stays. On EET each opening also needs %ed_soa_only% (ED#E2J is
//           her ToB join file there too).
//   ED#E2P  ed_vigil_return (romance: the kiss) and ed_vigil_return_hello
//           (no romance), for ED#E2Vigil 3 (the world script moved her beside
//           the party) or for ED#E2Vigil 2 with the two days over (the player
//           finds her in the hall first), then the news and the
//           rejoining: JoinParty() only with a free slot (NumInPartyLT(6));
//           otherwise, or if the player asks, she waits at the Temple District
//           spot (ed_bg2_wait_*) with ED#E2KickedOut 1, where the post
//           dialogue's rejoin_offer (bg2/dlg/ED#E2.d) recruits her. Every end
//           sets ED#E2Vigil 4 and ED#E2Knight 1. The busy line (ED#E2Vigil 2)
//           is in bg2/dlg/ED#E2.d.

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

// =============================================================================
// THE KNIGHTING VIGIL: the order's call (ED#E2J)
// =============================================================================
APPEND ~ED#E2J~
// --- Talk 19 (won, romance): summoned to the vigil; she leaves at the end ---
IF ~Global("ED#E2Vigil","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)
Global("ED#E2RomActive","GLOBAL",1)
!Dead("hprelate")
%ed_soa_only%~ THEN BEGIN ed_vigil_19
  SAY @7200
  IF ~~ THEN REPLY @7201 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19_a
  IF ~~ THEN REPLY @7202 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19_b
  IF ~~ THEN REPLY @7203 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19_c
END

// The same, Prelate Wessalen dead: the order's call comes without his name.
IF ~Global("ED#E2Vigil","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)
Global("ED#E2RomActive","GLOBAL",1)
Dead("hprelate")
%ed_soa_only%~ THEN BEGIN ed_vigil_19_np
  SAY @7300
  IF ~~ THEN REPLY @7201 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19_a
  IF ~~ THEN REPLY @7202 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19_b
  IF ~~ THEN REPLY @7203 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19_c
END

IF ~~ THEN BEGIN ed_vigil_19_a
  SAY @7204
  IF ~Global("Chapter","GLOBAL",%ed_ch_6%)
!Dead("c6bodhi")~ THEN GOTO ed_vigil_19_late
  IF ~Global("Chapter","GLOBAL",%ed_ch_6%)
Dead("c6bodhi")~ THEN GOTO ed_vigil_19_late_nb
  IF ~!Global("Chapter","GLOBAL",%ed_ch_6%)~ THEN GOTO ed_vigil_19_soon
END

IF ~~ THEN BEGIN ed_vigil_19_b
  SAY @7205
  IF ~Global("Chapter","GLOBAL",%ed_ch_6%)
!Dead("c6bodhi")~ THEN GOTO ed_vigil_19_late
  IF ~Global("Chapter","GLOBAL",%ed_ch_6%)
Dead("c6bodhi")~ THEN GOTO ed_vigil_19_late_nb
  IF ~!Global("Chapter","GLOBAL",%ed_ch_6%)~ THEN GOTO ed_vigil_19_soon
END

IF ~~ THEN BEGIN ed_vigil_19_c
  SAY @7206
  IF ~Global("Chapter","GLOBAL",%ed_ch_6%)
!Dead("c6bodhi")~ THEN GOTO ed_vigil_19_late
  IF ~Global("Chapter","GLOBAL",%ed_ch_6%)
Dead("c6bodhi")~ THEN GOTO ed_vigil_19_late_nb
  IF ~!Global("Chapter","GLOBAL",%ed_ch_6%)~ THEN GOTO ed_vigil_19_soon
END

// Chapter 6: the order's timing is bad (Bodhi still at large, or the road to
// whatever comes after her).
IF ~~ THEN BEGIN ed_vigil_19_late
  SAY @7207
  IF ~~ THEN GOTO ed_vigil_19_go
END

IF ~~ THEN BEGIN ed_vigil_19_late_nb
  SAY @7301
  IF ~~ THEN GOTO ed_vigil_19_go
END

IF ~~ THEN BEGIN ed_vigil_19_soon
  SAY @7208
  IF ~~ THEN GOTO ed_vigil_19_go
END

IF ~~ THEN BEGIN ed_vigil_19_go
  SAY @7209
  IF ~~ THEN DO ~SetLeavePartyDialogueFile() ChangeAIScript("",DEFAULT) LeaveParty() MoveGlobal("%ed_vigil_hall_area%",Myself,[%ed_vigil_hall_x%.%ed_vigil_hall_y%])~ EXIT
END

// --- The friendship farewell (won, no active romance): the same news ---
IF ~Global("ED#E2Vigil","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)
!Global("ED#E2RomActive","GLOBAL",1)
!Dead("hprelate")
%ed_soa_only%~ THEN BEGIN ed_vigil_farewell
  SAY @7220
  IF ~~ THEN REPLY @7221 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_farewell_a
  IF ~~ THEN REPLY @7222 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_farewell_b
END

IF ~Global("ED#E2Vigil","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)
!Global("ED#E2RomActive","GLOBAL",1)
Dead("hprelate")
%ed_soa_only%~ THEN BEGIN ed_vigil_farewell_np
  SAY @7302
  IF ~~ THEN REPLY @7221 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_farewell_a
  IF ~~ THEN REPLY @7222 DO ~SetGlobal("ED#E2Vigil","GLOBAL",2) SetGlobalTimer("ED#E2VigilTimer","GLOBAL",TWO_DAYS) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_farewell_b
END

IF ~~ THEN BEGIN ed_vigil_farewell_a
  SAY @7223
  IF ~~ THEN GOTO ed_vigil_farewell_go
END

IF ~~ THEN BEGIN ed_vigil_farewell_b
  SAY @7224
  IF ~~ THEN GOTO ed_vigil_farewell_go
END

IF ~~ THEN BEGIN ed_vigil_farewell_go
  SAY @7225
  IF ~~ THEN DO ~SetLeavePartyDialogueFile() ChangeAIScript("",DEFAULT) LeaveParty() MoveGlobal("%ed_vigil_hall_area%",Myself,[%ed_vigil_hall_x%.%ed_vigil_hall_y%])~ EXIT
END

// --- Talk 19f (lost, romance): no summons; she stays. Names no one of the
// order but Melvin, so it needs no dead-Prelate twin. ---
IF ~Global("ED#E2Vigil","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",3)
%ed_soa_only%~ THEN BEGIN ed_vigil_19f
  SAY @7240
  IF ~~ THEN REPLY @7241 DO ~SetGlobal("ED#E2Vigil","GLOBAL",9) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19f_a
  IF ~~ THEN REPLY @7242 DO ~SetGlobal("ED#E2Vigil","GLOBAL",9) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19f_b
  IF ~~ THEN REPLY @7243 DO ~SetGlobal("ED#E2Vigil","GLOBAL",9) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_vigil_19f_c
END

IF ~~ THEN BEGIN ed_vigil_19f_a
  SAY @7244
  IF ~~ THEN GOTO ed_vigil_19f_end
END

IF ~~ THEN BEGIN ed_vigil_19f_b
  SAY @7245
  IF ~~ THEN GOTO ed_vigil_19f_end
END

IF ~~ THEN BEGIN ed_vigil_19f_c
  SAY @7246
  IF ~~ THEN GOTO ed_vigil_19f_end
END

IF ~~ THEN BEGIN ed_vigil_19f_end
  SAY @7247
  IF ~~ THEN EXIT
END
END // APPEND ED#E2J

// =============================================================================
// THE KNIGHTING VIGIL: the return (ED#E2P, her post dialogue while she is out
// of the party). bg2/baf/vigil.baf moves her beside the party (ED#E2Vigil 3)
// and starts this; her own script retries; clicking her starts it too. In the
// hall, once the two days are over (ED#E2Vigil 2, timer expired), clicking her
// starts it as well; before that only the busy line opens (bg2/dlg/ED#E2.d).
// Openings: Vigil 3 (she comes to the party) or Vigil 2 with the timer
// expired (the hall: she rises from before the statue), exclusive pairs.
// =============================================================================
APPEND ~ED#E2P~
// Romance: a spontaneous kiss, then "Ser Elara".
IF ~Global("ED#E2Vigil","GLOBAL",3)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_vigil_return
  SAY @7260
  IF ~~ THEN REPLY @7261 GOTO ed_vigil_return_a
  IF ~~ THEN REPLY @7262 GOTO ed_vigil_return_b
  IF ~~ THEN REPLY @7263 GOTO ed_vigil_return_c
END

// The same, found in the hall once the two days are over: she rises from
// before the statue instead of running up.
IF ~Global("ED#E2Vigil","GLOBAL",2)
GlobalTimerExpired("ED#E2VigilTimer","GLOBAL")
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_vigil_return_hall
  SAY @7304
  IF ~~ THEN REPLY @7261 GOTO ed_vigil_return_a
  IF ~~ THEN REPLY @7262 GOTO ed_vigil_return_b
  IF ~~ THEN REPLY @7263 GOTO ed_vigil_return_c
END

IF ~~ THEN BEGIN ed_vigil_return_a
  SAY @7264
  IF ~!Dead("hprelate")~ THEN GOTO ed_vigil_return_news
  IF ~Dead("hprelate")~ THEN GOTO ed_vigil_return_news_np
END

IF ~~ THEN BEGIN ed_vigil_return_b
  SAY @7265
  IF ~!Dead("hprelate")~ THEN GOTO ed_vigil_return_news
  IF ~Dead("hprelate")~ THEN GOTO ed_vigil_return_news_np
END

IF ~~ THEN BEGIN ed_vigil_return_c
  SAY @7266
  IF ~!Dead("hprelate")~ THEN GOTO ed_vigil_return_news
  IF ~Dead("hprelate")~ THEN GOTO ed_vigil_return_news_np
END

// No romance: a warm hello.
IF ~Global("ED#E2Vigil","GLOBAL",3)
!Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_vigil_return_hello
  SAY @7270
  IF ~~ THEN REPLY @7271 GOTO ed_vigil_return_hello_a
  IF ~~ THEN REPLY @7272 GOTO ed_vigil_return_hello_b
END

IF ~Global("ED#E2Vigil","GLOBAL",2)
GlobalTimerExpired("ED#E2VigilTimer","GLOBAL")
!Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_vigil_return_hello_hall
  SAY @7305
  IF ~~ THEN REPLY @7271 GOTO ed_vigil_return_hello_a
  IF ~~ THEN REPLY @7272 GOTO ed_vigil_return_hello_b
END

IF ~~ THEN BEGIN ed_vigil_return_hello_a
  SAY @7273
  IF ~!Dead("hprelate")~ THEN GOTO ed_vigil_return_news
  IF ~Dead("hprelate")~ THEN GOTO ed_vigil_return_news_np
END

IF ~~ THEN BEGIN ed_vigil_return_hello_b
  SAY @7274
  IF ~!Dead("hprelate")~ THEN GOTO ed_vigil_return_news
  IF ~Dead("hprelate")~ THEN GOTO ed_vigil_return_news_np
END

IF ~~ THEN BEGIN ed_vigil_return_news
  SAY @7280 = @7281
  IF ~NumInPartyLT(6)~ THEN REPLY @7282 DO ~SetGlobal("ED#E2Vigil","GLOBAL",4) SetGlobal("ED#E2Knight","GLOBAL",1) SetGlobal("ED#E2KickedOut","GLOBAL",0) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) JoinParty()~ EXIT
  IF ~NumInPartyLT(6)~ THEN REPLY @7283 GOTO ed_vigil_return_wait
  IF ~!NumInPartyLT(6)~ THEN REPLY @7284 GOTO ed_vigil_return_wait
END

// Prelate Wessalen dead: the hall's senior knight gave the accolade.
IF ~~ THEN BEGIN ed_vigil_return_news_np
  SAY @7303 = @7281
  IF ~NumInPartyLT(6)~ THEN REPLY @7282 DO ~SetGlobal("ED#E2Vigil","GLOBAL",4) SetGlobal("ED#E2Knight","GLOBAL",1) SetGlobal("ED#E2KickedOut","GLOBAL",0) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) JoinParty()~ EXIT
  IF ~NumInPartyLT(6)~ THEN REPLY @7283 GOTO ed_vigil_return_wait
  IF ~!NumInPartyLT(6)~ THEN REPLY @7284 GOTO ed_vigil_return_wait
END

// She waits at the Temple District spot; the post dialogue's rejoin_offer
// (ED#E2KickedOut 1) recruits her there.
IF ~~ THEN BEGIN ed_vigil_return_wait
  SAY @7285
  IF ~~ THEN DO ~SetGlobal("ED#E2Vigil","GLOBAL",4) SetGlobal("ED#E2Knight","GLOBAL",1) SetGlobal("ED#E2KickedOut","GLOBAL",1) MoveGlobal("%ed_bg2_wait_area%",Myself,[%ed_bg2_wait_x%.%ed_bg2_wait_y%])~ EXIT
END
END // APPEND ED#E2P
