// The caravan quest, act 1 ("The Ravine Road"): Elara's lead talk, appended to
// ED#ELARJ. Her override script (bg1/baf/ED#ELARA.baf) starts it once talk 4
// has played, CHAPTER 4+ is reached and ED#E1Quest is 0. Text: bg1_quest.tra.
//
// ED#E1Quest  0 none, 1 lead given (journal entry added)
// ED#E1Camp   1 = Elara was in the party in the bandit camp (set by
//             bg1/baf/camp.baf); she found the signet ring herself.

APPEND ~ED#ELARJ~

// She found the ring herself.
IF ~Global("ED#E1Quest","GLOBAL",0) GlobalGT("ED#ElaraTalk","GLOBAL",7) GlobalGT("CHAPTER","GLOBAL",3) Global("ED#E1Camp","GLOBAL",1)~ THEN BEGIN e1_signet
  SAY @500
  IF ~~ THEN REPLY @502 GOTO e1_signet_oren
END

// It was in the party's share of the plunder.
IF ~Global("ED#E1Quest","GLOBAL",0) GlobalGT("ED#ElaraTalk","GLOBAL",7) GlobalGT("CHAPTER","GLOBAL",3) Global("ED#E1Camp","GLOBAL",0)~ THEN BEGIN e1_signet_share
  SAY @501
  IF ~~ THEN REPLY @503 GOTO e1_signet_oren
END

IF ~~ THEN BEGIN e1_signet_oren
  SAY @504 = @505 = @506
  IF ~~ THEN REPLY @507 DO ~SetGlobal("ED#E1Quest","GLOBAL",1)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go1
  IF ~~ THEN REPLY @508 DO ~SetGlobal("ED#E1Quest","GLOBAL",1)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go2
  IF ~~ THEN REPLY @509 DO ~SetGlobal("ED#E1Quest","GLOBAL",1)~ UNSOLVED_JOURNAL @520 GOTO e1_signet_go3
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

END
