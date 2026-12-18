#!/bin/sh
# lab.sh — builds the lesson 31 lab INSIDE one container: four network namespaces (hostA, r1, r2, server)
# joined by virtual cables (veth). r1 and r2 have TWO links between them: a main one and a backup one.
# Nothing here touches the real network of your computer.
#   sh lab.sh lesson    -> cables, addresses, forwarding; no routes between the two LANs (the lesson adds them on screen)
#   sh lab.sh exercise  -> the full lab with two deliberate mistakes for you to find (see TASK.md)
# Lab environment, RFC 1918 addresses only — not production.
set -e
MODE=${1:-exercise}

# "on NODE COMMAND" runs a command inside a lab namespace. On a normal Linux machine this is
# "sudo ip netns exec NODE COMMAND"; a rootless container cannot remount /sys, so we use nsenter.
printf '#!/bin/sh\nn=$1; shift\nexec nsenter --net=/run/netns/"$n" "$@"\n' > /usr/local/bin/on && chmod +x /usr/local/bin/on

for n in hostA r1 r2 server; do ip netns del $n 2>/dev/null || true; ip netns add $n; on $n ip link set lo up; done
cable() {  # cable NODE1 IF1 NODE2 IF2
  ip link add tmp1 type veth peer name tmp2
  ip link set tmp1 netns "$1"; on "$1" ip link set tmp1 name "$2"; on "$1" ip link set "$2" up
  ip link set tmp2 netns "$3"; on "$3" ip link set tmp2 name "$4"; on "$3" ip link set "$4" up
}
cable hostA eth0 r1 lan0
cable r1 main0 r2 main0
cable r1 back0 r2 back0
cable r2 lan0 server eth0

on hostA  ip addr add 10.1.0.10/24 dev eth0
on r1     ip addr add 10.1.0.1/24  dev lan0
on r1     ip addr add 10.0.12.1/30 dev main0
on r1     ip addr add 10.0.21.1/30 dev back0
on r2     ip addr add 10.0.12.2/30 dev main0
on r2     ip addr add 10.0.21.2/30 dev back0
on r2     ip addr add 10.2.0.1/24  dev lan0
on server ip addr add 10.2.0.20/24 dev eth0
on hostA  ip route add default via 10.1.0.1
on server ip route add default via 10.2.0.1
for r in r1 r2; do on $r sysctl -q -w net.ipv4.ip_forward=1; done

[ "$MODE" = lesson ] && exit 0

on r1 ip route add 10.2.0.0/24 via 10.0.12.2                  # main path
on r1 ip route add 10.2.0.0/24 via 10.0.21.2 metric 200       # backup path
on r2 ip route add 10.1.0.0/24 via 10.0.12.1                  # main path back... and that's all (mistake 1, on purpose)
                                                              # mistake 2: r2 keeps using routes on a dead link (kernel default)
on r1 ip link set main0 down                                  # the main cable "fails" — leave it down
echo
cat "$(dirname "$0")/TASK.md"
