# Solution — lesson 21 practice

**Part 1: get dark-mode back.** A branch is just a name for a commit. `git branch -D` removed the name, but the commits
are still there, and the reflog remembers them. `git log -g --grep` searches the reflog by commit message; `-1` takes the
newest match, "Finish dark theme colors", so the branch comes back with both commits (its parent is "Start dark theme").
Picking "Start dark theme" would bring back only half of the work.

**Part 2: merge, then clean up safely.** Both main and feature/contact have new commits, so `git merge` makes a merge
commit with two parents. Then lowercase `git branch -d` deletes feature/contact and feature/footer, because their work is
in main. Don't reach for capital `-D` (or `git branch -D dark-mode`): `-d` would refuse to delete dark-mode, and that
refusal is exactly the safety net you want.

```sh
cd /work/site && git branch dark-mode $(git log -g --format=%h --grep="dark theme colors" -1)
cd /work/site && git merge --no-edit feature/contact && git branch -d feature/contact feature/footer
```

Then run `sh /practice/check.sh`: all checks should say PASS.
