// Elara's romance in Shadows of Amn, appended to ED#E2J. Compiled after
// friendship.d and quest.d with EVALUATE_BUFFER (%ed_bg2_talk_delay% from
// lib/config.tpa). Text: bg2_romance.tra.
//
// Open to every player character: no gender or race check. It starts with the
// romance reply in friendship talk 1 (bg2/dlg/friendship.d), which sets
// ED#E2RomActive 1. Other romances never block or end it (since v0.3.1).
//
// Globals:
//   ED#E2Rom        talks: even = waiting, odd = ready (1,3,...,35), 36 = done
//   ED#E2RomActive  0 not started, 1 active, 2 ended by the player (talks 1-6),
//                   3 withdrawn under the pre-v0.3.1 rule (restored to 1)
//   ED#E2RomBye     1 = her withdrawal line is ready, 2 = said
//   ED#E2RomWait    1 = talk 14 declined ("Not tonight"); cleared by the
//                   override script once a friendship talk is raised
//
// The override script (bg2/baf/ED#E2.baf) makes ED#E2Rom odd when the talk
// timer expires and starts the talk; every reply of a talk's opening state
// makes it even again and restarts ED#E2TalkTimer.
//
//   Talks 1-6   growing   ED#E2Rom 1-11   any time; each has a reply that ends
//                                         the romance kindly (ED#E2RomActive 2,
//                                         the friendship talks go on)
//   Talks 7-13  flirting  ED#E2Rom 13-25  any time
//   Talks 14-18 bedroll   ED#E2Rom 27-35  only after the hearing
//                                         (ED#E2Quest >= 2); talk 14 is the
//                                         invitation, which starts only after
//                                         a rest and fades to black;
//                                         "Not tonight" brings it back after
//                                         a friendship talk (ED#E2RomWait),
//                                         "stay as we are" ends the romance
//                                         kindly (ED#E2RomActive 2)
//
// Closing lines follow the order's hearing (ED#E2Quest: 0-1 before it, 2 won,
// 3 lost = fallen): talks 1-6 and 14-18 have a paladin line (not 3) and a
// fallen line (3); talks 7-13 one line each for before, won and fallen. Every
// branch is chosen by mutually exclusive triggers. The romance never makes her
// leave the party.

APPEND ~ED#E2J~

// --- Talk 1 (growing): the stew ----------------------------------
IF ~Global("ED#E2Rom","GLOBAL",1)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r1
  SAY @1800
  IF ~~ THEN REPLY @1801 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r1_a
  IF ~~ THEN REPLY @1802 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r1_b
  IF ~~ THEN REPLY @1803 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",2)~ GOTO ed_r1_end  // ends the romance kindly
END

IF ~~ THEN BEGIN ed_r1_a
  SAY @1804
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r1_fallen
END

IF ~~ THEN BEGIN ed_r1_b
  SAY @1805
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r1_fallen
END

IF ~~ THEN BEGIN ed_r1_end
  SAY @1806
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r1_paladin
  SAY @1807
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r1_fallen
  SAY @1808
  IF ~~ THEN EXIT
END

// --- Talk 2 (growing): the scar ----------------------------------
IF ~Global("ED#E2Rom","GLOBAL",3)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r2
  SAY @1830
  IF ~~ THEN REPLY @1831 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r2_a
  IF ~~ THEN REPLY @1832 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r2_b
  IF ~~ THEN REPLY @1833 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",2)~ GOTO ed_r2_end  // ends the romance kindly
END

IF ~~ THEN BEGIN ed_r2_a
  SAY @1834
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r2_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r2_fallen
END

IF ~~ THEN BEGIN ed_r2_b
  SAY @1835
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r2_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r2_fallen
END

IF ~~ THEN BEGIN ed_r2_end
  SAY @1836
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r2_paladin
  SAY @1837
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r2_fallen
  SAY @1838
  IF ~~ THEN EXIT
END

// --- Talk 3 (growing): the night watch ---------------------------
IF ~Global("ED#E2Rom","GLOBAL",5)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r3
  SAY @1860
  IF ~~ THEN REPLY @1861 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r3_a
  IF ~~ THEN REPLY @1862 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r3_b
  IF ~~ THEN REPLY @1863 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",2)~ GOTO ed_r3_end  // ends the romance kindly
