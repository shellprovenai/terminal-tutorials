#!/usr/bin/env bash
# Demo folder used in the video. Run in an empty directory (ideally in a container):
#   podman run --rm -it docker.io/library/debian:13 bash
set -euo pipefail
# needs: apt-get install -y iproute2 iputils-ping traceroute nftables tcpdump ipcalc procps
mkdir -p /lab && cd /lab
sh exercise/lab.sh wires
on router sysctl -q -w net.ipv4.ip_forward=0
