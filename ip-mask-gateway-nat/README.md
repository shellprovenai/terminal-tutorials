# IP address, subnet mask, gateway and NAT explained in a live Linux lab (2 hosts + a router)

> 🎬 Video: https://youtu.be/VHyHcTyEI6I (public from Dec 16, 2026)
> 📝 Lesson page with a short quiz: https://shellprovenai.github.io/lekcje/ip-mask-gateway-nat/

Commands from the video, tested in `docker.io/library/debian:13`. Run `setup.sh` first to recreate the demo folder.

> Script and narration made with the help of AI. Every command below was executed; outputs are real.

## Meet the lab

```console
$ cat exercise/topology.txt
hostA                          router                         server
[eth0]--------------------[lan0]    [wan0]--------------------[eth0]
192.168.1.10/24   192.168.1.1/24    203.0.113.1/24   203.0.113.20/24
   <-- LAN 192.168.1.0/24 -->       <-- "internet" 203.0.113.0/24 -->
```

```console
$ ip netns list
hostA (id: 0)
server (id: 2)
router (id: 1)
```

```console
$ cat /usr/local/bin/on
#!/bin/sh
n=$1; shift
exec nsenter --net=/run/netns/"$n" "$@"
```

```console
$ on hostA ip -br link
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP> 
eth0@if3         UP             12:91:52:c1:72:ed <BROADCAST,MULTICAST,UP,LOWER_UP> 
```

## An address and a mask

```console
$ on hostA ip addr add 192.168.1.10/24 dev eth0

```

```console
$ on hostA ip -br addr show eth0
eth0@if3         UP             192.168.1.10/24 fe80::1091:52ff:fec1:72ed/64 
```

```console
$ ipcalc 192.168.1.10/24
Address:   192.168.1.10         11000000.10101000.00000001. 00001010
Netmask:   255.255.255.0 = 24   11111111.11111111.11111111. 00000000
Wildcard:  0.0.0.255            00000000.00000000.00000000. 11111111
=>
Network:   192.168.1.0/24       11000000.10101000.00000001. 00000000
HostMin:   192.168.1.1          11000000.10101000.00000001. 00000001
HostMax:   192.168.1.254        11000000.10101000.00000001. 11111110
Broadcast: 192.168.1.255        11000000.10101000.00000001. 11111111
Hosts/Net: 254                   Class C, Private Internet
```

```console
$ on hostA ip route
192.168.1.0/24 dev eth0 proto kernel scope link src 192.168.1.10 
```

## Same network: talk directly

```console
$ on router ip addr add 192.168.1.1/24 dev lan0

```

```console
$ on hostA ping -c 2 192.168.1.1
PING 192.168.1.1 (192.168.1.1) 56(84) bytes of data.
64 bytes from 192.168.1.1: icmp_seq=1 ttl=64 time=0.031 ms
64 bytes from 192.168.1.1: icmp_seq=2 ttl=64 time=0.051 ms

--- 192.168.1.1 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1014ms
rtt min/avg/max/mdev = 0.031/0.041/0.051/0.010 ms
```

```console
$ on hostA ip neigh
192.168.1.1 dev eth0 lladdr f2:f2:02:68:4b:26 REACHABLE 
```

## Another network needs a gateway

```console
$ on router ip addr add 203.0.113.1/24 dev wan0 && on server ip addr add 203.0.113.20/24 dev eth0

```

```console
$ on hostA ping -c 1 203.0.113.20
ping: connect: Network is unreachable
```

```console
$ on hostA ip route get 203.0.113.20
RTNETLINK answers: Network is unreachable
```

```console
$ on hostA ip route add default via 192.168.1.1

```

```console
$ on hostA ip route get 203.0.113.20
203.0.113.20 via 192.168.1.1 dev eth0 src 192.168.1.10 uid 0 
    cache 
```

## The router has to forward

```console
$ on hostA ping -c 1 -W 1 203.0.113.20
PING 203.0.113.20 (203.0.113.20) 56(84) bytes of data.

--- 203.0.113.20 ping statistics ---
1 packets transmitted, 0 received, 100% packet loss, time 0ms
```

```console
$ on router sysctl net.ipv4.ip_forward
net.ipv4.ip_forward = 0
```

