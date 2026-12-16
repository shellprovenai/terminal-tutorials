#!/bin/sh
# lab.sh — builds the lesson 30 lab INSIDE one container: three network namespaces (hostA, router, server)
# joined by virtual cables (veth). Nothing here touches the real network of your computer.
#   sh lab.sh wires     -> namespaces and cables only, no addresses (the lesson builds the rest on screen)
#   sh lab.sh exercise  -> the full lab with two deliberate mistakes for you to find (see TASK.md)
# Lab environment, RFC 1918 / RFC 5737 addresses only — not production.
set -e
MODE=${1:-exercise}

# "on NODE COMMAND" runs a command inside a lab namespace. On a normal Linux machine this is
# "sudo ip netns exec NODE COMMAND"; a rootless container cannot remount /sys, so we use nsenter.
printf '#!/bin/sh\nn=$1; shift\nexec nsenter --net=/run/netns/"$n" "$@"\n' > /usr/local/bin/on && chmod +x /usr/local/bin/on

for n in hostA router server; do ip netns del $n 2>/dev/null || true; ip netns add $n; on $n ip link set lo up; done
cable() {  # cable NODE1 IF1 NODE2 IF2
  ip link add tmp1 type veth peer name tmp2
  ip link set tmp1 netns "$1"; on "$1" ip link set tmp1 name "$2"; on "$1" ip link set "$2" up
  ip link set tmp2 netns "$3"; on "$3" ip link set tmp2 name "$4"; on "$3" ip link set "$4" up
}
cable hostA eth0 router lan0
cable router wan0 server eth0

[ "$MODE" = wires ] && exit 0

on hostA ip addr add 192.168.1.10/24 dev eth0
on router ip addr add 192.168.1.1/24  dev lan0
on router ip addr add 203.0.113.1/24  dev wan0
on server ip addr add 203.0.113.20/24 dev eth0
on router sysctl -q -w net.ipv4.ip_forward=1
on hostA ip route add default via 192.168.1.254      # mistake 1 (on purpose)
                                                     # mistake 2: the router has no NAT rule
echo
cat "$(dirname "$0")/TASK.md"
