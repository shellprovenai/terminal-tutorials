#!/bin/sh
# start.sh — opens the lesson 25 practice in a throwaway container with a real systemd (removed when you type exit).
# Nothing on your computer is changed: the practice folder is mounted read-only, the work happens inside the container.
# Tested with rootless podman 5.4 on Debian 13 (--systemd=always). With docker, systemd needs --privileged and the host's
# cgroups (set below); that variant was not tested.
set -e
cd "$(dirname "$0")"
ENGINE=${ENGINE:-$(command -v podman || command -v docker || true)}
[ -n "$ENGINE" ] || { echo "Please install podman (or docker) first."; exit 1; }
NAME=practice25
case "$(basename "$ENGINE")" in
  podman) SYSD="--systemd=always" ;;
  *) SYSD="--privileged --cgroupns=host -v /sys/fs/cgroup:/sys/fs/cgroup:rw --tmpfs /run --tmpfs /run/lock" ;;
esac
"$ENGINE" rm -f "$NAME" >/dev/null 2>&1 || true
trap '"$ENGINE" rm -f "$NAME" >/dev/null 2>&1 || true' EXIT
echo "Installing systemd and booting it (about a minute)..."
"$ENGINE" run -d --rm --name "$NAME" --hostname practice $SYSD \
  -v "$PWD":/practice:ro,Z -w / docker.io/library/debian:13 \
  sh -c 'apt-get -qq update >/dev/null && DEBIAN_FRONTEND=noninteractive apt-get -qq install -y --no-install-recommends systemd systemd-sysv dbus >/dev/null && exec /lib/systemd/systemd' >/dev/null
i=0
until "$ENGINE" exec "$NAME" systemctl is-system-running 2>/dev/null | grep -Eq '^(running|degraded)$'; do
  i=$((i + 1)); [ $i -lt 150 ] || { echo "systemd did not start in the container."; exit 1; }
  sleep 2
done
"$ENGINE" exec -it -w / "$NAME" sh -c 'mkdir -p /work && sh /practice/setup.sh && cd /work && exec bash' || true
