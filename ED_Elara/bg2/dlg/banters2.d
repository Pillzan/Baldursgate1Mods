// Banters between Elara and six more SoA companions (v0.13.0). Text:
// bg2_banters2.tra @7700-@7849. Compiled after banters.d, which creates ED#E2B
// (Elara's banter file, registered in INTERDIA.2DA by lib/bg2.tpa).
//
// Same rules as banters.d: a banter that the companion opens goes into that
// companion's own banter file (BJAN, BVALYGA, BHAERDA, BKORGAN), one that Elara
// opens goes into ED#E2B (Nalia, Cernd; their lines go to BNALIA and BCERND).
// Each banter plays once, guarded by its own global ED#E2B<Name> (0 -> 1), and
// both speakers must be in the party and able to talk.
//
// Companion banter files and script names (verified in BG2:EE):
//   BJAN Jan   BNALIA Nalia   BVALYGA Valygar   BHAERDA HaerDalis
//   BCERND Cernd   BKORGAN Korgan
//
// Her status is named in two lines only (Haer'Dalis teases her about it, Korgan
// waits for her fall), so those two have three exclusive variants: plain (not
// knighted, not fallen), knighted, fallen. Every other line reads the same for
// all. The checks (wave3b-gate.py: banters, status_variants) walk the files.

// --- Jan: turnips against oaths (Jan opens) -----------------------------------
CHAIN IF ~IsValidForPartyDialogue("Jan")
IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E2BJan","GLOBAL",0)~ THEN ~BJAN~ ed_jan_turnip
  @7700 DO ~SetGlobal("ED#E2BJan","GLOBAL",1)~
  == ~ED#E2B~ @7701
  == ~BJAN~ @7702
  == ~ED#E2B~ @7703
  == ~BJAN~ @7704
  == ~ED#E2B~ @7705
  == ~BJAN~ @7706
EXIT

// --- Nalia: noble duty against charity (Elara opens) --------------------------
CHAIN IF ~IsValidForPartyDialogue("Nalia")
See("Nalia")
IsValidForPartyDialogue("%ed_dv%")
Global("ED#E2BNalia","GLOBAL",0)~ THEN ~ED#E2B~ ed_nalia_duty
  @7710 DO ~SetGlobal("ED#E2BNalia","GLOBAL",1)~
  == ~BNALIA~ @7711
  == ~ED#E2B~ @7712
  == ~BNALIA~ @7713
  == ~ED#E2B~ @7714
  == ~BNALIA~ @7715
  == ~ED#E2B~ @7716
  == ~BNALIA~ @7717
  == ~ED#E2B~ @7718
EXIT

// --- Valygar: duty to blood (Valygar opens) -----------------------------------
CHAIN IF ~IsValidForPartyDialogue("Valygar")
IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E2BValygar","GLOBAL",0)~ THEN ~BVALYGA~ ed_valygar_blood
  @7720 DO ~SetGlobal("ED#E2BValygar","GLOBAL",1)~
  == ~ED#E2B~ @7721
  == ~BVALYGA~ @7722
  == ~ED#E2B~ @7723
  == ~BVALYGA~ @7724
  == ~ED#E2B~ @7725
  == ~BVALYGA~ @7726
EXIT

// --- Haer'Dalis: chaos against order (Haer'Dalis opens) ------------------------
// The squire / knight / fallen tease: @7736 / @7737 / @7738, exclusive.
CHAIN IF ~IsValidForPartyDialogue("HaerDalis")
IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E2BHaerDalis","GLOBAL",0)~ THEN ~BHAERDA~ ed_haerdalis_cage
  @7730 DO ~SetGlobal("ED#E2BHaerDalis","GLOBAL",1)~
  == ~ED#E2B~ @7731
  == ~BHAERDA~ @7732
  == ~ED#E2B~ @7733
  == ~BHAERDA~ @7734
  == ~ED#E2B~ @7735
  == ~BHAERDA~ IF ~!Global("ED#E2Knight","GLOBAL",1)
OR(2)
!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7736
  == ~BHAERDA~ IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN @7737
  == ~BHAERDA~ IF ~Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7738
  == ~ED#E2B~ @7739
  == ~BHAERDA~ @7740
EXIT

// --- Cernd: balance against oath (Elara opens) --------------------------------
CHAIN IF ~IsValidForPartyDialogue("Cernd")
See("Cernd")
IsValidForPartyDialogue("%ed_dv%")
Global("ED#E2BCernd","GLOBAL",0)~ THEN ~ED#E2B~ ed_cernd_balance
  @7745 DO ~SetGlobal("ED#E2BCernd","GLOBAL",1)~
  == ~BCERND~ @7746
  == ~ED#E2B~ @7747
  == ~BCERND~ @7748
  == ~ED#E2B~ @7749
  == ~BCERND~ @7750
  == ~ED#E2B~ @7751
  == ~BCERND~ @7752
EXIT

// --- Korgan: open contempt (Korgan opens) -------------------------------------
// He waits for her fall: @7761 squire / @7762 knight / @7763 fallen, exclusive.
CHAIN IF ~IsValidForPartyDialogue("Korgan")
IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E2BKorgan","GLOBAL",0)~ THEN ~BKORGAN~ ed_korgan_leash
  @7755 DO ~SetGlobal("ED#E2BKorgan","GLOBAL",1)~
  == ~ED#E2B~ @7756
  == ~BKORGAN~ @7757
  == ~ED#E2B~ @7758
  == ~BKORGAN~ @7759
  == ~ED#E2B~ @7760
  == ~BKORGAN~ IF ~!Global("ED#E2Knight","GLOBAL",1)
OR(2)
!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7761
  == ~BKORGAN~ IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN @7762
  == ~BKORGAN~ IF ~Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7763
  == ~ED#E2B~ @7764
  == ~BKORGAN~ @7765
EXIT
