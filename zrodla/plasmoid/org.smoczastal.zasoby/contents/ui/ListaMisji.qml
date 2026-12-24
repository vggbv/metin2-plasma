import QtQuick
Item {  // lista misji z polem dodawania; dane i zapis sa po stronie widzetu
    id: l
    property var misje: []
    signal dodaj(string t)
    signal przelacz(int i)
    signal usun(int i)
    Napis { visible: !l.misje.length; anchors { left: parent.left; right: parent.right; verticalCenter: lista.verticalCenter } text: "Brak misji.\nWpisz pierwszą na dole."; horizontalAlignment: Text.AlignHCenter; color: "#a89c8c" }
    ListView {
        id: lista
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: wpis.top; bottomMargin: 6 } clip: true; spacing: 3; model: l.misje; boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: w
            required property var modelData
            required property int index
            width: ListView.view.width; height: Math.max(34, op.implicitHeight + 10); color: mysz.containsMouse ? "#3a1a0c" : "#b0000000"; border { color: mysz.containsMouse ? "#9a7a5a" : "#3c3631"; width: 1 }
            MouseArea { id: mysz; anchors.fill: parent; hoverEnabled: true; onClicked: l.przelacz(w.index) }
            Image { id: zw; x: 4; anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; fillMode: Image.PreserveAspectFit; source: w.modelData.ok ? "m2/zwoj-ok.png" : "m2/zwoj.png" }
            Napis { id: op; anchors { left: zw.right; right: x.left; leftMargin: 6; rightMargin: 4; verticalCenter: parent.verticalCenter } text: w.modelData.t; wrapMode: Text.Wrap; elide: Text.ElideNone; font.strikeout: w.modelData.ok; color: w.modelData.ok ? "#8fbf6a" : "#f5e6d0" }
            Image { id: x; anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter } source: "m2/zamknij.png"; opacity: mysz.containsMouse || xm.containsMouse ? 1 : 0
                MouseArea { id: xm; anchors.fill: parent; hoverEnabled: true; onClicked: l.usun(w.index) } }
        }
    }
    Rectangle {
        id: wpis
        anchors { left: parent.left; right: ok.left; rightMargin: 4; bottom: parent.bottom } height: 22; color: "#c0000000"; radius: 4; border { color: pole.activeFocus ? "#ffd98a" : "#d8ccbc"; width: 1 }
        Napis { visible: !pole.text && !pole.activeFocus; anchors { left: parent.left; leftMargin: 7; verticalCenter: parent.verticalCenter } text: "Nowa misja…"; color: "#a89c8c" }
        TextInput { id: pole; anchors { fill: parent; leftMargin: 7; rightMargin: 6 } verticalAlignment: TextInput.AlignVCenter; color: "#fff6e6"; font.pixelSize: 12; clip: true; selectByMouse: true; onAccepted: { l.dodaj(text); text = "" } }
    }
    Image { id: ok; anchors { right: parent.right; verticalCenter: wpis.verticalCenter } source: "m2/enter.png"; MouseArea { anchors.fill: parent; onClicked: pole.accepted() } }
}
