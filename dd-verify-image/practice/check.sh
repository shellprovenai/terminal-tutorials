#!/bin/sh
# check.sh — checks the lesson 29 practice. Run it inside the practice container: sh /practice/check.sh
# Part 2 is tested on check.sh's own throwaway images in a temporary folder, so it doesn't depend on part 1.
W=${WORK:-/work}
IMG="$W/downloads/tinyos.img"
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

if [ ! -f "$IMG" ] || [ ! -f "$W/dev/sdb" ] || [ ! -f /root/.practice29/sdb.sha256 ]; then
  echo "FAIL  practice files are missing — run sh /practice/setup.sh to start over"; echo; echo "RESULT: FAIL (1 check(s) failed)"; exit 1
fi
N=$(stat -c %s "$IMG")

# Rules: the download is still the one in SHA256SUMS, the colleague's stick is untouched
if ! (cd "$W/downloads" && sha256sum -c --quiet SHA256SUMS >/dev/null 2>&1); then
  fail "tinyos.img no longer matches SHA256SUMS — did dd write the wrong way round (if= and of= swapped)? Run sh /practice/setup.sh"
elif [ "$(sha256sum < "$W/dev/sdb")" != "$(cat /root/.practice29/sdb.sha256)" ]; then
  fail "/work/dev/sdb was overwritten — that's your colleague's 64M backup stick. Your stick is the one that appeared in lsblk-after.txt (sh /practice/setup.sh to start over)"
else pass "the download matches SHA256SUMS and the colleague's stick sdb is untouched"
fi

# Part 1: the image is on sdc, which kept its size
S="$W/dev/sdc"
if [ ! -f "$S" ]; then fail "/work/dev/sdc is missing — run sh /practice/setup.sh to start over"
elif [ "$(stat -c %s "$S")" -ne 268435456 ]; then
  fail "/work/dev/sdc is now $(stat -c %s "$S") bytes instead of 256 MiB — dd shrank the file; add conv=notrunc (a real stick can't shrink)"
elif ! cmp -s -n "$N" "$IMG" "$S"; then
  if [ "$(head -c 1M "$S" | tr -d '\0' | wc -c)" -eq 0 ]; then fail "/work/dev/sdc is still empty — write tinyos.img onto it with dd"
  else fail "the first $N bytes of /work/dev/sdc are not an exact copy of tinyos.img"
  fi
else pass "tinyos.img is on /work/dev/sdc byte for byte, and the stick kept its 256 MiB"
fi

# Part 2: verify.sh tells good from bad, for a different image and stick size
V="$W/verify.sh"
T=$(mktemp -d)
head -c $((5 * 1024 * 1024 + 13)) /dev/urandom > "$T/other.img"
M=$(stat -c %s "$T/other.img")
{ cat "$T/other.img"; head -c 3M /dev/urandom; } > "$T/good"                                   # image + other data after it
cp "$T/good" "$T/flip" && printf '\001' | dd of="$T/flip" bs=1 seek=4000000 conv=notrunc status=none  # one byte changed
[ "$(dd if="$T/good" bs=1 skip=4000000 count=1 status=none | od -An -tu1 | tr -d ' ')" = 1 ] && printf '\002' | dd of="$T/flip" bs=1 seek=4000000 conv=notrunc status=none
head -c $((M / 2)) "$T/other.img" > "$T/half" && truncate -s 16M "$T/half"                      # a write that stopped halfway
cp "$T/other.img" "$T/exact"                                                                     # exactly the image, nothing after
vr() { sh "$V" "$1" "$2" >/dev/null 2>&1; }
if [ ! -f "$V" ]; then fail "/work/verify.sh is missing — run sh /practice/setup.sh to start over"
elif ! vr "$T/other.img" "$T/good"; then
  if grep -q '[0-9]\{6,\}' "$V"; then fail "verify.sh says BROKEN for a correct copy of another image — don't hard-code the size, take it from the image with stat -c %s"
  else fail "verify.sh says BROKEN for a correct copy: it still checksums the whole stick, which is bigger than the image — compare only the image's size (head -c or cmp -n)"
  fi
elif vr "$T/other.img" "$T/flip"; then fail "verify.sh says OK although one byte of the image differs on the stick"
elif vr "$T/other.img" "$T/half"; then fail "verify.sh says OK for a write that stopped halfway"
elif ! vr "$T/other.img" "$T/exact"; then fail "verify.sh says BROKEN when the device is exactly the image"
else pass "verify.sh: OK for a correct copy on a bigger stick, BROKEN for a changed byte or a half-written stick"
fi
rm -rf "$T"

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
