#!/usr/bin/env python3
# SoA side of the BG1 flirt track (v0.7.0), read from decompiled dialogues.
# Run by bg2-checks.sh and eet-checks.sh; prints "check: <reason>" lines and
# exits 1 on failure.
#
#   soa-flirt-gate.py talk1 ED#E2J.d   friendship talk 1 offers exactly two
#       romance-start replies (ED#E2RomActive 1): the plain one with
#       !Global("ED#ElaraFlirtEnd","GLOBAL",1) and the BG1-aware one with
#       Global("ED#ElaraFlirtEnd","GLOBAL",1), both with ED#E2RomActive 0, so
#       only one of them is ever shown.
#   soa-flirt-gate.py reunion ED#E2.d  (EET only) the three reunion variants
#       (ED#EETParting below 2, 2, 3) each reach a line gated on
#       Global("ED#ElaraFlirtEnd","GLOBAL",1), with a plain path beside it.
import re
import sys

mode, path = sys.argv[1], sys.argv[2]
try:
    t = re.sub(r"\s+", " ", open(path, encoding="latin-1").read())
except OSError:
    print(f"check: SoA flirt: {path} was not decompiled")
    sys.exit(1)
FE = 'Global("ED#ElaraFlirtEnd","GLOBAL",1)'
bad = []
if mode == "talk1":
    reps = re.findall(r"IF ~([^~]*)~ THEN REPLY #\d+ /\*.*?\*/ DO ~([^~]*)~", t)
    rom = [tr for tr, do in reps if 'SetGlobal("ED#E2RomActive","GLOBAL",1)' in do]
    plain = [tr for tr in rom if "!" + FE in tr]
    flirt = [tr for tr in rom if FE in tr and "!" + FE not in tr]
    if len(rom) != 2 or len(plain) != 1 or len(flirt) != 1:
        bad.append(f"friendship talk 1: want one plain and one BG1-aware romance reply, found {len(rom)} ({len(plain)} plain, {len(flirt)} BG1-aware)")
    if not all('Global("ED#E2RomActive","GLOBAL",0)' in tr for tr in rom):
        bad.append("friendship talk 1: a romance reply lacks Global(\"ED#E2RomActive\",\"GLOBAL\",0)")
elif mode == "reunion":
    n_flirt = len(re.findall(r"IF ~ ?" + re.escape(FE) + r" ?~ THEN", t))
    n_plain = len(re.findall(r"IF ~ ?!" + re.escape(FE) + r" ?~ THEN", t))
    if n_flirt < 3 or n_plain != n_flirt:
        bad.append(f"reunion: want a BG1-flirt path and a plain path in each of the three variants, found {n_flirt} flirt and {n_plain} plain transitions")
else:
    sys.exit(f"usage: {sys.argv[0]} talk1|reunion FILE.d")
for b in bad:
    print("check: SoA flirt: " + b)
sys.exit(1 if bad else 0)
