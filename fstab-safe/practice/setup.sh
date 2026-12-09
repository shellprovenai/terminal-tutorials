#!/bin/sh
# setup.sh — builds the practice: two "disks" as image files in /work/disks (app.img and logs.img, ext4) and a test
# fstab /work/fstab.new with three lines: app (fine), logs (wrong UUID and a misspelled option) and a USB backup disk
# that is unplugged (no image file) and has no nofail. Mount points /srv/app, /var/log/app and /mnt/usb are created.
# Meant to run inside the throwaway container from start.sh. Only image files, nothing is mounted, no real disk is touched.
set -e
W=${WORK:-/work}
rm -rf "$W/disks" "$W/fstab.new" "$W/.usb-uuid"
mkdir -p "$W/disks" /srv/app /var/log/app /mnt/usb
cd "$W/disks"
truncate -s 64M app.img && mkfs.ext4 -q -F -L app app.img
truncate -s 64M logs.img && mkfs.ext4 -q -F -L logs logs.img
blkid app.img logs.img >/dev/null
OLD=$(cat /proc/sys/kernel/random/uuid)   # the logs disk was reformatted yesterday: this was its old UUID
USB=$(cat /proc/sys/kernel/random/uuid)   # the USB backup disk: its file system exists, but it isn't plugged in
echo "$USB" > "$W/.usb-uuid"
cat > "$W/fstab.new" <<EOF
# /work/fstab.new — the new lines for the app server (a test copy, not /etc/fstab)
UUID=$(blkid -s UUID -o value app.img) /srv/app ext4 defaults,noatime 0 2
UUID=$OLD /var/log/app ext4 defaults,nodev,noexce 0 2
UUID=$USB /mnt/usb ext4 defaults 0 2
EOF
echo
cat /practice/TASK.md 2>/dev/null || true
