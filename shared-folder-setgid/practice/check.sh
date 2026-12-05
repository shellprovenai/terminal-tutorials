#!/bin/sh
# check.sh — checks the lesson 24 practice. Run it inside the practice container: sh /practice/check.sh
W=${WORK:-/work}
D="$W/docs"
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
as() { u=$1; shift; runuser -u "$u" -- sh -c "$*" >/dev/null 2>&1; }

# Rules: owners unchanged, files still there, nothing open to everyone
n=$(find "$D" -type f ! -name report.md 2>/dev/null | wc -l)
own=$(find "$D" ! -name report.md ! -user kim 2>/dev/null | grep -v '/drafts/notes.md$' | wc -l)
if [ "$n" -ne 4 ]; then fail "files in /work/docs were removed or added — run sh /practice/setup.sh to start over"
elif [ "$own" -ne 0 ] || [ "$(stat -c %U "$D/drafts/notes.md")" != leo ]; then
  fail "an owner was changed — the task says to leave owners alone (change the group, not the user)"
elif [ "$(find "$D" -perm -o=w 2>/dev/null | wc -l)" -ne 0 ]; then
  fail "something in /work/docs is writable by everyone (find /work/docs -perm -o=w) — 777 and 666 are never the fix"
else pass "owners unchanged, nothing in /work/docs is writable by everyone"
fi

# Part 1a: group and modes
badg=$(find "$D" ! -name report.md ! -group editors 2>/dev/null | wc -l)
badd=$(find "$D" -type d ! -perm 2775 2>/dev/null | wc -l)
badf=$(find "$D" -type f ! -name report.md ! -perm 664 2>/dev/null | wc -l)
if [ "$badg" -ne 0 ]; then fail "$badg item(s) in /work/docs don't belong to the group editors yet (chgrp -R)"
elif [ "$badd" -ne 0 ]; then
  if [ "$(find "$D" -type d -perm -2000 | wc -l)" -eq 0 ]; then fail "the folders are missing the setgid bit — they should be 2775 (drwxrwsr-x)"
  else fail "$badd folder(s) are not 2775 (drwxrwsr-x) — did you forget a subfolder? find -type d ..."
  fi
elif [ "$badf" -ne 0 ]; then
  if [ "$(find "$D" -type f -perm -2000 | wc -l)" -ne 0 ]; then fail "some files got 2775 — use find -type d for the folders and -type f for the files"
  else fail "$badf file(s) are not 664 (-rw-rw-r--)"
  fi
else pass "all folders 2775, all files 664, everything in the group editors"
fi

# Part 1b: it really works for leo, and not for max
rm -f "$D/drafts/.leo-test" "$D/howto/.max-test"
if as leo ": >> $D/drafts/plan.md" && as kim ": >> $D/drafts/notes.md" \
   && as leo "umask 002 && touch $D/drafts/.leo-test" && [ "$(stat -c %G "$D/drafts/.leo-test" 2>/dev/null)" = editors ] \
   && ! as max ": >> $D/README.md" && ! as max "touch $D/howto/.max-test"; then
  pass "kim and leo edit each other's files, new files get the group editors, max can't change anything"
else fail "kim and leo can't yet edit each other's files and create files with the group editors (or max can write)"
fi
rm -f "$D/drafts/.leo-test" "$D/howto/.max-test"

# Part 2: publish.sh, run as kim, publishes a report leo can edit
if [ ! -f "$W/publish.sh" ]; then fail "/work/publish.sh is missing — run sh /practice/setup.sh to start over"
elif ! grep -q 'report.md' "$W/publish.sh"; then fail "/work/publish.sh should still publish /work/docs/report.md"
else
  rm -f "$D/report.md" /home/kim/staging/report.md
  if ! as kim "cd /home/kim && sh $W/publish.sh" || [ ! -f "$D/report.md" ]; then
    fail "sh /work/publish.sh as kim did not create /work/docs/report.md (did part 1 work?)"
  else
    g=$(stat -c %G "$D/report.md"); m=$(stat -c %A "$D/report.md")
    if as leo "echo edit >> $D/report.md" && [ "$(find "$D/report.md" -perm -o=w | wc -l)" -eq 0 ]; then
      pass "the report published by kim belongs to $g ($m) and leo can edit it"
    elif [ "$g" != editors ]; then
      fail "the published report has group $g, not editors — mv keeps the file's old group; copy it into the folder (or chgrp it)"
    elif [ "$(find "$D/report.md" -perm -o=w | wc -l)" -ne 0 ]; then
      fail "the published report is writable by everyone ($m) — use umask 002, not 000"
    else
      fail "the published report is $m: the group can't write — the script sets umask 022, the group needs umask 002"
    fi
  fi
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
