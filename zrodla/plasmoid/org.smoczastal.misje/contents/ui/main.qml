import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "../dane" as Dane

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    readonly property var misje: Dane.Misje.lista
    Component.onCompleted: Dane.Misje.wczytaj(Plasmoid.configuration.misje)
    Connections { target: Dane.Misje; function onListaChanged() { const t = JSON.stringify(Dane.Misje.lista); if (Plasmoid.configuration.misje !== t) Plasmoid.configuration.misje = t } }
    fullRepresentation: Item {
        implicitWidth: 240; implicitHeight: 288
        Layout.minimumWidth: 200; Layout.minimumHeight: 160; Layout.preferredWidth: 240; Layout.preferredHeight: 288
        Okno {
            anchors.fill: parent; tytul: root.misje.length ? "Misje  " + Dane.Misje.gotowe + "/" + root.misje.length : "Misje"
            ListaMisji { anchors.fill: parent; misje: root.misje; onDodaj: t => Dane.Misje.dodaj(t); onPrzelacz: i => Dane.Misje.przelacz(i); onUsun: i => Dane.Misje.usun(i) }
        }
    }
}
