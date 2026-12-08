// Elara Dawnshield in Shadows of Amn - dialogue.
//
// ED#E2  : pre-recruitment dialogue in the order's hall (CRE dialog file)
// ED#E2P : post dialogue, used while dismissed (PDIALOG.2DA POST_DIALOG_FILE)
// ED#E2J : joined dialogue (talks, quest, romance and interjections are
//          appended to it by later files)
//
// Compiled with EVALUATE_BUFFER: %ed_bg2_*% come from lib/config.tpa.
//
// Globals:
//   ED#E2Met        0 = never spoken to, 1 = first conversation done
//   ED#E2Reunion    1 = the player said they travelled with her in BG1
//                   (on EET: set by the spawn when she has been in the party;
//                   bg2/dlg/eet_reunion.d then greets by ED#EETParting)
//   ED#E2KickedOut  0 = in party (or never joined), 1 = dismissed and waiting
//   ED#E2Vigil      read only here: 2 = keeping the order's vigil (busy line
//                   only), 3 = back, the return talk (bg2/dlg/romance2.d)
//   ED#E2Quest      read only here: 3 = cast out by the order, so she waits
//                   in the Temple District instead of the order's hall
//   Chapter         vanilla: 4 (Brynnlaw, Spellhold) and 5 (Underdark) have no
//                   way back, so "wait here" is not offered there

// ---------------------------------------------------------------------------
// Pre-recruitment
// ---------------------------------------------------------------------------
BEGIN ~ED#E2~

// On EET the "we travelled together" reply needs ed_e2_not_met_bg1
// (lib/platform.tpa; empty on BG2:EE): an Elara who joined in BG1 is moved
// here and greeted by bg2/dlg/eet_reunion.d, so this stranger never travelled
// with the player if BG1 spawned her.
IF ~Global("ED#E2Met","GLOBAL",0)~ THEN BEGIN first_meeting
  SAY @1100
  IF ~%ed_e2_not_met_bg1%~ THEN REPLY @1101 DO ~SetGlobal("ED#E2Met","GLOBAL",1)
SetGlobal("ED#E2Reunion","GLOBAL",1)~ GOTO reunion
  IF ~~ THEN REPLY @1102 DO ~SetGlobal("ED#E2Met","GLOBAL",1)~ GOTO introduction
  IF ~~ THEN REPLY @1103 DO ~SetGlobal("ED#E2Met","GLOBAL",1)~ GOTO rebuffed
END

// --- Reunion: they travelled together in BG1 ---
IF ~~ THEN BEGIN reunion
  SAY @1104
  IF ~~ THEN REPLY @1105 GOTO reunion_taken
  IF ~~ THEN REPLY @1106 GOTO reunion_order
END

IF ~~ THEN BEGIN reunion_taken
  SAY @1107
  IF ~~ THEN GOTO reunion_order
END

IF ~~ THEN BEGIN reunion_order
  SAY @1108 = @1109
  IF ~~ THEN GOTO reunion_offer
END

IF ~~ THEN BEGIN reunion_offer
  SAY @1110
  IF ~~ THEN REPLY @1111 GOTO accept_reunion
  IF ~~ THEN REPLY @1112 GOTO decline
END

// --- First meeting ---
IF ~~ THEN BEGIN introduction
  SAY @1113 = @1114
  IF ~~ THEN GOTO recruitment_offer
END

IF ~~ THEN BEGIN recruitment_offer
  SAY @1115
  IF ~~ THEN REPLY @1116 GOTO accept
  IF ~~ THEN REPLY @1112 GOTO decline
END

IF ~~ THEN BEGIN rebuffed
  SAY @1117
  IF ~~ THEN EXIT
END

// --- Joining or waiting ---
IF ~~ THEN BEGIN accept
  SAY @1118
  IF ~~ THEN DO ~SetGlobal("ED#E2KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN accept_reunion
  SAY @1119
  IF ~~ THEN DO ~SetGlobal("ED#E2KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN decline
  SAY @1120
  IF ~~ THEN EXIT
END

// --- Talking to her again before she has joined ---
IF ~Global("ED#E2Met","GLOBAL",1)
Global("ED#E2Reunion","GLOBAL",1)~ THEN BEGIN meet_again_reunion
  SAY @1122
  IF ~~ THEN REPLY @1111 GOTO accept_reunion
  IF ~~ THEN REPLY @1124 GOTO decline
END

IF ~Global("ED#E2Met","GLOBAL",1)
!Global("ED#E2Reunion","GLOBAL",1)~ THEN BEGIN meet_again
  SAY @1121
  IF ~~ THEN REPLY @1123 GOTO accept
  IF ~~ THEN REPLY @1124 GOTO decline
END

// ---------------------------------------------------------------------------
// Dismissal and re-recruitment
// ---------------------------------------------------------------------------
BEGIN ~ED#E2P~

// While she keeps the order's vigil (ED#E2Vigil 2, she left the party for the
// order's hall, and the two-day ED#E2VigilTimer still runs) only the busy line
// opens. Once the two days are over, or once she is back beside the party
// (3), the return talk opens instead (appended by bg2/dlg/romance2.d). Neither dismissal nor rejoining is offered then.
IF ~Global("ED#E2Vigil","GLOBAL",2)
!GlobalTimerExpired("ED#E2VigilTimer","GLOBAL")~ THEN BEGIN ed_vigil_busy
  SAY @7290
  IF ~~ THEN EXIT
END

IF ~Global("ED#E2KickedOut","GLOBAL",0)
!Global("ED#E2Vigil","GLOBAL",2)
!Global("ED#E2Vigil","GLOBAL",3)~ THEN BEGIN dismissed
  SAY @1130
  IF ~~ THEN REPLY @1131 GOTO stay_in_party
  IF ~!Global("Chapter","GLOBAL",%ed_ch_4%)
!Global("Chapter","GLOBAL",%ed_ch_5%)~ THEN REPLY @1132 GOTO wait_here
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN REPLY @1133 GOTO go_to_hall
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN REPLY @1134 GOTO go_to_district
END

IF ~~ THEN BEGIN stay_in_party
  SAY @1135
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @1136
  IF ~~ THEN DO ~SetGlobal("ED#E2KickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN go_to_hall
  SAY @1137
  IF ~~ THEN DO ~SetGlobal("ED#E2KickedOut","GLOBAL",1)
MoveGlobal("%ed_bg2_area%",Myself,[%ed_bg2_x%.%ed_bg2_y%])~ EXIT
END

IF ~~ THEN BEGIN go_to_district
  SAY @1138
  IF ~~ THEN DO ~SetGlobal("ED#E2KickedOut","GLOBAL",1)
MoveGlobal("%ed_bg2_wait_area%",Myself,[%ed_bg2_wait_x%.%ed_bg2_wait_y%])~ EXIT
END

IF ~Global("ED#E2KickedOut","GLOBAL",1)
!Global("ED#E2Vigil","GLOBAL",2)
!Global("ED#E2Vigil","GLOBAL",3)~ THEN BEGIN rejoin_offer
  SAY @1140
  IF ~~ THEN REPLY @1141 DO ~SetGlobal("ED#E2KickedOut","GLOBAL",0)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @1142 GOTO keep_waiting
END

IF ~~ THEN BEGIN keep_waiting
  SAY @1143
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// Joined dialogue. Created empty here; later files append to it, so this file
// must be compiled before them.
// ---------------------------------------------------------------------------
BEGIN ~ED#E2J~
