// Optional component 4. Player-facing strings live in bg2_romance_mature.tra.
// The rest script queues one scene. Only the opening state needs a trigger.
APPEND ~ED#E2J~

// The Bolt on the Door
IF ~Global("ED#MaturePending","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%ed_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%ed_ch_8%)
GlobalGT("ED#E2Rom","GLOBAL",27)~ THEN BEGIN ed_mature_1_open_0
  SAY @6810
  IF ~~ THEN GOTO ed_mature_1_open_1
END

IF ~~ THEN BEGIN ed_mature_1_open_1
  SAY @6811
  IF ~~ THEN REPLY @6812 DO ~SetGlobal("ED#Mature1","GLOBAL",2) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_1_body_0
  IF ~~ THEN REPLY @6813 DO ~SetGlobal("ED#Mature1","GLOBAL",3) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_1_decline
  IF ~~ THEN REPLY @6800 DO ~SetGlobal("ED#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN ed_mature_1_body_0
  SAY @6814
  IF ~~ THEN GOTO ed_mature_1_body_1
END

IF ~~ THEN BEGIN ed_mature_1_body_1
  SAY @6815
  IF ~~ THEN REPLY @6816 GOTO ed_mature_1_body_2
END

IF ~~ THEN BEGIN ed_mature_1_body_2
  SAY @6817
  IF ~~ THEN GOTO ed_mature_1_body_3
END

IF ~~ THEN BEGIN ed_mature_1_body_3
  SAY @6818
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mature_1_decline
  SAY @6819
  IF ~~ THEN EXIT
END

// Love with Its Boots Off
IF ~Global("ED#MaturePending","GLOBAL",3)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%ed_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%ed_ch_8%)
GlobalGT("ED#E2Rom","GLOBAL",31)~ THEN BEGIN ed_mature_3_open_0
  SAY @6820
  IF ~~ THEN GOTO ed_mature_3_open_1
END

IF ~~ THEN BEGIN ed_mature_3_open_1
  SAY @6821
  IF ~~ THEN REPLY @6822 DO ~SetGlobal("ED#Mature3","GLOBAL",2) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_3_body_0
  IF ~~ THEN REPLY @6823 DO ~SetGlobal("ED#Mature3","GLOBAL",3) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_3_decline
  IF ~~ THEN REPLY @6800 DO ~SetGlobal("ED#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN ed_mature_3_body_0
  SAY @6824
  IF ~~ THEN GOTO ed_mature_3_body_1
END

IF ~~ THEN BEGIN ed_mature_3_body_1
  SAY @6825
  IF ~~ THEN GOTO ed_mature_3_body_2
END

IF ~~ THEN BEGIN ed_mature_3_body_2
  SAY @6826
  IF ~~ THEN REPLY @6827 GOTO ed_mature_3_body_3
END

IF ~~ THEN BEGIN ed_mature_3_body_3
  SAY @6828
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mature_3_decline
  SAY @6829
  IF ~~ THEN EXIT
END

// The Room at the Back
IF ~Global("ED#MaturePending","GLOBAL",4)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%ed_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%ed_ch_8%)
GlobalGT("ED#E2Rom","GLOBAL",33)
%ed_mature_inn%~ THEN BEGIN ed_mature_4_open_0
  SAY @6830
  IF ~~ THEN GOTO ed_mature_4_open_1
END

IF ~~ THEN BEGIN ed_mature_4_open_1
  SAY @6831
  IF ~~ THEN REPLY @6832 GOTO ed_mature_4_open_2
END

IF ~~ THEN BEGIN ed_mature_4_open_2
  SAY @6833
  IF ~~ THEN GOTO ed_mature_4_open_3
END

IF ~~ THEN BEGIN ed_mature_4_open_3
  SAY @6834
  IF ~~ THEN GOTO ed_mature_4_open_4
END

IF ~~ THEN BEGIN ed_mature_4_open_4
  SAY @6835
  IF ~~ THEN REPLY @6836 DO ~SetGlobal("ED#Mature4","GLOBAL",2) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_4_body_0
  IF ~~ THEN REPLY @6837 DO ~SetGlobal("ED#Mature4","GLOBAL",3) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_4_decline
  IF ~~ THEN REPLY @6800 DO ~SetGlobal("ED#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN ed_mature_4_body_0
  SAY @6838
  IF ~~ THEN GOTO ed_mature_4_body_1
END

IF ~~ THEN BEGIN ed_mature_4_body_1
  SAY @6839
  IF ~~ THEN REPLY @6840 GOTO ed_mature_4_body_2
END

IF ~~ THEN BEGIN ed_mature_4_body_2
  SAY @6841
  IF ~~ THEN GOTO ed_mature_4_body_3
END

IF ~~ THEN BEGIN ed_mature_4_body_3
  SAY @6842
  IF ~~ THEN GOTO ed_mature_4_body_4
END

IF ~~ THEN BEGIN ed_mature_4_body_4
  SAY @6843
  IF ~~ THEN GOTO ed_mature_4_body_5
END

IF ~~ THEN BEGIN ed_mature_4_body_5
  SAY @6844
  IF ~~ THEN GOTO ed_mature_4_body_6
END

IF ~~ THEN BEGIN ed_mature_4_body_6
  SAY @6845
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mature_4_decline
  SAY @6846
  IF ~~ THEN EXIT
END

// A Question of Tactics
IF ~Global("ED#MaturePending","GLOBAL",5)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%ed_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%ed_ch_8%)
GlobalGT("ED#E2Rom","GLOBAL",35)
%ed_mature_inn%~ THEN BEGIN ed_mature_5_open_0
  SAY @6847
  IF ~~ THEN GOTO ed_mature_5_open_1
END

IF ~~ THEN BEGIN ed_mature_5_open_1
  SAY @6848
  IF ~~ THEN REPLY @6849 DO ~SetGlobal("ED#Mature5","GLOBAL",2) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_5_body_0
  IF ~~ THEN REPLY @6850 DO ~SetGlobal("ED#Mature5","GLOBAL",3) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_5_decline
  IF ~~ THEN REPLY @6800 DO ~SetGlobal("ED#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN ed_mature_5_body_0
  SAY @6851
  IF ~~ THEN GOTO ed_mature_5_body_1
END

IF ~~ THEN BEGIN ed_mature_5_body_1
  SAY @6852
  IF ~~ THEN GOTO ed_mature_5_body_2
END

IF ~~ THEN BEGIN ed_mature_5_body_2
  SAY @6853
  IF ~~ THEN REPLY @6854 GOTO ed_mature_5_body_3
END

IF ~~ THEN BEGIN ed_mature_5_body_3
  SAY @6855
  IF ~~ THEN GOTO ed_mature_5_body_4
END

IF ~~ THEN BEGIN ed_mature_5_body_4
  SAY @6856
  IF ~~ THEN GOTO ed_mature_5_body_5
END

IF ~~ THEN BEGIN ed_mature_5_body_5
  SAY @6857
  IF ~~ THEN GOTO ed_mature_5_body_6
END

IF ~~ THEN BEGIN ed_mature_5_body_6
  SAY @6858
  IF ~~ THEN GOTO ed_mature_5_body_7
END

IF ~~ THEN BEGIN ed_mature_5_body_7
  SAY @6859
  IF ~~ THEN GOTO ed_mature_5_body_8
END

IF ~~ THEN BEGIN ed_mature_5_body_8
  SAY @6860
  IF ~~ THEN REPLY @6861 GOTO ed_mature_5_body_9
END

IF ~~ THEN BEGIN ed_mature_5_body_9
  SAY @6862
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mature_5_decline
  SAY @6863
  IF ~~ THEN EXIT
END

// The Looking Glass
IF ~Global("ED#MaturePending","GLOBAL",6)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%ed_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%ed_ch_8%)
GlobalGT("ED#E2Rom","GLOBAL",35)
%ed_mature_inn%~ THEN BEGIN ed_mature_6_open_0
  SAY @6864
  IF ~~ THEN GOTO ed_mature_6_open_1
END

IF ~~ THEN BEGIN ed_mature_6_open_1
  SAY @6865
  IF ~~ THEN REPLY @6866 DO ~SetGlobal("ED#Mature6","GLOBAL",2) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_6_body_0
  IF ~~ THEN REPLY @6867 DO ~SetGlobal("ED#Mature6","GLOBAL",3) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_6_decline
  IF ~~ THEN REPLY @6800 DO ~SetGlobal("ED#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN ed_mature_6_body_0
  SAY @6868
  IF ~~ THEN GOTO ed_mature_6_body_1
END

IF ~~ THEN BEGIN ed_mature_6_body_1
  SAY @6869
  IF ~~ THEN GOTO ed_mature_6_body_2
END

IF ~~ THEN BEGIN ed_mature_6_body_2
  SAY @6870
  IF ~~ THEN REPLY @6871 GOTO ed_mature_6_body_3
END

IF ~~ THEN BEGIN ed_mature_6_body_3
  SAY @6872
  IF ~~ THEN GOTO ed_mature_6_body_4
END

IF ~~ THEN BEGIN ed_mature_6_body_4
  SAY @6873
  IF ~~ THEN GOTO ed_mature_6_body_5
END

IF ~~ THEN BEGIN ed_mature_6_body_5
  SAY @6874
  IF ~~ THEN GOTO ed_mature_6_body_6
END

IF ~~ THEN BEGIN ed_mature_6_body_6
  SAY @6875
  IF ~~ THEN GOTO ed_mature_6_body_7
END

IF ~~ THEN BEGIN ed_mature_6_body_7
  SAY @6876
  IF ~~ THEN REPLY @6877 GOTO ed_mature_6_body_8
END

IF ~~ THEN BEGIN ed_mature_6_body_8
  SAY @6878
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mature_6_decline
  SAY @6879
  IF ~~ THEN EXIT
END

// A Table for Three
IF ~Global("ED#MaturePending","GLOBAL",7)
Global("ED#E2RomActive","GLOBAL",1)
Global("IS#RivFreeze","GLOBAL",0)
GlobalGT("Chapter","GLOBAL",%ed_mature_soa_min%)
GlobalLT("Chapter","GLOBAL",%ed_ch_8%)
GlobalGT("ED#E2Rom","GLOBAL",27)
GlobalGT("Chapter","GLOBAL",%ed_ch_5%)
Global("IS#I2Inv3","GLOBAL",1)
%ed_mature_inn%
Global("IS#I2RomActive","GLOBAL",1)
InParty("%ed_mature_isolde%")
IsValidForPartyDialogue("%ed_mature_isolde%")
See("%ed_mature_isolde%")~ THEN BEGIN ed_mature_7_open_0
  SAY @6880
  IF ~~ THEN GOTO ed_mature_7_open_1
END

IF ~~ THEN BEGIN ed_mature_7_open_1
  SAY @6881
  IF ~~ THEN GOTO ed_mature_7_open_2
END

IF ~~ THEN BEGIN ed_mature_7_open_2
  SAY @6882
  IF ~~ THEN GOTO ed_mature_7_open_3
END

IF ~~ THEN BEGIN ed_mature_7_open_3
  SAY @6883
  IF ~~ THEN GOTO ed_mature_7_open_4
END

IF ~~ THEN BEGIN ed_mature_7_open_4
  SAY @6884
  IF ~~ THEN REPLY @6885 DO ~SetGlobal("ED#Mature7","GLOBAL",2) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_7_body_0
  IF ~~ THEN REPLY @6886 DO ~SetGlobal("ED#Mature7","GLOBAL",3) SetGlobal("ED#MaturePending","GLOBAL",0)~ GOTO ed_mature_7_decline
  IF ~~ THEN REPLY @6800 DO ~SetGlobal("ED#MaturePending","GLOBAL",0)~ EXIT
END

IF ~~ THEN BEGIN ed_mature_7_body_0
  SAY @6887
  IF ~~ THEN GOTO ed_mature_7_body_1
END

IF ~~ THEN BEGIN ed_mature_7_body_1
  SAY @6888
  IF ~~ THEN GOTO ed_mature_7_body_2
END

IF ~~ THEN BEGIN ed_mature_7_body_2
  SAY @6889
  IF ~~ THEN GOTO ed_mature_7_body_3
END

IF ~~ THEN BEGIN ed_mature_7_body_3
  SAY @6890
  IF ~~ THEN GOTO ed_mature_7_body_4
END

IF ~~ THEN BEGIN ed_mature_7_body_4
  SAY @6891
  IF ~~ THEN GOTO ed_mature_7_body_5
END

IF ~~ THEN BEGIN ed_mature_7_body_5
  SAY @6892
  IF ~~ THEN GOTO ed_mature_7_body_6
END

IF ~~ THEN BEGIN ed_mature_7_body_6
  SAY @6893
  IF ~~ THEN GOTO ed_mature_7_body_7
END

IF ~~ THEN BEGIN ed_mature_7_body_7
  SAY @6894
  IF ~~ THEN GOTO ed_mature_7_body_8
END

IF ~~ THEN BEGIN ed_mature_7_body_8
  SAY @6895
  IF ~~ THEN GOTO ed_mature_7_body_9
END

IF ~~ THEN BEGIN ed_mature_7_body_9
  SAY @6896
  IF ~~ THEN GOTO ed_mature_7_body_10
END

IF ~~ THEN BEGIN ed_mature_7_body_10
  SAY @6897
  IF ~~ THEN GOTO ed_mature_7_body_11
END

IF ~~ THEN BEGIN ed_mature_7_body_11
  SAY @6898
  IF ~~ THEN GOTO ed_mature_7_body_12
END

IF ~~ THEN BEGIN ed_mature_7_body_12
  SAY @6899
  IF ~~ THEN GOTO ed_mature_7_body_13
END

IF ~~ THEN BEGIN ed_mature_7_body_13
  SAY @6900
  IF ~~ THEN GOTO ed_mature_7_body_14
END

IF ~~ THEN BEGIN ed_mature_7_body_14
  SAY @6901
  IF ~~ THEN GOTO ed_mature_7_body_15
END

IF ~~ THEN BEGIN ed_mature_7_body_15
  SAY @6902
  IF ~~ THEN GOTO ed_mature_7_body_16
END

IF ~~ THEN BEGIN ed_mature_7_body_16
  SAY @6903
  IF ~~ THEN GOTO ed_mature_7_body_17
END

IF ~~ THEN BEGIN ed_mature_7_body_17
  SAY @6904
  IF ~~ THEN GOTO ed_mature_7_body_18
END

IF ~~ THEN BEGIN ed_mature_7_body_18
  SAY @6905
  IF ~~ THEN GOTO ed_mature_7_body_19
END

IF ~~ THEN BEGIN ed_mature_7_body_19
  SAY @6906
  IF ~~ THEN GOTO ed_mature_7_body_20
END

IF ~~ THEN BEGIN ed_mature_7_body_20
  SAY @6907
  IF ~~ THEN REPLY @6908 GOTO ed_mature_7_body_21
END

IF ~~ THEN BEGIN ed_mature_7_body_21
  SAY @6909
  IF ~~ THEN GOTO ed_mature_7_body_22
END

IF ~~ THEN BEGIN ed_mature_7_body_22
  SAY @6910
  IF ~~ THEN GOTO ed_mature_7_body_23
END

IF ~~ THEN BEGIN ed_mature_7_body_23
  SAY @6911
  IF ~~ THEN GOTO ed_mature_7_body_24
END

IF ~~ THEN BEGIN ed_mature_7_body_24
  SAY @6912
  IF ~~ THEN GOTO ed_mature_7_body_25
END

IF ~~ THEN BEGIN ed_mature_7_body_25
  SAY @6913
  IF ~~ THEN GOTO ed_mature_7_body_26
END

IF ~~ THEN BEGIN ed_mature_7_body_26
  SAY @6914
  IF ~~ THEN GOTO ed_mature_7_body_27
END

IF ~~ THEN BEGIN ed_mature_7_body_27
  SAY @6915
  IF ~~ THEN GOTO ed_mature_7_body_28
END

IF ~~ THEN BEGIN ed_mature_7_body_28
  SAY @6916
  IF ~~ THEN GOTO ed_mature_7_body_29
END

IF ~~ THEN BEGIN ed_mature_7_body_29
  SAY @6917
  IF ~~ THEN REPLY @6918 GOTO ed_mature_7_body_30
END

IF ~~ THEN BEGIN ed_mature_7_body_30
  SAY @6919
  IF ~~ THEN GOTO ed_mature_7_body_31
END

IF ~~ THEN BEGIN ed_mature_7_body_31
  SAY @6920
  IF ~~ THEN GOTO ed_mature_7_body_32
END

IF ~~ THEN BEGIN ed_mature_7_body_32
  SAY @6921
  IF ~~ THEN GOTO ed_mature_7_body_33
END

IF ~~ THEN BEGIN ed_mature_7_body_33
  SAY @6922
  IF ~~ THEN GOTO ed_mature_7_body_34
END

IF ~~ THEN BEGIN ed_mature_7_body_34
  SAY @6923
  IF ~~ THEN GOTO ed_mature_7_body_35
END

IF ~~ THEN BEGIN ed_mature_7_body_35
  SAY @6924
  IF ~~ THEN REPLY @6925 GOTO ed_mature_7_body_36
END

IF ~~ THEN BEGIN ed_mature_7_body_36
  SAY @6926
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_mature_7_decline
  SAY @6927
  IF ~~ THEN EXIT
END

END
