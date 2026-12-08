// Siege of Dragonspear: Elara's banters with the SoD companions. Compiled by
// lib/sod.tpa after bg1/dlg/ED#ELARA.d has created ED#ELARB (her banter file,
// BDBANTER.2DA row) and after bg1/dlg/sod_banter_file.d has created the
// companions' banter files where they were missing. Text in
// tra/english/sod.tra (@800-@844 and @860-@894).
//
// Banters that open with a companion's line are CHAINed into the file that
// BDBANTER.2DA names for that companion (BDCORWIB for Corwin, BDGLINTB for
// Glint, BDDORNB for Dorn, BDNEERAB for Neera), so the engine plays them when
// it picks that companion. Banters that
// Elara opens live in ED#ELARB, from chapter 8 (SoD); the companions' lines
// there are spoken from their SoD join files (BDDIALOG.2DA: BDVOGHIJ,
// BDMKHIIJ, BDCORWIJ), the dialogue files they have while in the party. The
// first four companions are SoD's own, whose files have the same names on
// BG:EE and EET. The five later banters (Dorn, Rasaad, Minsc, Neera, Baeloth) are
// BG1 companions whose SoD join files are named by the ed_sod_j_ variables (lib/platform.tpa:
// BDDORNJ on BG:EE, DORNJ on EET and so on), so this file is compiled with
// EVALUATE_BUFFER. Each banter plays once, guarded by its own ED#SoDB* global.
// The five later banters play in SoD only: CHAPTER 8 to 12.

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

// --- Dorn: oaths (Dorn opens) ------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("DORN")
See("DORN")
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#SoDBDorn","GLOBAL",0)~ THEN ~BDDORNB~ ed_sod_b_dorn
  @860 DO ~SetGlobal("ED#SoDBDorn","GLOBAL",1)~
  == ~ED#ELARB~ @861
  == ~BDDORNB~ @862
  == ~ED#ELARB~ @863
  == ~BDDORNB~ @864
  == ~ED#ELARB~ @865
  == ~BDDORNB~ @866
EXIT

// --- Rasaad: Selune and Torm (Elara opens) -----------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("RASAAD")
See("RASAAD")
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#SoDBRasaad","GLOBAL",0)~ THEN ~ED#ELARB~ ed_sod_b_rasaad
  @867 DO ~SetGlobal("ED#SoDBRasaad","GLOBAL",1)~
  == ~%ed_sod_j_RASAAD%~ @868
  == ~ED#ELARB~ @869
  == ~%ed_sod_j_RASAAD%~ @870
  == ~ED#ELARB~ @871
  == ~%ed_sod_j_RASAAD%~ @872
  == ~ED#ELARB~ @873
EXIT

// --- Minsc: Boo (Elara opens) ------------------------------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("MINSC")
See("MINSC")
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#SoDBMinsc","GLOBAL",0)~ THEN ~ED#ELARB~ ed_sod_b_minsc
  @874 DO ~SetGlobal("ED#SoDBMinsc","GLOBAL",1)~
  == ~%ed_sod_j_MINSC%~ @875
  == ~ED#ELARB~ @876
  == ~%ed_sod_j_MINSC%~ @877
  == ~ED#ELARB~ @878
  == ~%ed_sod_j_MINSC%~ @879
  == ~ED#ELARB~ @880
EXIT

// --- Neera: wild magic and discipline (Neera opens) --------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("NEERA")
See("NEERA")
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#SoDBNeera","GLOBAL",0)~ THEN ~BDNEERAB~ ed_sod_b_neera
  @881 DO ~SetGlobal("ED#SoDBNeera","GLOBAL",1)~
  == ~ED#ELARB~ @882
  == ~BDNEERAB~ @883
  == ~ED#ELARB~ @884
  == ~BDNEERAB~ @885
  == ~ED#ELARB~ @886
  == ~BDNEERAB~ @887
EXIT

// --- Baeloth: contempt and patience (Elara opens) ----------------------------
CHAIN IF ~GlobalGT("CHAPTER","GLOBAL",7) GlobalLT("CHAPTER","GLOBAL",13)
IsValidForPartyDialogue("BAELOTH")
See("BAELOTH")
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#SoDBBaeloth","GLOBAL",0)~ THEN ~ED#ELARB~ ed_sod_b_baeloth
  @888 DO ~SetGlobal("ED#SoDBBaeloth","GLOBAL",1)~
  == ~%ed_sod_j_BAELOTH%~ @889
  == ~ED#ELARB~ @890
  == ~%ed_sod_j_BAELOTH%~ @891
  == ~ED#ELARB~ @892
  == ~%ed_sod_j_BAELOTH%~ @893
  == ~ED#ELARB~ @894
EXIT
