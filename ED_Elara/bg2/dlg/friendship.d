// Elara's friendship talks in Shadows of Amn, appended to ED#E2J.
// Compiled after ED#E2.d (which creates ED#E2J) with EVALUATE_BUFFER
// (%ed_bg2_talk_delay% from lib/config.tpa). Text: bg2_friendship.tra.
//
// ED#E2Friend counts talks: even = waiting for the timer, odd = talk ready,
// 20 = all done. The override script (bg2/baf/ED#E2.baf) makes it odd and
// starts the dialogue; every reply of a talk's opening state makes it even
// again and restarts ED#E2TalkTimer.
//
//   Talks 1-5  ED#E2Friend 1,3,5,7,9     any time
//   Talks 6-10 ED#E2Friend 11,13,...,19  only once ED#E2Quest >= 1 (summoned)
//
// Every talk ends in a closing line that depends on the order's hearing
// (ED#E2Quest: 1 summoned, 2 hearing won, 3 hearing lost = fallen). Talks
// 1-5 normally play before the hearing but can come after it (for example
// when a romance ended early), so they close with a paladin line (ED#E2Quest
// not 3) or a fallen line (3). Talks 6-10 close with one line each for 1, 2
// and 3. Every branch is chosen by mutually exclusive triggers.
//
// After the knighting vigil (ED#E2Knight 1, bg2/dlg/romance2.d) talk 2 has a
// knight variant of its reply @1532 and its closing line (@7450, @7451); the
// other squire lines of this file play before the hearing (talk 1) or name
// Squire Melvin.
//
// Talk 1 also holds the romance-start reply (bg2/dlg/romance.d): open to
// every player character, offered only while Elara's romance has not started.
// Other romances, vanilla or modded, do not block it (since v0.3.1). It sets ED#E2RomActive 1 and, like the other replies, raises
// ED#E2Friend and restarts the timer.

APPEND ~ED#E2J~

// --- Talk 1: faith, the fourth Tenet -----------------------------------------
IF ~Global("ED#E2Friend","GLOBAL",1)~ THEN BEGIN ed_f1
  SAY @1500
  IF ~~ THEN REPLY @1501 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f1_a
  IF ~~ THEN REPLY @1502 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f1_b
  IF ~~ THEN REPLY @1503 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f1_c
  // Romance start (text in bg2_romance.tra). With ED#ElaraFlirtEnd 1 (EET:
  // she took the player's hand in BG1, bg1/dlg/talk9.d) the reply remembers
  // it instead (bg1_flirt.tra); on BG2:EE the BG1 global is always 0.
  IF ~Global("ED#E2RomActive","GLOBAL",0) !Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN REPLY @2400 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",1)~ GOTO ed_f1_rom
  IF ~Global("ED#E2RomActive","GLOBAL",0) Global("ED#ElaraFlirtEnd","GLOBAL",1)~ THEN REPLY @5170 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%) SetGlobal("ED#E2RomActive","GLOBAL",1)~ GOTO ed_f1_rom_bg1
END

IF ~~ THEN BEGIN ed_f1_rom_bg1
  SAY @5171
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_fallen
END

IF ~~ THEN BEGIN ed_f1_rom
  SAY @2401
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_fallen
END

IF ~~ THEN BEGIN ed_f1_a
  SAY @1504 = @1505
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_fallen
END

IF ~~ THEN BEGIN ed_f1_b
  SAY @1506
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_fallen
END

IF ~~ THEN BEGIN ed_f1_c
  SAY @1507
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f1_fallen
END

IF ~~ THEN BEGIN ed_f1_paladin
  SAY @1508
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f1_fallen
  SAY @1509
  IF ~~ THEN EXIT
END

// --- Talk 2: life as a squire ------------------------------------------------
IF ~Global("ED#E2Friend","GLOBAL",3)~ THEN BEGIN ed_f2
  SAY @1530
  IF ~~ THEN REPLY @1531 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f2_a
  // After the knighting vigil (ED#E2Knight 1) she is no longer a squire.
  IF ~!Global("ED#E2Knight","GLOBAL",1)~ THEN REPLY @1532 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f2_b
  IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN REPLY @7450 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f2_b
  IF ~~ THEN REPLY @1533 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f2_c
END

