# Solution — lesson 29 practice

**Part 1: check, find, write.** `sha256sum -c SHA256SUMS` (run in /work/downloads) says `tinyos.img: OK`. Compare the two
lsblk listings: the device that appeared is `sdc`, 256M, the size of your stick. `sdb` (64M) was there before, it's the
colleague's stick. Then write with `bs=4M` (big blocks) and `conv=fsync` (really written before dd ends). `notrunc` is only
needed because sdc here is a file: without it dd would cut the file down to the image's size. Read `of=` twice: `of=sdb`
would wipe the colleague's backup.

**Part 2: verify only the image's bytes.** The stick is bigger than the image, so a checksum of the whole stick never
matches, even after a perfect write. Checksum only the first `stat -c %s` bytes of the device (the image's size), taken from
the image itself, so it works for any image. `cmp -n "$(stat -c %s "$img")" "$img" "$dev"` would work too.

```sh
cd /work/downloads && sha256sum -c SHA256SUMS && dd if=tinyos.img of=/work/dev/sdc bs=4M conv=fsync,notrunc status=progress
sed -i 's#sha256sum < "$dev"#head -c "$(stat -c %s "$img")" "$dev" | sha256sum#' /work/verify.sh
```

Then run `sh /work/verify.sh /work/downloads/tinyos.img /work/dev/sdc` (it should say OK) and `sh /practice/check.sh`: all
checks should say PASS.
