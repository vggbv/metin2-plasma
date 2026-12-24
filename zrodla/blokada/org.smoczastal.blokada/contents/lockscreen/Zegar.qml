import QtQuick
Column {
    spacing: 0
    Text { id: g; anchors.horizontalCenter: parent.horizontalCenter; color: "#f5e6d0"; style: Text.Outline; styleColor: "#000000"; font { bold: true; pixelSize: 64 } }
    Text { id: d; anchors.horizontalCenter: parent.horizontalCenter; color: "#f5e6d0"; style: Text.Outline; styleColor: "#000000"; font.pixelSize: 18 }
    Timer { interval: 1000; repeat: true; running: true; triggeredOnStart: true; onTriggered: { const n = new Date(), l = Qt.locale("pl_PL"); g.text = n.toLocaleTimeString(l, "HH:mm"); d.text = n.toLocaleDateString(l, "dddd, d MMMM yyyy") } }
}
