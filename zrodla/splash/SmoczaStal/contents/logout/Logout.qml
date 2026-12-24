/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>
    SPDX-FileCopyrightText: 2026 Smocza Stal

    SPDX-License-Identifier: GPL-3.0-or-later
    Logika i sygnaly na podstawie Logout.qml z KDE Plasma (GPL-2.0-or-later); wyglad jak menu pod Esc w grze
*/
import QtQuick
import QtQuick.Controls as QQC2
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.private.sessions

Item {
    id: root
    height: screenGeometry.height; width: screenGeometry.width
    signal logoutRequested()
    signal haltRequested()
    signal haltUpdateRequested()
    signal suspendRequested(int spdMethod)
    signal rebootRequested()
    signal rebootRequested2(int opt)
    signal rebootUpdateRequested()
    signal cancelRequested()
    signal lockScreenRequested()
    signal cancelSoftwareUpdateRequested()

    readonly property bool wszystko: sdtype === ShutdownType.ShutdownTypeDefault
    readonly property bool restart: sdtype === ShutdownType.ShutdownTypeReboot
    readonly property bool wyjscie: sdtype === ShutdownType.ShutdownTypeHalt
    readonly property bool samoWylogowanie: sdtype === ShutdownType.ShutdownTypeNone
    property int zostalo: 30
    function wykonaj() { if (restart) softwareUpdatePending ? rebootUpdateRequested() : rebootRequested(); else if (wyjscie) softwareUpdatePending ? haltUpdateRequested() : haltRequested(); else logoutRequested() }
    onZostaloChanged: if (zostalo <= 0) wykonaj()
    Timer { id: odliczanie; interval: 1000; repeat: true; running: !root.wszystko; onTriggered: root.zostalo-- }

    KCoreAddons.KUser { id: ja }
    SessionsModel { id: inni; includeUnusedSessions: false; includeOwnSession: false }
    SessionManagement { id: sesje }
    QQC2.Action { shortcut: "Escape"; onTriggered: root.cancelRequested() }

    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.62 }
    MouseArea { anchors.fill: parent; onClicked: root.cancelRequested() }

    component P: Guzik { width: 236; height: 36; Keys.onUpPressed: przyciski.obok(this, -1); Keys.onDownPressed: przyciski.obok(this, 1) }
    Okno {
        id: okno
        anchors.centerIn: parent; width: 280; height: 37 + 12 + kol.height + 8
        tytul: root.wszystko ? "Opcje systemowe" : root.restart ? "Uruchom ponownie" : root.wyjscie ? "Wyjdź z gry" : "Wyloguj"
        MouseArea { anchors.fill: parent }
        Column {
            id: kol
            width: parent.width; spacing: 10
            Row { spacing: 10; x: 10
                Item { width: 58; height: 58
                    Rectangle { anchors { fill: parent; margins: 3 } color: "#000" }
                    Image { anchors { fill: parent; margins: 4 } source: ja.faceIconUrl; fillMode: Image.PreserveAspectCrop; mipmap: true }
                    BorderImage { anchors.fill: parent; source: "m2/portret-ramka.png"; border { left: 8; right: 8; top: 8; bottom: 8 } } }
                Column { anchors.verticalCenter: parent.verticalCenter; spacing: 3
                    Napis { text: ja.fullName || ja.loginName; font { pixelSize: 16; weight: Font.DemiBold } color: "#ffd98a" }
                    Napis { visible: odliczanie.running; text: "Za " + root.zostalo + " s"; font.pixelSize: 13 }
                    Poziom { visible: !odliczanie.running; przed: "Poziom "; font.pixelSize: 13 } } }
            Napis { visible: text !== ""; width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; elide: Text.ElideNone; font.pixelSize: 12; color: "#ffb84a"
                text: inni.count > 0 && !root.samoWylogowanie ? "Zalogowani są też inni gracze. Mogą stracić niezapisaną pracę." : rebootToFirmwareSetup ? "Po restarcie otworzą się ustawienia BIOS/UEFI." : rebootToBootLoaderMenu ? "Po restarcie pokaże się menu rozruchu." : rebootToBootLoaderEntry != "" ? "Po restarcie wystartuje: " + rebootToBootLoaderEntry : "" }
            Column {
                id: przyciski
                spacing: 6; x: 10
                function obok(b, o) { const l = Array.from(children).filter(c => c.visible && c.clicked), i = l.indexOf(b); if (i >= 0) l[(i + o + l.length) % l.length].forceActiveFocus() }
                P { visible: root.wszystko && sesje.canSwitchUser; text: "Zmień postać"; onClicked: { sesje.switchUser(); root.cancelRequested() } }
                P { id: bWyloguj; visible: canLogout && (root.samoWylogowanie || root.wszystko); text: "Wyloguj"; onClicked: root.logoutRequested() }
                P { visible: root.wszystko && spdMethods.SuspendState; text: "Uśpij"; onClicked: root.suspendRequested(2) }
                P { visible: root.wszystko && spdMethods.HibernateState; text: "Hibernuj"; onClicked: root.suspendRequested(4) }
                P { id: bRestart; visible: maysd && (root.restart || root.wszystko); text: softwareUpdatePending ? "Aktualizuj i uruchom ponownie" : "Uruchom ponownie"; onClicked: softwareUpdatePending ? root.rebootUpdateRequested() : root.rebootRequested() }
                P { visible: maysd && softwareUpdatePending && (root.restart || root.wszystko); text: "Uruchom ponownie bez aktualizacji"; onClicked: root.rebootRequested() }
                P { id: bWyjdz; visible: maysd && (root.wyjscie || root.wszystko); text: softwareUpdatePending ? "Aktualizuj i wyjdź z gry" : "Wyjdź z gry"; onClicked: softwareUpdatePending ? root.haltUpdateRequested() : root.haltRequested() }
                P { visible: maysd && softwareUpdatePending && (root.wyjscie || root.wszystko); text: "Wyjdź bez aktualizacji"; onClicked: root.haltRequested() }
                P { id: bAnuluj; text: "Anuluj"; onClicked: root.cancelRequested() }
            }
        }
    }
    // w pelnym menu zaznaczone jest Anuluj, zeby przypadkowy Enter niczego nie wylaczyl
    Component.onCompleted: (root.wszystko ? bAnuluj : root.restart && bRestart.visible ? bRestart : root.wyjscie && bWyjdz.visible ? bWyjdz : bWyloguj.visible ? bWyloguj : bAnuluj).forceActiveFocus()
}
