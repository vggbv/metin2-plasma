#!/usr/bin/env python3
"""Uklada pulpit i dolny pasek jak w Metinie. Uzycie: uklad.py PLIK_APPLETSRC (przy zatrzymanym plasmashell)."""
import sys, re
p = sys.argv[1]; G = {}; cur = None
for l in open(p).read().split("\n"):
    if l.startswith("["): cur = l; G.setdefault(cur, [])
    elif cur and l: G[cur].append(l)
top = lambda c, a: f"[Containments][{c}][Applets][{a}]"
val = lambda g, k: next((l.split("=", 1)[1] for l in G.get(g, []) if l.startswith(k + "=")), None)
def ustaw(g, k, v): G[g] = [l for l in G.get(g, []) if not l.startswith(k + "=")] + [f"{k}={v}"]
def ap(c): return {m[1]: val(g, "plugin") for g in G if (m := re.fullmatch(rf"\[Containments\]\[{c}\]\[Applets\]\[(\d+)\]", g))}
def usun(c, a):
    for g in [g for g in G if g.startswith(top(c, a))]: del G[g]
cs = [m[1] for g in G if (m := re.fullmatch(r"\[Containments\]\[(\d+)\]", g))]
panel = next(c for c in cs if val(f"[Containments][{c}]", "plugin") == "org.kde.panel" and val(f"[Containments][{c}]", "lastScreen") == "0")
pulpit = next(c for c in cs if val(f"[Containments][{c}]", "lastScreen") == "0" and val(f"[Containments][{c}]", "formfactor") == "0")
nast = max(int(x) for g in G for x in re.findall(r"\[(\d+)\]", g)) + 1
def dodaj(c, plugin, **conf):
    global nast; a = str(nast); nast += 1; G[top(c, a)] = ["immutability=1", f"plugin={plugin}"]
    if conf: G[top(c, a) + "[Configuration][General]"] = [f"{k}={v}" for k, v in conf.items()]
    return a
S = "org.smoczastal."; A = ap(panel); order = (val(f"[Containments][{panel}][General]", "AppletOrder") or ";".join(sorted(A, key=int))).split(";")
SZER = int(sys.argv[3].split("x")[0]) if len(sys.argv) > 3 else 1920
stare = {}  # przy ponownym ulozeniu zachowaj zalozone programy i misje
for c in (panel, pulpit):
    for a, n in ap(c).items():
        if n and n.startswith(S): stare[n] = G.get(top(c, a) + "[Configuration][General]", []); usun(c, a)
        elif c == panel and n in ("org.kde.plasma.kickerdash", "org.kde.plasma.kickoff", "org.kde.plasma.kicker", "org.kde.plasma.systemmonitor.cpu", "org.kde.plasma.systemmonitor.memory", "org.kde.plasma.systemmonitor.net", "org.kde.plasma.panelspacer", "org.kde.plasma.digitalclock"): usun(c, a)
        elif c == pulpit and n in ("org.kde.plasma.systemmonitor.memory", "org.kde.plasma.systemmonitor.net"): usun(c, a)
def moj(c, n):
    a = dodaj(c, S + n)
    if stare.get(S + n): G[top(c, a) + "[Configuration][General]"] = stare[S + n]
    return a
A = ap(panel); znajdz = lambda n: [a for a in order if A.get(a) == n]
zadania = znajdz("org.kde.plasma.icontasks")
for a in zadania: ustaw(top(panel, a) + "[Configuration][General]", "fill", "false"); ustaw(top(panel, a) + "[Configuration][General]", "iconSpacing", "0")
reszta = [a for a in order if a in A and a not in zadania]; pulp = [a for a in reszta if A[a] == "org.kde.plasma.showdesktop"]
nowy = [moj(panel, "ekwipunek"), moj(panel, "pasek"), *zadania, dodaj(panel, "org.kde.plasma.panelspacer"), moj(panel, "czat"), dodaj(panel, "org.kde.plasma.panelspacer"), *[a for a in reszta if a not in pulp], moj(panel, "zegar"), moj(panel, "przyciski"), *pulp]
ustaw(f"[Containments][{panel}][General]", "AppletOrder", ";".join(nowy))
geo = {moj(pulpit, "postac"): "16,16,288,128,0", moj(pulpit, "zasoby"): f"{(SZER - 256) // 16 * 16},224,240,128,0", moj(pulpit, "misje"): f"{(SZER - 256) // 16 * 16},368,240,288,0", moj(pulpit, "minimapa"): f"{(SZER - 224) // 16 * 16},16,176,192,0"}; g = f"[Containments][{pulpit}]"; D = ap(pulpit)
klucze = [l.split("=", 1)[0] for l in G[g] if l.startswith("ItemGeometries")] or [f"ItemGeometries-{sys.argv[3] if len(sys.argv) > 3 else '1920x1080'}", "ItemGeometriesHorizontal"]
for k in klucze:
    st = [x for x in (val(g, k) or "").split(";") if x and x.split(":")[0].replace("Applet-", "") in D]
    ustaw(g, k, ";".join(st + [f"Applet-{a}:{v}" for a, v in geo.items()]) + ";")
if len(sys.argv) > 2 and sys.argv[2] != "-":  # tapety Shinsoo: M1 na glownym ekranie, M2 na drugim
    for c in cs:
        w = f"[Containments][{c}][Wallpaper][org.kde.image][General]"
        if val(f"[Containments][{c}]", "formfactor") == "0": ustaw(w, "Image", f"{sys.argv[2]}/shinsoo-{'m1' if c == pulpit else 'm2'}.png")
open(p, "w").write("\n".join(f"{g}\n" + "\n".join(v) + "\n" for g, v in G.items()))
print("panel", panel, "kolejnosc", ";".join(nowy), "| pulpit", pulpit, D)
