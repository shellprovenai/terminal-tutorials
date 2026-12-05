PRACTICE — lesson 24: a shared folder without 777
-------------------------------------------------
kim and leo write the team docs in /work/docs. Both are in the
group editors, max is not. Right now leo can't change kim's files,
and new files keep getting their creator's personal group.
You are root. Don't use 777 or 666, and don't change who owns files.

1. Make /work/docs a real shared folder for the group editors:
   every folder in it (including /work/docs itself) gets mode 2775,
   every file gets 664, everything belongs to the group editors.
   max must not be able to change anything.
2. kim publishes the daily report with /work/publish.sh (she runs
   it as herself: sh /work/publish.sh). The report it puts into
   /work/docs is still not editable by leo, even after part 1.
   Fix the script so leo can edit the report it publishes.
   Hint: there are two problems in it.

Check: sh /practice/check.sh     Answer: /practice/solution.md
