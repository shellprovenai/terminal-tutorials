# Solution — lesson 22 practice

**Part 1: ignore files that are already committed.** `.gitignore` only applies to untracked files, so a rule alone
changes nothing. Add the rules, then `git rm --cached` removes the files from Git's index and leaves them on disk
(plain `git rm` would delete them). A folder needs `-r`. Commit and push.

**Part 2: the leaked password.** Untracking doesn't erase the past: `git show HEAD~1:config/local.yml` still prints the
old password, so change it. The file is ignored now, so the new value stays on your disk. Your teammate's next pull
deletes their `config/local.yml` (to Git, your commit deleted it), so commit an example file they can copy.

```sh
cd /work/site && printf 'config/local.yml\ncache/\n' >> .gitignore && git rm -q --cached config/local.yml && git rm -q -r --cached cache && git add .gitignore && git commit -qm "Stop tracking local config and cache" && git push -q origin main
cd /work/site && sed -i 's/^db_password:.*/db_password: n3w-Secret-42/' config/local.yml && printf 'db_password: CHANGE_ME\n' > config/local.yml.example && git add config/local.yml.example && git commit -qm "Add example config" && git push -q origin main
```

Then run `sh /practice/check.sh`: all checks should say PASS.