END

IF ~~ THEN BEGIN ed_r3_a
  SAY @1864
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r3_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r3_fallen
END

IF ~~ THEN BEGIN ed_r3_b
  SAY @1865
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r3_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r3_fallen
END

IF ~~ THEN BEGIN ed_r3_end
  SAY @1866
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r3_paladin
  SAY @1867
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r3_fallen
  SAY @1868
  IF ~~ THEN EXIT
END

// --- Talk 4 (growing): more than a squire ought ------------------
IF ~Global("ED#E2Rom","GLOBAL",7)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r4
  SAY @1890
  IF ~~ THEN REPLY @1891 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r4_a
  IF ~~ THEN REPLY @1892 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r4_b
  IF ~~ THEN REPLY @1893 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",2)~ GOTO ed_r4_end  // ends the romance kindly
END

IF ~~ THEN BEGIN ed_r4_a
  SAY @1894
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r4_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r4_fallen
END

IF ~~ THEN BEGIN ed_r4_b
  SAY @1895
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r4_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r4_fallen
END

IF ~~ THEN BEGIN ed_r4_end
  SAY @1896
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r4_paladin
  SAY @1897
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r4_fallen
  SAY @1898
  IF ~~ THEN EXIT
END

// --- Talk 5 (growing): her father's charm ------------------------
IF ~Global("ED#E2Rom","GLOBAL",9)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r5
  SAY @1920
  IF ~~ THEN REPLY @1921 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r5_a
  IF ~~ THEN REPLY @1922 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r5_b
  IF ~~ THEN REPLY @1923 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",2)~ GOTO ed_r5_end  // ends the romance kindly
END

IF ~~ THEN BEGIN ed_r5_a
  SAY @1924
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r5_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r5_fallen
END

IF ~~ THEN BEGIN ed_r5_b
  SAY @1925
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r5_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r5_fallen
END

IF ~~ THEN BEGIN ed_r5_end
  SAY @1926
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r5_paladin
  SAY @1927
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r5_fallen
  SAY @1928
  IF ~~ THEN EXIT
END

// --- Talk 6 (growing): what are we? ------------------------------
IF ~Global("ED#E2Rom","GLOBAL",11)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r6
  SAY @1950
  IF ~~ THEN REPLY @1951 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r6_a
  IF ~~ THEN REPLY @1952 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r6_b
  IF ~~ THEN REPLY @1953 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",2)~ GOTO ed_r6_end  // ends the romance kindly
END

IF ~~ THEN BEGIN ed_r6_a
  SAY @1954
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r6_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r6_fallen
END

IF ~~ THEN BEGIN ed_r6_b
  SAY @1955
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r6_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r6_fallen
END

IF ~~ THEN BEGIN ed_r6_end
  SAY @1956
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r6_paladin
  SAY @1957
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r6_fallen
  SAY @1958
  IF ~~ THEN EXIT
END

// --- Talk 7 (flirting): sparring ---------------------------------
IF ~Global("ED#E2Rom","GLOBAL",13)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r7
  SAY @1980
  IF ~~ THEN REPLY @1981 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r7_a
  IF ~~ THEN REPLY @1982 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r7_b
  IF ~~ THEN REPLY @1983 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r7_c
END

IF ~~ THEN BEGIN ed_r7_a
  SAY @1984
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q3
END

IF ~~ THEN BEGIN ed_r7_b
  SAY @1985
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q3
END

IF ~~ THEN BEGIN ed_r7_c
  SAY @1986
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r7_q3
END

IF ~~ THEN BEGIN ed_r7_q1
  SAY @1987
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r7_q2
  SAY @1988
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r7_q3
  SAY @1989
  IF ~~ THEN EXIT
END

// --- Talk 8 (flirting): the serving maid -------------------------
IF ~Global("ED#E2Rom","GLOBAL",15)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r8
  SAY @2010
  IF ~~ THEN REPLY @2011 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r8_a
  IF ~~ THEN REPLY @2012 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r8_b
  IF ~~ THEN REPLY @2013 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r8_c
