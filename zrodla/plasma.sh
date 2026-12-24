# wspolne sciezki i funkcje instalatora i odinstalowania
[ -n "${HOME:-}" ] && [ "$HOME" != / ] && [ -d "$HOME" ] || { echo "Nieprawidlowy katalog domowy." >&2; exit 1; }
D=${XDG_DATA_HOME:-$HOME/.local/share}; C=${XDG_CONFIG_HOME:-$HOME/.config}; M=$D/metin2-plasma; K=$M/kopia; A=$C/plasma-org.kde.plasma.desktop-appletsrc
usun_pliki_motywu() {  # tylko wlasne katalogi motywu; :? przerywa, gdyby sciezka byla pusta
  rm -rf "${D:?}/plasma/desktoptheme/SmoczaStal" "${D:?}/plasma/look-and-feel/SmoczaStal" "${D:?}/plasma/shells/org.smoczastal.blokada" "${D:?}/aurorae/themes/SmoczaStal" "${D:?}/icons/Metin2Woj" "${D:?}/icons/Metin2WojKursor"
  if grep -qs "lookandfeel SmoczaStal" "${D:?}/dbus-1/services/org.kde.LogoutPrompt.service"; then rm -f "${D:?}/dbus-1/services/org.kde.LogoutPrompt.service"; fi
  local w; for w in postac pasek zasoby misje ekwipunek czat przyciski minimapa zegar; do rm -rf "${D:?}/plasma/plasmoids/org.smoczastal.${w:?}"; done
}
usun_blokade() { local u; for u in kwin_wayland plasmashell; do rm -f "${C:?}/systemd/user/plasma-${u:?}.service.d/smocza-blokada.conf"; rmdir "${C:?}/systemd/user/plasma-${u:?}.service.d" 2>/dev/null || true; done; }
pulpit_jest() { gdbus call --session -d org.freedesktop.DBus -o /org/freedesktop/DBus -m org.freedesktop.DBus.NameHasOwner org.kde.plasmashell 2>/dev/null | grep -q true; }
pulpit_stop() {
  if systemctl --user is-active -q plasma-plasmashell.service 2>/dev/null; then systemctl --user stop plasma-plasmashell.service; PULPIT=systemd
  else PULPIT=recznie; kquitapp6 plasmashell >/dev/null 2>&1 || true; fi
  for _ in $(seq 40); do pulpit_jest || return 0; sleep .25; done; echo "Plasma nie chce sie zatrzymac, przerywam." >&2; return 1; }
pulpit_start() { if [ "${PULPIT:-}" = systemd ]; then systemctl --user start plasma-plasmashell.service; else setsid plasmashell </dev/null >/dev/null 2>&1 & fi; }
zmien_ikony() { local p; for p in /usr/lib/*/libexec /usr/libexec /usr/lib64/libexec /usr/lib/libexec /usr/lib; do if [ -x "$p/plasma-changeicons" ]; then "$p/plasma-changeicons" "$1" >/dev/null 2>&1 || true; break; fi; done; kwriteconfig6 --file kdeglobals --group Icons --key Theme "$1"; }
ramki() { kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library "$1"; kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme "$2"; gdbus call --session -d org.kde.KWin -o /KWin -m org.kde.KWin.reconfigure >/dev/null; }
