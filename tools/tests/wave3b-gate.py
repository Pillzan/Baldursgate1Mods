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
#    ED#E2RomActive 1 (empty until a later task adds its romance lines).
import os, re, sys

here = os.path.dirname(os.path.abspath(__file__))
repo = os.path.dirname(os.path.dirname(here))
CHECKS = ("reactions", "status_variants", "romance_gate", "banters")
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
# Strings of lines that need ED#E2RomActive 1.
ROMANCE_REFS = []
ROM = 'Global("ED#E2RomActive","GLOBAL",1)'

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
def reactions():
    J = dstates("ED#E2J")
    if J is None:
        fail("reactions: ED#E2J.d was not decompiled"); return
    ns = [r[0] for r in REACTIONS_SOA]
    if ns != list(range(1, 22)): fail("reactions: REACTIONS_SOA is not 21 hooks numbered 1-21")
    if sum(r[4] == "main" for r in REACTIONS_SOA) != 10 or sum(r[4] == "side" for r in REACTIONS_SOA) != 11:
        fail("reactions: want 10 main-plot and 11 side-quest hooks")
    seen_at = {}
    for n, f, s, ref, grp in REACTIONS_SOA:
        what = f"reaction {n} ({f} {s})"
        if not 7500 <= ref <= 7699: fail(f"{what}: first line @{ref} is outside @7500-@7699")
        if (f, s) in seen_at: fail(f"{what}: the state is also hooked by reaction {seen_at[(f, s)]}")
        seen_at[(f, s)] = n
        if (f, s) in FORBIDDEN_SOA:
            fail(f"{what}: the state is already hooked by Isolde or Elara")
        for (g, t) in ISOLDE_SOA:
            if g == f and abs(t - s) <= 2:
                fail(f"{what}: within 2 states of Isolde's hook {g} {t}")
        if (f, s) in ISOLDE_NEXT:
            fail(f"{what}: the state is entered directly from an Isolde hook (back to back)")
        S = dstates(f)
        if S is None:
            fail(f"{what}: {f}.d was not decompiled"); continue
        if s not in S:
            fail(f"{what}: {f}.d has no state {s}"); continue
        for x in S[s]["trans"]:
            tgt = x["ext"] if x["ext"] else (f, x["goto"]) if x["goto"] is not None else None
            if tgt in set(ISOLDE_SOA):
                fail(f"{what}: the state leads directly into Isolde's hook {tgt[0]} {tgt[1]}")
        g0 = f'Global("ED#E2RX{n}","GLOBAL",0)'
        g1 = f'SetGlobal("ED#E2RX{n}","GLOBAL",1)'
        entering = [t for t in S[s]["trans"] if g0 in t["trig"]]
        if len(entering) != 1:
            fail(f"{what}: {len(entering)} transitions are guarded by {g0}, want 1"); continue
        t = entering[0]
        if g1 not in t["do"]:
            fail(f"{what}: the entering transition does not set ED#E2RX{n} to 1")
        if "IsValidForPartyDialogue(" not in t["trig"]:
            fail(f"{what}: the entering transition does not check IsValidForPartyDialogue")
        sets = [(k, i) for k, st in S.items() for i, x in enumerate(st["trans"]) if f'"ED#E2RX{n}","GLOBAL",1)' in x["do"]]
        if len(sets) != 1:
            fail(f"{what}: ED#E2RX{n} is set in {len(sets)} transitions of {f}, want 1")
        if t["ext"] is None or t["ext"][0] != "ED#E2J":
            fail(f"{what}: the entering transition does not go to ED#E2J"); continue
        k = t["ext"][1]
        tx = tra_text(ref)
        if tx is None: fail(f"{what}: @{ref} is not in any tra"); continue
        if k not in J or tx not in J[k]["say"]:
            fail(f"{what}: ED#E2J state {k} does not say @{ref}")
    # No hook set another one's global anywhere in DIR.
    for fn in sorted(os.listdir(d)):
        if not fn.endswith(".d"): continue
        t = open(os.path.join(d, fn), encoding="latin-1").read()
        for m in set(re.findall(r'SetGlobal\("ED#E2RX(\d+)","GLOBAL",1\)', t)):
            owner = [r for r in REACTIONS_SOA if r[0] == int(m)]
            if owner and owner[0][1] + ".d" != fn and fn != "ED#E2J.d":
                fail(f"reactions: {fn} sets ED#E2RX{m}, which belongs to {owner[0][1]}")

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
    J = dstates("ED#E2J")
    if J is None:
        fail("status_variants: ED#E2J.d was not decompiled"); return
    for grp in STATUS_GROUPS:
        what, refs, redeemed = grp[:3]
        fname = grp[3] if len(grp) > 3 else None
        S = J if fname is None else dstates(fname)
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
            ent = [entries(J, k) if fname is None else entries_in(fname, k) for k in ks]
            for k, e, label in zip(ks, ent, ("knight", "fallen", "plain")):
                if not e:
                    fail(f"status_variants ({what}): the {label} state {k} is never entered")
                elif any(not t.strip() for t in e):
                    fail(f"status_variants ({what}): the {label} state {k} is entered unconditionally")
            if any(not e for e in ent) or any(not t.strip() for e in ent for t in e): continue
            for A in realistic(redeemed):
                on = [label for label, e in zip(("knight", "fallen", "plain"), ent) if any(ev(t, A) for t in e)]
                if len(on) != 1:
                    fail(f"status_variants ({what}): {on or 'no variant'} at {A}, want exactly one")
                    break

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

def banters():
    E2B = dstates("ED#E2B")
    if E2B is None:
        fail("banters: ED#E2B.d was not decompiled"); return
    if len(BANTERS) != 6: fail("banters: BANTERS is not six banters")
    files = {}
    def F(name):
        if name not in files: files[name] = dstates(name)
        return files[name]
    for suffix, script, opener, first, lines in BANTERS:
        what = f"banter {suffix}"
        flag = f"ED#E2B{suffix}"
        if not 7700 <= first <= 7849: fail(f"{what}: first line @{first} is outside @7700-@7849")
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
            if f'IsValidForPartyDialogue("{who}")' not in st["trig"]:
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
        for suffix, script, opener, first, lines in BANTERS:
            if f'SetGlobal("ED#E2B{suffix}"' in t and fn[:-2] != opener:
                fail(f"banter {suffix}: {fn} sets ED#E2B{suffix}, want only {opener}.d")

if sys.argv[1] == "targets":
    # The vanilla dialogues the interjections hang on, one per line (the shell
    # checks decompile these from the installed game).
    print("\n".join(sorted({r[1] for r in REACTIONS_SOA})))
    sys.exit(0)
for c in which:
    {"reactions": reactions, "status_variants": status_variants, "romance_gate": romance_gate, "banters": banters}[c]()
for b in bad:
    print("check:", b)
sys.exit(1 if bad else 0)
