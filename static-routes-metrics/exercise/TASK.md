LAB EXERCISE — lesson 31: static routes and a backup link
---------------------------------------------------------
The main cable between r1 and r2 has failed
(main0 on r1 is down). There is a backup cable (back0),
but hostA (10.1.0.10) still can't reach the server
at 10.2.0.20. Two things are wrong. Fix both, so
traffic uses the backup link in BOTH directions.

Rules: change r1 and r2 only. Leave main0 on r1 down.
       Don't touch the server.
Tools: on NODE COMMAND, for example:
       on r2 ip route
       on r2 ip route get 10.1.0.10
Check:  sh exercise/check.sh
Answer: exercise/solution.md
