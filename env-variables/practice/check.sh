#!/bin/sh
# check.sh — checks the lesson 19 practice. Run it inside the practice container: sh /practice/check.sh
# It runs both scripts with a clean environment (env -i), so variables left in your own shell don't count.
W=${WORK:-/work}
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

if [ ! -f "$W/run.sh" ] || [ ! -f "$W/admin.sh" ] || [ ! -f "$W/settings.env" ]; then
  fail "files missing in /work: run sh /practice/setup.sh"
  echo; echo "RESULT: FAIL ($fails check(s) failed)"; exit 1
fi

# Part 1: run.sh passes the settings to the program
if [ "$(cat "$W/settings.env")" = "$(printf 'REGION=eu-west\nLOG_LEVEL=debug')" ]; then
  pass "settings.env is unchanged"
else
  fail "settings.env was edited: keep its two plain lines"
fi
out=$(env -i PATH="$PATH" bash "$W/run.sh" 2>/dev/null)
if echo "$out" | grep -qx 'REGION=\[eu-west\]'; then
  pass "run.sh: the program gets REGION"
else
  fail "run.sh: REGION is empty. source alone doesn't export"
fi
if echo "$out" | grep -qx 'LOG_LEVEL=\[debug\]'; then
  pass "run.sh: the program gets LOG_LEVEL"
else
  fail "run.sh: LOG_LEVEL is empty. Try set -a ... set +a"
fi

# Part 2: admin.sh keeps REGION through the switch to app, and nothing secret
if grep -q '^export REGION=eu-west$' "$W/admin.sh" && grep -q '^export API_TOKEN=root-only-4711$' "$W/admin.sh"; then
  pass "admin.sh still has both export lines"
else
  fail "admin.sh: keep both export lines as they were"
fi
out=$(env -i PATH="$PATH" bash "$W/admin.sh" 2>/dev/null)
if echo "$out" | grep -qx 'user=app'; then
  pass "admin.sh: the program runs as the user app"
else
  fail "admin.sh: the program must still run as app"
fi
if echo "$out" | grep -qx 'REGION=\[eu-west\]'; then
  pass "admin.sh: app gets REGION"
else
  fail "admin.sh: REGION is lost. Name it for sudo to keep"
fi
if echo "$out" | grep -qx 'API_TOKEN=\[\]'; then
  pass "admin.sh: app doesn't get API_TOKEN"
else
  fail "admin.sh: API_TOKEN leaks. Don't keep everything (-E)"
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
