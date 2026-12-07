// Banters between Elara and vanilla companions.
//
// ED#ELARB is Elara's banter file (registered in INTERDIA.2DA). Banters that
// open with a companion's line are appended to that companion's own banter
// file instead, so they fire when the engine picks that companion.
// Each banter plays once, guarded by its own ED#ElaraB* global.
// All are BG1 only, gated as her BG1 talks (CHAPTER below 8 and
// SOD_fromimport 0): ED#ELARB is her banter file in SoD too (BDBANTER.2DA),
// and on EET the party can come back to BG1 areas later.
//
// Companion banter files and script names (verified in BG:EE):
//   BIMOEN Imoen   BKHALI Khalid   BJAHEI Jaheira   BAJANT AJANTIS
//   BMINSC Minsc   BVICON VICONIA  BEDWIN Edwin

BEGIN ~ED#ELARB~

// --- Imoen 1: polishing armour (Elara opens) --------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("%ed_imoen%")
See("%ed_imoen%")
Global("ED#ElaraBImoen1","GLOBAL",0)~ THEN ~ED#ELARB~ ed_imoen1
  @300 DO ~SetGlobal("ED#ElaraBImoen1","GLOBAL",1)~
  == ~BIMOEN~ @301
  == ~ED#ELARB~ @302
  == ~BIMOEN~ @303
  == ~ED#ELARB~ @304
  == ~BIMOEN~ @305
EXIT

// --- Imoen 2 (Chapter 3+): the scar (Imoen opens) ----------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
GlobalGT("CHAPTER","GLOBAL",2)
Global("ED#ElaraBImoen1","GLOBAL",1)
Global("ED#ElaraBImoen2","GLOBAL",0)~ THEN ~BIMOEN~ ed_imoen2
  @310 DO ~SetGlobal("ED#ElaraBImoen2","GLOBAL",1)~
  == ~ED#ELARB~ @311
  == ~BIMOEN~ @312
  == ~ED#ELARB~ @313
  == ~BIMOEN~ @314
EXIT

// --- Khalid: fear (Khalid opens) ---------------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#ElaraBKhalid","GLOBAL",0)~ THEN ~BKHALI~ ed_khalid
  @320 DO ~SetGlobal("ED#ElaraBKhalid","GLOBAL",1)~
  == ~ED#ELARB~ @321
  == ~BKHALI~ @322
  == ~ED#ELARB~ @323
  == ~BKHALI~ @324
EXIT

// --- Jaheira: law and balance (Jaheira opens) --------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#ElaraBJaheira","GLOBAL",0)~ THEN ~BJAHEI~ ed_jaheira
  @330 DO ~SetGlobal("ED#ElaraBJaheira","GLOBAL",1)~
  == ~ED#ELARB~ @331
  == ~BJAHEI~ @332
  == ~ED#ELARB~ @333
  == ~BJAHEI~ @334
EXIT

// --- Ajantis: two paladins (Ajantis opens) -----------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#ElaraBAjantis","GLOBAL",0)~ THEN ~BAJANT~ ed_ajantis
  @340 DO ~SetGlobal("ED#ElaraBAjantis","GLOBAL",1)~
  == ~ED#ELARB~ @341
  == ~BAJANT~ @342
  == ~ED#ELARB~ @343
EXIT

// --- Minsc: Boo (Minsc opens) -------------------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#ElaraBMinsc","GLOBAL",0)~ THEN ~%ed_dlg_BMINSC%~ ed_minsc
  @350 DO ~SetGlobal("ED#ElaraBMinsc","GLOBAL",1)~
  == ~ED#ELARB~ @351
  == ~%ed_dlg_BMINSC%~ @352
  == ~ED#ELARB~ @353
  == ~%ed_dlg_BMINSC%~ @354
EXIT

// --- Viconia: faith (Viconia opens) ------------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#ElaraBViconia","GLOBAL",0)~ THEN ~BVICON~ ed_viconia
  @360 DO ~SetGlobal("ED#ElaraBViconia","GLOBAL",1)~
  == ~ED#ELARB~ @361
  == ~BVICON~ @362
  == ~ED#ELARB~ @363
  == ~BVICON~ @364
EXIT

// --- Edwin: armour noise (Edwin opens) ---------------------------------------
CHAIN IF ~GlobalLT("CHAPTER","GLOBAL",8)
Global("SOD_fromimport","GLOBAL",0)
IsValidForPartyDialogue("ED#ELARA")
See("ED#ELARA")
Global("ED#ElaraBEdwin","GLOBAL",0)~ THEN ~%ed_dlg_BEDWIN%~ ed_edwin
  @370 DO ~SetGlobal("ED#ElaraBEdwin","GLOBAL",1)~
  == ~ED#ELARB~ @371
  == ~%ed_dlg_BEDWIN%~ @372
  == ~ED#ELARB~ @373
  == ~%ed_dlg_BEDWIN%~ @374
EXIT