END

IF ~~ THEN BEGIN ed_r8_a
  SAY @2014
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q3
END

IF ~~ THEN BEGIN ed_r8_b
  SAY @2015
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q3
END

IF ~~ THEN BEGIN ed_r8_c
  SAY @2016
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r8_q3
END

IF ~~ THEN BEGIN ed_r8_q1
  SAY @2017
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r8_q2
  SAY @2018
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r8_q3
  SAY @2019
  IF ~~ THEN EXIT
END

// --- Talk 9 (flirting): the order's eyes -------------------------
IF ~Global("ED#E2Rom","GLOBAL",17)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r9
  SAY @2040
  IF ~~ THEN REPLY @2041 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r9_a
  IF ~~ THEN REPLY @2042 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r9_b
  IF ~~ THEN REPLY @2043 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r9_c
END

IF ~~ THEN BEGIN ed_r9_a
  SAY @2044
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q3
END

IF ~~ THEN BEGIN ed_r9_b
  SAY @2045
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q3
END

IF ~~ THEN BEGIN ed_r9_c
  SAY @2046
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r9_q3
END

IF ~~ THEN BEGIN ed_r9_q1
  SAY @2047
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r9_q2
  SAY @2048
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r9_q3
  SAY @2049
  IF ~~ THEN EXIT
END

// --- Talk 10 (flirting): the reel --------------------------------
IF ~Global("ED#E2Rom","GLOBAL",19)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r10
  SAY @2070
  IF ~~ THEN REPLY @2071 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r10_a
  IF ~~ THEN REPLY @2072 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r10_b
  IF ~~ THEN REPLY @2073 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r10_c
END

IF ~~ THEN BEGIN ed_r10_a
  SAY @2074
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q3
END

IF ~~ THEN BEGIN ed_r10_b
  SAY @2075
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q3
END

IF ~~ THEN BEGIN ed_r10_c
  SAY @2076
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r10_q3
END

IF ~~ THEN BEGIN ed_r10_q1
  SAY @2077
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r10_q2
  SAY @2078
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r10_q3
  SAY @2079
  IF ~~ THEN EXIT
END

// --- Talk 11 (flirting): the kiss --------------------------------
IF ~Global("ED#E2Rom","GLOBAL",21)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r11
  SAY @2100
  IF ~~ THEN REPLY @2101 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r11_a
  IF ~~ THEN REPLY @2102 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r11_b
  IF ~~ THEN REPLY @2103 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r11_c
END

IF ~~ THEN BEGIN ed_r11_a
  SAY @2104
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q3
END

IF ~~ THEN BEGIN ed_r11_b
  SAY @2105
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q3
END

IF ~~ THEN BEGIN ed_r11_c
  SAY @2106
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r11_q3
END

IF ~~ THEN BEGIN ed_r11_q1
  SAY @2107
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r11_q2
  SAY @2108
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r11_q3
  SAY @2109
  IF ~~ THEN EXIT
END

// --- Talk 12 (flirting): love or heresy --------------------------
IF ~Global("ED#E2Rom","GLOBAL",23)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r12
  SAY @2130
  IF ~~ THEN REPLY @2131 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r12_a
  IF ~~ THEN REPLY @2132 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r12_b
  IF ~~ THEN REPLY @2133 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r12_c
END

IF ~~ THEN BEGIN ed_r12_a
  SAY @2134
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q3
END

IF ~~ THEN BEGIN ed_r12_b
  SAY @2135
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q3
END

IF ~~ THEN BEGIN ed_r12_c
  SAY @2136
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r12_q3
END

IF ~~ THEN BEGIN ed_r12_q1
  SAY @2137
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r12_q2
  SAY @2138
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r12_q3
  SAY @2139
  IF ~~ THEN EXIT
END

// --- Talk 13 (flirting): the choice ------------------------------
IF ~Global("ED#E2Rom","GLOBAL",25)
Global("ED#E2RomActive","GLOBAL",1)~ THEN BEGIN ed_r13
  SAY @2160
  IF ~~ THEN REPLY @2161 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r13_a
  IF ~~ THEN REPLY @2162 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r13_b
  IF ~~ THEN REPLY @2163 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r13_c