```console
$ on router sysctl -w net.ipv4.ip_forward=1
net.ipv4.ip_forward = 1
```

## Where do the replies go?

```console
$ on hostA ping -c 1 -W 1 203.0.113.20
PING 203.0.113.20 (203.0.113.20) 56(84) bytes of data.

--- 203.0.113.20 ping statistics ---
1 packets transmitted, 0 received, 100% packet loss, time 0ms
```

```console
$ (on server timeout -s KILL 5 tcpdump -lni eth0 -c 1 icmp 2>/dev/null & sleep 0.5; on hostA ping -c1 -W1 203.0.113.20 >/dev/null; wait)
22:58:43.854280 IP 192.168.1.10 > 203.0.113.20: ICMP echo request, id 155, seq 1, length 64
```

```console
$ on server ip route
203.0.113.0/24 dev eth0 proto kernel scope link src 203.0.113.20 
```

## NAT: give the packets a public face

```console
$ on router nft add table ip nat

```

```console
$ on router nft add chain ip nat postrouting '{ type nat hook postrouting priority srcnat; }'

```

```console
$ on router nft add rule ip nat postrouting oifname "wan0" masquerade

```

```console
$ on router nft list ruleset
table ip nat {
	chain postrouting {
		type nat hook postrouting priority srcnat; policy accept;
		oifname "wan0" masquerade
	}
}
```

```console
$ (on server timeout -s KILL 5 tcpdump -lni eth0 -c 2 icmp 2>/dev/null & sleep 0.5; on hostA ping -c1 -W1 203.0.113.20 >/dev/null; wait)
22:58:46.840147 IP 203.0.113.1 > 203.0.113.20: ICMP echo request, id 178, seq 1, length 64
22:58:46.840161 IP 203.0.113.20 > 203.0.113.1: ICMP echo reply, id 178, seq 1, length 64
```

```console
$ on hostA ping -c 2 203.0.113.20
PING 203.0.113.20 (203.0.113.20) 56(84) bytes of data.
64 bytes from 203.0.113.20: icmp_seq=1 ttl=63 time=0.046 ms
64 bytes from 203.0.113.20: icmp_seq=2 ttl=63 time=0.069 ms

--- 203.0.113.20 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1028ms
rtt min/avg/max/mdev = 0.046/0.057/0.069/0.011 ms
```

```console
$ on hostA traceroute -n -q 1 203.0.113.20
traceroute to 203.0.113.20 (203.0.113.20), 30 hops max, 60 byte packets
 1  192.168.1.1  0.049 ms
 2  203.0.113.20  0.025 ms
```

## Quick check

**Question 1.** hostA is 192.168.1.10/24. Does a packet to 192.168.2.5 go straight out, or to the gateway?

**Answer:** To the gateway: with /24, only 192.168.1.x is on hostA's own network — /24 means the first three numbers must match. 192.168.2.x is another network.

**Question 2.** tcpdump on the server shows the ping arriving, but hostA never gets a reply. What's the usual fix?

**Answer:** NAT (masquerade) on the router, so the server can reply — The server can't route back to a private address. With masquerade, it replies to the router, and the router passes it on.

Commands that check the answers (run in the same container, after the lesson):

```console
$ on hostA ip route get 192.168.2.5
192.168.2.5 via 192.168.1.1 dev eth0 src 192.168.1.10 uid 0 
    cache 
```

```console
$ on router nft list chain ip nat postrouting
table ip nat {
	chain postrouting {
		type nat hook postrouting priority srcnat; policy accept;
		oifname "wan0" masquerade
	}
}
```

## Lab exercise

```console
$ sh exercise/lab.sh exercise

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
```

```console
$ sh exercise/check.sh
FAIL  hostA's gateway is '192.168.1.254' — is that the router?
PASS  the server's routing table is unchanged
FAIL  hostA cannot ping the server at 203.0.113.20

RESULT: FAIL (2 check(s) failed)
```

## Files

- `setup.sh` — demo folder
- `ip-mask-gateway-nat.tape` — VHS tape (terminal recording script)
- `polecenia.log` — full test log with exit codes

License: <do decyzji Sewa>
