// EET only: Elara's SoA reunion after Siege of Dragonspear, appended to ED#E2.
// Compiled in the same COMPILE as bg2/dlg/ED#E2.d (lib/bg2.tpa), so it can GOTO
// that file's states (reunion, reunion_offer). Text: bg2_eet.tra.
//
// On EET case 1 of the spawn (bg2/baf/eet_spawn.baf) moves the creature she was
// in BG1 and SoD to the hall and sets ED#E2Reunion 1. The game already knows
// they travelled together, so the first meeting's "have we met" question is
// never asked: these states carry WEIGHTs below it and branch on
// ED#EETParting, set at the arrest or the end of SoD (bg2/baf/eet_arrest.baf,
// bg2/baf/eet_parting.baf):
//   below 2  parted after BG1 (1), or not recorded (0): SoA's own reunion
//   2        left behind in SoD (in the north, or at the Ducal Palace in
//            chapter 7): she heard the news where she waited
//   3        with the party when SoD ended: split up at the arrest, she went
//            south to the Order
// Each sets ED#E2Met 1. After that ED#E2's meet_again_reunion takes over.

APPEND ~ED#E2~

// --- Variant 1: parted after BG1 ---
IF WEIGHT #-3 ~Global("ED#E2Met","GLOBAL",0)
Global("ED#E2Reunion","GLOBAL",1)
GlobalLT("ED#EETParting","GLOBAL",2)~ THEN BEGIN ed_eet_parted
  SAY @1100
  IF ~!Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN DO ~SetGlobal("ED#E2Met","GLOBAL",1)~ GOTO reunion
  IF ~Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN DO ~SetGlobal("ED#E2Met","GLOBAL",1)~ GOTO ed_eet_parted_flirt
END

// The BG1 flirt track (v0.7.0): with ED#ElaraFlirtEnd 1 she remembers the hand
// in Chapter 7 with one line, then the variant goes on as before.
IF ~~ THEN BEGIN ed_eet_parted_flirt
  SAY @5160
  IF ~~ THEN GOTO reunion
END

// --- Variant 2: left behind in SoD ---
IF WEIGHT #-2 ~Global("ED#E2Met","GLOBAL",0)
Global("ED#E2Reunion","GLOBAL",1)
Global("ED#EETParting","GLOBAL",2)~ THEN BEGIN ed_eet_behind
  SAY @3500
  IF ~~ THEN REPLY @3501 DO ~SetGlobal("ED#E2Met","GLOBAL",1)~ GOTO ed_eet_behind_taken
  IF ~~ THEN REPLY @3502 DO ~SetGlobal("ED#E2Met","GLOBAL",1)~ GOTO ed_eet_behind_south
END

IF ~~ THEN BEGIN ed_eet_behind_taken
  SAY @3503
  IF ~~ THEN GOTO ed_eet_behind_south
END

IF ~~ THEN BEGIN ed_eet_behind_south
  SAY @3504 = @1109
  IF ~!Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN GOTO reunion_offer
  IF ~Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN GOTO ed_eet_sod_flirt
END

// --- Variant 3: with the party when SoD ended ---
IF WEIGHT #-1 ~Global("ED#E2Met","GLOBAL",0)
Global("ED#E2Reunion","GLOBAL",1)
Global("ED#EETParting","GLOBAL",3)~ THEN BEGIN ed_eet_arrest
  SAY @3510
  IF ~~ THEN REPLY @3511 DO ~SetGlobal("ED#E2Met","GLOBAL",1)~ GOTO ed_eet_arrest_taken
  IF ~~ THEN REPLY @3512 DO ~SetGlobal("ED#E2Met","GLOBAL",1)~ GOTO ed_eet_arrest_south
END

IF ~~ THEN BEGIN ed_eet_arrest_taken
  SAY @3513
  IF ~~ THEN GOTO ed_eet_arrest_south
END

IF ~~ THEN BEGIN ed_eet_arrest_south
  SAY @3514 = @1109
  IF ~!Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN GOTO reunion_offer
  IF ~Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN GOTO ed_eet_sod_flirt
END


// Variants 2 and 3 (they went through SoD together, or nearly): one line for
// the BG1 flirt track, then the join offer.
IF ~~ THEN BEGIN ed_eet_sod_flirt
  SAY @5161
  IF ~~ THEN GOTO reunion_offer
END

END