IF ~~ THEN BEGIN ed_f2_a
  SAY @1534 = @1535
  IF ~!Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_f2_paladin
  IF ~!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_f2_knight
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f2_fallen
END

IF ~~ THEN BEGIN ed_f2_b
  SAY @1536
  IF ~!Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_f2_paladin
  IF ~!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_f2_knight
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f2_fallen
END

IF ~~ THEN BEGIN ed_f2_c
  SAY @1537
  IF ~!Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_f2_paladin
  IF ~!Global("ED#E2Quest","GLOBAL",3)
Global("ED#E2Knight","GLOBAL",1)~ THEN GOTO ed_f2_knight
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f2_fallen
END

IF ~~ THEN BEGIN ed_f2_paladin
  SAY @1538
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f2_fallen
  SAY @1539
  IF ~~ THEN EXIT
END

// After the vigil: the same closing thought, with the accolade behind her.
IF ~~ THEN BEGIN ed_f2_knight
  SAY @7451
  IF ~~ THEN EXIT
END

// --- Talk 3: Athkatla; the player may decline --------------------------------
IF ~Global("ED#E2Friend","GLOBAL",5)~ THEN BEGIN ed_f3
  SAY @1560
  IF ~~ THEN REPLY @1561 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f3_a
  IF ~~ THEN REPLY @1562 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f3_b
  IF ~~ THEN REPLY @1563 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f3_later
END

IF ~~ THEN BEGIN ed_f3_a
  SAY @1564 = @1566
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f3_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f3_fallen
END

IF ~~ THEN BEGIN ed_f3_b
  SAY @1565 = @1566
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f3_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f3_fallen
END

IF ~~ THEN BEGIN ed_f3_later
  SAY @1567
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f3_paladin
  SAY @1568
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f3_fallen
  SAY @1569
  IF ~~ THEN EXIT
END

// --- Talk 4: her father and Elturel ------------------------------------------
IF ~Global("ED#E2Friend","GLOBAL",7)~ THEN BEGIN ed_f4
  SAY @1590
  IF ~~ THEN REPLY @1591 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f4_a
  IF ~~ THEN REPLY @1592 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f4_b
  IF ~~ THEN REPLY @1593 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f4_c
END

IF ~~ THEN BEGIN ed_f4_a
  SAY @1594
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f4_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f4_fallen
END

IF ~~ THEN BEGIN ed_f4_b
  SAY @1595
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f4_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f4_fallen
END

IF ~~ THEN BEGIN ed_f4_c
  SAY @1596
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f4_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f4_fallen
END

IF ~~ THEN BEGIN ed_f4_paladin
  SAY @1597
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f4_fallen
  SAY @1598
  IF ~~ THEN EXIT
END

// --- Talk 5: the caravan, an echo --------------------------------------------
IF ~Global("ED#E2Friend","GLOBAL",9)~ THEN BEGIN ed_f5
  SAY @1620
  IF ~Global("ED#E2Reunion","GLOBAL",1)~ THEN REPLY @1621 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f5_a
  IF ~!Global("ED#E2Reunion","GLOBAL",1)~ THEN REPLY @1622 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f5_b
  IF ~~ THEN REPLY @1623 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f5_c
END

IF ~~ THEN BEGIN ed_f5_a
  SAY @1624
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f5_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f5_fallen
END

IF ~~ THEN BEGIN ed_f5_b
  SAY @1625 = @1626
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f5_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f5_fallen
END

IF ~~ THEN BEGIN ed_f5_c
  SAY @1627
  IF ~!Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f5_paladin
  IF ~Global("ED#E2Quest","GLOBAL",3)~ THEN GOTO ed_f5_fallen
END

IF ~~ THEN BEGIN ed_f5_paladin
  SAY @1628
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f5_fallen
  SAY @1629
  IF ~~ THEN EXIT
END

// --- Talk 6 (ED#E2Quest >= 1): loyalty ---------------------------------------
IF ~Global("ED#E2Friend","GLOBAL",11)~ THEN BEGIN ed_f6
  SAY @1650
  IF ~~ THEN REPLY @1651 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f6_a
  IF ~~ THEN REPLY @1652 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f6_b
  IF ~~ THEN REPLY @1653 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f6_c
END

