# Solution — lesson 25 practice

**Part 1: a new timer.** A timer starts the service with the same name, so `cleanup.timer` starts `cleanup.service`.
`OnCalendar=Mon..Fri 18:15` is weekdays at 18:15 (check it with `systemd-analyze calendar "Mon..Fri 18:15"`), and
`Persistent=true` runs a missed job once when the machine is back. `[Install] WantedBy=timers.target` is what `enable`
needs. After writing a new unit file run `systemctl daemon-reload`, then `enable --now` starts the timer now and at
every boot. Enable the timer, not the service.

**Part 2: the trap.** After editing `stats.timer`, `systemctl restart` alone keeps the old schedule in memory (systemd
warns that the file changed on disk). Run `systemctl daemon-reload` first, then restart. `*:0/15` means every 15 minutes;
`systemctl show stats.timer -p TimersCalendar` or `systemctl list-timers` shows what systemd really uses.

```sh
printf '[Unit]\nDescription=Clean old temporary files on weekdays\n\n[Timer]\nOnCalendar=Mon..Fri 18:15\nPersistent=true\n\n[Install]\nWantedBy=timers.target\n' > /etc/systemd/system/cleanup.timer && systemctl daemon-reload && systemctl enable --now cleanup.timer
sed -i 's|^OnCalendar=.*|OnCalendar=*:0/15|' /etc/systemd/system/stats.timer && systemctl daemon-reload && systemctl restart stats.timer
```

Then run `sh /practice/check.sh`: all checks should say PASS.
