// "Ser Elara's First Command" (ToB, Story B): her lead (appended to ED#E25J),
// the captain's dialogue (ED#LANC) and the refugees' bark (ED#REFU). Compiled
// from lib/tob_lance.tpa with EVALUATE_BUFFER. Text: tob_lance.tra
// (@8500-@8799). Needs ED#E25J (Elara's ToB joined dialogue).
//
// ED#E2Lance   0 not started, 1 lead accepted (the lance is created in Saradush
//              by tob/baf/lance.baf), 2 she stayed (won, command declined),
//              3 the player refused, 4 too late (Saradush fell first,
//              tob/baf/ED#E225.baf)
// ED#E2LanceSpawned  1 once the lance, refugees and soldiers are created
//                    (tob/baf/lance.baf, when Saradush stands and she can lead:
//                    the soldiers are held neutral until the lead is accepted)
// ED#E2LanceFight    0 not yet, 1 fighting, 2 the soldiers are dead
// ED#E2LanceAfter    1 once she declined the command: the lance stays hers
//                    after the war (read by the aftermath talk)
//
// The lead is started by ED#E225 (one start block, Lance 0) in the plaza of
// Saradush (AR5000). The choice talk is the captain's: ED#E225 has him start
// ED#LANC once the soldiers are dead (Lance 1, Fight 2) and Elara can talk;
// her lines are chained in. Whatever the player answers, she stays: she
// declines the command now, and the lance stays hers (Lance 2, After 1, XP,
// the journal solved). The reply of a romance (ED#E2RomActive 1, no rivalry
// freeze) is offered on top of the three plain ones.
//
// The captain cannot die (minimum HP, lib/tob_lance.tpa), so the choice
// talk never lacks him. The creatures leave by their own scripts
// (tob/baf/lancf.baf) once the timer ED#E2LanceBye, started by the reply and
// restarted at the end of her talk, has run out.

// --- The captain (ED#LANC) --------------------------------------------------
BEGIN ~ED#LANC~

// The offer, after the fight, when Elara can talk (started by ED#E225). Two
// variants with mutually exclusive triggers, which cover every case: romance
// (ED#E2RomActive 1) and friendship or neutral (no active romance). The state
// carries the start block's rivalry and mature guards, so a click on the
// captain cannot open it during a rivalry freeze.
CHAIN IF ~Global("ED#E2Lance","GLOBAL",1)
Global("ED#E2LanceFight","GLOBAL",2)
IsValidForPartyDialogue("%ed_dv%")
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)
!Global("ED#E2RomActive","GLOBAL",1)~ THEN ~ED#LANC~ ed_lc_offer
  @8532
  == ~ED#E25J~ @8550 = @8551
END
  IF ~~ THEN REPLY @8552 DO ~SetGlobal("ED#E2Lance","GLOBAL",2)
SetGlobal("ED#E2LanceAfter","GLOBAL",1)
RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",600)
AddexperienceParty(20000)~ SOLVED_JOURNAL @8501 EXTERN ~ED#E25J~ ed_lance_fin_urge
  IF ~~ THEN REPLY @8553 DO ~SetGlobal("ED#E2Lance","GLOBAL",2)
SetGlobal("ED#E2LanceAfter","GLOBAL",1)
RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",600)
AddexperienceParty(20000)~ SOLVED_JOURNAL @8501 EXTERN ~ED#E25J~ ed_lance_fin_stay
  IF ~~ THEN REPLY @8554 DO ~SetGlobal("ED#E2Lance","GLOBAL",2)
SetGlobal("ED#E2LanceAfter","GLOBAL",1)
RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",600)
AddexperienceParty(20000)~ SOLVED_JOURNAL @8501 EXTERN ~ED#E25J~ ed_lance_fin_free

CHAIN IF ~Global("ED#E2Lance","GLOBAL",1)
Global("ED#E2LanceFight","GLOBAL",2)
IsValidForPartyDialogue("%ed_dv%")
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)
Global("ED#E2RomActive","GLOBAL",1)~ THEN ~ED#LANC~ ed_lc_offer_rom
  @8532
  == ~ED#E25J~ @8600 = @8601
END
  IF ~~ THEN REPLY @8552 DO ~SetGlobal("ED#E2Lance","GLOBAL",2)
SetGlobal("ED#E2LanceAfter","GLOBAL",1)
RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",600)
AddexperienceParty(20000)~ SOLVED_JOURNAL @8501 EXTERN ~ED#E25J~ ed_lance_fin_rurge
  IF ~~ THEN REPLY @8553 DO ~SetGlobal("ED#E2Lance","GLOBAL",2)
SetGlobal("ED#E2LanceAfter","GLOBAL",1)
RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",600)
AddexperienceParty(20000)~ SOLVED_JOURNAL @8501 EXTERN ~ED#E25J~ ed_lance_fin_rstay
  IF ~~ THEN REPLY @8554 DO ~SetGlobal("ED#E2Lance","GLOBAL",2)
SetGlobal("ED#E2LanceAfter","GLOBAL",1)
RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",600)
AddexperienceParty(20000)~ SOLVED_JOURNAL @8501 EXTERN ~ED#E25J~ ed_lance_fin_rfree
  IF ~Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)~ THEN REPLY @8556 DO ~SetGlobal("ED#E2Lance","GLOBAL",2)
