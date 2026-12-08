// The man from Athkatla (step 6 of the Ravine Road, an epilogue after the
// close of the caravan quest), compiled after quest.d. Text: bg1_ravine.tra
// @5460-@5599. The globals:
//
// ED#E1Athkatla  0 none, 1 started (her words, the journal entry opens; three
//                leads in the city), 2 one of the right leads gave the hideout
//                (journal), 3 the mercenaries in the hideout are dead (her note
//                scene, the widow on the plaza), 4 the widow is done.
// ED#E1Say3      1 = Elara reads the captain's note (raised by
//                bg1/baf/athkatla_hide.baf, started by ED#ELARA.BCS in AR0118)
// ED#E1Ring      1 = the ring was returned to the widow, 0 = the party kept it
//                (only read by what comes after; set with ED#E1Athkatla 4)
//
// The leads (ED#E1L1 the harbour clerk, ED#E1L2 the dockhand: right; ED#E1L3
// the Low Lantern's doorman: the dead end) are created by ED#ELARA.BCS. A wrong
// guess never blocks: the dead end sets nothing and points to the harbour.

// --- Elara: the start and the note scene -------------------------------------
APPEND ~ED#ELARJ~

// Her words after the close (ED#ELARA.BCS starts them from Chapter 5 on).
IF ~Global("ED#E1Close","GLOBAL",1) Global("ED#E1Athkatla","GLOBAL",0) GlobalGT("CHAPTER","GLOBAL",4) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN e6_start
  SAY @5460
  IF ~~ THEN REPLY @5461 DO ~SetGlobal("ED#E1Athkatla","GLOBAL",1) SetGlobalTimer("ED#E1Tm7","GLOBAL",21600)~ UNSOLVED_JOURNAL @5470 GOTO e6_go1
  IF ~~ THEN REPLY @5462 DO ~SetGlobal("ED#E1Athkatla","GLOBAL",1) SetGlobalTimer("ED#E1Tm7","GLOBAL",21600)~ UNSOLVED_JOURNAL @5470 GOTO e6_go2
END

IF ~~ THEN BEGIN e6_go1
  SAY @5463
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN e6_go2
  SAY @5464
  IF ~~ THEN EXIT
END

