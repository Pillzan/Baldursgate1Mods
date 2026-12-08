// Life arc, Shadows of Amn (stages 3-5): six banters. Text: tra/english/bg2_arc.tra
// @6300-@6469. Compiled with EVALUATE_BUFFER (%ed_dv%) after banters.d, which
// creates ED#E2B (Elara's SoA banter file, also her SoA file on EET).
//
// Player banters: states appended to ED#E2B. The counter ED#Arc (floors in
// ED#E2.BCS: 20 at chapter 2, 30 after the hearing in chapter 4, 40 after it
// in chapter 6) picks the banter, each state needs its exact value and raises
// it by one. Stage 4 and 5 text differs for a won (ED#E2Quest 2) and a lost
// (3, fallen) hearing. Nothing here reads ED#Arc below 20.
//
// Companion banters: CHAINs that never touch ED#Arc. They need the stage to be
// reached (GlobalGT S-1) and their own played-once global ED#ArcB<Name>1.
// Keldorn and Anomen open, so their CHAINs live in BKELDOR and BANOMEN; Elara
// opens with Mazzy, so that one lives in ED#E2B (Mazzy's lines go to BMAZZY).

APPEND ~ED#E2B~

// --- Stage 3 (ED#Arc 20): who she trusts in the hall, and who she misses ------
IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
Global("ED#Arc","GLOBAL",20)~ THEN BEGIN ed_arc3_1
  SAY @6300
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",21)~ GOTO ed_arc3_1_q
END

IF ~~ THEN BEGIN ed_arc3_1_q
  SAY @6301 = @6302
  IF ~~ THEN REPLY @6303 GOTO ed_arc3_1_a
  IF ~~ THEN REPLY @6304 GOTO ed_arc3_1_b
  IF ~~ THEN REPLY @6305 GOTO ed_arc3_1_c
END

IF ~~ THEN BEGIN ed_arc3_1_a SAY @6306
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc3_1_f
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN EXIT
END
IF ~~ THEN BEGIN ed_arc3_1_b SAY @6307
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc3_1_f
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN EXIT
END
IF ~~ THEN BEGIN ed_arc3_1_c SAY @6308
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc3_1_f
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN EXIT
END
// She has been cast out of the order: the same list, and a smaller hope.
IF ~~ THEN BEGIN ed_arc3_1_f SAY @6309 IF ~~ THEN EXIT END

// --- Stage 4 (ED#Arc 30): doubt in the order, hearing won or lost -------------
IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
Global("ED#Arc","GLOBAL",30)~ THEN BEGIN ed_arc4_1
  SAY @6350
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",31)~ GOTO ed_arc4_1_r
END

IF ~~ THEN BEGIN ed_arc4_1_r
  SAY @6351 = @6352
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc4_1_f
  IF ~Global("ED#E2Quest","GLOBAL",2)
Global("ED#E2AccuDead","GLOBAL",0)
Global("ED#E2PrelateDead","GLOBAL",0)~ THEN GOTO ed_arc4_1_w
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_arc4_1_n
END

IF ~~ THEN BEGIN ed_arc4_1_w
  SAY @6353 = @6354
  IF ~~ THEN GOTO ed_arc4_1_q
END

// ED#E2Quest 2 without a hearing (Ser Aldric or the Prelate died first): the
// charge was dropped; no hall, no Prelate's speech.
IF ~~ THEN BEGIN ed_arc4_1_n
  SAY @6366 = @6367
  IF ~~ THEN GOTO ed_arc4_1_q
END

IF ~~ THEN BEGIN ed_arc4_1_f
  SAY @6355 = @6356
  IF ~~ THEN GOTO ed_arc4_1_q
END

IF ~~ THEN BEGIN ed_arc4_1_q
  SAY @6357
  IF ~~ THEN REPLY @6358 GOTO ed_arc4_1_a
  IF ~~ THEN REPLY @6359 GOTO ed_arc4_1_b
  IF ~Global("ED#E2PrelateDead","GLOBAL",0)~ THEN REPLY @6360 GOTO ed_arc4_1_c
END

IF ~~ THEN BEGIN ed_arc4_1_a SAY @6361
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc4_1_cf
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_arc4_1_cw
END
IF ~~ THEN BEGIN ed_arc4_1_b SAY @6362
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc4_1_cf
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_arc4_1_cw
END
IF ~~ THEN BEGIN ed_arc4_1_c SAY @6363
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc4_1_cf
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_arc4_1_cw
END
IF ~~ THEN BEGIN ed_arc4_1_cw SAY @6364 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc4_1_cf SAY @6365 IF ~~ THEN EXIT END