IF ~~ THEN BEGIN ed_f6_a
  SAY @1654
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q3
END

IF ~~ THEN BEGIN ed_f6_b
  SAY @1655
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q3
END

IF ~~ THEN BEGIN ed_f6_c
  SAY @1656
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f6_q3
END

IF ~~ THEN BEGIN ed_f6_q1
  SAY @1657
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f6_q2
  SAY @1658
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f6_q3
  SAY @1659
  IF ~~ THEN EXIT
END

// --- Talk 7 (ED#E2Quest >= 1): the blood in your veins -----------------------
IF ~Global("ED#E2Friend","GLOBAL",13)~ THEN BEGIN ed_f7
  SAY @1680
  IF ~~ THEN REPLY @1681 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f7_a
  IF ~~ THEN REPLY @1682 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f7_b
  IF ~~ THEN REPLY @1683 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f7_c
END

IF ~~ THEN BEGIN ed_f7_a
  SAY @1684
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q3
END

IF ~~ THEN BEGIN ed_f7_b
  SAY @1685
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q3
END

IF ~~ THEN BEGIN ed_f7_c
  SAY @1686
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f7_q3
END

IF ~~ THEN BEGIN ed_f7_q1
  SAY @1687
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f7_q2
  SAY @1688
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f7_q3
  SAY @1689
  IF ~~ THEN EXIT
END

// --- Talk 8 (ED#E2Quest >= 1): bread -----------------------------------------
IF ~Global("ED#E2Friend","GLOBAL",15)~ THEN BEGIN ed_f8
  SAY @1710
  IF ~~ THEN REPLY @1711 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f8_a
  IF ~~ THEN REPLY @1712 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f8_b
  IF ~~ THEN REPLY @1713 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f8_c
END

IF ~~ THEN BEGIN ed_f8_a
  SAY @1714
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q3
END

IF ~~ THEN BEGIN ed_f8_b
  SAY @1715
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q3
END

IF ~~ THEN BEGIN ed_f8_c
  SAY @1716
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f8_q3
END

IF ~~ THEN BEGIN ed_f8_q1
  SAY @1717
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f8_q2
  SAY @1718
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f8_q3
  SAY @1719
  IF ~~ THEN EXIT
END

// --- Talk 9 (ED#E2Quest >= 1): prayers for the living ------------------------
IF ~Global("ED#E2Friend","GLOBAL",17)~ THEN BEGIN ed_f9
  SAY @1740
  IF ~~ THEN REPLY @1741 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f9_a
  IF ~~ THEN REPLY @1742 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f9_b
  IF ~~ THEN REPLY @1743 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f9_c
END

IF ~~ THEN BEGIN ed_f9_a
  SAY @1744
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q3
END

IF ~~ THEN BEGIN ed_f9_b
  SAY @1745
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q3
END

IF ~~ THEN BEGIN ed_f9_c
  SAY @1746
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f9_q3
END

IF ~~ THEN BEGIN ed_f9_q1
  SAY @1747
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f9_q2
  SAY @1748
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f9_q3
  SAY @1749
  IF ~~ THEN EXIT
END

// --- Talk 10 (ED#E2Quest >= 1): the family you choose ------------------------
IF ~Global("ED#E2Friend","GLOBAL",19)~ THEN BEGIN ed_f10
  SAY @1770
  IF ~~ THEN REPLY @1771 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f10_a
  IF ~~ THEN REPLY @1772 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f10_b
  IF ~~ THEN REPLY @1773 DO ~IncrementGlobal("ED#E2Friend","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_f10_c
END

IF ~~ THEN BEGIN ed_f10_a
  SAY @1774
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q3
END

IF ~~ THEN BEGIN ed_f10_b
  SAY @1775
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q3
END

IF ~~ THEN BEGIN ed_f10_c
  SAY @1776
  IF ~GlobalLT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q1
  IF ~Global("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q2
  IF ~GlobalGT("ED#E2Quest","GLOBAL",2)~ THEN GOTO ed_f10_q3
END

IF ~~ THEN BEGIN ed_f10_q1
  SAY @1777
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f10_q2
  SAY @1778
  IF ~~ THEN EXIT
END

IF ~~ THEN BEGIN ed_f10_q3
  SAY @1779
  IF ~~ THEN EXIT
END

END
