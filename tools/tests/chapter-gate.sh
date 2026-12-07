# Sourced by bg1-checks.sh and eet-checks.sh (not run on its own).
#
# BG1-only content must stop after chapter 7: on EET the party can return to BG1
# areas in SoD, SoA and ToB. Every talk raise block and talk start block of
# Elara's script, the spawn blocks of Elara and of Corvin Hask, and every BG1
# I_C_T transition must carry GlobalLT("CHAPTER","GLOBAL",8). The talk raise and
# start blocks must also carry Global("SOD_fromimport","GLOBAL",0): SoD begins
# in chapter 7, and BDSODTRN sets SOD_fromimport 1 (BG:EE with SoD and EET).
#
# Needs the caller's fail() and decompiled .baf and .d files.

# gate_blocks FILE.baf TEXT LABEL [GATE]: every IF..END block of FILE that
# contains TEXT (case-insensitive) must contain GATE (default: the chapter
# gate); at least one must match.
gate_blocks() {
  [ -f "$1" ] || { fail "$3: $1 was not decompiled"; return; }
  gate=${4:-'GlobalLT("CHAPTER","GLOBAL",8)'}
  r=$(/usr/bin/awk -v re="$2" -v gate="$gate" '
    function done_block() {
      if (inblk && index(tolower(blk), tolower(re)) > 0) { n++; if (index(tolower(blk), tolower(gate)) == 0) bad++ }
      inblk = 0; blk = ""
    }
    /^IF/ { done_block(); inblk = 1 }
    inblk { blk = blk $0 "\n" }
    /^END/ { done_block() }
    END { printf "%d %d\n", n, bad }' "$1")
  n=${r% *}; bad=${r#* }
  [ "$n" -gt 0 ] || fail "$3: no block contains $2 (nothing to check)"
  [ "$bad" = 0 ] || fail "$3: $bad of $n blocks lack $gate"
}

# gate_ict_transitions FILE...: the vanilla transition into ED#ELARJ holds the
# I_C_T trigger. Each of the eight BG1 interjections must be found, with the gate.
gate_ict_transitions() {
  r=$(perl -0777 -ne '
    while (/IF ~([^~]*)~\s*THEN DO ~SetGlobal\("(ED#Elara\w+)","GLOBAL",1\)/gi) {
      my ($t, $g) = ($1, lc $2); $seen{$g} = 1;
      $bad{$g} = 1 unless $t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i;
    }
    END { print scalar(keys %seen), " ", join(",", sort keys %bad), "\n" }' "$@" 2>&1)
  n=${r%% *}; bad=${r#* }
  [ "$n" = 8 ] || fail "I_C_T: found $n of 8 BG1 interjection transitions"
  [ -z "$bad" ] || fail "I_C_T transitions without GlobalLT(\"CHAPTER\",\"GLOBAL\",8): $bad"
}

# gate_all OUTDIR ELARA_SCRIPT_NAME SPAWN_BAF HASK_BAF: the whole set.
# OUTDIR holds ED#ELARA.baf and the decompiled interjected dialogues.
gate_all() {
  gate_blocks "$1/ED#ELARA.baf" 'IncrementGlobal("ED#ElaraTalk"' "ED#ELARA.BCS talk raise"
  gate_blocks "$1/ED#ELARA.baf" 'StartDialog' "ED#ELARA.BCS talk start"
  gate_blocks "$1/ED#ELARA.baf" 'IncrementGlobal("ED#ElaraTalk"' "ED#ELARA.BCS talk raise" 'Global("SOD_fromimport","GLOBAL",0)'
  gate_blocks "$1/ED#ELARA.baf" 'StartDialog' "ED#ELARA.BCS talk start" 'Global("SOD_fromimport","GLOBAL",0)'
  gate_blocks "$2" 'CreateCreature("ED#ELARA"' "Elara spawn block"
  gate_blocks "$3" 'CreateCreature("ED#HASK"' "Hask spawn block"
  gate_ict_transitions "$1"/TARNES.d "$1"/BASSIL.d "$1"/BRAGE.d "$1"/MULAHE.d "$1"/TRANZI.d "$1"/DAVAEO.d $4
}

# gate_banters FILE...: Elara's eight BG1 banters (globals ED#ElaraB*, in
# ED#ELARB and the BG1 companions' banter files) must stop in SoD, as her talks
# do: each opening state carries GlobalLT("CHAPTER","GLOBAL",8) and
# Global("SOD_fromimport","GLOBAL",0). ED#ELARB is her banter file in SoD too
# (BDBANTER.2DA), and Imoen is in the party in SoD's prologue.
gate_banters() {
  r=$(perl -0777 -ne '
    while (/^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN/mg) {
      my $t = $1;
      next unless $t =~ /Global\("(ED#ElaraB\w+)","GLOBAL",0\)/i;
      my $g = lc $1; $seen{$g} = 1;
      $bad{$g} = 1 unless $t =~ /GlobalLT\("CHAPTER","GLOBAL",8\)/i && $t =~ /Global\("SOD_fromimport","GLOBAL",0\)/i;
    }
    END { print scalar(keys %seen), " ", join(",", sort keys %bad), "\n" }' "$@" 2>&1)
  n=${r%% *}; bad=${r#* }
  [ "$n" = 8 ] || fail "BG1 banters: found $n of 8 opening states"
  [ -z "$bad" ] || fail "BG1 banters without GlobalLT(\"CHAPTER\",\"GLOBAL\",8) and Global(\"SOD_fromimport\",\"GLOBAL\",0): $bad"
}