END

IF ~~ THEN BEGIN ed_r13_a
  SAY @2164
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q3
END

IF ~~ THEN BEGIN ed_r13_b
  SAY @2165
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q3
END

IF ~~ THEN BEGIN ed_r13_c
  SAY @2166
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_r13_q3
END

IF ~~ THEN BEGIN ed_r13_q1
  SAY @2167
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r13_q2
  SAY @2168
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r13_q3
  SAY @2169
  IF ~~ THEN EXIT
END

// --- Talk 14 (her bedroll, ED#E2Quest >= 2): the invitation ------
// Only after a rest: bg2/baf/ED#E2.baf starts it on PartyRested() and sets
// ED#E2RomNight 1; every way out of the talk sets it back to 0.
IF ~Global("ED#E2Rom","GLOBAL",27)
Global("ED#E2RomActive","GLOBAL",1)
GlobalGT("ED#E2Quest","GLOBAL",1)
Global("ED#E2RomNight","GLOBAL",1)~ THEN BEGIN ed_r14
  SAY @2190
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r14_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r14_fallen
END

IF ~~ THEN BEGIN ed_r14_paladin
  SAY @2191
  IF ~~ THEN REPLY @2193 GOTO ed_r14_night
  IF ~~ THEN REPLY @2194 GOTO ed_r14_sure
  // Not tonight: back to waiting; the invitation returns only after a
  // friendship talk has come in between (ED#E2RomWait, bg2/baf/ED#E2.baf).
  IF ~~ THEN REPLY @2195 DO ~SetGlobal("ED#E2Rom","GLOBAL",26) SetGlobal("ED#E2RomWait","GLOBAL",1) SetGlobal("ED#E2RomNight","GLOBAL",0) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r14_later
  // Stay as we are: ends the romance kindly; the friendship talks go on.
  IF ~~ THEN REPLY @2199 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("ED#E2RomNight","GLOBAL",0)~ GOTO ed_r14_stay
END

IF ~~ THEN BEGIN ed_r14_fallen
  SAY @2192
  IF ~~ THEN REPLY @2193 GOTO ed_r14_night
  IF ~~ THEN REPLY @2194 GOTO ed_r14_sure
  // Not tonight: back to waiting; the invitation returns only after a
  // friendship talk has come in between (ED#E2RomWait, bg2/baf/ED#E2.baf).
  IF ~~ THEN REPLY @2195 DO ~SetGlobal("ED#E2Rom","GLOBAL",26) SetGlobal("ED#E2RomWait","GLOBAL",1) SetGlobal("ED#E2RomNight","GLOBAL",0) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r14_later
  // Stay as we are: ends the romance kindly; the friendship talks go on.
  IF ~~ THEN REPLY @2199 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",2) SetGlobal("ED#E2RomNight","GLOBAL",0)~ GOTO ed_r14_stay
END

IF ~~ THEN BEGIN ed_r14_sure
  SAY @2197
  IF ~~ THEN GOTO ed_r14_night
END

// The scene is implied only: a fade to black and back.
IF ~~ THEN BEGIN ed_r14_night
  SAY @2196
  IF ~~ THEN DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) SetGlobal("ED#E2RomNight","GLOBAL",0) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)
SetInterrupt(FALSE)
FadeToColor([20.0],0)
Wait(3)
FadeFromColor([20.0],0)
SetInterrupt(TRUE)~ EXIT
END

IF ~~ THEN BEGIN ed_r14_later
  SAY @2198
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r14_stay
  SAY @2200
  IF ~~ THEN EXIT
END

// --- Talk 15 (her bedroll, ED#E2Quest >= 2): afterwards ----------
IF ~Global("ED#E2Rom","GLOBAL",29)
Global("ED#E2RomActive","GLOBAL",1)
GlobalGT("ED#E2Quest","GLOBAL",1)~ THEN BEGIN ed_r15
  SAY @2220
  IF ~~ THEN REPLY @2221 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r15_a
  IF ~~ THEN REPLY @2222 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r15_b
  IF ~~ THEN REPLY @2223 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r15_c
