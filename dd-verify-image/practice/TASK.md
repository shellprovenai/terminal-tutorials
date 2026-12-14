PRACTICE — lesson 29: write an image with dd and prove it
---------------------------------------------------------
You downloaded /work/downloads/tinyos.img and its SHA256SUMS.
The "devices" in /work/dev are image files that play USB sticks
(no real device is touched here). Before and after plugging in
your new 256 MB stick, you ran lsblk: see lsblk-before.txt and
lsblk-after.txt in /work/dev. One of the sticks is a colleague's
backup stick, full of data. It must survive.

1. Check the download, find YOUR stick, and write tinyos.img onto
   it with dd (big blocks, really written before dd ends). The
   stick file must keep its size: a real stick can't shrink.
2. Your colleague's /work/verify.sh says BROKEN for every stick,
   even after a perfect write. Fix it so that
   sh /work/verify.sh IMAGE DEVICE says OK (exit 0) when DEVICE
   starts with an exact copy of IMAGE, and BROKEN (exit 1) when
   any byte of the image differs or is missing. It must work for
   any image and any stick size, not just this one.

Check: sh /practice/check.sh     Answer: /practice/solution.md
