import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Komenda { id: k }
    function postac() {  // okno Postaci nalezy do widzetu ekwipunku na tym samym pasku
        for (let p = root; p; p = p.parent) for (const c of p.children || []) { const a = c.applet; if (a && a.plasmoid && a.plasmoid.pluginName === "org.smoczastal.ekwipunek" && a.pokazPostac) { a.pokazPostac(); return } }
        k.wykonaj("systemsettings kcm_users") }
    fullRepresentation: Row {
        id: r
        readonly property int s: Math.min(42, height)
        Layout.minimumWidth: 4 * s + 6; Layout.preferredWidth: 4 * s + 6; Layout.maximumWidth: 4 * s + 6; spacing: 2
        Repeater {
            model: [{ i: "postac", t: "Postać", o: "Status, umiejętności, przełączniki", c: "@postac" }, { i: "ekwipunek", t: "Ekwipunek", o: "Programy i umiejętności", c: "gdbus call --session -d org.kde.plasmashell -o /PlasmaShell -m org.kde.PlasmaShell.activateLauncherMenu" },
                    { i: "znajomi", t: "Znajomi", o: "Discord", c: "gtk-launch discord_discord || discord" }, { i: "system", t: "Opcje systemowe", o: "Ustawienia systemu", c: "systemsettings" }]
            PlasmaCore.ToolTipArea {
                id: b
                required property var modelData
                width: r.s; height: r.s; anchors.verticalCenter: parent.verticalCenter; mainText: modelData.t; subText: modelData.o
                Image { anchors.fill: parent; source: "m2/b-" + b.modelData.i + ".png"; opacity: m.pressed ? 0.7 : 1 }
                Rectangle { anchors.fill: parent; color: "#ffd98a"; opacity: m.containsMouse ? 0.18 : 0; radius: 8 }
                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: b.modelData.c === "@postac" ? root.postac() : k.wykonaj(b.modelData.c) }
            }
        }
    }
}
