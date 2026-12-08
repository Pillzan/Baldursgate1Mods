# Sourced by sod-checks.sh and eet-checks.sh (not run on its own).
#
# Siege of Dragonspear rejoin and dismissal (lib/sod.tpa): the rejoin blocks in
# the scripts of the two SoD areas, and the SoD states of ED#ELARP.
#
# Needs the caller's fail() and decompiled .baf and .d files.

# sod_move_block FILE.baf AREA GUARD VALUE: FILE has one IF..END block with the
# rejoin triggers, GUARD and the chapter 13 stop, whose actions MoveGlobal her
# to AREA and set ED#SoDMoved to VALUE.
sod_move_block() {
  [ -f "$1" ] || { fail "SoD rejoin block: $1 was not decompiled"; return; }
  /usr/bin/awk -v area="$2" -v guard="$3" -v value="$4" '
    function has(s) { return index(tolower(blk), tolower(s)) > 0 }
    /^IF/ { blk = "" }
    { blk = blk $0 "\n" }
    /^END/ {
      if (has("BeenInParty(\"ED#ELARA\")") && has("!InParty(\"ED#ELARA\")") &&
          has("!Dead(\"ED#ELARA\")") && has(guard) &&
          has("GlobalLT(\"CHAPTER\",\"GLOBAL\",13)") &&
          has("MoveGlobal(\"" area "\",\"ED#ELARA\",") &&
          has("SetGlobal(\"ED#SoDMoved\",\"GLOBAL\"," value ")")) found++
    }
    END { exit found == 1 ? 0 : 1 }' "$1" ||
    fail "$(basename "$1"): no single SoD rejoin block (MoveGlobal to $2, $3, ED#SoDMoved $4, CHAPTER < 13)"
}

