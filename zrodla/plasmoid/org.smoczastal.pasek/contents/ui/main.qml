import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Sensors.Sensor { id: bat; sensorId: "power/battery_BAT1/chargePercentage"; updateRateLimit: 5000 }
    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent"; updateRateLimit: 2000 }
    Sensors.Sensor { id: dysk; sensorId: "disk/all/freePercent"; updateRateLimit: 10000 }
    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: 2000 }
    Sensors.Sensor { id: ramU; sensorId: "memory/physical/used"; updateRateLimit: 2000 }
    Sensors.Sensor { id: ramT; sensorId: "memory/physical/total" }
    readonly property real exp: num(ram) / 100  // kule EXP: zajety RAM, kazda to 25%
    function num(s) { const v = Number(s.value); return isNaN(v) ? 0 : v }
    toolTipMainText: "HP " + Math.round(num(bat)) + "%   SP " + Math.round(num(dysk)) + "%   ST " + Math.round(100 - num(cpu)) + "%"
    toolTipSubText: "HP: bateria\nSP: wolne miejsce na dysku\nST: wolny procesor\nKule EXP: zajęty RAM, " + Math.round(num(ram)) + "% (" + ramU.formattedValue + " z " + ramT.formattedValue + ")"
    fullRepresentation: Item {
        id: f
        readonly property real k: Math.min(1.3, Math.max(0.8, (height - 2) / 37))
        implicitWidth: 230 * k; Layout.preferredWidth: 222 * k; Layout.minimumWidth: 222 * k; Layout.maximumWidth: 222 * k
        Item {
            width: 218; height: 37; anchors.centerIn: parent; scale: f.k
            Miernik { y: 0; width: 110; rodzaj: "hp"; ile: root.num(bat) / 100 }
            Miernik { y: 14; width: 110; rodzaj: "sp"; ile: root.num(dysk) / 100 }
            Miernik { y: 29; width: 110; rodzaj: "st"; ile: 1 - root.num(cpu) / 100 }
            Repeater { model: 4
                Item { required property int index; readonly property real c: Math.max(0, Math.min(1, root.exp * 4 - index)); x: 116 + index * 26; y: 6; width: 24; height: 24
                    Image { source: "m2/kula0.png" }
                    Item { clip: true; anchors.bottom: parent.bottom; width: 24; height: c <= 0 ? 0 : 3 + 18 * c + (c >= 1 ? 3 : 0); Behavior on height { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } } Image { source: "m2/kula1.png"; anchors.bottom: parent.bottom } } } }
        }
    }
}
