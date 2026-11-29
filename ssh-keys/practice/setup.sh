#!/bin/sh
# setup.sh — prepares the lesson 08 practice: sshd with Debian defaults, a server account "robot" that already has
# one foreign key (old-laptop) in authorized_keys, and that file is writable by everybody (mode 666), so sshd ignores it.
# root has no key and no ~/.ssh/config yet.
# Meant to run inside the throwaway container from start.sh. Running it again resets everything (start over).
set -e
[ -s /run/sshd.pid ] && kill "$(cat /run/sshd.pid)" 2>/dev/null && sleep 1 || true
mkdir -p /run/sshd
id robot >/dev/null 2>&1 || useradd -m -s /bin/bash robot
chmod 700 /home/robot
mkdir -p /root/.ssh && chmod 700 /root/.ssh
rm -f /root/.ssh/id_robot /root/.ssh/id_robot.pub /root/.ssh/config
rm -rf /home/robot/.ssh
rm -f /tmp/old-laptop /tmp/old-laptop.pub
ssh-keygen -q -t ed25519 -C old-laptop -N '' -f /tmp/old-laptop
install -d -m 700 -o robot -g robot /home/robot/.ssh
install -m 666 -o robot -g robot /tmp/old-laptop.pub /home/robot/.ssh/authorized_keys
rm -f /tmp/old-laptop /tmp/old-laptop.pub
/usr/sbin/sshd
ssh-keyscan -q localhost > /root/.ssh/known_hosts 2>/dev/null
echo
cat /practice/TASK.md 2>/dev/null || true
