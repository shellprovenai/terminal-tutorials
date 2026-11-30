#!/bin/sh
# setup.sh — builds the practice repository /work/site: main, a merged branch feature/footer, a diverged branch
# feature/contact, and a branch dark-mode that was force-deleted "by accident" (its commits are still in the reflog).
# Meant to run inside the throwaway container from start.sh. Only touches /work.
set -e
W=${WORK:-/work}
rm -rf "$W/site"
mkdir -p "$W/site"
cd "$W/site"
git init -q -b main
git config user.name "You"
git config user.email "you@example.com"
git config color.ui false
printf '<h1>Our site</h1>\n' > index.html
printf 'body { color: black; }\n' > style.css
git add . && git commit -qm "First version"
git switch -q -c feature/footer
printf '<footer>(c) Our site</footer>\n' > footer.html
git add . && git commit -qm "Add footer"
git switch -q main && git merge -q feature/footer
git switch -q -c feature/contact
printf '<form>Contact us</form>\n' > contact.html
git add . && git commit -qm "Add contact page"
git switch -q -c dark-mode main
printf 'body { color: white; background: #111; }\n' > style.css
git commit -qam "Start dark theme"
printf 'body { color: #eee; background: #111; }\na { color: #8cf; }\n' > style.css
git commit -qam "Finish dark theme colors"
git switch -q main
printf '<h1>Our site</h1>\n<p>Welcome!</p>\n' > index.html
git commit -qam "Add welcome text"
git branch -q -D dark-mode
echo
cat /practice/TASK.md 2>/dev/null || true
