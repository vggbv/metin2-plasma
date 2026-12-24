import QtQuick
Item {  // oryginalny pasek z gry: pusty pod spodem, pelny przyciety do wartosci
    id: m
    property string rodzaj: "hp"
    property real ile: 0
    property string opis
    readonly property real w: Math.max(0, Math.min(1, ile || 0))
    implicitWidth: 105; implicitHeight: rodzaj === "st" ? 8 : 14
    BorderImage { anchors.fill: parent; source: "m2/" + m.rodzaj + "0.png"; border { left: 6; right: 6 } smooth: false }
    Item {
        clip: true; height: parent.height; width: 5 + (parent.width - 10) * m.w
        Behavior on width { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
        BorderImage { width: m.width; height: m.height; source: "m2/" + m.rodzaj + ".png"; border { left: 6; right: 6 } smooth: false }
    }
    Napis { anchors.centerIn: parent; text: m.opis; font.pixelSize: 11; visible: m.opis !== "" }
}
