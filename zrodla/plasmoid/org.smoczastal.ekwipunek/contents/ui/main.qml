import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker
import org.kde.ksysguard.sensors as Sensors
import "Typy.js" as Typy

PlasmoidItem {
    id: root
    Plasmoid.icon: "start-here-kde"
    toolTipMainText: "Ekwipunek i umiejętności"
    toolTipSubText: "Programy i akcje systemu"
    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: true
    property var programy: []
    property var wszystkie: null
    property string szukaj: ""
    property int strona: 0
    readonly property int naStronie: 35
    readonly property var zalozone: Plasmoid.configuration.zalozone.split(",").filter(x => x)
    readonly property var widoczne: programy.filter(p => !maNaSobie(p))
    // wyszukiwarka: programy i foldery razem, najtrafniejsze na gorze; bez rozrozniania ogonkow
    property var foldery: []
    property double kiedy: 0
    property int zaznaczony: 0
    readonly property var wyniki: szukaj.trim() ? znajdz(prosto(szukaj.trim())) : []
    function prosto(t) { return t.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/ł/g, "l") }
    function ocena(nazwa, q) { return nazwa === q ? 0 : nazwa.startsWith(q) ? 1 : (" " + nazwa.replace(/[-_.()]/g, " ")).includes(" " + q) ? 2 : nazwa.includes(q) ? 3 : 9 }
    function znajdz(q) {
        const w = [];
        for (const p of programy) { let o = ocena(p.szuk, q); if (o === 9 && q.length > 2 && p.szukOpis.includes(q)) o = 5; if (o < 9) w.push({ o: o, p: p }) }
        for (const f of foldery) { let o = ocena(f.szuk, q); if (f.szukOpis) o = Math.min(o, ocena(f.szukOpis, q)); if (o < 9) w.push({ o: o + (f.glowny ? 0.1 : f.plik ? 0.7 : 0.5), p: f }) }
        return w.map((x, i) => [x, i]).sort((a, b) => a[0].o - b[0].o || a[1] - b[1]).slice(0, 60).map(x => x[0].p)
    }
    function folder(sciezka, nazwa, ikona, glowny) { const b = sciezka.split("/").pop(); return { nazwa: nazwa, opis: sciezka, ikona: ikona, id: "folder:" + encodeURIComponent(sciezka), folder: sciezka, glowny: glowny, szuk: prosto(nazwa), szukOpis: glowny ? prosto(b) : "" } }
    readonly property var rodzaje: ({ pdf: "application-pdf", png: "image-png", jpg: "image-jpeg", jpeg: "image-jpeg", webp: "image-webp", gif: "image-gif", svg: "image-svg+xml", txt: "text-plain", log: "text-plain", md: "text-markdown", csv: "text-csv", html: "text-html", css: "text-css", js: "application-javascript", json: "application-json", xml: "application-xml", py: "text-x-python", sh: "application-x-shellscript",
        zip: "application-zip", gz: "application-gzip", xz: "application-x-xz", rar: "application-vnd.rar", "7z": "application-x-7z-compressed", tar: "application-x-tar", deb: "application-vnd.debian.binary-package", iso: "application-x-cd-image", mp3: "audio-mpeg", flac: "audio-flac", ogg: "audio-ogg", wav: "audio-x-wav", mp4: "video-mp4", mkv: "video-x-matroska", webm: "video-webm", avi: "video-x-msvideo",
        doc: "application-msword", docx: "application-vnd.openxmlformats-officedocument.wordprocessingml.document", odt: "application-vnd.oasis.opendocument.text", xls: "application-vnd.ms-excel", xlsx: "application-vnd.openxmlformats-officedocument.spreadsheetml.sheet", ods: "application-vnd.oasis.opendocument.spreadsheet", ppt: "application-vnd.ms-powerpoint", pptx: "application-vnd.openxmlformats-officedocument.presentationml.presentation", odp: "application-vnd.oasis.opendocument.presentation" })
    function plik(sciezka) { const n = sciezka.split("/").pop(), k = n.lastIndexOf("."); return { nazwa: n, opis: sciezka, ikona: k > 0 && rodzaje[n.slice(k + 1).toLowerCase()] || "text-plain", id: "plik:" + encodeURIComponent(sciezka), folder: sciezka, plik: true, szuk: prosto(n), szukOpis: "" } }
    Komenda { id: spis; onNewData: (zr, d) => { const o = [], byly = {};
        for (const l of d.stdout.split("\n")) { const c = l.split("\t"); if (c.length < 4 || byly[c[3]]) continue; byly[c[3]] = 1; o.push(c[0] === "P" ? root.plik(c[3]) : root.folder(c[3], c[1], c[2], c[0] === "G")) }
        if (o.length) { root.foldery = o; root.kiedy = Date.now() } } }
    function odswiezFoldery() { if (Date.now() - kiedy > 30000) spis.wykonaj("bash '" + decodeURIComponent(Qt.resolvedUrl("../foldery.sh").toString().replace("file://", "")) + "' # " + Date.now()) }
    Component.onCompleted: odswiezFoldery()
    readonly property int stron: Math.max(4, Math.ceil(widoczne.length / naStronie))
    function klucz(id) { return id.replace(/^applications:/, "").replace(/\.desktop$/, "") }
    // ulubione: 7 dodatkowych slotow przy postaci; set (zalozone) stoi na stale
    readonly property int ileUlubionych: 7
    readonly property var ulubione: { const u = Plasmoid.configuration.ulubione.split(","); return Array.from({ length: ileUlubionych }, (_, i) => u[i] || "") }
    property var ciagniete: null  // { p, skad } w trakcie przeciagania; skad = numer slotu albo -1 (plecak)
    function maNaSobie(p) { const k = klucz(p.id); return zalozone.includes(k) || ulubione.includes(k) }
    function zapiszUlubione(u) { Plasmoid.configuration.ulubione = u.join(",") }
    function wloz(p, skad, dokad) {
        const u = ulubione.slice(), k = klucz(p.id);
        if (zalozone.includes(k)) return
        if (skad >= 0) { const t = u[dokad]; u[dokad] = u[skad]; u[skad] = t }  // miedzy slotami: zamiana miejsc
        else { const i = u.indexOf(k); if (i >= 0) u[i] = ""; u[dokad] = k }
        zapiszUlubione(u)
    }
    function wyjmij(i) { const u = ulubione.slice(); u[i] = ""; zapiszUlubione(u) }
    function prawy(p, nr) { if (nr >= 0) { wyjmij(nr); return } if (maNaSobie(p)) return; const i = ulubione.indexOf(""); if (i >= 0) wloz(p, -1, i) }
    function uruchom(p) { if (!p) return; if (p.folder) Qt.openUrlExternally("file://" + p.folder.split("/").map(encodeURIComponent).join("/")); else wszystkie.trigger(p.wiersz, "", null); expanded = false }
    function akcja(c) { expanded = false; k.wykonaj(c) }
    onExpandedChanged: function (otwarte) { ciagniete = null; if (otwarte) { szukaj = ""; strona = 0; odswiezFoldery() } }
    onSzukajChanged: { strona = 0; zaznaczony = 0 }
    Komenda { id: k }
    Sensors.Sensor { id: wolne; sensorId: "disk/all/free"; updateRateLimit: 10000 }

    Kicker.RootModel {
        id: korzen
        autoPopulate: true; appletInterface: root; flat: true; sorted: true; showSeparators: false; appNameFormat: 0
        showAllApps: true; showAllAppsCategorized: false; showTopLevelItems: false; showRecentApps: false; showRecentDocs: false; showPowerSession: false; showFavoritesPlaceholder: false
        onRefreshed: root.wez()
        onCountChanged: root.wez()
        Component.onCompleted: { if (typeof favoritesModel.initForClient === "function") favoritesModel.initForClient("org.smoczastal.ekwipunek"); refresh() }
    }
    function wez() { wszystkie = korzen.count > 0 ? korzen.modelForRow(0) : null; zbierz.restart() }
    Instantiator { id: lista; model: root.wszystkie; onCountChanged: zbierz.restart()
        delegate: QtObject { required property var model; required property int index } }
    Timer { id: zbierz; interval: 150; onTriggered: {
        const o = [], byly = {};
        for (let i = 0; i < lista.count; i++) { const e = lista.objectAt(i); if (!e || !e.model.favoriteId || byly[e.model.favoriteId]) continue; byly[e.model.favoriteId] = 1;
            o.push({ nazwa: e.model.display, opis: e.model.description || "", ikona: e.model.decoration, id: e.model.favoriteId, wiersz: e.index, szuk: root.prosto(e.model.display || ""), szukOpis: root.prosto(e.model.description || "") }) }
        const r = p => typeof p.ikona === "string" && Typy.kolejnosc[p.ikona] || 0;
        root.programy = o.sort((a, b) => r(a) - r(b) || a.nazwa.localeCompare(b.nazwa)) } }

    compactRepresentation: Item {
        id: c
        Layout.minimumWidth: height; Layout.preferredWidth: height; Layout.maximumWidth: height
        Image { anchors.centerIn: parent; width: Math.min(parent.height, 55); height: width; source: "m2/moneta.png"; smooth: true; scale: m.pressed ? 0.94 : 1 }
        Rectangle { anchors.centerIn: parent; width: Math.min(parent.height, 55) * .72; height: width; radius: width / 2; color: "#fff3b0"; opacity: m.containsMouse || root.expanded ? 0.22 : 0 }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: root.expanded = !root.expanded }
    }

    component Slot: PlasmaCore.ToolTipArea {
        id: s
        property var p: null
        property bool tlo: true
        property string miejsce: ""
        property int nr: -1  // numer slotu ulubionych
        readonly property bool cel: nr >= 0 && !!root.ciagniete
        readonly property bool sprzet: miejsce !== "" && nr < 0 && !!p && typeof p.ikona === "string" && !!Typy.typy[p.ikona]
        width: 48; height: 48; opacity: root.ciagniete && p && root.ciagniete.p === p ? 0.35 : 1; active: !root.ciagniete && !!p || !root.ciagniete && miejsce !== ""; mainText: p ? p.nazwa : miejsce
        subText: !p ? (nr >= 0 ? "Przeciągnij tu program z plecaka" : "Puste miejsce") : p.opis + (nr >= 0 ? "\nPrzeciągnij, żeby przełożyć. Prawy przycisk: wyjmij" : root.maNaSobie(p) ? "" : "\nPrzeciągnij na wolny slot albo kliknij prawym: ulubione")
        Image { visible: s.tlo; anchors.fill: parent; source: sm.containsMouse && s.p ? "m2/slot-jasny.png" : "m2/slot.png" }
        Rectangle { visible: s.cel; anchors { fill: parent; margins: 2 } color: "#24ffd98a"; border { color: "#c9a06a"; width: 1 } radius: 8 }
        Rectangle { visible: !s.tlo && sm.containsMouse && !!s.p; anchors { fill: parent; margins: 2 } color: "#30ffd98a"; border { color: "#ffd98a"; width: 1 } radius: 8 }
        Image { visible: s.sprzet; anchors.centerIn: parent; source: s.sprzet ? "m2/eq/" + s.p.ikona + ".png" : ""; readonly property real k: Math.min(1.5, (s.width - 8) / Math.max(1, implicitWidth), (s.height - 8) / Math.max(1, implicitHeight)); width: implicitWidth * k; height: implicitHeight * k }
        Kirigami.Icon { anchors.centerIn: parent; width: 34; height: 34; visible: !!s.p && !s.sprzet; source: s.p ? (typeof s.p.ikona === "string" && s.p.ikona[0] !== "/" ? s.p.ikona + "-przedmiot" : s.p.ikona) : ""; fallback: s.p && typeof s.p.ikona === "string" ? s.p.ikona : "application-x-executable" }
        MouseArea {
            id: sm
            property point start
            property bool wleczone: false
            anchors.fill: parent; hoverEnabled: true; preventStealing: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: root.ciagniete ? Qt.ClosedHandCursor : Qt.ArrowCursor
            onPressed: e => { start = Qt.point(e.x, e.y); wleczone = false }
            onPositionChanged: e => {
                if (!(pressedButtons & Qt.LeftButton) || !s.p) return
                if (!wleczone && Math.abs(e.x - start.x) + Math.abs(e.y - start.y) > 9 && (s.nr >= 0 || !root.maNaSobie(s.p))) { wleczone = true; root.ciagniete = { p: s.p, skad: s.nr } }
                if (wleczone) s.przesun(sm.mapToItem(null, e.x, e.y))
            }
            onReleased: e => { if (wleczone) s.pusc(sm.mapToItem(null, e.x, e.y)) }
            onCanceled: { wleczone = false; root.ciagniete = null }
            onClicked: e => { if (wleczone) { wleczone = false; return } if (!s.p) return; if (e.button === Qt.RightButton) root.prawy(s.p, s.nr); else root.uruchom(s.p) }
        }
        signal przesun(point g)
        signal pusc(point g)
    }
    readonly property string kwinSkrot: "gdbus call --session -d org.kde.kglobalaccel -o /component/kwin -m org.kde.kglobalaccel.Component.invokeShortcut "
    readonly property string wyjscie: "gdbus call --session -d org.kde.LogoutPrompt -o /LogoutPrompt -m org.kde.LogoutPrompt."
    readonly property var skille: [
        { i: "Trzystronne_Cięcie-P", n: "Trzystronne Cięcie", o: "Przegląd okien", c: kwinSkrot + "Overview" }, { i: "Wir_Miecza-P", n: "Wir Miecza", o: "Pokaż pulpit", c: kwinSkrot + "'Show Desktop'" },
        { i: "Berserk-P", n: "Berserk", o: "Monitor systemu", c: "plasma-systemmonitor" }, { i: "Aura_Miecza-P", n: "Aura Miecza", o: "Nowy terminal", c: "setsid -f konsole >/dev/null 2>&1" },
        { i: "Szarża-P", n: "Szarża", o: "Szybkie szukanie", c: "gdbus call --session -d org.kde.krunner -o /App -m org.kde.krunner.App.display" }, { i: "Wola_Życia-P", n: "Wola Życia", o: "Siatka pulpitów", c: kwinSkrot + "'Grid View'" }]
    readonly property var wsparcie: [
        { i: "Dowodzenie_Umiejętność", n: "Dowodzenie", o: "Ustawienia systemu", c: "systemsettings" }, { i: "Precyzja_Umiejętność", n: "Precyzja", o: "Zablokuj ekran", c: "loginctl lock-session" },
        { i: "Przywołaj_Konia_Umiejętność", n: "Przywołaj Konia", o: "Uśpij komputer", c: "systemctl suspend" }, { i: "Jeździectwo_Umiejętność", n: "Jeździectwo", o: "Wyloguj", c: wyjscie + "promptLogout" },
        { i: "Polimorfia_Umiejętność", n: "Polimorfia", o: "Uruchom ponownie", c: wyjscie + "promptReboot" }, { i: "Górnictwo_Umiejętność", n: "Górnictwo", o: "Wyłącz komputer", c: wyjscie + "promptShutDown" }]
    component Skill: Rectangle {
        id: sk
        property var d
        width: 232; height: 46; color: km.containsMouse ? "#3a1a0c" : "#90000000"; border { color: km.containsMouse ? "#c9a06a" : "#3c3631"; width: 1 }
        Image { id: im; x: 5; anchors.verticalCenter: parent.verticalCenter; width: 36; height: 36; source: "m2/skille/" + sk.d.i + ".png" }
        Column { anchors { left: im.right; leftMargin: 9; verticalCenter: parent.verticalCenter }
            Napis { text: sk.d.o; font.pixelSize: 13 }
            Napis { text: sk.d.n; font.pixelSize: 11; color: "#c9a06a" } }
        Napis { anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } text: sk.d.i.endsWith("-P") ? "P" : "M"; color: "#ffd98a"; font { pixelSize: 14; bold: true } }
        MouseArea { id: km; anchors.fill: parent; hoverEnabled: true; onClicked: root.akcja(sk.d.c) }
    }
    fullRepresentation: Item {
        id: pelne
        readonly property real sk: Math.min(1, (Screen.height - 90) / 770)  // male ekrany laptopow: calosc proporcjonalnie mniejsza
        Layout.minimumWidth: 528 * sk; Layout.preferredWidth: 528 * sk; Layout.maximumWidth: 528 * sk
        Layout.minimumHeight: 754 * sk; Layout.preferredHeight: 754 * sk; Layout.maximumHeight: 754 * sk
        Item {
        id: full
        width: 528; height: 754; scale: pelne.sk; transformOrigin: Item.TopLeft
        Connections { target: root; function onExpandedChanged() { if (root.expanded) { pole.text = ""; pole.forceActiveFocus() } } }
        Component.onCompleted: pole.forceActiveFocus()
        Okno {
            width: 256; height: parent.height; tytul: "Umiejętności"
            Column { spacing: 4
                Napis { text: "Umiejętności body"; color: "#ffd98a" }
                Repeater { model: root.skille; Skill { required property var modelData; d: modelData } }
                Item { width: 1; height: 6 }
                Napis { text: "Umiejętności wsparcia"; color: "#ffd98a" }
                Repeater { model: root.wsparcie; Skill { required property var modelData; d: modelData } }
            }
        }
        Okno {
            x: 264; width: 264; height: parent.height; tytul: "Ekwipunek"
            Item {
                id: lalka
                x: 4; width: 232; height: 279
                Image { anchors.fill: parent; source: "m2/lalka.png"; smooth: true }
                // miejsca jak w grze: bron zajmuje 3 pola, zbroja 2; pola z u: true to ulubione
                readonly property var pola: [{ t: "bron", x: 21, y: 52, h: 3, n: "Broń" }, { t: "helm", x: 57, y: 20, h: 1, n: "Hełm" }, { t: "zbroja", x: 57, y: 67.5, h: 2, n: "Zbroja" }, { t: "tarcza", x: 93, y: 52, h: 1, n: "Tarcza" }, { t: "bransoleta", x: 93, y: 83, h: 1, n: "Bransoleta" },
                    { t: "kolczyki", x: 133, y: 52, h: 1, n: "Kolczyki" }, { t: "naszyjnik", x: 133, y: 83, h: 1, n: "Naszyjnik" }, { t: "buty", x: 57, y: 162, h: 1, n: "Buty" }]
                readonly property var wolne: [[93, 20], [133, 20], [21, 124], [57, 124], [93, 124], [21, 162], [93, 162]]
                function program(id) { if (id && id.startsWith("folder:")) { const c = decodeURIComponent(id.slice(7)), g = root.foldery.find(f => f.folder === c); return g || root.folder(c, c.split("/").pop(), "folder", false) } if (id && id.startsWith("plik:")) return root.plik(decodeURIComponent(id.slice(5))); return id ? root.programy.find(q => root.klucz(q.id) === id) || null : null }
                readonly property var ulozone: { const o = pola.map(() => null);
                    for (const id of root.zalozone) { const p = program(id); if (!p) continue; const i = pola.findIndex((f, j) => f.t === Typy.typy[p.ikona] && !o[j]); if (i >= 0) o[i] = p }
                    return o }
                function slotPod(g) { const q = lalka.mapFromItem(null, g.x, g.y); return wolne.findIndex(w => Math.abs(q.x - w[0] * 1.5) <= 25 && Math.abs(q.y - w[1] * 1.5) <= 25) }
                function pusc(g) {
                    const c = root.ciagniete, i = slotPod(g), q = lalka.mapFromItem(null, g.x, g.y); root.ciagniete = null
                    if (!c) return
                    if (i >= 0) { if (i !== c.skad) root.wloz(c.p, c.skad, i) }
                    else if (c.skad >= 0 && q.y > lalka.height) root.wyjmij(c.skad)  // upuszczone na plecak: wraca do plecaka
                }
                Repeater { model: lalka.pola.length
                    Slot { required property int index; readonly property var pole: lalka.pola[index]
                        tlo: false; x: pole.x * 1.5 - 24; y: pole.y * 1.5 - 24 * pole.h; height: 48 * pole.h; p: lalka.ulozone[index]; miejsce: pole.n } }
                Repeater { model: root.ileUlubionych
                    Slot { required property int index
                        tlo: false; nr: index; miejsce: "Ulubione"; x: lalka.wolne[index][0] * 1.5 - 24; y: lalka.wolne[index][1] * 1.5 - 24; p: lalka.program(root.ulubione[index])
                        onPrzesun: g => duch.przesun(g); onPusc: g => lalka.pusc(g) } }
            }
            Row {
                id: karty
                visible: !root.szukaj.trim()
                anchors { top: lalka.bottom; topMargin: 6 } spacing: 2
                Repeater { model: root.stron
                    BorderImage { id: kt; required property int index; width: (240 - 2 * (root.stron - 1)) / root.stron; height: 22; source: index === root.strona ? "m2/przycisk-jasny.png" : "m2/przycisk.png"; border { left: 4; right: 4; top: 4; bottom: 4 }
                        Napis { anchors.centerIn: parent; text: ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"][kt.index] || kt.index + 1 }
                        MouseArea { anchors.fill: parent; onClicked: root.strona = kt.index } } }
            }
            Grid {
                id: siatka
                visible: karty.visible
                anchors { top: karty.bottom; topMargin: 4 } columns: 5
                Repeater { model: root.naStronie; Slot { required property int index; width: 48; height: 48; p: root.widoczne[root.strona * root.naStronie + index] || null; onPrzesun: g => duch.przesun(g); onPusc: g => lalka.pusc(g) } }
                WheelHandler { onWheel: e => root.strona = Math.max(0, Math.min(root.stron - 1, root.strona + (e.angleDelta.y < 0 ? 1 : -1))) }
            }
            ListView {
                id: wykaz
                visible: !karty.visible; clip: true; spacing: 2; boundsBehavior: Flickable.StopAtBounds; model: root.wyniki; currentIndex: root.zaznaczony; highlightMoveDuration: 0
                anchors { top: karty.top; bottom: siatka.bottom } width: 240
                Napis { visible: !root.wyniki.length; anchors.centerIn: parent; text: "Nic takiego nie leży w plecaku."; color: "#a89c8c" }
                delegate: Rectangle {
                    id: wr
                    required property var modelData
                    required property int index
                    readonly property bool wybrany: index === root.zaznaczony
                    width: 240; height: 40; color: wybrany ? "#7a2c10" : wm.containsMouse ? "#3a1a0c" : "#90000000"; border { color: wybrany ? "#d8a878" : "#3c3631"; width: 1 }
                    Kirigami.Icon { id: wi; x: 6; anchors.verticalCenter: parent.verticalCenter; width: 30; height: 30; source: typeof wr.modelData.ikona === "string" && wr.modelData.ikona[0] !== "/" ? wr.modelData.ikona + "-przedmiot" : wr.modelData.ikona; fallback: typeof wr.modelData.ikona === "string" ? wr.modelData.ikona : "application-x-executable" }
                    Column { anchors { left: wi.right; leftMargin: 8; right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        Napis { width: parent.width; text: wr.modelData.nazwa; font.pixelSize: 13 }
                        Napis { width: parent.width; text: wr.modelData.folder ? wr.modelData.folder.replace(/^\/home\/[^\/]+/, "~") : wr.modelData.opis; font.pixelSize: 10; color: "#c9a06a"; elide: wr.modelData.folder ? Text.ElideMiddle : Text.ElideRight; visible: text !== "" } }
                    MouseArea { id: wm; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: e => { if (e.button === Qt.RightButton) root.prawy(wr.modelData, -1); else root.uruchom(wr.modelData) } }
                }
            }
            Rectangle {
                id: szuk
                anchors { top: siatka.bottom; topMargin: 6 } width: 240; height: 22; radius: 4; color: "#c0000000"; border { color: pole.activeFocus ? "#ffd98a" : "#d8ccbc"; width: 1 }
                Napis { visible: !pole.text; anchors { left: parent.left; leftMargin: 9; verticalCenter: parent.verticalCenter } text: "Szukaj programu, folderu, pliku…"; color: "#a89c8c" }
                TextInput { id: pole; focus: true; anchors { fill: parent; leftMargin: 7; rightMargin: 6 } verticalAlignment: TextInput.AlignVCenter; color: "#fff6e6"; font.pixelSize: 12; clip: true; onTextChanged: root.szukaj = text
                    onAccepted: root.uruchom(root.szukaj.trim() ? root.wyniki[root.zaznaczony] : null); Keys.onDownPressed: root.zaznaczony = Math.min(root.wyniki.length - 1, root.zaznaczony + 1); Keys.onUpPressed: root.zaznaczony = Math.max(0, root.zaznaczony - 1); Keys.onEscapePressed: root.expanded = false }
            }
            PlasmaCore.ToolTipArea {
                anchors { top: szuk.bottom; topMargin: 6 } width: 240; height: 20; mainText: "Yang"; subText: "Wolne miejsce na dysku w MB"
                Image { x: 2; width: 18; height: 18; source: "m2/yang.png"; anchors.verticalCenter: parent.verticalCenter }
                Pole { x: 26; width: 214; height: 20; text: Number(Math.floor((Number(wolne.value) || 0) / 1048576)).toLocaleString(Qt.locale("pl_PL"), "f", 0) + " Yang" }
            }
        }
        Kirigami.Icon {  // ikonka pod kursorem w trakcie przeciagania
            id: duch
            function przesun(g) { const q = full.mapFromItem(null, g.x, g.y); x = q.x - width / 2; y = q.y - height / 2 }
            readonly property var c: root.ciagniete
            visible: !!c; width: 38; height: 38; z: 99; opacity: 0.95
            source: c ? (typeof c.p.ikona === "string" && c.p.ikona[0] !== "/" ? c.p.ikona + "-przedmiot" : c.p.ikona) : ""; fallback: c && typeof c.p.ikona === "string" ? c.p.ikona : "application-x-executable"
        }
        }
    }
}
