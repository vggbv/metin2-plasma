#!/bin/bash
# Rozwija / zwija terminal-czat nad srodkiem dolnego paska.
P=$XDG_RUNTIME_DIR/smocza-czat.pid; J=$XDG_RUNTIME_DIR/smocza-czat.js; pid=$(cat "$P" 2>/dev/null); nowy=false
exec 9>"$P.lock"; flock -w 1 9 || exit 0
if [ -z "$pid" ] || ! tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | grep -q -- "--profile Czat"; then
  # osobny katalog stanu, zeby rozmiar czatu nie zmienial zwyklego okna Konsole (powloka w profilu dostaje z powrotem wlasciwy)
  Z=$HOME/.local/state/smocza-czat; mkdir -p "$Z"; cd "$HOME"
  [ -e "$Z/konsolestaterc" ] || printf '[MainWindow]\nRestorePositionForNextInstance=false\nState=%s\n' "AAAA/wAAAAD9AAAAAQAAAAAAAAAAAAAAAPwCAAAAAvsAAAAiAFEAdQBpAGMAawBDAG8AbQBtAGEAbgBkAHMARABvAGMAawAAAAAA/////wAAAXIA////+wAAABwAUwBTAEgATQBhAG4AYQBnAGUAcgBEAG8AYwBrAAAAAAD/////AAABEQD///8AAAP+AAACFAAAAAQAAAAEAAAACAAAAAj8AAAAAQAAAAIAAAACAAAAFgBtAGEAaQBuAFQAbwBvAGwAQgBhAHIAAAAAAP////8AAAAAAAAAAAAAABwAcwBlAHMAcwBpAG8AbgBUAG8AbwBsAGIAYQByAAAAASv/////AAAAAAAAAAA=" > "$Z/konsolestaterc"
  XDG_STATE_HOME=$HOME/.local/state/smocza-czat setsid konsole --separate --hide-menubar --hide-tabbar --profile Czat </dev/null >/dev/null 2>&1 9>&- &
  pid=$!; echo $pid > "$P"; nowy=true
fi
cat > "$J" <<J
var PID = $pid, NOWY = $nowy, zrobione = false, zegary = [];
function animuj(w, g, od, doo, ruch, koniec) {  // wjazd z paska / zjazd do paska
    var y = g.y, k = 0, N = 9, t = new QTimer(); zegary.push(t); t.interval = 14;
    t.timeout.connect(function () {
        k++; var p = 1 - Math.pow(1 - k / N, 2); w.opacity = od + (doo - od) * p;
        w.frameGeometry = { x: g.x, y: Math.round(y + ruch * (doo > od ? 1 - p : p)), width: g.width, height: g.height };
        if (k >= N) { t.stop(); if (koniec) koniec(y); }
    }); t.start();
}
function pokaz(w) {
    var a = workspace.clientArea(KWin.MaximizeArea, w), s = Math.min(980, Math.round(a.width * .55)), h = Math.round(a.height * .4);
    zrobione = true; w.opacity = 0; w.setMaximize(false, false); w.noBorder = true; w.keepAbove = true; w.skipTaskbar = true; w.skipPager = true; w.skipSwitcher = true;
    w.desktops = [workspace.currentDesktop]; var g = { x: a.x + Math.round((a.width - s) / 2), y: a.y + a.height - h, width: s, height: h }; w.frameGeometry = g;
    w.minimized = false; workspace.activeWindow = w; animuj(w, g, 0, 1, 36);
}
function schowaj(w) { var q = w.frameGeometry, g = { x: q.x, y: q.y, width: q.width, height: q.height }; animuj(w, g, w.opacity, 0, 36, function (y) { w.minimized = true; w.frameGeometry = { x: g.x, y: y, width: g.width, height: g.height }; }); }
workspace.windowAdded.connect(function (w) { if (w.pid === PID && w.normalWindow && !zrobione) pokaz(w); });
workspace.windowList().forEach(function (w) {
    if (w.pid !== PID || !w.normalWindow) return;
    var tu = !w.desktops.length || w.desktops.indexOf(workspace.currentDesktop) >= 0;
    if (NOWY || w.minimized || !tu) pokaz(w); else schowaj(w);
});
J
g() { timeout 3 gdbus call --session -d org.kde.KWin "$@"; }
n=smocza-czat-$$
id=$(g -o /Scripting -m org.kde.kwin.Scripting.loadScript "$J" $n | tr -dc 0-9)
g -o "/Scripting/Script$id" -m org.kde.kwin.Script.run >/dev/null
# sprzatanie w tle, zeby kolejne klikniecie dzialalo od razu
( exec 9>&-; $nowy && sleep 5 || sleep 1; g -o /Scripting -m org.kde.kwin.Scripting.unloadScript $n ) </dev/null >/dev/null 2>&1 &
sleep .2
