"""Programy ze snapa maja ikone wpisana sciezka, wiec dostaja lokalna kopie skrotu z ikona z zestawu.
Portfel i KDiskFree tez: na pasku maja skilla, a w Ustawieniach systemowych pod ta sama nazwa jest przedmiot."""
import pathlib, re, sys
S = pathlib.Path("/var/lib/snapd/desktop/applications"); T = pathlib.Path(sys.argv[1]); T.mkdir(parents=True, exist_ok=True)
for t in T.glob("*.desktop"):  # wczesniejsze wlasne kopie: usun, program wraca do oryginalnego skrotu i ikony
    if "\nX-SmoczaStal=1\n" in t.read_text(errors="ignore"): t.unlink()
for f, i in {"snap-store_snap-store": "app-center", "firmware-updater_firmware-updater": "firmware", "desktop-security-center_desktop-security-center": "security", "org.kde.kwalletmanager": "portfel", "org.kde.kdf": "dyski"}.items():
    s, t = (pathlib.Path("/usr/share/applications") if f.startswith("org.kde.") else S) / f"{f}.desktop", T / f"{f}.desktop"
    if not s.exists() or (t.exists() and "X-SmoczaStal=" not in t.read_text()): print("pomijam", f); continue
    t.write_text(re.sub(r"(?m)^\[Desktop Entry\]$", "[Desktop Entry]\nX-SmoczaStal=1", re.sub(r"(?m)^Icon=.*$", f"Icon=m2-{i}", s.read_text()), count=1))
