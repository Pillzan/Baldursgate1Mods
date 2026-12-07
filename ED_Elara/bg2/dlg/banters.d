// Banters between Elara and the vanilla SoA companions. Text: bg2_banters.tra.
//
// ED#E2B is Elara's banter file (registered in INTERDIA.2DA by lib/bg2.tpa).
// Banters that open with a companion's line are appended to that companion's
// own banter file instead, so they fire when the engine picks that companion.
// Each banter plays once, guarded by its own ED#E2B<Name> global.
//
// Companion banter files and script names (verified in BG2:EE):
//   BKELDOR Keldorn   BJAHEIR Jaheira   BMINSC Minsc     BIMOEN2 Imoen2
//   BAERIE  Aerie     BANOMEN Anomen    BVICONI Viconia  BEDWIN  Edwin
//
// Flavour from the hearing (ED#E2Quest 2 won, 3 lost = fallen paladin) and
// the romance (ED#E2RomActive 1) is chosen by conditional lines.

BEGIN ~ED#E2B~

// --- Keldorn 1: the road and the fourth Tenet (Keldorn opens) ----------------
// While she is still a paladin (not fallen).
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2BKeldorn1","GLOBAL",0)~ THEN ~BKELDOR~ ed_keldorn1
  @2500 DO ~SetGlobal("ED#E2BKeldorn1","GLOBAL",1)~
  == ~ED#E2B~ @2501
  == ~BKELDOR~ @2502
  == ~ED#E2B~ @2503
  == ~BKELDOR~ @2504
  == ~ED#E2B~ @2505
  == ~BKELDOR~ @2506
EXIT

// --- Keldorn 2: letters home (Elara opens) -------------------------------------
// After Keldorn 1, or at once if she has fallen (Keldorn 1 needs her a squire).
CHAIN IF ~IsValidForPartyDialogue("Keldorn")
See("Keldorn")
OR(2)
  Global("ED#E2BKeldorn1","GLOBAL",1)
  Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2BKeldorn2","GLOBAL",0)~ THEN ~ED#E2B~ ed_keldorn2
  @2520 DO ~SetGlobal("ED#E2BKeldorn2","GLOBAL",1)~
  == ~BKELDOR~ @2521
  == ~ED#E2B~ @2522
  == ~BKELDOR~ @2523
  == ~ED#E2B~ @2524
  == ~BKELDOR~ @2525
  == ~ED#E2B~ @2526
  == ~BKELDOR~ @2527
EXIT

// --- Keldorn 3: after the hearing (Keldorn opens) ------------------------------
// Only if the hearing was held (not ended by Ser Aldric's or the Prelate's
// death). Won (ED#E2Quest 2) and fallen (3) take different lines.
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
GlobalGT("ED#E2Quest","GLOBAL",1)
Global("ED#E2AccuDead","GLOBAL",0)
Global("ED#E2PrelateDead","GLOBAL",0)
Global("ED#E2BKeldorn3","GLOBAL",0)~ THEN ~BKELDOR~ ed_keldorn3
  @2540 DO ~SetGlobal("ED#E2BKeldorn3","GLOBAL",1)~
  == ~BKELDOR~ IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN @2541
  == ~ED#E2B~  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN @2542
  == ~BKELDOR~ IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN @2543
  == ~ED#E2B~  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN @2544
  == ~BKELDOR~ IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN @2545
  == ~BKELDOR~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @2546
  == ~ED#E2B~  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @2547
  == ~BKELDOR~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @2548
  == ~ED#E2B~  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @2549
EXIT

// --- Jaheira: orders and leashes (Jaheira opens) ------------------------------
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E2BJaheira","GLOBAL",0)~ THEN ~BJAHEIR~ ed_jaheira
  @2560 DO ~SetGlobal("ED#E2BJaheira","GLOBAL",1)~
  == ~ED#E2B~ @2561
  == ~BJAHEIR~ @2562
  == ~ED#E2B~ @2563
  == ~BJAHEIR~ @2564
  == ~ED#E2B~ @2565
  == ~BJAHEIR~ @2566
EXIT

// --- Minsc: Boo the squire (Elara opens) --------------------------------------
CHAIN IF ~IsValidForPartyDialogue("Minsc")
See("Minsc")
Global("ED#E2BMinsc","GLOBAL",0)~ THEN ~ED#E2B~ ed_minsc
  @2580 DO ~SetGlobal("ED#E2BMinsc","GLOBAL",1)~
  == ~BMINSC~ @2581
  == ~ED#E2B~ @2582
  == ~BMINSC~ @2583
  == ~ED#E2B~ @2584
  == ~BMINSC~ @2585
  == ~ED#E2B~ @2586
  == ~BMINSC~ @2587
EXIT

// --- Imoen: the same blood (Imoen opens) --------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E2BImoen","GLOBAL",0)~ THEN ~BIMOEN2~ ed_imoen
  @2600 DO ~SetGlobal("ED#E2BImoen","GLOBAL",1)~
  == ~ED#E2B~ @2601
  == ~BIMOEN2~ @2602
  == ~ED#E2B~ @2603
  == ~BIMOEN2~ IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN @2604
  == ~BIMOEN2~ IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN @2605
  == ~ED#E2B~ @2606
  == ~BIMOEN2~ @2607
  == ~ED#E2B~ @2608
EXIT

// --- Aerie: wings (Elara opens) -----------------------------------------------
CHAIN IF ~IsValidForPartyDialogue("Aerie")
See("Aerie")
Global("ED#E2BAerie","GLOBAL",0)~ THEN ~ED#E2B~ ed_aerie
  @2620 DO ~SetGlobal("ED#E2BAerie","GLOBAL",1)~
  == ~BAERIE~ @2621
  == ~ED#E2B~ @2622
  == ~BAERIE~ @2623
  == ~ED#E2B~ @2624
  == ~BAERIE~ @2625
  == ~ED#E2B~ @2626
  == ~BAERIE~ @2627
EXIT

// --- Anomen: the knighthood (Anomen opens) ------------------------------------
// Before his test (AnomenIsKnight 0) and while she is still a squire.
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("AnomenIsKnight","GLOBAL",0)
!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2BAnomen","GLOBAL",0)~ THEN ~BANOMEN~ ed_anomen
  @2640 DO ~SetGlobal("ED#E2BAnomen","GLOBAL",1)~
  == ~ED#E2B~ @2641
  == ~BANOMEN~ @2642
  == ~ED#E2B~ @2643
  == ~BANOMEN~ @2644
  == ~ED#E2B~ @2645
  == ~BANOMEN~ @2646
EXIT

// --- Viconia: kneeling (Viconia opens) ----------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E2BViconia","GLOBAL",0)~ THEN ~BVICONI~ ed_viconia
  @2660 DO ~SetGlobal("ED#E2BViconia","GLOBAL",1)~
  == ~ED#E2B~ @2661
  == ~BVICONI~ @2662
  == ~ED#E2B~ @2663
  == ~BVICONI~ @2664
  == ~BVICONI~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @2665
  == ~ED#E2B~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @2666
  == ~BVICONI~ @2667
EXIT

// --- Edwin: charity (Edwin opens) ---------------------------------------------
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E2BEdwin","GLOBAL",0)~ THEN ~BEDWIN~ ed_edwin
  @2680 DO ~SetGlobal("ED#E2BEdwin","GLOBAL",1)~
  == ~ED#E2B~ @2681
  == ~BEDWIN~ @2682
  == ~ED#E2B~ @2683
  == ~BEDWIN~ @2684
  == ~ED#E2B~ @2685
  == ~BEDWIN~ @2686
EXIT
