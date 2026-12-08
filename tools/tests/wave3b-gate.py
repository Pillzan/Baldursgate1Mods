# Checks of the wave 3 part 2 additions (v0.13.0), run by bg2-checks.sh and
# eet-checks.sh on decompiled .d files:
#
#   python3 -I wave3b-gate.py CHECK DIR [CHAPTER_OFFSET]
#   python3 -I wave3b-gate.py targets      (the dialogues to decompile)
#
# CHECK is one of the names below, or "all". DIR holds ED#E2J.d (her joined
# dialogue; on EET it is the merged one) and the installed interjection
# targets, decompiled (SUELHAN.d and so on). CHAPTER_OFFSET is 0 on BG2:EE and
# 12 on EET (%ed_ch_n% = n + offset). Prints "check: <reason>" lines and exits
# 1 on failure. Later tasks of v0.13.0 add their lists to the tables below.
#
#  - reactions: each of the 21 SoA interjections (bg2/dlg/reactions2.d, text
#    @7500-@7699 of bg2_reactions2.tra) hangs on a state that neither Isolde
#    nor Elara hooks, and not within 2 states of an Isolde hook in the same
#    file (so the two never speak back to back). In the installed target file
#    exactly one transition enters her chain, guarded by Global ED#E2RX<n> 0
#    and by IsValidForPartyDialogue, sets ED#E2RX<n> to 1 (once, in that
#    file only), and goes by EXTERN ED#E2J to a state that says her first line
#    of the reaction.
#  - status_variants: each group of lines (knight, fallen, plain) is entered by
#    transitions whose triggers are mutually exclusive and cover every
#    realistic combination of ED#E2Quest, ED#E2Knight and ED#E2Redeemed.
#  - banters: the six SoA companion banters (bg2/dlg/banters2.d, text @7700-@7849
#    of bg2_banters2.tra). Each opens in one state of the file that BANTERS
#    names (the companion's B file, or ED#E2B when she opens), guarded by its
#    played-once flag at 0 and by IsValidForPartyDialogue for both speakers (the
#    companion's script name and hers: ED#E2, ED#ELARA on EET, where CHAPTER_OFFSET is 12), sets the flag to 1 (once, in that file,
#    and nowhere else in DIR), and every line of the banter is said by a state of
#    the file of its speaker. DIR also holds ED#E2B.d and the six companion B
#    files. On EET the same names apply (the SoA banters are not renamed).
#  - romance_gate: every line in ROMANCE_REFS is reached only with
#    ED#E2RomActive 1 (the lines about the player in the SoA letter, @7867).
#  - letter_gate: Letters from Elturel, SoA half (bg2/dlg/letters.d, text
#    @7850-@7999 of bg2_letters.tra; the blocks "LETTERS FROM ELTUREL" of
#    ED#E2.baf). Needs ED#E2.baf and ED#E2J.d in DIR. The talk is raised
#    (ED#E2Letter 0 -> 1) only after part 1's outcome is known: won, ED#E2Vigil
#    4 (back from the vigil) in Chapter 6 or 7; lost, ED#E2Quest 3 with ED#E2Vigil
#    9 (talk 19f heard) or without a romance and ED#E2Vigil 0 (19f never plays
#    then), in Chapter 2, 3 or 6, and never while 19f is pending (ED#E2Vigil 1).
#    The raise and start blocks carry the safety, mature and rivalry guards,
#    the raise waits for every other talk, every other raise block waits for
#    ED#E2Letter 1 and ED#E2LetterWorry 1, and below the raise sits the worry
#    raise (ED#E2Letter 2, one ED#E2TalkTimer period after the letter). The
#    opening state of ED#E2J (Letter 1) has replies that each set ED#E2Letter 2
#    and exactly one ED#E2LetterTone (1-3), all three tones being offered; the
#    worry state sets ED#E2Letter 3 in every reply.
#  - lance_gate: "Ser Elara's First Command" (tob/dlg/lance.d, text @8500-@8799
#    of tob_lance.tra; tob/baf/ED#E225.baf, tob/baf/lance.baf, ED#LANF.BCS and
#    ED#LANM.BCS). Needs ED#E225.baf, her ToB join file, ED#LANC.d, ED#REFU.d,
#    AR5000.baf, ED#LANF.baf and ED#LANM.baf in DIR. The lead is one start block
#    above the collector's lead raise: she is knighted (ED#E2Knight 1, not
#    fallen), it is ToB Chapter 8 (%ed_ch_8%), the party is in Saradush (AR5000)
#    after Melissan's job (MelissanYagaKillJob 1) and the city has not fallen,
#    ED#E2Lance is 0, no other talk is ready, and every safety, rivalry and
#    mature guard holds. The choice talk (Lance 1, ED#E2LanceFight 2) has the
#    same guards.
#  - lance_close_paths: every way out of the quest. Won: the choice talk's
#    replies set ED#E2Lance 2 and ED#E2LanceAfter 1. Refused: the lead's refusal
#    sets 3. Too late: a block of ED#E225 sets 4 once Saradush has fallen (any of
#    three signals), closes the journal and destroys what is left. Win detection
#    in AR5000 counts NumDeadGT or !Exists of the soldiers, the creatures'
#    scripts leave on 3 and 4.
#  - lance_old_save: nothing of the lance fires past Chapter 8 with ED#E2Lance 0.
#  - tob_order: "Letters from Elturel", ToB half, and the four new ToB talks
#    (tob/dlg/letters.d, tob/dlg/talks2.d, tob/baf/eltm.baf; text @8200-@8399 of
#    tob_talks2.tra and @8400-@8499 of tob_letters.tra; the blocks "LETTERS
#    FROM ELTUREL" and "THE NEW TALKS" of ED#E225.baf). Needs ED#E225.baf,
#    ED#ELTM.baf, ED#ELTM.d and her ToB join file in DIR. The queue is the
#    courier (ED#E2TobLetter 1) > Story B > the aftermath (ED#E2LanceAfter) > T1
#    soul > T2 knight/fall > T3 after the war > the letter's close (ED#E2TobLetter
#    3) > T4 quiet (Chapter 10). Each raise waits for the previous thread to be
#    done (2) or impossible, carries the safety, rivalry and mature guards and
#    waits for every other talk; none of them can be true while the lance lead
#    can fire (simulated over ED#E2Lance, the chapter and her status); the older
#    raises and the lance start blocks wait for the new ready flags and the
#    courier; each opener state carries the start guards and each reply sets
#    the talk's global to 2 and restarts the talk timer.
#  - letter_old_save: with ED#E2Letter 0 or 1 in ToB a block of ED#E225 sets 9;
#    the opening "first word in years" is exclusive with the one for a letter
#    she sent (2 or 3); the courier needs Chapter 8 or 9 and is reset when it is
#    gone or Chapter 10 begins, and leaves by itself.
#  - status_variants and romance_gate also cover the new states: the father's
#    reply (knighted, fallen, redeemed, plain), the tone line, the soul talk
#    (ED#E2SoulStance), the knight/fall talk, the lance in T3, the father echo
#    of the aftermath and the romance lines of the letter, the aftermath, T3 and T4.
import os, re, sys

here = os.path.dirname(os.path.abspath(__file__))
repo = os.path.dirname(os.path.dirname(here))
CHECKS = ("reactions", "status_variants", "romance_gate", "banters", "letter_gate", "lance_gate", "lance_close_paths", "lance_old_save", "tob_order", "letter_old_save")
if sys.argv[1:2] == ["targets"]:
    pass
elif len(sys.argv) < 3 or sys.argv[1] not in CHECKS + ("all",):
    print("usage: wave3b-gate.py (%s|all) DIR [CHAPTER_OFFSET]" % "|".join(CHECKS), file=sys.stderr)
    sys.exit(2)
which = () if sys.argv[1] == "targets" else CHECKS if sys.argv[1] == "all" else (sys.argv[1],)
d = sys.argv[2] if len(sys.argv) > 2 else "."
off = int(sys.argv[3]) if len(sys.argv) > 3 else 0
bad = []
def fail(m): bad.append(m)

# =============================================================================
# Tables
# =============================================================================
# Isolde's SoA hooks (spec "Reactions: what to hook") and Elara's own.
ISOLDE_SOA = [("ARAN", 12), ("BODHI", 6), ("BODHI2", 0), ("BHCRYPT", 0), ("FIRKRA01", 5), ("FUAGNON", 6),
              ("GAAL", 6), ("GAELAN", 24), ("HLKANG", 0), ("HMELVIN", 4), ("ILLASERA", 6), ("INSPECT", 9),
              ("KAMIR", 8), ("KPCAPT01", 7), ("LASSAL", 3), ("LESTER", 1), ("PPIRENI1", 2), ("PPIRENI1", 10),
              ("PPIRENI2", 33), ("PPSAEM", 9), ("SCSAIN", 3), ("SHAGHO02", 7), ("SUELHAN", 3), ("SUELLE", 20),
              ("TRSKIN01", 1), ("UDARDUL", 10), ("UDPHAE01", 13), ("UDSILVER", 10), ("UHMAY01", 12)]
ELARA_SOA = [("ARAN", 1), ("BODHI", 0), ("GAELAN", 26), ("HENDAK", 14), ("HPRELATE", 4), ("MARIA", 5),
             ("PPIRENI2", 35), ("PPSAEM2", 0)]
FORBIDDEN_SOA = set(ISOLDE_SOA) | set(ELARA_SOA)

# Every state that a transition of an Isolde-hooked state (ISOLDE_SOA) enters
# directly, in any file (GOTO or EXTERN). Elara must not hook one: the two would
# speak in consecutive exchanges (SHAGHO02 7 -> SHAGHO01 8). Read from the
# decompiled vanilla dialogues of BG2:EE.
ISOLDE_NEXT = {
    ('AERIEJ', 88),
    ('ANOMENJ', 222),
    ('ARAN', 25),
    ('BODHI', 7),
    ('BODHI', 8),
    ('BODHI', 9),
    ('BODHI', 133),
    ('BODHI2', 1),
    ('BODHI2', 2),
    ('BODHI2', 3),
    ('DORNJ', 832),
    ('DORNJ', 833),
    ('FIRKRA01', 6),
    ('FIRKRA01', 7),
    ('FIRKRA01', 8),
    ('FUAGNON', 7),
    ('GAAL', 3),
    ('GAAL', 5),
    ('GAAL', 7),
    ('GAAL', 28),
    ('GAELAN', 25),
    ('GAELAN', 26),
    ('GAELAN', 27),
    ('HEXXATJ', 594),
    ('HLKANG', 1),
    ('HMELVIN', 1),
    ('HMELVIN', 5),
    ('ILLASERA', 8),
    ('INSPECT', 10),
    ('INSPECT', 11),
    ('INSPECT', 12),
    ('JAHEIRAJ', 408),
    ('KAMIR', 3),
    ('KAMIR', 10),
    ('KAMIR', 11),
    ('KELDORJ', 154),
    ('KORGANJ', 98),
    ('KPCAPT01', 1),
    ('KPCAPT01', 8),
    ('KPCAPT01', 47),
    ('LESTER', 2),
    ('MAZZYJ', 149),
    ('MINSCJ', 126),
    ('MOOK', 15),
    ('PPBODHI3', 8),
    ('PPIRENI1', 3),
    ('PPIRENI1', 11),
    ('PPIRENI2', 34),
    ('RASAADJ', 780),
    ('SCSAIN', 4),
    ('SHAGHO01', 8),
    ('SUELHAN', 4),
    ('SUELLE', 2),
    ('TRSKIN01', 2),
    ('TRSKIN01', 3),
    ('UDARDUL', 11),
    ('UDPHAE01', 14),
    ('UDPHAE01', 16),
    ('UDPHAE01', 18),
    ('UDPHAE01', 20),
    ('UDSILVER', 11),
    ('UHMAY01', 134),
    ('VALYGARJ', 59),
    ('YOSHJ', 76),
}

