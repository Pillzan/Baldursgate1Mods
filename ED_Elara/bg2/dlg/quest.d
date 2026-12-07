// The order's hearing in Shadows of Amn: the page's summons, the hearing
// before Prelate Wessalen, and the aftermath talks. Compiled after ED#E2.d
// and friendship.d (ED#E2J must exist) with EVALUATE_BUFFER
// (%ed_bg2_talk_delay% and %ed_bg2_quest_delay% from lib/config.tpa).
// Text: bg2_quest.tra.
//
// -----------------------------------------------------------------------------
// Decision (Task 5, step 1 spike): how a paladin falls, and the knight global
// -----------------------------------------------------------------------------
// Fall: the engine action RemovePaladinHood() (ACTION.IDS 281), run on Elara
// with ActionOverride("%ed_dv%",RemovePaladinHood()). It is what vanilla BG2:EE
// uses for the player's own fall: AR2901-AR2905.BCS (Watcher's Keep, the
// greed test) run ActionOverride(Player1,RemovePaladinHood()), and the
// paladin stronghold reverses it with ActionOverride(Player1,
// RegainPaladinHood()) (DEMSON.DLG, GARREN.DLG). The action sets the CRE
// "fallen paladin" flag, bit 0x200 of the flags dword at 0x10; the engine then
// treats her as a Fallen Paladin (record screen class, no paladin abilities
// or priest spells). Verify: the trigger FallenPaladin("%ed_dv%") (TRIGGER.IDS
// 0x40C0) is true, and her CRE in the save has flags & 0x200 set (checked
// after save/reload; tools/tests/cre.py PATH flags=... on the extracted CRE).
// FALLEN.2DA only lists kits (BLACKGUARD) and plays no part.
//
// Knight of the Radiant Heart: Global("PaladinOrder","GLOBAL",1). Set by
// HPRELATE.DLG states 17/18 when the player paladin accepts the order's
// stronghold; 2 = declined, 3 = disgraced (HPRELATE states 22/23). AR0903.BCS
// and HPRELATE use 1 as "member of the order".
// -----------------------------------------------------------------------------
//
// Globals:
//   ED#E2Quest   0 none, 1 summoned, 2 hearing won, 3 hearing lost (fallen)
//   ED#E2Score   the hearing's score (see below); win at 3 or more
//   ED#E2After   aftermath talks: even = waiting, odd = ready (1,3,5), 6 = done
//   ED#E2Hearing 1 once ED#ACCU has been created in AR0903 (bg2/baf/ED#E2.baf)
//   ED#E2AccuDead 1 = Ser Aldric died before the hearing: the quest ends as a
//                win (ED#E2Quest 2, no aftermath talks); 2 = her line played
//   ED#E2PrelateDead the same if Prelate Wessalen dies before the hearing;
//                3 = he died before the summons (no journal entry); 2 = said
//   PaladinOrder vanilla, read only: 1 = the player is a knight of the order
//
// Score rule (spec "The order's hearing"), set when the hearing opens:
//   Reputation 14+ (ReputationGT(Player1,13)) +2, 10-13 (ReputationGT 9) +1,
//   below 10: 0; plus 1 if Keldorn is in the party and can speak (InParty
//   and IsValidForPartyDialogue, as for his lines) or the player is a knight
//   of the order (PaladinOrder 1), not both. Then three reply points: each
//   calm reply +1, each threatening or arrogant reply -2, neutral 0. The
//   Prelate's judgment: GlobalGT("ED#E2Score","GLOBAL",2) wins (ED#E2Quest 2);
//   otherwise she falls (ED#E2Quest 3). The romance (ED#E2RomActive 1) only
//   changes lines. Elara stays in the party either way; Ser Aldric walks out
//   of the hall (bg2/baf/accu.baf), he is never killed.
//
// The page (ED#MSGR) and Ser Aldric (ED#ACCU) start their own dialogues from
// their scripts (bg2/baf/msgr.baf, bg2/baf/accu.baf) only while Elara can
// talk, so the chains below can always reach ED#E2J. Keldorn's lines play only
// when he is in the party and can talk.

// =============================================================================
// The summons: Page Tomas finds the party in Athkatla.
// =============================================================================
BEGIN ~ED#MSGR~

CHAIN IF ~Global("ED#E2Quest","GLOBAL",0)
InParty("%ed_dv%")
IsValidForPartyDialogue("%ed_dv%")~ THEN ~ED#MSGR~ ed_m1
  @1300
  == ~ED#E2J~ @1301
  == ~ED#MSGR~ @1302
  == ~ED#E2J~ @1303
  == ~ED#MSGR~ @1304
  == ~ED#E2J~ @1305
