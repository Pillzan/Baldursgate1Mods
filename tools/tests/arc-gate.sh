# Sourced by bg2-checks.sh, eet-checks.sh and sod-checks.sh: the life-arc
# counter ED#Arc (DEVELOPMENT.md, globals table). Stage floors raise the counter
# only: one block per floor, GlobalLT("ED#Arc","GLOBAL",S) leading to a single
# SetGlobal("ED#Arc","GLOBAL",S) with no Continue(). Each function prints
# "check: ..." and returns non-zero on failure.

# arc_floor FILE VALUE REQUIRED...: exactly one block of the decompiled .baf
# FILE is the floor for VALUE (a GlobalLT line, one SetGlobal of ED#Arc to
# VALUE, no Continue()) and contains each REQUIRED string.
arc_floor() {
  af_file=$1; af_val=$2; shift 2
  [ -f "$af_file" ] || { echo "check: ED#Arc floor $af_val: $af_file was not decompiled"; return 1; }
  /usr/bin/awk -v v="$af_val" -v req="$(printf '%s\t' "$@")" '
    BEGIN { nr = split(req, r, "\t"); if (r[nr] == "") nr-- }
    /^IF/ { blk = ""; nset = 0; cont = 0; lt = 0; for (i = 1; i <= nr; i++) got[i] = 0 }
    { t = $0; sub(/[ \t]*\/\/.*$/, "", t); gsub(/^[ \t]+|[ \t]+$/, "", t)
      if (t == "GlobalLT(\"ED#Arc\",\"GLOBAL\"," v ")") lt = 1
      if (index(t, "SetGlobal(\"ED#Arc\"")) { nset++; if (t == "SetGlobal(\"ED#Arc\",\"GLOBAL\"," v ")") ok = 1; else ok = 0 }
      if (index(t, "Continue()")) cont = 1
      for (i = 1; i <= nr; i++) if (index($0, r[i])) got[i] = 1 }
    /^END/ { good = lt && nset == 1 && ok && !cont; for (i = 1; i <= nr; i++) if (!got[i]) good = 0
             if (good) found++ }
    END { exit found == 1 ? 0 : 1 }' "$af_file" ||
    { echo "check: $(basename "$af_file"): no single ED#Arc floor $af_val block (GlobalLT, one SetGlobal, no Continue, with: $*)"; return 1; }
}

# arc_no_set FILE VALUE: nothing in FILE sets ED#Arc to VALUE.
arc_no_set() {
  ! /usr/bin/grep -qF "SetGlobal(\"ED#Arc\",\"GLOBAL\",$2)" "$1" ||
    { echo "check: $(basename "$1") sets ED#Arc to $2 (that floor belongs elsewhere)"; return 1; }
}

# arc_min_gate FILE.d MIN: no state or transition of the banter file reads an
# ED#Arc value below MIN (a banter of an earlier stage must not fire in a game
# whose arc starts at that game's floor).
arc_min_gate() {
  [ -f "$1" ] || { echo "check: ED#Arc gate: $1 was not decompiled"; return 1; }
  /usr/bin/awk -v min="$2" '
    { s = $0
      while (match(s, /Global(GT|LT)?\("ED#Arc","GLOBAL",-?[0-9]+\)/)) {
        m = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
        n = m; sub(/^.*,/, "", n); sub(/\)$/, "", n)
        if (m ~ /^Global\(/ && n + 0 < min) bad = 1
        if (m ~ /^GlobalGT\(/ && n + 1 < min) bad = 1
      } }
    END { exit bad }' "$1" ||
    { echo "check: $(basename "$1") has a state that fires with ED#Arc below $2"; return 1; }
}

# arc_player_states FILE.d START COUNT REQUIRED...: the positive check for arc
# banters with the player. For each i in 0..COUNT-1 the decompiled dialogue
# FILE has exactly one state whose trigger reads Global("ED#Arc","GLOBAL",START+i)
# and contains each REQUIRED string, and that state's own block (its transitions)
# has exactly one SetGlobal of ED#Arc, to START+i+1. (arc_min_gate only checks
# the ED#Arc reads that exist; this proves the four states themselves exist.)
arc_player_states() {
  aps_file=$1; aps_start=$2; aps_count=$3; shift 3
  [ -f "$aps_file" ] || { echo "check: ED#Arc states: $aps_file was not decompiled"; return 1; }
  APS_REQ=$(printf '%s\t' "$@") /usr/bin/perl -0777 -e '
    my ($start, $count) = @ARGV[0, 1]; my @req = grep { length } split /\t/, $ENV{APS_REQ};
    local $/; my $t = <STDIN>; my $bad = 0;
    my @states;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b(.*?)^END\b/mgs) { push @states, [$1, $2]; }
    for my $i (0 .. $count - 1) {
      my $v = $start + $i; my $n = $v + 1;
      my @m = grep { $_->[0] =~ /(?<!!)Global\("ED#Arc","GLOBAL",$v\)/ } @states;
      if (@m != 1) { print "check: ED#Arc $v: found " . scalar(@m) . " opening states, want 1\n"; $bad = 1; next }
      my ($trig, $body) = @{$m[0]};
      for my $r (@req) { next if index($trig, $r) >= 0; print "check: ED#Arc $v: trigger lacks $r\n"; $bad = 1 }
      my @sets = $body =~ /SetGlobal\("ED#Arc","GLOBAL",(-?\d+)\)/g;
      unless (@sets == 1 && $sets[0] == $n) { print "check: ED#Arc $v: state sets ED#Arc to (" . join(",", @sets) . "), want exactly $n\n"; $bad = 1 }
    }
    exit $bad' "$aps_start" "$aps_count" < "$aps_file" ||
    { echo "check: $(basename "$aps_file"): ED#Arc banter states $aps_start..$((aps_start + aps_count - 1)) are not all present and each raising by one"; return 1; }
}