# Isolde's ToB hooks (spec "Reactions: what to hook"). Elara has none in ToB.
# SAHKNG01 36 is a Sahuagin-king state of SoA; it is listed by the spec and
# stays forbidden here for safety.
ISOLDE_TOB = [("ABAZIGAL", 1), ("BALTH", 20), ("BALTH", 29), ("FINMEL01", 1), ("FINSOL01", 15), ("GROMNIR", 4),
              ("SAHKNG01", 36), ("SARMEL01", 64), ("SENDAI", 13), ("YAGA01", 2)]
ELARA_TOB = []
FORBIDDEN_TOB = set(ISOLDE_TOB) | set(ELARA_TOB)
# Every state that a transition of an Isolde-hooked ToB state enters directly
# (GOTO or EXTERN), read from the decompiled vanilla dialogues of BG2:EE.
ISOLDE_NEXT_TOB = {
    ('ABAZIGAL', 2),
    ('BALTH', 21), ('BALTH', 30),
    ('FINMEL01', 2), ('FINMEL01', 3), ('FINMEL01', 4),
    ('FINSOL01', 16),
    ('IMOEN2J', 21), ('JANJ', 163), ('NALIAJ', 279), ('SAHKNG01', 37),
    ('SARMEL01', 33), ('SARMEL01', 65), ('SARMEL01', 66), ('SARMEL01', 67),
    ('SENDAI', 14),
    ('YAGA01', 3),
}

# The 10 new ToB interjections: (n, file, state, first text @). Reaction n
# starts at @8000 + 8*(n-1); a hook with status variants has three more lines
# after it (plain, knighted, fallen).
REACTIONS_TOB = [
    (1, "SARMEL01", 7, 8000),
    (2, "GROMNIR", 1, 8008),
    (3, "SARMEL01", 39, 8016),
    (4, "YAGA01", 5, 8024),
    (5, "BALTH", 7, 8032),
    (6, "FINMEL01", 5, 8040),
    (7, "FINSOL01", 5, 8048),
    (8, "AMELM01", 5, 8056),
    (9, "AMSAEMON", 14, 8064),
    (10, "TOBPAR01", 0, 8072),
]

# The 21 new SoA interjections: (n, file, state, first text @, group). The
# group is "main" (10) or "side" (11). Text @ of the first line; a hook with
# status variants has three more lines after it (plain, knight, fallen).
REACTIONS_SOA = [
    (1, "SUELHAN", 20, 7500, "main"),
    (2, "PPIMOEN", 3, 7508, "main"),
    (3, "PPSAEM3", 1, 7516, "main"),
    (4, "UDSOLA01", 30, 7524, "main"),
    (5, "C6DRIZZ1", 7, 7532, "main"),
    (6, "UDSILVER", 17, 7540, "main"),
    (7, "SUDEMIN", 22, 7548, "main"),
    (8, "SUELLE", 17, 7556, "main"),
    (9, "C6BODHI", 5, 7564, "main"),
    (10, "SUJON", 3, 7572, "main"),
    (11, "KPCAPT01", 4, 7580, "side"),
    (12, "LAVOK", 17, 7588, "side"),
    (13, "MAEVAR", 6, 7596, "side"),
    (14, "TRSKIN02", 9, 7604, "side"),
    (15, "TOLGER", 18, 7612, "side"),
    (16, "TRGENI01", 7, 7620, "side"),
    (17, "UHMAY01", 7, 7628, "side"),
    (18, "SHAGHO01", 11, 7636, "side"),
    (19, "FIRKRA02", 7, 7644, "side"),
    (20, "UDSVIR03", 4, 7652, "side"),
    (21, "GARREN", 15, 7660, "side"),
]
# Groups of lines whose meaning depends on her status: (knight, fallen,
# plain) as tra numbers. The flag asks the check to try Redeemed 1 too (set only
# in ToB; plain covers it, so SoA lines must still be exclusive there).
STATUS_GROUPS = [
    ("SoA reaction 1",  (7502, 7503, 7501), True),
    ("SoA reaction 11", (7582, 7583, 7581), True),
    ("SoA reaction 12", (7590, 7591, 7589), True),
    ("SoA reaction 15", (7614, 7615, 7613), True),
    # The banter lines that name her status: (knight, fallen, plain), in the
    # file of the speaker.
    ("Haer'Dalis banter", (7737, 7738, 7736), True, "BHAERDA"),
    ("Korgan banter",     (7762, 7763, 7761), True, "BKORGAN"),
    # The body of the letter to her father: "I am Ser Elara now" (knighted),
    # "I have fallen, and I am not ashamed of the road" (fallen), and the plain
    # one that covers every other realistic save.
    ("SoA letter body",   (7861, 7862, 7863), True),
    # ToB: the Saradush refugees (reaction 3: knight, fallen, plain) and
    # Keldorn's line to her (knight, fallen, redeemed, plain), in the file of
    # the speaker.
    ("ToB reaction 1",    (8002, 8003, 8001), True, "TOBJ"),
    ("ToB reaction 3",    (8018, 8019, 8017), True, "TOBJ"),
    ("Keldorn banter",    (8162, 8163, 8164, 8165), True, "BKELDO25"),
    # ToB, Letters from Elturel and the knight/fall talk (knight, fallen,
    # redeemed, plain), in her join file.
    ("Father's reply",    (8407, 8408, 8409, 8410), True, "TOBJ"),
    ("Knight/fall talk",  (8251, 8252, 8253, 8254), True, "TOBJ"),
]
# The six SoA banters: (flag suffix, script name, opener file, first line @,
# [(file, @) of every line of the banter]). Variant lines (STATUS_GROUPS) are
# listed in the groups, not here.
BANTERS = [
    ("Jan",       "Jan",       "BJAN",    7700, [("BJAN", 7700), ("ED#E2B", 7701), ("BJAN", 7702), ("ED#E2B", 7703), ("BJAN", 7704), ("ED#E2B", 7705), ("BJAN", 7706)]),
    ("Nalia",     "Nalia",     "ED#E2B",  7710, [("ED#E2B", 7710), ("BNALIA", 7711), ("ED#E2B", 7712), ("BNALIA", 7713), ("ED#E2B", 7714), ("BNALIA", 7715), ("ED#E2B", 7716), ("BNALIA", 7717), ("ED#E2B", 7718)]),
    ("Valygar",   "Valygar",   "BVALYGA", 7720, [("BVALYGA", 7720), ("ED#E2B", 7721), ("BVALYGA", 7722), ("ED#E2B", 7723), ("BVALYGA", 7724), ("ED#E2B", 7725), ("BVALYGA", 7726)]),
    ("HaerDalis", "HaerDalis", "BHAERDA", 7730, [("BHAERDA", 7730), ("ED#E2B", 7731), ("BHAERDA", 7732), ("ED#E2B", 7733), ("BHAERDA", 7734), ("ED#E2B", 7735), ("ED#E2B", 7739), ("BHAERDA", 7740)]),
    ("Cernd",     "Cernd",     "ED#E2B",  7745, [("ED#E2B", 7745), ("BCERND", 7746), ("ED#E2B", 7747), ("BCERND", 7748), ("ED#E2B", 7749), ("BCERND", 7750), ("ED#E2B", 7751), ("BCERND", 7752)]),
    ("Korgan",    "Korgan",    "BKORGAN", 7755, [("BKORGAN", 7755), ("ED#E2B", 7756), ("BKORGAN", 7757), ("ED#E2B", 7758), ("BKORGAN", 7759), ("ED#E2B", 7760), ("ED#E2B", 7764), ("BKORGAN", 7765)]),
]
# The three ToB banters: (flag suffix, script name, opener file, first line @,
# [(file, @) of every line of the banter]). The flag is ED#E25B<suffix>; her own
# lines are in ED#E25B.
BANTERS_TOB = [
    ("Imoen",   "Imoen2",   "BIMOEN25", 8150, [("BIMOEN25", 8150), ("ED#E25B", 8151), ("BIMOEN25", 8152), ("ED#E25B", 8153), ("BIMOEN25", 8154), ("ED#E25B", 8155), ("BIMOEN25", 8156)]),
    ("Keldorn", "Keldorn",  "BKELDO25", 8160, [("BKELDO25", 8160), ("ED#E25B", 8161), ("ED#E25B", 8166), ("BKELDO25", 8167), ("ED#E25B", 8168)]),
    ("Viconia", "Viconia",  "BVICON25", 8180, [("BVICON25", 8180), ("ED#E25B", 8181), ("BVICON25", 8182), ("ED#E25B", 8183), ("BVICON25", 8184), ("ED#E25B", 8185), ("BVICON25", 8186)]),
]
# Strings of lines that need ED#E2RomActive 1.
ROMANCE_REFS = [7867]
ROM = 'Global("ED#E2RomActive","GLOBAL",1)'
# The ToB kiss of "Ser Elara's First Command": the player's reply (@8556) and
# her answer (@8563) are reached only with her romance active and no open
# rivalry freeze (lance_gate reads these).
ROMANCE_REPLIES_TOB = [8556, 8423, 8207, 8280, 8438, 8439, 8440]
ROMANCE_STATES_TOB = [8563, 8419, 8424, 8208, 8281, 8297, 8437, 8441, 8442, 8443]

# =============================================================================
# Readers
# =============================================================================
def rd(name):
    p = os.path.join(d, name)
    return open(p, encoding="latin-1").read() if os.path.exists(p) else None

TRA = None
def tra_text(n):
    global TRA
    if TRA is None:
        TRA = {}
        tdir = os.path.join(repo, "ED_Elara", "tra", "english")
        for f in sorted(os.listdir(tdir)):
            if f.endswith(".tra") and "mature" not in f:
                for m in re.finditer(r'(?ms)^@(\d+)\s*=\s*~(.*?)~', open(os.path.join(tdir, f), encoding="latin-1").read()):
                    TRA[int(m.group(1))] = m.group(2).strip()
    return TRA.get(n)

