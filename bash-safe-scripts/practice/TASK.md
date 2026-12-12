PRACTICE — lesson 28: make an unsafe bash script safe
----------------------------------------------------
/work/archive.sh SRC DEST moves every .log file from the folder
SRC into the folder DEST, then empties SRC/tmp. It works on
easy names, but it is dangerous. Fix it (nano is installed):

1. The script must STOP with a non-zero exit code, without
   moving or deleting anything, when:
   - SRC does not exist (the cd fails),
   - SRC is an empty string, e.g.  bash archive.sh "" /work/out
     Careful: cd "" does not fail, it just stays where you are,
     and "$SRC/tmp/"* would become /tmp/* !
2. Folder and file names with spaces must work: try
     bash archive.sh "/work/demo/app logs" "/work/demo/old logs"
   Both .log files must end up in "old logs", notes.txt stays,
   and "app logs/tmp" is emptied.

Tip: shellcheck archive.sh points at most of the problems.
check.sh runs your script on its own test folders (with a fake
rm that refuses to delete anything outside them).

Check: sh /practice/check.sh     Answer: /practice/solution.md
Start over: sh /practice/setup.sh
