import QtQuick
Rectangle { property alias text: n.text; property alias kolor: n.color
    color: "#000000"; border { color: "#6a625c"; width: 1 } implicitHeight: 20
    Napis { id: n; anchors { fill: parent; leftMargin: 5; rightMargin: 5 } horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; style: Text.Normal; elide: Text.ElideNone; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 8 } }