STATE = re.compile(r'(?ms)^IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN (\d+)\b(.*?)^END\b')
TRANS = re.compile(r'(?s)^\s*IF ~([^~]*)~ THEN (REPLY #\d+ /\*.*?\*/ )?(?:DO ~([^~]*)~ )?(?:(?:UNSOLVED_|SOLVED_)?JOURNAL (?:~[^~]*~|#\d+)(?: /\*.*?\*/)? )?(GOTO (\d+)|EXIT|EXTERN ~([^~]*)~ (\d+))', re.M)
def dstates(name):
    """STATES of NAME.d: number -> {trig, say, trans[{trig, do, goto, ext}]}."""
    t = rd(name + ".d")
    if t is None: return None
    # EET_end's merge adds "/* Triggers after states ... */" after WEIGHT.
    t = re.sub(r'(WEIGHT #-?\d+) /\*.*?\*/\s*', r'\1 ', t, flags=re.S)
    res = {}
    for m in STATE.finditer(t):
        body = m.group(3)
        say = " ".join(re.findall(r'(?s)(?:SAY|=) #\d+ /\* ~(.*?)~', body.split("  IF ~")[0]))
        trans = []
        for tm in TRANS.finditer(body):
            trans.append({"trig": tm.group(1), "do": tm.group(3) or "",
                          "goto": int(tm.group(5)) if tm.group(5) else None,
                          "ext": (tm.group(6), int(tm.group(7))) if tm.group(6) else None})
        res[int(m.group(2))] = {"trig": m.group(1), "say": say, "trans": trans}
    return res

def states_with(S, n, what):
    """The numbers of the states of S whose line is tra @n."""
    tx = tra_text(n)
    if tx is None:
        fail(f"{what}: @{n} is not in any tra"); return []
    hit = [k for k, s in S.items() if tx in s["say"]]
    if not hit: fail(f"{what}: no state of ED#E2J says @{n}")
    return hit

# =============================================================================
# reactions
# =============================================================================
def tob_js():
    """The names her ToB join file can have in DIR: ED#E25J, or ED#E2J once EET_end
    merged it (the ED#E25J file may stay behind there, unused: the merged
    dialogue's transitions go to ED#E2J)."""
    return tuple(n for n in ("ED#E25J", "ED#E2J") if rd(n + ".d") is not None)

def reaction_set(label, rows, jnames, first_n, forbidden, isolde, nxt, lo, hi, prefix, owners):
    """One set of interjections. ROWS are (n, file, state, first @, ...); JNAMES
    are the files her lines may be in (the entering transition names the one)."""
    if not jnames:
        fail(f"{label}: no join file was decompiled"); return
    seen_at = {}
    for row in rows:
        n, f, s, ref = row[:4]
        what = f"{label} {n} ({f} {s})"
        if not lo <= ref <= hi: fail(f"{what}: first line @{ref} is outside @{lo}-@{hi}")
        if (f, s) in seen_at: fail(f"{what}: the state is also hooked by reaction {seen_at[(f, s)]}")
        seen_at[(f, s)] = n
        if (f, s) in forbidden:
            fail(f"{what}: the state is already hooked by Isolde or Elara")
        for (g, t) in isolde:
            if g == f and abs(t - s) <= 2:
                fail(f"{what}: within 2 states of Isolde's hook {g} {t}")
        if (f, s) in nxt:
            fail(f"{what}: the state is entered directly from an Isolde hook (back to back)")
        S = dstates(f)
        if S is None:
            fail(f"{what}: {f}.d was not decompiled"); continue
        if s not in S:
            fail(f"{what}: {f}.d has no state {s}"); continue
        for x in S[s]["trans"]:
            tgt = x["ext"] if x["ext"] else (f, x["goto"]) if x["goto"] is not None else None
            if tgt in set(isolde):
                fail(f"{what}: the state leads directly into Isolde's hook {tgt[0]} {tgt[1]}")
        g0 = f'Global("{prefix}{n}","GLOBAL",0)'
        g1 = f'SetGlobal("{prefix}{n}","GLOBAL",1)'
        entering = [t for t in S[s]["trans"] if g0 in t["trig"]]
        if len(entering) != 1:
            fail(f"{what}: {len(entering)} transitions are guarded by {g0}, want 1"); continue
        t = entering[0]
        if g1 not in t["do"]:
            fail(f"{what}: the entering transition does not set {prefix}{n} to 1")
        if "IsValidForPartyDialogue(" not in t["trig"]:
            fail(f"{what}: the entering transition does not check IsValidForPartyDialogue")
        sets = [(k, i) for k, st in S.items() for i, x in enumerate(st["trans"]) if f'"{prefix}{n}","GLOBAL",1)' in x["do"]]
        if len(sets) != 1:
            fail(f"{what}: {prefix}{n} is set in {len(sets)} transitions of {f}, want 1")
        if t["ext"] is None or t["ext"][0] not in jnames:
            fail(f"{what}: the entering transition does not go to {'/'.join(jnames)}"); continue
        jname = t["ext"][0]
        J = dstates(jname)
        k = t["ext"][1]
        tx = tra_text(ref)
        if tx is None: fail(f"{what}: @{ref} is not in any tra"); continue
        if k not in J or tx not in J[k]["say"]:
            fail(f"{what}: {jname} state {k} does not say @{ref}")
    # No hook sets another one's global anywhere in DIR.
    for fn in sorted(os.listdir(d)):
        if not fn.endswith(".d"): continue
        t = open(os.path.join(d, fn), encoding="latin-1").read()
        for m in set(re.findall(r'SetGlobal\("' + re.escape(prefix) + r'(\d+)","GLOBAL",1\)', t)):
            owner = [r for r in rows if r[0] == int(m)]
            if owner and owner[0][1] + ".d" != fn and fn[:-2] not in owners:
                fail(f"{label}: {fn} sets {prefix}{m}, which belongs to {owner[0][1]}")

def reactions():
    ns = [r[0] for r in REACTIONS_SOA]
    if ns != list(range(1, 22)): fail("reactions: REACTIONS_SOA is not 21 hooks numbered 1-21")
    if sum(r[4] == "main" for r in REACTIONS_SOA) != 10 or sum(r[4] == "side" for r in REACTIONS_SOA) != 11:
        fail("reactions: want 10 main-plot and 11 side-quest hooks")
    reaction_set("reaction", REACTIONS_SOA, ("ED#E2J",), 1, FORBIDDEN_SOA, ISOLDE_SOA, ISOLDE_NEXT, 7500, 7699, "ED#E2RX", ("ED#E2J",))
    if [r[0] for r in REACTIONS_TOB] != list(range(1, 11)): fail("reactions: REACTIONS_TOB is not 10 hooks numbered 1-10")
    reaction_set("ToB reaction", REACTIONS_TOB, tob_js(), 1, FORBIDDEN_TOB, ISOLDE_TOB, ISOLDE_NEXT_TOB, 8000, 8149, "ED#E25RX", ("ED#E2J", "ED#E25J"))

# =============================================================================
# status_variants
# =============================================================================
STATUS_VARS = ("ED#E2Quest", "ED#E2Knight", "ED#E2Redeemed")
def realistic(redeemed_possible):
    for q in range(4):
        for k in (0, 1):
            for r in (0, 1):
                if k and q != 2: continue          # knighted: the vigil was won
                if r and q != 3: continue          # redeemed: the fall came first
                if r and not redeemed_possible: continue
                yield {"ED#E2Quest": q, "ED#E2Knight": k, "ED#E2Redeemed": r}
def atom_ev(atom, A):
    m = re.fullmatch(r'(!?)(Global|GlobalGT|GlobalLT)\("([^"]+)","GLOBAL",(-?\d+)\)', atom)
    if not m or m.group(3) not in A: return True    # anything else may be true
    neg, fn, name, v = m.group(1), m.group(2), m.group(3), int(m.group(4))
    cur = A[name]
    r = cur == v if fn == "Global" else cur > v if fn == "GlobalGT" else cur < v
    return (not r) if neg else r
def ev(trig, A):
    lines = [l.strip() for l in trig.splitlines() if l.strip()]
    i = 0
    while i < len(lines):
        m = re.fullmatch(r"OR\((\d+)\)", lines[i])
        if m:
            n = int(m.group(1))
            if not any(atom_ev(x, A) for x in lines[i + 1:i + 1 + n]): return False
            i += 1 + n
        else:
            if not atom_ev(lines[i], A): return False
            i += 1
    return True
def entries(S, k):
    """Every trigger under which ED#E2J state K can be entered: its own trigger
    (an opening state) or the trigger of a GOTO into it."""
    out = []
    if S[k]["trig"].strip(): out.append(S[k]["trig"])
    for st in S.values():
        out += [t["trig"] for t in st["trans"] if t["goto"] == k]
    return out

def entries_in(f, k):
    """Like entries, for state K of F.d, reading every .d file of DIR for the
    transitions that enter it (a CHAIN's conditional lines are entered from the
    previous speaker's state, often in another file)."""
    S = dstates(f)
    out = [S[k]["trig"]] if S[k]["trig"].strip() else []
    for fn in sorted(os.listdir(d)):
        if not fn.endswith(".d"): continue
        T = dstates(fn[:-2])
        for st in (T or {}).values():
            for t in st["trans"]:
                if (fn[:-2] == f and t["goto"] == k) or t["ext"] == (f, k):
                    out.append(t["trig"])
    return out

def status_variants():
    for grp in STATUS_GROUPS:
        what, refs, redeemed = grp[:3]
        fname = grp[3] if len(grp) > 3 else None
        if fname == "TOBJ":
            # The join file that says the first line (see tob_js).
            tx0 = tra_text(refs[0])
            fname = next((n for n in tob_js() if any(tx0 and tx0 in st["say"] for st in dstates(n).values())), None)
            if fname is None:
                fail(f"status_variants ({what}): no ToB join file says @{refs[0]}"); continue
        # No file name: her SoA join file; the join file's own states, whose
        # entries are read from the file itself (J), not from the others.
        J = dstates("ED#E2J") if fname in (None, "ED#E2J") else dstates(fname) if fname in ("ED#E25J",) else None
        if fname is None and J is None:
            fail("status_variants: ED#E2J.d was not decompiled"); return
        S = J if J is not None else dstates(fname)
        if S is None:
            fail(f"status_variants ({what}): {fname}.d was not decompiled"); continue
        ks = []
        for r in refs:
            h = states_with(S, r, f"status_variants ({what})")
            if len(h) != 1:
                if h: fail(f"status_variants ({what}): @{r} is said by {len(h)} states, want 1")
                break
            ks.append(h[0])
        else:
            labels = ("knight", "fallen", "redeemed", "plain") if len(refs) == 4 else ("knight", "fallen", "plain")
            ent = [entries(J, k) if J is not None else entries_in(fname, k) for k in ks]
            for k, e, label in zip(ks, ent, labels):
                if not e:
                    fail(f"status_variants ({what}): the {label} state {k} is never entered")
                elif any(not t.strip() for t in e):
                    fail(f"status_variants ({what}): the {label} state {k} is entered unconditionally")
            if any(not e for e in ent) or any(not t.strip() for e in ent for t in e): continue
            for A in realistic(redeemed):
                on = [label for label, e in zip(labels, ent) if any(ev(t, A) for t in e)]
                if len(on) != 1:
                    fail(f"status_variants ({what}): {on or 'no variant'} at {A}, want exactly one")
                    break
    lance_variants()
    tob_variants()

# =============================================================================
# romance_gate
# =============================================================================
def romance_gate():
    J = dstates("ED#E2J")
    if J is None:
        fail("romance_gate: ED#E2J.d was not decompiled"); return
    for r in ROMANCE_REFS:
        for k in states_with(J, r, "romance_gate"):
            e = entries(J, k)
            if not e or any(ROM not in t for t in e):
                fail(f"romance_gate: @{r} (state {k}) can be entered without ED#E2RomActive 1")
    lance_kiss()

