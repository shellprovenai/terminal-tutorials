PRACTICE — lesson 08: SSH keys from scratch
-------------------------------------------
sshd runs in this container. You are root and you have
no key yet. The account on the server is robot.
Somebody else's key (old-laptop) is already installed
for robot. Keep it: that person still needs it.
(nano is installed. Nothing leaves the container.)

1. Create an ed25519 key in /root/.ssh/id_robot (an
   empty passphrase is fine here). Add its public key
   to /home/robot/.ssh/authorized_keys. This should
   then print robot:
     ssh -i ~/.ssh/id_robot robot@localhost whoami
   It won't at first: something on the server side has
   the wrong permissions. Find it and fix it.
2. Add an entry named bot to /root/.ssh/config, so that
   this prints robot, with no other options:
     ssh bot whoami

Check: sh /practice/check.sh
Answer: /practice/solution.md
Start over: sh /practice/setup.sh
