import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent"; updateRateLimit: 2000 }
    Sensors.Sensor { id: ramU; sensorId: "memory/physical/used"; updateRateLimit: 2000 }
    Sensors.Sensor { id: ramT; sensorId: "memory/physical/total" }
    Sensors.Sensor { id: swp; sensorId: "memory/swap/usedPercent"; updateRateLimit: 5000 }
    Sensors.Sensor { id: rx; sensorId: "network/all/download"; updateRateLimit: 1000; onValueChanged: root.szczytRx = Math.max(root.num(rx), root.szczytRx * 0.98, 131072) }
    Sensors.Sensor { id: tx; sensorId: "network/all/upload"; updateRateLimit: 1000; onValueChanged: root.szczytTx = Math.max(root.num(tx), root.szczytTx * 0.98, 131072) }
    property real szczytRx: 131072
    property real szczytTx: 131072
    function num(s) { const v = Number(s.value); return isNaN(v) ? 0 : v }
    toolTipMainText: "Zasoby"
    toolTipSubText: "RAM: " + ramU.formattedValue + " z " + ramT.formattedValue + "\nPaski RX i TX są względem ostatniego szczytu"
    component W: Item {
        property alias nazwa: n.text; property alias rodzaj: b.rodzaj; property alias ile: b.ile; property alias opis: o.text
        width: parent.width; height: 19
        Napis { id: n; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 11; color: "#ffd98a" }
        Miernik { id: b; x: 38; width: parent.width - 38 - 68; height: 13; anchors.verticalCenter: parent.verticalCenter }
        Napis { id: o; anchors { right: parent.right; verticalCenter: parent.verticalCenter } font.pixelSize: 11 }
    }
    fullRepresentation: Item {
        implicitWidth: 240; implicitHeight: 128
        Layout.minimumWidth: 200; Layout.minimumHeight: 128; Layout.preferredWidth: 240; Layout.preferredHeight: 128
        Okno {
            anchors.fill: parent; tytul: "Zasoby"
            Column { width: parent.width; spacing: 1
                W { nazwa: "RAM"; rodzaj: "hp"; ile: root.num(ram) / 100; opis: ramU.formattedValue }
                W { nazwa: "SWAP"; rodzaj: "hp"; ile: root.num(swp) / 100; opis: Math.round(root.num(swp)) + "%" }
                W { nazwa: "RX"; rodzaj: "sp"; ile: root.num(rx) / root.szczytRx; opis: rx.formattedValue }
                W { nazwa: "TX"; rodzaj: "sp"; ile: root.num(tx) / root.szczytTx; opis: tx.formattedValue } }
        }
    }
}