def banter_set(label, table, count, lo, hi, prefix, elara_file):
    E2B = dstates(elara_file)
    if E2B is None:
        fail(f"{label}: {elara_file}.d was not decompiled"); return
    if len(table) != count: fail(f"{label}: the table is not {count} banters")
    files = {}
    def F(name):
        if name not in files: files[name] = dstates(name)
        return files[name]
    for suffix, script, opener, first, lines in table:
        what = f"{label} {suffix}"
        flag = f"{prefix}{suffix}"
        if not lo <= first <= hi: fail(f"{what}: first line @{first} is outside @{lo}-@{hi}")
        for fn, ref in lines:
            if not lo <= ref <= hi: fail(f"{what}: line @{ref} is outside @{lo}-@{hi}")
        S = F(opener)
        if S is None:
            fail(f"{what}: {opener}.d was not decompiled"); continue
        g0 = f'Global("{flag}","GLOBAL",0)'
        g1 = f'SetGlobal("{flag}","GLOBAL",1)'
        opening = [k for k, st in S.items() if g0 in st["trig"]]
        if len(opening) != 1:
            fail(f"{what}: {len(opening)} states of {opener}.d are guarded by {g0}, want 1"); continue
        st = S[opening[0]]
        for who in (script, "ED#ELARA" if off else "ED#E2"):
            if f'IsValidForPartyDialogue("{who}")' not in tl(st["trig"]):
                fail(f"{what}: the opening state does not check IsValidForPartyDialogue(\"{who}\")")
        tx = tra_text(first)
        if tx is None or tx not in st["say"]:
            fail(f"{what}: the opening state of {opener}.d does not say @{first}")
        if not any(g1 in t["do"] for t in st["trans"]):
            fail(f"{what}: the opening state does not set {flag} to 1")
        sets = sum(1 for fn in os.listdir(d) if fn.endswith(".d")
                   for m in [open(os.path.join(d, fn), encoding="latin-1").read()]
                   for _ in re.findall(re.escape(g1), m))
        if sets != 1: fail(f"{what}: {flag} is set to 1 {sets} times in DIR, want once")
        for fn, ref in lines:
            T = F(fn)
            if T is None:
                fail(f"{what}: {fn}.d was not decompiled"); continue
            t2 = tra_text(ref)
            if t2 is None: fail(f"{what}: @{ref} is not in any tra"); continue
            if not any(t2 in s2["say"] for s2 in T.values()):
                fail(f"{what}: no state of {fn}.d says @{ref}")
    # No banter global is read or set by a transition outside its own banter.
    for fn in sorted(os.listdir(d)):
        if not fn.endswith(".d"): continue
        t = open(os.path.join(d, fn), encoding="latin-1").read()
        for suffix, script, opener, first, lines in table:
            if f'SetGlobal("{prefix}{suffix}"' in t and fn[:-2] != opener:
                fail(f"{label} {suffix}: {fn} sets {prefix}{suffix}, want only {opener}.d")

def banters():
    banter_set("banter", BANTERS, 6, 7700, 7849, "ED#E2B", "ED#E2B")
    banter_set("ToB banter", BANTERS_TOB, 3, 8150, 8199, "ED#E25B", "ED#E25B")

# =============================================================================
# letter_gate
# =============================================================================
def G(n, v): return f'Global("{n}","GLOBAL",{v})'
def NG(n, v): return "!" + G(n, v)
def CH(n): return G("Chapter", n + off)
def baf_blocks(name="ED#E2.baf"):
    t = rd(name)
    if t is None:
        fail(f"{name} was not decompiled"); return []
    out = []
    for m in re.finditer(r'(?ms)^IF\s*$(.*?)^THEN\s*$(.*?)^END\s*$', t):
        c = [l.strip() for l in re.sub(r'[ \t]*//[^\n]*', '', m.group(1)).splitlines() if l.strip()]
        a = [l.strip() for l in re.sub(r'[ \t]*//[^\n]*', '', m.group(2)).splitlines() if l.strip()]
        out.append((c, a))
    return out
def or_sets(c):
    return [set(c[i + 1:i + 1 + int(re.fullmatch(r"OR\((\d+)\)", l).group(1))]) for i, l in enumerate(c) if re.fullmatch(r"OR\((\d+)\)", l)]
TIMER_EXP = 'RealGlobalTimerExpired("ED#E2TalkTimer","GLOBAL")'
OTHER_READY = ([NG("ED#E2Friend", v) for v in range(1, 20, 2)] + [NG("ED#E2Rom", v) for v in range(1, 36, 2)]
               + [NG("ED#E2After", v) for v in (1, 3, 5)] + [NG("ED#E2Caravan", v) for v in (1, 3, 7)]
               + [NG("ED#E2RomSoul", 1), NG("ED#E2RomSoul", 3), NG("ED#E2RomFear", 1), NG("ED#E2RomFear", 3), NG("ED#E2RomEve", 1)]
               + [NG("ED#E2Vigil", v) for v in (1, 2, 3)])
SAFETY = [G("ED#MaturePending", 0), G("IS#RivFreeze", 0), NG("IS#RivTalk", 1), NG("IS#RivTalk", 2),
          "CombatCounter(0)", "!See([ENEMY])", "IsValidForPartyDialogue(Myself)", "IsValidForPartyDialogue(Player1)",
          G("ED#E2KickedOut", 0), "InParty(Myself)"]
def letter_gate():
    bl = baf_blocks()
    if not bl: return
    iso = "IS#ISOL" if off else "IS#I2"
    iso_free = {G("IS#MaturePending", 0), f'!InParty("{iso}")'}
    def guards(what, c):
        for n in SAFETY:
            if n not in c: fail(f"letter_gate: {what} lacks {n}")
        if iso_free not in or_sets(c): fail(f"letter_gate: {what} has no OR(2) of IS#MaturePending 0 / Isolde not in the party")
    raises = [(c, a) for c, a in bl if 'SetGlobal("ED#E2Letter","GLOBAL",1)' in a]
    won = [(c, a) for c, a in raises if G("ED#E2Vigil", 4) in c]
    lost = [(c, a) for c, a in raises if G("ED#E2Quest", 3) in c]
    if len(raises) != len(won) + len(lost) or not won or not lost:
        fail(f"letter_gate: want won and lost raise blocks (Vigil 4 / Quest 3), found {len(won)} + {len(lost)} of {len(raises)}")
    for what, grp, chs, extra in (("won raise", won, {CH(6), CH(7)}, [G("ED#E2Quest", 2)]), ("lost raise", lost, {CH(2), CH(3), CH(6)}, [])):
        for c, a in grp:
            guards(what, c)
            for n in [TIMER_EXP, G("ED#E2Letter", 0)] + OTHER_READY + extra:
                if n not in c: fail(f"letter_gate: {what} lacks {n}")
            if chs not in or_sets(c): fail(f"letter_gate: {what} has no OR of exactly chapters {sorted(chs)}")
            if what == "won raise" and any(l.startswith("Chapter") or "Vigil\",\"GLOBAL\",9" in l for l in c):
                fail("letter_gate: the won raise mixes in the lost branch")
    # Lost: either Vigil 9, or no romance and Vigil 0; never Vigil 1 (19f pending).
    v9 = [x for x in lost if G("ED#E2Vigil", 9) in x[0]]
    v0 = [x for x in lost if G("ED#E2Vigil", 0) in x[0] and NG("ED#E2RomActive", 1) in x[0]]
    if len(v9) + len(v0) != len(lost) or not v9 or not v0:
        fail("letter_gate: the lost raise must be Vigil 9, or Vigil 0 without ED#E2RomActive 1 (one block each)")
    for c, a in lost + won:
        for v in (1, 2, 3):
            if G("ED#E2Vigil", v) in c: fail(f"letter_gate: a raise block requires ED#E2Vigil {v}")
    # The start block, the chapter drop and the worry raise and start.
    starts = [(c, a) for c, a in bl if any(x in ("StartDialogNoSet(Player1)", "StartDialogueNoSet(Player1)") for x in a) and G("ED#E2Letter", 1) in c]
    if len(starts) != 1: fail(f"letter_gate: {len(starts)} start blocks for ED#E2Letter 1, want 1")
    for c, a in starts: guards("the start block", c)
    drops = [(c, a) for c, a in bl if 'SetGlobal("ED#E2Letter","GLOBAL",0)' in a and G("ED#E2Letter", 1) in c]
    if len(drops) != 1: fail(f"letter_gate: {len(drops)} drop blocks (Letter 1 back to 0 when the chapter passes), want 1")
    for c, a in drops:
        if not any(x.startswith("RealSetGlobalTimer(\"ED#E2TalkTimer\"") for x in a): fail("letter_gate: the drop block does not restart ED#E2TalkTimer")
    wr = [(c, a) for c, a in bl if 'SetGlobal("ED#E2LetterWorry","GLOBAL",1)' in a]
    if len(wr) != 1: fail(f"letter_gate: {len(wr)} worry raise blocks, want 1")
    for c, a in wr:
        guards("the worry raise", c)
        for n in [TIMER_EXP, G("ED#E2Letter", 2), G("ED#E2LetterWorry", 0)] + OTHER_READY:
            if n not in c: fail(f"letter_gate: the worry raise lacks {n}")
    ws = [(c, a) for c, a in bl if any(x in ("StartDialogNoSet(Player1)", "StartDialogueNoSet(Player1)") for x in a) and G("ED#E2LetterWorry", 1) in c]
    if len(ws) != 1: fail(f"letter_gate: {len(ws)} worry start blocks, want 1")
    for c, a in ws: guards("the worry start", c)
    # Order: below the vigil raises, above the friendship ones.
    def first(pred):
        return [i for i, (c, a) in enumerate(bl) if pred(c, a)]
    vig = first(lambda c, a: 'SetGlobal("ED#E2Vigil","GLOBAL",1)' in a and TIMER_EXP in c)
    fr = first(lambda c, a: 'IncrementGlobal("ED#E2Friend","GLOBAL",1)' in a)
    rs = first(lambda c, a: 'SetGlobal("ED#E2Letter","GLOBAL",1)' in a or 'SetGlobal("ED#E2LetterWorry","GLOBAL",1)' in a)
    pl = first(lambda c, a: 'IncrementGlobal("ED#E2RomEve","GLOBAL",1)' in a)
    if not (vig and fr and rs and pl and max(vig) < min(rs) and max(pl) < min(rs) and max(rs) < min(fr)):
        fail(f"letter_gate: block order: want vigil {vig} and plot {pl} < letter {rs} < friendship {fr}")
    # Every other raise block waits for a ready letter or worry.
    for i, (c, a) in enumerate(bl):
        if TIMER_EXP in c and any(x.startswith(("IncrementGlobal(", "SetGlobal(\"ED#E2Vigil\"")) or x == 'SetGlobal("ED#E2RomFear","GLOBAL",3)' for x in a) and i not in rs:
            for n in (NG("ED#E2Letter", 1), NG("ED#E2LetterWorry", 1)):
                if n not in c: fail(f"letter_gate: a raise block (#{i}, {[x for x in a if x.startswith(('Increment', 'SetGlobal'))]}) does not wait for {n[1:]}")
    # The dialogue.
    J = dstates("ED#E2J")
    if J is None:
        fail("letter_gate: ED#E2J.d was not decompiled"); return
    op = [k for k, s in J.items() if G("ED#E2Letter", 1) in s["trig"]]
    if len(op) != 1: fail(f"letter_gate: {len(op)} ED#E2J states open on ED#E2Letter 1, want 1"); return
    tones = []
    reps = J[op[0]]["trans"]
    if len(reps) < 5: fail("letter_gate: the opening state has fewer than five replies")
    for x in reps:
        if x["do"].count('SetGlobal("ED#E2Letter","GLOBAL",2)') != 1: fail(f"letter_gate: a reply does not set ED#E2Letter 2 once ({x['do']})")
        m = re.findall(r'SetGlobal\("ED#E2LetterTone","GLOBAL",([123])\)', x["do"])
        if len(m) != 1 or x["do"].count("ED#E2LetterTone") != 1: fail(f"letter_gate: a reply does not set exactly one tone ({x['do']})")
        tones += m
        if 'RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL"' not in x["do"]: fail("letter_gate: a reply does not restart ED#E2TalkTimer")
    if not {"1", "2", "3"} <= set(tones): fail(f"letter_gate: the replies offer tones {sorted(set(tones))}, want 1, 2 and 3")
    wo = [k for k, s in J.items() if G("ED#E2LetterWorry", 1) in s["trig"]]
    if len(wo) != 1: fail(f"letter_gate: {len(wo)} ED#E2J states open on ED#E2LetterWorry 1, want 1"); return
    if not G("ED#E2Letter", 2) in J[wo[0]]["trig"]: fail("letter_gate: the worry state does not need ED#E2Letter 2")
    if not J[wo[0]]["trans"]: fail("letter_gate: the worry state has no reply")
    for x in J[wo[0]]["trans"]:
        if x["do"].count('SetGlobal("ED#E2Letter","GLOBAL",3)') != 1 or 'SetGlobal("ED#E2LetterWorry","GLOBAL",2)' not in x["do"] or 'RealSetGlobalTimer("ED#E2TalkTimer","GLOBAL"' not in x["do"]:
            fail(f"letter_gate: a worry reply does not set Letter 3, Worry 2 and the timer ({x['do']})")
    # Nothing but the letter's blocks sets the letter globals in the dialogue.
    for k, s in J.items():
        for x in s["trans"]:
            if k not in op and k not in wo and "ED#E2Letter" in x["do"] :
                fail(f"letter_gate: ED#E2J state {k} sets a letter global outside the opening and worry states")


