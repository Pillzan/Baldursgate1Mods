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

// The BG1 flirt track (v0.7.0): with ED#ElaraFlirtEnd 1 (talk 9, the hand in
// Chapter 7) her reunion opens with one warmer line and then goes on as the
// plain reunion. It sets ED#SoDFlirt 1, so a rejoined Elara does not also
// play the in-party talk (bg1/dlg/sod_flirt.d). The lowest WEIGHT, with its
// own chapter 13 stop; ed_sod_closed (WEIGHT #-12) still comes first.
IF WEIGHT #-11 ~Global("ED#ElaraKickedOut","GLOBAL",1)
Global("ED#SoDMet","GLOBAL",0)
Global("ED#ElaraFlirtEnd","GLOBAL",1)
Global("ED#SoDFlirt","GLOBAL",0)
GlobalLT("CHAPTER","GLOBAL",13)
OR(2)
  GlobalGT("CHAPTER","GLOBAL",7)
  Global("SOD_fromimport","GLOBAL",1)~ THEN BEGIN ed_sod_reunion_flirt
  SAY @5120
  IF ~~ THEN DO ~SetGlobal("ED#SoDFlirt","GLOBAL",1)~ GOTO ed_sod_reunion
END

// After the arrest: she cannot follow.
IF WEIGHT #-12 ~GlobalGT("CHAPTER","GLOBAL",12)~ THEN BEGIN ed_sod_closed
  SAY @720
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

// Dismissed in chapter 12 in an area that closes behind the party: Avernus
// and the descent (BD4400-BD4700, entered and left only by cutscenes) and,
// after Avernus, the undercroft and keep of Dragonspear Castle (BD4300,
// BD4100; BDCUT59B and BDCUT60 switch their ways out off for good). In
// chapters 10-11 the party still comes back to BD4300 and BD4100 (BDCUT59B,
// BDCUT60), so "wait here" stays there. Nothing collects her from these
// areas, and the last camp (BD3000) is out of reach from chapter 11 on
// (BD4000 sets NOTRAVEL), so neither "wait here" nor "go to the camp" would
// ever bring her back in SoD. She refuses to leave and stays in the party, as
// the vanilla companions refuse in BD4700 (BDGLINT state 0). The list and how
// it was found: DEVELOPMENT.md, "SoD areas that close behind the party".
IF WEIGHT #-9 ~Global("ED#ElaraKickedOut","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",11)
OR(7)
  AreaCheck("BD4100")
  AreaCheck("BD4300")
  AreaCheck("BD4400")
  AreaCheck("BD4500")
  AreaCheck("BD4600")
  AreaCheck("BD4601")
  AreaCheck("BD4700")~ THEN BEGIN ed_sod_dismissed_closed
  SAY @714
  IF ~~ THEN DO ~JoinParty()~ EXIT
END

// Dismissed from chapter 8 on: as the vanilla SoD companions (BDGLINT,
// BDPARTY), she can go to the current camp of the march, which SoD tracks in
// bd_npc_camp_chapter (2 = BD1000, Coast Way Crossing; 3 = BD7100, Troll Claw
// Woods; 4 = BD3000, the coalition camp), unless she is already in it; from
// 5 on (chapters 11-12) vanilla offers no camp. She can always stay where she
// is. ED#SoDMoved takes the camp's number either way, so the camp scripts
// (bg1/baf/sod_move.baf) only collect her from an earlier stage of the march.
IF WEIGHT #-8 ~Global("ED#ElaraKickedOut","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",7)~ THEN BEGIN ed_sod_dismissed_march
  SAY @130
  IF ~~ THEN REPLY @131 GOTO ed_sod_stay
  IF ~Global("bd_npc_camp_chapter","GLOBAL",2)
!AreaCheck("%ed_sod_camp2_area%")~ THEN REPLY @712 GOTO ed_sod_go_to_camp2
  IF ~Global("bd_npc_camp_chapter","GLOBAL",3)
!AreaCheck("%ed_sod_camp3_area%")~ THEN REPLY @712 GOTO ed_sod_go_to_camp3
  IF ~Global("bd_npc_camp_chapter","GLOBAL",4)
!AreaCheck("%ed_sod_camp_area%")~ THEN REPLY @712 GOTO ed_sod_go_to_camp
  IF ~GlobalLT("bd_npc_camp_chapter","GLOBAL",2)~ THEN REPLY @132 GOTO ed_sod_wait_here
  IF ~Global("bd_npc_camp_chapter","GLOBAL",2)~ THEN REPLY @132 DO ~SetGlobal("ED#SoDMoved","GLOBAL",2)~ GOTO ed_sod_wait_here
  IF ~Global("bd_npc_camp_chapter","GLOBAL",3)~ THEN REPLY @132 DO ~SetGlobal("ED#SoDMoved","GLOBAL",3)~ GOTO ed_sod_wait_here
  IF ~GlobalGT("bd_npc_camp_chapter","GLOBAL",3)~ THEN REPLY @132 DO ~SetGlobal("ED#SoDMoved","GLOBAL",4)~ GOTO ed_sod_wait_here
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

IF ~~ THEN BEGIN ed_sod_wait_here
  SAY @134
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("bd_joined","LOCALS",0)~ EXIT
END

IF ~~ THEN BEGIN ed_sod_go_to_camp2
  SAY @713
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("ED#SoDMoved","GLOBAL",2)
SetGlobal("bd_joined","LOCALS",0)
MoveGlobal("%ed_sod_camp2_area%",Myself,[%ed_sod_camp2_x%.%ed_sod_camp2_y%])~ EXIT
END

IF ~~ THEN BEGIN ed_sod_go_to_camp3
  SAY @713
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("ED#SoDMoved","GLOBAL",3)
SetGlobal("bd_joined","LOCALS",0)
MoveGlobal("%ed_sod_camp3_area%",Myself,[%ed_sod_camp3_x%.%ed_sod_camp3_y%])~ EXIT
END

IF ~~ THEN BEGIN ed_sod_go_to_camp
  SAY @713
  IF ~~ THEN DO ~SetGlobal("ED#ElaraKickedOut","GLOBAL",1)
SetGlobal("ED#SoDMet","GLOBAL",1)
SetGlobal("ED#SoDMoved","GLOBAL",4)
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