END
  IF ~~ THEN REPLY @1306 EXTERN ~ED#MSGR~ ed_m_go
  IF ~~ THEN REPLY @1307 EXTERN ~ED#MSGR~ ed_m_why
  IF ~~ THEN REPLY @1308 EXTERN ~ED#MSGR~ ed_m_go

APPEND ~ED#MSGR~

// Summons delivered: restart the talk timer so friendship talk 6 (which waits
// for ED#E2Quest >= 1) does not follow at once.
IF ~~ THEN BEGIN ed_m_go
  SAY @1309
  IF ~~ THEN DO ~SetGlobal("ED#E2Quest","GLOBAL",1)
RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @1312 EXIT
END

IF ~~ THEN BEGIN ed_m_why
  SAY @1310
  IF ~~ THEN DO ~SetGlobal("ED#E2Quest","GLOBAL",1)
RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ UNSOLVED_JOURNAL @1312 EXIT
END

// Clicked while Elara is not there to hear it.
IF ~Global("ED#E2Quest","GLOBAL",0)
OR(2)
  !InParty("%ed_dv%")
  !IsValidForPartyDialogue("%ed_dv%")~ THEN BEGIN ed_m_wait
  SAY @1317
  IF ~~ THEN EXIT
END

// Clicked on his way out.
IF ~GlobalGT("ED#E2Quest","GLOBAL",0)~ THEN BEGIN ed_m_done
  SAY @1311
  IF ~~ THEN EXIT
END

END // APPEND ED#MSGR

// =============================================================================
// The hearing: Ser Aldric Vane, Prelate Wessalen (HPRELATE, states appended
// only), Elara (ED#E2J) and Keldorn (KELDORJ).
// =============================================================================
BEGIN ~ED#ACCU~

// Opening: the score starts from Reputation and the witness. The nine
// transitions (three per Reputation band: Keldorn can speak; else a knight of
// the order; else no witness) are mutually exclusive. Keldorn counts only with
// the same trigger as his lines below (InParty and IsValidForPartyDialogue).
IF ~Global("ED#E2Quest","GLOBAL",1)
InParty("%ed_dv%")
IsValidForPartyDialogue("%ed_dv%")
!Dead("hprelate")~ THEN BEGIN ed_h_open
  SAY @1320
  IF ~ReputationGT(Player1,13)
InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",3)~ EXTERN ~HPRELATE~ ed_h_charge
  IF ~ReputationGT(Player1,13)
Global("PaladinOrder","GLOBAL",1)
OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",3)~ EXTERN ~HPRELATE~ ed_h_charge
  IF ~ReputationGT(Player1,13)
!Global("PaladinOrder","GLOBAL",1)
OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",2)~ EXTERN ~HPRELATE~ ed_h_charge
  IF ~ReputationGT(Player1,9)
!ReputationGT(Player1,13)
InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",2)~ EXTERN ~HPRELATE~ ed_h_charge
  IF ~ReputationGT(Player1,9)
!ReputationGT(Player1,13)
Global("PaladinOrder","GLOBAL",1)
OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",2)~ EXTERN ~HPRELATE~ ed_h_charge
  IF ~ReputationGT(Player1,9)
!ReputationGT(Player1,13)
!Global("PaladinOrder","GLOBAL",1)
OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",1)~ EXTERN ~HPRELATE~ ed_h_charge
  IF ~!ReputationGT(Player1,9)
InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",1)~ EXTERN ~HPRELATE~ ed_h_charge
  IF ~!ReputationGT(Player1,9)
Global("PaladinOrder","GLOBAL",1)
OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",1)~ EXTERN ~HPRELATE~ ed_h_charge
  IF ~!ReputationGT(Player1,9)
!Global("PaladinOrder","GLOBAL",1)
OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN DO ~SetGlobal("ED#E2Score","GLOBAL",0)~ EXTERN ~HPRELATE~ ed_h_charge
END

// Clicked before the hearing can start.
IF ~Global("ED#E2Quest","GLOBAL",1)
OR(3)
  !InParty("%ed_dv%")
  !IsValidForPartyDialogue("%ed_dv%")
  Dead("hprelate")~ THEN BEGIN ed_h_wait
  SAY @1318
  IF ~~ THEN EXIT
END

// Clicked on his way out.
IF ~GlobalGT("ED#E2Quest","GLOBAL",1)~ THEN BEGIN ed_h_done
  SAY @1319
  IF ~~ THEN EXIT