# =============================================================================
# lance_gate, lance_close_paths, lance_old_save: Ser Elara's First Command
# =============================================================================
# Saradush has fallen: any of three signals (AR5203's text screen on the first
# entry after Yaga-Shura's lair, SARMEL01 83's SaradushSacked, the Chapter 9
# increment at AR5500). The negations (not fallen) are three separate atoms.
FALL_ATOMS = ['Global("PlayTextScreen","AR5203",1)', 'Global("SaradushSacked","GLOBAL",1)', 'GlobalGT("Chapter","GLOBAL",%d)']
def fall_atoms(): return [FALL_ATOMS[0], FALL_ATOMS[1], FALL_ATOMS[2] % (8 + off)]
TOB_OTHER_READY = ([NG("ED#E2Tob", v) for v in (1, 3, 5, 7, 9, 11, 13)] + [NG("ED#E2TobRom", v) for v in (1, 3, 5, 7, 9)]
                   + [NG("ED#E2Verdict", 1)] + [NG("ED#E2Caravan", v) for v in (4, 6, 7)] + [NG("ED#E2TobCar", 1)])
STARTERS = ("StartDialogNoSet(Player1)", "StartDialogueNoSet(Player1)")
def is_start(x): return any(t in x for t in STARTERS)   # also ActionOverride("ED#LANC",StartDialogueNoSet(Player1))

def tl(trig):
    """The atoms (lines) of a decompiled trigger."""
    return [l.strip() for l in trig.splitlines() if l.strip()]

def lance_guards(what, c):
    for n in SAFETY + TOB_OTHER_READY + ['AreaCheck("AR5000")']:
        if n not in c: fail(f"lance_gate: {what} lacks {n}")
    iso = "IS#ISOL" if off else "IS#I2"
    if {G("IS#MaturePending", 0), f'!InParty("{iso}")'} not in or_sets(c):
        fail(f"lance_gate: {what} has no OR(2) of IS#MaturePending 0 / Isolde not in the party")

def lance_blocks():
    bl = baf_blocks("ED#E225.baf")
    lead = [(i, c, a) for i, (c, a) in enumerate(bl) if any(is_start(x) for x in a) and G("ED#E2Lance", 0) in c]
    choice = [(i, c, a) for i, (c, a) in enumerate(bl) if any(is_start(x) for x in a) and G("ED#E2Lance", 1) in c]
    return bl, lead, choice

def lance_tob_j():
    js = tob_js()
    if not js:
        fail("lance_gate: no ToB join file was decompiled"); return None, None
    # Her lead and choice states are in the join file that holds the Lance
    # globals in a trigger (ED#E25J, or the merged ED#E2J on EET).
    for n in js:
        S = dstates(n)
        if any("ED#E2Lance" in st["trig"] for st in S.values()): return n, S
    fail("lance_gate: no state of her ToB join file is guarded by ED#E2Lance"); return None, None

def lance_variants():
    """The captain's two offers (romance, friendship or neutral) are mutually
    exclusive and cover every ED#E2RomActive value, and each has its own
    answers for the three plain replies."""
    L = dstates("ED#LANC")
    if L is None: return
    ch = [k for k, st in L.items() if G("ED#E2Lance", 1) in tl(st["trig"]) and G("ED#E2LanceFight", 2) in tl(st["trig"])]
    for v in (0, 1):
        on = [k for k in ch if ev(L[k]["trig"], {"ED#E2RomActive": v})]
        if len(on) != 1: fail(f"status_variants: the captain's offers at ED#E2RomActive {v}: {on or 'none'}, want exactly one")

def lance_kiss():
    jn, J = lance_tob_j()
    if J is None: return
    # The kiss: reply @8556 and her answer @8563 need her romance active, and no rivalry freeze.
    raw = (rd(jn + ".d") or "") + (rd("ED#LANC.d") or "")
    for r in ROMANCE_REPLIES_TOB:
        tx = tra_text(r)
        ms = [m for m in re.finditer(r'IF ~([^~]*)~ THEN REPLY #\d+ /\* ~(.*?)~ \*/', raw, re.S) if tx and tx in m.group(2)]
        if not ms: fail(f"romance_gate: no reply of {jn} or ED#LANC says @{r}")
        for m in ms:
            for n in (ROM, G("IS#RivFreeze", 0)):
                if n not in tl(m.group(1)): fail(f"romance_gate: the reply @{r} can be offered without {n}")
    for r in ROMANCE_STATES_TOB:
        for k in states_with(J, r, "romance_gate"):
            e = entries(J, k)
            if not e or any(ROM not in tl(t) or G("IS#RivFreeze", 0) not in tl(t) for t in e):
                fail(f"romance_gate: @{r} (state {k}) can be entered without ED#E2RomActive 1 and IS#RivFreeze 0")

def lance_gate():
    bl, lead, choice = lance_blocks()
    if not bl: return
    if len(lead) != 1: fail(f"lance_gate: {len(lead)} start blocks for ED#E2Lance 0, want 1 (the lead)")
    if len(choice) != 1: fail(f"lance_gate: {len(choice)} start blocks for ED#E2Lance 1, want 1 (the choice talk)")
    for i, c, a in lead:
        lance_guards("the lead", c)
        for n in (G("ED#E2Knight", 1), NG("ED#E2Quest", 3), G("Chapter", 8 + off), G("ED#E2Lance", 0), G("ED#E2LanceSpawned", 1),
                  G("MelissanYagaKillJob", 1), G("ED#E2KickedOut", 0), 'See("ED#LANC")'):
            if n not in c: fail(f"lance_gate: the lead lacks {n}")
        for f in fall_atoms():
            if "!" + f not in c: fail(f"lance_gate: the lead lacks !{f} (Saradush must stand)")
    for i, c, a in choice:
        lance_guards("the choice talk", c)
        for n in (G("ED#E2Lance", 1), G("ED#E2LanceFight", 2), G("ED#E2KickedOut", 0)):
            if n not in c: fail(f"lance_gate: the choice talk lacks {n}")
    # Both above the collector's lead raise, which is the first raise of act 3.
    col = [i for i, (c, a) in enumerate(bl) if 'SetGlobal("ED#E2TobCar","GLOBAL",1)' in a and 'RealGlobalTimerExpired("ED#E2TobTimer","GLOBAL")' in c]
    if not col: fail("lance_gate: the collector's lead raise was not found in ED#E225.baf")
    for i, c, a in lead + choice:
        if col and i > min(col): fail(f"lance_gate: a lance start block (#{i}) is below the collector's lead raise (#{min(col)})")
    # The dialogue.
    jn, J = lance_tob_j()
    if J is None: return
    op = [k for k, st in J.items() if G("ED#E2Lance", 0) in tl(st["trig"])]
    if len(op) != 1: fail(f"lance_gate: {len(op)} states of {jn} open on ED#E2Lance 0, want 1")
    else:
        st = J[op[0]]
        # The state carries the gate of its start block (a click on her opens
        # the first state whose trigger is true).
        need = [G("ED#E2Knight", 1), NG("ED#E2Quest", 3), G("Chapter", 8 + off), 'AreaCheck("AR5000")', G("ED#E2LanceSpawned", 1),
                G("MelissanYagaKillJob", 1), 'See("ED#LANC")', G("ED#MaturePending", 0), G("IS#RivFreeze", 0),
                NG("IS#RivTalk", 1), NG("IS#RivTalk", 2)] + ["!" + f for f in fall_atoms()]
        for n in need:
            if n not in tl(st["trig"]): fail(f"lance_gate: the lead state lacks {n} (a click on her would offer it)")
        sets = [re.findall(r'SetGlobal\("ED#E2Lance","GLOBAL",(\d)\)', x["do"]) for x in st["trans"]]
        if sorted(sum(sets, [])).count("1") < 2 or sorted(sum(sets, [])).count("3") < 1:
            fail(f"lance_gate: the lead's replies set Lance {sorted(sum(sets, []))}, want two ways to 1 (help, let her decide) and one refusal (3)")
        for x in st["trans"]:
            if len(re.findall(r'SetGlobal\("ED#E2Lance"', x["do"])) > 1: fail("lance_gate: a lead reply sets ED#E2Lance twice")
    L = dstates("ED#LANC")
    ch = [k for k, st in (L or {}).items() if G("ED#E2Lance", 1) in tl(st["trig"]) and G("ED#E2LanceFight", 2) in tl(st["trig"])]
    if len(ch) != 2: fail(f"lance_gate: {len(ch)} states of ED#LANC open on Lance 1 with Fight 2, want 2 (romance and friendship offers)")
    who = "ED#ELARA" if off else "ED#E2"
    for k in ch:
        for n in (f'IsValidForPartyDialogue("{who}")', G("ED#MaturePending", 0), G("IS#RivFreeze", 0), NG("IS#RivTalk", 1), NG("IS#RivTalk", 2)):
            if n not in tl(L[k]["trig"]): fail(f"lance_gate: the captain's offer (state {k}) lacks {n}")
    lance_variants()
    for n in ("ED#LANC", "ED#REFU"):
        if dstates(n) is None: fail(f"lance_gate: {n}.d was not decompiled")

