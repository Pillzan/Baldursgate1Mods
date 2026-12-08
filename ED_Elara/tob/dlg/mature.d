// Optional component 4. Player-facing strings live in bg2_romance_mature.tra.
// The rest script queues one scene. Only the opening state needs a trigger.
APPEND ~ED#E25J~

// One More Morning
IF ~Global("ED#MaturePending","GLOBAL",2)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
Global("Chapter","GLOBAL",%ed_ch_10%)
!AreaCheck("AR6200")
Global("ED#E2Stay","GLOBAL",1)
OR(2)
!Global("IS#I2RomActive","GLOBAL",1)
!Global("IS#RivChoice","GLOBAL",0)~ THEN BEGIN ed_mature_2_open_0
  SAY @6928
  IF ~~ THEN GOTO ed_mature_2_open_1
END

IF ~~ THEN BEGIN ed_mature_2_open_1
  SAY @6929
  IF ~~ THEN REPLY @6930 DO ~SetGlobal("ED#Mature2","GLOBAL",2) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_2_body_0
  IF ~~ THEN REPLY @6931 DO ~SetGlobal("ED#Mature2","GLOBAL",3) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_2_decline
END

IF ~~ THEN BEGIN ed_mature_2_body_0
  SAY @6932
  IF ~~ THEN GOTO ed_mature_2_body_1
END

IF ~~ THEN BEGIN ed_mature_2_body_1
  SAY @6933
  IF ~~ THEN GOTO ed_mature_2_body_2
END

IF ~~ THEN BEGIN ed_mature_2_body_2
  SAY @6934
  IF ~~ THEN GOTO ed_mature_2_body_3
END

IF ~~ THEN BEGIN ed_mature_2_body_3
  SAY @6935
  IF ~~ THEN REPLY @6936 GOTO ed_mature_2_body_4
END

IF ~~ THEN BEGIN ed_mature_2_body_4
  SAY @6937
  IF ~~ THEN GOTO ed_mature_2_body_5
END

IF ~~ THEN BEGIN ed_mature_2_body_5
  SAY @6938
  IF ~~ THEN GOTO ed_mature_2_body_6
END

IF ~~ THEN BEGIN ed_mature_2_body_6
  SAY @6939
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mature_2_decline
  SAY @6940
  IF ~~ THEN EXIT
END

END
