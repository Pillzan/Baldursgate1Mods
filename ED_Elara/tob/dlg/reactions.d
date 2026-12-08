// Elara's reactions in Throne of Bhaal (v0.13.0): ten interjections on the main
// plot, in Saradush, Amkethran and at the Throne. Text: tob_reactions.tra
// (@8000-@8149; reaction N starts at @8000 + 8*(N-1); a hook with status
// variants has three more lines: +1 plain, +2 knighted, +3 fallen). Compiled
// with EVALUATE_BUFFER after ED#E25.d, which creates ED#E25J (on EET, EET_end
// merges ED#E25J into ED#E2J and every EXTERN follows it).
//
// Each hook is one I_C_T (a state's own line, then hers, then the state's
// original transitions) with the global ED#E25RX<N>, set once. Every line of a
// chain checks IsValidForPartyDialogue, so she only speaks while she is in the
// party and able to. Her lines become states of ED#E25J. YAGA01 5 and
// FINMEL01 5 use I_C_T2: their reply runs actions (SetGlobal and timers; Enemy()),
// and I_C_T2 keeps them with the speaker instead of copying them onto Elara
// (the v0.11.2 rule).
//
// State numbers were read from the decompiled vanilla BG2:EE dialogues. None is
// a state Isolde hooks, none lies within 2 states of one of Isolde's hooks in
// the same file, and none is entered directly from one (tools/tests/
// wave3b-gate.py checks all three). The party is present at every hook: none is
// in the Solar's pocket-plane scenes, where the party is asleep or PlayDead.
//
//  N  Dialogue  State  Beat
//  1  SARMEL01  7      Saradush: Melissan's first greeting (status variants)
//  2  GROMNIR   1      Saradush castle: Gromnir's madness
//  3  SARMEL01  39     Saradush: "the city can still be saved" (status variants:
//                      the fallen, not redeemed, Elara speaks of the refugees)
//  4  YAGA01    5      Saradush walls: Yaga-Shura, wounded, calls his men
//  5  BALTH     7      Amkethran: Balthazar's first meeting and his locked fortress
//  6  FINMEL01  5      The Throne: Amelyssan, "your essence is mine" (I_C_T2)
//  7  FINSOL01  5      The Throne: the Solar offers the choice
//  8  AMELM01   5      Amkethran: Elminster on the havoc of the Bhaalspawn
//  9  AMSAEMON  14     Amkethran: Saemon on Spellhold and his lost ship
// 10  TOBPAR01  0      The road: Eler Had and his bounty hunters
//
// Status predicates (wave 3 constraints): knighted, fallen (not redeemed) and
// plain (everything else, redeemed included). The three conditions exclude
// each other.

// 1. Saradush: Melissan's first greeting. Detect Evil is a paladin spell, so a
// fallen, not redeemed Elara watches her hands instead (status variants).
I_C_T ~SARMEL01~ 7 ED#E25RX1
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8000
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Knight","GLOBAL",1) OR(2) !Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Redeemed","GLOBAL",1)~ THEN @8001
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Knight","GLOBAL",1)~ THEN @8002
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Redeemed","GLOBAL",1)~ THEN @8003
END

// 2. Saradush castle: Gromnir thinks Melissan has brought an assassin.
I_C_T ~GROMNIR~ 1 ED#E25RX2
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8008
END

// 3. Saradush: the people trapped inside. Fallen and not redeemed: the line
// about the refugees (tools/tests/wave3b-gate.py: status_variants).
I_C_T ~SARMEL01~ 39 ED#E25RX3
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8016
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Knight","GLOBAL",1) OR(2) !Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Redeemed","GLOBAL",1)~ THEN @8017
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Knight","GLOBAL",1)~ THEN @8018
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Redeemed","GLOBAL",1)~ THEN @8019
END

// 4. Saradush: Yaga-Shura, wounded, calls his men.
I_C_T2 ~YAGA01~ 5 ED#E25RX4
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8024
END

// 5. Amkethran: Balthazar's first meeting, "do not disturb my own activities". Early
// in the dialogue, far from the confrontation where Isolde speaks twice (BALTH 20, 29).
I_C_T ~BALTH~ 7 ED#E25RX5
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8032
END

// 6. The Throne: Amelyssan says the player has served her.
I_C_T2 ~FINMEL01~ 5 ED#E25RX6
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8040
END

// 7. The Throne: the Solar puts the choice before the player.
I_C_T ~FINSOL01~ 5 ED#E25RX7
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8048
END

// 8. Amkethran: Elminster on the havoc of the Bhaalspawn.
I_C_T ~AMELM01~ 5 ED#E25RX8
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8056
END

// 9. Amkethran: Saemon Havarian on Spellhold.
I_C_T ~AMSAEMON~ 14 ED#E25RX9
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8064
END

// 10. The road: Eler Had and his bounty hunters.
I_C_T ~TOBPAR01~ 0 ED#E25RX10
  == ~ED#E25J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @8072
END
