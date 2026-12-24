import QtQuick
Okno {
    id: w
    property string nazwa
    property url obraz
    property bool wpiszNazwe: false
    property bool zajete: false
    property bool bezHasla: false
    property string komunikat
    property color kolor: "#ff8a6a"
    property alias haslo: pass.text
    property alias wpisana: ident.text
    property string przycisk: "Zaloguj"
    property string drugi: ""
    signal wejdz()
    signal drugiKlik()
    signal kanalObok(int o)
    function fokus() { (bezHasla ? guzik : wpiszNazwe && !ident.text ? ident : pass).forceActiveFocus() }
    function potrzasnij() { an.restart() }
    width: 440; height: 178; tytul: "Logowanie"
    transform: Translate { id: tr }
    SequentialAnimation { id: an; loops: 3
        NumberAnimation { target: tr; property: "x"; to: 8; duration: 45 } NumberAnimation { target: tr; property: "x"; to: -8; duration: 45 } NumberAnimation { target: tr; property: "x"; to: 0; duration: 45 } }
    component Wpis: Rectangle {
        id: wp
        property alias pole: ti
        property alias text: ti.text
        property string opis
        height: 28; color: "#e0000000"; border { color: ti.activeFocus ? "#ffd98a" : "#6a625c"; width: 1 }
        Napis { x: 8; anchors.verticalCenter: parent.verticalCenter; text: wp.opis; visible: !ti.text; color: "#8a7e70"; font.pixelSize: 13 }
        TextInput { id: ti; anchors { fill: parent; leftMargin: 8; rightMargin: 8 } verticalAlignment: TextInput.AlignVCenter; clip: true; color: "#fff6e6"; selectionColor: "#7a2c10"; font.pixelSize: 14 }
        function forceActiveFocus() { ti.forceActiveFocus() }
    }
    Item {
        id: av
        width: 98; height: 98
        Rectangle { anchors { fill: parent; margins: 3 } color: "#000" }
        Image { anchors { fill: parent; margins: 5 } source: w.obraz; fillMode: Image.PreserveAspectCrop; mipmap: true }
        BorderImage { anchors.fill: parent; source: "m2/portret-ramka.png"; border { left: 8; right: 8; top: 8; bottom: 8 } }
    }
    Napis { x: 112; y: 6; text: "ID"; color: "#ffd98a"; font.pixelSize: 13 }
    Napis { x: 112; y: 40; text: "Hasło"; color: "#ffd98a"; font.pixelSize: 13; visible: !w.bezHasla }
    Napis { x: 166; y: 5; width: parent.width - 166; visible: !w.wpiszNazwe; text: w.nazwa; font { pixelSize: 16; bold: true } }
    Wpis { id: ident; x: 160; y: 0; width: parent.width - 160; visible: w.wpiszNazwe; opis: "Nazwa konta"; pole.onAccepted: pass.forceActiveFocus() }
    Wpis {
        id: pass
        x: 160; y: 34; width: parent.width - 160; visible: !w.bezHasla; enabled: !w.zajete
        pole { echoMode: TextInput.Password; passwordCharacter: "*"; onAccepted: w.wejdz() }
        Keys.onUpPressed: w.kanalObok(-1); Keys.onDownPressed: w.kanalObok(1)
    }
    Row { x: 160; y: 70; spacing: 8
        Guzik { id: guzik; text: w.przycisk; enabled: !w.zajete; onClicked: w.wejdz() }
        Guzik { text: w.drugi; visible: w.drugi !== ""; onClicked: w.drugiKlik() } }
    Napis { y: 107; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: w.komunikat; color: w.kolor; font.pixelSize: 13 }
}