def lance_close_paths():
    bl, lead, choice = lance_blocks()
    if not bl: return
    # Too late: Lance 1 plus any of the three fall signals sets 4 and closes.
    falls = [(c, a) for c, a in bl if 'SetGlobal("ED#E2Lance","GLOBAL",4)' in a]
    if len(falls) != 2: fail(f"lance_close_paths: {len(falls)} blocks of ED#E225 set ED#E2Lance 4, want 2 (lead accepted, tableau only)")
    for c, a in falls:
        if set(fall_atoms()) not in or_sets(c): fail(f"lance_close_paths: a too-late block has no OR(3) of the three fall signals {fall_atoms()}")
        gone = " ".join(a)
        for who in ("ED#REFU", "ED#LANC", "ED#LANK", "ED#LANS"):
            if f'ActionOverride("{who}",DestroySelf())' not in gone: fail(f"lance_close_paths: a too-late block does not destroy {who}")
        if G("ED#E2Lance", 1) in c:
            if not any(x.startswith("EraseJournalEntry(") for x in a) or not any(x.startswith("AddJournalEntry(") and "QUEST_DONE" in x for x in a):
                fail("lance_close_paths: the too-late block (lead accepted) does not erase the open entry and add a closing one")
        elif G("ED#E2Lance", 0) not in c or G("ED#E2LanceSpawned", 1) not in c:
            fail("lance_close_paths: the other too-late block needs ED#E2Lance 0 and ED#E2LanceSpawned 1")
    if not any(G("ED#E2Lance", 1) in c for c, a in falls): fail("lance_close_paths: no too-late block for ED#E2Lance 1")
    # Won / refused, in her dialogue.
    jn, J = lance_tob_j()
    L = dstates("ED#LANC")
    if J is not None and L is not None:
        # Every transition of her file and the captain's that sets Lance 2 also
        # sets After 1 and gives the XP; there is one for each of urge, ask to
        # stay, leave it to her (and the romance reply).
        n2 = 0
        for S in (J, L):
            for k, st in S.items():
                for x in st["trans"]:
                    if 'SetGlobal("ED#E2Lance","GLOBAL",2)' in x["do"]:
                        n2 += 1
                        for n in ('SetGlobal("ED#E2LanceAfter","GLOBAL",1)', "AddexperienceParty("):
                            if n not in x["do"]: fail(f"lance_close_paths: a transition setting Lance 2 lacks {n}")
        if n2 < 3: fail(f"lance_close_paths: {n2} transitions set ED#E2Lance 2, want a reply for each of urge, ask to stay and leave it to her")
        lead = [k for k, st in J.items() if G("ED#E2Lance", 0) in tl(st["trig"])]
        if lead:
            refuse = [x for x in J[lead[0]]["trans"] if 'SetGlobal("ED#E2Lance","GLOBAL",3)' in x["do"]]
            if len(refuse) != 1: fail(f"lance_close_paths: {len(refuse)} lead replies set ED#E2Lance 3 (refuse), want 1")
    else:
        fail("lance_close_paths: her ToB join file or ED#LANC.d was not decompiled")
    # AR5000: win detection, map note, spawn latch.
    A = baf_blocks("AR5000.baf")
    win = [(c, a) for c, a in A if 'SetGlobal("ED#E2LanceFight","GLOBAL",2)' in a]
    if len(win) != 1: fail(f"lance_close_paths: {len(win)} blocks of AR5000 set ED#E2LanceFight 2, want 1")
    for c, a in win:
        if not any({'NumDeadGT("ED#LANS",5)', '!Exists("ED#LANS")'} == s for s in or_sets(c)):
            fail("lance_close_paths: the win block has no OR(2) of NumDeadGT(\"ED#LANS\",5) / !Exists(\"ED#LANS\")")
        for n in (G("ED#E2Lance", 1), G("ED#E2LanceSpawned", 1), G("ED#E2LanceFight", 1)):
            if n not in c: fail(f"lance_close_paths: the win block lacks {n}")
    sp = [(c, a) for c, a in A if 'SetGlobal("ED#E2LanceSpawned","GLOBAL",1)' in a]
    if len(sp) != 1: fail(f"lance_close_paths: {len(sp)} spawn blocks in AR5000, want 1")
    for c, a in sp:
        for n in [G("ED#E2Lance", 0), G("ED#E2LanceSpawned", 0), G("Chapter", 8 + off), G("MelissanYagaKillJob", 1), G("ED#E2Knight", 1), NG("ED#E2Quest", 3)] + ["!" + f for f in fall_atoms()]:
            if n not in c: fail(f"lance_close_paths: the spawn block lacks {n}")
        cc = [x for x in a if x.startswith("CreateCreature(")]
        if len(cc) < 13: fail(f"lance_close_paths: the spawn block creates {len(cc)} creatures, want 13 (captain, 2 knights, 4 refugees, 4 soldiers, 2 archers)")
    # The soldiers are held until the lead is accepted.
    M = baf_blocks("ED#LANM.baf")
    hold = [(c, a) for c, a in M if "NoAction()" in a and "Allegiance(Myself,NEUTRAL)" in c]
    turn = [(c, a) for c, a in M if "Enemy()" in a]
    if len(hold) != 1: fail("lance_close_paths: ED#LANM has no block that holds the neutral soldiers (NoAction)")
    for c, a in turn:
        if "Allegiance(Myself,NEUTRAL)" not in c or not any(G("ED#E2Lance", 1) in s_ for s_ in or_sets(c)): fail("lance_close_paths: the block that turns the soldiers hostile does not wait for ED#E2Lance 1 (or an attack)")
    if not turn: fail("lance_close_paths: ED#LANM never turns the soldiers hostile")
    # The creatures' scripts leave on 3 and 4 (never on 2: the lance walks out).
    for name in ("ED#LANF.baf", "ED#LANM.baf"):
        t = baf_blocks(name)
        if not t:
            continue
        for v in (3, 4):
            if not any(G("ED#E2Lance", v) in c and any(x in ("DestroySelf()", "EscapeAreaDestroy(10)") for x in a) for c, a in t):
                fail(f"lance_close_paths: {name} has no block that leaves on ED#E2Lance {v}")

def lance_old_save():
    # Every opening block needs Chapter == ch8 exactly; a save past Chapter 8
    # with ED#E2Lance 0 opens nothing and the only reader of a later chapter
    # needs Lance 1.
    for name in ("ED#E225.baf", "AR5000.baf"):
        for c, a in baf_blocks(name):
            # A block that needs the tableau (ED#E2LanceSpawned 1) cannot be
            # reached by a save that never had it: it exists only from Chapter 8.
            if G("ED#E2LanceSpawned", 1) in c and G("ED#E2Lance", 0) in c: continue
            if G("ED#E2Lance", 0) in c and any(is_start(x) or x.startswith("CreateCreature(") or x.startswith("SetGlobal(\"ED#E2Lance\"") for x in a):
                if G("Chapter", 8 + off) not in c: fail(f"lance_old_save: a block of {name} that opens the lance lacks {G('Chapter', 8 + off)}")
            if any(x.startswith("GlobalGT(\"Chapter\"") for x in c) and any("ED#E2Lance" in x for x in a) and G("ED#E2Lance", 1) not in c:
                fail(f"lance_old_save: a block of {name} reads a later chapter without ED#E2Lance 1")
    if rd("ED#E225.baf") is not None:
        A = baf_blocks("AR5000.baf")
        for c, a in A:
            if any(x.startswith("CreateCreature(") and "ED#" in x for x in a) and (G("Chapter", 8 + off) not in c or G("ED#E2Lance", 0) not in c):
                fail("lance_old_save: AR5000 creates lance creatures without Chapter 8 exactly and ED#E2Lance 0")


# =============================================================================
# tob_order, letter_old_save and the new talks' variants: Letters from Elturel
# (ToB) and the four new ToB talks
# =============================================================================
TOB_NEW_READY = [NG("ED#E2TobLetter", 3), NG("ED#E2LanceAfter", 1)] + [NG(f"ED#E2TobT{i}", 1) for i in (1, 2, 3, 4)]
TOB_TIMER = 'RealGlobalTimerExpired("ED#E2TobTimer","GLOBAL")'
RIV_GUARDS = [G("ED#MaturePending", 0), G("IS#RivFreeze", 0), NG("IS#RivTalk", 1), NG("IS#RivTalk", 2)]

def eltm_target():
    """The name of her ToB join file that the courier's dialogue goes to."""
    S = dstates("ED#ELTM")
    for st in (S or {}).values():
        for x in st["trans"]:
            if x["ext"] and x["ext"][0] in tob_js(): return x["ext"][0]
    return None

def join_of_talks():
    n = eltm_target()
    if n is None:
        for c in tob_js():
            S = dstates(c)
            if S and any("ED#E2TobT1" in st["trig"] for st in S.values()): n = c; break
    if n is None:
        fail("tob_order: no ToB join file holds the new talks (ED#ELTM.d goes nowhere?)"); return None, None
    return n, dstates(n)

def entered(jn, k):
    """Every trigger under which state K of JN can be entered: its own, and the
    transitions of any file that GOTO or EXTERN to it."""
    S = dstates(jn)
    out = [S[k]["trig"]] if S[k]["trig"].strip() else []
    for fn in sorted(os.listdir(d)):
        if not fn.endswith(".d"): continue
        T = dstates(fn[:-2])
        for st in (T or {}).values():
            for x in st["trans"]:
                if (fn[:-2] == jn and x["goto"] == k) or (x["ext"] and x["ext"] == (jn, k)):
                    out.append(x["trig"])
    return out

def variant_group(what, jn, S, refs, labels, domain, want=None):
    """The states that say REFS (one each) are entered under triggers that are
    exclusive and cover DOMAIN: exactly the labels WANT(A) says (default: one)."""
    ks = []
    for r in refs:
        h = states_with(S, r, what)
        if len(h) != 1:
            if h: fail(f"{what}: @{r} is said by {len(h)} states, want 1")
            return
        ks.append(h[0])
    ents = [entered(jn, k) for k in ks]
    for k, e, label in zip(ks, ents, labels):
        if not e: fail(f"{what}: the {label} state {k} is never entered")
        elif any(not x.strip() for x in e): fail(f"{what}: the {label} state {k} is entered unconditionally")
    if any(not e or any(not x.strip() for x in e) for e in ents): return
    for A in domain:
        on = [label for label, e in zip(labels, ents) if any(ev(x, A) for x in e)]
        exp = want(A) if want else None
        if exp is None:
            if len(on) != 1: fail(f"{what}: {on or 'no variant'} at {A}, want exactly one"); return
        elif sorted(on) != sorted(exp):
            fail(f"{what}: {on or 'no variant'} at {A}, want {exp or 'none'}"); return

