#!/bin/sh
# check.sh — checks the lesson 28 practice. Run it inside the practice container: sh /practice/check.sh
# It RUNS /work/archive.sh on throwaway test folders. A fake rm (first in PATH) refuses to delete anything outside them.
W=${WORK:-/work}
SCRIPT="$W/archive.sh"
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

if [ ! -f "$SCRIPT" ]; then
  echo "FAIL  $SCRIPT does not exist — run sh /practice/setup.sh"; echo; echo "RESULT: FAIL (1 check(s) failed)"; exit 1
fi

S=$(mktemp -d /tmp/archive-check.XXXXXX)
trap 'chmod -R u+w "$S" 2>/dev/null; /bin/rm -rf "$S"' EXIT
mkdir -p "$S/bin" "$S/home"
cat > "$S/bin/rm" <<EOF
#!/bin/sh
for a in "\$@"; do
  case "\$a" in
    -*) ;;
    "$S"/*) ;;
    *) echo "\$a" >> "$S/rm-refused"; echo "check.sh: fake rm refused to delete: \$a" >&2; exit 1 ;;
  esac
done
exec /bin/rm "\$@"
EOF
chmod +x "$S/bin/rm"
# run SCRIPT in folder $1 with the remaining args; exit code -> $rc
runit() { d=$1; shift; rc=0; (cd "$d" && PATH="$S/bin:$PATH" HOME="$S/home" timeout 20 bash "$SCRIPT" "$@") >"$S/out.txt" 2>&1 || rc=$?; }
refused() { [ -s "$S/rm-refused" ] && echo " (it tried to delete: $(head -1 "$S/rm-refused"))"; }

# Part 1a: SRC does not exist
mkdir -p "$S/here1"; touch "$S/here1/precious.log"; : > "$S/rm-refused"
runit "$S/here1" "$S/missing" "$S/out1"
if [ "$rc" -ne 0 ] && [ -f "$S/here1/precious.log" ] && [ ! -s "$S/rm-refused" ] && ! ls "$S/out1"/*.log >/dev/null 2>&1; then
  pass "a missing SRC stops the script (exit $rc), nothing moved or deleted"
elif [ "$rc" -eq 0 ]; then
  fail "with a missing SRC the script still exits 0 — the cd failed and it carried on in the wrong folder; add set -euo pipefail at the top$(refused)"
else
  fail "with a missing SRC the script moved or deleted files before it stopped$(refused)"
fi

# Part 1b: SRC is an empty string
mkdir -p "$S/here2"; touch "$S/here2/precious.log" "$S/home/home.log"; : > "$S/rm-refused"
runit "$S/here2" "" "$S/out2"
if [ "$rc" -ne 0 ] && [ -f "$S/here2/precious.log" ] && [ -f "$S/home/home.log" ] && [ ! -s "$S/rm-refused" ] && ! ls "$S/out2"/*.log >/dev/null 2>&1; then
  pass "an empty SRC stops the script (exit $rc), nothing moved or deleted"
else
  if [ -s "$S/rm-refused" ]; then
    fail "with SRC=\"\" the script tried to delete outside its folder$(refused) — protect it with \${1:?} / \"\${SRC:?}\""
  elif [ "$rc" -eq 0 ]; then
    fail "with SRC=\"\" the script still exits 0 — cd \"\" does not fail and set -u does not catch an EMPTY value; use SRC=\${1:?...}"
  else
    fail "with SRC=\"\" the script moved files before it stopped — check the variable before using it: SRC=\${1:?...}"
  fi
fi

# Part 2: names with spaces
A="$S/app logs"; B="$S/old logs"
mkdir -p "$A/tmp" "$S/here3"; touch "$A/web.log" "$A/old errors.log" "$A/notes.txt" "$A/tmp/cache one.tmp"; : > "$S/rm-refused"
runit "$S/here3" "$A" "$B"
if [ "$rc" -eq 0 ] && [ -f "$B/web.log" ] && [ -f "$B/old errors.log" ] && [ -f "$A/notes.txt" ] \
   && [ -z "$(ls "$A"/*.log 2>/dev/null)" ] && [ -d "$A/tmp" ] && [ -z "$(ls -A "$A/tmp")" ] && [ ! -s "$S/rm-refused" ] \
   && [ -z "$(ls -A "$S/here3")" ]; then
  pass "names with spaces work: both logs moved to \"old logs\", notes.txt kept, tmp emptied"
else
  if [ "$rc" -ne 0 ]; then
    fail "with names that contain spaces the script fails (exit $rc) — quote every variable: \"\$SRC\", \"\$DEST\", \"\$f\"; loop over *.log, not \$(ls)$(refused)"
  else
    fail "with names that contain spaces the result is wrong — quote every variable and loop over *.log, not \$(ls)$(refused)"
  fi
  echo "      script output: $(tr '\n' '|' < "$S/out.txt")"
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
