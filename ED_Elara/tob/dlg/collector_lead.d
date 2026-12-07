// Act 3 of Elara's caravan quest in Throne of Bhaal, "The Collector": the lead
// talk, appended to ED#E25J. Compiled from lib/tob_collector.tpa with
// EVALUATE_BUFFER (%ed_tob_talk_delay% from lib/config.tpa). Scheduling:
// tob/baf/ED#E225.baf (ED#E2TobCar 0 -> 1). Text: tob_collector.tra.
//
// A priest of Torm brings her a letter. The opening state branches, with
// mutually exclusive triggers, on the shield and on ED#E2Varrel:
//   shield in party       PartyHasItem("ED#BULWK"): the collector has asked
//                         after it; one line per ED#E2Varrel 1/2/3 (how he
//                         learned who carries it) and a fallback
//   left in the warehouse no shield, ED#E2Caravan 9 (SoA closed at 4 in ToB)
//                         and ED#E2Varrel > 0: his agents took it; one line
//                         per ED#E2Varrel 1/2/3
//   lost after the close  no shield, ED#E2Varrel > 0, ED#E2Caravan not 9 (she
//                         had it and the party parted with it)
//   Varrel sold it        no shield, ED#E2Varrel 0; told with the Bulwark's
//                         story when the player never heard of it
//                         (ED#E2Caravan 0-2, or 9 closed in ToB from 2 or 3:
//                         the SoA lead never played), without it otherwise
//                         (ED#E2Caravan 3-8, or 9 closed in ToB from 4:
//                         ED#E2CarLeadHeard 1, the warehouse lead was heard)
// The state needs Chapter 9: in Chapter 10 Abazigal's Lair cannot be reached,
// and ED#E225 drops a lead still ready (1 -> 0) before it can start.
// Then where he is: camped below Abazigal's Lair (AR6000). Every reply sets
// ED#E2TobCar 2, ED#E2TobCarShield (1 in the shield branch, 0 otherwise),
// restarts ED#E2TobTimer, reveals AR6000 on the world map (Balthazar normally
// does, in Chapter 9) and adds the journal entry "The Collector".

APPEND ~ED#E25J~

IF ~Global("ED#E2TobCar","GLOBAL",1)
Global("Chapter","GLOBAL",%ed_ch_9%)~ THEN BEGIN ed_tcl
  SAY @4602
  IF ~PartyHasItem("ED#BULWK") Global("ED#E2Varrel","GLOBAL",1)~ THEN GOTO ed_tcl_s1
  IF ~PartyHasItem("ED#BULWK") Global("ED#E2Varrel","GLOBAL",2)~ THEN GOTO ed_tcl_s2
  IF ~PartyHasItem("ED#BULWK") Global("ED#E2Varrel","GLOBAL",3)~ THEN GOTO ed_tcl_s3
  IF ~PartyHasItem("ED#BULWK") !Global("ED#E2Varrel","GLOBAL",1) !Global("ED#E2Varrel","GLOBAL",2) !Global("ED#E2Varrel","GLOBAL",3)~ THEN GOTO ed_tcl_s0
  IF ~!PartyHasItem("ED#BULWK") Global("ED#E2Caravan","GLOBAL",9) Global("ED#E2Varrel","GLOBAL",1)~ THEN GOTO ed_tcl_w1
  IF ~!PartyHasItem("ED#BULWK") Global("ED#E2Caravan","GLOBAL",9) Global("ED#E2Varrel","GLOBAL",2)~ THEN GOTO ed_tcl_w2
  IF ~!PartyHasItem("ED#BULWK") Global("ED#E2Caravan","GLOBAL",9) GlobalGT("ED#E2Varrel","GLOBAL",2)~ THEN GOTO ed_tcl_w3
  IF ~!PartyHasItem("ED#BULWK") !Global("ED#E2Caravan","GLOBAL",9) GlobalGT("ED#E2Varrel","GLOBAL",0)~ THEN GOTO ed_tcl_lost
  IF ~!PartyHasItem("ED#BULWK") !GlobalGT("ED#E2Varrel","GLOBAL",0) !Global("ED#E2CarLeadHeard","GLOBAL",1) OR(2) !GlobalGT("ED#E2Caravan","GLOBAL",2) Global("ED#E2Caravan","GLOBAL",9)~ THEN GOTO ed_tcl_tell
  IF ~!PartyHasItem("ED#BULWK") !GlobalGT("ED#E2Varrel","GLOBAL",0) GlobalGT("ED#E2Caravan","GLOBAL",2) !Global("ED#E2Caravan","GLOBAL",9)~ THEN GOTO ed_tcl_sold
  IF ~!PartyHasItem("ED#BULWK") !GlobalGT("ED#E2Varrel","GLOBAL",0) Global("ED#E2CarLeadHeard","GLOBAL",1)~ THEN GOTO ed_tcl_sold
