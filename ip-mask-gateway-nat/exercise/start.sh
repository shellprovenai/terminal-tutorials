#!/bin/sh
# start.sh — starts the lesson 30 lab in a throwaway container (removed when you type exit).
# Your computer's network is not changed: the lab lives in network namespaces inside the container.
# Tested with rootless podman 5.4 on Debian 13. Lab environment, private addresses only — not production.
set -e
cd "$(dirname "$0")"
ENGINE=${ENGINE:-$(command -v podman || command -v docker || true)}
[ -n "$ENGINE" ] || { echo "Please install podman (or docker) first."; exit 1; }
exec "$ENGINE" run --rm -it --name lab30 --hostname lab30 \
  --cap-add NET_ADMIN --cap-add SYS_ADMIN --cap-add NET_RAW --security-opt systempaths=unconfined \
  -v "$PWD":/lab/exercise:ro,Z -w /lab docker.io/library/debian:13 \
  sh -c 'echo "Installing lab tools (about a minute)..."; apt-get -qq update >/dev/null &&
         DEBIAN_FRONTEND=noninteractive apt-get -qq install -y --no-install-recommends iproute2 iputils-ping traceroute nftables tcpdump ipcalc procps >/dev/null &&
         sh /lab/exercise/lab.sh exercise && exec bash'
