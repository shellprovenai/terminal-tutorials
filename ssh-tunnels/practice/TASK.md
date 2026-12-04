PRACTICE — lesson 23: SSH tunnels
---------------------------------
One container plays both sides: your laptop (you, root)
and your server (the account deploy). Key login works:
    ssh deploy@localhost whoami
Nothing leaves the container. (curl, ss, nano installed.)

On the server, a wiki listens on 127.0.0.1:8080.
On the laptop, an app preview listens on 127.0.0.1:3000.

1. Open a tunnel in the background, so that on the
   laptop this shows the wiki page from the server:
     curl http://localhost:18080/
2. Open a second background tunnel, the other way round,
   so that on the server this shows the app preview
   from the laptop:
     curl http://localhost:13000/
3. Save tunnel 1 in /root/.ssh/config as Host wiki
   (HostName localhost, User deploy), so that next time
   ssh -f -N wiki is all you have to type.

Check: sh /practice/check.sh
Answer: /practice/solution.md
Start over: sh /practice/setup.sh
