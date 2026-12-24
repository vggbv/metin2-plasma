#!/usr/bin/env python3
"""Pobiera grafiki z oficjalnych wiki Metin2 na ten komputer (paczka ich nie zawiera)."""
import json, hashlib, io, pathlib, sys, time, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
R = pathlib.Path(__file__).resolve().parent; L = json.load(open(R / "grafiki.json"))
def jeden(x):
    plik, url, suma = x; c = (R / plik).resolve(); h = urllib.parse.urlsplit(url)
    if h.scheme != "https" or not h.hostname.endswith((".gameforge.com", ".gfsrv.net")) or R / "wiki" not in c.parents: return plik, "zly adres"
    if c.exists() and hashlib.sha256(c.read_bytes()).hexdigest() == suma: return plik, "ok"
    for proba in range(5):
        try:
            b = urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "metin2-plasma-theme/1.0"}), timeout=20).read(5_000_000)
            Image.open(io.BytesIO(b)).load(); c.parent.mkdir(parents=True, exist_ok=True); c.write_bytes(b)
            return plik, "ok" if hashlib.sha256(b).hexdigest() == suma else "zmieniona na wiki"
        except Exception as e: blad = str(e); time.sleep(1.5 * (proba + 1))
    return plik, "blad: " + blad
with ThreadPoolExecutor(4) as e: W = list(e.map(jeden, L))
zle = [w for w in W if w[1] not in ("ok", "zmieniona na wiki")]; zm = [w[0] for w in W if w[1] == "zmieniona na wiki"]
print(f"Grafiki: {len(W) - len(zle)}/{len(W)}" + (f", nowsze wersje na wiki: {len(zm)}" if zm else ""))
if zle: print("Nie udalo sie pobrac:", *[f"\n  {p}: {b}" for p, b in zle[:10]]); sys.exit(1)
