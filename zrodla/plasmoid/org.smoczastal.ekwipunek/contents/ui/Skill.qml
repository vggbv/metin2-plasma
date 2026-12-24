import QtQuick
Rectangle {
    id: sk
    property var d
    property string stan: d.i.endsWith("-P") ? "P" : "M"
    property bool swieci: true
    property string plik: d.i + ".png"
    signal klik()
    width: 232; height: 47; color: km.containsMouse ? "#5a2410" : "#e6100e0c"; border { color: km.containsMouse ? "#e0b878" : "#4a423a"; width: 1 }
    Image { id: im; x: 5; anchors.verticalCenter: parent.verticalCenter; width: 37; height: 37; sourceSize { width: 74; height: 74 } fillMode: Image.PreserveAspectFit; opacity: sk.swieci ? 1 : 0.4; source: "m2/skille/" + sk.plik }
    Column { anchors { left: im.right; leftMargin: 10; right: st.left; rightMargin: 4; verticalCenter: parent.verticalCenter } spacing: 1
        Napis { width: parent.width; text: sk.d.o; style: Text.Normal; color: "#ffffff"; font { pixelSize: 15; weight: Font.DemiBold } }
        Napis { width: parent.width; text: sk.d.n; style: Text.Normal; color: "#e8c890"; font.pixelSize: 12 } }
    Napis { id: st; anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } text: sk.stan; style: Text.Normal; color: sk.swieci ? "#ffd98a" : "#8a8178"; font { pixelSize: sk.stan.length > 1 ? 11 : 14; bold: true } }
    MouseArea { id: km; anchors.fill: parent; hoverEnabled: true; onClicked: sk.klik() }
}
