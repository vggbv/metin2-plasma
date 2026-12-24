import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.workspace.calendar as PlasmaCalendar

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    property date teraz: new Date()
    readonly property var pl: Qt.locale("pl_PL")
    Timer { interval: 1000 * (60 - new Date().getSeconds()) + 50; running: true; repeat: false; onTriggered: { root.teraz = new Date(); interval = 1000 * (60 - new Date().getSeconds()) + 50; restart() } }
    toolTipMainText: teraz.toLocaleTimeString(pl, "HH:mm"); toolTipSubText: teraz.toLocaleDateString(pl, "dddd, d MMMM yyyy")
    onExpandedChanged: function (o) { if (o) teraz = new Date() }
    compactRepresentation: Item {
        Layout.minimumWidth: 92; Layout.preferredWidth: 92; Layout.maximumWidth: 92
        Rectangle { anchors.centerIn: parent; width: 88; height: Math.min(46, parent.height - 6); color: m.containsMouse || root.expanded ? "#2a1408" : "#000000"; border { color: m.containsMouse || root.expanded ? "#c9a06a" : "#6a625c"; width: 1 }
            Rectangle { anchors { fill: parent; margins: 1 } color: "transparent"; border { color: "#1c1916"; width: 1 } }
            Column { anchors.centerIn: parent; spacing: -1
                Napis { anchors.horizontalCenter: parent.horizontalCenter; text: root.teraz.toLocaleTimeString(root.pl, "HH:mm"); style: Text.Normal; color: "#ffffff"; font { pixelSize: 20; weight: Font.DemiBold; letterSpacing: 1 } }
                Napis { anchors.horizontalCenter: parent.horizontalCenter; text: root.teraz.toLocaleDateString(root.pl, "ddd d MMM").replace(/\./g, ""); style: Text.Normal; color: "#e8c890"; font.pixelSize: 12 } } }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: root.expanded = !root.expanded }
    }
    fullRepresentation: Item {
        Layout.minimumWidth: 340; Layout.preferredWidth: 340; Layout.maximumWidth: 340; Layout.minimumHeight: 400; Layout.preferredHeight: 400; Layout.maximumHeight: 400
        Okno { anchors.fill: parent; tytul: root.teraz.toLocaleDateString(root.pl, "dddd, d MMMM yyyy")
            PlasmaCalendar.EventPluginsManager { id: wtyczki; enabledPlugins: [] }
            PlasmaCalendar.MonthView { anchors.fill: parent; today: root.teraz; firstDayOfWeek: root.pl.firstDayOfWeek; eventPluginsManager: wtyczki; borderOpacity: 0.25 } }
    }
}
