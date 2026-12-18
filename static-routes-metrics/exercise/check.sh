#!/bin/sh
# check.sh — checks your solution of the lesson 31 lab exercise. Run it inside the lab: sh exercise/check.sh
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

on r1 ip -br link show main0 | grep -q DOWN && pass "main0 on r1 is still down (testing the backup)" \
  || fail "main0 on r1 is up again — leave it down"

[ "$(on server ip route show | sort)" = "$(printf '%s\n' 'default via 10.2.0.1 dev eth0 ' '10.2.0.0/24 dev eth0 proto kernel scope link src 10.2.0.20 ' | sort)" ] \
  && pass "the server's routing table is unchanged" \
  || fail "server routes changed — fix the routers instead"

on r1 ip route get 10.2.0.20 2>/dev/null | grep -q "dev back0" && pass "r1 sends traffic for 10.2.0.0/24 over the backup link" \
  || fail "r1 doesn't send traffic for 10.2.0.0/24 over back0"

on r2 ip route get 10.1.0.10 2>/dev/null | grep -q "dev back0" && pass "r2 sends the replies back over the backup link" \
  || fail "r2 doesn't use back0 (on r2 ip route get 10.1.0.10)"

on hostA ping -c1 -W1 10.2.0.20 >/dev/null 2>&1 && pass "hostA can ping the server at 10.2.0.20" \
  || fail "hostA cannot ping the server at 10.2.0.20"

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
