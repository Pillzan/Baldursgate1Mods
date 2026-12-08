#!/bin/sh
# Structural checks of the optional "Mature romance scenes (18+)" component
# (ED_Elara component 4). Run against an installed game folder, for example
# as the check script of regress.sh:
#
#   tools/tests/regress.sh SRC_GAME REPO "1 2 4" OUT tools/tests/mature-checks.sh
#   tools/tests/regress.sh SRC_GAME REPO "1 2"   OUT tools/tests/mature-checks.sh
#
# The mode follows WeiDU.log:
#  - component 4 installed: both scenes exist (the offer after a rest, the
#    start, the three answers, the fade, the morning after), each behind the
#    arc, romance and rivalry gates, and the scene globals are never written
#    outside those states.
#  - component 4 not installed: no ED#Mature string anywhere in her scripts and
#    dialogues, so the base mod is byte-for-byte what it was without it.
#
# With ED_MATURE_CYCLE=1 the script then also runs the install cycle with
# tools/dev-install.sh in the same game folder (use a clone or a test
# installation, never a game you play): base install, checksums of her scripts
# and dialogues, install with component 4, uninstall component 4 alone, and
# the checksums must match the base ones. It leaves the folder with the base
# install (no component 4).
#
# Exit 0 = pass; otherwise prints "check: <reason>" lines and exits 1.
set -u

REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
GAME_DIR=${1:-}
[ -f "$GAME_DIR/chitin.key" ] || { echo "Usage: $0 GAME_DIR" >&2; exit 2; }
GAME_DIR=$(cd "$GAME_DIR" && pwd -P)
WEIDU="$REPO_DIR/tools/weidu/weidu"
FAILED=0
fail() { echo "check: $1"; FAILED=1; }

comp4_logged() { /usr/bin/grep -qi '^~ED_ELARA/ED_ELARA.TP2~ #[0-9]* #4 ' "$GAME_DIR/WeiDU.log" 2>/dev/null; }

# Her scripts and dialogues that component 4 patches, as far as they exist.
SCRIPTS="ED#E2.BCS ED#E225.BCS"
DIALOGS="ED#E2J.DLG ED#E25J.DLG"

sha() { [ -f "$GAME_DIR/override/$1" ] && shasum -a 1 "$GAME_DIR/override/$1" | cut -d' ' -f1 || echo absent; }

# --- not installed -----------------------------------------------------------
check_absent() {
  for f in $SCRIPTS $DIALOGS; do
    [ -f "$GAME_DIR/override/$f" ] || continue
    ! /usr/bin/grep -qa 'ED#Mature' "$GAME_DIR/override/$f" || fail "override/$f has an ED#Mature string without component 4"
  done
  # Nothing else in override/ carries them either (area scripts, other dialogues).
  hits=$(/usr/bin/grep -rla 'ED#Mature' "$GAME_DIR/override" 2>/dev/null | head -3)
  [ -z "$hits" ] || fail "ED#Mature found in override without component 4: $hits"
}