SetGlobal("ED#E2LanceAfter","GLOBAL",1)
RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",600)
AddexperienceParty(20000)~ SOLVED_JOURNAL @8501 EXTERN ~ED#E25J~ ed_lance_fin_rom

APPEND ~ED#LANC~

// Before the fight is won: the captain holds the wall.
IF ~Global("ED#E2Lance","GLOBAL",1)
!Global("ED#E2LanceFight","GLOBAL",2)~ THEN BEGIN ed_lc_wait
  SAY @8530
  IF ~~ THEN EXIT
END

// Before the lead is taken: the siege is still on.
IF ~Global("ED#E2Lance","GLOBAL",0)~ THEN BEGIN ed_lc_siege
  SAY @8536
  IF ~~ THEN EXIT
END

// After the offer was answered or refused.
IF ~OR(2)
Global("ED#E2Lance","GLOBAL",2)
Global("ED#E2Lance","GLOBAL",3)~ THEN BEGIN ed_lc_bye
  SAY @8537
  IF ~~ THEN EXIT
END

// Anything else (Elara not there to talk after the fight, too late). A state
// without a trigger is never a starting state: this one says True().
IF ~True()~ THEN BEGIN ed_lc_alone
  SAY @8531
  IF ~~ THEN EXIT
END

END

// --- Elara's answers (chained into the captain's offer) ----------------------
// Each says her answer to the player, then declines to the captain, who
// answers and takes his leave. The timer is restarted at the end so the lance
// stays until the talk is over.
CHAIN ~ED#E25J~ ed_lance_fin_urge
  @8560 = @8533
  == ~ED#LANC~ @8534 = @8535
END
  IF ~~ THEN DO ~RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",3)~ EXIT

CHAIN ~ED#E25J~ ed_lance_fin_stay
  @8561 = @8533
  == ~ED#LANC~ @8534 = @8535
END
  IF ~~ THEN DO ~RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",3)~ EXIT

CHAIN ~ED#E25J~ ed_lance_fin_free
  @8562 = @8533
  == ~ED#LANC~ @8534 = @8535
END
  IF ~~ THEN DO ~RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",3)~ EXIT

CHAIN ~ED#E25J~ ed_lance_fin_rom
  @8563 = @8533
  == ~ED#LANC~ @8534 = @8535
END
  IF ~~ THEN DO ~RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",3)~ EXIT

CHAIN ~ED#E25J~ ed_lance_fin_rurge
  @8604 = @8533
  == ~ED#LANC~ @8534 = @8535
END
  IF ~~ THEN DO ~RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",3)~ EXIT

CHAIN ~ED#E25J~ ed_lance_fin_rstay
  @8605 = @8533
  == ~ED#LANC~ @8534 = @8535
END
  IF ~~ THEN DO ~RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",3)~ EXIT

CHAIN ~ED#E25J~ ed_lance_fin_rfree
  @8606 = @8533
  == ~ED#LANC~ @8534 = @8535
END
  IF ~~ THEN DO ~RealSetGlobalTimer("ED#E2LanceBye","GLOBAL",3)~ EXIT

// --- Her lead (Lance 0, the plaza of Saradush, Chapter 8) ---------------------
APPEND ~ED#E25J~

IF ~Global("ED#E2Lance","GLOBAL",0)
Global("ED#E2LanceSpawned","GLOBAL",1)
Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",3)
Global("Chapter","GLOBAL",%ed_ch_8%)
Global("MelissanYagaKillJob","GLOBAL",1)
!Global("PlayTextScreen","AR5203",1)
!Global("SaradushSacked","GLOBAL",1)
!GlobalGT("Chapter","GLOBAL",%ed_ch_8%)
AreaCheck("AR5000")
See("ED#LANC")
Global("ED#MaturePending","GLOBAL",0)
Global("IS#RivFreeze","GLOBAL",0)
!Global("IS#RivTalk","GLOBAL",1)
!Global("IS#RivTalk","GLOBAL",2)~ THEN BEGIN ed_lance_lead
  SAY @8510
  IF ~~ THEN REPLY @8511 DO ~SetGlobal("ED#E2Lance","GLOBAL",1)
SetGlobal("ED#E2LanceFight","GLOBAL",1)~ UNSOLVED_JOURNAL @8500 GOTO ed_lance_go
  IF ~~ THEN REPLY @8512 DO ~SetGlobal("ED#E2Lance","GLOBAL",1)
SetGlobal("ED#E2LanceFight","GLOBAL",1)~ UNSOLVED_JOURNAL @8500 GOTO ed_lance_go
  IF ~~ THEN REPLY @8513 DO ~SetGlobal("ED#E2Lance","GLOBAL",3)~ SOLVED_JOURNAL @8502 GOTO ed_lance_no
END

IF ~~ THEN BEGIN ed_lance_go
  SAY @8514
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_lance_no
  SAY @8515
  IF ~~ THEN EXIT
END

END

// --- The refugees (ED#REFU): a bark ------------------------------------------
BEGIN ~ED#REFU~

IF ~Global("ED#E2LanceFight","GLOBAL",2)~ THEN BEGIN ed_rf_thanks
  SAY @8571
  IF ~~ THEN EXIT
END

IF ~True()~ THEN BEGIN ed_rf_bark
  SAY @8570
  IF ~~ THEN EXIT
END
