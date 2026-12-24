/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>
    SPDX-FileCopyrightText: 2026 Smocza Stal

    SPDX-License-Identifier: GPL-3.0-or-later
    Na podstawie LockScreen.qml i LockScreenUi.qml z KDE Plasma (GPL-2.0-or-later)
*/
// Ekran blokady: logika odblokowania taka sama jak w oryginalnym LockScreenUi.qml Plazmy 6.6 (authenticator)
import QtQuick

Item {
    id: root
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()
    property bool viewVisible: false
    property bool suspendToRamSupported: false
    property bool suspendToDiskSupported: false
    signal suspendToDisk()
    signal suspendToRam()
    implicitWidth: 800; implicitHeight: 600

    property bool widac: true
    readonly property string uzytkownik: kscreenlocker_userName
    onClearPassword: { okno.haslo = ""; okno.fokus() }
    onWidacChanged: { if (widac) licznik.restart(); zacznij() }
    // nigdy w trakcie kary za bledne haslo: ponowny start z onFailed zapetla sie
    function zacznij() { if (!okno.zajete) authenticator.startAuthenticating() }
    function obudz() { widac = true; licznik.restart(); zacznij() }
    function napisz(t) { if (t) { okno.kolor = "#ffd98a"; okno.komunikat = t } }
    function przelaczKonto() { if (sesje.item) sesje.item.switchUser() }

    Connections {
        target: authenticator
        function onFailed(kind) {
            if (kind != 0) return
            okno.kolor = "#ff8a6a"; okno.komunikat = "Błędne hasło."; okno.zajete = true; okno.potrzasnij(); kara.restart(); root.obudz()
        }
        function onSucceeded() { if (authenticator.hadPrompt) Qt.quit(); else { okno.bezHasla = true; root.obudz(); okno.fokus() } }
        function onInfoMessageChanged() { root.napisz(authenticator.infoMessage) }
        function onErrorMessageChanged() { root.napisz(authenticator.errorMessage) }
        function onPromptForSecretChanged(msg) { okno.fokus() }
    }
    Timer { id: kara; interval: 3000; onTriggered: { okno.zajete = false; okno.komunikat = ""; root.clearPassword(); authenticator.startAuthenticating() } }
    Timer { id: licznik; interval: 15000; running: true; onTriggered: if (okno.haslo === "" && !okno.zajete) root.widac = false }
    // dodatki w osobnych plikach: gdyby po aktualizacji ktorys przestal dzialac, haslo dziala dalej
    Loader { id: sesje; source: "Sesje.qml" }
    Loader { id: caps; source: "Caps.qml" }
    Connections { target: sesje.item; ignoreUnknownSignals: true; function onAboutToSuspend() { root.clearPassword() } }

    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: root.widac ? Qt.ArrowCursor : Qt.BlankCursor; property bool ruch: false
        onPositionChanged: { if (ruch) root.obudz(); ruch = true } onPressed: { root.obudz(); okno.fokus() } }
    Rectangle { anchors.fill: parent; opacity: root.widac ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 400 } }
        gradient: Gradient { GradientStop { position: 0; color: "#30000000" } GradientStop { position: 0.45; color: "#30000000" } GradientStop { position: 1; color: "#d0000000" } } }
    Zegar { anchors { top: parent.top; topMargin: Math.round(root.height * 0.13); horizontalCenter: parent.horizontalCenter } }
    Pas { opacity: srodek.opacity; anchors { left: parent.left; right: parent.right; top: parent.top } }
    Pas { id: dol; dol: true; opacity: srodek.opacity; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } }
    FocusScope {
        id: srodek
        focus: true; width: okno.width; height: okno.height; opacity: root.widac ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 400 } }
        anchors { horizontalCenter: parent.horizontalCenter; bottom: dol.top; bottomMargin: Math.round(root.height * 0.045) }
        OknoSerwera {
            id: okno
            readonly property bool wiele: !!sesje.item && sesje.item.canSwitchUser
            konta: wiele ? [{ nazwa: root.uzytkownik, stan: "W GRZE" }, { nazwa: "Inne konto...", stan: "" }] : [{ nazwa: root.uzytkownik, stan: "W GRZE" }]
            kanaly: wiele ? [{ nazwa: "Wróć do gry", stan: "" }, { nazwa: "Nowa sesja", stan: "" }] : [{ nazwa: "Wróć do gry", stan: "" }]
            onWybranoKonto: i => { if (i === 1) root.przelaczKonto(); fokus() }
            onWybranoKanal: i => { if (i === 1) root.przelaczKonto(); fokus() }
            nazwa: root.uzytkownik; przycisk: bezHasla ? "Wejdź do gry" : "OK"; drugi: root.suspendToRamSupported ? "Uśpij" : ""
            obraz: kscreenlocker_userImage !== "" ? "file://" + kscreenlocker_userImage.split("/").map(encodeURIComponent).join("/") : ""
            onWejdz: { if (bezHasla) { Qt.quit(); return } if (!root.widac) { root.obudz(); return } authenticator.respond(haslo) }
            onDrugiKlik: root.suspendToRam()
            onHasloChanged: { if (PasswordSync.password !== haslo) PasswordSync.password = haslo; if (haslo !== "") root.obudz() }
            Connections { target: PasswordSync; function onPasswordChanged() { if (okno.haslo !== PasswordSync.password) okno.haslo = PasswordSync.password } }
        }
        Napis { visible: !!caps.item && caps.item.wlaczony; anchors { horizontalCenter: parent.horizontalCenter; top: parent.bottom; topMargin: 10 } text: "Caps Lock jest włączony"; color: "#ffb84a"; font.pixelSize: 14 }
    }
    Component.onCompleted: { zacznij(); okno.fokus() }
}
