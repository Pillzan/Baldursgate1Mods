// Banters in Throne of Bhaal, second batch (v0.13.0): Imoen, Keldorn and
// Viconia. Text: tob_reactions.tra @8150-@8199. Compiled with EVALUATE_BUFFER
// after banters.d and arc.d, which create ED#E25B (Elara's ToB banter file,
// registered in INTERDIA.2DA by lib/tob.tpa and in 25BANTER.2DA on EET).
//
// All three are opened by the companion, so each is a CHAIN into the
// companion's own ToB banter file (BIMOEN25, BKELDO25, BVICON25); her lines
// go to ED#E25B. Each plays once, guarded by its own global ED#E25B<Name>
// (0 -> 1), and both speakers must be in the party and able to talk. The
// ToB script names (verified in BG2:EE): Imoen2, Keldorn, Viconia.
//
// Keldorn's answer depends on her status: knighted, fallen (not redeemed),
// redeemed, or none of these (a paladin who is still a squire). The four
// conditions exclude each other and cover every realistic save (tools/tests/
// wave3b-gate.py: status_variants, banters).

// --- Imoen: the promise (Imoen opens) ----------------------------------------
CHAIN IF ~IsValidForPartyDialogue("Imoen2")
IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E25BImoen","GLOBAL",0)~ THEN ~BIMOEN25~ ed_imoen_promise
  @8150 DO ~SetGlobal("ED#E25BImoen","GLOBAL",1)~
  == ~ED#E25B~ @8151
  == ~BIMOEN25~ @8152
  == ~ED#E25B~ @8153
  == ~BIMOEN25~ @8154
  == ~ED#E25B~ @8155
  == ~BIMOEN25~ @8156
EXIT

// --- Keldorn: one knight to another (Keldorn opens) --------------------------
// His answer: knighted @8162, fallen and not redeemed @8163, redeemed @8164,
// none of these @8165.
CHAIN IF ~IsValidForPartyDialogue("Keldorn")
IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E25BKeldorn","GLOBAL",0)~ THEN ~BKELDO25~ ed_keldorn_after
  @8160 DO ~SetGlobal("ED#E25BKeldorn","GLOBAL",1)~
  == ~ED#E25B~ @8161
  == ~BKELDO25~ IF ~Global("ED#E2Knight","GLOBAL",1)~ THEN @8162
  == ~BKELDO25~ IF ~Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN @8163
  == ~BKELDO25~ IF ~Global("ED#E2Redeemed","GLOBAL",1)~ THEN @8164
  == ~BKELDO25~ IF ~!Global("ED#E2Knight","GLOBAL",1)
!Global("ED#E2Quest","GLOBAL",3)
!Global("ED#E2Redeemed","GLOBAL",1)~ THEN @8165
  == ~ED#E25B~ @8166
  == ~BKELDO25~ @8167
  == ~ED#E25B~ @8168
EXIT

// --- Viconia: the god who does not answer (Viconia opens) --------------------
CHAIN IF ~IsValidForPartyDialogue("Viconia")
IsValidForPartyDialogue("%ed_dv%")
See("%ed_dv%")
Global("ED#E25BViconia","GLOBAL",0)~ THEN ~BVICON25~ ed_viconia_prayer
  @8180 DO ~SetGlobal("ED#E25BViconia","GLOBAL",1)~
  == ~ED#E25B~ @8181
  == ~BVICON25~ @8182
  == ~ED#E25B~ @8183
  == ~BVICON25~ @8184
  == ~ED#E25B~ @8185
  == ~BVICON25~ @8186
EXIT
