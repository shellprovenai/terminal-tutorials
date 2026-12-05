# Solution — lesson 24 practice

**Part 1: a real shared folder.** Give everything the group `editors` with `chgrp -R` (owners stay as they are), then set
the folders and the files separately with `find`: folders `2775` (the 2 is setgid, so new files inherit the group
`editors`), files `664` (the group may write). Nothing gets write access for others, so max stays out.

**Part 2: the publish script.** It has two problems. `umask 022` creates the report read-only for the group: change it
to `umask 002`. And `mv` keeps the file's old group (kim), because setgid only applies to files *created* in the folder.
Copy the file instead (`cp` creates a new file, which inherits `editors`), or run `chgrp editors` on it after the move.
Careful: `cp -a` would keep the old group too.

```sh
chgrp -R editors /work/docs && find /work/docs -type d -exec chmod 2775 {} + && find /work/docs -type f -exec chmod 664 {} +
sed -i -e 's/^umask 022$/umask 002/' -e 's|^mv "$HOME/staging/report.md"|cp "$HOME/staging/report.md"|' /work/publish.sh
```

Then run `sh /practice/check.sh`: all checks should say PASS.
