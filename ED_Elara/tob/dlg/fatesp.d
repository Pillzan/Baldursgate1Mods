// The Fate Spirit (FATESP.DLG) in the pocket plane: one more name in the list
// of state 6. AR4500.BCS creates her (tob/baf/ar4500.baf), then her ToB
// override script starts her greeting (ED#E25P).
EXTEND_BOTTOM ~FATESP~ 6
  IF ~!Dead("%ed_dv%")
!InMyArea("%ed_dv%")
Global("ED#E2Summoned","GLOBAL",0)~ THEN REPLY @4029 DO ~SetGlobal("ED#E2Summoned","GLOBAL",1)~ GOTO 8
END
