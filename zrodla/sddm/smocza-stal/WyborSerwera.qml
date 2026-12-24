import QtQuick
// tablica jak przy wyborze serwera i kanalu w 2010: po lewej konta, po prawej kanaly
Okno {
    id: w
    property var konta: []    // [{ nazwa, opis }]
    property var kanaly: []   // [{ nazwa, stan }]
    property int konto: 0
    property int kanal: 0
    signal wybranoKonto(int i)
    signal wybranoKanal(int i)
    width: 440; height: 226; tytul: "Wybór serwera"
    component Lista: Rectangle {
        id: l
        property var model: []
        property int wybrany: 0
        property bool flagi: false
        signal wybrano(int i)
        color: "#d0000000"; border { color: "#6a625c"; width: 1 }
        ListView {
            anchors { fill: parent; margins: 3 } clip: true; model: l.model; boundsBehavior: Flickable.StopAtBounds; currentIndex: l.wybrany
            delegate: Rectangle {
                id: r
                required property var modelData
                required property int index
                width: ListView.view.width; height: 28; color: index === l.wybrany ? "#7a2c10" : m.containsMouse ? "#3a1a0c" : "transparent"; border { color: index === l.wybrany ? "#d8a878" : "transparent"; width: 1 }
                Image { id: f; visible: l.flagi; x: 6; anchors.verticalCenter: parent.verticalCenter; width: l.flagi ? 26 : 0; height: 16; source: l.flagi ? "m2/flaga" + (r.index % 3 + 1) + ".png" : "" }
                Napis { id: k; visible: !l.flagi; x: 8; anchors.verticalCenter: parent.verticalCenter; text: "CH" + (r.index + 1); color: "#ffd98a"; font { pixelSize: 13; bold: true } }
                Napis { anchors { left: parent.left; leftMargin: l.flagi ? 40 : 42; right: st.left; rightMargin: 6; verticalCenter: parent.verticalCenter } text: r.modelData.nazwa; font.pixelSize: 13 }
                Napis { id: st; anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter } text: r.modelData.stan || ""; color: "#7fdc6a"; font.pixelSize: 11 }
                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: l.wybrano(r.index) }
            }
        }
    }
    Napis { x: 2; text: "Konto"; color: "#ffd98a"; font.pixelSize: 13 }
    Napis { x: lk.x + 2; text: "Kanał"; color: "#ffd98a"; font.pixelSize: 13 }
    Lista { y: 22; width: 190; height: parent.height - 22; flagi: true; model: w.konta; wybrany: w.konto; onWybrano: i => w.wybranoKonto(i) }
    Lista { id: lk; x: 198; y: 22; width: parent.width - 198; height: parent.height - 22; model: w.kanaly; wybrany: w.kanal; onWybrano: i => w.wybranoKanal(i) }
}
