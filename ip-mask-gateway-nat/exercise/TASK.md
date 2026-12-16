LAB EXERCISE — lesson 30: IP, mask, gateway, NAT
------------------------------------------------
hostA (192.168.1.10/24) should reach the server
at 203.0.113.20, but the ping fails.
Two things are wrong. Find and fix both.

Rules: change hostA and the router only.
       Don't touch the server.
Tools: on NODE COMMAND, for example:
       on hostA ip route
       on router nft list ruleset
Check:  sh exercise/check.sh
Answer: exercise/solution.md
