// Elara's interjections into vanilla conversations.
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged. Each fires once (WeiDU sets the named global) and only
// while she is in the party and able to talk, and only in BG1 (chapter below 8:
// on EET the party can return to these dialogues later, but they close after
// chapter 7). State numbers were checked
// against the decompiled vanilla BG:EE dialogues.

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

// Mulahey offers his surrender.
I_C_T ~MULAHE~ 3 ED#ElaraMulahey
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @430
END

// Neb boasts of murdering children.
I_C_T ~%ed_dlg_NEB%~ 2 ED#ElaraNeb
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @440
END

// Tranzig gives up and offers to talk.
I_C_T ~TRANZI~ 7 ED#ElaraTranzig
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @450
END

// Tazok demands to know who the party are.
I_C_T ~%ed_dlg_TAZOK%~ 5 ED#ElaraTazok
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @460
END

// Davaeorn's opening speech in the Cloakwood mines.
I_C_T ~DAVAEO~ 0 ED#ElaraDavaeorn
  == ~ED#ELARJ~ IF ~IsValidForPartyDialogue("ED#ELARA") GlobalLT("CHAPTER","GLOBAL",8)~ THEN @470
END
