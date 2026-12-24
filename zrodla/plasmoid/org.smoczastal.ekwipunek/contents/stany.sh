#!/bin/bash
# Stany przelacznikow w oknie Postaci: nazwa=1/0 (albo tekst); brak programu = brak linii
w() { timeout 2 "$@" 2>/dev/null; }; prop() { w gdbus call --session -d "$1" -o "$2" -m org.freedesktop.DBus.Properties.Get "$3" "$4"; }
n=$(prop org.kde.KWin /org/kde/KWin/NightLight org.kde.KWin.NightLight inhibited); e=$(prop org.kde.KWin /org/kde/KWin/NightLight org.kde.KWin.NightLight enabled); [ -n "$e" ] && { [[ $e == *true* && $n == *false* ]] && echo noc=1 || echo noc=0; }
d=$(prop org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications Inhibited); [ -n "$d" ] && { [[ $d == *true* ]] && echo cisza=1 || echo cisza=0; }
for x in "dzwiek SINK" "mikrofon SOURCE"; do set -- $x; v=$(w wpctl get-volume @DEFAULT_AUDIO_$2@); [ -n "$v" ] && { [[ $v == *MUTED* ]] && echo $1=0 || echo $1=1; }; done
v=$(w nmcli radio wifi); [ -n "$v" ] && { [ "$v" = enabled ] && echo wifi=1 || echo wifi=0; }
v=$(w bluetoothctl show | grep Powered:); [ -n "$v" ] && { [[ $v == *yes* ]] && echo bt=1 || echo bt=0; }
v=$(w powerprofilesctl get); [ -n "$v" ] && echo "moc=$v"
