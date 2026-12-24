#!/usr/bin/env bash
# Przywraca wyglad sprzed instalacji i usuwa pliki motywu. Twoje ustawienia z czasu motywu zostaja w kopii.
set -euo pipefail
. "$(cd "$(dirname "$0")" && pwd)/plasma.sh"
[ -f "$K/plasma-org.kde.plasma.desktop-appletsrc" ] || { echo "Nie ma kopii ustawien w $K, nic nie zmieniam."; exit 1; }
T=$M/ustawienia-z-motywu-$(date +%Y%m%d-%H%M%S); mkdir -p "$T"
trap pulpit_start EXIT; pulpit_stop
for n in kdeglobals plasmarc kwinrc ksplashrc kcminputrc plasma-org.kde.plasma.desktop-appletsrc plasmashellrc; do
  if [ -f "$C/$n" ]; then mv "$C/$n" "$T/"; fi
  if [ -f "$K/$n" ]; then cp -p "$K/$n" "$C/$n"; fi
done
python3 - "$D/applications" <<'P'
import pathlib, sys
for f in pathlib.Path(sys.argv[1]).glob("*.desktop"):  # tylko skroty dopisane przez motyw
    if "\nX-SmoczaStal=1\n" in f.read_text(errors="ignore"): f.unlink()
P
usun_pliki_motywu; usun_blokade
rm -rf "${D:?}/wallpapers/SmoczaStal"; rm -f "${D:?}/color-schemes/SmoczaStal.colors" "${D:?}/konsole/Czat.profile" "${D:?}/konsole/MetinCzat.colorscheme"
if [ -L "${HOME:?}/.icons/Metin2WojKursor" ]; then rm "${HOME:?}/.icons/Metin2WojKursor"; fi
systemctl --user daemon-reload 2>/dev/null || true
if [ -f "$K/kdeglobals" ]; then zmien_ikony "$(kreadconfig6 --file kdeglobals --group Icons --key Theme --default breeze)"; fi
plasma-apply-cursortheme "$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme --default breeze_cursors)" >/dev/null 2>&1 || true
gdbus call --session -d org.kde.KWin -o /KWin -m org.kde.KWin.reconfigure >/dev/null || true; mv "$K" "$M/kopia-przywrocona-$(date +%Y%m%d-%H%M%S)"
echo "Przywrocono poprzedni wyglad. Wyloguj sie i zaloguj, zeby odswiezyc otwarte programy."
if [ -f /etc/sddm.conf.d/zz-smocza-stal.conf ]; then echo "Ekran logowania cofniesz osobno: sudo bash \"$M/zrodla/logowanie.sh\" --usun"; fi
