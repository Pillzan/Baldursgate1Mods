// Siege of Dragonspear: reunion and dismissal in ED#ELARP, Elara's post
// dialogue (BDDIALOG.2DA row) while she is out of the party in SoD. Compiled
// by lib/sod.tpa with EVALUATE_BUFFER after bg1/dlg/ED#ELARA.d has created
// ED#ELARP. Text in tra/english/sod.tra (and @130-@136 of bg1_elara.tra).
//
// The WEIGHTs put these states before the BG1 states of ED#ELARP, whose
// "go to the Friendly Arm Inn" choice cannot work once the party has left BG1.
// In SoD = CHAPTER above 7, or SOD_fromimport 1 (set by the BG1 to SoD
// transition, BDSODTRN), for SoD's own part of chapter 7.
//
// Globals:
//   ED#SoDMet    1 after the SoD reunion greeting (or if she was in the party
//                when SoD reached Baldur's Gate, bg1/baf/sod_move.baf)
//   ED#SoDMoved  where she has been placed for SoD (bg1/baf/sod_move.baf)
//   bd_joined    SoD's own LOCALS flag of a dismissed companion; set back to 0
//                when she stays out of the party, as the vanilla SoD
//                companions' dialogues do, so SoD's BDPARTY script lets her be.
//
// Rejoining after the reunion uses the BG1 state rejoin_offer (@140). From
// CHAPTER 13 (the arrest) ed_sod_closed comes first and offers no rejoin.

APPEND ~ED#ELARP~

// After the arrest: she cannot follow.
IF WEIGHT #-10 ~GlobalGT("CHAPTER","GLOBAL",12)~ THEN BEGIN ed_sod_closed
  SAY @720
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

// Dismissed at the coalition camp, where the party keeps coming back: she
// stays (vanilla SoD offers no camp move when the companion is already there).
IF WEIGHT #-9 ~Global("ED#ElaraKickedOut","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",7)
AreaCheck("%ed_sod_camp_area%")~ THEN BEGIN ed_sod_dismissed_at_camp
  SAY @130
  IF ~~ THEN REPLY @131 GOTO ed_sod_stay
  IF ~~ THEN REPLY @132 GOTO ed_sod_wait_at_camp
END

// Dismissed anywhere else from chapter 8 on: the party does not come back to
// the places of the march, so she waits at the camp.
IF WEIGHT #-8 ~Global("ED#ElaraKickedOut","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",7)~ THEN BEGIN ed_sod_dismissed_march
  SAY @130
  IF ~~ THEN REPLY @131 GOTO ed_sod_stay
  IF ~~ THEN REPLY @712 GOTO ed_sod_go_to_camp
END

// Dismissed in SoD's part of chapter 7, in the Ducal Palace: she stays.
IF WEIGHT #-7 ~Global("ED#ElaraKickedOut","GLOBAL",0)
Global("SOD_fromimport","GLOBAL",1)
AreaCheck("%ed_sod_area%")~ THEN BEGIN ed_sod_dismissed_at_palace
  SAY @130
  IF ~~ THEN REPLY @131 GOTO ed_sod_stay
  IF ~~ THEN REPLY @132 GOTO ed_sod_wait_at_palace
END

// Dismissed elsewhere in SoD's chapter 7 (Korlasz's tomb, the city): she
// waits at the palace.
IF WEIGHT #-6 ~Global("ED#ElaraKickedOut","GLOBAL",0)
Global("SOD_fromimport","GLOBAL",1)~ THEN BEGIN ed_sod_dismissed_city
  SAY @130
  IF ~~ THEN REPLY @131 GOTO ed_sod_stay
  IF ~~ THEN REPLY @710 GOTO ed_sod_go_to_palace
END

// First talk in SoD after she was moved to a rejoin point.
IF WEIGHT #-5 ~Global("ED#ElaraKickedOut","GLOBAL",1)
Global("ED#SoDMet","GLOBAL",0)
OR(2)
  GlobalGT("CHAPTER","GLOBAL",7)
  Global("SOD_fromimport","GLOBAL",1)~ THEN BEGIN ed_sod_reunion
  SAY @700
  IF ~~ THEN REPLY @701 DO ~SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("ED#ElaraKickedOut","GLOBAL",0)
JoinParty()~ EXIT
  IF ~~ THEN REPLY @702 DO ~SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ GOTO ed_sod_reunion_wait
END

IF ~~ THEN BEGIN ed_sod_reunion_wait
  SAY @703
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_sod_stay
  SAY @136
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

IF ~~ THEN BEGIN ed_sod_wait_at_camp
  SAY @134
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("ED#SoDMoved","GLOBAL",2)
SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

IF ~~ THEN BEGIN ed_sod_go_to_camp
  SAY @713
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("ED#SoDMoved","GLOBAL",2)
SetGlobal("bd_joined","LOCALS",0)
MoveGlobal("%ed_sod_camp_area%",Myself,[%ed_sod_camp_x%.%ed_sod_camp_y%])~ EXIT
END

IF ~~ THEN BEGIN ed_sod_wait_at_palace
  SAY @134
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("ED#SoDMoved","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

IF ~~ THEN BEGIN ed_sod_go_to_palace
  SAY @711
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("ED#SoDMoved","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)
MoveGlobal("%ed_sod_area%",Myself,[%ed_sod_x%.%ed_sod_y%])~ EXIT
END

END
