// Elara Dawnshield in Throne of Bhaal - post dialogue. Text: tob_elara.tra.
//
// ED#E25P : summoning by the Fate Spirit (dialogue of ED#E2T.CRE) and, once
//           she has left a ToB party, dismissal and rejoining
//           (PDIALOG.2DA 25POST_DIALOG_FILE)
// ED#E25J : joined dialogue in ToB, created empty here; talks.d and aldric.d
//           append to it, so this file is compiled first.
//
// Globals: ED#E2Summoned (1 asked, 2 met in ToB), ED#E2Met (1 = she has met
// the player before), ED#E2KickedOut (0 in party, 1 dismissed and waiting).
// Every state trigger excludes the others.

BEGIN ~ED#E25P~

// --- Summoned: she knows the player --------------------------------------
IF ~Global("ED#E2Summoned","GLOBAL",1)
Global("ED#E2Met","GLOBAL",1)~ THEN BEGIN summoned_known
  SAY @4030
  IF ~~ THEN REPLY @4031 GOTO summoned_join
  IF ~~ THEN REPLY @4032 GOTO summoned_wait
END

// --- Summoned: a stranger ----------------------------------------------------
IF ~Global("ED#E2Summoned","GLOBAL",1)
!Global("ED#E2Met","GLOBAL",1)~ THEN BEGIN summoned_stranger
  SAY @4033 = @4034
  IF ~~ THEN REPLY @4035 GOTO summoned_join
  IF ~~ THEN REPLY @4032 GOTO summoned_wait
END

IF ~~ THEN BEGIN summoned_join
  SAY @4036
  IF ~~ THEN DO ~SetGlobal("ED#E2Summoned","GLOBAL",2)
SetGlobal("ED#E2Met","GLOBAL",1)
SetGlobal("ED#E2KickedOut","GLOBAL",0)
JoinParty()~ EXIT
END

IF ~~ THEN BEGIN summoned_wait
  SAY @4037
  IF ~~ THEN DO ~SetGlobal("ED#E2Summoned","GLOBAL",2)
SetGlobal("ED#E2Met","GLOBAL",1)
SetGlobal("ED#E2KickedOut","GLOBAL",1)~ EXIT
END

// --- Dismissal ---------------------------------------------------------------
IF ~!Global("ED#E2Summoned","GLOBAL",1)
Global("ED#E2KickedOut","GLOBAL",0)~ THEN BEGIN dismissed
  SAY @4040
  IF ~~ THEN REPLY @4041 GOTO stay_in_party
  IF ~~ THEN REPLY @4042 GOTO wait_here
  IF ~!AreaCheck("AR4500")
!AreaCheck("AR4000")
!AreaCheck("AR6200")~ THEN REPLY @4043 GOTO to_pocket_plane
END

IF ~~ THEN BEGIN stay_in_party
  SAY @4044
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN wait_here
  SAY @4045
  IF ~~ THEN DO ~SetGlobal("ED#E2KickedOut","GLOBAL",1)~ EXIT
END

IF ~~ THEN BEGIN to_pocket_plane
  SAY @4046
  IF ~~ THEN DO ~SetGlobal("ED#E2KickedOut","GLOBAL",1)
CreateVisualEffectObject("SPDIMNDR",Myself)
Wait(2)
MoveBetweenAreas("AR4500",[1999.1218],0)~ EXIT
END

// --- Rejoining ---------------------------------------------------------------
IF ~!Global("ED#E2Summoned","GLOBAL",1)
Global("ED#E2KickedOut","GLOBAL",1)~ THEN BEGIN rejoin_offer
  SAY @4047
  IF ~~ THEN REPLY @4048 DO ~SetGlobal("ED#E2KickedOut","GLOBAL",0)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @4049 GOTO keep_waiting
END

IF ~~ THEN BEGIN keep_waiting
  SAY @4050
  IF ~~ THEN EXIT
END

// ---------------------------------------------------------------------------
// Joined dialogue in ToB.
// ---------------------------------------------------------------------------
BEGIN ~ED#E25J~
