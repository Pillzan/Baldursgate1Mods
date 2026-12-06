# Elara Dawnshield v0.3.0 - Throne of Bhaal design

Design for carrying Elara into Throne of Bhaal (BG2:EE) and ending her story.
The user handed over every design decision ("du bestämmer"), so everything
below is the builder's call unless it repeats the SoA spec
(`2026-12-06-bg2-soa-design.md`), whose ToB non-goals this version takes up.

## Intent

SoA left three threads open: the order's final word on Elara, her redemption
if the hearing made her fall, and Ser Aldric Vane, her accuser. ToB ties them
off in one scene, lets the romance reach an ending, and gives her an
epilogue. A player who meets her for the first time in ToB (Fate Spirit) gets
the same arc with her name cleared in her absence.

## Goals

- Elara works in ToB like a vanilla NPC: carried over from SoA, or summoned by
  the Fate Spirit in the pocket plane; dismissal sends her to the pocket plane
  or makes her wait.
- Seven ToB friendship talks, five ToB romance talks (only while
  `ED#E2RomActive` is 1), one verdict talk. (Started with four and three;
  the user asked for more talks.)
- Ser Aldric returns in ToB carrying the order's final verdict. He can be
  talked down (Reputation 15+) or fought.
- After the scene she reads the verdict. If she fell in SoA she is redeemed
  (`RegainPaladinHood()`). In both cases Dawn's Promise is reforged as +3.
- Four ToB banters (Keldorn, Jaheira, Imoen, Sarevok).
- Epilogue in four variants: paladin, fallen (never redeemed), romance with a
  mortal Bhaalspawn, romance with an ascended one.

## Non-goals

- New areas, new fights beyond Ser Aldric, voice acting.
- ToB interjections in vanilla dialogue.
- EET support (nothing here blocks it: all resources keep the `ED#` prefix and
  at most 8 characters).
- Romance-conflict scenes; she withdraws silently-but-kindly as in SoA.

## Constraints

- WeiDU v251, prefix `ED#`, all text in `.tra`, vanilla files patched in
  place, uninstall restores them.
- BG2:EE only. ToB content is a new component (2) that requires component 1:
  it reuses `ED#E2` (script name and death variable), `ED#E2D`, `ED#DAWN2`
  and `ED#ACCU`.

## Approaches

- **A. New component 2 with `lib/tob.tpa` and `tob/` (chosen).** Matches the
  layout the SoA spec planned (`lib/tob.tpa`); a player can stop at SoA.
- **B. Fold ToB into component 1.** One fewer install choice, but the SoA
  component grows and cannot be installed without ToB content.
- **C. Separate mod.** No gain; shares every resource with component 1.

## How it works (builder's calls)

**Registration.** Component 2 rewrites Elara's `PDIALOG.2DA` row to the full
seven columns: `ED#E2 ED#E2P ED#E2J ED#E2D ED#E25P ED#E25J ED#E2D ED#E225`,
and her `INTERDIA.2DA` row to `ED#E2 ED#E2B ED#E25B`.

**Override script `ED#E225`.** Set by the engine from the 25OVERRIDE column
when the game moves to ToB, and written into the summoned creature. As a
safety net, a block on top of the SoA script `ED#E2` switches to `ED#E225`
once `Chapter` is 8 or more. It:

- starts the summoned creature's first dialogue (`ED#E2Summoned` 1);
- makes a summoned Elara fall if she fell in SoA (`ED#E2Quest` 3, not yet
  `ED#E2Redeemed`), once (LOCALS latch);
- clears her name in absentia if the hearing never ended
  (`ED#E2Quest` < 2 becomes 2, `ED#E2Absentia` 1);
- schedules ToB talks with one real-time timer, `ED#E2TobTimer`
  (`ed_tob_talk_delay`, default 1800 s): romance (`ED#E2TobRom`) before
  friendship (`ED#E2Tob`), odd = ready, even = waiting, as in SoA;
- withdraws the romance if a vanilla romance becomes committed (same list as
  SoA);
- creates Ser Aldric (`ED#ACCT`) near the party once friendship talk 2 is done
  and `Chapter` is 9 or more, in an outdoor area, not in combat;
- marks the scene over when he yields or dies and starts the verdict talk.

**Summon.** `FATESP.DLG` state 6 gains "Bring me Elara Dawnshield, the
paladin." (`ED#E2Summoned` 1). `AR4500.BCS` creates `ED#E2T` at the vanilla
summon point `[1999.1218]`. `ED#E2T.CRE` is a copy of `ED#E2.CRE` raised to
ToB like vanilla Keldorn (`KELDOR14.CRE`): 2,500,000 XP, level 12 (the player
takes the level-ups), THAC0 9, saves 5/7/6/6/8, 77 HP, one more pip in Mace,
innates and Bless slots for level 12. Its dialogue is `ED#E25P`.

**Talks** (`ED#E25J`):

| Track | Value | Gate | Content |
|-------|-------|------|---------|
| Friendship 1 | `ED#E2Tob` 1 | first timer | Bhaalspawn and the oath; absentia/fallen lines |
| Friendship 2 | 3 | - | Saradush, mercy in a siege |
| Friendship 3 | 5 | - | her father's forge, Gorion |
| Friendship 4 | 7 | - | Bhaal's other children |
| Aldric | `ED#E2Aldric` 1 | Tob >= 4, Chapter >= 9 | scene with Ser Aldric |
| Verdict | `ED#E2Verdict` 1 | Aldric 2 (yielded) or 3 (dead) | verdict, redemption, sword |
| Friendship 5 | 9 | verdict done | Elturel, what comes after |
| Friendship 6 | 11 | verdict done | faith: redeemed, or a new knight |
| Friendship 7 | 13 | Chapter >= 10 | before the Throne |
| Romance 1-3 | `ED#E2TobRom` 1,3,5 | RomActive 1 | afraid of losing you, the eighth name, the scar |
| Romance 4 | 7 | verdict done | room for two in Elturel |
| Romance 5 | 9 | verdict done, Chapter >= 10 | the night before the Throne |

**Dawn's Promise +3** (`ED#DAWN3.ITM`): copy of `ED#DAWN2` with enchantment 3,
THAC0 and damage +3, +4 damage against undead (`ED#DAWN3.EFF`), +1 to all
saving throws while equipped; restricted to `ED#E2`. Given in the verdict talk;
the old sword is taken from the party.

**Epilogue.** `AR6200.BCS` gets four `TextScreen` blocks on top (each with
`Continue()`, guarded by `ED#E2Bio`), using 2DAs `ED#EP1`-`ED#EP4` with her
large portrait as background and the vanilla title strref 71020.

## Left to the builder

Dialogue text, Ser Aldric's ToB stats (a level 18 fighter, 140 HP), and test
coverage in `tools/tests/` (files list and decompile checks, like SoA).
