#!/bin/sh
# setup.sh — prepares the lesson 19 practice: a small program that prints its environment (/usr/local/bin/show-config),
# a settings file and two broken start scripts in /work, and a second user called app.
# Meant to run inside the throwaway container from start.sh. Running it again resets everything.
set -e
W=${WORK:-/work}
mkdir -p "$W"
id app >/dev/null 2>&1 || useradd -m -s /bin/bash app
cat > /usr/local/bin/show-config <<'EOF'
#!/bin/sh
# show-config — prints who runs it and what it finds in its environment
echo "user=$(id -un)"
echo "REGION=[$REGION]"
echo "LOG_LEVEL=[$LOG_LEVEL]"
echo "API_TOKEN=[$API_TOKEN]"
EOF
chmod 755 /usr/local/bin/show-config
printf 'REGION=eu-west\nLOG_LEVEL=debug\n' > "$W/settings.env"
cat > "$W/run.sh" <<'EOF'
#!/bin/bash
# run.sh — loads the settings, then starts the program
source /work/settings.env
/usr/local/bin/show-config
EOF
cat > "$W/admin.sh" <<'EOF'
#!/bin/bash
# admin.sh — root starts the program as the user app
export REGION=eu-west
export API_TOKEN=root-only-4711
sudo -u app /usr/local/bin/show-config
EOF
chmod +x "$W/run.sh" "$W/admin.sh"
echo
cat /practice/TASK.md 2>/dev/null || true
