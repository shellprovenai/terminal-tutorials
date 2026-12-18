# Linux routing table and static routes, live: ip route add, metrics, a backup link and traceroute
# ShellProven — nagrywane VHS; polecenia sprawdzone w docker.io/library/debian:13
# Uruchom w kontenerze: podman run --rm -it -v "$PWD:/w" -w /w ghcr.io/charmbracelet/vhs static-routes-metrics.tape
Output static-routes-metrics.mp4
Set Shell "bash"
Set FontFamily "Noto Sans Mono"
Set FontSize 38
Set LineHeight 1.25
Set Width 1920
Set Height 1080
Set Framerate 30
Set Padding 48
Set TypingSpeed 40ms
Set Theme "GitHub Dark"
Set WindowBar Colorful
Set CursorBlink false

Hide
Type `mkdir -p /lab && cd /lab && clear`
Enter
Type `sh exercise/lab.sh lesson`
Enter
Type `clear`
Enter
Show

# --- Meet the lab
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Meet the lab`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `cat exercise/topology.txt`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 17420ms
Sleep 300ms
Type `on r1 ip route`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 21288ms
Sleep 14838ms

# --- No route: the router says so
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# No route: the router says so`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on hostA ping -c 1 -W 1 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 300ms
Type `on r1 ip route get 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 15977ms
Sleep 5052ms

# --- Your first static route
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Your first static route`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on r1 ip route add 10.2.0.0/24 via 10.0.12.2`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 11067ms
Sleep 300ms
Type `on r1 ip route get 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on hostA ping -c 1 -W 1 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 8636ms
Sleep 300ms
Type `on r2 ip route get 10.1.0.10`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 10324ms
Sleep 300ms
Type `on r2 ip route add 10.1.0.0/24 via 10.0.12.1`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 10900ms
Sleep 300ms
Type `on hostA ping -c 2 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on hostA traceroute -n -q 1 -m 4 -w 1 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 2834ms
Sleep 12705ms

# --- Longest prefix wins
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Longest prefix wins`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on r1 ip route add 10.2.0.128/25 via 10.0.21.2`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 9040ms
Sleep 300ms
Type `on r1 ip route get 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on r1 ip route get 10.2.0.200`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 300ms
Type `on r1 ip route del 10.2.0.128/25`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 19587ms

# --- A backup route with a metric
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# A backup route with a metric`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on r1 ip route add 10.2.0.0/24 via 10.0.21.2 metric 200`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 15510ms
Sleep 300ms
Type `on r2 ip route add 10.1.0.0/24 via 10.0.21.1 metric 200`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on r1 ip route show 10.2.0.0/24`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 10630ms

# --- Pull the main cable
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Pull the main cable`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on r1 ip link set main0 down`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 6346ms
Sleep 300ms
Type `on r1 ip route show 10.2.0.0/24`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 300ms
Type `on hostA ping -c 1 -W 1 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 9170ms
Sleep 300ms
Type `on r2 ip route show 10.1.0.0/24`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 4663ms
Sleep 300ms
Type `on r2 ip route get 10.1.0.10`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 16014ms
Sleep 8444ms

# --- Ignore routes on dead links
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Ignore routes on dead links`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on r2 sysctl net.ipv4.conf.all.ignore_routes_with_linkdown`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 5637ms
Sleep 300ms
Type `on r2 sysctl -w net.ipv4.conf.all.ignore_routes_with_linkdown=1`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on r2 ip route get 10.1.0.10`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on hostA ping -c 2 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 2016ms
Sleep 300ms
Type `on hostA traceroute -n -q 1 -m 4 -w 1 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 7036ms

# --- The cable comes back, the route doesn't
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# The cable comes back, the route doesn't`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on r1 ip link set main0 up`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on r1 ip route show 10.2.0.0/24`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 300ms
Type `on r1 ip route add 10.2.0.0/24 via 10.0.12.2`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 22130ms
Sleep 300ms
Type `on hostA traceroute -n -q 1 -m 4 -w 1 10.2.0.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 14582ms

# --- Lab exercise
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Lab exercise`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `sh exercise/lab.sh exercise`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 10668ms
Sleep 300ms
Type `sh exercise/check.sh`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 10906ms
Sleep 6268ms
