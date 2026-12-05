#!/bin/sh
# setup.sh — builds the practice folder /work/docs (team docs that kim and leo can't share yet), the script
# /work/publish.sh, and three users: kim and leo (in the group editors) and max (not in the group).
# Meant to run inside the throwaway container from start.sh. Only touches /work (and the container's user list).
set -e
W=${WORK:-/work}
getent group editors >/dev/null || groupadd editors
for u in kim leo max; do id "$u" >/dev/null 2>&1 || useradd -m -s /bin/bash "$u"; done
usermod -aG editors kim && usermod -aG editors leo
rm -rf "$W/docs" "$W/publish.sh" /home/kim/staging
mkdir -p "$W/docs/drafts" "$W/docs/howto"
echo "# Team docs" > "$W/docs/README.md"
echo "Q3 plan: ship the new site" > "$W/docs/drafts/plan.md"
echo "How to deploy: run make deploy" > "$W/docs/howto/deploy.md"
echo "Meeting notes, Monday" > "$W/docs/drafts/notes.md"
chown -R kim:kim "$W/docs"
chown leo:leo "$W/docs/drafts/notes.md"
chmod 755 "$W/docs" "$W/docs/drafts" "$W/docs/howto"
chmod 644 "$W/docs/README.md" "$W/docs/drafts/plan.md" "$W/docs/howto/deploy.md" "$W/docs/drafts/notes.md"
cat > "$W/publish.sh" <<'EOF'
#!/bin/sh
# publish.sh — kim runs this to publish the daily report into /work/docs
umask 022
mkdir -p "$HOME/staging"
echo "Daily report $(date +%F): all good" > "$HOME/staging/report.md"
mv "$HOME/staging/report.md" /work/docs/report.md
echo "published /work/docs/report.md"
EOF
chmod 755 "$W/publish.sh"
echo
cat /practice/TASK.md 2>/dev/null || true
