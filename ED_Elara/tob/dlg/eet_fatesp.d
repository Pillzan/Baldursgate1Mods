// EET only, used by lib/tob.tpa instead of tob/dlg/fatesp.d. The Fate Spirit
// (FATESP.DLG) in the pocket plane: her name in the list of state 6, as EET's
// own entries are made (EET core v15.0), but with ED#E2Summoned only:
//   - alive, not in the party and not already in the pocket plane:
//     ED#E2Summoned 1 and state 8 ("As you wish"); AR4500 then moves the
//     Elara who exists or creates ED#E2T (tob/baf/eet_ar4500.baf);
//   - dead: state 10, the vanilla answer that the one sought is dead (where
//     EET's own Dead() replies go). Nothing is set, as nothing can change.
// ED#E2Summoned keeps its meanings (0 never, 1 asked, 2 met in ToB or in a ToB
// party), which ED#E25P and ED#E225 rely on. EET's FATESP and AR4000 do not
// name her (tools/tests/eet-tob-gate.py).
EXTEND_BOTTOM ~FATESP~ 6
  IF ~Global("ED#E2Summoned","GLOBAL",0)
Dead("%ed_dv%")~ THEN REPLY @4029 GOTO 10
  IF ~!Dead("%ed_dv%")
!InParty("%ed_dv%")
!InMyArea("%ed_dv%")
Global("ED#E2Summoned","GLOBAL",0)~ THEN REPLY @4029 DO ~SetGlobal("ED#E2Summoned","GLOBAL",1)~ GOTO 8
END
