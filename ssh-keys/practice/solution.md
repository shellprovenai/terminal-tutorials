# Solution — lesson 08 practice

**Part 1: a new key, added to the server.** `ssh-keygen -t ed25519` creates the pair: `id_robot` (private, stays with
you) and `id_robot.pub` (public, goes to the server). `>>` adds the public key as a new line in `authorized_keys`; a
single `>` would wipe the old-laptop key. The login still says Permission denied, because `ls -l /home/robot/.ssh`
shows `authorized_keys` with mode `-rw-rw-rw-`: every user on the server could add a key there, so sshd ignores the
file. `chmod 600` fixes it.

**Part 2: a short name.** An entry in `~/.ssh/config` stores the address, the user and the key under one name:

```
Host bot
    HostName localhost
    User robot
    IdentityFile ~/.ssh/id_robot
```

From the shell, one step per line:

```sh
ssh-keygen -q -t ed25519 -C practice -N '' -f /root/.ssh/id_robot && cat /root/.ssh/id_robot.pub >> /home/robot/.ssh/authorized_keys
chmod 600 /home/robot/.ssh/authorized_keys && ssh -o BatchMode=yes -i /root/.ssh/id_robot robot@localhost whoami
printf 'Host bot\n    HostName localhost\n    User robot\n    IdentityFile ~/.ssh/id_robot\n' >> /root/.ssh/config && chmod 600 /root/.ssh/config && ssh bot whoami
```

Then run `sh /practice/check.sh`: all checks should say PASS.
