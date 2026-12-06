# Elara Dawnshield v0.2.0 – Shadows of Amn

Design for adding Elara to Baldur's Gate II: Shadows of Amn. Throne of Bhaal comes in a later version.

## Intent

Elara exists in BG:EE (v0.1.0). v0.2.0 makes her a full companion in SoA as well, in the same mod and the same download. v0.2.0 targets BG2:EE. EET support (carrying the story from BG1 into BG2 in one game) comes in a later version, and nothing in v0.2.0 should block it.

Her BG1 arc ended with her finding some peace over the caravan she failed to protect. SoA must give her a new conflict instead of repeating that guilt: her loyalty to a Bhaalspawn friend (or lover) against the order she wants to serve.

## Goals

- Elara is recruitable in SoA in BG2:EE.
- A quest in which the Order of the Radiant Heart summons Elara and the player to its hall and judges whether a squire of Torm may travel with a Bhaalspawn.
- A slow-growing romance open to every player character, ending in her inviting the player to her bedroll.
- A friendship track for players who do not romance her.
- Banters and interjections in the style of v0.1.0.
- The mod is restructured so that BG1, SoA and later ToB live side by side in one installer.

## Non-goals (for v0.2.0)

- Throne of Bhaal content (ToB-specific dialogue files, the epilogue, the order's final verdict, her redemption if she has fallen).
- Romance-conflict scenes with other romances.
- New areas, new fights, voice acting.
- Translations.
- EET support, including running the BG1 part in EET (EET renames BG1 areas, and her whereabouts during Siege of Dragonspear are undecided).

## Anti-goals

- The hearing must not feel random. Its outcome follows from how the player has played.
- Dismissing Elara from the party has no story consequences: no fall, no romance change, no order reaction.
- The quest never makes her leave the party.
- The bedroll scene is implied and fades to black, like the original BG2 romances. No explicit content.
- v0.1.0 must keep working unchanged in BG:EE after the restructure.

## Constraints

- WeiDU v251 (shipped in `tools/weidu/`), macOS ARM64 for development.
- Prefix `ED#` for every new resource and global. Resource names are at most 8 characters, and BG2 resources must not collide with the BG1 ones in EET.
- All text in `.tra` files. Vanilla files are patched, never replaced.
- Test game: BG2:EE at `~/Library/Application Support/Steam/steamapps/common/Baldur's Gate II Enhanced Edition` (clean, no mods installed). BG:EE is in the sibling folder.
- Verified in the BG2:EE game files: the order's hall is `AR0903` (Temple District, exits to `AR0900`). It holds `HPRELATE` (Prelate of the Order), `HEARTG4` (Guardian of Torm), knights `HEARTG1`/`HEARTG2` and Squire Melvin. Companion banter files exist as `BKELDOR`, `BJAHEIR`, `BMINSC`, `BIMOEN2`, `BAERIE`, `BANOMEN`, `BVICONI`, `BEDWIN`. `PDIALOG.2DA`, `INTERDIA.2DA`, `CLABPA*.2DA` and `FALLEN.2DA` exist.

## Approaches

Three ways to fit SoA into the installer were considered:

- **A. One installer, two components, logic split into libraries (chosen).** A thin `ED_Elara.tp2` with component "Elara in BG1" (`REQUIRE_PREDICATE GAME_IS ~bgee~`) and component "Elara in SoA" (`REQUIRE_PREDICATE GAME_IS ~bg2ee~`). Logic lives in `lib/shared.tpa`, `lib/bg1.tpa` and `lib/bg2.tpa`. Clear, each part can be installed alone, and ToB later becomes `lib/tob.tpa`. Cost: today's BG1 logic must first be moved out of the tp2, which means retesting v0.1.0.
- **B. One component branching with `ACTION_IF GAME_IS`.** Least restructuring, but the tp2 grows long and in EET the parts cannot be chosen separately.
- **C. Two installers in one zip.** Fully separate, but two install steps for the player and harder EET continuity, with no real gain over A.

The user chose A. *(Builder's call:)* the existing v0.1.0 component keeps its `DESIGNATED 0` number and label, so v0.1.0 installs keep working. In v0.2.0 the BG1 component stays `GAME_IS ~bgee~` and the SoA component is `GAME_IS ~bg2ee~`; `eet` is added to both when EET support comes.

## Story

### Setting and first meeting

After BG1 Elara travelled south to Athkatla to join the Order of the Radiant Heart. She serves as a squire in the order's hall (`AR0903`).

In BG2:EE the games are separate, so no BG1 globals exist. *(Builder's call:)* the first dialogue lets the player say they travelled with her before. That sets a global, and the meeting plays as a reunion; otherwise it plays as a first meeting. In a later EET version the BG1 component sets the same global directly.

### The order's hearing (quest)

1. **Trigger.** A messenger from the Radiant Heart finds the party in Athkatla once Elara has been in the party for a while and some of her talks have played. He summons Elara and the player to the hall.
2. **The hearing.** The Prelate (`HPRELATE`) presides. A new NPC, a stern knight of the order (working title "the accuser"), has learned that the player is a Bhaalspawn and demands Elara leave the player's company. If the romance is active, he uses it against her ("bewitched by Bhaal's blood").
3. **Elara argues** that the player's Bhaal blood does not make them dangerous. The player can support her or undermine her through dialogue.
4. **Outcome**, decided by the player's Reputation plus how they behave in the hall:
   - **She wins:** the order accepts her word. She stays a paladin and stays in the party. The accuser remains a suspicious enemy for ToB.
   - **She loses:** the order rejects and casts her out. She becomes a Fallen Paladin and stays in the party. Her redemption is left for ToB.
   - Rule (approved), a point score:
     - Reputation 14+: +2. Reputation 10–13: +1. Below 10: 0.
     - Each calm answer in the hearing: +1. Each threatening or arrogant answer: −2.
     - Keldorn in the party, or a player character who is a paladin of the Radiant Heart: +1 (a witness or a brother of the order). They also get their own lines in the scene.
     - The romance gives no points. It only changes lines (the accuser uses it against her).
     - 3 points or more: she wins. Otherwise she falls.
5. **Afterwards:** 2–3 talks that react to the outcome, plus Keldorn reactions if he is in the party.

The quest is pure dialogue: no new areas, no fights.

### Romance (18 talks, open to every player character)

1. **Growing (talks 1–6):** warmth, curiosity, small moments. She is uncertain and holds to her vows. The player can end it here without awkwardness.
2. **Flirting (talks 7–13):** playful and bolder, she takes the initiative. Her feelings collide with the order.
3. **Her bedroll (talks 14–18):** she invites the player to her bedroll at camp. The scene fades to black. Afterwards, talks about what it means for her as a paladin (or a fallen one) and for the future.

The invitation can only come after the hearing, as her answer to the order, whatever the outcome.

Only one romance can be active at a time. *(Builder's call:)* Elara only withdraws herself: if another romance is active she gently declines further romance and the friendship track takes over. No vanilla romance scripts or globals are patched.

### Friendship (10 talks)

For players who do not romance her: her faith, life as a squire, the BG1 caravan as an echo, and a friendship that deepens as the conflict with the order grows.

### Banters (8 companions)

Keldorn, Jaheira, Minsc, Imoen, Aerie, Anomen, Viconia, Edwin. Keldorn gets extra banters about the order; he is an older Radiant Heart paladin and a natural mentor or counterweight.

### Interjections (8)

At key SoA moments, for example Irenicus, Bodhi, Spellhold and the escaped slaves. The builder picks the exact dialogue states.

### Character

- A fixed BG2 build (approved), like the vanilla BG2 versions of Imoen and Jaheira: nothing transfers from a BG1 save. Memory of BG1 lives only in dialogue, through globals.
- Paladin, Lawful Good, same base abilities as BG1, at a level that fits SoA (about paladin level 8–9; fixed level or scaling is the builder's call).
- Dawn's Promise is in her inventory. A stronger version may come in ToB.
- Dismissal works as in BG1: wait here, or go back to the order's hall, and she can be recruited again. *(Builder's call:)* after she has been cast out, "go back to the order's hall" becomes "wait in the Temple District" (`AR0900`, outside the hall).
- *(Builder's call:)* only the hearing can make her fall. Otherwise the vanilla rules for NPC paladins apply, so like Keldorn she can leave the party at very low Reputation.

## Mod structure

```
ED_Elara/
  ED_Elara.tp2          thin: components, includes the libraries
  lib/config.tpa        settings (existing, extended with BG2 settings)
  lib/shared.tpa        portraits, Dawn's Promise, shared macros
  lib/bg1.tpa           today's BG1 logic, moved out of the tp2
  lib/bg2.tpa           new: CRE, dialogue, quest, romance
  bg1/dlg/ bg1/baf/     today's files, moved
  bg2/dlg/ bg2/baf/     new files
  tra/english/          bg1_*.tra and bg2_*.tra
```

BG2 resources get their own names (for example `ED#E2.CRE`, `ED#E2J.DLG`) so they never collide with BG1's in EET. Globals for the BG1→BG2 link use the `ED#` prefix as before.

## Left to the builder

- Exact resource and global names within the `ED#` prefix and the 8-character limit.
- How the Fallen Paladin state is applied (`FALLEN.2DA` exists in BG2:EE) (CRE flags, class change or the engine's own mechanism) and verified.
- Fixed level versus scaling with the player.
- The quest trigger timing in detail, and how the hearing's outcome is tracked.
- Where in `AR0903` she stands, checked against `AR0903SR.BMP` and the existing actors.
- Which vanilla dialogue states the interjections hook into.
- The ToB dialogue file conventions (`25` files) are out of scope, but nothing in SoA should block them.
- Testing in BG2:EE with a `dev-install.sh` that accepts either game, and a retest of v0.1.0 in BG:EE after the restructure.
