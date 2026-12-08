// Elara-initiated talks with the player, appended to ED#ELARJ.
//
// ED#ElaraTalk counts talks: even = waiting for the timer, odd = talk ready.
// Her override script (bg1/baf/ED#ELARA.baf) makes it odd and starts the
// dialogue; every opening reply below makes it even again and restarts the
// timer. Compiled with EVALUATE_BUFFER (%ed_talk_delay% from lib/config.tpa).
//
// The BG1 flirt track (v0.7.0): talks 3, 5, 6 and 8 have a fourth reply that
// also increments ED#ElaraFlirt (0-4). It is offered only before talk 9
// (talk9.d) has played (ED#ElaraTalk9 below 2) and while ED#ElaraFlirtEnd is
// 0: a talk that plays after talk 9 shows its three original replies, whether
// talk 9 reached the peak or ended as friendship. Text: bg1_flirt.tra.
//
// Each talk state also carries the gates of the script blocks (CHAPTER below
// 8, SOD_fromimport 0): a player who clicks her uses this file directly, so a
// talk left ready (odd) at the end of BG1 would otherwise play in SoD, and on
// EET, where EET_end merges ED#ELARJ into ED#E2J (her join file in SoD, SoA
// and ToB), later still. Talks unfinished at the end of BG1 simply stop.

APPEND ~ED#ELARJ~

// --- Talk 1: Elturel and her father -----------------------------------------
IF ~Global("ED#ElaraTalk","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk1
  SAY @200
  IF ~~ THEN REPLY @201 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk1_forge
  IF ~~ THEN REPLY @202 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk1_library
  IF ~~ THEN REPLY @203 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk1_later
END

IF ~~ THEN BEGIN talk1_forge
  SAY @204 = @205 = @206
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk1_library
  SAY @208 = @204 = @205 = @206
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk1_later
  SAY @207
  IF ~~ THEN EXIT
END

// --- Talk 2: Torm and the vows ----------------------------------------------
IF ~Global("ED#ElaraTalk","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk2
  SAY @210
  IF ~~ THEN REPLY @211 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk2_strength
  IF ~~ THEN REPLY @212 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk2_forgiveness
  IF ~~ THEN REPLY @213 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk2_none
END

IF ~~ THEN BEGIN talk2_strength
  SAY @214 = @217
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk2_forgiveness
  SAY @215 = @217
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk2_none
  SAY @216 = @217
  IF ~~ THEN EXIT
END

// --- Talk 3: the scar --------------------------------------------------------
IF ~Global("ED#ElaraTalk","GLOBAL",5) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk3
  SAY @220
  IF ~~ THEN REPLY @221 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk3_how
  IF ~~ THEN REPLY @222 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk3_mark
  IF ~~ THEN REPLY @223 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk3_sorry
  IF ~Global("ED#ElaraFlirtEnd","GLOBAL",0) GlobalLT("ED#ElaraTalk9","GLOBAL",2)~ THEN REPLY @5000 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%) IncrementGlobal("ED#ElaraFlirt","GLOBAL",1)~ GOTO talk3_flirt
END

IF ~~ THEN BEGIN talk3_how
  SAY @224
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_mark
  SAY @225
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_sorry
  SAY @226
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk3_flirt
  SAY @5001 = @5002
  IF ~~ THEN EXIT
END

// --- Talk 4 (Chapter 3+): the caravan ---------------------------------------
IF ~Global("ED#ElaraTalk","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk4
  SAY @230
  IF ~~ THEN REPLY @231 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk4_story
  IF ~~ THEN REPLY @232 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk4_count
  IF ~~ THEN REPLY @233 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk4_move
END

IF ~~ THEN BEGIN talk4_story
  SAY @234 = @235 = @236 = @239
  IF ~GlobalLT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) Global("ED#E1Quest","GLOBAL",0) Global("ED#E1Step","GLOBAL",0)~ THEN DO ~SetGlobal("ED#E1Step","GLOBAL",1)~ UNSOLVED_JOURNAL @5402 GOTO talk4_hook_story
  IF ~OR(5) !GlobalLT("CHAPTER","GLOBAL",4) !GlobalLT("CHAPTER","GLOBAL",8) !Global("SOD_fromimport","GLOBAL",0) !Global("ED#E1Quest","GLOBAL",0) !Global("ED#E1Step","GLOBAL",0)~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_count
  SAY @237
  IF ~GlobalLT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) Global("ED#E1Quest","GLOBAL",0) Global("ED#E1Step","GLOBAL",0)~ THEN DO ~SetGlobal("ED#E1Step","GLOBAL",1)~ UNSOLVED_JOURNAL @5402 GOTO talk4_hook
  IF ~OR(5) !GlobalLT("CHAPTER","GLOBAL",4) !GlobalLT("CHAPTER","GLOBAL",8) !Global("SOD_fromimport","GLOBAL",0) !Global("ED#E1Quest","GLOBAL",0) !Global("ED#E1Step","GLOBAL",0)~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_move
  SAY @238
  IF ~GlobalLT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0) Global("ED#E1Quest","GLOBAL",0) Global("ED#E1Step","GLOBAL",0)~ THEN DO ~SetGlobal("ED#E1Step","GLOBAL",1)~ UNSOLVED_JOURNAL @5402 GOTO talk4_hook
  IF ~OR(5) !GlobalLT("CHAPTER","GLOBAL",4) !GlobalLT("CHAPTER","GLOBAL",8) !Global("SOD_fromimport","GLOBAL",0) !Global("ED#E1Quest","GLOBAL",0) !Global("ED#E1Step","GLOBAL",0)~ THEN EXIT
