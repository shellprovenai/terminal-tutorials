#!/bin/sh
# setup.sh — builds the practice files /work/ps.txt (a process list with aligned columns) and /work/sales.csv (orders).
# Meant to run inside the throwaway container from start.sh. Only touches /work.
set -e
W=${WORK:-/work}
mkdir -p "$W"
cd "$W"
rm -f ps.txt sales.csv users.txt top3.txt
printf '%s\n' \
  '  PID USER      %MEM COMMAND' \
  '    1 root       0.1 init' \
  '   87 www-data   2.3 nginx' \
  '  120 root       0.4 cron' \
  '  455 alice      5.0 vim' \
  '    7 root       0.0 kthreadd' \
  ' 1022 www-data   2.1 nginx' \
  ' 2301 bob        1.2 bash' \
  '   33 root       0.2 sshd' \
  ' 4410 alice      3.3 python3' \
  ' 9876 www-data   2.2 nginx' \
  '  640 root       0.6 rsyslogd' > ps.txt
printf '%s\n' \
  'id,product,amount' \
  '1,cable,7' \
  '2,mouse,45' \
  '3,monitor,120' \
  '4,adapter,9' \
  '5,keyboard,300' \
  '6,laptop,1000' \
  '7,headset,80' \
  '8,webcam,15' > sales.csv
echo
cat /practice/TASK.md 2>/dev/null || true
