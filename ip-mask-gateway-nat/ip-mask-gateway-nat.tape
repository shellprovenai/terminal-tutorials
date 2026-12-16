# IP address, subnet mask, gateway and NAT explained in a live Linux lab (2 hosts + a router)
# ShellProven — nagrywane VHS; polecenia sprawdzone w docker.io/library/debian:13
# Uruchom w kontenerze: podman run --rm -it -v "$PWD:/w" -w /w ghcr.io/charmbracelet/vhs ip-mask-gateway-nat.tape
Output ip-mask-gateway-nat.mp4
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
Type `sh exercise/lab.sh wires`
Enter
Type `on router sysctl -q -w net.ipv4.ip_forward=0`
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
Sleep 11169ms
Sleep 300ms
Type `ip netns list`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 16620ms
Sleep 300ms
Type `cat /usr/local/bin/on`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 5794ms
Sleep 300ms
Type `on hostA ip -br link`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 15038ms
Sleep 11504ms

# --- An address and a mask
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# An address and a mask`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on hostA ip addr add 192.168.1.10/24 dev eth0`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 4947ms
Sleep 300ms
Type `on hostA ip -br addr show eth0`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 300ms
Type `ipcalc 192.168.1.10/24`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 9695ms
Sleep 16012ms
Sleep 21979ms
Sleep 300ms
Type `on hostA ip route`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 2696ms
Sleep 16262ms

# --- Same network: talk directly
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Same network: talk directly`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on router ip addr add 192.168.1.1/24 dev lan0`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1896ms
Sleep 300ms
Type `on hostA ping -c 2 192.168.1.1`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 300ms
Type `on hostA ip neigh`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 13238ms
Sleep 14796ms

# --- Another network needs a gateway
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Another network needs a gateway`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on router ip addr add 203.0.113.1/24 dev wan0 && on server ip addr add 203.0.113.20/24 dev eth0`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 12642ms
Sleep 300ms
Type `on hostA ping -c 1 203.0.113.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 300ms
Type `on hostA ip route get 203.0.113.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 14442ms
Sleep 300ms
Type `on hostA ip route add default via 192.168.1.1`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 8945ms
Sleep 300ms
Type `on hostA ip route get 203.0.113.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 14156ms

# --- The router has to forward
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# The router has to forward`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on hostA ping -c 1 -W 1 203.0.113.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on router sysctl net.ipv4.ip_forward`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 13155ms
Sleep 300ms
Type `on router sysctl -w net.ipv4.ip_forward=1`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 7868ms

# --- Where do the replies go?
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# Where do the replies go?`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 300ms
Type `on hostA ping -c 1 -W 1 203.0.113.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `(on server timeout -s KILL 5 tcpdump -lni eth0 -c 1 icmp 2>/dev/null & sleep 0.5; on hostA ping -c1 -W1 203.0.113.20 >/dev/null; wait)`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 10280ms
Sleep 300ms
Type `on server ip route`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 14878ms
Sleep 17136ms

# --- NAT: give the packets a public face
Hide
Type `clear`
Enter
Show
Set TypingSpeed 15ms
Type `# NAT: give the packets a public face`
Enter
Sleep 900ms
Set TypingSpeed 40ms
Sleep 20321ms
Sleep 300ms
Type `on router nft add table ip nat`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 9914ms
Sleep 300ms
Type `on router nft add chain ip nat postrouting '{ type nat hook postrouting priority srcnat; }'`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1599ms
Sleep 300ms
Type `on router nft add rule ip nat postrouting oifname "wan0" masquerade`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `on router nft list ruleset`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 1600ms
Sleep 300ms
Type `(on server timeout -s KILL 5 tcpdump -lni eth0 -c 2 icmp 2>/dev/null & sleep 0.5; on hostA ping -c1 -W1 203.0.113.20 >/dev/null; wait)`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 10719ms
Sleep 300ms
Type `on hostA ping -c 2 203.0.113.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 10145ms
Sleep 300ms
Type `on hostA traceroute -n -q 1 203.0.113.20`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 4287ms
Sleep 11276ms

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
Sleep 12097ms
Sleep 300ms
Type `sh exercise/check.sh`
Sleep 300ms
Enter
Wait@20s /\$$/
Sleep 8644ms
Sleep 10188ms
