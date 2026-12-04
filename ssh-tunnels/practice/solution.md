# Solution — lesson 23 practice

**Part 1: a local forward.** The wiki is on the server's localhost, and you want it on the laptop: that is `-L`.
Read `-L 18080:localhost:8080` as: open port 18080 on my side, and send it to `localhost:8080` as seen from the server.
`-f -N` puts ssh in the background with no remote command.

**Part 2: a reverse forward.** The app preview is on the laptop, and you want it on the server: that is `-R`.
`-R 13000:localhost:3000` opens port 13000 on the server and sends it back to `localhost:3000` on your side.
`ss -ltn 'sport = :13000'` shows that the server keeps this port on its loopback addresses only.

**Part 3: keep it.** A `Host` entry in `~/.ssh/config` stores the address, the user and the forward:

```
Host wiki
    HostName localhost
    User deploy
    LocalForward 18080 localhost:8080
```

From the shell, one part per line:

```sh
ssh -f -N -L 18080:localhost:8080 deploy@localhost && curl -s http://localhost:18080/
ssh -f -N -R 13000:localhost:3000 deploy@localhost && curl -s http://localhost:13000/
printf 'Host wiki\n    HostName localhost\n    User deploy\n    LocalForward 18080 localhost:8080\n' >> /root/.ssh/config && chmod 600 /root/.ssh/config
```

Then run `sh /practice/check.sh`: all checks should say PASS. To stop the tunnels: `pkill -x ssh`.
