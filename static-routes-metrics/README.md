# Linux routing table and static routes, live: ip route add, metrics, a backup link and traceroute

> 🎬 Video: https://youtu.be/eA0xjeCYghQ (public from Dec 18, 2026)
> 📝 Lesson page with a short quiz: https://shellprovenai.github.io/lekcje/static-routes-metrics/

Commands from the video, tested in `docker.io/library/debian:13`. Run `setup.sh` first to recreate the demo folder.

> Script and narration made with the help of AI. Every command below was executed; outputs are real.

## Meet the lab

```console
$ cat exercise/topology.txt
hostA  10.1.0.10 [eth0] ---- LAN 10.1.0.0/24 ---- [lan0] 10.1.0.1   r1
r1     10.0.12.1 [main0] === main 10.0.12.0/30 === [main0] 10.0.12.2 r2
r1     10.0.21.1 [back0] - backup 10.0.21.0/30 - [back0] 10.0.21.2   r2
r2     10.2.0.1  [lan0] ---- LAN 10.2.0.0/24 ---- [eth0] 10.2.0.20  server
```

```console
$ on r1 ip route
10.0.12.0/30 dev main0 proto kernel scope link src 10.0.12.1 
10.0.21.0/30 dev back0 proto kernel scope link src 10.0.21.1 
10.1.0.0/24 dev lan0 proto kernel scope link src 10.1.0.1 
```

## No route: the router says so

```console
$ on hostA ping -c 1 -W 1 10.2.0.20
PING 10.2.0.20 (10.2.0.20) 56(84) bytes of data.
From 10.1.0.1 icmp_seq=1 Destination Net Unreachable

--- 10.2.0.20 ping statistics ---
1 packets transmitted, 0 received, +1 errors, 100% packet loss, time 0ms
```

```console
$ on r1 ip route get 10.2.0.20
RTNETLINK answers: Network is unreachable
```

## Your first static route

```console
$ on r1 ip route add 10.2.0.0/24 via 10.0.12.2

```

```console
$ on r1 ip route get 10.2.0.20
10.2.0.20 via 10.0.12.2 dev main0 src 10.0.12.1 uid 0 
    cache 
```

```console
$ on hostA ping -c 1 -W 1 10.2.0.20
PING 10.2.0.20 (10.2.0.20) 56(84) bytes of data.

--- 10.2.0.20 ping statistics ---
1 packets transmitted, 0 received, 100% packet loss, time 0ms
```

```console
$ on r2 ip route get 10.1.0.10
RTNETLINK answers: Network is unreachable
```

```console
$ on r2 ip route add 10.1.0.0/24 via 10.0.12.1

```

```console
$ on hostA ping -c 2 10.2.0.20
PING 10.2.0.20 (10.2.0.20) 56(84) bytes of data.
64 bytes from 10.2.0.20: icmp_seq=1 ttl=62 time=0.045 ms
64 bytes from 10.2.0.20: icmp_seq=2 ttl=62 time=0.041 ms

--- 10.2.0.20 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1018ms
rtt min/avg/max/mdev = 0.041/0.043/0.045/0.002 ms
```

```console
$ on hostA traceroute -n -q 1 -m 4 -w 1 10.2.0.20
traceroute to 10.2.0.20 (10.2.0.20), 4 hops max, 60 byte packets
 1  10.1.0.1  0.037 ms
 2  10.0.12.2  0.017 ms
 3  10.2.0.20  0.015 ms
```

## Longest prefix wins

```console
$ on r1 ip route add 10.2.0.128/25 via 10.0.21.2

```

```console
$ on r1 ip route get 10.2.0.20
10.2.0.20 via 10.0.12.2 dev main0 src 10.0.12.1 uid 0 
    cache 
```

```console
$ on r1 ip route get 10.2.0.200
10.2.0.200 via 10.0.21.2 dev back0 src 10.0.21.1 uid 0 
    cache 
```

```console
$ on r1 ip route del 10.2.0.128/25

```

## A backup route with a metric

```console
$ on r1 ip route add 10.2.0.0/24 via 10.0.21.2 metric 200

```

```console
$ on r2 ip route add 10.1.0.0/24 via 10.0.21.1 metric 200

```

```console
$ on r1 ip route show 10.2.0.0/24
10.2.0.0/24 via 10.0.12.2 dev main0 
10.2.0.0/24 via 10.0.21.2 dev back0 metric 200 
```

## Pull the main cable

```console
$ on r1 ip link set main0 down

```

```console
$ on r1 ip route show 10.2.0.0/24
10.2.0.0/24 via 10.0.21.2 dev back0 metric 200 
```

