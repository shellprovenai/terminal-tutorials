#!/bin/sh
# check.sh — checks the lesson 08 practice. Run it inside the practice container: sh /practice/check.sh
# Read-only: it looks at the key files and permissions and tries two logins to localhost.
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; [ -n "$2" ] && echo "      $2"; fails=$((fails + 1)); }
K=/root/.ssh/id_robot
D=/home/robot/.ssh
AK=$D/authorized_keys
O="-o BatchMode=yes -o ConnectTimeout=5"

if [ -s /run/sshd.pid ] && kill -0 "$(cat /run/sshd.pid)" 2>/dev/null; then
  pass "sshd is running"
else
  fail "sshd is not running" "start over: sh /practice/setup.sh"
fi

# Part 1
if [ -f "$K" ] && ssh-keygen -l -f "$K.pub" 2>/dev/null | grep -q '(ED25519)'; then
  pass "/root/.ssh/id_robot is an ed25519 key pair"
else
  fail "no ed25519 key pair in /root/.ssh/id_robot" "ssh-keygen -t ed25519 -f /root/.ssh/id_robot"
fi
if grep -q ' old-laptop$' "$AK" 2>/dev/null; then
  pass "the old-laptop key is still in authorized_keys"
else
  fail "the old-laptop key is gone from authorized_keys" "add with >>, not with >. Start over with setup.sh"
fi
if [ -f "$K.pub" ] && grep -qF "$(cut -d' ' -f1,2 "$K.pub")" "$AK" 2>/dev/null; then
  pass "your public key is in authorized_keys"
else
  fail "your public key is not in authorized_keys" "append id_robot.pub to that file with >>"
fi
if [ -z "$(find /home/robot "$D" "$AK" -maxdepth 0 -perm /022 2>/dev/null)" ] && [ -f "$AK" ]; then
  pass "home, .ssh and authorized_keys: only robot can write"
else
  fail "other users can write to a file sshd must trust" "look at: ls -la /home/robot/.ssh"
fi
if [ "$(ssh $O -F /dev/null -o IdentitiesOnly=yes -i "$K" robot@localhost whoami 2>/dev/null)" = robot ]; then
  pass "key login as robot works"
else
  fail "key login as robot fails (Permission denied)" "key in authorized_keys? permissions fixed?"
fi

# Part 2
if [ "$(ssh $O bot whoami 2>/dev/null)" = robot ]; then
  pass "ssh bot whoami prints robot"
else
  fail "ssh bot whoami does not print robot" "Host bot needs HostName, User and IdentityFile"
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
