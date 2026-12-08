// The caravan quest, act 1 ("The Ravine Road"): Elara's lead talk and her
// closing words, appended to ED#ELARJ. Her override script
// (bg1/baf/ED#ELARA.baf) starts the lead once talk 4 has played (no timer:
// it may follow talk 4 directly), CHAPTER is 4-6 (Peldvale cannot be reached in Chapter 7)
// and ED#E1Quest is 0. Text: bg1_quest.tra.
//
// ED#E1Quest  0 none, 1 lead given (journal entry added), 2 done
// ED#E1Camp   1 = Elara was in the party in the bandit camp (set by
//             bg1/baf/camp.baf); she found the signet ring herself.
// ED#E1HaskMute 1 = Corvin Hask died before his dialogue (set by the
//             fallback in bg1/baf/hideout.baf): no confession, journal @613.
// ED#E1Step   0 none, 1 hook heard (talk 4 ends in it in Chapter 3, journal opened),
//             2 the cache fight in Lion's Way is won (the order was found), 3 the fight
//             at High Hedge is won (bg1/baf/ravine_cache.baf, ravine_meet.baf). The lead below,
//             the camp and Peldvale never require it: old saves and skipped steps
//             work as before; the lead text varies with it (0, 1, 2 or more).
// ED#E1Close  1 = her closing words after Corvin Hask's judgment (ED#E1Hask
//             1/2/3, bg1/dlg/hask.d) have been said; ED#E1Quest is then 2.

APPEND ~ED#ELARJ~

// She found the ring herself.
IF ~Global("ED#E1Quest","GLOBAL",0) GlobalGT("ED#ElaraTalk","GLOBAL",7) GlobalGT("CHAPTER","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",7) Global("ED#E1Camp","GLOBAL",1)~ THEN BEGIN e1_signet
  SAY @500
  IF ~Global("ED#E1Step","GLOBAL",0)~ THEN REPLY @502 GOTO e1_signet_oren
  IF ~Global("ED#E1Step","GLOBAL",1)~ THEN REPLY @502 GOTO e1_signet_trail
  IF ~GlobalGT("ED#E1Step","GLOBAL",1)~ THEN REPLY @502 GOTO e1_signet_known
END

// It was in the party's share of the plunder.
IF ~Global("ED#E1Quest","GLOBAL",0) GlobalGT("ED#ElaraTalk","GLOBAL",7) GlobalGT("CHAPTER","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",7) Global("ED#E1Camp","GLOBAL",0)~ THEN BEGIN e1_signet_share
  SAY @501
  IF ~Global("ED#E1Step","GLOBAL",0)~ THEN REPLY @503 GOTO e1_signet_oren
  IF ~Global("ED#E1Step","GLOBAL",1)~ THEN REPLY @503 GOTO e1_signet_trail
  IF ~GlobalGT("ED#E1Step","GLOBAL",1)~ THEN REPLY @503 GOTO e1_signet_known
END

// ED#E1Step 0 (v0.7.0 saves, steps skipped): the note reveals Hask's name.
IF ~~ THEN BEGIN e1_signet_oren
  SAY @504 = @505 = @506
  IF ~~ THEN REPLY @507 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go1
  IF ~~ THEN REPLY @508 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go2
  IF ~~ THEN REPLY @509 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go3
END

// ED#E1Step 1 (she asked to find where the goods went, nothing found yet): the
// note answers that. The hook's journal entry (@5402) is replaced by @520.
IF ~~ THEN BEGIN e1_signet_trail
  SAY @504 = @5410 = @506
  IF ~~ THEN REPLY @507 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0) EraseJournalEntry(@5402)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go1
  IF ~~ THEN REPLY @508 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0) EraseJournalEntry(@5402)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go2
  IF ~~ THEN REPLY @509 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0) EraseJournalEntry(@5402)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go3
END

// ED#E1Step 2 or more (the order found at the cache, signed with an H): the
// note gives the H its name. Every journal entry of the steps (the hook @5402,
// the cache @5426, High Hedge @5446) is replaced by @520.
IF ~~ THEN BEGIN e1_signet_known
  SAY @504 = @5411 = @506
  IF ~~ THEN REPLY @507 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0) EraseJournalEntry(@5402) EraseJournalEntry(@5426) EraseJournalEntry(@5446)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go1
  IF ~~ THEN REPLY @508 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0) EraseJournalEntry(@5402) EraseJournalEntry(@5426) EraseJournalEntry(@5446)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go2
  IF ~~ THEN REPLY @509 DO ~SetGlobal("ED#E1Quest","GLOBAL",1) SetGlobal("ED#E1Say1","GLOBAL",0) SetGlobal("ED#E1Say2","GLOBAL",0) EraseJournalEntry(@5402) EraseJournalEntry(@5426) EraseJournalEntry(@5446)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go3
END

IF ~~ THEN BEGIN e1_signet_go1
  SAY @510
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN e1_signet_go2
  SAY @511
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN e1_signet_go3
  SAY @512
  IF ~~ THEN EXIT
END

