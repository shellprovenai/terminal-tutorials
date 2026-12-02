#!/bin/sh
# check.sh — checks the lesson 22 practice. Run it inside the practice container: sh /practice/check.sh
W=${WORK:-/work}
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
S="$W/site"; O="$W/origin.git"

if ! git -C "$S" rev-parse -q --verify HEAD >/dev/null 2>&1 || ! git -C "$O" rev-parse -q --verify main >/dev/null 2>&1; then
  echo "FAIL  /work/site or /work/origin.git is broken — run sh /practice/setup.sh to start over"
  echo; echo "RESULT: FAIL (1 check(s) failed)"; exit 1
fi

# Part 1: the files are still on disk
if [ -f "$S/config/local.yml" ] && [ -f "$S/cache/index.tmp" ] && [ -f "$S/cache/about.tmp" ]; then
  pass "config/local.yml and the cache/ files are still on your disk"
else fail "a file is gone from your disk — plain git rm deletes it, git rm --cached keeps it"
fi

# Part 1: no longer tracked, ignored from now on, committed
if git -C "$S" ls-files config/local.yml cache | grep -q .; then
  fail "config/local.yml or cache/ is still tracked (git ls-files lists it) — use git rm --cached (-r for a folder)"
elif ! git -C "$S" check-ignore -q config/local.yml || ! git -C "$S" check-ignore -q cache/index.tmp; then
  fail ".gitignore has no rule that matches config/local.yml and cache/ (test with git check-ignore -v)"
elif [ -n "$(git -C "$S" status --short -- .gitignore config cache)" ]; then
  fail "the change isn't committed yet (git status still lists it)"
else pass "config/local.yml and cache/ are untracked and ignored, and that is committed"
fi

# Part 1: pushed to origin
if git -C "$O" ls-tree -r --name-only main | grep -qE '^(config/local\.yml$|cache/)'; then
  fail "origin/main still tracks config/local.yml or cache/ — push your commit"
elif ! git -C "$O" show main:.gitignore 2>/dev/null | grep -q 'cache'; then
  fail "origin/main has no .gitignore rule for cache/ — push your commit"
else pass "origin/main no longer tracks them and has the new .gitignore"
fi

# Part 2: the leaked password is changed locally, and the new one is in no commit
pw=$(sed -n 's/^db_password:[[:space:]]*//p' "$S/config/local.yml" 2>/dev/null | head -1)
if [ -z "$pw" ]; then
  fail "config/local.yml has no db_password line"
elif [ "$pw" = "hunter2-prod" ]; then
  fail "db_password is still hunter2-prod — it is in history, so it's leaked: change it"
elif git -C "$S" log --all -p | grep -qF -- "$pw" || git -C "$O" log --all -p | grep -qF -- "$pw"; then
  fail "your new password ended up in a commit — it must stay only on your disk"
else pass "db_password is changed and the new value is in no commit"
fi

# Part 2: example file committed and pushed, the teammate can pull it
if ! git -C "$O" show main:config/local.yml.example 2>/dev/null | grep -qx 'db_password: CHANGE_ME'; then
  fail "origin/main has no config/local.yml.example with the line db_password: CHANGE_ME"
else
  T=$(mktemp -d); cp -r "$W/mate" "$T/mate"
  if git -C "$T/mate" pull -q --ff-only >/dev/null 2>&1 && [ -f "$T/mate/config/local.yml.example" ]; then
    pass "your teammate can pull and gets config/local.yml.example"
  else fail "your teammate can't get the example file with a plain (fast-forward) pull"
  fi
  rm -rf "$T"
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
