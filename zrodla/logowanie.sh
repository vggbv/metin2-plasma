#!/usr/bin/env bash
# Ekran logowania SDDM z wyborem konta i kanalu. Uruchom przez sudo. Cofniecie: --usun
set -euo pipefail
[ "$EUID" -eq 0 ] || { echo "Uruchom przez sudo."; exit 1; }
SRC=$(cd "$(dirname "$0")" && pwd)/sddm/smocza-stal
if [ "${1:-}" = --usun ]; then rm -f /etc/sddm.conf.d/zz-smocza-stal.conf; rm -rf /usr/share/sddm/themes/smocza-stal; echo "Cofniete: wraca poprzedni ekran logowania."; exit 0; fi
command -v sddm-greeter-qt6 >/dev/null || { echo "Nie ma sddm-greeter-qt6, wiec ten ekran logowania tu nie zadziala. Nic nie zmieniam."; exit 1; }
[ -f "$SRC/Main.qml" ] && [ -f "$SRC/m2/ramka.png" ] || { echo "Najpierw uruchom install.sh."; exit 1; }
DST=/usr/share/sddm/themes/smocza-stal; install -d -m 755 $DST/m2 /etc/sddm.conf.d; install -m 644 "$SRC"/*.qml "$SRC"/{metadata.desktop,theme.conf,background.png} $DST/; install -m 644 "$SRC"/m2/*.png $DST/m2/
printf '[Theme]\nCurrent=smocza-stal\n' > /etc/sddm.conf.d/zz-smocza-stal.conf; echo "Gotowe. Zobaczysz go po wylogowaniu."
