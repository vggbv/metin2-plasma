import QtQuick
// jedno okno jak "Wybór serwera" w kliencie: polprzezroczyste, z narozami, lista kont, kanaly i haslo na dole
Item {
    id: w
    property var konta: []    // [{ nazwa, stan }]
    property var kanaly: []
    property int konto: 0
    property int kanal: 0
    property string nazwa
    property url obraz
    property bool wpiszNazwe: false
    property bool zajete: false
    property bool bezHasla: false
    property string komunikat
    property color kolor: "#ff8a6a"
    property alias haslo: pass.text
    property alias wpisana: ident.text
    property string przycisk: "OK"
    property string drugi: ""
    signal wybranoKonto(int i)
    signal wybranoKanal(int i)
    signal wejdz()
    signal drugiKlik()
    signal kanalObok(int o)
    function fokus() { (bezHasla ? guzik : wpiszNazwe && !ident.text ? ident : pass).forceActiveFocus() }
    function potrzasnij() { an.restart() }
    width: 640; height: 372
    transform: Translate { id: tr }
    SequentialAnimation { id: an; loops: 3
        NumberAnimation { target: tr; property: "x"; to: 8; duration: 45 } NumberAnimation { target: tr; property: "x"; to: -8; duration: 45 } NumberAnimation { target: tr; property: "x"; to: 0; duration: 45 } }
    Rectangle { anchors { fill: parent; margins: 3 } color: "#b81a1712" }
    Rectangle { anchors { fill: parent; margins: 3 } color: "transparent"; border { color: "#14110d"; width: 1 } }
    Rectangle { anchors { fill: parent; margins: 4 } color: "transparent"; border { color: "#77716a"; width: 1 } }
    Repeater { model: 4; Image { required property int index; source: "m2/naroze.png"; smooth: false; width: 22; height: 22; mirror: index % 2; mirrorVertically: index > 1; x: index % 2 ? w.width - 22 : 0; y: index > 1 ? w.height - 22 : 0 } }
    component Linia: Item { property bool pion: false; width: pion ? 2 : 0; height: pion ? 0 : 2
        Rectangle { width: parent.pion ? 1 : parent.width; height: parent.pion ? parent.height : 1; color: "#8d867c" } Rectangle { x: parent.pion ? 1 : 0; y: parent.pion ? 0 : 1; width: parent.pion ? 1 : parent.width; height: parent.pion ? parent.height : 1; color: "#0e0c09" } }
    component Lista: ListView {
        id: l
        property int wybrany: 0
        property bool numery: false
        signal wybrano(int i)
        clip: true; boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: r
            required property var modelData
            required property int index
            width: ListView.view.width; height: 26; color: index === l.wybrany ? "#c0423f80" : m.containsMouse ? "#60423f80" : "transparent"
            Napis { id: nr; x: 8; width: l.numery ? 28 : 44; anchors.verticalCenter: parent.verticalCenter; text: l.numery ? ("0" + (r.index + 1)).slice(-2) + "." : "CH" + (r.index + 1); font.pixelSize: 14; color: "#e8e2d8" }
            Napis { anchors { left: nr.right; right: st.left; rightMargin: 6; verticalCenter: parent.verticalCenter } text: r.modelData.nazwa; font.pixelSize: 14; color: "#f3eee6" }
            Napis { id: st; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } text: r.modelData.stan || ""; color: "#8fe07a"; font.pixelSize: 11 }
            MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: l.wybrano(r.index) }
        }
    }
    Napis { anchors.horizontalCenter: parent.horizontalCenter; y: 20; text: "Wybór serwera"; font.pixelSize: 15 }
    Linia { x: 14; y: 52; width: parent.width - 28 }
    Lista { x: 16; y: 60; width: 372; height: 176; numery: true; model: w.konta; wybrany: w.konto; onWybrano: i => w.wybranoKonto(i) }
    Linia { pion: true; x: 396; y: 60; height: 176 }
    Lista { x: 406; y: 60; width: parent.width - 422; height: 176; model: w.kanaly; wybrany: w.kanal; onWybrano: i => w.wybranoKanal(i) }
    Linia { x: 14; y: 244; width: parent.width - 28 }
    component Wpis: Rectangle {
        id: wp
        property alias pole: ti
        property alias text: ti.text
        property string opis
        height: 30; color: "#c0000000"; border { color: ti.activeFocus ? "#c8b48c" : "#6a645c"; width: 1 }
        Napis { x: 9; anchors.verticalCenter: parent.verticalCenter; text: wp.opis; visible: !ti.text; color: "#8a8378"; font.pixelSize: 13 }
        TextInput { id: ti; anchors { fill: parent; leftMargin: 9; rightMargin: 9 } verticalAlignment: TextInput.AlignVCenter; clip: true; color: "#fff6e6"; selectionColor: "#423f80"; font.pixelSize: 15 }
        function forceActiveFocus() { ti.forceActiveFocus() }
    }
    Item {
        x: 16; y: 256; width: 84; height: 84
        Rectangle { anchors { fill: parent; margins: 3 } color: "#000" }
        Image { anchors { fill: parent; margins: 5 } source: w.obraz; fillMode: Image.PreserveAspectCrop; mipmap: true }
        BorderImage { anchors.fill: parent; source: "m2/portret-ramka.png"; border { left: 8; right: 8; top: 8; bottom: 8 } }
    }
    Napis { x: 114; y: 263; text: "ID"; font.pixelSize: 14 }
    Napis { x: 114; y: 307; text: "Hasło"; font.pixelSize: 14; visible: !w.bezHasla }
    Napis { x: 170; y: 261; width: 210; visible: !w.wpiszNazwe; text: w.nazwa; font { pixelSize: 16; bold: true } }
    Wpis { id: ident; x: 166; y: 256; width: 222; visible: w.wpiszNazwe; opis: "Nazwa konta"; pole.onAccepted: pass.forceActiveFocus() }
    Wpis { id: pass; x: 166; y: 300; width: 222; visible: !w.bezHasla; enabled: !w.zajete; pole { echoMode: TextInput.Password; passwordCharacter: "*"; onAccepted: w.wejdz() }
        Keys.onUpPressed: w.kanalObok(-1); Keys.onDownPressed: w.kanalObok(1) }
    Guzik { id: guzik; x: 452; y: 256; width: 152; text: w.przycisk; enabled: !w.zajete; onClicked: w.wejdz() }
    Guzik { x: 452; y: 300; width: 152; text: w.drugi; visible: w.drugi !== ""; onClicked: w.drugiKlik() }
    Napis { y: 342; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: w.komunikat; color: w.kolor; font.pixelSize: 13 }
}
