PRACTICE — lesson 21: Git branches without fear
-----------------------------------------------
/work/site is a small website repository. You're on main.
Oops: a minute ago you ran `git branch -D dark-mode` by accident.
That branch had two unmerged commits ("Start dark theme" and
"Finish dark theme colors") and it is not finished yet.

1. Get the branch dark-mode back, with BOTH of its commits.
   Don't merge it into main.
2. Merge feature/contact into main (main has a new commit of its
   own too). Then delete every branch that is fully merged into
   main, and only those. Careful: dark-mode must survive the
   clean-up. Let git tell you what is safe to delete.

Check: sh /practice/check.sh     Answer: /practice/solution.md
