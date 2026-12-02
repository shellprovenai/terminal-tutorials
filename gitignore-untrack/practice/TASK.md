PRACTICE — lesson 22: .gitignore after the fact
-----------------------------------------------
/work/site is your clone of a small website. /work/origin.git is the
shared server, and /work/mate is a teammate who already pulled
everything. Someone committed things that never belonged in Git:
config/local.yml (with the database password) and the cache/ folder.
Git keeps showing cache/ as modified.

1. Make Git ignore config/local.yml and the whole cache/ folder from
   now on: add rules to .gitignore and stop tracking them. All these
   files must stay on your disk. Commit and push to origin.
2. The old password is still in history, so treat it as leaked:
   change db_password in your config/local.yml to a new value (it
   must never end up in a commit). Then commit and push an example
   file config/local.yml.example with the line
   db_password: CHANGE_ME
   so your teammate can recreate the file their next pull deletes.

Check: sh /practice/check.sh     Answer: /practice/solution.md
