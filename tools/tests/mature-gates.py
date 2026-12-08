"""Verify the opt-in scenes in decompiled, installed BG2:EE or EET resources."""

from pathlib import Path
import re
import sys

directory = Path(sys.argv[1])
tob, eet, merged = map(int, sys.argv[2:])
soa_ids = (1, 3, 4, 5, 6, 7)
elara_gate = 'Global("ED#E2RomActive","GLOBAL",1)'
rivalry_gate = 'Global("IS#RivFreeze","GLOBAL",0)'
# The scenes are written for a male protagonist.
gender_gate = 'Gender(Player1,MALE)'
isolde_name = "IS#ISOL" if eet else "IS#I2"
isolde_gates = (
    'Global("IS#I2RomActive","GLOBAL",1)',
    f'InParty("{isolde_name}")',
    f'IsValidForPartyDialogue("{isolde_name}")',
)
chapter_offset = 12 if eet else 0
soa_gates = (
    f'GlobalGT("Chapter","GLOBAL",{chapter_offset})',
    f'GlobalLT("Chapter","GLOBAL",{8 + chapter_offset})',
)
tob_gates = (
    f'Global("Chapter","GLOBAL",{10 + chapter_offset})',
    'Global("ED#E2Stay","GLOBAL",1)',
    '!AreaCheck("AR6200")',
    '!Global("IS#I2RomActive","GLOBAL",1)',
    '!Global("IS#RivChoice","GLOBAL",0)',
)


def read(name):
    return (directory / name).read_text()


def expect(text, tokens, label):
    compact = re.sub(r'\s+', '', text).casefold()
    for token in tokens:
        assert re.sub(r'\s+', '', token).casefold() in compact, f"{label}: missing {token}"


def one(parts, marker):
    matched = [part for part in parts if marker in part]
    assert len(matched) == 1, (marker, len(matched))
    return matched[0]


def offers(script):
    return re.findall(r'^IF\b.*?^END\b', script, re.M | re.S)


def states(dialogue):
    pattern = r'^IF (?:WEIGHT #-?\d+ )?~(?P<trigger>.*?)~ THEN BEGIN (?P<id>\d+)\b(?P<body>.*?)^END\b'
    return {match["id"]: match for match in re.finditer(pattern, dialogue, re.M | re.S)}


def choice_reached(dialogue, job):
    by_id = states(dialogue)
    start, = (state for state in by_id.values() if job in state["trigger"])
    state = start
    seen = set()
    while state["body"].count(' REPLY #') <= 1:
        assert state["id"] not in seen, f"loop before the choice in state {state['id']}"
        seen.add(state["id"])
        target, = re.findall(r'GOTO (\d+)', state["body"])
        state = by_id[target]
    return start["trigger"], state["body"]


def verify_starts(script, label):
    starts = [block for block in offers(script)
              if 'StartDialogNoSet(Player1)' in block
              and re.search(r'(?<![!A-Za-z])Global\("ED#MaturePending","GLOBAL",[1-7]\)', block)]
    assert starts, f"{label}: no scene start"
    for block in starts:
        expect(block, [gender_gate], f"{label} scene start")


def verify_scene(number, script, dialogue, phase):
    job = f'Global("ED#MaturePending","GLOBAL",{number})'
    mark = f'SetGlobal("ED#MaturePending","GLOBAL",{number})'
    common = [elara_gate, rivalry_gate, *phase]
    if number == 7:
        common.extend(isolde_gates)
    queue = one(offers(script), mark)
    expect(queue, [*common, gender_gate, 'Global("ED#MaturePending","GLOBAL",0)',
                   f'GlobalLT("ED#Mature{number}","GLOBAL",2)'], f"scene {number} queue")
    if number != 2:
        expect(queue, ['PartyRested()'], f"scene {number} rest")
    trigger, choice = choice_reached(dialogue, job)
    expect(trigger, common, f"scene {number} dialogue")
    expect(choice, [f'SetGlobal("ED#Mature{number}","GLOBAL",2)',
                    f'SetGlobal("ED#Mature{number}","GLOBAL",3)',
                    'SetGlobal("ED#MaturePending","GLOBAL",0)'], f"scene {number} choice")
    if number in (4, 5, 6, 7):
        expect(trigger, ['AreaCheck("AR0406")', 'AreaCheck("AR0704")'], f"scene {number} inn")


soa_script, soa_dialogue = read("ED#E2.baf"), read("ED#E2J.d")
for scene in soa_ids:
    verify_scene(scene, soa_script, soa_dialogue, soa_gates)
group_start = one(
    [block for block in offers(soa_script)
     if 'StartDialogNoSet(Player1)' in block and '!Global("ED#MaturePending","GLOBAL",7)' not in block],
    'Global("ED#MaturePending","GLOBAL",7)',
)
expect(group_start, [elara_gate, *isolde_gates], "shared scene launch")
verify_starts(soa_script, "SoA")
assert len(re.findall(r'(?<![!A-Za-z])Global\("ED#MaturePending","GLOBAL",[1-7]\)', soa_dialogue)) == (7 if merged else 6)
if tob:
    tob_script = read("ED#E225.baf")
    tob_dialogue = soa_dialogue if merged else read("ED#E25J.d")
    verify_scene(2, tob_script, tob_dialogue, tob_gates)
    verify_starts(tob_script, "ToB")
    assert tob_dialogue.count('SetGlobal("ED#E2Stay","GLOBAL",1)') == 1
else:
    assert 'SetGlobal("ED#Mature2","GLOBAL",2)' not in soa_dialogue
print(f"Verified {len(soa_ids) + tob} compiled scenes ({'EET merged' if merged else 'BG2:EE'}).")
