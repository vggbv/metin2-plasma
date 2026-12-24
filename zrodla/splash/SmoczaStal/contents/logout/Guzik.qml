import QtQuick
Item {
    id: b
    property string text
    signal clicked()
    implicitWidth: Math.max(104, n.implicitWidth + 32); implicitHeight: 30; activeFocusOnTab: true; opacity: enabled ? 1 : 0.55
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()
    Rectangle { anchors.fill: parent; radius: 4; color: "#0c0b09" }
    Rectangle { anchors { fill: parent; margins: 1 } radius: 3; color: m.containsMouse || b.activeFocus ? "#b0a898" : "#7d776e" }
    Rectangle { anchors { fill: parent; leftMargin: 2; topMargin: 2; rightMargin: 1; bottomMargin: 1 } radius: 3; gradient: Gradient { GradientStop { position: 0; color: m.pressed ? "#1c1b18" : "#3a3833" } GradientStop { position: 1; color: "#23221f" } } }
    Napis { id: n; anchors.centerIn: parent; anchors.verticalCenterOffset: m.pressed ? 1 : 0; text: b.text; font.pixelSize: 14; color: "#e6e1d8" }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: b.clicked() }
}
