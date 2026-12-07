// What the Wagons Carried, act 2 of Elara's caravan quest in Shadows of Amn:
// her talks, appended to ED#E2J. Compiled after ED#E2.d (which creates ED#E2J)
// with EVALUATE_BUFFER (%ed_bg2_talk_delay% from lib/config.tpa). Text:
// bg2_caravan.tra.
//
// ED#E2Caravan is the caravan track of the talk engine (bg2/baf/ED#E2.baf):
//   0 none, 1 opener ready, 2 opener heard, 3 lead ready, 4 lead heard (the
//   warehouse encounter is armed), 6 encounter done, 7 last talk ready, 8 done.
// Her close after the warehouse (ED#E2Varrel > 0, bg2/dlg/varrel.d) is started
// by its own block in the override script and sets 4 -> 6; 5 is unused.
// The override script makes it odd and starts the dialogue; every reply of a
// talk makes it even again and restarts ED#E2TalkTimer.
//
// BG1 globals do not carry into BG2, so the opener learns what became of
// Corvin Hask (act 1, BG:EE) from the player when they travelled together in
// BG1 (ED#E2Reunion 1), and otherwise she tells her own story. ED#E2Hask:
//   1 killed, 2 handed to the Flaming Fist, 3 spared  (the player's answer)
//   5 the Fist caught him later                       ("We never went after him")
//   4 she found him alone                             (ED#E2Reunion not 1)
// In every case she knows that a man in Amn paid for the ambush.
// Every branch is chosen by mutually exclusive triggers.
//
// On EET BG1's ED#E1Hask is known in SoA: bg2/dlg/caravan_eet.d adds an opener
// with a lower WEIGHT that takes ED#E2Hask from it and never asks (ed_c1 and
// ed_c1_ask do not run there).

APPEND ~ED#E2J~

// --- Opener (ED#E2Caravan 1) -------------------------------------------------
IF ~Global("ED#E2Caravan","GLOBAL",1)~ THEN BEGIN ed_c1
  SAY @3200
  IF ~GlobalLT("ED#E2Friend","GLOBAL",10)~ THEN GOTO ed_c1_retell
  IF ~GlobalGT("ED#E2Friend","GLOBAL",9) Global("ED#E2Reunion","GLOBAL",1)~ THEN GOTO ed_c1_ask
  IF ~GlobalGT("ED#E2Friend","GLOBAL",9) !Global("ED#E2Reunion","GLOBAL",1)~ THEN GOTO ed_c1_alone
END

// Friendship talk 5 (the caravan) may not have played, for example for a
// romancer: she retells the ravine first.
IF ~~ THEN BEGIN ed_c1_retell
  SAY @3201 = @3202
  IF ~Global("ED#E2Reunion","GLOBAL",1)~ THEN GOTO ed_c1_ask
  IF ~!Global("ED#E2Reunion","GLOBAL",1)~ THEN GOTO ed_c1_alone
END

// They travelled together in BG1: she asks how it ended with Hask.
IF ~~ THEN BEGIN ed_c1_ask
  SAY @3203
  IF ~Global("ED#E2Reunion","GLOBAL",1)~ THEN REPLY @3204 DO ~SetGlobal("ED#E2Hask","GLOBAL",1) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_killed
  IF ~Global("ED#E2Reunion","GLOBAL",1)~ THEN REPLY @3222 DO ~SetGlobal("ED#E2Hask","GLOBAL",1) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_killed_mute
  IF ~Global("ED#E2Reunion","GLOBAL",1)~ THEN REPLY @3205 DO ~SetGlobal("ED#E2Hask","GLOBAL",2) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_fist
  IF ~Global("ED#E2Reunion","GLOBAL",1)~ THEN REPLY @3206 DO ~SetGlobal("ED#E2Hask","GLOBAL",3) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_spared
  IF ~Global("ED#E2Reunion","GLOBAL",1)~ THEN REPLY @3207 DO ~SetGlobal("ED#E2Hask","GLOBAL",5) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_letter
END

IF ~~ THEN BEGIN ed_c1_killed
  SAY @3208
  IF ~~ THEN GOTO ed_c1_amn
END

// Hask died before he could speak (act 1, ED#E1HaskMute): the confession
// reached her later, through the Flaming Fist.
IF ~~ THEN BEGIN ed_c1_killed_mute
  SAY @3223
  IF ~~ THEN GOTO ed_c1_amn
END

IF ~~ THEN BEGIN ed_c1_fist
  SAY @3209
  IF ~~ THEN GOTO ed_c1_amn
END

IF ~~ THEN BEGIN ed_c1_spared
  SAY @3210
  IF ~~ THEN GOTO ed_c1_amn
END

IF ~~ THEN BEGIN ed_c1_letter
  SAY @3211
  IF ~~ THEN GOTO ed_c1_amn
END

IF ~~ THEN BEGIN ed_c1_amn
  SAY @3212
  IF ~~ THEN GOTO ed_c1_end
END

// No BG1 past together: she tells how she found Hask herself.
IF ~~ THEN BEGIN ed_c1_alone
  SAY @3214 = @3215
  IF ~~ THEN REPLY @3216 DO ~SetGlobal("ED#E2Hask","GLOBAL",4) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_alone_a
  IF ~~ THEN REPLY @3217 DO ~SetGlobal("ED#E2Hask","GLOBAL",4) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_alone_b
  IF ~~ THEN REPLY @3218 DO ~SetGlobal("ED#E2Hask","GLOBAL",4) SetGlobal("ED#E2Caravan","GLOBAL",2) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3290 GOTO ed_c1_alone_c