// --- Stage 5 (ED#Arc 40): what she wants besides service ----------------------
IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!StateCheck("%ed_dv%",STATE_SLEEPING)
CombatCounter(0)
!See([ENEMY])
Global("ED#Arc","GLOBAL",40)~ THEN BEGIN ed_arc5_1
  SAY @6410
  IF ~~ THEN DO ~SetGlobal("ED#Arc","GLOBAL",41)~ GOTO ed_arc5_1_q
END

IF ~~ THEN BEGIN ed_arc5_1_q
  SAY @6411 = @6412
  IF ~~ THEN REPLY @6413 GOTO ed_arc5_1_a
  IF ~~ THEN REPLY @6414 GOTO ed_arc5_1_b
  IF ~~ THEN REPLY @6415 GOTO ed_arc5_1_c
END

IF ~~ THEN BEGIN ed_arc5_1_a SAY @6416
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc5_1_f
  IF ~!Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_arc5_1_w
  IF ~!Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_arc5_1_k
END
IF ~~ THEN BEGIN ed_arc5_1_b SAY @6417
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc5_1_f
  IF ~!Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_arc5_1_w
  IF ~!Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_arc5_1_k
END
IF ~~ THEN BEGIN ed_arc5_1_c SAY @6418
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_arc5_1_f
  IF ~!Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_arc5_1_w
  IF ~!Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_arc5_1_k
END
IF ~~ THEN BEGIN ed_arc5_1_w SAY @6419 IF ~~ THEN EXIT END
// After the SoA vigil (ED#E2Knight 1) the knighthood is behind her.
IF ~~ THEN BEGIN ed_arc5_1_k SAY @7463 IF ~~ THEN EXIT END
IF ~~ THEN BEGIN ed_arc5_1_f SAY @6420 IF ~~ THEN EXIT END

END

// --- Stage 3, Keldorn: friends in the order (Keldorn opens; no family, no hearing; he
// calls her "child", so it reads the same for a squire and a fallen paladin) ----------
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
GlobalGT("ED#Arc","GLOBAL",19)
Global("ED#ArcBKeldorn1","GLOBAL",0)~ THEN ~BKELDOR~ ed_arc3_keldorn
  @6330 DO ~SetGlobal("ED#ArcBKeldorn1","GLOBAL",1)~
  == ~ED#E2B~ @6331
  == ~BKELDOR~ @6332
  == ~ED#E2B~ @6333
  == ~BKELDOR~ @6334
  == ~ED#E2B~ @6335
  == ~BKELDOR~ @6336
  == ~ED#E2B~ @6337
  == ~BKELDOR~ @6338
  == ~ED#E2B~ @6339
EXIT

// --- Stage 4, Anomen: the order's approval and its price (Anomen opens) --------
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
GlobalGT("ED#Arc","GLOBAL",29)
Global("AnomenIsKnight","GLOBAL",1)
Global("ED#ArcBAnomen1","GLOBAL",0)~ THEN ~BANOMEN~ ed_arc4_anomen
  @6390 DO ~SetGlobal("ED#ArcBAnomen1","GLOBAL",1)~
  == ~ED#E2B~ @6391
  == ~BANOMEN~ @6392
  == ~ED#E2B~ @6393
  == ~BANOMEN~ @6394
  == ~ED#E2B~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @6395
  == ~ED#E2B~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @6396
  == ~BANOMEN~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @6397
  == ~BANOMEN~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @6398
  == ~ED#E2B~ @6399
  == ~BANOMEN~ @6400
  == ~ED#E2B~ @6401
EXIT

// --- Stage 5, Mazzy: a paladin in all but name (Elara opens) -------------------
CHAIN IF ~IsValidForPartyDialogue("Mazzy")
See("Mazzy")
GlobalGT("ED#Arc","GLOBAL",39)
Global("ED#ArcBMazzy1","GLOBAL",0)~ THEN ~ED#E2B~ ed_arc5_mazzy
  @6450 DO ~SetGlobal("ED#ArcBMazzy1","GLOBAL",1)~
  == ~BMAZZY~ @6451
  == ~ED#E2B~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @6452
  == ~ED#E2B~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @6453
  == ~BMAZZY~ @6454
  == ~ED#E2B~ @6455
  == ~BMAZZY~ @6456
  == ~ED#E2B~ @6457
  == ~BMAZZY~ @6458
EXIT