def dom(**kw):
    """The cross product of the given variable ranges, as dicts."""
    out = [{}]
    for name, vals in kw.items():
        out = [dict(o, **{name.replace("__", "#"): v}) for o in out for v in vals]
    return out

def tob_variants():
    jn, S = join_of_talks()
    if S is None: return
    # T1: by ED#E2SoulStance (1 supportive, 2 cold, anything else).
    variant_group("status_variants (soul talk)", jn, S, (8231, 8232, 8233), ("supportive", "cold", "other"),
                  dom(ED__E2SoulStance=range(0, 4)))
    # T3: the lance only if ED#E2Lance 2.
    variant_group("status_variants (after the war)", jn, S, (8271, 8272), ("lance", "no lance"),
                  dom(ED__E2Lance=range(0, 5)),
                  want=lambda A: ["lance"] if A["ED#E2Lance"] == 2 else ["no lance"])
    # The aftermath: opening by Lance 2 or 3 (only with ED#E2LanceAfter 1); the
    # echo of the father's letter only if it was read (ED#E2TobLetter 2 or more).
    D = dom(ED__E2Lance=(2, 3), ED__E2LanceAfter=(1,), ED__E2TobLetter=range(0, 5))
    for pair, who in (((8209, 8210), "she stayed"), ((8218, 8219), "the player refused")):
        variant_group(f"status_variants (aftermath, {who})", jn, S, pair, ("father echo", "no echo"), D,
                      want=lambda A: ["father echo"] if A["ED#E2TobLetter"] >= 2 else ["no echo"])
    for ref, lance in ((8200, 2), (8211, 3)):
        variant_group("status_variants (aftermath opening)", jn, S, (ref,), ("opening",),
                      dom(ED__E2Lance=range(0, 5), ED__E2LanceAfter=range(0, 3)),
                      want=lambda A, lance=lance: ["opening"] if A["ED#E2Lance"] == lance and A["ED#E2LanceAfter"] == 1 else [])
    # The tone line: one of 1, 2, 3; none at 0 (she never wrote).
    tones = (8411, 8412, 8413)
    ks = [states_with(S, r, "status_variants (tone)") for r in tones]
    if all(len(h) == 1 for h in ks):
        ents = [entered(jn, h[0]) for h in ks]
        for v in range(0, 4):
            A = {"ED#E2LetterTone": v}
            on = [r for r, e in zip(tones, ents) if any(ev(x, A) for x in e)]
            if on != ([tones[v - 1]] if v else []):
                fail(f"status_variants (tone line): {on} at ED#E2LetterTone {v}")
    # The closing talk: friendship or romance, never both and never neither, at
    # IS#RivFreeze 0 (the only value the talk can start with). The T4 closing
    # reads the same predicate.
    for pair, what in (((8437, 8430), "the letter's closing talk"), ((8297, 8298), "the quiet talk")):
        variant_group(f"status_variants ({what})", jn, S, pair, ("romance", "friendship"),
                      dom(ED__E2RomActive=range(0, 4), IS__RivFreeze=(0,)),
                      want=lambda A: ["romance"] if A["ED#E2RomActive"] == 1 else ["friendship"])
    variant_group("status_variants (the quiet talk, a rivalry open)", jn, S, (8297, 8298), ("romance", "friendship"),
                  dom(ED__E2RomActive=range(0, 4), IS__RivFreeze=(1, 2)),
                  want=lambda A: ["friendship"])
    # After the reading: the romance variant (@8419) or the plain one (@8415).
    variant_group("status_variants (after the letter)", jn, S, (8419, 8415), ("romance", "friendship"),
                  dom(ED__E2RomActive=range(0, 4), IS__RivFreeze=(0, 1)),
                  want=lambda A: ["romance"] if A["ED#E2RomActive"] == 1 and A["IS#RivFreeze"] == 0 else ["friendship"])

def tob_order():
    bl = baf_blocks("ED#E225.baf")
    if not bl: return
    names = tob_js()
    iso = "IS#ISOL" if off else "IS#I2"
    iso_free = {G("IS#MaturePending", 0), f'!InParty("{iso}")'}
    ch8, ch9 = 8 + off, 9 + off
    def idx(pred): return [i for i, (c, a) in enumerate(bl) if pred(c, a)]
    def sets(var, v): return lambda c, a: f'SetGlobal("{var}","GLOBAL",{v})' in a
    def one(what, ix):
        if len(ix) != 1: fail(f"tob_order: {len(ix)} blocks for {what}, want 1"); return None
        return ix[0]
    def needs(what, c, atoms):
        for n in atoms:
            if n not in c: fail(f"tob_order: {what} lacks {n}")
        if iso_free not in or_sets(c): fail(f"tob_order: {what} has no OR(2) of IS#MaturePending 0 / Isolde not in the party")
    OTHER = TOB_OTHER_READY + TOB_NEW_READY
    # --- the courier
    sp = one("creating the courier", idx(lambda c, a: any(x.startswith('CreateCreatureObjectOffScreen("ED#ELTM"') for x in a)))
    if sp is not None:
        c, a = bl[sp]
        needs("the courier's spawn block", c, SAFETY + [TOB_TIMER, G("ED#E2TobLetter", 0), f'!GlobalGT("Chapter","GLOBAL",{ch9})', "AreaType(OUTDOOR)",
              NG("ED#E2Lance", 1), NG("ED#E2TobCar", 2), NG("ED#E2Aldric", 1), NG("ED#E2Aldric", 4)] + OTHER
              + [f'!AreaCheck("{x}")' for x in ("AR4500", "AR4000", "AR6200", "AR5000")])
        if G("ED#E2TobLetter", 1).replace("Global", "SetGlobal") not in a: fail("tob_order: the spawn block does not set ED#E2TobLetter 1")
        if not any(x.startswith('RealSetGlobalTimer("ED#E2TobTimer"') for x in a):
            fail("tob_order: the spawn block does not restart the talk timer (it would share a rest window with a collector beat)")
    # --- the lance blocks wait for the courier; the older raises for the new ready flags
    lead = idx(lambda c, a: any(is_start(x) for x in a) and G("ED#E2Lance", 0) in c)
    choice = idx(lambda c, a: any(is_start(x) for x in a) and G("ED#E2Lance", 1) in c)
    for i in lead + choice:
        if NG("ED#E2TobLetter", 1) not in bl[i][0]: fail(f"tob_order: lance block #{i} does not wait for the courier ({NG('ED#E2TobLetter', 1)})")
    for i in lead:
        if sp is not None and sp > i: fail("tob_order: the courier's spawn block is below the lance lead (the letter arrives first)")
    old = idx(lambda c, a: TOB_TIMER in c and any(x.startswith(("IncrementGlobal(\"ED#E2Tob", "SetGlobal(\"ED#E2Caravan\",\"GLOBAL\",7)", "SetGlobal(\"ED#E2TobCar\",\"GLOBAL\",1)")) for x in a))
    if len(old) < 8: fail(f"tob_order: only {len(old)} older raise blocks found, want at least 8")
    for i in old:
        for n in TOB_NEW_READY:
            if n not in bl[i][0]: fail(f"tob_order: older raise block #{i} does not wait for {n[1:]}")
    col = idx(lambda c, a: 'SetGlobal("ED#E2TobCar","GLOBAL",1)' in a and TOB_TIMER in c)
    for i in col:
        if NG("ED#E2TobLetter", 1) not in bl[i][0]: fail("tob_order: the collector's lead raise does not wait for the courier")
    # --- the queue
    LCLEAR = {G("ED#E2Lance", 2), G("ED#E2Lance", 3), G("ED#E2Lance", 4), f'GlobalGT("Chapter","GLOBAL",{ch8})', NG("ED#E2Knight", 1)}
    chain = [
        ("the aftermath raise (the player refused)", sets("ED#E2LanceAfter", 1), [G("ED#E2Lance", 3), G("ED#E2LanceAfter", 0)], []),
        ("T1 (soul)", sets("ED#E2TobT1", 1), [G("ED#E2TobT1", 0), NG("ED#E2LanceAfter", 1)],
         [{f'GlobalGT("ED#E2TobLetter","GLOBAL",1)', f'GlobalGT("Chapter","GLOBAL",{ch9})'}, LCLEAR, {NG("ED#E2Lance", 3), G("ED#E2LanceAfter", 2)}]),
        ("T2 (knight/fall)", sets("ED#E2TobT2", 1), [G("ED#E2TobT1", 2), G("ED#E2TobT2", 0)], []),
        ("T3 (after the war)", sets("ED#E2TobT3", 1), [G("ED#E2TobT2", 2), G("ED#E2TobT3", 0)], []),
        ("the letter's close", sets("ED#E2TobLetter", 3), [G("ED#E2TobLetter", 2), G("ED#E2TobT3", 2)], []),
        ("T4 (quiet)", sets("ED#E2TobT4", 1), [G("ED#E2TobT3", 2), G("ED#E2TobT4", 0), f'GlobalGT("Chapter","GLOBAL",{ch9})'],
         [{G("ED#E2TobLetter", 4), G("ED#E2TobLetter", 0)}]),
    ]
    at = []
    for what, pred, atoms, ors in chain:
        i = one(what, idx(pred))
        if i is None: at.append(None); continue
        at.append(i)
        c, a = bl[i]
        needs(f"the raise of {what}", c, SAFETY + [TOB_TIMER] + atoms + OTHER)
        for o in ors:
            if o not in or_sets(c): fail(f"tob_order: the raise of {what} has no OR of exactly {sorted(o)}")
        if any(x.startswith("StartDialog") for x in a): fail(f"tob_order: the raise of {what} starts a dialogue")
    if None not in at:
        if at != sorted(at): fail(f"tob_order: the raises are not in queue order (blocks {at})")
        if col and min(col) > at[0]: fail("tob_order: the new raises are above the collector's lead raise")
        talks = [i for i in old if any(x.startswith('IncrementGlobal("ED#E2Tob') for x in bl[i][1])]
        if talks and min(talks) < at[-1]: fail("tob_order: the new raises are below an older romance or friendship raise")
        for i in lead + choice:
            if i > min(at): fail("tob_order: a lance start block is below a new raise (Story B goes first)")
    # A timer that a path never sets is never "expired": no start block of the new
    # talks may use RealGlobalTimerExpired on ED#E2LanceBye (the refusal path, Lance 3,
    # does not set it); the aftermath must stay reachable there.
    # The lance lead's own timer (ED#E2LanceT) is set only inside the lead blocks, so the
    # same rule holds for it: tested only as !GlobalTimerNotExpired.
    for i, (c, a) in enumerate(bl):
        if not any(is_start(x) for x in a): continue
        for t in ("ED#E2LanceBye", "ED#E2LanceT"):
            for f in ("RealGlobalTimerExpired", "GlobalTimerExpired"):
                if any(x.startswith(f'{f}("{t}"') for x in c):
                    fail(f"tob_order: start block #{i} uses {f} on {t}, which can be unset (use !{f.replace('Expired', 'NotExpired')})")
    # --- the aftermath arms a timer and starts; the new talks start
    arm = one("arming the aftermath timer", idx(lambda c, a: G("ED#E2Lance", 2) in c and G("ED#E2LanceAfter", 1) in c and any(x.startswith('RealSetGlobalTimer("ED#E2TobTimer"') for x in a)))
    st_af = one("starting the aftermath", idx(lambda c, a: any(is_start(x) for x in a) and G("ED#E2LanceAfter", 1) in c))
    if st_af is not None:
        c, a = bl[st_af]
        needs("the aftermath start block", c, SAFETY + [G("ED#E2LanceAfter", 1), TOB_TIMER, '!RealGlobalTimerNotExpired("ED#E2LanceBye","GLOBAL")', '!AreaCheck("AR5000")'] + TOB_OTHER_READY
              + [n for n in TOB_NEW_READY if n != NG("ED#E2LanceAfter", 1)])
        if {G("ED#E2Lance", 2), G("ED#E2Lance", 3)} not in or_sets(c): fail("tob_order: the aftermath start block has no OR of Lance 2 and 3")
    st_new = one("starting the new talks", idx(lambda c, a: any(is_start(x) for x in a) and G("ED#E2TobT1", 1) in sum([list(s) for s in or_sets(c)], [])))
    if st_new is not None:
        c, a = bl[st_new]
        needs("the new talks' start block", c, SAFETY + TOB_OTHER_READY)
        if {G("ED#E2TobLetter", 3)} | {G(f"ED#E2TobT{i}", 1) for i in (1, 2, 3, 4)} not in or_sets(c):
            fail("tob_order: the new talks' start block has no OR of the letter's close and T1-T4")
    # --- never ready while the lance lead can fire: simulate T1's raise
    if at and at[1] is not None:
        c = bl[at[1]][0]
        for lance in range(0, 5):
            for chapter in (ch8, ch9, ch9 + 1):
                for knight in (0, 1):
                    for quest in ((2, 3) if not knight else (2,)):
                        for letter in range(0, 5):
                            for after in range(0, 3):
                                A = {"ED#E2Lance": lance, "Chapter": chapter, "ED#E2Knight": knight, "ED#E2Quest": quest,
                                     "ED#E2TobLetter": letter, "ED#E2LanceAfter": after, "ED#E2TobT1": 0}
                                lead_can_fire = lance == 0 and knight == 1 and quest != 3 and chapter == ch8
                                if lead_can_fire and ev("\n".join(c), A):
                                    fail(f"tob_order: T1 can become ready while the lance lead can fire ({A})"); return
    # --- the dialogue
    jn, S = join_of_talks()
    if S is None: return
    for i in (1, 2, 3, 4):
        flag = f"ED#E2TobT{i}"
        op = [k for k, s in S.items() if G(flag, 1) in tl(s["trig"])]
        if len(op) != 1: fail(f"tob_order: {len(op)} states of {jn} open on {flag} 1, want 1"); continue
        for n in RIV_GUARDS:
            if n not in tl(S[op[0]]["trig"]): fail(f"tob_order: the opening state of {flag} lacks {n} (a click on her would offer it early)")
        reps = [x for s in S.values() for x in s["trans"] if f'SetGlobal("{flag}","GLOBAL",2)' in x["do"]]
        if len(reps) < 3: fail(f"tob_order: {len(reps)} replies set {flag} to 2, want at least 3")
        for x in reps:
            if 'RealSetGlobalTimer("ED#E2TobTimer"' not in x["do"]: fail(f"tob_order: a reply of {flag} does not restart the talk timer")
        for fn in sorted(os.listdir(d)):
            if fn.endswith(".d") and re.search(r'SetGlobal\("' + flag + r'","GLOBAL",1\)', rd(fn)): fail(f"tob_order: {fn} sets {flag} to 1 (only ED#E225 raises it)")
    for what, var, val, nmin in (("the aftermath", "ED#E2LanceAfter", 2, 4), ("the letter's close", "ED#E2TobLetter", 4, 6)):
        reps = [x for s in S.values() for x in s["trans"] if f'SetGlobal("{var}","GLOBAL",{val})' in x["do"]]
        if len(reps) < nmin: fail(f"tob_order: {len(reps)} replies set {var} to {val} ({what}), want at least {nmin}")
        for x in reps:
            if 'RealSetGlobalTimer("ED#E2TobTimer"' not in x["do"]: fail(f"tob_order: a reply of {what} does not restart the talk timer")
    for var, v in (("ED#E2LanceAfter", 1), ("ED#E2TobLetter", 3)):
        op = [k for k, s in S.items() if G(var, v) in tl(s["trig"])]
        if len(op) != 2:
            fail(f"tob_order: {len(op)} states of {jn} open on {var} {v}, want 2")
        for k in op:
            for n in RIV_GUARDS:
                if n not in tl(S[k]["trig"]): fail(f"tob_order: an opening state of {var} {v} lacks {n}")
    # Romance lines of the aftermath, T3 and T4 and the letter are covered by romance_gate.
    # The courier's dialogue.
    L = dstates("ED#ELTM")
    if L is None: fail("tob_order: ED#ELTM.d was not decompiled"); return
    op = [k for k, s in L.items() if G("ED#E2TobLetter", 1) in tl(s["trig"])]
    if len(op) != 1: fail(f"tob_order: {len(op)} states of ED#ELTM open on ED#E2TobLetter 1, want 1"); return
    for n in RIV_GUARDS + [f'IsValidForPartyDialogue("{"ED#ELARA" if off else "ED#E2"}")']:
        if n not in tl(L[op[0]]["trig"]): fail(f"tob_order: the courier's opening state lacks {n}")
    openers = [h for r in (8404, 8405) for h in states_with(S, r, "tob_order (the courier's exits)")]
    ends = [x for k, s in L.items() for x in s["trans"] if x["ext"] and x["ext"][0] == jn and x["ext"][1] in openers]
    if len(ends) != 2: fail(f"tob_order: the courier's talk has {len(ends)} exits to her join file, want 2 (she wrote, first word)")
    for x in ends:
        if 'SetGlobal("ED#E2TobLetter","GLOBAL",2)' not in x["do"] or 'RealSetGlobalTimer("ED#E2TobTimer"' not in x["do"]:
            fail(f"tob_order: an exit of the courier's talk does not set ED#E2TobLetter 2 and restart the timer ({x['do']})")
    # The courier's script: starts the talk, leaves.
    E = baf_blocks("ED#ELTM.baf")
    if E:
        starts = [(c, a) for c, a in E if any(is_start(x) for x in a)]
        if len(starts) != 1: fail(f"tob_order: ED#ELTM.baf has {len(starts)} start blocks, want 1")
        for c, a in starts:
            for n in RIV_GUARDS + [G("ED#E2TobLetter", 1), "CombatCounter(0)", "!See([ENEMY])", G("ED#MaturePending", 0)]:
                if n not in c: fail(f"tob_order: the courier's start block lacks {n}")
            if {G("IS#MaturePending", 0), f'!InParty("{"IS#ISOL" if off else "IS#I2"}")'} not in or_sets(c):
                fail("tob_order: the courier's start block has no OR(2) of IS#MaturePending 0 / Isolde not in the party")
        if not any(("EscapeArea()" in a or "DestroySelf()" in a) for c, a in E): fail("tob_order: the courier never leaves (ED#ELTM.baf)")

