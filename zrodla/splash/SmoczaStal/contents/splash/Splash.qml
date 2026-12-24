import QtQuick

Rectangle {
    id: root
    color: "#000000"
    property int stage: 0
    readonly property real k: height / 1080
    readonly property var porady: [
        "Klawisz Windows otwiera ekwipunek i umiejętności.",
        "Kliknij czat na środku paska, żeby rozwinąć terminal.",
        "Prawy przycisk myszy w ekwipunku zakłada program na postać.",
        "Meta+L blokuje ekran i wraca do wyboru kanału.",
        "Nowe misje wpiszesz w oknie Misje na pulpicie."]
    Image { anchors.fill: parent; source: "img/background.png"; fillMode: Image.PreserveAspectCrop; opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 350 } } }
    component Napis: Text { color: "#f5e6d0"; style: Text.Outline; styleColor: "#000000" }
    // nazwa mapy jak po teleportacji
    Row {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 62 * root.k } spacing: 26 * root.k
        Image { source: "img/flaga.png"; width: 150 * root.k; height: 75 * root.k; mipmap: true; anchors.verticalCenter: parent.verticalCenter }
        Column { anchors.verticalCenter: parent.verticalCenter
            Napis { text: "Yongan"; color: "#ffd98a"; font { pixelSize: 44 * root.k; bold: true } }
            Napis { text: "M1 · Królestwo Shinsoo"; font.pixelSize: 20 * root.k } }
        Image { source: "img/flaga.png"; width: 150 * root.k; height: 75 * root.k; mipmap: true; anchors.verticalCenter: parent.verticalCenter }
    }
    Column {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 64 * root.k } spacing: 14 * root.k
        Napis { anchors.horizontalCenter: parent.horizontalCenter; text: "Wczytywanie mapy..."; font { pixelSize: 21 * root.k; bold: true } }
        Item {
            id: pasek
            width: 420; height: 14; scale: 2 * root.k; anchors.horizontalCenter: parent.horizontalCenter
            readonly property real ile: Math.min(1, root.stage / 6)
            BorderImage { anchors.fill: parent; source: "img/hp0.png"; border { left: 6; right: 6 } horizontalTileMode: BorderImage.Repeat; smooth: false }
            Item { clip: true; height: parent.height; width: pasek.ile > 0 ? 5 + 410 * pasek.ile : 0; Behavior on width { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
                BorderImage { width: 420; height: 14; source: "img/hp.png"; border { left: 6; right: 6 } horizontalTileMode: BorderImage.Repeat; smooth: false } }
        }
        Item { width: 1; height: 1 }
        Napis { anchors.horizontalCenter: parent.horizontalCenter; text: root.porady[Math.floor(Math.random() * root.porady.length)]; font.pixelSize: 16 * root.k; color: "#d8ccbc" }
    }
}