// --- Steps 2 and 3: Elara at the cache and at High Hedge --------------------
// Raised by the area scripts (bg1/baf/ravine_cache.baf, ravine_meet.baf) when
// the fight is won: ED#E1Say1 / ED#E1Say2 are set to 1, her override script
// starts the talk in that area, and the reply clears the global and opens the
// step's journal entry (replacing the previous one). Step 3's entry also
// replaces step 2's.

IF ~Global("ED#E1Say1","GLOBAL",1) Global("ED#E1Quest","GLOBAL",0) AreaCheck("%ed_ar%2700") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN e1_graves
  SAY @5420 = @5421 = @5422
  IF ~~ THEN REPLY @5423 DO ~SetGlobal("ED#E1Say1","GLOBAL",0) EraseJournalEntry(@5402)~ UNSOLVED_JOURNAL @5426 GOTO e1_graves_end
  IF ~~ THEN REPLY @5424 DO ~SetGlobal("ED#E1Say1","GLOBAL",0) EraseJournalEntry(@5402)~ UNSOLVED_JOURNAL @5426 GOTO e1_graves_end
END

IF ~~ THEN BEGIN e1_graves_end
  SAY @5425
  IF ~~ THEN EXIT
END

IF ~Global("ED#E1Say2","GLOBAL",1) Global("ED#E1Quest","GLOBAL",0) AreaCheck("%ed_ar%3200") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN e1_hedge
  SAY @5440 = @5441
  IF ~~ THEN REPLY @5442 DO ~SetGlobal("ED#E1Say2","GLOBAL",0) SetGlobal("ED#E1Say1","GLOBAL",0) EraseJournalEntry(@5402) EraseJournalEntry(@5426)~ UNSOLVED_JOURNAL @5446 GOTO e1_hedge_end
  IF ~~ THEN REPLY @5443 DO ~SetGlobal("ED#E1Say2","GLOBAL",0) SetGlobal("ED#E1Say1","GLOBAL",0) EraseJournalEntry(@5402) EraseJournalEntry(@5426)~ UNSOLVED_JOURNAL @5446 GOTO e1_hedge_end
END

IF ~~ THEN BEGIN e1_hedge_end
  SAY @5444
  IF ~~ THEN EXIT
END

// --- The close: one line per outcome of Corvin Hask's judgment -------------
// Started by ED#ELARA.baf once his men are dead (and, for a kill, Hask too).
// The same conditions sit on the states, so clicking Elara mid-fight does not
// close the quest early. The reward, ED#SEVEN, goes into her own inventory.

IF ~Global("ED#E1Hask","GLOBAL",1) Global("ED#E1Close","GLOBAL",0) Dead("ED#HASK") NumDeadGT("ED#HASKM",3) OR(2) Global("ED#E1Reinf","GLOBAL",2) Global("ED#E1Reinf","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN e1_close_kill
  SAY @600
  IF ~!Global("ED#E1HaskMute","GLOBAL",1)~ THEN REPLY @603 DO ~SetGlobal("ED#E1Close","GLOBAL",1)
SetGlobal("ED#E1Quest","GLOBAL",2)
AddexperienceParty(2500)
GiveItemCreate("ED#SEVEN","ED#ELARA",1,0,0)~ SOLVED_JOURNAL @610 GOTO e1_close_amulet
  IF ~Global("ED#E1HaskMute","GLOBAL",1)~ THEN REPLY @603 DO ~SetGlobal("ED#E1Close","GLOBAL",1)
SetGlobal("ED#E1Quest","GLOBAL",2)
AddexperienceParty(2500)
GiveItemCreate("ED#SEVEN","ED#ELARA",1,0,0)~ SOLVED_JOURNAL @613 GOTO e1_close_amulet
END

IF ~Global("ED#E1Hask","GLOBAL",2) Global("ED#E1Close","GLOBAL",0) NumDeadGT("ED#HASKM",3) OR(2) Global("ED#E1Reinf","GLOBAL",2) Global("ED#E1Reinf","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN e1_close_fist
  SAY @601
  IF ~~ THEN REPLY @604 DO ~SetGlobal("ED#E1Close","GLOBAL",1)
SetGlobal("ED#E1Quest","GLOBAL",2)
AddexperienceParty(2500)
GiveItemCreate("ED#SEVEN","ED#ELARA",1,0,0)~ SOLVED_JOURNAL @611 GOTO e1_close_amulet
END

IF ~Global("ED#E1Hask","GLOBAL",3) Global("ED#E1Close","GLOBAL",0) NumDeadGT("ED#HASKM",3) OR(2) Global("ED#E1Reinf","GLOBAL",2) Global("ED#E1Reinf","GLOBAL",3) GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN BEGIN e1_close_spare
  SAY @602
  IF ~~ THEN REPLY @605 DO ~SetGlobal("ED#E1Close","GLOBAL",1)
SetGlobal("ED#E1Quest","GLOBAL",2)
AddexperienceParty(2500)
GiveItemCreate("ED#SEVEN","ED#ELARA",1,0,0)~ SOLVED_JOURNAL @612 GOTO e1_close_amulet
END

IF ~~ THEN BEGIN e1_close_amulet
  SAY @606
  IF ~~ THEN EXIT
END

END