// A wrong guess never blocks: both right leads dead, or three days gone since
// she began (ED#ELARA.BCS raises ED#E1Recall): she remembers the inn herself.
IF ~Global("ED#E1Athkatla","GLOBAL",1) Global("ED#E1Recall","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN e6_recall
  SAY @5465
  IF ~~ THEN REPLY @5466 DO ~SetGlobal("ED#E1Recall","GLOBAL",0) SetGlobal("ED#E1Athkatla","GLOBAL",2) EraseJournalEntry(@5470)~ UNSOLVED_JOURNAL @5471 GOTO e6_recall_end
  IF ~~ THEN REPLY @5467 DO ~SetGlobal("ED#E1Recall","GLOBAL",0) SetGlobal("ED#E1Athkatla","GLOBAL",2) EraseJournalEntry(@5470)~ UNSOLVED_JOURNAL @5471 GOTO e6_recall_end
END

IF ~~ THEN BEGIN e6_recall_end
  SAY @5468
  IF ~~ THEN EXIT
END

// The captain's note, read in the back room once the mercenaries are dead.
// The reply clears the global and replaces the earlier journal entries.
IF ~Global("ED#E1Athkatla","GLOBAL",3) Global("ED#E1Say3","GLOBAL",1) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN e6_note
  SAY @5540 = @5541
  IF ~~ THEN REPLY @5542 DO ~SetGlobal("ED#E1Say3","GLOBAL",0) EraseJournalEntry(@5470) EraseJournalEntry(@5471)~ UNSOLVED_JOURNAL @5472 GOTO e6_note_end
  IF ~~ THEN REPLY @5543 DO ~SetGlobal("ED#E1Say3","GLOBAL",0) EraseJournalEntry(@5470) EraseJournalEntry(@5471)~ UNSOLVED_JOURNAL @5472 GOTO e6_note_end
END

IF ~~ THEN BEGIN e6_note_end
  SAY @5544
  IF ~~ THEN EXIT
END

END

// --- The harbour clerk (right lead) -------------------------------------------
BEGIN ~ED#E1L1~

IF ~Global("ED#E1Athkatla","GLOBAL",1)~ THEN BEGIN l1_ask
  SAY @5500
  IF ~~ THEN REPLY @5501 EXTERN ~ED#E1L1~ l1_tell
  IF ~~ THEN REPLY @5502 GOTO l1_bye
END

IF ~GlobalGT("ED#E1Athkatla","GLOBAL",1)~ THEN BEGIN l1_done
  SAY @5507
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN l1_bye
  SAY @5508
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN l1_end
  SAY @5506
  IF ~~ THEN EXIT
END

CHAIN ~ED#E1L1~ l1_tell
  @5503
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA")~ THEN @5504
END
  IF ~~ THEN REPLY @5505 DO ~SetGlobal("ED#E1Athkatla","GLOBAL",2) EraseJournalEntry(@5470)~ UNSOLVED_JOURNAL @5471 EXTERN ~ED#E1L1~ l1_end

// --- The dockhand (right lead) --------------------------------------------------
BEGIN ~ED#E1L2~

IF ~Global("ED#E1Athkatla","GLOBAL",1)~ THEN BEGIN l2_ask
  SAY @5510
  IF ~~ THEN REPLY @5511 EXTERN ~ED#E1L2~ l2_tell
  IF ~~ THEN REPLY @5512 GOTO l2_bye
END

IF ~GlobalGT("ED#E1Athkatla","GLOBAL",1)~ THEN BEGIN l2_done
  SAY @5517
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN l2_bye
  SAY @5518
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN l2_end
  SAY @5516
  IF ~~ THEN EXIT
END

CHAIN ~ED#E1L2~ l2_tell
  @5513
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA")~ THEN @5514
END
  IF ~~ THEN REPLY @5515 DO ~SetGlobal("ED#E1Athkatla","GLOBAL",2) EraseJournalEntry(@5470)~ UNSOLVED_JOURNAL @5471 EXTERN ~ED#E1L2~ l2_end

// --- The Low Lantern's doorman (the dead end: nothing changes) ----------------------
BEGIN ~ED#E1L3~

IF ~Global("ED#E1Athkatla","GLOBAL",1)~ THEN BEGIN l3_ask
  SAY @5520
  IF ~~ THEN REPLY @5521 EXTERN ~ED#E1L3~ l3_tell
  IF ~~ THEN REPLY @5522 GOTO l3_bye
END

IF ~GlobalGT("ED#E1Athkatla","GLOBAL",1)~ THEN BEGIN l3_done
  SAY @5526
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN l3_bye
  SAY @5527
  IF ~~ THEN EXIT
END

CHAIN ~ED#E1L3~ l3_tell
  @5523
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA")~ THEN @5524
END
  IF ~~ THEN REPLY @5525 EXIT

// --- The captain of the mercenaries --------------------------------------------------
// He speaks first (bg1/baf/athkatla_leader.baf). Both answers turn him hostile
// and call his men (shout 97, bg1/baf/athkatla_men.baf).
BEGIN ~ED#E1MLD~

IF ~Global("ED#E1Athkatla","GLOBAL",2) OR(2) Global("ED#E1Hask","GLOBAL",2) Global("ED#E1Hask","GLOBAL",3)~ THEN BEGIN ml_open_hask
  SAY @5535
  IF ~~ THEN REPLY @5531 GOTO ml_a
  IF ~~ THEN REPLY @5532 GOTO ml_b
END

IF ~Global("ED#E1Athkatla","GLOBAL",2)~ THEN BEGIN ml_open
  SAY @5530
  IF ~~ THEN REPLY @5531 GOTO ml_a
  IF ~~ THEN REPLY @5532 GOTO ml_b
END

IF ~~ THEN BEGIN ml_a
  SAY @5533
  IF ~~ THEN DO ~Shout(97) Enemy()~ EXIT
END

IF ~~ THEN BEGIN ml_b
  SAY @5534
  IF ~~ THEN DO ~Shout(97) Enemy()~ EXIT
END

// --- Isbel Talvesk, the widow -----------------------------------------------------------
// Her script (bg1/baf/athkatla_widow.baf) starts the talk when Elara can take
// part; clicked without her, she waits for her. The two answers close the
// thread (ED#E1Athkatla 4) and the journal; the shield is given to the party
// leader. Returning the ring pays more and is worth a point of reputation.
BEGIN ~ED#E1WID~

IF ~GlobalGT("ED#E1Athkatla","GLOBAL",3)~ THEN BEGIN w_after
  SAY @5561
  IF ~~ THEN EXIT
END

IF ~Global("ED#E1Athkatla","GLOBAL",3) !IsValidForPartyDialogue("ED#ELARA") !Dead("ED#ELARA")~ THEN BEGIN w_alone
  SAY @5562
  IF ~~ THEN EXIT
END

// Elara is dead: the same two answers, without her. (ED#E1Athkatla 3 needs no Elara.)
IF ~Global("ED#E1Athkatla","GLOBAL",3) Dead("ED#ELARA")~ THEN BEGIN w_dead
  SAY @5563
  IF ~~ THEN REPLY @5566 GOTO w_return_dead
  IF ~~ THEN REPLY @5567 GOTO w_keep_dead
END

IF ~~ THEN BEGIN w_return_dead
  SAY @5568
  IF ~~ THEN DO ~SetGlobal("ED#E1Ring","GLOBAL",1)
SetGlobal("ED#E1Athkatla","GLOBAL",4)
SetGlobal("ED#E1Say3","GLOBAL",0)
ReputationInc(1)
GivePartyGold(400)
GiveItemCreate("ED#WARD",Player1,1,0,0)
EraseJournalEntry(@5470)
EraseJournalEntry(@5471)
EraseJournalEntry(@5472)
EraseJournalEntry(@5475)~ SOLVED_JOURNAL @5473 EXIT
END

IF ~~ THEN BEGIN w_keep_dead
  SAY @5569
  IF ~~ THEN DO ~SetGlobal("ED#E1Ring","GLOBAL",0)
SetGlobal("ED#E1Athkatla","GLOBAL",4)
SetGlobal("ED#E1Say3","GLOBAL",0)
GivePartyGold(100)
GiveItemCreate("ED#WARD",Player1,1,0,0)
EraseJournalEntry(@5470)
EraseJournalEntry(@5471)
EraseJournalEntry(@5472)
EraseJournalEntry(@5475)~ SOLVED_JOURNAL @5474 EXIT
END

CHAIN IF ~Global("ED#E1Athkatla","GLOBAL",3) IsValidForPartyDialogue("ED#ELARA")~ THEN ~ED#E1WID~ w_open
  @5550
  == ~ED#ELARJ~ @5551
  == ~ED#E1WID~ @5552
  == ~ED#ELARJ~ @5553
  == ~ED#E1WID~ @5554
END
  IF ~~ THEN REPLY @5555 EXTERN ~ED#E1WID~ w_return
  IF ~~ THEN REPLY @5556 EXTERN ~ED#E1WID~ w_keep

CHAIN ~ED#E1WID~ w_return
  @5557
  == ~ED#ELARJ~ @5559
END
  IF ~~ THEN DO ~SetGlobal("ED#E1Ring","GLOBAL",1)
SetGlobal("ED#E1Athkatla","GLOBAL",4)
SetGlobal("ED#E1Say3","GLOBAL",0)
ReputationInc(1)
GivePartyGold(400)
GiveItemCreate("ED#WARD",Player1,1,0,0)
EraseJournalEntry(@5470)
EraseJournalEntry(@5471)
EraseJournalEntry(@5472)
EraseJournalEntry(@5475)~ SOLVED_JOURNAL @5473 EXIT

CHAIN ~ED#E1WID~ w_keep
  @5558
  == ~ED#ELARJ~ @5560
END
  IF ~~ THEN DO ~SetGlobal("ED#E1Ring","GLOBAL",0)
SetGlobal("ED#E1Athkatla","GLOBAL",4)
SetGlobal("ED#E1Say3","GLOBAL",0)
GivePartyGold(100)
GiveItemCreate("ED#WARD",Player1,1,0,0)
EraseJournalEntry(@5470)
EraseJournalEntry(@5471)
EraseJournalEntry(@5472)
EraseJournalEntry(@5475)~ SOLVED_JOURNAL @5474 EXIT