END

// --- The charge; reply point 1 ---------------------------------------------
CHAIN ~HPRELATE~ ed_h_charge
  @1321
  == ~ED#ACCU~ IF ~!Global("ED#E2RomActive","GLOBAL",1)~ THEN @1322
  == ~ED#ACCU~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @1323
  == ~HPRELATE~ @1324
  == ~ED#E2J~ @1325
  == ~ED#E2J~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @1326
  == ~HPRELATE~ @1327
END
  IF ~~ THEN REPLY @1328 DO ~IncrementGlobal("ED#E2Score","GLOBAL",1)~ EXTERN ~ED#ACCU~ ed_h_retort      // calm
  IF ~~ THEN REPLY @1329 DO ~IncrementGlobal("ED#E2Score","GLOBAL",-2)~ EXTERN ~ED#ACCU~ ed_h_threat1  // threatening
  IF ~~ THEN REPLY @1330 EXTERN ~ED#ACCU~ ed_h_retort                                                 // neutral
  IF ~Global("PaladinOrder","GLOBAL",1)~ THEN REPLY @1331 DO ~IncrementGlobal("ED#E2Score","GLOBAL",1)~ EXTERN ~HPRELATE~ ed_h_knight // calm (knight)

APPEND ~ED#ACCU~

IF ~~ THEN BEGIN ed_h_retort
  SAY @1332
  IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN EXTERN ~KELDORJ~ ed_h_keldorn
  IF ~OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN EXTERN ~ED#E2J~ ed_h_answer
END

IF ~~ THEN BEGIN ed_h_threat1
  SAY @1333
  IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN EXTERN ~KELDORJ~ ed_h_keldorn
  IF ~OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN EXTERN ~ED#E2J~ ed_h_answer
END

IF ~~ THEN BEGIN ed_h_knight2
  SAY @1336
  IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN EXTERN ~KELDORJ~ ed_h_keldorn
  IF ~OR(2)
  !InParty("Keldorn")
  !IsValidForPartyDialogue("Keldorn")~ THEN EXTERN ~ED#E2J~ ed_h_answer
END

IF ~~ THEN BEGIN ed_h_scoff
  SAY @1347
  IF ~~ THEN GOTO ed_h_tenet
END

END // APPEND ED#ACCU

APPEND ~HPRELATE~

// The player is a knight of the order (PaladinOrder 1).
IF ~~ THEN BEGIN ed_h_knight
  SAY @1335
  IF ~~ THEN EXTERN ~ED#ACCU~ ed_h_knight2
END

END // APPEND HPRELATE

// Keldorn speaks for the player.
CHAIN ~KELDORJ~ ed_h_keldorn
  @1337
  == ~ED#ACCU~ @1338
EXTERN ~ED#E2J~ ed_h_answer

// --- Elara's answer; reply point 2 -------------------------------------------
CHAIN ~ED#E2J~ ed_h_answer
  @1339
  == ~HPRELATE~ IF ~ReputationGT(Player1,13)~ THEN @1340
  == ~HPRELATE~ IF ~ReputationGT(Player1,9)
!ReputationGT(Player1,13)~ THEN @1341
  == ~HPRELATE~ IF ~!ReputationGT(Player1,9)~ THEN @1342
  == ~HPRELATE~ @1343
END
  IF ~~ THEN REPLY @1344 DO ~IncrementGlobal("ED#E2Score","GLOBAL",1)~ EXTERN ~ED#ACCU~ ed_h_tenet   // calm
  IF ~~ THEN REPLY @1345 DO ~IncrementGlobal("ED#E2Score","GLOBAL",-2)~ EXTERN ~ED#ACCU~ ed_h_scoff // arrogant
  IF ~~ THEN REPLY @1346 EXTERN ~ED#ACCU~ ed_h_tenet                                               // neutral

// --- The fourth Tenet; reply point 3 -----------------------------------------
CHAIN ~ED#ACCU~ ed_h_tenet
  @1349
  == ~HPRELATE~ @1350
  == ~ED#E2J~ @1351
  == ~ED#E2J~ IF ~Global("ED#E2RomActive","GLOBAL",1)~ THEN @1352
  == ~HPRELATE~ @1353
