#!/bin/sh
# check.sh — checks the lesson 23 practice. Run it inside the practice container: sh /practice/check.sh
# Read-only: it fetches two pages from localhost, looks at who owns the listening ports and asks ssh -G for the config.
# Client and server share this container, so the direction of a tunnel is told from the owner of the listening port:
# a -L port belongs to root (the ssh client), a -R port belongs to deploy (the server side of the connection).
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; [ -n "$2" ] && echo "      $2"; fails=$((fails + 1)); }
DU=$(id -u deploy 2>/dev/null)

if [ "$(curl -s -m 5 http://127.0.0.1:8080/)" = "wiki: internal page" ] && [ "$(curl -s -m 5 http://127.0.0.1:3000/)" = "preview: my local app" ] && [ -n "$DU" ]; then
  pass "the wiki (8080) and the app preview (3000) are running"
else
  fail "the wiki or the app preview is not running" "start over: sh /practice/setup.sh"
fi

# Part 1: local forward 18080 -> server's localhost:8080
L=$(ss -ltneH 'sport = :18080' 2>/dev/null)
if [ "$(curl -s -m 5 http://localhost:18080/)" != "wiki: internal page" ]; then
  fail "curl http://localhost:18080/ does not show the wiki" "a local forward: ssh -f -N -L ... deploy@localhost"
elif echo "$L" | grep -q 'uid:'; then
  fail "port 18080 is not opened by your ssh client" "the laptop side needs -L, not -R"
else
  pass "tunnel 1: port 18080 on the laptop shows the wiki"
fi

# Part 2: reverse forward 13000 -> laptop's localhost:3000
R=$(ss -ltneH 'sport = :13000' 2>/dev/null)
if [ "$(curl -s -m 5 http://localhost:13000/)" != "preview: my local app" ]; then
  fail "curl http://localhost:13000/ does not show the preview" "a reverse forward: ssh -f -N -R ... deploy@localhost"
elif ! echo "$R" | grep -q "uid:$DU "; then
  fail "port 13000 is not opened by the server side" "the server side needs -R, not -L"
else
  pass "tunnel 2: port 13000 on the server shows the preview"
fi

# Part 3: Host wiki in ~/.ssh/config
G=$(ssh -G wiki 2>/dev/null)
if echo "$G" | grep -qx 'hostname localhost' && echo "$G" | grep -qx 'user deploy'; then
  pass "Host wiki: HostName localhost, User deploy"
else
  fail "no Host wiki with HostName localhost and User deploy" "add the entry to /root/.ssh/config"
fi
if echo "$G" | grep -Eqx 'localforward 18080 \[(localhost|127\.0\.0\.1)\]:8080'; then
  pass "Host wiki: LocalForward 18080 to localhost:8080"
else
  fail "Host wiki has no forward from 18080 to localhost:8080" "LocalForward 18080 localhost:8080"
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