END

IF ~~ THEN BEGIN ed_c1_alone_a
  SAY @3219
  IF ~~ THEN GOTO ed_c1_end
END

IF ~~ THEN BEGIN ed_c1_alone_b
  SAY @3220
  IF ~~ THEN GOTO ed_c1_end
END

IF ~~ THEN BEGIN ed_c1_alone_c
  SAY @3221
  IF ~~ THEN GOTO ed_c1_end
END

IF ~~ THEN BEGIN ed_c1_end
  SAY @3213
  IF ~~ THEN EXIT
END

// --- Lead: the toll records (ED#E2Caravan 3) ---------------------------------
// Names Ammon Varrel and his warehouse in the Docks. Setting 4 arms the
// warehouse encounter.
IF ~Global("ED#E2Caravan","GLOBAL",3)~ THEN BEGIN ed_c3
  SAY @3230 = @3231 = @3232 = @3233
  IF ~~ THEN REPLY @3234 DO ~SetGlobal("ED#E2Caravan","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3291 GOTO ed_c3_a
  IF ~~ THEN REPLY @3235 DO ~SetGlobal("ED#E2Caravan","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3291 GOTO ed_c3_b
  IF ~~ THEN REPLY @3236 DO ~SetGlobal("ED#E2Caravan","GLOBAL",4) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @3291 GOTO ed_c3_c
END

IF ~~ THEN BEGIN ed_c3_a
  SAY @3237
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_c3_b
  SAY @3238
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_c3_c
  SAY @3239
  IF ~~ THEN EXIT
END

// --- Close: after the warehouse (ED#E2Caravan 4, ED#E2Varrel 1-3) -----------
// Started by ED#E2.baf once Ammon Varrel has been judged (bg2/dlg/varrel.d)
// and his men are dead, or he was spared. The same conditions sit on the
// states, so clicking Elara mid-fight does not close the quest early.
// One line per outcome. Her answer sets ED#E2Caravan 4 -> 6 (the last talk
// follows one delay later), closes the journal, gives the XP and puts the
// Bulwark (ED#BULWK) into her own inventory: in every outcome, and only here.
IF ~Global("ED#E2Caravan","GLOBAL",4) Global("ED#E2Varrel","GLOBAL",1) Dead("ED#VARR") NumDeadGT("ED#VARRM",4)~ THEN BEGIN ed_c4_kill
  SAY @3300
  IF ~~ THEN REPLY @3303 DO ~SetGlobal("ED#E2Caravan","GLOBAL",6)
RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)
AddexperienceParty(15000)
GiveItemCreate("ED#BULWK","%ed_dv%",1,0,0)~ SOLVED_JOURNAL @3292 GOTO ed_c4_shield
END

IF ~Global("ED#E2Caravan","GLOBAL",4) Global("ED#E2Varrel","GLOBAL",2) NumDeadGT("ED#VARRM",4)~ THEN BEGIN ed_c4_guard
  SAY @3301
  IF ~~ THEN REPLY @3304 DO ~SetGlobal("ED#E2Caravan","GLOBAL",6)
RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)
AddexperienceParty(15000)
GiveItemCreate("ED#BULWK","%ed_dv%",1,0,0)~ SOLVED_JOURNAL @3293 GOTO ed_c4_shield
END

IF ~Global("ED#E2Caravan","GLOBAL",4) Global("ED#E2Varrel","GLOBAL",3)~ THEN BEGIN ed_c4_spare
  SAY @3302
  IF ~~ THEN REPLY @3305 DO ~SetGlobal("ED#E2Caravan","GLOBAL",6)
RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)
AddexperienceParty(15000)
GiveItemCreate("ED#BULWK","%ed_dv%",1,0,0)~ SOLVED_JOURNAL @3294 GOTO ed_c4_shield
END

IF ~~ THEN BEGIN ed_c4_shield
  SAY @3306
  IF ~~ THEN EXIT
END

// --- Last talk: the seven names (ED#E2Caravan 7) ----------------------------
// After the warehouse encounter (6, set by its close). Ends the track (8).
// On EET SoA only (ed_soa_only, lib/platform.tpa; empty on BG2:EE): EET_end
// makes ED#E2J her ToB join file too, and ToB's own names talk
// (tob/dlg/caravan_tob.d) uses the same value 7 and restarts the ToB timer.
IF ~Global("ED#E2Caravan","GLOBAL",7)%ed_soa_only%~ THEN BEGIN ed_c7
  SAY @3260
  IF ~~ THEN REPLY @3261 GOTO ed_c7_names
  IF ~~ THEN REPLY @3262 GOTO ed_c7_sure
END

IF ~~ THEN BEGIN ed_c7_sure
  SAY @3271
  IF ~~ THEN GOTO ed_c7_names
END

IF ~~ THEN BEGIN ed_c7_names
  SAY @3263 = @3264
  IF ~~ THEN REPLY @3265 DO ~SetGlobal("ED#E2Caravan","GLOBAL",8) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_c7_a
  IF ~~ THEN REPLY @3266 DO ~SetGlobal("ED#E2Caravan","GLOBAL",8) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_c7_b
  IF ~~ THEN REPLY @3267 DO ~SetGlobal("ED#E2Caravan","GLOBAL",8) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_c7_c
END

IF ~~ THEN BEGIN ed_c7_a
  SAY @3268
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_c7_b
  SAY @3269
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_c7_c
  SAY @3270
  IF ~~ THEN EXIT
END

END