END

// The hook (v0.8.0, Chapter 3 only): she wants to find where the bandits took
// what they stole. ED#E1Step 1 opens the journal; the first fight is Task 3's.
// Chapter 4+ (the bandit camp is behind the party) plays the plain endings.
IF ~~ THEN BEGIN talk4_hook_story
  SAY @5400
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk4_hook
  SAY @5401
  IF ~~ THEN EXIT
END

// --- Talk 5 (Chapter 3+): fear ----------------------------------------------
IF ~Global("ED#ElaraTalk","GLOBAL",9) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk5
  SAY @240
  IF ~~ THEN REPLY @241 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk5_honest
  IF ~~ THEN REPLY @242 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk5_forward
  IF ~~ THEN REPLY @243 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk5_behind
  IF ~Global("ED#ElaraFlirtEnd","GLOBAL",0) GlobalLT("ED#ElaraTalk9","GLOBAL",2)~ THEN REPLY @5010 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%) IncrementGlobal("ED#ElaraFlirt","GLOBAL",1)~ GOTO talk5_flirt
END

IF ~~ THEN BEGIN talk5_honest
  SAY @244 = @245 = @248
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_forward
  SAY @246 = @245 = @248
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_behind
  SAY @247 = @245 = @248
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk5_flirt
  SAY @5011 = @5012 = @248
  IF ~~ THEN EXIT
END

// --- Talk 6 (Chapter 3+): something lighter ---------------------------------
IF ~Global("ED#ElaraTalk","GLOBAL",11) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk6
  SAY @250
  IF ~~ THEN REPLY @251 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk6_stew
  IF ~~ THEN REPLY @252 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk6_water
  IF ~~ THEN REPLY @253 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk6_starve
  IF ~Global("ED#ElaraFlirtEnd","GLOBAL",0) GlobalLT("ED#ElaraTalk9","GLOBAL",2)~ THEN REPLY @5020 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%) IncrementGlobal("ED#ElaraFlirt","GLOBAL",1)~ GOTO talk6_flirt
END

IF ~~ THEN BEGIN talk6_stew
  SAY @254 = @257
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_water
  SAY @255 = @257
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_starve
  SAY @256 = @257
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk6_flirt
  SAY @5021 = @5022
  IF ~~ THEN EXIT
END

// --- Talk 7 (Chapter 5+): law and justice -----------------------------------
IF ~Global("ED#ElaraTalk","GLOBAL",13) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk7
  SAY @260
  IF ~~ THEN REPLY @261 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk7_people
  IF ~~ THEN REPLY @262 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk7_around
  IF ~~ THEN REPLY @263 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) RealSetGlobalTimer("ED#ElaraTalkTimer","GLOBAL",%ed_talk_delay%)~ GOTO talk7_used
END

IF ~~ THEN BEGIN talk7_people
  SAY @264 = @267
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_around
  SAY @265 = @267
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk7_used
  SAY @266
  IF ~~ THEN EXIT
END

// --- Talk 8 (Chapter 5+): peace ---------------------------------------------
IF ~Global("ED#ElaraTalk","GLOBAL",15) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN talk8
  SAY @270
  IF ~~ THEN REPLY @271 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1)~ GOTO talk8_deserve
  IF ~~ THEN REPLY @272 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1)~ GOTO talk8_changed
  IF ~~ THEN REPLY @273 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1)~ GOTO talk8_rested
  IF ~Global("ED#ElaraFlirtEnd","GLOBAL",0) GlobalLT("ED#ElaraTalk9","GLOBAL",2)~ THEN REPLY @5030 DO ~IncrementGlobal("ED#ElaraTalk","GLOBAL",1) IncrementGlobal("ED#ElaraFlirt","GLOBAL",1)~ GOTO talk8_flirt
END

IF ~~ THEN BEGIN talk8_deserve
  SAY @274 = @277
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_changed
  SAY @275 = @277
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_rested
  SAY @276 = @277
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN talk8_flirt
  SAY @5031 = @5032
  IF ~~ THEN EXIT
END

END
