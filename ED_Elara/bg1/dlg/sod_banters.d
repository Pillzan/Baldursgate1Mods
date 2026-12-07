// Siege of Dragonspear: Elara's banters with the SoD companions. Compiled by
// lib/sod.tpa after bg1/dlg/ED#ELARA.d has created ED#ELARB (her banter file,
// BDBANTER.2DA row) and after bg1/dlg/sod_banter_file.d has created the
// companions' banter files where they were missing. Text in
// tra/english/sod.tra (@800-@844).
//
// Banters that open with a companion's line are CHAINed into the file that
// BDBANTER.2DA names for that companion (BDCORWIB for Corwin, BDGLINTB for
// Glint), so the engine plays them when it picks that companion. Banters that
// Elara opens live in ED#ELARB, from chapter 8 (SoD); the companions' lines
// there are spoken from their SoD join files (BDDIALOG.2DA: BDVOGHIJ,
// BDMKHIIJ, BDCORWIJ), the dialogue files they have while in the party. The
// four companions are SoD's own, whose files have the same names on BG:EE
// and EET. Each banter plays once, guarded by its own ED#SoDB* global.

// --- Corwin: fathers and daughters (Corwin opens) ------------------------------
CHAIN IF ~IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
GlobalGT("CHAPTER","GLOBAL",7)
Global("ED#SoDBCorwin","GLOBAL",0)~ THEN ~BDCORWIB~ ed_sod_b_corwin
  @800 DO ~SetGlobal("ED#SoDBCorwin","GLOBAL",1)~
  == ~ED#ELARB~ @801
  == ~BDCORWIB~ @802
  == ~ED#ELARB~ @803
  == ~BDCORWIB~ @804
EXIT

// --- Glint: armour (Glint opens) -----------------------------------------------
CHAIN IF ~IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
GlobalGT("CHAPTER","GLOBAL",7)
Global("ED#SoDBGlint","GLOBAL",0)~ THEN ~BDGLINTB~ ed_sod_b_glint
  @810 DO ~SetGlobal("ED#SoDBGlint","GLOBAL",1)~
  == ~ED#ELARB~ @811
  == ~BDGLINTB~ @812
  == ~ED#ELARB~ @813
  == ~BDGLINTB~ @814
EXIT

// --- Voghiln: the song (Elara opens) -------------------------------------------
CHAIN IF ~IsValidForPartyDialogue("VOGHILN")
See("VOGHILN")
GlobalGT("CHAPTER","GLOBAL",7)
Global("ED#SoDBVoghiln","GLOBAL",0)~ THEN ~ED#ELARB~ ed_sod_b_voghiln
  @820 DO ~SetGlobal("ED#SoDBVoghiln","GLOBAL",1)~
  == ~BDVOGHIJ~ @821
  == ~ED#ELARB~ @822
  == ~BDVOGHIJ~ @823
  == ~ED#ELARB~ @824
EXIT

// --- M'Khiin: the stares (Elara opens) -----------------------------------------
CHAIN IF ~IsValidForPartyDialogue("MKHIIN")
See("MKHIIN")
GlobalGT("CHAPTER","GLOBAL",7)
Global("ED#SoDBMKhiin","GLOBAL",0)~ THEN ~ED#ELARB~ ed_sod_b_mkhiin
  @830 DO ~SetGlobal("ED#SoDBMKhiin","GLOBAL",1)~
  == ~BDMKHIIJ~ @831
  == ~ED#ELARB~ @832
  == ~BDMKHIIJ~ @833
  == ~ED#ELARB~ @834
EXIT

// --- Corwin: the crusaders (Elara opens; after Corwin's own banter) ------------
CHAIN IF ~IsValidForPartyDialogue("CORWIN")
See("CORWIN")
GlobalGT("CHAPTER","GLOBAL",7)
Global("ED#SoDBCorwin","GLOBAL",1)
Global("ED#SoDBCorwin2","GLOBAL",0)~ THEN ~ED#ELARB~ ed_sod_b_corwin2
  @840 DO ~SetGlobal("ED#SoDBCorwin2","GLOBAL",1)~
  == ~BDCORWIJ~ @841
  == ~ED#ELARB~ @842
  == ~BDCORWIJ~ @843
  == ~ED#ELARB~ @844
EXIT
