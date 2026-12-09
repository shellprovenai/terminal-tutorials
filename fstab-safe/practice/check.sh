#!/bin/sh
# check.sh — checks the lesson 26 practice. Run it inside the practice container: sh /practice/check.sh
# Only reads /work/fstab.new and the image files; nothing is mounted.
W=${WORK:-/work}
F="$W/fstab.new"
D="$W/disks"
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
OK_OPTS=" defaults rw ro noatime relatime nodiratime nodev nosuid noexec exec dev suid auto noauto nofail user nouser users sync async discard errors=remount-ro x-systemd.device-timeout=10s "

if [ ! -f "$F" ] || [ ! -f "$D/app.img" ] || [ ! -f "$D/logs.img" ] || [ ! -f "$W/.usb-uuid" ]; then
  echo "FAIL  practice files are missing — run sh /practice/setup.sh to start over"; echo; echo "RESULT: FAIL (1 check(s) failed)"; exit 1
fi
APP=$(blkid -s UUID -o value "$D/app.img"); LOGS=$(blkid -s UUID -o value "$D/logs.img"); USB=$(cat "$W/.usb-uuid")
lines=$(grep -v '^[[:space:]]*#' "$F" | grep -c .)
line() { grep -v '^[[:space:]]*#' "$F" | awk -v t="$1" '$2 == t'; }
la=$(line /srv/app); ll=$(line /var/log/app); lu=$(line /mnt/usb)

# Rules: three lines, six fields each, the app line untouched
bad6=$(grep -v '^[[:space:]]*#' "$F" | grep . | awk 'NF != 6' | wc -l)
if [ -z "$lu" ]; then fail "the /mnt/usb line is gone or commented out — keep it, the fix is an option, not deleting the disk"
elif [ "$lines" -ne 3 ]; then fail "/work/fstab.new should have exactly 3 entries (it has $lines)"
elif [ "$bad6" -ne 0 ]; then fail "$bad6 line(s) don't have the six fields: source, target, type, options, dump, pass"
elif [ "$(echo "$la" | awk '{print $1, $3, $4, $5, $6}')" != "UUID=$APP ext4 defaults,noatime 0 2" ]; then
  fail "the /srv/app line was changed — it was already correct"
else pass "three entries with six fields each, the /srv/app line unchanged"
fi
[ "$bad6" -eq 0 ] || { echo; echo "RESULT: FAIL ($fails check(s) failed)"; exit 1; }   # findmnt can crash on broken lines

V=$(findmnt --verify --tab-file "$F" 2>&1)
# findmnt prints each target, then its [W]/[E] lines; collect the errors per target
errs=$(echo "$V" | awk '/^\// {t=$1} /\[E\]/ {print t}')

# Part 1a: the right UUID for the logs disk
src=$(echo "$ll" | awk '{print $1}')
if [ "$src" = "UUID=$LOGS" ]; then
  if echo "$errs" | grep -qx /var/log/app; then fail "findmnt --verify still reports an error for /var/log/app"
  else pass "/var/log/app uses the real UUID of logs.img, findmnt --verify finds it"
  fi
elif echo "$src" | grep -q '^/dev/\|^LABEL='; then fail "/var/log/app should use the UUID (from blkid), not $src"
else fail "/var/log/app still has a UUID that no disk has: copy it from blkid -s UUID -o value /work/disks/logs.img"
fi

# Part 1b: every option spelled right (findmnt --verify doesn't check this, mount -a would fail)
badopt=""
for o in $(grep -v '^[[:space:]]*#' "$F" | awk 'NF == 6 {print $4}' | tr ',' ' '); do
  case "$OK_OPTS" in *" $o "*) ;; *) badopt="$badopt $o" ;; esac
done
if [ -n "$badopt" ]; then fail "unknown mount option(s):$badopt — findmnt --verify lets this through, but mount -a (and the boot) would fail"
elif ! echo "$ll" | awk '{print $4}' | tr ',' '\n' | grep -qx noexec; then fail "the /var/log/app line lost its noexec option — fix the spelling, don't drop it"
else pass "all mount options are spelled right (the one findmnt --verify can't catch)"
fi

# Part 2: the USB disk — nofail, not noauto, same UUID
uo=$(echo "$lu" | awk '{print $4}' | tr ',' '\n')
if [ "$(echo "$lu" | awk '{print $1}')" != "UUID=$USB" ]; then fail "the UUID of the /mnt/usb line was changed — it is right, the disk is just unplugged"
elif echo "$uo" | grep -qx noauto; then fail "noauto would stop the USB disk from being mounted at boot even when it's plugged in — use nofail"
elif ! echo "$uo" | grep -qx nofail; then fail "the boot would still stop and wait for the missing USB disk — add the nofail option to its line"
else pass "/mnt/usb has nofail: a missing USB disk no longer stops the boot"
fi

# The trap: the only error left must be the unplugged USB disk
other=$(echo "$errs" | grep -vx /mnt/usb | grep -c .)
if [ "$other" -eq 0 ] && echo "$V" | grep -q '^0 parse errors'; then
  pass "findmnt --verify: the only [E] left is the USB disk — expected, findmnt still flags a missing nofail disk"
else fail "findmnt --verify still reports errors for: $(echo "$errs" | grep -vx /mnt/usb | tr '\n' ' ')"
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