END
  IF ~~ THEN REPLY @1354 DO ~IncrementGlobal("ED#E2Score","GLOBAL",1)~ EXTERN ~HPRELATE~ ed_h_judge   // calm
  IF ~~ THEN REPLY @1355 DO ~IncrementGlobal("ED#E2Score","GLOBAL",-2)~ EXTERN ~HPRELATE~ ed_h_judge  // threatening
  IF ~~ THEN REPLY @1356 EXTERN ~HPRELATE~ ed_h_judge                                               // neutral

// --- Judgment ----------------------------------------------------------------
APPEND ~HPRELATE~

IF ~~ THEN BEGIN ed_h_judge
  SAY @1357
  IF ~GlobalGT("ED#E2Score","GLOBAL",2)~ THEN GOTO ed_h_won
  IF ~!GlobalGT("ED#E2Score","GLOBAL",2)~ THEN GOTO ed_h_lost
END

END // APPEND HPRELATE

// Won: she stays a paladin. The first aftermath talk follows after
// %ed_bg2_quest_delay% seconds.
CHAIN ~HPRELATE~ ed_h_won
  @1358
  = @1359
  == ~ED#ACCU~ @1360
  == ~ED#E2J~ @1361
  == ~KELDORJ~ IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN @1362
END
  IF ~~ THEN DO ~SetGlobal("ED#E2Quest","GLOBAL",2)
RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_quest_delay%)~ SOLVED_JOURNAL @1313 EXIT

// Lost: cast out, and she falls (see the decision at the top of this file).
// She stays in the party.
CHAIN ~HPRELATE~ ed_h_lost
  @1363
  = @1364
  == ~ED#E2J~ @1365
  == ~ED#ACCU~ @1366
  == ~KELDORJ~ IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN @1367
  == ~ED#E2J~ @1368
END
  IF ~~ THEN DO ~SetGlobal("ED#E2Quest","GLOBAL",3)
ActionOverride("%ed_dv%",RemovePaladinHood())
RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_quest_delay%)~ SOLVED_JOURNAL @1314 EXIT

// =============================================================================
// Aftermath: three talks in ED#E2J on ED#E2After 1, 3 and 5, one set for each
// outcome (ED#E2Quest 2 or 3). The override script makes ED#E2After odd when
// the talk timer expires and starts the talk; every reply of an opening state
// makes it even again and restarts the timer. Each talk ends in a closing
// line from Elara and, if he is in the party, one from Keldorn.
// =============================================================================
APPEND ~ED#E2J~

// --- Won, talk 1: outside the hall -------------------------------------------
IF ~Global("ED#E2After","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",2)~ THEN BEGIN ed_aw1
  SAY @1380
  IF ~~ THEN REPLY @1381 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_aw1_a
  IF ~~ THEN REPLY @1382 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_aw1_b
  IF ~~ THEN REPLY @1383 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_aw1_c
END

IF ~~ THEN BEGIN ed_aw1_a
  SAY @1384
  IF ~~ THEN GOTO ed_aw1_end
END

IF ~~ THEN BEGIN ed_aw1_b
  SAY @1385
  IF ~~ THEN GOTO ed_aw1_end
END

IF ~~ THEN BEGIN ed_aw1_c
  SAY @1386
  IF ~~ THEN GOTO ed_aw1_end
END

// --- Won, talk 2: the vows renewed -------------------------------------------
IF ~Global("ED#E2After","GLOBAL",3)
Global("ED#E2Quest","GLOBAL",2)~ THEN BEGIN ed_aw2
  SAY @1390
  IF ~~ THEN REPLY @1391 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_aw2_a
  IF ~~ THEN REPLY @1392 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_aw2_b
END

IF ~~ THEN BEGIN ed_aw2_a
  SAY @1393
  IF ~~ THEN GOTO ed_aw2_end
END

IF ~~ THEN BEGIN ed_aw2_b
  SAY @1394
  IF ~~ THEN GOTO ed_aw2_end
END

// --- Won, talk 3: Ser Aldric's watchers --------------------------------------
IF ~Global("ED#E2After","GLOBAL",5)
Global("ED#E2Quest","GLOBAL",2)~ THEN BEGIN ed_aw3
  SAY @1400
  IF ~~ THEN REPLY @1401 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_aw3_a
  IF ~~ THEN REPLY @1402 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_aw3_b
END

IF ~~ THEN BEGIN ed_aw3_a
  SAY @1403
  IF ~~ THEN GOTO ed_aw3_end
END

IF ~~ THEN BEGIN ed_aw3_b
  SAY @1404
  IF ~~ THEN GOTO ed_aw3_end
END

