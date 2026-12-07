#!/bin/sh
# check.sh — checks the lesson 25 practice. Run it inside the practice container: sh /practice/check.sh
U=/etc/systemd/system
fails=0
pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
prop() { systemctl show "$1" -p "$2" --value 2>/dev/null; }

if ! systemctl is-system-running >/dev/null 2>&1 && [ "$(systemctl is-system-running 2>/dev/null)" != degraded ]; then
  echo "FAIL  systemd is not running in this container — open the practice with practice/start.sh"
  echo; echo "RESULT: FAIL (1 check(s) failed)"; exit 1
fi

# The jobs themselves are unchanged
if grep -q '^ExecStart=/usr/local/bin/cleanup$' "$U/cleanup.service" 2>/dev/null && grep -q '^ExecStart=/usr/local/bin/stats$' "$U/stats.service" 2>/dev/null; then
  pass "cleanup.service and stats.service are unchanged"
else fail "cleanup.service or stats.service was changed or removed — run sh /practice/setup.sh to start over"
fi

# Part 1: cleanup.timer
T=cleanup.timer
cal=$(prop $T TimersCalendar)
if [ ! -f "$U/$T" ]; then
  fail "$U/$T does not exist yet"
elif [ "$(prop $T LoadState)" != loaded ]; then
  fail "systemd can't load $T (systemctl status $T) — did you run systemctl daemon-reload?"
elif [ "$(prop $T NeedDaemonReload)" = yes ]; then
  fail "$T changed on disk, but systemd still has the old version — run systemctl daemon-reload, then restart the timer"
elif ! echo "$cal" | grep -q 'OnCalendar=Mon\.\.Fri \*-\*-\* 18:15:00 ;'; then
  fail "$T has the wrong schedule (${cal:-none}) — test it: systemd-analyze calendar \"Mon..Fri 18:15\""
elif [ "$(prop $T Unit)" != cleanup.service ]; then
  fail "$T starts $(prop $T Unit), not cleanup.service"
elif [ "$(prop $T Persistent)" != yes ]; then
  fail "$T must catch up a missed run after the machine was off — that's Persistent=true in [Timer]"
else pass "$T: Mon..Fri 18:15, Persistent=true, starts cleanup.service"
fi
en=$(systemctl is-enabled $T 2>/dev/null); ac=$(systemctl is-active $T 2>/dev/null)
if [ "$en" = enabled ] && [ "$ac" = active ]; then
  pass "$T is active now and enabled for every boot"
elif [ "$ac" = active ]; then
  fail "$T is active now, but not enabled ($en): after a reboot it won't run — enable it (needs [Install] WantedBy=timers.target)"
elif [ "$en" = enabled ]; then
  fail "$T is enabled, but not running now — systemctl enable --now does both"
else fail "$T is neither active nor enabled (enabled: ${en:-no}, active: ${ac:-no})"
fi
if [ "$(systemctl is-enabled cleanup.service 2>/dev/null)" = enabled ]; then
  fail "cleanup.service itself is enabled — the timer starts the job, enable the timer, not the service"
fi

# Part 2: stats.timer every 15 minutes, and systemd really uses it
T=stats.timer
cal=$(prop $T TimersCalendar)
if grep -q '^OnCalendar=hourly' "$U/$T" 2>/dev/null; then
  fail "$U/$T still says OnCalendar=hourly"
elif [ "$(prop $T NeedDaemonReload)" = yes ] || echo "$cal" | grep -q 'OnCalendar=\*-\*-\* \*:00:00 ;'; then
  fail "you edited $T, but systemd still uses the old schedule ($(echo "$cal" | sed 's/^{ //; s/ ;.*//')) — run systemctl daemon-reload, then restart the timer"
elif ! echo "$cal" | grep -Eq 'OnCalendar=\*-\*-\* \*:(00/15|00,15,30,45|0/15):00 ;'; then
  fail "$T has the wrong schedule (${cal:-none}) — every 15 minutes is *:0/15 (test it with systemd-analyze calendar)"
elif [ "$(systemctl is-active $T)" != active ] || [ "$(systemctl is-enabled $T)" != enabled ]; then
  fail "$T should still be active and enabled"
else pass "$T runs every 15 minutes, and systemd uses the new schedule"
fi

echo
if [ $fails -eq 0 ]; then echo "RESULT: PASS — well done"; else echo "RESULT: FAIL ($fails check(s) failed)"; fi
[ $fails -eq 0 ]