# arc_open_free FILE.d: no opening state of the decompiled banter file FILE
# that reads ED#Arc also reads the romance (ED#E2RomActive) or the hearing
# (ED#E2Quest, ED#E2Redeemed, ED#E2Verdict): an arc banter must still play after a
# romance has ended or the rivalry is decided against her, and for a fallen
# or restored Elara. Variants belong inside the dialogue.
arc_open_free() {
  [ -f "$1" ] || { echo "check: arc openers: $1 was not decompiled"; return 1; }
  /usr/bin/perl -0777 -e '
    local $/; my $t = <STDIN>; my $bad = 0;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b/mg) {
      my $trig = $1;
      next unless $trig =~ /ED#Arc/;
      if ($trig =~ /ED#E2(?:RomActive|Quest|Redeemed|Verdict)/) { print "check: an arc banter opens on the romance or the hearing: ", join(" ", split /\s+/, $trig), "\n"; $bad = 1 } }
    exit $bad' < "$1" ||
    { echo "check: $(basename "$1"): an arc banter opener reads the romance or the hearing"; return 1; }
}

# arc_opener_has FILE.d GLOBAL REQUIRED...: the one opening state of the
# decompiled FILE whose trigger reads Global("ED#ArcB<GLOBAL>","GLOBAL",0) (a
# companion CHAIN) also contains each REQUIRED string in its trigger.
arc_opener_has() {
  aoh_file=$1; aoh_g=$2; shift 2
  [ -f "$aoh_file" ] || { echo "check: arc chain $aoh_g: $aoh_file was not decompiled"; return 1; }
  AOH_REQ=$(printf '%s\t' "$@") /usr/bin/perl -0777 -e '
    my $g = $ARGV[0]; my @req = grep { length } split /\t/, $ENV{AOH_REQ};
    local $/; my $t = <STDIN>; my $bad = 0; my $n = 0;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b/mg) {
      my $trig = $1; next unless index($trig, "Global(\"ED#ArcB$g\",\"GLOBAL\",0)") >= 0; $n++;
      for my $r (@req) { next if index($trig, $r) >= 0; print "check: chain ED#ArcB$g: trigger lacks $r\n"; $bad = 1 } }
    if ($n != 1) { print "check: chain ED#ArcB$g: found $n opening states, want 1\n"; $bad = 1 }
    exit $bad' "$aoh_g" < "$aoh_file" ||
    { echo "check: $(basename "$aoh_file"): the ED#ArcB$aoh_g chain opener is missing a required gate"; return 1; }
}

# arc_state_body_has FILE.d V STRING: the state of FILE whose trigger reads
# Global("ED#Arc","GLOBAL",V) has STRING in its own block (its actions).
arc_state_body_has() {
  [ -f "$1" ] || { echo "check: ED#Arc $2: $1 was not decompiled"; return 1; }
  ASB_STR=$3 /usr/bin/perl -0777 -e '
    my $v = $ARGV[0]; local $/; my $t = <STDIN>; my $ok = 0;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN\b(.*?)^END\b/mgs) {
      my ($trig, $body) = ($1, $2);
      next unless $trig =~ /(?<!!)Global\("ED#Arc","GLOBAL",$v\)/;
      $ok = 1 if index($body, $ENV{ASB_STR}) >= 0 }
    exit($ok ? 0 : 1)' "$2" < "$1" ||
    { echo "check: $(basename "$1"): the ED#Arc $2 banter does not contain $3"; return 1; }
}

