import QtQuick
Item {
    id: b
    property string text
    signal clicked()
    implicitWidth: Math.max(96, n.implicitWidth + 28); implicitHeight: 28; activeFocusOnTab: true; opacity: enabled ? 1 : 0.5
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()
    BorderImage { anchors.fill: parent; source: m.containsMouse || b.activeFocus ? "m2/przycisk-jasny.png" : "m2/przycisk.png"; border { left: 4; right: 4; top: 4; bottom: 4 } }
    Napis { id: n; anchors.centerIn: parent; anchors.verticalCenterOffset: m.pressed ? 1 : 0; text: b.text; font.pixelSize: 13 }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: b.clicked() }
}