// --- Lost, talk 1: the tabard ------------------------------------------------
IF ~Global("ED#E2After","GLOBAL",1)
Global("ED#E2Quest","GLOBAL",3)~ THEN BEGIN ed_al1
  SAY @1410
  IF ~~ THEN REPLY @1411 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_al1_a
  IF ~~ THEN REPLY @1412 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_al1_b
  IF ~~ THEN REPLY @1413 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_al1_c
END

IF ~~ THEN BEGIN ed_al1_a
  SAY @1414
  IF ~~ THEN GOTO ed_al1_end
END

IF ~~ THEN BEGIN ed_al1_b
  SAY @1415
  IF ~~ THEN GOTO ed_al1_end
END

IF ~~ THEN BEGIN ed_al1_c
  SAY @1416
  IF ~~ THEN GOTO ed_al1_end
END

// --- Lost, talk 2: prayers without an answer ---------------------------------
IF ~Global("ED#E2After","GLOBAL",3)
Global("ED#E2Quest","GLOBAL",3)~ THEN BEGIN ed_al2
  SAY @1420
  IF ~~ THEN REPLY @1421 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_al2_a
  IF ~~ THEN REPLY @1422 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_al2_b
END

IF ~~ THEN BEGIN ed_al2_a
  SAY @1423
  IF ~~ THEN GOTO ed_al2_end
END

IF ~~ THEN BEGIN ed_al2_b
  SAY @1424
  IF ~~ THEN GOTO ed_al2_end
END

// --- Lost, talk 3: her own oath ----------------------------------------------
IF ~Global("ED#E2After","GLOBAL",5)
Global("ED#E2Quest","GLOBAL",3)~ THEN BEGIN ed_al3
  SAY @1430
  IF ~~ THEN REPLY @1431 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_al3_a
  IF ~~ THEN REPLY @1432 DO ~IncrementGlobal("ED#E2After","GLOBAL",1) RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL",%ed_bg2_talk_delay%)~ GOTO ed_al3_b
END

IF ~~ THEN BEGIN ed_al3_a
  SAY @1433
  IF ~~ THEN GOTO ed_al3_end
END

IF ~~ THEN BEGIN ed_al3_b
  SAY @1434
  IF ~~ THEN GOTO ed_al3_end
END

// --- Ser Aldric died before the hearing (bg2/baf/ED#E2.baf sets
// ED#E2AccuDead 1, ED#E2Quest 2 and skips the aftermath): one line from her.
IF ~Global("ED#E2AccuDead","GLOBAL",1)~ THEN BEGIN ed_accu_dead
  SAY @1440
  IF ~~ THEN DO ~SetGlobal("ED#E2AccuDead","GLOBAL",2)~ SOLVED_JOURNAL @1441 EXIT
END

// --- Prelate Wessalen died before the hearing (same ending, ED#E2PrelateDead).
IF ~Global("ED#E2PrelateDead","GLOBAL",1)~ THEN BEGIN ed_prelate_dead
  SAY @1442
  IF ~~ THEN DO ~SetGlobal("ED#E2PrelateDead","GLOBAL",2)~ SOLVED_JOURNAL @1443 EXIT
END

// --- Prelate Wessalen died before the summons (ED#E2PrelateDead 3, set by
// bg2/baf/ED#E2.baf with ED#E2Quest 2 and ED#E2After 6): no page, no charge,
// no journal entry; one line from her.
IF ~Global("ED#E2PrelateDead","GLOBAL",3)~ THEN BEGIN ed_prelate_gone
  SAY @1444
  IF ~~ THEN DO ~SetGlobal("ED#E2PrelateDead","GLOBAL",2)~ EXIT
END

END // APPEND ED#E2J

// Closing lines: Elara, then Keldorn if he is in the party.
CHAIN ~ED#E2J~ ed_aw1_end
  @1387
  == ~KELDORJ~ IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN @1388
EXIT

CHAIN ~ED#E2J~ ed_aw2_end
  @1395
  == ~KELDORJ~ IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN @1396
EXIT

CHAIN ~ED#E2J~ ed_aw3_end
  @1405
  == ~KELDORJ~ IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN @1406
EXIT

CHAIN ~ED#E2J~ ed_al1_end
  @1417
  == ~KELDORJ~ IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN @1418
EXIT

CHAIN ~ED#E2J~ ed_al2_end
  @1425
  == ~KELDORJ~ IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN @1426
EXIT

CHAIN ~ED#E2J~ ed_al3_end
  @1435
  == ~KELDORJ~ IF ~InParty("Keldorn")
IsValidForPartyDialogue("Keldorn")~ THEN @1436
EXIT
