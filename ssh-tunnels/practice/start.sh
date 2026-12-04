#!/bin/sh
# start.sh — opens the lesson 23 practice in a throwaway container (removed when you type exit).
# Nothing on your computer is changed: the practice folder is mounted read-only; sshd, the keys and the tunnels stay inside the container.
# Server and client are the same container (localhost); no traffic leaves it.
# Tested with rootless podman on Debian 13. Works with docker too.
set -e
cd "$(dirname "$0")"
ENGINE=${ENGINE:-$(command -v podman || command -v docker || true)}
[ -n "$ENGINE" ] || { echo "Please install podman (or docker) first."; exit 1; }
exec "$ENGINE" run --rm -it --name practice23 --hostname practice \
  -v "$PWD":/practice:ro,Z -w / docker.io/library/debian:13 \
  sh -c 'mkdir -p /work && echo "Installing tools (about a minute)..."; apt-get -qq update >/dev/null && DEBIAN_FRONTEND=noninteractive apt-get -qq install -y --no-install-recommends openssh-server openssh-client curl python3 iproute2 procps nano >/dev/null && sh /practice/setup.sh && cd /root && exec bash'
