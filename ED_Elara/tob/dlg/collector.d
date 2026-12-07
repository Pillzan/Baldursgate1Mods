// Ishaq yn Dalaar, the collector (ED#COLL.DLG), act 3 of the caravan quest in
// Throne of Bhaal. He waits with his band below Abazigal's Lair (AR6000,
// created by tob/baf/ar6000.baf) and starts this dialogue himself when he sees
// the party (tob/baf/coll.baf). Needs ED#E25J (Elara's ToB joined dialogue).
// Text: tob_collector.tra @4630-@4685.
//
// He opens by offering to buy the shield (PartyHasItem("ED#BULWK")) or to sell
// it back (the shield is in his baggage). Before the choice Elara says one line
// that looks back on Varrel (ED#E2Varrel 1-3), on Hask alone (ED#E2Varrel 0,
// ED#E2Hask > 0), or neither (Elara first met in ToB). The player's reply sets
// ED#E2Coll:
//   1 kill     he turns hostile; his band follows (tob/baf/collm.baf)
//   2 temple   his band fights; he leaves to give himself up once all six are
//              dead (tob/baf/coll.baf); ReputationInc(1)
//   3 let go   Elara objects, then accepts; he leaves at once without his
//              relics; his band fights anyway (they were promised the hoard)
// Every outcome has an alternate line for a band already dead
// (NumDeadGT("ED#COLLM",5): all six share the death variable ED#COLLM), which
// describes no living men. While a fight remains, the outcome updates the
// journal entry "The Collector" with what is left to do. The rewards (shield,
// hoard item) come only from Elara's close in ED#E25J. Every line of Elara's
// here needs IsValidForPartyDialogue("%ed_dv%").

BEGIN ~ED#COLL~

// --- Opening: the shield in the party, he wants to buy it --------------------
CHAIN IF ~Global("ED#E2Coll","GLOBAL",0)
IsValidForPartyDialogue("%ed_dv%")
PartyHasItem("ED#BULWK")~ THEN ~ED#COLL~ c_open_buy
  @4640
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @4641
  == ~ED#COLL~ @4642
END
  IF ~~ THEN REPLY @4647 EXTERN ~ED#COLL~ c_buy
  IF ~~ THEN REPLY @4648 EXTERN ~ED#COLL~ c_buy

// --- Opening: the shield in his baggage, he offers to sell it back -----------
CHAIN IF ~Global("ED#E2Coll","GLOBAL",0)
IsValidForPartyDialogue("%ed_dv%")
!PartyHasItem("ED#BULWK")~ THEN ~ED#COLL~ c_open_sell
  @4643
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @4644
  == ~ED#COLL~ @4645
END
  IF ~~ THEN REPLY @4647 EXTERN ~ED#COLL~ c_sell
  IF ~~ THEN REPLY @4648 EXTERN ~ED#COLL~ c_sell

// --- Elara before the choice ---------------------------------------------------
CHAIN ~ED#E25J~ ed_cl_varrel1
  @4655
EXTERN ~ED#COLL~ c_choice

CHAIN ~ED#E25J~ ed_cl_varrel2
  @4656
EXTERN ~ED#COLL~ c_choice

CHAIN ~ED#E25J~ ed_cl_varrel3
  @4657
EXTERN ~ED#COLL~ c_choice

CHAIN ~ED#E25J~ ed_cl_hask
  @4658
EXTERN ~ED#COLL~ c_choice

CHAIN ~ED#E25J~ ed_cl_none
  @4659
EXTERN ~ED#COLL~ c_choice

// --- Let go: Elara objects, then accepts (band alive, band dead) ---------------
CHAIN ~ED#E25J~ ed_cl_spare
  @4669
EXTERN ~ED#COLL~ c_spare

CHAIN ~ED#E25J~ ed_cl_spare_nomen
  @4669
EXTERN ~ED#COLL~ c_spare_nomen

APPEND ~ED#COLL~

// Opening when Elara cannot talk (the player clicks him without her).
IF ~Global("ED#E2Coll","GLOBAL",0)
!IsValidForPartyDialogue("%ed_dv%")~ THEN BEGIN c_open_alone
  SAY @4646
  IF ~PartyHasItem("ED#BULWK")~ THEN REPLY @4647 GOTO c_buy
  IF ~PartyHasItem("ED#BULWK")~ THEN REPLY @4648 GOTO c_buy
  IF ~!PartyHasItem("ED#BULWK")~ THEN REPLY @4647 GOTO c_sell
  IF ~!PartyHasItem("ED#BULWK")~ THEN REPLY @4648 GOTO c_sell
END

// The offer, then Elara's line (mutually exclusive transitions, the same in
// both offer states).
IF ~~ THEN BEGIN c_buy
  SAY @4650 = @4651
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Varrel","GLOBAL",1)~ THEN EXTERN ~ED#E25J~ ed_cl_varrel1
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Varrel","GLOBAL",2)~ THEN EXTERN ~ED#E25J~ ed_cl_varrel2
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Varrel","GLOBAL",3)~ THEN EXTERN ~ED#E25J~ ed_cl_varrel3
  IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Varrel","GLOBAL",1) !Global("ED#E2Varrel","GLOBAL",2) !Global("ED#E2Varrel","GLOBAL",3) GlobalGT("ED#E2Hask","GLOBAL",0)~ THEN EXTERN ~ED#E25J~ ed_cl_hask
  IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Varrel","GLOBAL",1) !Global("ED#E2Varrel","GLOBAL",2) !Global("ED#E2Varrel","GLOBAL",3) !GlobalGT("ED#E2Hask","GLOBAL",0)~ THEN EXTERN ~ED#E25J~ ed_cl_none
  IF ~!IsValidForPartyDialogue("%ed_dv%")~ THEN GOTO c_choice
