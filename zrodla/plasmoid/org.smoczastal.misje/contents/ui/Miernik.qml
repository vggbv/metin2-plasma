import QtQuick
Item {  // oryginalny pasek z gry: pusty pod spodem, pelny przyciety do wartosci
    id: m
    property string rodzaj: "hp"
    property real ile: 0
    property string opis
    property bool alarm: false
    readonly property real w: Math.max(0, Math.min(1, ile || 0))
    implicitWidth: 105; implicitHeight: rodzaj === "st" ? 8 : 14
    BorderImage { anchors.fill: parent; source: "m2/" + m.rodzaj + "0.png"; border { left: 6; right: 6 } smooth: false }
    Item {
        clip: true; height: parent.height; width: 5 + (parent.width - 10) * m.w
        Behavior on width { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
        BorderImage { width: m.width; height: m.height; source: "m2/" + m.rodzaj + ".png"; border { left: 6; right: 6 } smooth: false }
    }
    Rectangle {  // alarm: caly pasek pulsuje na czerwono
        anchors.fill: parent; color: "#ff2a14"; border { color: "#ffd0a0"; width: 1 } opacity: 0; visible: m.alarm
        SequentialAnimation on opacity { running: m.alarm; loops: Animation.Infinite; NumberAnimation { to: 0.8; duration: 450; easing.type: Easing.InOutQuad } NumberAnimation { to: 0.05; duration: 650; easing.type: Easing.InOutQuad } PauseAnimation { duration: 500 } }
    }
    Napis { anchors.centerIn: parent; text: m.opis; font.pixelSize: 11; visible: m.opis !== "" }
}
