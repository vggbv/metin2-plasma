import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.coreaddons as KCoreAddons
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    toolTipMainText: "Postać"
    toolTipSubText: "PD: ile minut dnia już za tobą"
    KCoreAddons.KUser { id: me }
    Sensors.Sensor { id: host; sensorId: "os/system/hostname" }
    property date now: new Date()
    Timer { interval: 30000; repeat: true; running: true; onTriggered: root.now = new Date() }
    readonly property int minuty: now.getHours() * 60 + now.getMinutes()
    fullRepresentation: Item {
        implicitWidth: 288; implicitHeight: 128
        Layout.minimumWidth: 260; Layout.minimumHeight: 128; Layout.preferredWidth: 288; Layout.preferredHeight: 128
        Okno {
            anchors.fill: parent; tytul: "Postać"; lewy: 78
            Item {
                x: -5; y: -30; width: 70; height: 70
                Rectangle { anchors { fill: parent; margins: 3 } color: "#000" }
                Image { anchors { fill: parent; margins: 4 } source: me.faceIconUrl; fillMode: Image.PreserveAspectCrop; mipmap: true }
                BorderImage { anchors.fill: parent; source: "m2/portret-ramka.png"; border { left: 8; right: 8; top: 8; bottom: 8 } }
            }
            Pole { x: 72; y: 0; width: (parent.width - 72) / 2 - 2; height: 22; text: host.value || "Gildia" }
            Pole { x: 72 + (parent.width - 72) / 2; y: 0; width: (parent.width - 72) / 2; height: 22; text: me.loginName; kolor: "#ffd98a" }
            Rectangle {
                x: 0; y: 46; width: parent.width; height: parent.height - 46; color: "#000"; border { color: "#6a625c"; width: 1 } radius: 2
                Row { anchors.centerIn: parent; spacing: 7
                    Image { source: "m2/lv.png"; anchors.verticalCenter: parent.verticalCenter }
                    Napis { text: "99"; font { pixelSize: 15; bold: true } anchors.verticalCenter: parent.verticalCenter }
                    Rectangle { width: 1; height: 20; color: "#6a625c"; anchors.verticalCenter: parent.verticalCenter }
                    Image { source: "m2/exp.png"; anchors.verticalCenter: parent.verticalCenter }
                    Napis { text: root.minuty + " / 1440"; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter } }
            }
        }
    }
}
