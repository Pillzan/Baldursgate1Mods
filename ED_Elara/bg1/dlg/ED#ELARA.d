// Elara Dawnshield - dialogue.
//
// ED#ELARA : pre-recruitment dialogue (CRE dialog file)
// ED#ELARP : post-dialogue, used while dismissed (PDIALOG.2DA POST_DIALOG_FILE)
// ED#ELARJ : joined dialogue (talks and interjections are appended to it)
//
// Compiled with EVALUATE_BUFFER: %ed_wait_*% and %ed_candlekeep_check% come
// from ED_Elara.tp2 / lib/config.tpa.
//
// Globals:
//   ED#ElaraMet        0 = never spoken to, 1 = first conversation done
//   ED#ElaraKickedOut  0 = in party (or never joined), 1 = dismissed and waiting

// ---------------------------------------------------------------------------
// Pre-recruitment
// ---------------------------------------------------------------------------
BEGIN ~ED#ELARA~

IF ~Global("ED#ElaraMet","GLOBAL",0)~ THEN BEGIN first_meeting
  SAY @100
  IF ~~ THEN REPLY @101 DO ~SetGlobal("ED#ElaraMet","GLOBAL",1)~ GOTO uncertain_road
  IF ~~ THEN REPLY @102 DO ~SetGlobal("ED#ElaraMet","GLOBAL",1)~ GOTO introduction
  IF ~~ THEN REPLY @103 DO ~SetGlobal("ED#ElaraMet","GLOBAL",1)~ GOTO rebuffed
END

IF ~~ THEN BEGIN uncertain_road
  SAY @104
  IF ~~ THEN GOTO recruitment_offer
END

IF ~~ THEN BEGIN introduction
  SAY @105
  IF ~~ THEN GOTO recruitment_offer
END

IF ~~ THEN BEGIN rebuffed
  SAY @106
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN recruitment_offer
  SAY @110 = @111
  IF ~~ THEN REPLY @112 GOTO accept
  IF ~~ THEN REPLY @114 GOTO decline
END

IF ~~ THEN BEGIN accept
  SAY @113
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN decline
  SAY @115
  IF ~~ THEN EXIT
END

IF ~Global("ED#ElaraMet","GLOBAL",1)~ THEN BEGIN meet_again
  SAY @120
  IF ~~ THEN REPLY @112 GOTO accept
  IF ~~ THEN REPLY @114 GOTO decline
END

// ---------------------------------------------------------------------------
// Dismissal and re-recruitment
// ---------------------------------------------------------------------------
BEGIN ~ED#ELARP~

// Dismissed inside Candlekeep: the area closes after the prologue, so the
// only way to part is to send her to the Friendly Arm Inn.
IF ~Global("ED#ElaraKickedOut","GLOBAL",0)
%ed_candlekeep_check%~ THEN BEGIN dismissed_in_candlekeep
  SAY @130
  IF ~~ THEN REPLY @131 GOTO stay_in_party
  IF ~~ THEN REPLY @133 GOTO go_to_inn
END

IF ~Global("ED#ElaraKickedOut","GLOBAL",0)~ THEN BEGIN dismissed
  SAY @130
  IF ~~ THEN REPLY @131 GOTO stay_in_party
  IF ~~ THEN REPLY @132 GOTO wait_here
  IF ~~ THEN REPLY @133 GOTO go_to_inn
END

IF ~~ THEN BEGIN stay_in_party
  SAY @136
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @134
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN go_to_inn
  SAY @135
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
MoveGlobal("%ed_wait_area%",Myself,[%ed_wait_x%.%ed_wait_y%])~ EXIT
END

IF ~Global("ED#ElaraKickedOut","GLOBAL",1)~ THEN BEGIN rejoin_offer
  SAY @140
  IF ~~ THEN REPLY @141 DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",0)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @142 GOTO keep_waiting
END

// bd_joined (SoD's own LOCALS flag of a dismissed companion) back to 0, as in
// bg1/dlg/sod.d: from the SoD rejoin offer, SoD's BDPARTY script would
// otherwise start this dialogue again and again. Unused outside SoD.
IF ~~ THEN BEGIN keep_waiting
  SAY @143
  IF ~~ THEN DO ~SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

// ---------------------------------------------------------------------------
// Joined dialogue: talks (bg1/dlg/talks.d) and interjections (bg1/dlg/interjections.d)
// are appended to this file.
// ---------------------------------------------------------------------------
BEGIN ~ED#ELARJ~
