import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    property var misje: { try { return JSON.parse(Plasmoid.configuration.misje) } catch (e) { return [] } }
    readonly property int gotowe: misje.filter(m => m.ok).length
    function zapisz(l) { Plasmoid.configuration.misje = JSON.stringify(l) }
    function dodaj(t) { t = t.trim(); if (t) zapisz(misje.concat([{ t: t, ok: false }])) }
    function przelacz(i) { zapisz(misje.map((m, j) => j === i ? { t: m.t, ok: !m.ok } : m)) }
    function usun(i) { zapisz(misje.filter((m, j) => j !== i)) }
    fullRepresentation: Item {
        implicitWidth: 240; implicitHeight: 288
        Layout.minimumWidth: 200; Layout.minimumHeight: 160; Layout.preferredWidth: 240; Layout.preferredHeight: 288
        Okno {
            anchors.fill: parent; tytul: root.misje.length ? "Misje  " + root.gotowe + "/" + root.misje.length : "Misje"
            Napis { visible: !root.misje.length; anchors { left: parent.left; right: parent.right; verticalCenter: lista.verticalCenter } text: "Brak misji.\nWpisz pierwszą na dole."; horizontalAlignment: Text.AlignHCenter; color: "#a89c8c" }
            ListView {
                id: lista
                anchors { left: parent.left; right: parent.right; top: parent.top; bottom: wpis.top; bottomMargin: 6 } clip: true; spacing: 3; model: root.misje; boundsBehavior: Flickable.StopAtBounds
                delegate: Rectangle {
                    id: w
                    required property var modelData
                    required property int index
                    width: ListView.view.width; height: Math.max(34, op.implicitHeight + 10); color: mysz.containsMouse ? "#3a1a0c" : "#b0000000"; border { color: mysz.containsMouse ? "#9a7a5a" : "#3c3631"; width: 1 }
                    MouseArea { id: mysz; anchors.fill: parent; hoverEnabled: true; onClicked: root.przelacz(w.index) }
                    Image { id: zw; x: 4; anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; fillMode: Image.PreserveAspectFit; source: w.modelData.ok ? "m2/zwoj-ok.png" : "m2/zwoj.png" }
                    Napis { id: op; anchors { left: zw.right; right: x.left; leftMargin: 6; rightMargin: 4; verticalCenter: parent.verticalCenter } text: w.modelData.t; wrapMode: Text.Wrap; elide: Text.ElideNone; font.strikeout: w.modelData.ok; color: w.modelData.ok ? "#8fbf6a" : "#f5e6d0" }
                    Image { id: x; anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter } source: "m2/zamknij.png"; opacity: mysz.containsMouse || xm.containsMouse ? 1 : 0
                        MouseArea { id: xm; anchors.fill: parent; hoverEnabled: true; onClicked: root.usun(w.index) } }
                }
            }
            Rectangle {
                id: wpis
                anchors { left: parent.left; right: ok.left; rightMargin: 4; bottom: parent.bottom } height: 22; color: "#c0000000"; radius: 4; border { color: pole.activeFocus ? "#ffd98a" : "#d8ccbc"; width: 1 }
                Napis { visible: !pole.text && !pole.activeFocus; anchors { left: parent.left; leftMargin: 7; verticalCenter: parent.verticalCenter } text: "Nowa misja…"; color: "#a89c8c" }
                TextInput { id: pole; anchors { fill: parent; leftMargin: 7; rightMargin: 6 } verticalAlignment: TextInput.AlignVCenter; color: "#fff6e6"; font.pixelSize: 12; clip: true; selectByMouse: true; onAccepted: { root.dodaj(text); text = "" } }
            }
            Image { id: ok; anchors { right: parent.right; verticalCenter: wpis.verticalCenter } source: "m2/enter.png"; MouseArea { anchors.fill: parent; onClicked: pole.accepted() } }
        }
    }
}
