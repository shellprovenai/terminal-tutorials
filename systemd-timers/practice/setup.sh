#!/bin/sh
# setup.sh — builds the practice: cleanup.service (a oneshot job with no timer yet) and stats.timer + stats.service
# (running every hour). Meant to run inside the throwaway container from start.sh, where a real systemd runs.
# Touches /work, /usr/local/bin/{cleanup,stats} and the cleanup/stats units in /etc/systemd/system.
set -e
W=${WORK:-/work}
mkdir -p "$W"
U=/etc/systemd/system
systemctl disable --now cleanup.timer stats.timer >/dev/null 2>&1 || true
rm -f "$U/cleanup.timer" "$U/cleanup.service" "$U/stats.timer" "$U/stats.service" /var/log/cleanup.log /var/log/stats.log
printf '#!/bin/sh\nfind /tmp -maxdepth 1 -name "*.tmp" -mtime +7 -delete\necho "cleanup done at $(date +%%T)" | tee -a /var/log/cleanup.log\n' > /usr/local/bin/cleanup
printf '#!/bin/sh\necho "stats: $(ls /var/log | wc -l) log files" | tee -a /var/log/stats.log\n' > /usr/local/bin/stats
chmod +x /usr/local/bin/cleanup /usr/local/bin/stats
printf '[Unit]\nDescription=Clean old temporary files\n\n[Service]\nType=oneshot\nExecStart=/usr/local/bin/cleanup\n' > "$U/cleanup.service"
printf '[Unit]\nDescription=Collect log stats\n\n[Service]\nType=oneshot\nExecStart=/usr/local/bin/stats\n' > "$U/stats.service"
printf '[Unit]\nDescription=Collect log stats every hour\n\n[Timer]\nOnCalendar=hourly\n\n[Install]\nWantedBy=timers.target\n' > "$U/stats.timer"
systemctl daemon-reload
systemctl enable --now stats.timer >/dev/null 2>&1
echo
cat /practice/TASK.md 2>/dev/null || true
