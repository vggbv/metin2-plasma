import QtQuick
Item {
    width: k.width + 44; height: k.height + 14
    Rectangle { anchors.fill: parent; radius: 6; color: "#8c14110d" }
    Column {
        id: k
        anchors.centerIn: parent
        Text { id: g; anchors.horizontalCenter: parent.horizontalCenter; color: "#f5e6d0"; style: Text.Outline; styleColor: "#000000"; font { bold: true; pixelSize: 60 } }
        Text { id: d; anchors.horizontalCenter: parent.horizontalCenter; color: "#f5e6d0"; font.pixelSize: 18 }
    }
    Timer { interval: 1000; repeat: true; running: true; triggeredOnStart: true; onTriggered: { const n = new Date(), l = Qt.locale("pl_PL"); g.text = n.toLocaleTimeString(l, "HH:mm"); d.text = n.toLocaleDateString(l, "dddd, d MMMM yyyy") } }
}
