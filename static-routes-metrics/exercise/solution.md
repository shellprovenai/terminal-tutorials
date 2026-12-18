# Solution — lesson 31 lab exercise

**Mistake 1: r2 has no backup route back to hostA's LAN.** `on r2 ip route show 10.1.0.0/24` lists only
`via 10.0.12.1 dev main0`. r1 can send packets over the backup link, but the replies have no backup path home.

**Mistake 2: r2 still uses the route on the dead link.** r2's end of the main cable has lost its carrier, so the
route is marked `linkdown`, but by default Linux keeps using it, and it still wins (metric 0 beats metric 200).
`on r2 ip route get 10.1.0.10` shows `dev main0`. Tell the kernel to ignore routes on links without carrier
(or delete that route by hand).

```sh
on r2 ip route add 10.1.0.0/24 via 10.0.21.1 metric 200
on r2 sysctl -w net.ipv4.conf.all.ignore_routes_with_linkdown=1
```

Then run `sh exercise/check.sh`: all checks should say PASS.
