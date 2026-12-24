import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.coreaddons as KCoreAddons

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: "Czat (terminal)"
    toolTipSubText: "Kliknij, żeby rozwinąć albo zwinąć terminal"
    KCoreAddons.KUser { id: me }
    Komenda { id: k }
    property int nr: 0  // inna tresc polecenia za kazdym razem, inaczej silnik pomija powtorzone klikniecie
    function przelacz() { k.wykonaj("NR=" + (++nr) + " bash '" + decodeURIComponent(Qt.resolvedUrl("../czat.sh").toString().replace("file://", "")) + "'") }
    Plasmoid.onActivated: przelacz()
    fullRepresentation: Item {
        id: f
        Layout.minimumWidth: 260; Layout.preferredWidth: 460; Layout.maximumWidth: 460
        Rectangle { anchors { fill: parent; topMargin: 5; bottomMargin: 5 } color: "#90000000"; border { color: "#3c3631"; width: 1 } }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: root.przelacz() }
        RowLayout {
            anchors { fill: parent; leftMargin: 8; rightMargin: 8 } spacing: 6
            Rectangle { implicitWidth: 66; implicitHeight: 24; radius: 5; color: "transparent"; border { color: "#f0e8dc"; width: 1 } Napis { anchors.centerIn: parent; text: "Normalny" } }
            Rectangle {
                Layout.fillWidth: true; implicitHeight: 24; radius: 5; color: m.containsMouse ? "#60301408" : "transparent"; border { color: m.containsMouse ? "#ffd98a" : "#f0e8dc"; width: 1 }
                Row { x: 8; anchors.verticalCenter: parent.verticalCenter; spacing: 1
                    Napis { text: me.loginName + " : " }
                    Rectangle { width: 2; height: 14; color: "#fff"; anchors.verticalCenter: parent.verticalCenter; SequentialAnimation on opacity { running: m.containsMouse; loops: Animation.Infinite; PropertyAction { value: 1 } PauseAnimation { duration: 500 } PropertyAction { value: 0 } PauseAnimation { duration: 500 } } } }
            }
            Image { source: "m2/enter.png"; Layout.preferredWidth: 25; Layout.preferredHeight: 23 }
            Image { source: "m2/log.png"; Layout.preferredWidth: 25; Layout.preferredHeight: 23; MouseArea { anchors.fill: parent; onClicked: k.wykonaj("setsid -f konsole >/dev/null 2>&1") } }
        }
    }

    // cyferki skrotow Meta+1..9 na ikonach programow; gdy Plasma zmieni budowe paska, po prostu ich nie bedzie
    property Item kontener: null
    property Item zadania: null
    property var miejsca: []
    function szukajPaska() {
        for (let p = root; p; p = p.parent) for (const c of p.children || []) { const a = c.applet; if (a && a.plasmoid && a.plasmoid.pluginName === "org.kde.plasma.icontasks") {
            const lista = (o, d) => { if (!o || d > 8) return null; const k = o.children || []; for (const x of k) if (x.index === 0 && x.width > 20 && x.height > 20) return o; for (const x of k) { const r = lista(x, d + 1); if (r) return r } return null };
            const l = lista(c, 0); if (l) { kontener = c; zadania = l; odswiezCyferki() } return } }
    }
    function odswiezCyferki() {
        if (!zadania || !kontener) { miejsca = []; return }
        miejsca = Array.from(zadania.children).filter(t => t.index !== undefined && t.visible && t.width > 20).sort((a, b) => a.x - b.x).slice(0, 9).map(t => { const q = t.mapToItem(kontener, 0, 0); return { x: q.x, y: q.y } })
    }
    Timer { interval: 1500; running: true; repeat: true; onTriggered: root.zadania ? root.odswiezCyferki() : root.szukajPaska() }
    Connections { target: root.zadania; ignoreUnknownSignals: true; function onChildrenChanged() { Qt.callLater(root.odswiezCyferki) } function onWidthChanged() { Qt.callLater(root.odswiezCyferki) } }
    Repeater { model: root.miejsca; Napis { required property var modelData; required property int index; parent: root.kontener; z: 50; x: modelData.x + 7; y: modelData.y + 5; text: index + 1; font { pixelSize: 11; bold: true } color: "#ffffff" } }
}