END

IF ~~ THEN BEGIN ed_r15_a
  SAY @2224
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r15_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r15_fallen
END

IF ~~ THEN BEGIN ed_r15_b
  SAY @2225
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r15_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r15_fallen
END

IF ~~ THEN BEGIN ed_r15_c
  SAY @2226
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r15_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r15_fallen
END

IF ~~ THEN BEGIN ed_r15_paladin
  SAY @2227
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r15_fallen
  SAY @2228
  IF ~~ THEN EXIT
END

// --- Talk 16 (her bedroll, ED#E2Quest >= 2): love with its boots on ---
IF ~Global("ED#E2Rom","GLOBAL",31)
Global("ED#E2RomActive","GLOBAL",1)
GlobalGT("ED#E2Quest","GLOBAL",1)~ THEN BEGIN ed_r16
  SAY @2250
  IF ~~ THEN REPLY @2251 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r16_a
  IF ~~ THEN REPLY @2252 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r16_b
  IF ~~ THEN REPLY @2253 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r16_c
END

IF ~~ THEN BEGIN ed_r16_a
  SAY @2254
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r16_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r16_fallen
END

IF ~~ THEN BEGIN ed_r16_b
  SAY @2255
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r16_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r16_fallen
END

IF ~~ THEN BEGIN ed_r16_c
  SAY @2256
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r16_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r16_fallen
END

IF ~~ THEN BEGIN ed_r16_paladin
  SAY @2257
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r16_fallen
  SAY @2258
  IF ~~ THEN EXIT
END

// --- Talk 17 (her bedroll, ED#E2Quest >= 2): the future ----------
IF ~Global("ED#E2Rom","GLOBAL",33)
Global("ED#E2RomActive","GLOBAL",1)
GlobalGT("ED#E2Quest","GLOBAL",1)~ THEN BEGIN ed_r17
  SAY @2280
  IF ~~ THEN REPLY @2281 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r17_a
  IF ~~ THEN REPLY @2282 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r17_b
  IF ~~ THEN REPLY @2283 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r17_c
END

IF ~~ THEN BEGIN ed_r17_a
  SAY @2284
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r17_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r17_fallen
END

IF ~~ THEN BEGIN ed_r17_b
  SAY @2285
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r17_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r17_fallen
END

IF ~~ THEN BEGIN ed_r17_c
  SAY @2286
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r17_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r17_fallen
END

IF ~~ THEN BEGIN ed_r17_paladin
  SAY @2287
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r17_fallen
  SAY @2288
  IF ~~ THEN EXIT
END

// --- Talk 18 (her bedroll, ED#E2Quest >= 2): her vow -------------
IF ~Global("ED#E2Rom","GLOBAL",35)
Global("ED#E2RomActive","GLOBAL",1)
GlobalGT("ED#E2Quest","GLOBAL",1)~ THEN BEGIN ed_r18
  SAY @2310
  IF ~~ THEN REPLY @2311 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r18_a
  IF ~~ THEN REPLY @2312 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r18_b
  IF ~~ THEN REPLY @2313 DO ~IncrementGlobal("ED#E2Rom","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_r18_c
END

IF ~~ THEN BEGIN ed_r18_a
  SAY @2314
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r18_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r18_fallen
END

IF ~~ THEN BEGIN ed_r18_b
  SAY @2315
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r18_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r18_fallen
END

IF ~~ THEN BEGIN ed_r18_c
  SAY @2316
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r18_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_r18_fallen
END

IF ~~ THEN BEGIN ed_r18_paladin
  SAY @2317
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_r18_fallen
  SAY @2318
  IF ~~ THEN EXIT
END

// --- Withdrawal (bg2/baf/ED#E2.baf sets ED#E2RomBye 1): one gentle line ----
IF ~Global("ED#E2RomBye","GLOBAL",1)~ THEN BEGIN ed_rom_bye
  SAY @2410
  IF ~~ THEN DO ~SetGlobal("ED#E2RomBye","GLOBAL",2)~ EXIT
END


END // APPEND ED#E2J
