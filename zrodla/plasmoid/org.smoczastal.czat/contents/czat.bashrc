# Powloka czatu: zwykly ~/.bashrc + Esc przy wierszu polecen zwija czat (programy jak vim dostaja swoj Esc bez zmian)
[ -f ~/.bashrc ] && . ~/.bashrc
_czat_zwin() { ( bash "${CZAT_SH:-$HOME/.local/share/plasma/plasmoids/org.smoczastal.czat/contents/czat.sh}" </dev/null >/dev/null 2>&1 & ); }
bind 'set keyseq-timeout 60'
bind -x '"\e": _czat_zwin'
