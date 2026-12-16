# Solution — lesson 30 lab exercise

**Mistake 1: wrong default gateway on hostA.** `on hostA ip route` shows `default via 192.168.1.254`, but no
device has that address. The router's LAN address is `192.168.1.1`.

**Mistake 2: no NAT on the router.** After fixing the gateway, `on server tcpdump -ni eth0 icmp` shows requests
arriving from `192.168.1.10`. The server has no route back to `192.168.1.0/24`, so its replies go nowhere.
The router has to masquerade (source NAT) traffic leaving through `wan0`, so the server sees `203.0.113.1`.

```sh
on hostA ip route replace default via 192.168.1.1
on router nft add table ip nat
on router nft add chain ip nat postrouting '{ type nat hook postrouting priority srcnat; }'
on router nft add rule ip nat postrouting oifname "wan0" masquerade
```

Then run `sh exercise/check.sh`: all checks should say PASS.