# --- installed ---------------------------------------------------------------
# A script block (IF ... END) of a decompiled .baf that contains every given
# fixed string.
block_all() { # FILE DESCRIPTION STRING...
  ba_file=$1; ba_desc=$2; shift 2
  BA_REQ=$(printf '%s\n' "$@") /usr/bin/perl -0777 -e '
    my @req = split /\n/, $ENV{BA_REQ}; local $/; my $t = <STDIN>; my $ok = 0;
    while ($t =~ /^IF\b(.*?)^END\b/msg) { my $b = $1; $b =~ s{[ \t]*//[^\n]*}{}g;
      my $all = 1; for my $r (@req) { $all = 0 unless index($b, $r) >= 0 } $ok = 1 if $all }
    exit($ok ? 0 : 1)' <"$ba_file" || fail "$ba_desc"
}

# The one state of a decompiled .d whose trigger contains TRIGGER-1 (the
# opening Global(...,1) line) and every GATE; its transitions hold the
# not-tonight and no answers.
ask_state() { # FILE DESCRIPTION N GATE...
  as_file=$1; as_desc=$2; as_n=$3; shift 3
  AS_REQ=$(printf '%s\n' "$@") /usr/bin/perl -0777 -e '
    my ($n) = @ARGV; my @req = split /\n/, $ENV{AS_REQ}; local $/; my $t = <STDIN>;
    my @m;
    while ($t =~ /^IF (?:WEIGHT #-?\d+ )?~([^~]*)~ THEN BEGIN\b(.*?)^END\b/msg) {
      push @m, [$1, $2] if index($1, "Global(\"ED#Mature$n\",\"GLOBAL\",1)") >= 0 }
    if (@m != 1) { print "check: $ARGV[1]: found " . scalar(@m) . " ask states, want 1\n"; exit 1 }
    my ($trig, $body) = @{$m[0]}; my $bad = 0;
    for my $r (@req) { next if index($trig, $r) >= 0; print "check: $ARGV[1]: trigger lacks $r\n"; $bad = 1 }
    for my $s ("SetGlobal(\"ED#Mature$n\",\"GLOBAL\",0)", "SetGlobal(\"ED#Mature$n\",\"GLOBAL\",3)") {
      next if index($body, $s) >= 0; print "check: $ARGV[1]: answers lack $s\n"; $bad = 1 }
    exit $bad' "$as_n" "$as_desc" <"$as_file" || FAILED=1
}

has() { /usr/bin/grep -qF "$2" "$1" || fail "$3"; }

check_installed() {
  WORK=$(mktemp -d)
  for x in chitin.key data lang; do ln -s "$GAME_DIR/$x" "$WORK/$x"; done
  mkdir "$WORK/out"
  TOB=0
  [ -f "$GAME_DIR/override/ED#E225.BCS" ] && [ -f "$GAME_DIR/override/ED#E25J.DLG" ] && TOB=1
  FILES="ED#E2.BCS ED#E2J.DLG"
  [ "$TOB" = 1 ] && FILES="$FILES ED#E225.BCS ED#E25J.DLG"
  for f in $FILES; do
    cp "$GAME_DIR/override/$f" "$WORK/out/" || { fail "override/$f missing"; return; }
  done
  (cd "$WORK" && "$WEIDU" --game . --use-lang en_US --noautoupdate --nofrom \
    $(for f in $FILES; do printf 'out/%s ' "$f"; done) --out out >/dev/null 2>&1 </dev/null)
  E2="$WORK/out/ED#E2.baf"; J="$WORK/out/ED#E2J.d"
  E225="$WORK/out/ED#E225.baf"; J25="$WORK/out/ED#E25J.d"
  for f in "$E2" "$J"; do [ -s "$f" ] || { fail "could not decompile $(basename "$f")"; return; }; done
  if [ -n "${ED_CHECK_KEEP:-}" ]; then
    mkdir -p "$ED_CHECK_KEEP" && cp "$WORK"/out/*.baf "$WORK"/out/*.d "$ED_CHECK_KEEP"/
  fi

  # Scene 1 (SoA, arc stage 5): offer after a rest, start on the next pass, the
  # morning after. Every one needs the arc, romance and rivalry gates; the
  # offer and the start also need romance talk 15 to have been played
  # (ED#E2Rom above 29; talk 14, the night, is 27) and SoA (the chapter).
  G1='GlobalGT("ED#Arc","GLOBAL",40)'
  GR='Global("ED#E2RomActive","GLOBAL",1)'
  GV='Global("IS#RivFreeze","GLOBAL",0)'
  GT='GlobalGT("ED#E2Rom","GLOBAL",29)'
  block_all "$E2" "ED#E2.BCS: no block that sets ED#Mature1 to 1 on PartyRested() behind the gates" \
    'PartyRested()' 'Global("ED#Mature1","GLOBAL",0)' 'SetGlobal("ED#Mature1","GLOBAL",1)' "$G1" "$GR" "$GV" "$GT"
  block_all "$E2" "ED#E2.BCS: no block that starts the dialogue for ED#Mature1 1 behind the gates" \
    'Global("ED#Mature1","GLOBAL",1)' 'StartDialogNoSet(Player1)' "$G1" "$GR" "$GV" "$GT"
  block_all "$E2" "ED#E2.BCS: no block that starts the morning after (ED#Mature1 2, ED#Mature1Morn 1)" \
    'Global("ED#Mature1","GLOBAL",2)' 'Global("ED#Mature1Morn","GLOBAL",1)' 'StartDialogNoSet(Player1)'
  ask_state "$J" "ED#E2J scene 1" 1 "$G1" "$GR" "$GV" "$GT"
  has "$J" 'SetGlobal("ED#Mature1","GLOBAL",2)' "ED#E2J: scene 1 never marks itself played"
  has "$J" 'FadeToColor' "ED#E2J: scene 1 has no fade"
  has "$J" 'Global("ED#Mature1Morn","GLOBAL",1)' "ED#E2J: no morning-after state for scene 1"

  # Scene 2 (ToB, arc stage 6): only where ToB is installed.
  if [ "$TOB" = 1 ]; then
    for f in "$E225" "$J25"; do [ -s "$f" ] || { fail "could not decompile $(basename "$f")"; return; }; done
    G2='GlobalGT("ED#Arc","GLOBAL",51)'
    GC='GlobalGT("Chapter","GLOBAL",'
    # IS#RivFreeze is 0 again when Isolde leaves the party, so the scene also needs
    # the rivalry not pending: her romance not active, or the choice made. Both are
    # 0 without her mod, which lets the scene play.
    GP1='!Global("IS#I2RomActive","GLOBAL",1)'
    GP2='!Global("IS#RivChoice","GLOBAL",0)'
    block_all "$E225" "ED#E225.BCS: no block that sets ED#Mature2 to 1 on PartyRested() behind the gates" \
      'PartyRested()' 'Global("ED#Mature2","GLOBAL",0)' 'SetGlobal("ED#Mature2","GLOBAL",1)' "$G2" "$GR" "$GV" "$GC" "$GP1" "$GP2"
    block_all "$E225" "ED#E225.BCS: no block that starts the dialogue for ED#Mature2 1 behind the gates" \
      'Global("ED#Mature2","GLOBAL",1)' 'StartDialogNoSet(Player1)' "$G2" "$GR" "$GV" "$GP1" "$GP2"
    block_all "$E225" "ED#E225.BCS: no block that starts the morning after (ED#Mature2 2, ED#Mature2Morn 1)" \
      'Global("ED#Mature2","GLOBAL",2)' 'Global("ED#Mature2Morn","GLOBAL",1)' 'StartDialogNoSet(Player1)'
    # On EET, EET_end merges the ToB join file into ED#E2J; the state is in one of the two.
    J2="$J25"; /usr/bin/grep -qF 'ED#Mature2' "$J25" || J2="$J"
    ask_state "$J2" "ED#E25J scene 2" 2 "$G2" "$GR" "$GV" "$GP1" "$GP2"
    has "$J2" 'SetGlobal("ED#Mature2","GLOBAL",2)' "ED#E25J: scene 2 never marks itself played"
    has "$J2" 'FadeToColor' "ED#E25J: scene 2 has no fade"
    has "$J2" 'Global("ED#Mature2Morn","GLOBAL",1)' "ED#E25J: no morning-after state for scene 2"
    # ToB script: the SoA scene must not fire there, so ED#Mature1 is only read
    # to be cleared; ED#E2.BCS must not offer scene 2.
    ! /usr/bin/grep -qF 'ED#Mature2' "$E2" || fail "ED#E2.BCS (SoA) mentions ED#Mature2"
  fi
  # The SoA offer must be limited to SoA (the script runs in ToB on EET too).
  block_all "$E2" "ED#E2.BCS: the scene 1 offer is not limited to Shadows of Amn (GlobalLT Chapter)" \
    'SetGlobal("ED#Mature1","GLOBAL",1)' 'GlobalLT("Chapter","GLOBAL",'
}

# --- source guard ------------------------------------------------------------
# Component 4 refuses to install after EET_end, as component 3 does (EET_end
# merges ED#E25J into ED#E2J, so scene 2 would go into a file nothing reads).
check_source() {
  /usr/bin/awk '/^BEGIN @37/ { s = 1 } s && /REQUIRE_PREDICATE/ && /EET_END/ && /@36/ { f = 1 } END { exit !f }' \
    "$REPO_DIR/ED_Elara/ED_Elara.tp2" || fail "ED_Elara.tp2: component 4 has no EET_end guard (REQUIRE_PREDICATE ... EET_END ... @36)"
}

# --- install cycle -----------------------------------------------------------
cycle() {
  INSTALL="$REPO_DIR/tools/dev-install.sh"
  "$INSTALL" "$GAME_DIR" reinstall >/dev/null 2>&1 || { fail "cycle: base install failed"; return; }
  check_absent
  BEFORE=$(for f in $SCRIPTS $DIALOGS; do echo "$f $(sha "$f")"; done)
  ED_MATURE=1 "$INSTALL" "$GAME_DIR" reinstall >/dev/null 2>&1 || { fail "cycle: install with component 4 failed"; return; }
  comp4_logged || { fail "cycle: component 4 is not in WeiDU.log after install"; return; }
  AFTER_INSTALL=$(for f in $SCRIPTS $DIALOGS; do echo "$f $(sha "$f")"; done)
  [ "$BEFORE" != "$AFTER_INSTALL" ] || fail "cycle: component 4 changed none of her scripts and dialogues"
  "$INSTALL" "$GAME_DIR" uninstall-mature >/dev/null 2>&1 || { fail "cycle: uninstalling component 4 failed"; return; }
  comp4_logged && fail "cycle: component 4 is still in WeiDU.log after uninstall"
  AFTER=$(for f in $SCRIPTS $DIALOGS; do echo "$f $(sha "$f")"; done)
  if [ "$BEFORE" != "$AFTER" ]; then
    echo "before:"; echo "$BEFORE"; echo "after:"; echo "$AFTER"
    fail "cycle: her scripts and dialogues differ after uninstalling component 4"
  fi
  check_absent
  echo "cycle: component 4 installed and removed; $(echo "$BEFORE" | wc -l | tr -d ' ') scripts and dialogues identical to the base install"
}

check_source
if comp4_logged; then
  check_installed
else
  check_absent
fi
[ -z "${WORK:-}" ] || rm -rf "$WORK"
if [ "${ED_MATURE_CYCLE:-}" = 1 ]; then
  cycle
fi
[ "$FAILED" = 0 ] && echo "mature-checks: PASS ($(comp4_logged && echo installed || echo "not installed"))"
exit $FAILED
