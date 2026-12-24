import QtQuick
import org.kde.plasma.core as PlasmaCore
import org.kde.coreaddons as KCoreAddons
import org.kde.ksysguard.sensors as Sensors

Okno {  // okno Postaci jak w kliencie: portret, poziom i EXP, pod spodem zakladki
    id: w
    property int zakladka: 0
    property var skille: []
    property var wsparcie: []
    property string skrypt
    signal wybrano(int i)
    signal akcja(string c)
    tytul: "Postać"; lewy: 78
    readonly property bool pokazane: visible
    function num(s) { const v = Number(s.value); return isNaN(v) ? 0 : v }
    function gb(s) { return (num(s) / 1073741824).toLocaleString(Qt.locale("pl_PL"), "f", 1) }
    function rozm(s) { const g = num(s) / 1073741824; return g > 1000 ? (g / 1024).toLocaleString(Qt.locale("pl_PL"), "f", 2) + " TiB" : Math.round(g) + " GiB" }
    function proc(s) { return Math.round(num(s)) + "%" }
    function czas(s) { const m = Math.floor(num(s) / 60), h = Math.floor(m / 60), d = Math.floor(h / 24); return d ? d + " d " + h % 24 + " h" : h + ":" + ("0" + m % 60).slice(-2) }
    KCoreAddons.KUser { id: me }
    component S: Sensors.Sensor { enabled: w.pokazane; updateRateLimit: 2000 }
    S { id: host; sensorId: "os/system/hostname" } S { id: cpu; sensorId: "cpu/all/usage" } S { id: ghz; sensorId: "cpu/all/averageFrequency" } S { id: tcpu; sensorId: "cpu/all/averageTemperature" }
    S { id: ram; sensorId: "memory/physical/usedPercent" } S { id: ramU; sensorId: "memory/physical/used" } S { id: ramT; sensorId: "memory/physical/total" } S { id: swp; sensorId: "memory/swap/usedPercent" }
    S { id: gpu; sensorId: "gpu/all/usage" } S { id: dysk; sensorId: "disk/all/usedPercent" } S { id: wolne; sensorId: "disk/all/free" } S { id: bat; sensorId: "power/battery_BAT1/chargePercentage" }
    S { id: rx; sensorId: "network/all/download" } S { id: tx; sensorId: "network/all/upload" } S { id: up; sensorId: "os/system/uptime"; updateRateLimit: 30000 }
    Item {
        x: -5; y: -30; width: 70; height: 70
        Rectangle { anchors { fill: parent; margins: 3 } color: "#000" }
        Image { anchors { fill: parent; margins: 4 } source: me.faceIconUrl; fillMode: Image.PreserveAspectCrop; mipmap: true }
        BorderImage { anchors.fill: parent; source: "m2/portret-ramka.png"; border { left: 8; right: 8; top: 8; bottom: 8 } }
    }
    Pole { x: 72; width: (parent.width - 72) / 2 - 2; height: 22; text: host.value || "Gildia" }
    Pole { x: 72 + (parent.width - 72) / 2; width: (parent.width - 72) / 2; height: 22; text: me.loginName; kolor: "#ffd98a" }
    Rectangle {
        y: 46; width: parent.width; height: 34; color: "#000"; border { color: "#6a625c"; width: 1 } radius: 2
        Row { anchors.centerIn: parent; spacing: 7
            Image { source: "m2/lv.png"; anchors.verticalCenter: parent.verticalCenter } Poziom { font { pixelSize: 15; bold: true } anchors.verticalCenter: parent.verticalCenter }
            Rectangle { width: 1; height: 20; color: "#6a625c"; anchors.verticalCenter: parent.verticalCenter }
            Image { source: "m2/exp.png"; anchors.verticalCenter: parent.verticalCenter } Napis { text: w.gb(ramU) + " / " + w.gb(ramT) + " GiB"; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter } }
    }
    Item {
        id: tresc
        y: 92; width: parent.width; height: parent.height - 92 - 44
        // ---- Status
        Column {
            visible: w.zakladka === 0; width: parent.width; spacing: 9
            component Wiersz: Row { property alias a: ca.d; property alias b: cb.d; spacing: 8; Cecha { id: ca } Cecha { id: cb } }
            component Cecha: Row {
                property var d: ["", "", ""]
                spacing: 6
                Image { source: parent.d[0] ? "m2/stat/" + parent.d[0] + ".png" : ""; width: 36; height: 36; smooth: true }
                Column { spacing: 2
                    Napis { text: parent.parent.d[1]; style: Text.Normal; color: "#e8c890"; font.pixelSize: 11; width: 70 }
                    Pole { width: 70; height: 20; text: parent.parent.d[2] } }
            }
            Napis { text: "Siły komputera"; style: Text.Normal; color: "#ffd98a"; font { pixelSize: 14; weight: Font.DemiBold } }
            Wiersz { a: ["wit", "Procesor", w.proc(cpu)]; b: ["pz", "Bateria", bat.value !== undefined && bat.value !== null && bat.value !== "" ? w.proc(bat) : "sieć"] }
            Wiersz { a: ["int", "Pamięć", w.proc(ram)]; b: ["pm", "Pamięć swap", w.proc(swp)] }
            Wiersz { a: ["sil", "Grafika", w.proc(gpu)]; b: ["atak", "Taktowanie", (w.num(ghz) / 1000).toLocaleString(Qt.locale("pl_PL"), "f", 1) + " GHz"] }
            Wiersz { a: ["zr", "Dysk zajęty", w.proc(dysk)]; b: ["obrona", "Dysk wolny", w.rozm(wolne)] }
            Rectangle { width: parent.width; height: 1; color: "#4a423a" }
            Napis { text: "Ruch i czas"; style: Text.Normal; color: "#ffd98a"; font { pixelSize: 14; weight: Font.DemiBold } }
            Wiersz { a: ["ruch", "Pobieranie", rx.formattedValue]; b: ["matak", "Wysyłanie", tx.formattedValue] }
            Wiersz { a: ["magia", "Czas gry", w.czas(up)]; b: ["mobrona", "Temperatura", w.num(tcpu) > 0 ? Math.round(w.num(tcpu)) + " °C" : "brak"] }
            Rectangle { width: parent.width; height: 1; color: "#4a423a" }
            Napis { text: "Najwięcej RAM-u zjadają"; style: Text.Normal; color: "#ffd98a"; font { pixelSize: 14; weight: Font.DemiBold } }
            Column { spacing: 5
                Repeater { model: w.zjadacze
                    Item { required property var modelData; readonly property real czesc: modelData.m / Math.max(1, w.zjadacze.length ? w.zjadacze[0].m : 1); width: 232; height: 17
                        Napis { width: 96; anchors.verticalCenter: parent.verticalCenter; text: modelData.n; style: Text.Normal }
                        Miernik { x: 102; width: 66; height: 13; anchors.verticalCenter: parent.verticalCenter; rodzaj: "hp"; ile: parent.czesc }
                        Napis { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: modelData.m > 1023 ? (modelData.m / 1024).toLocaleString(Qt.locale("pl_PL"), "f", 1) + " GiB" : modelData.m + " MiB"; style: Text.Normal; color: "#e8c890"; font.pixelSize: 11 } } }
            }
        }
        // ---- Umiejetnosci
        Column {
            visible: w.zakladka === 1; spacing: 2
            Napis { text: "Umiejętności body"; style: Text.Normal; color: "#ffd98a"; font { pixelSize: 14; weight: Font.DemiBold } }
            Repeater { model: w.skille; Skill { required property var modelData; d: modelData; height: 41; onKlik: w.akcja(modelData.c) } }
            Napis { topPadding: 3; text: "Umiejętności wsparcia"; style: Text.Normal; color: "#ffd98a"; font { pixelSize: 14; weight: Font.DemiBold } }
            Repeater { model: w.wsparcie; Skill { required property var modelData; d: modelData; height: 41; onKlik: w.akcja(modelData.c) } }
        }
        // ---- Zadania
        Napis { visible: w.zakladka === 3; text: "Zadania"; style: Text.Normal; color: "#ffd98a"; font { pixelSize: 14; weight: Font.DemiBold } }
        Loader { visible: w.zakladka === 3; anchors { fill: parent; topMargin: 24 } source: "Zadania.qml" }
        // ---- Przelaczniki
        Column {
            visible: w.zakladka === 2; spacing: 4
            Napis { text: "Szybkie przełączniki"; style: Text.Normal; color: "#ffd98a"; font { pixelSize: 14; weight: Font.DemiBold } }
            Repeater { model: w.przelaczniki; Skill { required property var modelData; readonly property string st: w.stany[modelData.k] || ""; visible: st !== ""; d: modelData; plik: modelData.i ? modelData.i + ".png" : modelData.k + (st === "0" ? "-0" : "-1") + ".svg"; stan: modelData.k === "moc" ? ({ "power-saver": "OSZCZ.", balanced: "NORM.", performance: "MAX" })[st] || st : st === "1" ? "WŁ." : "WYŁ."; swieci: st !== "0" && st !== "power-saver"
                onKlik: { zmien.wykonaj(modelData.k === "wifi" ? "nmcli radio wifi " + (st === "1" ? "off" : "on") : modelData.k === "bt" ? "bluetoothctl power " + (st === "1" ? "off" : "on") : modelData.k === "moc" ? "powerprofilesctl set " + ({ "power-saver": "balanced", balanced: "performance", performance: "power-saver" })[st] : modelData.c); odczekaj.restart() } } }
        }
    }
    readonly property string kg: "gdbus call --session -d org.kde.kglobalaccel -o /component/"
    readonly property string ks: " -m org.kde.kglobalaccel.Component.invokeShortcut "
    readonly property var przelaczniki: [{ k: "noc", i: "Ząb_dzika", o: "Tryb nocny", n: "Cieplejszy ekran", c: kg + "kwin" + ks + "'Toggle Night Color'" }, { k: "cisza", i: "Trzecia_Ręka", o: "Nie przeszkadzać", n: "Bez powiadomień", c: kg + "plasmashell" + ks + "'toggle do not disturb'" },
        { k: "dzwiek", o: "Dźwięk", n: "Głośniki", c: "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" }, { k: "mikrofon", o: "Mikrofon", n: "Nagrywanie", c: "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle" },
        { k: "wifi", i: "Pajęcza_sieć", o: "Wi-Fi", n: "Sieć bezprzewodowa" }, { k: "bt", i: "Marmur_Rybaka", o: "Bluetooth", n: "Słuchawki, myszka" }, { k: "moc", i: "Zielona_mikstura(d)", o: "Zasilanie", n: "Tryb baterii" }]
    property var stany: ({})
    property var zjadacze: []
    Komenda { id: topram; onNewData: (z, d) => w.zjadacze = d.stdout.split("\n").filter(l => l).map(l => ({ m: Number(l.split("\t")[0]), n: l.split("\t")[1] })) }
    Timer { interval: 5000; repeat: true; triggeredOnStart: true; running: w.pokazane && w.zakladka === 0; onTriggered: topram.wykonaj("bash '" + w.skrypt.replace("stany.sh", "topram.sh") + "' # " + Date.now()) }
    Komenda { id: zmien }
    Komenda { id: stan; onNewData: (z, d) => { const o = {}; for (const l of d.stdout.split("\n")) { const i = l.indexOf("="); if (i > 0) o[l.slice(0, i)] = l.slice(i + 1) } w.stany = o } }
    function odswiez() { stan.wykonaj("bash '" + skrypt + "' # " + Date.now()) }
    Timer { interval: 4000; repeat: true; triggeredOnStart: true; running: w.pokazane && w.zakladka === 2; onTriggered: w.odswiez() }
    Timer { id: odczekaj; interval: 700; onTriggered: w.odswiez() }
    Row {
        anchors.bottom: parent.bottom; spacing: 3
        Repeater { model: ["Status", "Umiejętności", "Przełączniki", "Zadania"]
            PlasmaCore.ToolTipArea { id: z; required property int index; required property string modelData; width: 55; height: 38; mainText: modelData
                BorderImage { anchors.fill: parent; source: z.index === w.zakladka ? "m2/przycisk-jasny.png" : "m2/przycisk.png"; border { left: 4; right: 4; top: 4; bottom: 4 } }
                Image { anchors.centerIn: parent; width: 41; height: 29; source: "m2/stat/karta" + z.index + ".png"; smooth: true }
                MouseArea { anchors.fill: parent; onClicked: w.wybrano(z.index) } } }
    }
}
