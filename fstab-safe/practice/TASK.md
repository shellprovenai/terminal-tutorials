PRACTICE — lesson 26: an fstab that won't break the boot
--------------------------------------------------------
A colleague prepared /work/fstab.new, the lines to add to the app
server's /etc/fstab. The "disks" are image files in /work/disks:
app.img and logs.img. The USB backup disk (/mnt/usb) is plugged in
only now and then, and right now it isn't. Nothing gets mounted
here: you fix and check the file, without rebooting anything.

1. Fix the /var/log/app line. Its disk was reformatted yesterday,
   so the UUID in the file is out of date: take the real one from
   blkid. Also make sure the line would survive `mount -a`:
   findmnt --verify doesn't check the spelling of the options,
   so read them yourself.
2. Make sure the boot never stops because the USB disk is missing,
   while it still gets mounted at boot when it IS plugged in.
   Don't delete or comment out its line, and don't change its UUID.
   Careful: findmnt --verify will still complain about that line.
   Work out whether that's a problem.

Check your file:  findmnt --verify --tab-file /work/fstab.new
Check: sh /practice/check.sh     Answer: /practice/solution.md
