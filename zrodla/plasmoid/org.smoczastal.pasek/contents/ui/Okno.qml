import QtQuick
Item {
    id: o
    property string tytul
    property bool ramka: true
    property int lewy: 8
    default property alias tresc: c.data
    BorderImage { visible: o.ramka; anchors.fill: parent; source: "m2/ramka.png"; border { left: 32; right: 32; top: 32; bottom: 32 } horizontalTileMode: BorderImage.Round; verticalTileMode: BorderImage.Round }
    BorderImage {
        id: t
        x: o.lewy; y: 8; width: parent.width - x - 8; height: 23; source: "m2/tytul.png"
        border { left: 32; right: 32; top: 0; bottom: 0 } horizontalTileMode: BorderImage.Round
        Napis { anchors.centerIn: parent; text: o.tytul; font.pixelSize: 13 }
    }
    Item { id: c; anchors { fill: parent; topMargin: 37; leftMargin: 12; rightMargin: 12; bottomMargin: 12 } }
}
