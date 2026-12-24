#!/bin/bash
# Lista folderow i plikow do wyszukiwarki w ekwipunku: najpierw glowne (z polskimi nazwami), potem reszta, od najplytszych.
g() { [ -d "$3" ] && [ "$3" != "$HOME" ] && printf 'G\t%s\t%s\t%s\n' "$1" "$2" "$3"; }
printf 'G\tKatalog domowy\tuser-home\t%s\n' "$HOME"
g Pobrane folder-download "$(xdg-user-dir DOWNLOAD)"; g Dokumenty folder-documents "$(xdg-user-dir DOCUMENTS)"; g Obrazy folder-pictures "$(xdg-user-dir PICTURES)"
g Muzyka folder-music "$(xdg-user-dir MUSIC)"; g Wideo folder-videos "$(xdg-user-dir VIDEOS)"; g Pulpit user-desktop "$(xdg-user-dir DESKTOP)"
M=(); for d in /mnt/* "/media/$USER"/* "/run/media/$USER"/*; do [ -d "$d" ] && M+=("$d"); done
timeout 8 find "$HOME" "${M[@]}" -maxdepth 7 \( -name '.*' -o -name node_modules -o -name __pycache__ -o -name venv -o -name snap -o -name 'lost+found' \) -prune -o \( -type d -printf '%d\tF\t%f\tfolder\t%p\n' -o -type f -printf '%d\tP\t%f\tplik\t%p\n' \) 2>/dev/null | sort -n -s -k1,1 | cut -f2- | head -n 20000