END

// --- She has the shield ------------------------------------------------------
IF ~~ THEN BEGIN ed_tcl_s1
  SAY @4603 = @4604
  IF ~~ THEN GOTO ed_tcl_where_s
END

IF ~~ THEN BEGIN ed_tcl_s2
  SAY @4603 = @4605
  IF ~~ THEN GOTO ed_tcl_where_s
END

IF ~~ THEN BEGIN ed_tcl_s3
  SAY @4603 = @4606
  IF ~~ THEN GOTO ed_tcl_where_s
END

IF ~~ THEN BEGIN ed_tcl_s0
  SAY @4603 = @4607
  IF ~~ THEN GOTO ed_tcl_where_s
END

// --- She has not -------------------------------------------------------------
IF ~~ THEN BEGIN ed_tcl_w1
  SAY @4608 = @4609
  IF ~~ THEN GOTO ed_tcl_where_l
END

IF ~~ THEN BEGIN ed_tcl_w2
  SAY @4608 = @4610
  IF ~~ THEN GOTO ed_tcl_where_l
END

IF ~~ THEN BEGIN ed_tcl_w3
  SAY @4608 = @4611
  IF ~~ THEN GOTO ed_tcl_where_l
END

IF ~~ THEN BEGIN ed_tcl_lost
  SAY @4612
  IF ~~ THEN GOTO ed_tcl_where_l
END

IF ~~ THEN BEGIN ed_tcl_tell
  SAY @4613 = @4614 = @4615
  IF ~~ THEN GOTO ed_tcl_where_l
END

IF ~~ THEN BEGIN ed_tcl_sold
  SAY @4616
  IF ~~ THEN GOTO ed_tcl_where_l
END

// --- Where he is -------------------------------------------------------------
IF ~~ THEN BEGIN ed_tcl_where_s
  SAY @4617
  IF ~~ THEN REPLY @4620 DO ~SetGlobal("ED#E2TobCar","GLOBAL",2) SetGlobal("ED#E2TobCarShield","GLOBAL",1) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%) RevealAreaOnMap("AR6000")~ UNSOLVED_JOURNAL @4626 GOTO ed_tcl_go
  IF ~~ THEN REPLY @4621 DO ~SetGlobal("ED#E2TobCar","GLOBAL",2) SetGlobal("ED#E2TobCarShield","GLOBAL",1) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%) RevealAreaOnMap("AR6000")~ UNSOLVED_JOURNAL @4626 GOTO ed_tcl_fight
  IF ~~ THEN REPLY @4622 DO ~SetGlobal("ED#E2TobCar","GLOBAL",2) SetGlobal("ED#E2TobCarShield","GLOBAL",1) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%) RevealAreaOnMap("AR6000")~ UNSOLVED_JOURNAL @4626 GOTO ed_tcl_later
END

IF ~~ THEN BEGIN ed_tcl_where_l
  SAY @4618 = @4619
  IF ~~ THEN REPLY @4620 DO ~SetGlobal("ED#E2TobCar","GLOBAL",2) SetGlobal("ED#E2TobCarShield","GLOBAL",0) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%) RevealAreaOnMap("AR6000")~ UNSOLVED_JOURNAL @4627 GOTO ed_tcl_go
  IF ~~ THEN REPLY @4621 DO ~SetGlobal("ED#E2TobCar","GLOBAL",2) SetGlobal("ED#E2TobCarShield","GLOBAL",0) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%) RevealAreaOnMap("AR6000")~ UNSOLVED_JOURNAL @4627 GOTO ed_tcl_fight
  IF ~~ THEN REPLY @4622 DO ~SetGlobal("ED#E2TobCar","GLOBAL",2) SetGlobal("ED#E2TobCarShield","GLOBAL",0) RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%) RevealAreaOnMap("AR6000")~ UNSOLVED_JOURNAL @4627 GOTO ed_tcl_later
END

IF ~~ THEN BEGIN ed_tcl_go
  SAY @4623
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tcl_fight
  SAY @4624
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_tcl_later
  SAY @4625
  IF ~~ THEN EXIT
END

END
