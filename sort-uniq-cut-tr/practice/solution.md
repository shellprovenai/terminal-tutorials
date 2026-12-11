# Solution — lesson 27 practice

**Part 1: processes per user.** `tail -n +2` skips the header. The columns are aligned with several spaces, so a plain
`cut -d ' ' -f2` returns empty fields: `tr -s ' '` squeezes every run of spaces into one. The lines still start with a
space, so after squeezing, field 1 is empty and the user is field 3. Then the counting pattern: `sort` puts equal names
together (without it, `uniq -c` counts each line as 1, because the same user is never on the next line), `uniq -c`
counts, and `sort -rn` puts the busiest user first. (`awk '{print $2}'` instead of `tr -s ' ' | cut` works too.)

**Part 2: the three biggest orders.** `-t,` splits on commas, `-k3` sorts on the amount, `-n` compares numbers (without
it, 9 and 80 would beat 1000, because text is compared character by character) and `-r` puts the biggest first.

```sh
cd /work && tail -n +2 ps.txt | tr -s ' ' | cut -d ' ' -f3 | sort | uniq -c | sort -rn > users.txt
cd /work && tail -n +2 sales.csv | sort -t, -k3 -rn | head -3 > top3.txt
```

Then run `sh /practice/check.sh`: all checks should say PASS.
