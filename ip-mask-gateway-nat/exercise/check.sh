#!/bin/sh
# check.sh — checks your solution of the lesson 30 lab exercise. Run it inside the lab: sh exercise/check.sh
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

gw=$(on hostA ip route show default | awk '{print $3}')
[ "$gw" = 192.168.1.1 ] && pass "hostA uses the router (192.168.1.1) as gateway" \
  || fail "hostA's gateway is '${gw:-none}' — is that the router?"

[ "$(on server ip route show)" = "203.0.113.0/24 dev eth0 proto kernel scope link src 203.0.113.20 " ] \
  && pass "the server's routing table is unchanged" \
  || fail "server routes changed — fix the router, not the server"

on hostA ping -c1 -W1 203.0.113.20 >/dev/null 2>&1 && pass "hostA can ping the server at 203.0.113.20" \
  || fail "hostA cannot ping the server at 203.0.113.20"

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
