// Elara's interjections into vanilla conversations.
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged. Each fires once (WeiDU sets the named global) and only
// while she is in the party and able to talk, and only in BG1 (chapter below 8:
// on EET the party can return to these dialogues later, but they close after
// chapter 7). State numbers were checked
// against the decompiled vanilla BG:EE dialogues.
//
// I_C_T runs the copied actions from her line, so she would run anything that
// belongs to the speaker (Enemy(), a LOCALS variable). Those states use
// INTERJECT_COPY_TRANS2 (I_C_T2), which keeps the actions with the speaker: he
// runs them on the way into her line. I_C_T2 moves only the first
// transition's actions, so it fits only states whose transitions all run the
// same actions; tools/tests/ict-actions-check.py checks both rules.

// Tarnesh greets the party at the Friendly Arm Inn (before he attacks).
I_C_T ~TARNES~ 0 ED#ElaraTarnes
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @400
END

// Bassilus speaks to his undead "family".
I_C_T ~BASSIL~ 2 ED#ElaraBassilus
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @410
END

// Brage solves the riddle and realises what he has done.
I_C_T ~BRAGE~ 2 ED#ElaraBrage
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @420
END

// Mulahey offers his surrender. Plain I_C_T: the two replies set CDMulahey to
// different values, which I_C_T2 would merge; the actions set an area and a
// global variable, harmless whoever runs them.
I_C_T ~MULAHE~ 3 ED#ElaraMulahey
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @430
END

// Neb boasts of murdering children.
I_C_T ~%ed_dlg_NEB%~ 2 ED#ElaraNeb
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @440
END

// Tranzig gives up and offers to talk. I_C_T2: every transition sets his
// LOCALS CDNoRepeat, which must stay on Tranzig.
I_C_T2 ~TRANZI~ 7 ED#ElaraTranzig
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @450
END

// Tazok demands to know who the party are.
I_C_T ~%ed_dlg_TAZOK%~ 5 ED#ElaraTazok
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @460
END

// Davaeorn's opening speech in the Cloakwood mines. I_C_T2: the transition
// runs Enemy(), which must stay with Davaeorn.
I_C_T2 ~DAVAEO~ 0 ED#ElaraDavaeorn
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @470
END

// --- Main plot, Chapters 5-7 (v0.7.0) ---------------------------------------
// State numbers checked against the decompiled dialogues of BG:EE (with SoD)
// and of EET: same file names and same states on both.

// Scar gives the party the Seven Suns task (Chapter 5).
I_C_T ~SCAR~ 4 ED#ElaraScar
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @471
END

// Slythe's opening jibe, before he and Krystin attack.
I_C_T ~SLYTHE~ 0 ED#ElaraSlythe
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @473
END

// Rieltar tells the party to leave the Iron Throne's meeting in Candlekeep
// (state 1 has the player's replies: she speaks before them).
I_C_T ~RIELTA~ 1 ED#ElaraRieltar
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @475
END

// Koveras offers the ring. States 3 and 9 are the two versions of the offer;
// one global, so she speaks once. I_C_T2: state 9's replies all set Criminal,
// which stays with Koveras.
I_C_T2 ~KOVERA~ 3 ED#ElaraKoveras
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @477
END

I_C_T2 ~KOVERA~ 9 ED#ElaraKoveras
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @477
END

// Tethtoril visits the party in Candlekeep's prison.
I_C_T ~TETHTO~ 2 ED#ElaraTethtoril
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @479
END

// Belt, after the evidence has unmasked Sarevok at the Ducal Palace. I_C_T2:
// both transitions set DukeThanks, which stays with Belt.
I_C_T2 ~BELT~ 11 ED#ElaraBelt
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @481
END

// Sarevok's coronation speech: war on Amn. Isolde Ashveil interjects in
// SAREVO 11 (his escape), so the two do not share a state. I_C_T2: his
// journal, door and NobleDopple actions stay with him.
I_C_T2 ~SAREVO~ 7 ED#ElaraSarevok
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @483
END

// Tamoko in the Undercity, before she takes up arms (state 20 has the
// player's replies: she speaks before them).
I_C_T ~TAMOKO~ 20 ED#ElaraTamoko
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @485
END

// --- Side moments (v0.10.0, life arc stage 1) --------------------------------
// Seven scenes where Isolde Ashveil speaks and Elara did not. States read from
// the decompiled vanilla dialogues of BG:EE (with SoD) and EET: same file names
// and states on both. None of the interjected transitions runs an action that
// belongs to the speaker, so plain I_C_T is safe (KORAX 0 is left alone: its
// replies run Enemy() and EscapeArea(), which would run on Elara).

// The ghost of Ulcaster asks for his school's lost tomes. State 4's only
// transition is a journal entry, which does not depend on who speaks.
I_C_T ~ULCAST~ 4 ED#ElaraIUlcaster
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @6100
END

// Prism, carving his masterpiece in the emerald-eyed rock (state 0 has the
// player's replies: she speaks before them; they carry no actions).
I_C_T ~PRISM~ 0 ED#ElaraIPrism
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @6101
END

// Ender Sai, the prisoner in the bandit camp (state 0 has the player's replies,
// without actions).
I_C_T ~ENDER~ 0 ED#ElaraIEnder
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @6102
END

// Duke Eltan, safe in the Harbor Master's building. State 1's only action sets
// the global EltanMove, which is harmless whoever runs it. Not state 0 (the
// rescue): its transitions give the party items and then DestroySelf().
I_C_T ~DELTAN2~ 1 ED#ElaraIEltan
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @6103
END

// Winski Perorate on how he tutored Sarevok (state 1: the answer to "what was
// your role?", before the replies; they carry no actions).
I_C_T ~WINSKI~ 1 ED#ElaraIWinski
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @6104
END

// Angelo sits in judgement (state 0 has the player's replies, no actions: the
// executions belong to later states).
I_C_T ~ANGELO~ 0 ED#ElaraIAngelo
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @6105
END

// Cythandria declares her devotion to Sarevok (state 1; the replies have no
// actions, the minions are created in later states).
I_C_T ~CYTHAN~ 1 ED#ElaraICythandria
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @6106
END

// --- Side quests (BG1) -------------------------------------------------------
// States read from the decompiled VAI.DLG and MIRIAN.DLG of EET (same names and
// states on BG:EE). The other companions' quests are different ones.

// Officer Vai offers 50 gold for every bandit scalp. States 2, 3 and 4 are the
// three versions of the offer (after a polite or a rude first reply); one
// global, so she speaks once. Each has one transition with only a journal
// action, which does not depend on who speaks, so plain I_C_T is safe. The
// resolution (state 6) is left alone: it ends in EscapeArea().
I_C_T ~VAI~ 2 ED#ElaraVai
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @6110
END

I_C_T ~VAI~ 3 ED#ElaraVai
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @6110
END

I_C_T ~VAI~ 4 ED#ElaraVai
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @6110
END

// Mirianne receives her husband's letter (states 1 and 2: low and high
// reaction versions). Their one transition gives the ring and takes the letter
// and the XP; I_C_T2 keeps those with Mirianne. One global.
I_C_T2 ~MIRIAN~ 1 ED#ElaraMirianne
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @6111
END

I_C_T2 ~MIRIAN~ 2 ED#ElaraMirianne
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8) Global("SOD_fromimport","GLOBAL",0)~ THEN @6111
END
