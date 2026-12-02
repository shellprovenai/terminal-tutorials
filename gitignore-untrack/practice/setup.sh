#!/bin/sh
# setup.sh — builds the practice repositories in /work: origin.git (the shared "server" repository),
# site (your clone, with a committed local config and cache folder) and mate (a teammate's clone).
# Meant to run inside the throwaway container from start.sh. Only touches /work.
set -e
W=${WORK:-/work}
rm -rf "$W/origin.git" "$W/site" "$W/mate"
mkdir -p "$W"
cd "$W"
git init -q --bare -b main origin.git
git clone -q origin.git site 2>/dev/null
cd site
git config user.name "You"
git config user.email "you@example.com"
git config color.ui false
mkdir -p config cache
printf '<h1>Our site</h1>\n' > index.html
printf '*.log\n' > .gitignore
printf 'db_host: localhost\ndb_password: hunter2-prod\n' > config/local.yml
printf 'page=index\n' > cache/index.tmp
printf 'page=about\n' > cache/about.tmp
git add . && git commit -qm "Add site"
printf '<p>About us</p>\n' > about.html
git add about.html && git commit -qm "Add about page"
git push -q -u origin main 2>/dev/null
cd "$W" && git clone -q origin.git mate
cd site
echo "hits=42" >> cache/index.tmp
echo
cat /practice/TASK.md 2>/dev/null || true