# arc_hearing_variants FILE.d: stage 4 (ED#Arc 30) of the decompiled SoA
# banter file. The state that picks the hearing variant has one transition per
# case, all conditional (no fall-through default): fallen (ED#E2Quest 3), won
# with a hearing (ED#E2Quest 2, no one dead) and won without one (ED#E2Quest 2).
# The question about the Prelate is a reply gated on ED#E2PrelateDead 0.
arc_hearing_variants() {
  [ -f "$1" ] || { echo "check: stage 4 variants: $1 was not decompiled"; return 1; }
  /usr/bin/perl -0777 -e '
    local $/; my $t = <STDIN>; my $bad = 0; my @r;
    while ($t =~ /^IF ~~ THEN BEGIN\b(.*?)^END\b/mgs) { my $b = $1;
      next unless $b =~ /Global\("ED#E2Quest","GLOBAL",3\)/ && $b =~ /ED#E2PrelateDead/;
      push @r, $b }
    if (@r != 1) { print "check: stage 4: found " . scalar(@r) . " hearing-variant states, want 1\n"; $bad = 1 }
    else {
      my @tr = $r[0] =~ /^\s*IF ~(.*?)~ THEN GOTO/msg;
      if (@tr != 3) { print "check: stage 4: the variant state has " . scalar(@tr) . " transitions, want 3\n"; $bad = 1 }
      for my $x (@tr) { if ($x !~ /\S/) { print "check: stage 4: a variant transition has no condition (fall-through default)\n"; $bad = 1 } }
      my $won = grep { /Global\("ED#E2Quest","GLOBAL",2\)/ } @tr;
      if ($won != 2) { print "check: stage 4: want two transitions on ED#E2Quest 2 (hearing, no hearing), got $won\n"; $bad = 1 }
      my $dead = grep { /ED#E2AccuDead/ && /ED#E2PrelateDead/ } @tr;
      if ($dead != 1) { print "check: stage 4: the hearing variant must read ED#E2AccuDead and ED#E2PrelateDead\n"; $bad = 1 } }
    my $rep = 0;
    while ($t =~ /IF ~([^~]*)~ THEN REPLY/g) { $rep++ if $1 =~ /Global\("ED#E2PrelateDead","GLOBAL",0\)/ }
    if ($rep != 1) { print "check: stage 4: want one reply gated on ED#E2PrelateDead 0 (the Prelate question), got $rep\n"; $bad = 1 }
    exit $bad' < "$1" ||
    { echo "check: $(basename "$1"): stage 4 does not branch on whether a hearing was held"; return 1; }
}

# arc_exclusive_fallbacks FILE.d [REGEX]: in the decompiled dialogue FILE no state
# that branches on the romance, the rivalry or the hearing (a non-reply
# transition whose trigger reads ED#E2RomActive, IS#RivFreeze or ED#E2Quest)
# has an unconditional non-reply transition beside it (states with an EXTERN transition, which
# CHAINs generate, are left out). A conditional GOTO plus
# an unconditional fallback leaves both true at once; the fallback must carry
# the negation instead (for example OR(2) !Global("ED#E2RomActive","GLOBAL",1)
# !Global("IS#RivFreeze","GLOBAL",0)). REGEX (perl) replaces the default
# ED#E2RomActive|IS#RivFreeze|ED#E2Quest to narrow the check to one branch.
arc_exclusive_fallbacks() {
  [ -f "$1" ] || { echo "check: exclusive fallbacks: $1 was not decompiled"; return 1; }
  AEF_RE=${2:-} /usr/bin/perl -0777 -e '
    my $re = length($ENV{AEF_RE}) ? $ENV{AEF_RE} : q{ED#E2RomActive|IS#RivFreeze|ED#E2Quest};
    local $/; my $t = <STDIN>; my $bad = 0;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ )?~[^~]*~ THEN BEGIN\s+(\S+)\b(.*?)^END\b/mgs) {
      my ($name, $body) = ($1, $2); next if $body =~ /EXTERN/; my ($branch, $plain) = (0, 0);
      while ($body =~ /^\s*IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN (?!REPLY)([^\n]*)/mg) {
        my ($x, $rest) = ($1, $2);
        if ($x !~ /\S/) { $plain = 1 } elsif ($x =~ /$re/) { $branch = 1 } }
      if ($branch && $plain) { print "check: state $name branches on the romance, rivalry or hearing and also has an unconditional transition\n"; $bad = 1 } }
    exit $bad' < "$1" ||
    { echo "check: $(basename "$1"): a state has a conditional GOTO plus an unconditional fallback (both can be true)"; return 1; }
}

# arc_played_once DIR...: every ED#ArcB* played-once global that a decompiled
# dialogue (DIR/*.d, all given folders together) sets is set in exactly one place across all of them.
arc_played_once() {
  for apo_d in "$@"; do /usr/bin/grep -ho 'SetGlobal("ED#ArcB[A-Za-z0-9]*","GLOBAL",[0-9]*)' "$apo_d"/*.d 2>/dev/null; done |
    /usr/bin/sort | /usr/bin/uniq -c |
    /usr/bin/awk '$1 != 1 { print "check: " $2 " is set " $1 " times across the dialogues, want exactly once"; bad = 1 } END { exit bad }' ||
    { echo "check: an ED#ArcB* played-once global is not set in exactly one place"; return 1; }
}