END

IF ~~ THEN BEGIN c_sell
  SAY @4652 = @4653
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Varrel","GLOBAL",1)~ THEN EXTERN ~ED#E25J~ ed_cl_varrel1
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Varrel","GLOBAL",2)~ THEN EXTERN ~ED#E25J~ ed_cl_varrel2
  IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Varrel","GLOBAL",3)~ THEN EXTERN ~ED#E25J~ ed_cl_varrel3
  IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Varrel","GLOBAL",1) !Global("ED#E2Varrel","GLOBAL",2) !Global("ED#E2Varrel","GLOBAL",3) GlobalGT("ED#E2Hask","GLOBAL",0)~ THEN EXTERN ~ED#E25J~ ed_cl_hask
  IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Varrel","GLOBAL",1) !Global("ED#E2Varrel","GLOBAL",2) !Global("ED#E2Varrel","GLOBAL",3) !GlobalGT("ED#E2Hask","GLOBAL",0)~ THEN EXTERN ~ED#E25J~ ed_cl_none
  IF ~!IsValidForPartyDialogue("%ed_dv%")~ THEN GOTO c_choice
END

// The choice: every reply sets ED#E2Coll; each outcome has a band-alive and a
// band-dead branch.
IF ~~ THEN BEGIN c_choice
  SAY @4662
  IF ~!NumDeadGT("ED#COLLM",5)~ THEN REPLY @4663 DO ~SetGlobal("ED#E2Coll","GLOBAL",1)~ GOTO c_kill
  IF ~NumDeadGT("ED#COLLM",5)~ THEN REPLY @4663 DO ~SetGlobal("ED#E2Coll","GLOBAL",1)~ GOTO c_kill_nomen
  IF ~!NumDeadGT("ED#COLLM",5)~ THEN REPLY @4664 DO ~SetGlobal("ED#E2Coll","GLOBAL",2)~ GOTO c_temple
  IF ~NumDeadGT("ED#COLLM",5)~ THEN REPLY @4664 DO ~SetGlobal("ED#E2Coll","GLOBAL",2)~ GOTO c_temple_nomen
  IF ~IsValidForPartyDialogue("%ed_dv%") !NumDeadGT("ED#COLLM",5)~ THEN REPLY @4665 DO ~SetGlobal("ED#E2Coll","GLOBAL",3)~ EXTERN ~ED#E25J~ ed_cl_spare
  IF ~IsValidForPartyDialogue("%ed_dv%") NumDeadGT("ED#COLLM",5)~ THEN REPLY @4665 DO ~SetGlobal("ED#E2Coll","GLOBAL",3)~ EXTERN ~ED#E25J~ ed_cl_spare_nomen
  IF ~!IsValidForPartyDialogue("%ed_dv%") !NumDeadGT("ED#COLLM",5)~ THEN REPLY @4665 DO ~SetGlobal("ED#E2Coll","GLOBAL",3)~ GOTO c_spare
  IF ~!IsValidForPartyDialogue("%ed_dv%") NumDeadGT("ED#COLLM",5)~ THEN REPLY @4665 DO ~SetGlobal("ED#E2Coll","GLOBAL",3)~ GOTO c_spare_nomen
END

// --- The outcomes while his band lives: a fight remains ----------------------
IF ~~ THEN BEGIN c_kill
  SAY @4666
  IF ~~ THEN DO ~Enemy() ChangeAIScript("CTHIE20B",DEFAULT)~ UNSOLVED_JOURNAL @4680 EXIT
END

IF ~~ THEN BEGIN c_temple
  SAY @4667
  IF ~~ THEN DO ~ReputationInc(1)~ UNSOLVED_JOURNAL @4682 EXIT
END

IF ~~ THEN BEGIN c_spare
  SAY @4668
  IF ~~ THEN UNSOLVED_JOURNAL @4683 EXIT
END

// --- The outcomes when the party has already killed all six of his band (they
// turn hostile on their own when attacked, collm.baf): the lines describe no
// living men. Only the kill leaves a fight, against him.
IF ~~ THEN BEGIN c_kill_nomen
  SAY @4670
  IF ~~ THEN DO ~Enemy() ChangeAIScript("CTHIE20B",DEFAULT)~ UNSOLVED_JOURNAL @4681 EXIT
END

IF ~~ THEN BEGIN c_temple_nomen
  SAY @4671
  IF ~~ THEN DO ~ReputationInc(1)~ EXIT
END

IF ~~ THEN BEGIN c_spare_nomen
  SAY @4672
  IF ~~ THEN EXIT
END

// Talked to again after the choice. On the temple path, one line while his
// band still fights and another once it is dead (he is on his way out).
IF ~Global("ED#E2Coll","GLOBAL",2)
!NumDeadGT("ED#COLLM",5)~ THEN BEGIN c_after_temple
  SAY @4673
  IF ~~ THEN EXIT
END

IF ~Global("ED#E2Coll","GLOBAL",2)
NumDeadGT("ED#COLLM",5)~ THEN BEGIN c_after_temple_nomen
  SAY @4675
  IF ~~ THEN EXIT
END

IF ~Global("ED#E2Coll","GLOBAL",3)~ THEN BEGIN c_after_spare
  SAY @4674
  IF ~~ THEN EXIT
END

END
