// Siege of Dragonspear (v0.7.0): the follow-up to the BG1 flirt track, for an
// Elara who is in the party. One talk on the march, started by
// bg1/baf/ED#ELARA.baf (chapter 8-12, ED#ElaraFlirtEnd 1, ED#SoDFlirt 0).
// Appended to her SoD join file %ed_sod_join% (ED#ELARJ on BG:EE, ED#E2J on
// EET). The reunion variant in bg1/dlg/sod.d sets ED#SoDFlirt too, so the
// player sees one of the two, never both. Text in bg1_flirt.tra.

APPEND ~%ed_sod_join%~

IF WEIGHT #-2 ~Global("ED#ElaraFlirtEnd","GLOBAL",1)
Global("ED#SoDFlirt","GLOBAL",0)
GlobalGT("CHAPTER","GLOBAL",7)
GlobalLT("CHAPTER","GLOBAL",13)~ THEN BEGIN ed_sod_flirt
  SAY @5121 = @5122
  IF ~~ THEN REPLY @5123 DO ~SetGlobal("ED#SoDFlirt","GLOBAL",1)~ GOTO ed_sod_flirt_yes
  IF ~~ THEN REPLY @5124 DO ~SetGlobal("ED#SoDFlirt","GLOBAL",1)~ GOTO ed_sod_flirt_later
END

IF ~~ THEN BEGIN ed_sod_flirt_yes
  SAY @5125
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_sod_flirt_later
  SAY @5126
  IF ~~ THEN EXIT
END

END
