import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM
Item {  // nazwa aktywnej sieci; osobny plik, zeby bez plasma-nm minimapa dalej dzialala
    property string nazwa: ""
    function licz() { let n = ""; for (let i = 0; i < l.count; i++) { const e = l.objectAt(i); if (e && e.model.ConnectionState === PlasmaNM.Enums.Activated && (e.model.Type === PlasmaNM.Enums.Wireless || !n && e.model.Type === PlasmaNM.Enums.Wired)) n = e.model.ItemUniqueName } nazwa = n }
    PlasmaNM.NetworkModel { id: m }
    Instantiator { id: l; model: m; delegate: QtObject { required property var model } }
    Timer { interval: 4000; running: true; repeat: true; triggeredOnStart: true; onTriggered: parent.licz() }
}
