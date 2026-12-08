// Elara's second batch of SoA interjections (v0.13.0): 10 on the main plot,
// 11 on side quests. Text: bg2_reactions2.tra (@7500-@7699; reaction N starts at
// @7500 + 8*(N-1); status variants are +1 plain, +2 knighted, +3 fallen).
//
// Each hook is one I_C_T (a state's own line, then hers, then the state's
// original transitions) with the global ED#E2RX<N>, set once. Every line of a
// chain checks IsValidForPartyDialogue, so she only speaks while she is in the
// party and able to. Her lines become states of ED#E2J. C6BODHI 5 uses I_C_T2:
// its reply runs actions (journal, erase, SetGlobal), and I_C_T2 keeps them with
// Bodhi instead of copying them onto Elara (the v0.11.2 rule).
//
// State numbers were read from the decompiled vanilla BG2:EE dialogues. None is
// a state Elara or Isolde already hooks, and none lies within 2 states of one
// of Isolde's hooks in the same file (tools/tests/wave3b-gate.py checks both).
//
//  N  Dialogue  State  Beat
//  1  SUELHAN   20     Suldanessellar: Elhan sees the Guardians awake (status variants)
//  2  PPIMOEN   3      Spellhold: Imoen does not know her own name
//  3  PPSAEM3   1      Brynnlaw: Saemon has no ship
//  4  UDSOLA01  30     Ust Natha: Solaufein's job, the matron mother's daughter
//  5  C6DRIZZ1  7      Underdark: Drizzt and the stolen scimitars
//  6  UDSILVER  17     Underdark: Adalon's stolen eggs
//  7  SUDEMIN   22     Suldanessellar: the judgment of the exiles
//  8  SUELLE    17     Suldanessellar: Ellesime asks Joneleth about their love
//  9  C6BODHI   5      Underdark: Bodhi dies
// 10  SUJON     3      Suldanessellar: Irenicus before the Tree
// 11  KPCAPT01  4      De'Arnise Hold: the captain's account (status variants)
// 12  LAVOK     17     Planar Sphere: Lavok, dying (status variants)
// 13  MAEVAR    6      Mae'Var's guildhouse: Lin and the honesty test
// 14  TRSKIN02  9      Trademeet: a witness of the skinner's work
// 15  TOLGER    18     Valygar: the hunters want him delivered (status variants)
// 16  TRGENI01  7      Trademeet: the rakshasa's hunt
// 17  UHMAY01   7      Umar Hills: a village begs for help
// 18  SHAGHO01  11     Shade Lord's wolves: the party agrees to fetch Amuana's bones
// 19  FIRKRA02  7      Windspear Hills: Firkraag on the child of Bhaal
// 20  UDSVIR03  4      Underdark: the svirfneblin elder
// 21  GARREN    15     Windspear Hills: Garren's lost lands
//
// Status predicates (wave 3 constraints): knighted, fallen (not redeemed) and
// plain (everything else; redeemed is plain in SoA, where it cannot occur). The
// three conditions exclude each other.

// 1. Suldanessellar: Elhan sees the Guardians awake.
I_C_T ~SUELHAN~ 20 ED#E2RX1
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7500
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Knight","GLOBAL",1) OR(2) !Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7501
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Knight","GLOBAL",1)~ THEN @7502
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7503
END

// 2. Spellhold: Imoen does not know her own name.
I_C_T ~PPIMOEN~ 3 ED#E2RX2
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7508
END

// 3. Brynnlaw: Saemon has no ship.
I_C_T ~PPSAEM3~ 1 ED#E2RX3
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7516
END

// 4. Ust Natha: Solaufein's job, the matron mother's daughter.
I_C_T ~UDSOLA01~ 30 ED#E2RX4
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7524
END

// 5. Underdark: Drizzt and the stolen scimitars.
I_C_T ~C6DRIZZ1~ 7 ED#E2RX5
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7532
END

// 6. Underdark: Adalon's stolen eggs.
I_C_T ~UDSILVER~ 17 ED#E2RX6
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7540
END

// 7. Suldanessellar: the judgment of the exiles.
I_C_T ~SUDEMIN~ 22 ED#E2RX7
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7548
END

// 8. Suldanessellar: Ellesime asks Joneleth about their love.
I_C_T ~SUELLE~ 17 ED#E2RX8
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7556
END

// 9. Underdark: Bodhi dies.
I_C_T2 ~C6BODHI~ 5 ED#E2RX9
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7564
END

// 10. Suldanessellar: Irenicus before the Tree.
I_C_T ~SUJON~ 3 ED#E2RX10
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7572
END

// 11. De'Arnise Hold: the captain's account.
I_C_T ~KPCAPT01~ 4 ED#E2RX11
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7580
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Knight","GLOBAL",1) OR(2) !Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7581
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Knight","GLOBAL",1)~ THEN @7582
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7583
END

// 12. Planar Sphere: Lavok, dying.
I_C_T ~LAVOK~ 17 ED#E2RX12
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7588
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Knight","GLOBAL",1) OR(2) !Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7589
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Knight","GLOBAL",1)~ THEN @7590
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7591
END

// 13. Mae'Var's guildhouse: Lin and the honesty test.
I_C_T ~MAEVAR~ 6 ED#E2RX13
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7596
END

// 14. Trademeet: a witness of the skinner's work.
I_C_T ~TRSKIN02~ 9 ED#E2RX14
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7604
END

// 15. Valygar: the hunters want him delivered.
I_C_T ~TOLGER~ 18 ED#E2RX15
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7612
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Knight","GLOBAL",1) OR(2) !Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7613
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Knight","GLOBAL",1)~ THEN @7614
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Redeemed","GLOBAL",1)~ THEN @7615
END

// 16. Trademeet: the rakshasa's hunt.
I_C_T ~TRGENI01~ 7 ED#E2RX16
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7620
END

// 17. Umar Hills: a village begs for help.
I_C_T ~UHMAY01~ 7 ED#E2RX17
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7628
END

// 18. Shade Lord's wolves: the party agrees to fetch Amuana's bones.
I_C_T ~SHAGHO01~ 11 ED#E2RX18
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7636
END

// 19. Windspear Hills: Firkraag on the child of Bhaal.
I_C_T ~FIRKRA02~ 7 ED#E2RX19
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7644
END

// 20. Underdark: the svirfneblin elder.
I_C_T ~UDSVIR03~ 4 ED#E2RX20
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7652
END

// 21. Windspear Hills: Garren's lost lands.
I_C_T ~GARREN~ 15 ED#E2RX21
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @7660
END
