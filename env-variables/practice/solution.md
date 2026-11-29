# Solution — lesson 19 practice

**Part 1: export what you load.** `source` only sets shell variables, and `settings.env` has no `export` lines, so the
program started by `run.sh` gets nothing. Put `set -a` before the `source` line and `set +a` after it: every variable
assigned in between is exported.

**Part 2: name the variable for sudo.** sudo resets the environment, so the user app gets neither variable.
`--preserve-env=REGION` lets exactly that one through. Plain `-E` would pass `API_TOKEN` to app as well.

The two changed lines:

```
# /work/run.sh
set -a; source /work/settings.env; set +a
# /work/admin.sh
sudo -u app --preserve-env=REGION /usr/local/bin/show-config
```

From the shell, one part per line (or make the same edits with nano):

```sh
sed -i 's|^source /work/settings.env$|set -a; source /work/settings.env; set +a|' /work/run.sh
sed -i 's|^sudo -u app |sudo -u app --preserve-env=REGION |' /work/admin.sh
```

Then run `sh /practice/check.sh`: all checks should say PASS.
