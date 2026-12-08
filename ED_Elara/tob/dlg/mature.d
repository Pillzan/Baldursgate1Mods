// Mature romance scenes (18+), optional component 4: scene 2, Throne of Bhaal
// (life arc stage 6), appended to ED#E25J. Text: tra/english/bg2_romance_mature.tra
// @6860-@6877. Suggestion only: the scene fades out before anything explicit.
// The text never names her standing (paladin, fallen, restored), so it serves
// every verdict.
//
//   ED#Mature2      0 not offered, 1 pending (a rest set it, tob/baf/mature.baf),
//                   2 played, 3 declined (the romance goes on unaffected)
//   ED#Mature2Morn  0, 1 the morning after is ready, 2 said
//
// Same shape as scene 1 (bg2/dlg/mature.d). The rivalry gate: no scene while
// Isolde's rivalry is open (IS#RivFreeze 1, or IS#RivFreeze 0 only because she is
// out of the party while her romance is active and the choice not made), and none once the choice went
// against Elara (Isolde's mod then sets ED#E2RomActive to 2).

APPEND ~ED#E25J~

IF ~Global("ED#Mature2","GLOBAL",1)
GlobalGT("ED#Arc","GLOBAL",51)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
OR(2)
!Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#RivChoice","GLOBAL",0)~ THEN BEGIN ed_mat2
  SAY @6860
  IF ~~ THEN REPLY @6861 GOTO ed_mat2_yes
  IF ~~ THEN REPLY @6862 DO ~SetGlobal("ED#Mature2","GLOBAL",0)~ GOTO ed_mat2_later
  IF ~~ THEN REPLY @6863 DO ~SetGlobal("ED#Mature2","GLOBAL",3)~ GOTO ed_mat2_no
END

IF ~~ THEN BEGIN ed_mat2_later
  SAY @6864
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mat2_no
  SAY @6865
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mat2_yes
  SAY @6866
  IF ~~ THEN GOTO ed_mat2_kiss
END

IF ~~ THEN BEGIN ed_mat2_kiss
  SAY @6867
  IF ~~ THEN GOTO ed_mat2_night
END

// A fade to black and back; the morning after starts once it is done.
IF ~~ THEN BEGIN ed_mat2_night
  SAY @6868
  IF ~~ THEN DO ~SetGlobal("ED#Mature2","GLOBAL",2)
SetInterrupt(FALSE)
FadeToColor([20.0],0)
Wait(3)
FadeFromColor([20.0],0)
SetGlobal("ED#Mature2Morn","GLOBAL",1)
SetInterrupt(TRUE)~ EXIT
END

IF ~Global("ED#Mature2","GLOBAL",2)
Global("ED#Mature2Morn","GLOBAL",1)~ THEN BEGIN ed_mat2_morn
  SAY @6870
  IF ~~ THEN REPLY @6871 DO ~SetGlobal("ED#Mature2Morn","GLOBAL",2)~ GOTO ed_mat2_morn_a
  IF ~~ THEN REPLY @6872 DO ~SetGlobal("ED#Mature2Morn","GLOBAL",2)~ GOTO ed_mat2_morn_b
  IF ~~ THEN REPLY @6873 DO ~SetGlobal("ED#Mature2Morn","GLOBAL",2)~ GOTO ed_mat2_morn_c
END

IF ~~ THEN BEGIN ed_mat2_morn_a
  SAY @6874 = @6877
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mat2_morn_b
  SAY @6875 = @6877
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mat2_morn_c
  SAY @6876 = @6877
  IF ~~ THEN EXIT
END

END // APPEND ED#E25J
