// Mature romance scenes (18+), optional component 4: scene 1, Shadows of Amn
// (life arc stage 5), appended to ED#E2J. Text: tra/english/bg2_romance_mature.tra
// @6800-@6818. Suggestion only: the scene fades out before anything explicit.
//
//   ED#Mature1      0 not offered, 1 pending (a rest set it, bg2/baf/mature.baf),
//                   2 played, 3 declined (the romance goes on unaffected)
//   ED#Mature1Morn  0, 1 the morning after is ready, 2 said
//
// She asks first. Yes: a short build-up, then the same fade as romance talk 14
// (bg2/dlg/romance.d), then the morning after, started by the script once the
// fade is over. Not tonight sets ED#Mature1 back to 0, so a later rest offers
// it again. No sets 3. The gates repeat those of the script: an arc banter of
// stage 5 has played, the romance is active, Isolde's rivalry is not open
// (IS#RivFreeze is 0 when her mod is absent) and romance talk 15 (the
// bedroll talk after the hearing, ED#E2Rom 29) has been played (ED#E2Rom above 29).

APPEND ~ED#E2J~

IF ~Global("ED#Mature1","GLOBAL",1)
GlobalGT("ED#Arc","GLOBAL",40)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("ED#E2Rom","GLOBAL",29)~ THEN BEGIN ed_mat1
  SAY @6800
  IF ~~ THEN REPLY @6801 GOTO ed_mat1_yes
  IF ~~ THEN REPLY @6802 DO ~SetGlobal("ED#Mature1","GLOBAL",0)~ GOTO ed_mat1_later
  IF ~~ THEN REPLY @6803 DO ~SetGlobal("ED#Mature1","GLOBAL",3)~ GOTO ed_mat1_no
END

IF ~~ THEN BEGIN ed_mat1_later
  SAY @6804
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mat1_no
  SAY @6805
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mat1_yes
  SAY @6806
  IF ~~ THEN GOTO ed_mat1_kiss
END

IF ~~ THEN BEGIN ed_mat1_kiss
  SAY @6807
  IF ~~ THEN GOTO ed_mat1_night
END

// The scene is implied only: a fade to black and back, as in talk 14. The
// morning after starts once the fade is done (ED#Mature1Morn).
IF ~~ THEN BEGIN ed_mat1_night
  SAY @6808
  IF ~~ THEN DO ~SetGlobal("ED#Mature1","GLOBAL",2)
SetInterrupt(FALSE)
FadeToColor([20.0],0)
Wait(3)
FadeFromColor([20.0],0)
SetGlobal("ED#Mature1Morn","GLOBAL",1)
SetInterrupt(TRUE)~ EXIT
END

IF ~Global("ED#Mature1","GLOBAL",2)
Global("ED#Mature1Morn","GLOBAL",1)~ THEN BEGIN ed_mat1_morn
  SAY @6810
  IF ~~ THEN REPLY @6811 DO ~SetGlobal("ED#Mature1Morn","GLOBAL",2)~ GOTO ed_mat1_morn_a
  IF ~~ THEN REPLY @6812 DO ~SetGlobal("ED#Mature1Morn","GLOBAL",2)~ GOTO ed_mat1_morn_b
  IF ~~ THEN REPLY @6813 DO ~SetGlobal("ED#Mature1Morn","GLOBAL",2)~ GOTO ed_mat1_morn_c
END

IF ~~ THEN BEGIN ed_mat1_morn_a
  SAY @6814
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_mat1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_mat1_fallen
END

IF ~~ THEN BEGIN ed_mat1_morn_b
  SAY @6815
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_mat1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_mat1_fallen
END

IF ~~ THEN BEGIN ed_mat1_morn_c
  SAY @6816
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_mat1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_mat1_fallen
END

IF ~~ THEN BEGIN ed_mat1_paladin
  SAY @6817
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mat1_fallen
  SAY @6818
  IF ~~ THEN EXIT
END

END // APPEND ED#E2J
