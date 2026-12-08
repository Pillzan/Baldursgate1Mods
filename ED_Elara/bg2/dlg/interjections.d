// Elara's interjections into vanilla SoA conversations. Text:
// bg2_interjections.tra.
//
// INTERJECT_COPY_TRANS (I_C_T) inserts her line after the given state and
// copies that state's original transitions, so the vanilla conversation
// continues unchanged. Her lines become states of ED#E2J (her joined
// dialogue); the vanilla state only gains one transition into them. Each
// fires once (WeiDU sets the named global ED#E2I1-8) and only while she is in
// the party and able to talk (every line of an interjection checks it).
// All eight are from Athkatla onward, where she can be in the party. State
// numbers were checked against the decompiled vanilla BG2:EE dialogues.

// 1. BODHI state 0: Bodhi greets the party at the meeting Valen arranged
//    ("I am Bodhi, and I greet you warmly"), before her offer.
I_C_T ~BODHI~ 0 ED#E2I1
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3000
END

// 2. GAELAN state 26: Gaelan Bayle names the price of his allies' help,
//    20,000 gold pieces.
I_C_T ~GAELAN~ 26 ED#E2I2
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3010
END

// 3. ARAN state 1: Aran Linvail proposes a trade of services (the Shadow
//    Thieves' bargain).
I_C_T ~ARAN~ 1 ED#E2I3
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3020
END

// 4. PPIRENI2 state 35: Irenicus at Spellhold, facing the party and the freed
//    inmates ("I speak with madmen when I should be at my revenge!"), just
//    before "Die, all of you!" and the battle. Vanilla's Minsc, Jaheira and
//    Imoen lines follow hers.
I_C_T ~PPIRENI2~ 35 ED#E2I4
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3030
END

// 5. HENDAK state 14: the escaped slaves in the slavers' pens under the
//    Copper Coronet (AR0406): Hendak, freed, sends the other slaves out ("We
//    are free, my brothers! ... Go and savor your freedom!").
I_C_T ~HENDAK~ 14 ED#E2I5
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3040
END

// 6. MARIA state 5: Keldorn's family. Lady Maria names her lover, Sir William
//    of Thorpe, and begs Keldorn not to hurt him (where vanilla's Anomen,
//    Edwin, Jaheira and Aerie also speak).
I_C_T ~MARIA~ 5 ED#E2I6
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3050
END

// 7. HPRELATE state 4: the Prelate met outside her quest. He knights Anomen
//    ("I dub thee Sir Anomen"). Her second line depends on the hearing:
//    still a paladin (ED#E2Quest 0-2, ED#E2Knight 0), knighted by the vigil
//    (ED#E2Knight 1) or fallen (3). Every line checks that
//    she can talk, not only the first.
I_C_T ~HPRELATE~ 4 ED#E2I7
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3060
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Quest","GLOBAL",3) !Global("ED#E2Knight","GLOBAL",1)~ THEN @3061
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") !Global("ED#E2Quest","GLOBAL",3) Global("ED#E2Knight","GLOBAL",1)~ THEN @7464
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%") Global("ED#E2Quest","GLOBAL",3)~ THEN @3062
END

// 8. PPSAEM2 state 0: Saemon Havarian finds the party again in Spellhold
//    ("Ah, there you are!"), after betraying them to Irenicus.
I_C_T ~PPSAEM2~ 0 ED#E2I8
  == ~ED#E2J~ IF ~IsValidForPartyDialogue("%ed_dv%")~ THEN @3070
END
