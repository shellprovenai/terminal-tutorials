#!/bin/sh
# check.sh — checks the lesson 21 practice. Run it inside the practice container: sh /practice/check.sh
W=${WORK:-/work}
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
S="$W/site"
g() { git -C "$S" "$@"; }

if ! g rev-parse -q --verify main >/dev/null 2>&1; then
  echo "FAIL  /work/site or its main branch is broken — run sh /practice/setup.sh to start over"
  echo; echo "RESULT: FAIL (1 check(s) failed)"; exit 1
fi

# Part 1: dark-mode is back, with both commits, and not merged into main
if ! g rev-parse -q --verify refs/heads/dark-mode >/dev/null 2>&1; then
  fail "there is no branch dark-mode — find its last commit with git log -g and create the branch there"
elif [ "$(g log --format=%s -2 dark-mode | tr '\n' '|')" != "Finish dark theme colors|Start dark theme|" ]; then
  fail "dark-mode must point at \"Finish dark theme colors\" (with \"Start dark theme\" before it) — pick the newest reflog entry"
elif g merge-base --is-ancestor dark-mode main; then
  fail "dark-mode was merged into main — the task says not to merge it yet"
else pass "dark-mode is back with both of its commits, not merged into main"
fi

# Part 2: feature/contact merged into main, main's own commit kept
if ! g log --format=%s main | grep -qx "Add contact page" || ! g show main:contact.html >/dev/null 2>&1; then
  fail "main does not contain \"Add contact page\" yet — merge feature/contact"
elif ! g log --format=%s main | grep -qx "Add welcome text"; then
  fail "main lost its own commit \"Add welcome text\""
elif ! g show main:index.html | grep -q "Welcome"; then
  fail "on main, index.html lost the welcome text"
else pass "feature/contact is merged into main, and main kept its own work"
fi

# Part 2: only the merged branches are deleted
br=$(g branch --format='%(refname:short)' | sort | tr '\n' ' ')
case " $br" in
  *" feature/contact "*|*" feature/footer "*) fail "merged branches are still there: $br— delete them with git branch -d" ;;
  *) if [ "$br" = "dark-mode main " ]; then pass "only main and dark-mode are left"
     else fail "the branches should be exactly dark-mode and main, you have: $br"; fi ;;
esac

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
