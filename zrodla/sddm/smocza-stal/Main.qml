import QtQuick

Rectangle {
    id: root
    width: 1920; height: 1080; color: "#0b0806"
    readonly property bool primary: typeof primaryScreen === "undefined" ? true : primaryScreen
    property var konta: []
    property var kanaly: []
    property int konto: 0
    readonly property bool inne: konto >= konta.length - 1
    readonly property string login: inne ? okno.wpisana : konta[konto].nazwa

    // konta z systemu + "Inne konto", kanaly = rodzaje sesji
    Instantiator { id: lu; model: userModel; delegate: QtObject { required property string name; required property string realName }
        onObjectAdded: Qt.callLater(root.zbierz) }
    Instantiator { id: ls; model: sessionModel; delegate: QtObject { required property string name } onObjectAdded: Qt.callLater(root.zbierz) }
    function zbierz() {
        const k = [], s = []; let w = 0
        for (let i = 0; i < lu.count; i++) { const u = lu.objectAt(i); if (!u) continue; if (u.name === userModel.lastUser) w = k.length; k.push({ nazwa: u.name, stan: "NORM" }) }
        k.push({ nazwa: "Inne konto...", stan: "" })
        for (let i = 0; i < ls.count; i++) { const c = ls.objectAt(i); if (c) s.push({ nazwa: c.name.replace(" (Wayland)", ""), stan: "NORM" }) }
        konta = k; kanaly = s; konto = w; wybor.kanal = Math.max(0, Math.min(s.length - 1, sessionModel.lastIndex)); if (primary) okno.fokus()
    }
    function wejdz() {
        if (okno.zajete || !login) return
        okno.zajete = true; okno.kolor = "#ffd98a"; okno.komunikat = "Łączenie z serwerem..."
        sddm.login(login, okno.haslo, wybor.kanal)
    }
    Connections {
        target: sddm
        function onLoginFailed() { okno.zajete = false; okno.kolor = "#ff8a6a"; okno.komunikat = "Błędne ID lub hasło."; okno.haslo = ""; okno.fokus(); okno.potrzasnij() }
        function onLoginSucceeded() { okno.komunikat = "Wczytywanie postaci..."; fade.start() }
    }
    Image { anchors.fill: parent; source: config.background || "background.png"; fillMode: Image.PreserveAspectCrop; sourceSize.height: root.height; asynchronous: true }
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.height * 0.6; gradient: Gradient { GradientStop { position: 0; color: "#00000000" } GradientStop { position: 1; color: "#d0000000" } } }
    Zegar { visible: root.primary; anchors { top: parent.top; topMargin: 44; horizontalCenter: parent.horizontalCenter } }
    Column {
        visible: root.primary; spacing: 8
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: Math.round(root.height * 0.09) }
        WyborSerwera { id: wybor; konta: root.konta; kanaly: root.kanaly; konto: root.konto
            onWybranoKonto: i => { root.konto = i; okno.haslo = ""; okno.komunikat = ""; okno.fokus() }
            onWybranoKanal: i => { kanal = i; okno.fokus() } }
        OknoLogowania {
            id: okno
            nazwa: root.login; wpiszNazwe: root.inne && root.konta.length > 0
            obraz: root.inne || !root.konta.length ? "file:///usr/share/sddm/faces/.face.icon" : "file:///var/lib/AccountsService/icons/" + encodeURIComponent(root.login)
            onWejdz: root.wejdz()
            onKanalObok: o => { if (root.kanaly.length) wybor.kanal = (wybor.kanal + o + root.kanaly.length) % root.kanaly.length }
        }
    }
    Napis { visible: root.primary && keyboard.capsLock; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 40 } text: "Caps Lock jest włączony"; color: "#ffb84a"; font.pixelSize: 14 }
    Row {
        visible: root.primary; spacing: 8; anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
        Guzik { text: "Uśpij"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
        Guzik { text: "Uruchom ponownie"; visible: sddm.canReboot; onClicked: sddm.reboot() }
        Guzik { text: "Wyłącz"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }
    Guzik {
        visible: root.primary && keyboard.layouts.length > 0; anchors { left: parent.left; bottom: parent.bottom; margins: 24 }
        text: keyboard.layouts.length > 0 ? "Klawiatura: " + keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() : ""
        onClicked: { keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length; okno.fokus() }
    }
    Rectangle { anchors.fill: parent; color: "#000"; opacity: 0; NumberAnimation on opacity { id: fade; running: false; to: 1; duration: 350 } }
}