# sod_dialogue FILE.d: ED#ELARP's SoD states.
#  - a reunion state (ED#SoDMet 0, CHAPTER above 7) offers JoinParty();
#  - the state that closes the rejoin from CHAPTER 13 has no JoinParty() and is
#    evaluated before every state that can lead to JoinParty();
#  - the chapter 8+ dismissal offers the camp of each bd_npc_camp_chapter
#    (2 BD1000, 3 BD7100, 4 BD3000) and moves her there;
#  - in chapter 12 in the SoD areas that close behind the party (BD4100,
#    BD4300, BD4400-BD4700) one earlier state refuses the dismissal: no reply,
#    one transition that rejoins her (JoinParty()), no MoveGlobal;
#  - the chapter 8+ dismissal moves her to BD3000 only at
#    bd_npc_camp_chapter 4 (chapter 10; from chapter 11 BD4000's NOTRAVEL
#    keeps the party from the camp).
sod_dialogue() {
  [ -f "$1" ] || { fail "ED#ELARP: $1 was not decompiled"; return; }
  r=$(perl -0777 -ne '
    # Each state: weight (trigger order), trigger, body up to the next state.
    my @st;
    while (/^IF (?:WEIGHT #(-?\d+) [^~]*)?~([^~]*)~ THEN BEGIN (\d+)(.*?)^END/msg) {
      push @st, { w => $1, t => $2, n => $3, b => $4 };
    }
    my %byn = map { $_->{n} => $_ } @st;
    # States reachable from a state by GOTO, and whether one joins the party.
    my %memo;
    sub joins { my ($n, $seen) = @_; my $s = $byn{$n} or return 0;
      return 1 if $s->{b} =~ /JoinParty\(\)/;
      for my $g ($s->{b} =~ /GOTO (\d+)/g) { next if $seen->{$g}++; return 1 if joins($g, $seen) }
      return 0 }
    my @trig = grep { $_->{t} =~ /\S/ } @st;
    my ($reunion) = grep { $_->{t} =~ /Global\("ED#SoDMet","GLOBAL",0\)/ && $_->{t} =~ /GlobalGT\("CHAPTER","GLOBAL",7\)/ && joins($_->{n}, {}) } @trig;
    my ($closed) = grep { $_->{t} =~ /^\s*GlobalGT\("CHAPTER","GLOBAL",12\)\s*$/ } @trig;
    print "reunion ", ($reunion ? "ok" : "missing"), "\n";
    if (!$closed) { print "closed missing\n"; exit }
    print "closed ", (joins($closed->{n}, {}) ? "joins" : "ok"), "\n";
    # Trigger order: WeiDU prints WEIGHT only when it differs from the state
    # order; without one, the weight is the state number.
    my $w = sub { defined $_[0]->{w} ? $_[0]->{w} : $_[0]->{n} };
    my @before = grep { $_ != $closed && $w->($_) <= $w->($closed) && joins($_->{n}, {}) } @trig;
    my ($march) = grep { $_->{t} =~ /Global\("ED#ElaraKickedOut","GLOBAL",0\)/ && $_->{t} =~ /GlobalGT\("CHAPTER","GLOBAL",7\)/ && $_->{t} !~ /AreaCheck/i } @trig;
    my $camps = "ok";
    for my $c ([2, "BD1000"], [3, "BD7100"], [4, "BD3000"]) {
      my ($n, $a) = @$c;
      my ($g) = $march ? $march->{b} =~ /IF ~\s*Global\("bd_npc_camp_chapter","GLOBAL",$n\)\s*!AreaCheck\("$a"\)\s*~ THEN REPLY #\d+[^\n]*GOTO (\d+)/i : ();
      $camps = "bad $a" unless defined $g && $byn{$g} && $byn{$g}{b} =~ /MoveGlobal\("$a",Myself,/i && $byn{$g}{b} =~ /SetGlobal\("ED#SoDMoved","GLOBAL",$n\)/;
    }
    print "camps $camps\n";
    print "order ", (@before ? "bad " . join(",", map { $_->{n} } @before) : "ok"), "\n";
    # Areas that close behind the party in chapter 12 (DEVELOPMENT.md, "SoD
    # areas that close behind the party"): one state for exactly these, with
    # CHAPTER > 11 (in chapters 10-11 the party comes back to BD4100/BD4300,
    # so "wait here" stays there), before the chapter 8+ dismissal. She
    # refuses to leave, as vanilla companions do in BD4700: no reply, every
    # transition rejoins her, nothing moves her (BD3000, the last camp, is out
    # of reach from chapter 11 on).
    my @shut = qw(BD4100 BD4300 BD4400 BD4500 BD4600 BD4601 BD4700);
    my @cs = grep { $_->{t} =~ /Global\("ED#ElaraKickedOut","GLOBAL",0\)/ && $_->{t} =~ /GlobalGT\("CHAPTER","GLOBAL",11\)/
                    && $_->{t} =~ /AreaCheck\(/i } @trig;
    my $shut = "ok";
    if (@cs != 1) { $shut = "want one closed-area dismissal state, found " . scalar(@cs) }
    else {
      my $c = $cs[0];
      my @got = sort map { uc } $c->{t} =~ /AreaCheck\("([^"]+)"\)/gi;
      my ($or) = $c->{t} =~ /OR\((\d+)\)/;
      $shut = "areas " . join(",", @got) unless join(",", @got) eq join(",", sort @shut) && defined $or && $or == @shut && $c->{t} !~ /!AreaCheck/i;
      $shut = "not before the chapter 8+ dismissal" if $shut eq "ok" && !($march && $w->($c) < $w->($march));
      my @tr = $c->{b} =~ /^\s*IF ~[^~]*~ THEN/mg;
      $shut = "a reply (she must refuse to leave)" if $shut eq "ok" && $c->{b} =~ /\bREPLY\b/;
      $shut = "want one transition, found " . scalar(@tr) if $shut eq "ok" && @tr != 1;
      $shut = "does not rejoin her (JoinParty() ... EXIT)" if $shut eq "ok" && $c->{b} !~ /JoinParty\(\)[^~]*~\s*EXIT/;
      $shut = "moves her" if $shut eq "ok" && $c->{b} =~ /MoveGlobal\(|GOTO/;
    }
    print "shut $shut\n";
    # BD3000 only at bd_npc_camp_chapter 4: from chapter 11 (5) the party
    # cannot travel back to the camp.
    my $c3 = "ok";
    if ($march) {
      while ($march->{b} =~ /IF ~([^~]*)~ THEN REPLY #\d+[^\n]*GOTO (\d+)/g) {
        my ($t, $g) = ($1, $2);
        next unless $byn{$g} && $byn{$g}{b} =~ /MoveGlobal\("BD3000"/i;
        $c3 = "BD3000 reply without bd_npc_camp_chapter 4" unless $t =~ /^\s*Global\("bd_npc_camp_chapter","GLOBAL",4\)/;
      }
    }
    print "camp3000 $c3\n";
  ' "$1")
  echo "$r" | grep -q '^reunion ok' || fail "ED#ELARP: no reunion state (ED#SoDMet 0, CHAPTER > 7) that offers JoinParty()"
  echo "$r" | grep -q '^closed ok' || fail "ED#ELARP: no chapter 13 state without JoinParty() ($(echo "$r" | grep '^closed'))"
  echo "$r" | grep -q '^camps ok' || fail "ED#ELARP: chapter 8+ dismissal does not send her to each camp ($(echo "$r" | grep '^camps'))"
  echo "$r" | grep -q '^camp3000 ok' || fail "ED#ELARP: chapter 8+ dismissal ($(echo "$r" | grep '^camp3000'))"
  echo "$r" | grep -q '^shut ok' || fail "ED#ELARP: dismissal in SoD areas that close behind the party ($(echo "$r" | grep '^shut'))"
  echo "$r" | grep -q '^closed missing' || echo "$r" | grep -q '^order ok' ||
    fail "ED#ELARP: states that can join are evaluated before the chapter 13 state ($(echo "$r" | grep '^order'))"
}

# sod_talks DIR JOIN: Elara's SoD banters and interjections (bg1/dlg/sod_banters.d,
# bg1/dlg/sod_interjections.d), read from the decompiled .d files in DIR.
# JOIN is the file her interjection lines are spoken from: ED#ELARJ, or ED#E2J
# once EET_end has merged her join files.
#  - BDCORWIB and BDGLINTB (the banter files BDBANTER.2DA names for Corwin and
#    Glint) each open a banter with her, with her lines in ED#ELARB;
#  - ED#ELARB opens one banter from chapter 8 with each of Voghiln, M'Khiin and
#    Corwin, with their lines in their SoD join files;
#  - BDDORNB and BDNEERAB (Dorn's and Neera's banter files, created by the mod
#    where missing) each open a banter with her (once, ED#SoDBDorn and
#    ED#SoDBNeera, SoD chapters 8 to 12 only, both can talk and see each
#    other), with her lines in ED#ELARB;
#  - ED#ELARB opens one banter with each of Rasaad, Minsc and Baeloth under the
#    same triggers (ED#SoDBRasaad, ED#SoDBMinsc, ED#SoDBBaeloth), with their
#    lines in their SoD join files: STYLE bd (BG:EE: BDRASAAJ, BDMINSCJ,
#    BDBAELOJ) or eet (RASAADJ, MINSCJ, BAELOTHJ), the third argument;
#  - each of the eleven SoD scenes (six from v0.9.0, five life-arc reactions: BDLIIA 2,
#    BDCAELAR 26 and 50, BDBENCE 55, BDHEPHER 19) has a transfer to JOIN guarded by
#    InParty("ED#ELARA") and IsValidForPartyDialogue("ED#ELARA").
sod_talks() {
  sod_style=${3:-bd}
  for b in BDCORWIB:CORWIN BDGLINTB:GLINT; do
    f=${b%%:*}; dv=${b#*:}
    if [ ! -f "$1/$f.d" ]; then fail "$f.DLG was not decompiled (missing?)"; continue; fi
    perl -0777 -ne '
      while (/^IF ~([^~]*)~ THEN BEGIN \S+(.*?)^END/msg) {
        my ($t, $b) = ($1, $2);
        exit 0 if $t =~ /IsValidForPartyDialogue\("ED#ELARA"\)/ && $b =~ /EXTERN ~ED#ELARB~/;
      }
      exit 1' "$1/$f.d" || fail "$f.DLG has no banter that opens with $dv and goes on in ED#ELARB"
  done
  if [ -f "$1/ED#ELARB.d" ]; then
    for c in VOGHILN:BDVOGHIJ MKHIIN:BDMKHIIJ CORWIN:BDCORWIJ; do
      dv=${c%%:*}; j=${c#*:}
      DV=$dv J=$j perl -0777 -ne '
        while (/^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN \S+(.*?)^END/msg) {
          my ($t, $b) = ($1, $2);
          exit 0 if $t =~ /GlobalGT\("CHAPTER","GLOBAL",7\)/ && $t =~ /IsValidForPartyDialogue\("$ENV{DV}"\)/i
                 && $b =~ /EXTERN ~$ENV{J}~/i;
        }
        exit 1' "$1/ED#ELARB.d" || fail "ED#ELARB.DLG has no chapter 8+ banter with $dv going on in $j"
    done
  else
    fail "ED#ELARB.DLG was not decompiled"
  fi
  # The banters with Dorn, Neera (they open) and Rasaad, Minsc, Baeloth (she opens).
  # Each plays once, in SoD chapters 8 to 12, when both can talk and see each other.
  for b in BDDORNB:DORN:Dorn BDNEERAB:NEERA:Neera; do
    f=${b%%:*}; r=${b#*:}; dv=${r%%:*}; n=${r#*:}
    if [ ! -f "$1/$f.d" ]; then fail "$f.DLG was not decompiled (missing?)"; continue; fi
    DV=$dv N=$n perl -0777 -ne '
      while (/^IF ~([^~]*)~ THEN BEGIN \S+(.*?)^END/msg) {
        my ($t, $b) = ($1, $2);
        next unless $t =~ /Global\("ED#SoDB$ENV{N}","GLOBAL",0\)/;
        exit 0 if $t =~ /IsValidForPartyDialogue\("ED#ELARA"\)/ && $t =~ /See\("ED#ELARA"\)/
               && $t =~ /IsValidForPartyDialogue\("$ENV{DV}"\)/ && $t =~ /See\("$ENV{DV}"\)/
               && $t =~ /GlobalGT\("CHAPTER","GLOBAL",7\)/ && $t =~ /GlobalLT\("CHAPTER","GLOBAL",13\)/
               && $b =~ /SetGlobal\("ED#SoDB$ENV{N}","GLOBAL",1\)/ && $b =~ /EXTERN ~ED#ELARB~/;
      }
      exit 1' "$1/$f.d" || fail "$f.DLG has no ED#SoDB$n banter from $dv (gated to CHAPTER 8-12, both valid and in sight) that goes on in ED#ELARB"
  done
  if [ -f "$1/ED#ELARB.d" ]; then
    if [ "$sod_style" = eet ]; then JR=RASAADJ; JM=MINSCJ; JB=BAELOTHJ; else JR=BDRASAAJ; JM=BDMINSCJ; JB=BDBAELOJ; fi
    for c in RASAAD:Rasaad:$JR MINSC:Minsc:$JM BAELOTH:Baeloth:$JB; do
      dv=${c%%:*}; r=${c#*:}; n=${r%%:*}; j=${r#*:}
      DV=$dv N=$n J=$j perl -0777 -ne '
        while (/^IF (?:WEIGHT #-?\d+ [^~]*)?~([^~]*)~ THEN BEGIN \S+(.*?)^END/msg) {
          my ($t, $b) = ($1, $2);
          next unless $t =~ /Global\("ED#SoDB$ENV{N}","GLOBAL",0\)/;
          exit 0 if $t =~ /IsValidForPartyDialogue\("ED#ELARA"\)/ && $t =~ /See\("ED#ELARA"\)/
                 && $t =~ /IsValidForPartyDialogue\("$ENV{DV}"\)/ && $t =~ /See\("$ENV{DV}"\)/
                 && $t =~ /GlobalGT\("CHAPTER","GLOBAL",7\)/ && $t =~ /GlobalLT\("CHAPTER","GLOBAL",13\)/
                 && $b =~ /SetGlobal\("ED#SoDB$ENV{N}","GLOBAL",1\)/ && $b =~ /EXTERN ~$ENV{J}~/i;
        }
        exit 1' "$1/ED#ELARB.d" || fail "ED#ELARB.DLG has no ED#SoDB$n banter with $dv (gated to CHAPTER 8-12, both valid and in sight) that goes on in $j"
    done
  fi
  for s in BDLIIA:9 BDBENCE:32 BDSTONEH:16 BDCAELAR:46 BDHEPHER:16 BDBENCE:68 BDLIIA:2 BDCAELAR:26 BDBENCE:55 BDCAELAR:50 BDHEPHER:19; do
    f=${s%%:*}; n=${s#*:}
    if [ ! -f "$1/$f.d" ]; then fail "$f.DLG was not decompiled"; continue; fi
    N=$n J=$2 perl -0777 -ne '
      /^IF ~[^~]*~ THEN BEGIN $ENV{N}\b[^\n]*\n(.*?)^END/ms or exit 1;
      my $b = $1;
      while ($b =~ /IF ~([^~]*)~ THEN (?:REPLY #\d+ \/\*.*?\*\/ )?(?:DO ~[^~]*~ )?EXTERN ~([^~]+)~/gs) {
        my ($t, $to) = ($1, $2);
        exit 0 if uc($to) eq uc($ENV{J}) && $t =~ /InParty\("ED#ELARA"\)/ && $t =~ /IsValidForPartyDialogue\("ED#ELARA"\)/;
      }
      exit 1' "$1/$f.d" || fail "$f.DLG state $n has no $2 interjection guarded by InParty(\"ED#ELARA\") and IsValidForPartyDialogue(\"ED#ELARA\")"
  done
}

# sod_flirt DIR JOIN: the SoD follow-up to the BG1 flirt track (v0.7.0,
# bg1/dlg/sod.d and bg1/dlg/sod_flirt.d). JOIN is her SoD join file (ED#ELARJ,
# or ED#E2J once EET_end has merged her join files).
#  - ED#ELARP has a reunion variant (ED#ElaraKickedOut 1, ED#ElaraFlirtEnd 1)
#    that sets ED#SoDFlirt 1, so a rejoined Elara does not also play the talk;
#  - JOIN has the in-party talk (ED#ElaraFlirtEnd 1, ED#SoDFlirt 0) and every
#    reply of it (at least two) sets ED#SoDFlirt 1;
#  - ED#ELARA.BCS starts it in SoD only: its start block carries
#    GlobalLT("CHAPTER","GLOBAL",13) and not the BG1 gate.
sod_flirt() {
  python3 -I - "$1/ED#ELARP.d" "$1/$2.d" "$1/ED#ELARA.baf" <<'EOT' || fail "SoD flirt: reunion variant, in-party talk or its start block missing or wrong"
import re, sys
def norm(p):
    try: return re.sub(r"\s+", " ", open(p, encoding="latin-1").read())
    except OSError: sys.exit(1)
p, j, b = norm(sys.argv[1]), norm(sys.argv[2]), open(sys.argv[3], encoding="latin-1").read()
def states(t):
    return re.findall(r"IF (?:WEIGHT #-?\d+ (?:/\*.*?\*/ )?)?~([^~]*)~ THEN BEGIN \S+ (.*?) END", t)
fe = r'(?<!!)Global\("ED#ElaraFlirtEnd","GLOBAL",1\)'
ok = any(re.search(fe, t) and re.search(r'(?<!!)Global\("ED#ElaraKickedOut","GLOBAL",1\)', t)
         and 'SetGlobal("ED#SoDFlirt","GLOBAL",1)' in body for t, body in states(p))
js = [(t, body) for t, body in states(j) if re.search(fe, t) and re.search(r'(?<!!)Global\("ED#SoDFlirt","GLOBAL",0\)', t)]
ok = ok and len(js) == 1
# Its replies sit in a later state (SAY ... = ... splits it): count the
# replies of the file that set ED#SoDFlirt 1.
ok = ok and len(re.findall(r'REPLY #\d+ /\*.*?\*/ DO ~[^~]*SetGlobal\("ED#SoDFlirt","GLOBAL",1\)', j)) >= 2
blocks = [x for x in re.findall(r"^IF\n.*?^END", b, re.M | re.S) if "ED#SoDFlirt" in x and "StartDialog" in x]
ok = ok and len(blocks) == 1 and 'GlobalLT("CHAPTER","GLOBAL",13)' in blocks[0] and 'GlobalLT("CHAPTER","GLOBAL",8)' not in blocks[0]
sys.exit(0 if ok else 1)
EOT
}
