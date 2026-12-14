#!/bin/sh
# setup.sh — builds the practice in /work: a downloaded image /work/downloads/tinyos.img (random data, a size that is not
# a multiple of 4 MiB) with its SHA256SUMS, two pretend USB sticks as image files (/work/dev/sdb: a colleague's 64 MB
# backup stick with data on it, /work/dev/sdc: your empty 256 MB stick), lsblk listings from before and after plugging
# your stick in, and a colleague's /work/verify.sh that checksums the whole stick (the trap).
# Meant to run inside the throwaway container from start.sh. Only image files, no real device is touched.
set -e
W=${WORK:-/work}
rm -rf "$W/downloads" "$W/dev" "$W/verify.sh" /root/.practice29
mkdir -p "$W/downloads" "$W/dev" /root/.practice29
cd "$W/downloads"
head -c $((30 * 1024 * 1024 + 777)) /dev/urandom > tinyos.img
sha256sum tinyos.img > SHA256SUMS
cd "$W/dev"
head -c 64M /dev/urandom > sdb                       # the colleague's backup stick: full of data
sha256sum < sdb > /root/.practice29/sdb.sha256       # so check.sh can tell whether it was overwritten
truncate -s 256M sdc                                 # your new stick
cat > lsblk-before.txt <<'EOF'
$ lsblk -o NAME,SIZE,TYPE      # before plugging in your stick
NAME   SIZE TYPE
sda     60G disk
`-sda1  60G part
sdb     64M disk
EOF
cat > lsblk-after.txt <<'EOF'
$ lsblk -o NAME,SIZE,TYPE      # after plugging in your 256 MB stick
NAME   SIZE TYPE
sda     60G disk
`-sda1  60G part
sdb     64M disk
sdc    256M disk
EOF
cat > "$W/verify.sh" <<'EOF'
#!/bin/sh
# verify.sh IMAGE DEVICE — tells you whether DEVICE holds a correct copy of IMAGE
img=$1; dev=$2
if [ "$(sha256sum < "$img")" = "$(sha256sum < "$dev")" ]; then
  echo "OK: $dev holds $img"
else
  echo "BROKEN: $dev does not match $img"; exit 1
fi
EOF
chmod 755 "$W/verify.sh"
echo
cat /practice/TASK.md 2>/dev/null || true
