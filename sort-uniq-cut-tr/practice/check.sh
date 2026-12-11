#!/bin/sh
# check.sh — checks the lesson 27 practice. Run it inside the practice container: sh /practice/check.sh
W=${WORK:-/work}
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
# "      5 root" -> "5 root" (uniq -c pads the count with spaces; any padding is fine)
norm() { sed 's/^[[:space:]]*//; s/[[:space:]][[:space:]]*/ /g; s/[[:space:]]*$//' "$1"; }

# Part 1: users.txt
want1=$(printf '%s\n' '5 root' '3 www-data' '2 alice' '1 bob')
if [ ! -f "$W/users.txt" ]; then
  fail "/work/users.txt does not exist yet"
else
  got=$(norm "$W/users.txt")
  if [ "$got" = "$want1" ]; then
    pass "users.txt has the right counts, busiest user first"
  elif ! printf '%s\n' "$got" | grep -q '[a-z]'; then
    fail "users.txt has no user names — cut splits on EVERY space, so the fields shift; squeeze the spaces first with tr -s ' '"
  elif printf '%s\n' "$got" | grep -q 'USER'; then
    fail "users.txt counts the header line too — skip it with tail -n +2"
  elif [ "$(printf '%s\n' "$got" | wc -l)" -gt 4 ]; then
    fail "users.txt lists the same user more than once — uniq -c only merges neighbouring lines; sort before uniq -c"
  elif [ "$(printf '%s\n' "$got" | sort -k1,1nr -k2)" = "$want1" ]; then
    fail "the counts are right but the order is not — finish with sort -rn"
  else
    fail "users.txt is not what was expected"
    echo "      found: $(printf '%s\n' "$got" | tr '\n' '|')"
  fi
fi

# Part 2: top3.txt
want2=$(printf '%s\n' '6,laptop,1000' '5,keyboard,300' '3,monitor,120')
if [ ! -f "$W/top3.txt" ]; then
  fail "/work/top3.txt does not exist yet"
else
  got=$(sed 's/[[:space:]]*$//' "$W/top3.txt")
  if [ "$got" = "$want2" ]; then
    pass "top3.txt has the 3 biggest orders, biggest first"
  elif printf '%s\n' "$got" | grep -q '^id,'; then
    fail "top3.txt has the header line — skip it with tail -n +2"
  elif printf '%s\n' "$got" | grep -q ',9$\|,80$\|,7$'; then
    fail "top3.txt was sorted as text (9 > 80 > 7 ...) — add -n to sort numbers"
  elif [ "$(printf '%s\n' "$got" | wc -l)" -ne 3 ]; then
    fail "top3.txt should have exactly 3 lines — use head -3"
  else
    fail "top3.txt is not what was expected — sort on field 3: sort -t, -k3 -rn"
    echo "      found: $(printf '%s\n' "$got" | tr '\n' '|')"
  fi
fi

if [ "$(head -1 "$W/ps.txt" 2>/dev/null)" = "  PID USER      %MEM COMMAND" ] && [ "$(wc -l < "$W/ps.txt")" -eq 12 ] \
   && [ "$(head -1 "$W/sales.csv" 2>/dev/null)" = "id,product,amount" ] && [ "$(wc -l < "$W/sales.csv")" -eq 9 ]; then
  pass "ps.txt and sales.csv are unchanged"
else
  fail "ps.txt or sales.csv was changed — run sh /practice/setup.sh to start over"
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
