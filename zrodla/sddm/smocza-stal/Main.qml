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
        konta = k; kanaly = s; konto = w; okno.kanal = Math.max(0, Math.min(s.length - 1, sessionModel.lastIndex)); if (primary) okno.fokus()
    }
    function wejdz() {
        if (okno.zajete || !login) return
        okno.zajete = true; okno.kolor = "#ffd98a"; okno.komunikat = "Łączenie z serwerem..."
        sddm.login(login, okno.haslo, okno.kanal)
    }
    Connections {
        target: sddm
        function onLoginFailed() { okno.zajete = false; okno.kolor = "#ff8a6a"; okno.komunikat = "Błędne ID lub hasło."; okno.haslo = ""; okno.fokus(); okno.potrzasnij() }
        function onLoginSucceeded() { okno.komunikat = "Wczytywanie postaci..."; fade.start() }
    }
    Image { anchors.fill: parent; source: config.background || "background.png"; fillMode: Image.PreserveAspectCrop; sourceSize.height: root.height; asynchronous: true }
    Pas { anchors { left: parent.left; right: parent.right; top: parent.top } }
    Pas { id: dol; dol: true; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } }
    Zegar { visible: root.primary; anchors { top: parent.top; topMargin: Math.round(root.height * 0.13); horizontalCenter: parent.horizontalCenter } }
    OknoSerwera {
        id: okno
        visible: root.primary; anchors { horizontalCenter: parent.horizontalCenter; bottom: dol.top; bottomMargin: Math.round(root.height * 0.045) }
        konta: root.konta; kanaly: root.kanaly; konto: root.konto
        onWybranoKonto: i => { root.konto = i; haslo = ""; komunikat = ""; fokus() }
        onWybranoKanal: i => { kanal = i; fokus() }
        nazwa: root.login; wpiszNazwe: root.inne && root.konta.length > 0
        obraz: root.inne || !root.konta.length ? "file:///usr/share/sddm/faces/.face.icon" : "file:///var/lib/AccountsService/icons/" + encodeURIComponent(root.login)
        onWejdz: root.wejdz()
        drugi: sddm.canPowerOff ? "Wyłącz" : ""; onDrugiKlik: sddm.powerOff()
        onKanalObok: o => { if (root.kanaly.length) kanal = (kanal + o + root.kanaly.length) % root.kanaly.length }
    }
    Napis { visible: root.primary && keyboard.capsLock; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 18 } text: "Caps Lock jest włączony"; color: "#ffb84a"; font.pixelSize: 14 }
    Row {
        visible: root.primary; spacing: 8; anchors { right: parent.right; bottom: parent.bottom; rightMargin: 24; bottomMargin: 13 }
        Guzik { text: "Uśpij"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
        Guzik { text: "Uruchom ponownie"; visible: sddm.canReboot; onClicked: sddm.reboot() }
    }
    Guzik {
        visible: root.primary && keyboard.layouts.length > 0; anchors { left: parent.left; bottom: parent.bottom; leftMargin: 24; bottomMargin: 13 }
        text: keyboard.layouts.length > 0 ? "Klawiatura: " + keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() : ""
        onClicked: { keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length; okno.fokus() }
    }
    Rectangle { anchors.fill: parent; color: "#000"; opacity: 0; NumberAnimation on opacity { id: fade; running: false; to: 1; duration: 350 } }
}