```console
$ on hostA ping -c 1 -W 1 10.2.0.20
PING 10.2.0.20 (10.2.0.20) 56(84) bytes of data.

--- 10.2.0.20 ping statistics ---
1 packets transmitted, 0 received, 100% packet loss, time 0ms
```

```console
$ on r2 ip route show 10.1.0.0/24
10.1.0.0/24 via 10.0.12.1 dev main0 linkdown 
10.1.0.0/24 via 10.0.21.1 dev back0 metric 200 
```

```console
$ on r2 ip route get 10.1.0.10
10.1.0.10 via 10.0.12.1 dev main0 src 10.0.12.2 uid 0 
    cache 
```

## Ignore routes on dead links

```console
$ on r2 sysctl net.ipv4.conf.all.ignore_routes_with_linkdown
net.ipv4.conf.all.ignore_routes_with_linkdown = 0
```

```console
$ on r2 sysctl -w net.ipv4.conf.all.ignore_routes_with_linkdown=1
net.ipv4.conf.all.ignore_routes_with_linkdown = 1
```

```console
$ on r2 ip route get 10.1.0.10
10.1.0.10 via 10.0.21.1 dev back0 src 10.0.21.2 uid 0 
    cache 
```

```console
$ on hostA ping -c 2 10.2.0.20
PING 10.2.0.20 (10.2.0.20) 56(84) bytes of data.
64 bytes from 10.2.0.20: icmp_seq=1 ttl=62 time=0.036 ms
64 bytes from 10.2.0.20: icmp_seq=2 ttl=62 time=0.047 ms

--- 10.2.0.20 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1015ms
rtt min/avg/max/mdev = 0.036/0.041/0.047/0.005 ms
```

```console
$ on hostA traceroute -n -q 1 -m 4 -w 1 10.2.0.20
traceroute to 10.2.0.20 (10.2.0.20), 4 hops max, 60 byte packets
 1  10.1.0.1  0.015 ms
 2  10.0.21.2  0.014 ms
 3  10.2.0.20  0.017 ms
```

## The cable comes back, the route doesn't

```console
$ on r1 ip link set main0 up

```

```console
$ on r1 ip route show 10.2.0.0/24
10.2.0.0/24 via 10.0.21.2 dev back0 metric 200 
```

```console
$ on r1 ip route add 10.2.0.0/24 via 10.0.12.2

```

```console
$ on hostA traceroute -n -q 1 -m 4 -w 1 10.2.0.20
traceroute to 10.2.0.20 (10.2.0.20), 4 hops max, 60 byte packets
 1  10.1.0.1  0.023 ms
 2  10.0.12.2  0.024 ms
 3  10.2.0.20  0.013 ms
```

## Quick check

**Question 1.** r1 has routes to 10.2.0.0/24 (metric 0) and 10.2.0.128/25 (metric 200). Which one carries traffic to 10.2.0.200?

**Answer:** The /25: the longest matching prefix wins before the metric is even compared — Metrics only decide between routes with the same prefix. A longer prefix always wins.

**Question 2.** A ping leaves hostA and reaches the server, but no reply comes back. Where do you look first?

**Answer:** At the routes back to hostA on the server's side, for example on r2 ip route get 10.1.0.10 — Every router decides each direction separately. If the request arrives, the way back is the suspect.

Commands that check the answers (run in the same container, after the lesson):

```console
$ on r1 ip route add 10.2.0.128/25 via 10.0.21.2 metric 200 && on r1 ip route get 10.2.0.200 && on r1 ip route del 10.2.0.128/25
10.2.0.200 via 10.0.21.2 dev back0 src 10.0.21.1 uid 0 
    cache 
```

```console
$ on r2 ip route get 10.1.0.10
10.1.0.10 via 10.0.12.1 dev main0 src 10.0.12.2 uid 0 
    cache 
```

## Lab exercise

```console
$ sh exercise/lab.sh exercise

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
```

```console
$ sh exercise/check.sh
PASS  main0 on r1 is still down (testing the backup)
PASS  the server's routing table is unchanged
PASS  r1 sends traffic for 10.2.0.0/24 over the backup link
FAIL  r2 doesn't use back0 (on r2 ip route get 10.1.0.10)
FAIL  hostA cannot ping the server at 10.2.0.20

RESULT: FAIL (2 check(s) failed)
```

## Files

- `setup.sh` — demo folder
- `static-routes-metrics.tape` — VHS tape (terminal recording script)
- `polecenia.log` — full test log with exit codes

License: <do decyzji Sewa>