def letter_old_save():
    bl = baf_blocks("ED#E225.baf")
    if not bl: return
    ch9 = 9 + off
    nine = [(i, c, a) for i, (c, a) in enumerate(bl) if 'SetGlobal("ED#E2Letter","GLOBAL",9)' in a]
    if len(nine) != 1: fail(f"letter_old_save: {len(nine)} blocks of ED#E225 set ED#E2Letter 9, want 1")
    for i, c, a in nine:
        if {G("ED#E2Letter", 0), G("ED#E2Letter", 1)} not in or_sets(c): fail("letter_old_save: the block that sets ED#E2Letter 9 has no OR of Letter 0 and 1")
        if "InParty(Myself)" not in c: fail("letter_old_save: the block that sets ED#E2Letter 9 lacks InParty(Myself)")
    others = [i for i, (c, a) in enumerate(bl) if any(x.startswith('SetGlobal("ED#E2Letter"') for x in a) and 'SetGlobal("ED#E2Letter","GLOBAL",9)' not in a]
    if others: fail("letter_old_save: ED#E225 sets ED#E2Letter to something else than 9")
    # The courier needs Chapter 8 or 9; a lost courier and Chapter 10 reset the track.
    sp = [(c, a) for c, a in bl if any(x.startswith('CreateCreatureObjectOffScreen("ED#ELTM"') for x in a)]
    for c, a in sp:
        if f'!GlobalGT("Chapter","GLOBAL",{ch9})' not in c: fail("letter_old_save: the courier can be spawned after Chapter 9")
    reset = [(c, a) for c, a in bl if 'SetGlobal("ED#E2TobLetter","GLOBAL",0)' in a]
    if not any(G("ED#E2TobLetter", 1) in c and '!InMyArea("ED#ELTM")' in c and 'RealGlobalTimerExpired("ED#E2TobLetterT","GLOBAL")' in c for c, a in reset):
        fail("letter_old_save: no block resets ED#E2TobLetter 1 to 0 when the courier is gone")
    if not any(G("ED#E2TobLetter", 1) in c and f'GlobalGT("Chapter","GLOBAL",{ch9})' in c for c, a in reset):
        fail("letter_old_save: no block resets ED#E2TobLetter 1 to 0 in Chapter 10")
    E = baf_blocks("ED#ELTM.baf")
    if E and not any(f'GlobalGT("Chapter","GLOBAL",{ch9})' in sum([list(s) for s in or_sets(c)], []) and any("EscapeArea()" in x for x in a) for c, a in E):
        fail("letter_old_save: the courier does not leave in Chapter 10")
    # The two openings: she wrote (ED#E2Letter 2 or 3), first word in years (the rest).
    jn, S = join_of_talks()
    if S is None: return
    variant_group("letter_old_save (opening)", jn, S, (8404, 8405), ("she wrote", "first word"),
                  dom(ED__E2Letter=(0, 1, 2, 3, 9)),
                  want=lambda A: ["she wrote"] if A["ED#E2Letter"] in (2, 3) else ["first word"])
    # A reply that refers to her letter only sits in the "she wrote" opening and the tone lines.
    t0 = tra_text(8405) or ""
    if re.search(r"\b(wrote to him|my letter|I sent)\b", t0): fail("letter_old_save: the first-word opening refers to a letter she sent")

if sys.argv[1] == "targets":
    # The vanilla dialogues the interjections hang on, one per line (the shell
    # checks decompile these from the installed game).
    # SoA targets, then the ToB ones and the ToB banter files (the shell checks
    # copy each from override/ and decompile it next to ED#E2J.d).
    print("\n".join(sorted({r[1] for r in REACTIONS_SOA} | {r[1] for r in REACTIONS_TOB} | {b[2] for b in BANTERS_TOB} | {"ED#LANC", "ED#REFU", "ED#ELTM"})))
    sys.exit(0)
for c in which:
    {"reactions": reactions, "status_variants": status_variants, "romance_gate": romance_gate, "banters": banters, "letter_gate": letter_gate,
     "lance_gate": lance_gate, "lance_close_paths": lance_close_paths, "lance_old_save": lance_old_save,
     "tob_order": tob_order, "letter_old_save": letter_old_save}[c]()
for b in bad:
    print("check:", b)
sys.exit(1 if bad else 0)
