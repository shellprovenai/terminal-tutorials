#!/bin/sh
# setup.sh — prepares the lesson 23 practice: sshd, a server account "deploy" with root's key installed (key login works),
# a "wiki" web page on 127.0.0.1:8080 (the server's side) and an "app preview" on 127.0.0.1:3000 (the laptop's side).
# No tunnels and no ~/.ssh/config yet. Everything listens on localhost inside the container only.
# Meant to run inside the throwaway container from start.sh. Running it again resets everything (start over).
set -e
pkill -x ssh 2>/dev/null || true
pkill -f 'http.server (8080|3000) ' 2>/dev/null || true
[ -s /run/sshd.pid ] && kill "$(cat /run/sshd.pid)" 2>/dev/null || true
sleep 1
mkdir -p /run/sshd
id deploy >/dev/null 2>&1 || useradd -m -s /bin/bash deploy
mkdir -p /root/.ssh && chmod 700 /root/.ssh
[ -f /root/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N '' -f /root/.ssh/id_ed25519
rm -f /root/.ssh/config
install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
install -m 600 -o deploy -g deploy /root/.ssh/id_ed25519.pub /home/deploy/.ssh/authorized_keys
/usr/sbin/sshd
ssh-keyscan -q localhost > /root/.ssh/known_hosts 2>/dev/null
mkdir -p /srv/wiki /srv/preview
echo 'wiki: internal page' > /srv/wiki/index.html
echo 'preview: my local app' > /srv/preview/index.html
setsid python3 -m http.server 8080 --bind 127.0.0.1 --directory /srv/wiki >/dev/null 2>&1 </dev/null &
setsid python3 -m http.server 3000 --bind 127.0.0.1 --directory /srv/preview >/dev/null 2>&1 </dev/null &
sleep 1
echo
cat /practice/TASK.md 2>/dev/null || true
