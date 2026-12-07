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
#    (2 BD1000, 3 BD7100, 4 BD3000) and moves her there.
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
    my ($march) = grep { $_->{t} =~ /Global\("ED#ElaraKickedOut","GLOBAL",0\)/ && $_->{t} =~ /GlobalGT\("CHAPTER","GLOBAL",7\)/ } @trig;
    my $camps = "ok";
    for my $c ([2, "BD1000"], [3, "BD7100"], [4, "BD3000"]) {
      my ($n, $a) = @$c;
      my ($g) = $march ? $march->{b} =~ /IF ~\s*Global\("bd_npc_camp_chapter","GLOBAL",$n\)\s*!AreaCheck\("$a"\)\s*~ THEN REPLY #\d+[^\n]*GOTO (\d+)/i : ();
      $camps = "bad $a" unless defined $g && $byn{$g} && $byn{$g}{b} =~ /MoveGlobal\("$a",Myself,/i && $byn{$g}{b} =~ /SetGlobal\("ED#SoDMoved","GLOBAL",$n\)/;
    }
    print "camps $camps\n";
    print "order ", (@before ? "bad " . join(",", map { $_->{n} } @before) : "ok"), "\n";
  ' "$1")
  echo "$r" | grep -q '^reunion ok' || fail "ED#ELARP: no reunion state (ED#SoDMet 0, CHAPTER > 7) that offers JoinParty()"
  echo "$r" | grep -q '^closed ok' || fail "ED#ELARP: no chapter 13 state without JoinParty() ($(echo "$r" | grep '^closed'))"
  echo "$r" | grep -q '^camps ok' || fail "ED#ELARP: chapter 8+ dismissal does not send her to each camp ($(echo "$r" | grep '^camps'))"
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
#  - each of the six SoD scenes has a transfer to JOIN guarded by
#    InParty("ED#ELARA") and IsValidForPartyDialogue("ED#ELARA").
sod_talks() {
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
  for s in BDLIIA:9 BDBENCE:32 BDSTONEH:16 BDCAELAR:46 BDHEPHER:16 BDBENCE:68; do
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
