PRACTICE — lesson 25: systemd timers
------------------------------------
A real systemd runs in this container. There is a cleanup job,
cleanup.service (it runs /usr/local/bin/cleanup once), but nothing
starts it yet. And stats.timer already runs stats.service every hour.
Unit files live in /etc/systemd/system. You are root.

1. Write cleanup.timer so cleanup.service runs every weekday
   (Monday to Friday) at 18:15. If the machine was off at that
   time, the job must run once as soon as it's back. Make the timer
   active now AND after every reboot. Test your schedule with
   systemd-analyze calendar before you trust it.
2. Change stats.timer to run every 15 minutes instead of every
   hour, and make sure systemd really uses the new schedule
   (check with systemctl list-timers or systemctl show).

Check: sh /practice/check.sh     Answer: /practice/solution.md
