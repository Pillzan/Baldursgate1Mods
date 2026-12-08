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
