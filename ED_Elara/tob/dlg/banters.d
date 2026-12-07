// Banters in Throne of Bhaal. Text: tob_banters.tra.
//
// ED#E25B is Elara's ToB banter file (INTERDIA.2DA 25FILE, lib/tob.tpa).
// Banters that open with a companion's line are appended to that companion's
// ToB banter file. Each plays once, guarded by its own ED#E2T<Name> global.
//
// ToB banter files and script names (verified in BG2:EE's INTERDIA.2DA):
//   BSAREV25 Sarevok   BJAHEI25 Jaheira   BKELDO25 Keldorn   BIMOEN25 Imoen2

BEGIN ~ED#E25B~

// --- Sarevok: the man who murdered Gorion (Elara opens) ----------------------
CHAIN IF ~InParty("Sarevok")
IsValidForPartyDialogue("Sarevok")
Global("ED#E2TSarevok","GLOBAL",0)~ THEN ~ED#E25B~ ed_sarevok
  @4500 DO ~SetGlobal("ED#E2TSarevok","GLOBAL",1)~
  == ~BSAREV25~ @4501
  == ~ED#E25B~ @4502
  == ~BSAREV25~ @4503
  == ~ED#E25B~ @4504
EXIT

// --- Jaheira: oaths that outlive the people they were sworn to (Elara opens) -
CHAIN IF ~InParty("Jaheira")
IsValidForPartyDialogue("Jaheira")
Global("ED#E2TJaheira","GLOBAL",0)~ THEN ~ED#E25B~ ed_jaheira
  @4510 DO ~SetGlobal("ED#E2TJaheira","GLOBAL",1)~
  == ~BJAHEI25~ @4511
  == ~ED#E25B~ @4512
  == ~BJAHEI25~ @4513
EXIT

// --- Keldorn: the order's verdict (Keldorn opens; after the verdict talk) ----
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
Global("ED#E2Verdict","GLOBAL",2)
Global("ED#E2TKeldorn","GLOBAL",0)~ THEN ~BKELDO25~ ed_keldorn_tob
  @4520 DO ~SetGlobal("ED#E2TKeldorn","GLOBAL",1)~
  == ~ED#E25B~ IF ~Global("ED#E2Redeemed","GLOBAL",1)~ THEN @4521
  == ~ED#E25B~ IF ~!Global("ED#E2Redeemed","GLOBAL",1)~ THEN @4522
  == ~BKELDO25~ @4523
  == ~ED#E25B~ @4524
EXIT

// --- Imoen: the sister who asked first (Imoen opens) -------------------------
CHAIN IF ~IsValidForPartyDialogue("%ed_dv%")
Global("ED#E2TImoen","GLOBAL",0)~ THEN ~BIMOEN25~ ed_imoen_tob
  @4530 DO ~SetGlobal("ED#E2TImoen","GLOBAL",1)~
  == ~ED#E25B~ @4531
  == ~BIMOEN25~ @4532
  == ~ED#E25B~ @4533
  == ~BIMOEN25~ @4534
EXIT
