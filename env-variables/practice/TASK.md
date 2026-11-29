PRACTICE — lesson 19: environment variables
-------------------------------------------
/usr/local/bin/show-config prints what it gets from its
environment. Two scripts in /work start it, and both are
broken. Look first:
    cat /work/settings.env /work/run.sh /work/admin.sh
    bash /work/run.sh
    bash /work/admin.sh

1. run.sh loads settings.env, but show-config prints an
   empty REGION and LOG_LEVEL. Fix run.sh so the program
   gets every variable from the file.
   Don't edit settings.env.
2. admin.sh starts show-config as the user app, with sudo.
   Fix it so app gets REGION, but NOT API_TOKEN.
   Keep both export lines in admin.sh.

(nano is installed: nano /work/run.sh)

Check: sh /practice/check.sh
Answer: /practice/solution.md
Start over: sh /practice/setup.sh
