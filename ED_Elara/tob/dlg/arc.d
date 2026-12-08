// Life arc, Throne of Bhaal (stage 6): four banters. Text: tra/english/tob_arc.tra
// @6600-@6689. Compiled with EVALUATE_BUFFER (%ed_dv%) after banters.d, which
// creates ED#E25B (Elara's ToB banter file, also her ToB file on EET).
//
// Player banters: states appended to ED#E25B. The counter ED#Arc (floor 50 in
// ED#E225.BCS) picks the banter, each state needs its exact value and raises it
// by one. Nothing here reads ED#Arc below 50.
//
// Neither the openers nor the text depend on her standing (squire, knight,
// fallen or restored) or on the romance, so the banters play whatever the
// verdict and the rivalry. The one exception is the closing line of banter 2,
// which has a line for an active romance (ED#E2RomActive 1 and no open rivalry,
// IS#RivFreeze 0) and one for every other case; the opener of that banter does
// not read either. Banter 2 waits for the real-time timer ED#ArcTobT, set when
// banter 1 ends (ed_tob_talk_delay, as the other ToB talks).
//
// Companion banters: CHAINs that never touch ED#Arc. They need the stage to be
// reached (GlobalGT S-1) and their own played-once global ED#ArcB<Name>1.
// Sarevok (gate above 49) and Jaheira (above 51, so after the second player
// banter, which is itself spaced from the first by ED#ArcTobT) open, so their
// CHAINs live in BSAREV25 and BJAHEI25, the ToB banter files named by
// INTERDIA.2DA (25FILE).

APPEND ~ED#E25B~

// --- Player 1 (ED#Arc 50): the seven names, said for the last time as a duty --
IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
Global("ED#Arc","GLOBAL",50)~ THEN BEGIN ed_arc6_1
  SAY @6600
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",51)
RealSetGlobalTimer("ED#ArcTobT","GLOBAL",%ed_tob_talk_delay%)~ GOTO ed_arc6_1_q
END

IF ~~ THEN BEGIN ed_arc6_1_q
  SAY @6601 = @6602
  IF ~~ THEN REPLY @6603 GOTO ed_arc6_1_a
  IF ~~ THEN REPLY @6604 GOTO ed_arc6_1_b
  IF ~~ THEN REPLY @6605 GOTO ed_arc6_1_c
END

IF ~~ THEN BEGIN ed_arc6_1_a SAY @6606 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc6_1_b SAY @6607 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc6_1_c SAY @6608 IF ~~ THEN EXIT END

// --- Player 2 (ED#Arc 51): she has let them go, and chooses to live ----------
IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
Global("ED#Arc","GLOBAL",51)
RealGlobalTimerExpired("ED#ArcTobT","GLOBAL")~ THEN BEGIN ed_arc6_2
  SAY @6620
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",52)~ GOTO ed_arc6_2_q
END

IF ~~ THEN BEGIN ed_arc6_2_q
  SAY @6621 = @6622
  IF ~~ THEN REPLY @6623 GOTO ed_arc6_2_a
  IF ~~ THEN REPLY @6624 GOTO ed_arc6_2_b
  IF ~~ THEN REPLY @6625 GOTO ed_arc6_2_c
END

// Every answer ends the same way: one closing line for an active romance, one
// for every other case (friendship, a romance that has ended or was never begun).
IF ~~ THEN BEGIN ed_arc6_2_a SAY @6626
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_arc6_2_rom
  IF ~OR(2) !Global("ED#E2RomActive","GLOBAL",1) !Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_arc6_2_oth
END
IF ~~ THEN BEGIN ed_arc6_2_b SAY @6627
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_arc6_2_rom
  IF ~OR(2) !Global("ED#E2RomActive","GLOBAL",1) !Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_arc6_2_oth
END
IF ~~ THEN BEGIN ed_arc6_2_c SAY @6628
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_arc6_2_rom
  IF ~OR(2) !Global("ED#E2RomActive","GLOBAL",1) !Global("IS#RivFreeze","GLOBAL",0)~ THEN GOTO ed_arc6_2_oth
END
IF ~~ THEN BEGIN ed_arc6_2_rom SAY @6629 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc6_2_oth SAY @6630 IF ~~ THEN EXIT END

END

// --- Sarevok (ED#Arc above 49): two people who have done harm and must live after it
// (Sarevok opens; the Elara-opened banter of banters.d is separate and not required) ---
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
GlobalGT("ED#Arc","GLOBAL",49)
Global("ED#ArcBSarevok1","GLOBAL",0)~ THEN ~BSAREV25~ ed_arc6_sarevok
  @6650 DO ~SetGlobal("ED#ArcBSarevok1","GLOBAL",1)~
  == ~ED#E25B~ @6651
  == ~BSAREV25~ @6652
  == ~ED#E25B~ @6653
  == ~BSAREV25~ @6654
  == ~ED#E25B~ @6655
  == ~BSAREV25~ @6656
  == ~ED#E25B~ @6657
EXIT

// --- Jaheira (ED#Arc above 51, after both player banters): grief and going on
// (Jaheira opens) ----------------------------------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
GlobalGT("ED#Arc","GLOBAL",51)
Global("ED#ArcBJaheira1","GLOBAL",0)~ THEN ~BJAHEI25~ ed_arc6_jaheira
  @6670 DO ~SetGlobal("ED#ArcBJaheira1","GLOBAL",1)~
  == ~ED#E25B~ @6671
  == ~BJAHEI25~ @6672
  == ~ED#E25B~ @6673
  == ~BJAHEI25~ @6674
  == ~ED#E25B~ @6675
  == ~BJAHEI25~ @6676
  == ~ED#E25B~ @6677
EXIT
