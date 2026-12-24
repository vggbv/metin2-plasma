"""Wypisuje rozdzielczosc glownego ekranu (po skalowaniu)."""
import json, re, subprocess, sys
try:
    o = [x for x in json.loads(subprocess.run(["kscreen-doctor", "-j"], capture_output=True, timeout=6).stdout)["outputs"] if x.get("enabled")]
    o.sort(key=lambda x: x.get("priority") or 99); x = o[0]; m = next(m for m in x["modes"] if m["id"] == x["currentModeId"])["size"]; s = x.get("scale") or 1
    w, h = m["width"], m["height"]
    if x.get("rotation") in (2, 8): w, h = h, w
    print(f"{round(w / s)}x{round(h / s)}")
except Exception:
    k = re.search(r"ItemGeometries-(\d{3,}x\d{3,})=", open(sys.argv[1]).read()); print(k[1] if k else "1920x1080")
