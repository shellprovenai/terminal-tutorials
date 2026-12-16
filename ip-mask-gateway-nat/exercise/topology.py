#!/usr/bin/env python3
"""topology.py — draws the lesson 30 lab from one description: topology.txt (terminal) and topology.svg (repo, web page).
Lab environment, RFC 1918 / RFC 5737 addresses only — not production."""
NODES = [("hostA", [("eth0", "192.168.1.10/24")]),
         ("router", [("lan0", "192.168.1.1/24"), ("wan0", "203.0.113.1/24")]),
         ("server", [("eth0", "203.0.113.20/24")])]
LINKS = [("hostA", "eth0", "router", "lan0", "LAN 192.168.1.0/24"),
         ("router", "wan0", "server", "eth0", "\"internet\" 203.0.113.0/24")]

def txt():
    """Fixed columns: hostA [eth0] at 0, router [lan0] at 26 and [wan0] at 36, server [eth0] at 62 (68 columns)."""
    (a, ai), (r, ri), (s, si) = NODES
    def put(row, col, text): return row[:col] + text + row[col + len(text):]
    names, wires, ips, nets = (" " * 68 for _ in range(4))
    names = put(put(put(names, 0, a), 31, r), 62, s)
    wires = put(put(put(put(wires, 0, f"[{ai[0][0]}]" + "-" * 20), 26, f"[{ri[0][0]}]"), 36, f"[{ri[1][0]}]" + "-" * 20), 62, f"[{si[0][0]}]")
    ips = put(put(put(put(ips, 0, ai[0][1]), 32 - len(ri[0][1]), ri[0][1]), 36, ri[1][1]), 68 - len(si[0][1]), si[0][1])
    nets = put(put(nets, 0, f"<-- {LINKS[0][4]} -->".center(32)), 36, f"<-- {LINKS[1][4]} -->".center(32))
    return "\n".join(x.rstrip() for x in (names, wires, ips, nets)) + "\n"

def svg():
    w, h, xs = 900, 230, [120, 450, 780]
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" font-family="monospace" font-size="15">',
           f'<rect width="{w}" height="{h}" fill="#0f172a"/>']
    for x1, x2, (_, _, _, _, label) in zip(xs, xs[1:], LINKS):
        out += [f'<line x1="{x1}" y1="100" x2="{x2}" y2="100" stroke="#38bdf8" stroke-width="3"/>',
                f'<text x="{(x1 + x2) // 2}" y="200" fill="#94a3b8" text-anchor="middle">{label.replace(chr(34), "&quot;")}</text>']
    for x, (name, ifs) in zip(xs, NODES):
        out += [f'<rect x="{x - 70}" y="70" width="140" height="60" rx="10" fill="#1e293b" stroke="#e2e8f0"/>',
                f'<text x="{x}" y="106" fill="#f8fafc" text-anchor="middle" font-size="18">{name}</text>']
        for i, (ifn, ip) in enumerate(ifs):
            dx = 0 if len(ifs) == 1 else (-75 if i == 0 else 75)
            out.append(f'<text x="{x + dx}" y="{52 if i == 0 else 160}" fill="#fbbf24" text-anchor="middle">{ifn} {ip}</text>')
    return "\n".join(out + ["</svg>"]) + "\n"

if __name__ == "__main__":
    open("topology.txt", "w").write(txt()); open("topology.svg", "w").write(svg())
    print(txt(), end="")
