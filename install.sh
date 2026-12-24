#!/usr/bin/env bash
# Interfejs w stylu klasycznego Metin2 dla KDE Plasma 6. Bez sudo; ekran logowania jest osobno (logowanie.sh).
set -euo pipefail
TAPETA=1; BLOKADA=1
for a in "$@"; do case $a in
  --bez-tapety) TAPETA=0;; --bez-blokady) BLOKADA=0;;
  -h|--help|--pomoc) echo "Uzycie: ./install.sh [--bez-tapety] [--bez-blokady]"; exit 0;; *) echo "Nieznana opcja: $a"; exit 2;; esac; done
stop() { echo "BLAD: $*" >&2; exit 1; }
[ "$EUID" -ne 0 ] || stop "Uruchom jako zwykly uzytkownik, bez sudo."
for p in plasmashell kwriteconfig6 kreadconfig6 plasma-apply-colorscheme plasma-apply-desktoptheme plasma-apply-cursortheme gdbus python3; do command -v $p >/dev/null || stop "Brakuje programu $p. Motyw dziala tylko w KDE Plasma 6."; done
python3 -c "import PIL" 2>/dev/null || stop "Brakuje biblioteki Pillow. Ubuntu/Debian: sudo apt install python3-pil | Fedora: sudo dnf install python3-pillow | Arch: sudo pacman -S python-pillow"
plasmashell --version 2>/dev/null | grep -qE " 6\." || stop "Potrzebna jest Plasma 6."
command -v konsole >/dev/null || echo "Uwaga: czat na pasku potrzebuje programu Konsole."
[ "${XDG_SESSION_TYPE:-wayland}" = wayland ] || echo "Uwaga: na X11 nie testowano; czat i ekran blokady sa pisane pod Wayland."
SRC=$(cd "$(dirname "$0")" && pwd); . "$SRC/zrodla/plasma.sh"; Z=$M/zrodla
[ -f "$A" ] || stop "Nie widze ustawien pulpitu Plasmy ($A). Zaloguj sie najpierw do Plasmy."
echo "1/5 Kopiuje zrodla i pobieram grafiki z oficjalnej wiki..."
mkdir -p "$Z"; cp -r "$SRC/zrodla/." "$Z/"; cd "$Z"; python3 pobierz.py
echo "2/5 Buduje motyw..."
BAT=$(ls /sys/class/power_supply 2>/dev/null | grep -m1 ^BAT || true); Q=plasmoid/org.smoczastal.pasek/contents/ui/main.qml
if [ -n "$BAT" ]; then sed -i "s/battery_BAT[0-9]*/battery_$BAT/" $Q plasmoid/org.smoczastal.ekwipunek/contents/ui/Postac.qml; else sed -i 's#power/battery_BAT[0-9]*/chargePercentage#memory/physical/freePercent#; s/HP: bateria/HP: wolny RAM/' $Q; fi
{ python3 -W ignore metin.py; python3 -W ignore shinsoo.py; python3 -W ignore ikony.py; } > "$M/budowanie.log" 2>&1 || stop "Budowanie nie wyszlo, szczegoly: $M/budowanie.log"
cp tapety/shinsoo-m1.png sddm/smocza-stal/background.png
echo "3/5 Zapisuje kopie Twoich obecnych ustawien..."
if [ ! -d "$K" ]; then mkdir -p "$K.tmp"; for f in kdeglobals plasmarc kwinrc ksplashrc kcminputrc plasma-org.kde.plasma.desktop-appletsrc plasmashellrc; do if [ -f "$C/$f" ]; then cp -p "$C/$f" "$K.tmp/"; else echo "$f" >> "$K.tmp/nie-bylo"; fi; done; mv "$K.tmp" "$K"; fi
echo "4/5 Instaluje..."
usun_pliki_motywu
mkdir -p "$D"/{plasma/desktoptheme,plasma/plasmoids,plasma/look-and-feel,plasma/shells,aurorae/themes,color-schemes,konsole,icons,wallpapers/SmoczaStal} ~/.icons
cp -r out/plasma/SmoczaStal "$D/plasma/desktoptheme/"; cp -r out/aurorae/SmoczaStal "$D/aurorae/themes/"; cp out/colors/SmoczaStal.colors "$D/color-schemes/"; cp -r plasmoid/org.smoczastal.* "$D/plasma/plasmoids/"; cp -r splash/SmoczaStal "$D/plasma/look-and-feel/"
cp -r out/icons/* "$D/icons/"; cp tapety/shinsoo-*.png "$D/wallpapers/SmoczaStal/"; sed "s|@HOME@/.local/share|$D|; s|@HOME@|$HOME|" konsole/Czat.profile > "$D/konsole/Czat.profile"; cp konsole/MetinCzat.colorscheme "$D/konsole/"
[ -e ~/.icons/Metin2WojKursor ] || ln -s "$D/icons/Metin2WojKursor" ~/.icons/Metin2WojKursor
python3 skroty.py "$D/applications" >/dev/null
U=$C/systemd/user
if [ $BLOKADA = 1 ]; then  # nasza powloke widzi tylko KWin i jego ekran blokady, pulpit nigdy
  cp -r blokada/org.smoczastal.blokada "$D/plasma/shells/"; mkdir -p "$U"/plasma-{kwin_wayland,plasmashell}.service.d
  printf '[Service]\nEnvironment=PLASMA_DEFAULT_SHELL=org.smoczastal.blokada\n' > "$U/plasma-kwin_wayland.service.d/smocza-blokada.conf"; printf '[Service]\nUnsetEnvironment=PLASMA_DEFAULT_SHELL\n' > "$U/plasma-plasmashell.service.d/smocza-blokada.conf"
else usun_blokade; fi
# okno wylogowania w stylu gry: ta sama usluga systemowa, tylko z naszym motywem (reszta wygladu Plasmy bez zmian)
LP=/usr/share/dbus-1/services/org.kde.LogoutPrompt.service
if [ -f "$LP" ]; then mkdir -p "$D/dbus-1/services"; sed 's/^Exec=.*/& --lookandfeel SmoczaStal/' "$LP" > "$D/dbus-1/services/org.kde.LogoutPrompt.service"; gdbus call --session -d org.freedesktop.DBus -o /org/freedesktop/DBus -m org.freedesktop.DBus.ReloadConfig >/dev/null 2>&1 || true; fi
systemctl --user daemon-reload 2>/dev/null || true
echo "5/5 Wlaczam (pasek zniknie na chwile)..."
plasma-apply-colorscheme BreezeDark >/dev/null 2>&1 || true; plasma-apply-colorscheme SmoczaStal >/dev/null; zmien_ikony Metin2Woj
plasma-apply-cursortheme breeze_cursors >/dev/null 2>&1 || true; plasma-apply-cursortheme Metin2WojKursor >/dev/null 2>&1 || kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme Metin2WojKursor
ROZ=$(python3 ekran.py "$A"); trap pulpit_start EXIT; pulpit_stop
cp "$A" "$A.nowy"; python3 uklad.py "$A.nowy" "$([ $TAPETA = 1 ] && echo "$D/wallpapers/SmoczaStal" || echo -)" "$ROZ" >> "$M/budowanie.log"; mv "$A.nowy" "$A"
kwriteconfig6 --file plasmarc --group Theme --key name SmoczaStal; kwriteconfig6 --file ksplashrc --group KSplash --key Theme SmoczaStal; kwriteconfig6 --file ksplashrc --group KSplash --key Engine KSplashQML
ramki org.kde.breeze Breeze; sleep 1; ramki org.kde.kwin.aurorae.v2 __aurorae__svg__SmoczaStal
kbuildsycoca6 >/dev/null 2>&1 || true
echo; echo "Gotowe! Ekran blokady i ekran ladowania zadzialaja po ponownym zalogowaniu."
if [ $BLOKADA = 1 ]; then printf 'Zanim sie wylogujesz, sprawdz blokade (wpisz haslo, okno powinno sie zamknac):\n  %s --testing --shell org.smoczastal.blokada\n' "$(ls /usr/lib/*/libexec/kscreenlocker_greet /usr/libexec/kscreenlocker_greet /usr/lib/kscreenlocker_greet 2>/dev/null | head -1)"; fi
echo "Ekran logowania (opcjonalnie): sudo bash \"$Z/logowanie.sh\""; echo "Cofniecie wszystkiego: bash \"$Z/uninstall.sh\""
