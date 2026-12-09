# Solution — lesson 26 practice

**Part 1: the logs line.** The disk was reformatted, and mkfs gives a file system a new UUID, so the old one in the file
points at nothing. That's the `[E] unreachable on boot required source` from findmnt, and on a real server the boot would
wait for that disk and end in emergency mode. Copy the real UUID from `blkid -s UUID -o value` instead of typing it.
The second problem is `noexce`: findmnt --verify doesn't know which options exist, so it says nothing about it, but
`mount -a` (and the boot) would refuse the line. It should be `noexec`.

**Part 2: the USB disk.** Add `nofail` to its options. The boot then goes on without the disk when it's missing, and still
mounts it when it's there. `noauto` would never mount it at boot, and deleting the line or changing the UUID only hides the
problem. The trap: findmnt --verify still shows `[E]` for /mnt/usb, because findmnt doesn't take nofail into account.
That error is expected. The other two lines must have no errors.

```sh
sed -i -e "s|^UUID=[^ ]* /var/log/app |UUID=$(blkid -s UUID -o value /work/disks/logs.img) /var/log/app |" -e 's/noexce/noexec/' /work/fstab.new
sed -i '/ \/mnt\/usb /s/ defaults / defaults,nofail /' /work/fstab.new
```

Then check with `findmnt --verify --tab-file /work/fstab.new` (only the USB line has an `[E]`) and run
`sh /practice/check.sh`: all checks should say PASS. On a real server you'd then run `sudo mount -a` before rebooting.
