// Act 3 of Elara's caravan quest in Throne of Bhaal, "The Collector": her
// close, appended to ED#E25J. Compiled from lib/tob_collector.tpa with
// EVALUATE_BUFFER (%ed_tob_talk_delay% from lib/config.tpa). Started by the
// close start blocks in tob/baf/ED#E225.baf once the fight is won. Text:
// tob_collector.tra.
//
// One state per outcome of the collector's dialogue (tob/dlg/collector.d),
// with the start block's conditions: ED#E2TobCar 2, ED#E2Coll set and all six
// of his band dead (shared death variable ED#COLLM), and on a kill (1) Ishaq
// dead too. Each state has two paths, mutually exclusive on the shield:
//   PartyHasItem("ED#BULWK")   the old shield is destroyed wherever it is in
//                              the party (ActionOverride(PlayerN,
//                              DestroyItem), which also removes an equipped
//                              copy; TakePartyItem would drop it at her feet
//                              if her pack were full), then ED#BULWK3 is
//                              given: the Bulwark wakes in her hands
//                              (ed_tcc_wake)
//   !PartyHasItem("ED#BULWK")  ED#BULWK3 is given straight: she takes the
//                              shield from his baggage and it wakes there
//                              (ed_tcc_found)
// So the shield is never duplicated, whether it was sold or dropped between
// the lead and the close. Every path sets ED#E2TobCar 3, restarts the ToB
// timer, gives the party 50000 XP and closes the journal entry "The
// Collector". The hoard item ED#COLLI: on a kill it is on his body (dropped
// from ED#COLL.CRE; the line and the journal say so); on 2 and 3 he walked
// out with his copy, so the close gives it (tob/baf/coll.baf takes his copy if
// he is still in sight).

APPEND ~ED#E25J~

// --- Killed (ED#E2Coll 1) -----------------------------------------------------
IF ~Global("ED#E2TobCar","GLOBAL",2)
Global("ED#E2Coll","GLOBAL",1)
Dead("ED#COLL")
NumDeadGT("ED#COLLM",5)~ THEN BEGIN ed_tcc_kill
  SAY @4700 = @4701
  IF ~PartyHasItem("ED#BULWK")~ THEN DO ~SetGlobal("ED#E2TobCar","GLOBAL",3)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)
AddexperienceParty(50000)
ActionOverride(Player1,DestroyItem("ED#BULWK"))
ActionOverride(Player2,DestroyItem("ED#BULWK"))
ActionOverride(Player3,DestroyItem("ED#BULWK"))
ActionOverride(Player4,DestroyItem("ED#BULWK"))
ActionOverride(Player5,DestroyItem("ED#BULWK"))
ActionOverride(Player6,DestroyItem("ED#BULWK"))
GiveItemCreate("ED#BULWK3","ED#E2",1,0,0)~ SOLVED_JOURNAL @4720 GOTO ed_tcc_wake
  IF ~!PartyHasItem("ED#BULWK")~ THEN DO ~SetGlobal("ED#E2TobCar","GLOBAL",3)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)
AddexperienceParty(50000)
GiveItemCreate("ED#BULWK3","ED#E2",1,0,0)~ SOLVED_JOURNAL @4720 GOTO ed_tcc_found
END

// --- Handed to Torm's temple (ED#E2Coll 2) ------------------------------------
IF ~Global("ED#E2TobCar","GLOBAL",2)
Global("ED#E2Coll","GLOBAL",2)
NumDeadGT("ED#COLLM",5)~ THEN BEGIN ed_tcc_temple
  SAY @4702 = @4704
  IF ~PartyHasItem("ED#BULWK")~ THEN DO ~SetGlobal("ED#E2TobCar","GLOBAL",3)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)
AddexperienceParty(50000)
GiveItemCreate("ED#COLLI",Player1,1,0,0)
ActionOverride(Player1,DestroyItem("ED#BULWK"))
ActionOverride(Player2,DestroyItem("ED#BULWK"))
ActionOverride(Player3,DestroyItem("ED#BULWK"))
ActionOverride(Player4,DestroyItem("ED#BULWK"))
ActionOverride(Player5,DestroyItem("ED#BULWK"))
ActionOverride(Player6,DestroyItem("ED#BULWK"))
GiveItemCreate("ED#BULWK3","ED#E2",1,0,0)~ SOLVED_JOURNAL @4721 GOTO ed_tcc_wake
  IF ~!PartyHasItem("ED#BULWK")~ THEN DO ~SetGlobal("ED#E2TobCar","GLOBAL",3)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)
AddexperienceParty(50000)
GiveItemCreate("ED#COLLI",Player1,1,0,0)
GiveItemCreate("ED#BULWK3","ED#E2",1,0,0)~ SOLVED_JOURNAL @4721 GOTO ed_tcc_found
END

// --- Let go without his relics (ED#E2Coll 3) ----------------------------------
IF ~Global("ED#E2TobCar","GLOBAL",2)
Global("ED#E2Coll","GLOBAL",3)
NumDeadGT("ED#COLLM",5)~ THEN BEGIN ed_tcc_spare
  SAY @4703 = @4704
  IF ~PartyHasItem("ED#BULWK")~ THEN DO ~SetGlobal("ED#E2TobCar","GLOBAL",3)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)
AddexperienceParty(50000)
GiveItemCreate("ED#COLLI",Player1,1,0,0)
ActionOverride(Player1,DestroyItem("ED#BULWK"))
ActionOverride(Player2,DestroyItem("ED#BULWK"))
ActionOverride(Player3,DestroyItem("ED#BULWK"))
ActionOverride(Player4,DestroyItem("ED#BULWK"))
ActionOverride(Player5,DestroyItem("ED#BULWK"))
ActionOverride(Player6,DestroyItem("ED#BULWK"))
GiveItemCreate("ED#BULWK3","ED#E2",1,0,0)~ SOLVED_JOURNAL @4722 GOTO ed_tcc_wake
  IF ~!PartyHasItem("ED#BULWK")~ THEN DO ~SetGlobal("ED#E2TobCar","GLOBAL",3)
RealSetGlobalTimer("ED#E2TobTimer","GLOBAL",%ed_tob_talk_delay%)
AddexperienceParty(50000)
GiveItemCreate("ED#COLLI",Player1,1,0,0)
GiveItemCreate("ED#BULWK3","ED#E2",1,0,0)~ SOLVED_JOURNAL @4722 GOTO ed_tcc_found
END

// --- The Bulwark wakes --------------------------------------------------------
// She carried it here.
IF ~~ THEN BEGIN ed_tcc_wake
  SAY @4705 = @4707
  IF ~~ THEN EXIT
END

// It was in his baggage.
IF ~~ THEN BEGIN ed_tcc_found
  SAY @4706 = @4707
  IF ~~ THEN EXIT
END

END
