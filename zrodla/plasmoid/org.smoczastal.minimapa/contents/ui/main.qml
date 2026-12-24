import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    property var punkty: []
    property string podpis: ""
    Komenda { id: k }
    Loader { id: siec; source: "Siec.qml" }
    TaskManager.VirtualDesktopInfo { id: vd }
    readonly property int nrPulpitu: Math.max(0, vd.desktopIds.indexOf(vd.currentDesktop)) + 1
    TaskManager.TasksModel { id: okna; groupMode: TaskManager.TasksModel.GroupDisabled; filterByVirtualDesktop: false; filterByActivity: false; filterByScreen: false
        onCountChanged: licz.restart(); onDataChanged: licz.restart() }
    Instantiator { id: lista; model: okna; delegate: QtObject { required property var model; required property int index } onObjectAdded: licz.restart(); onObjectRemoved: licz.restart() }
    // okno na ekranie -> punkt na tarczy; nakladajace sie rozsuwane po spirali
    Timer { id: licz; interval: 150; running: true; onTriggered: {
        const o = [];
        for (let i = 0; i < lista.count; i++) { const e = lista.objectAt(i); if (!e || !e.model.IsWindow) continue; const m = e.model, g = m.Geometry, s = m.ScreenGeometry; let x = 0, y = 0;
            if (g && s && s.width > 0) { x = (g.x + g.width / 2 - s.x) / s.width * 2 - 1; y = (g.y + g.height / 2 - s.y) / s.height * 2 - 1 }
            o.push({ i: i, x: x * 40, y: y * 40, akt: !!m.IsActive, min: !!m.IsMinimized, wola: !!m.IsDemandingAttention, tytul: m.display || m.AppName || "", inny: !m.IsOnAllVirtualDesktops && m.VirtualDesktops && m.VirtualDesktops.length > 0 && m.VirtualDesktops.indexOf(vd.currentDesktop) < 0 }) }
        o.sort((a, b) => b.akt - a.akt || a.i - b.i);
        o.forEach((p, n) => { const x0 = p.x, y0 = p.y; for (let k = 0; k < 60 && o.slice(0, n).some(q => Math.hypot(q.x - p.x, q.y - p.y) < 11); k++) { const r = 11 + k * 0.7, a = k * 1.05 - 0.6; p.x = x0 + r * Math.cos(a); p.y = y0 + r * Math.sin(a) } const d = Math.hypot(p.x, p.y); if (d > 52) { p.x *= 52 / d; p.y *= 52 / d } });
        root.punkty = o } }
    readonly property string kwin: "gdbus call --session -d org.kde.kglobalaccel -o /component/kwin -m org.kde.kglobalaccel.Component.invokeShortcut "
    readonly property string glosnosc: "gdbus call --session -d org.kde.kglobalaccel -o /component/kmix -m org.kde.kglobalaccel.Component.invokeShortcut "
    fullRepresentation: Item {
        id: f
        implicitWidth: 176; implicitHeight: 192
        Layout.minimumWidth: 160; Layout.minimumHeight: 176; Layout.preferredWidth: 176; Layout.preferredHeight: 192
        Item {
            id: t
            width: 142; height: 158; scale: Math.min(f.width / 142, f.height / 158); anchors.centerIn: parent
            Image { source: "m2/mm-mapa.png"; x: 73.5 - 59; y: 69.5 - 59; width: 118; height: 118; smooth: true }
            Item {
                x: 73.5; y: 69.5
                Repeater { model: root.punkty
                    Item {
                        id: p
                        required property var modelData
                        x: modelData.x - 6; y: modelData.y - 6; width: 12; height: 12; z: modelData.akt ? 2 : 1
                        Image { visible: p.modelData.akt; anchors.centerIn: parent; source: "m2/mm-strzalka.png"; width: 13; height: 14; smooth: false }
                        Rectangle { visible: !p.modelData.akt; anchors.centerIn: parent; width: mp.containsMouse ? 8 : 5; height: width; border { color: "#000000"; width: 0.6 }
                            color: p.modelData.wola ? "#ff3020" : p.modelData.min ? "#a8a8a8" : p.modelData.inny ? "#5aa0ff" : "#5af05a"
                            SequentialAnimation on opacity { running: p.modelData.wola && !p.modelData.akt; loops: Animation.Infinite; NumberAnimation { to: 0.2; duration: 400 } NumberAnimation { to: 1; duration: 400 } } }
                        MouseArea { id: mp; anchors.fill: parent; hoverEnabled: true; onContainsMouseChanged: root.podpis = containsMouse ? p.modelData.tytul : ""
                            onClicked: { const q = okna.makeModelIndex(p.modelData.i); if (p.modelData.akt) okna.requestToggleMinimized(q); else okna.requestActivate(q) } }
                    } }
            }
            Image { source: "m2/mm-ramka.png"; smooth: true }
            Repeater { model: [{ x: 25.7, y: 21.7, r: 11, n: "Przegląd okien", c: root.kwin + "Overview" }, { x: 126.5, y: 17.7, r: 14, n: "Pokaż pulpit", c: root.kwin + "'Show Desktop'" }, { x: 128.7, y: 112.3, r: 10, n: "Ciszej", c: root.glosnosc + "decrease_volume" }, { x: 114.3, y: 126, r: 10, n: "Głośniej", c: root.glosnosc + "increase_volume" }]
                Rectangle { id: g; required property var modelData; x: modelData.x - modelData.r; y: modelData.y - modelData.r; width: 2 * modelData.r; height: width; radius: modelData.r; color: mg.pressed ? "#80000000" : mg.containsMouse ? "#50ffd98a" : "transparent"
                    MouseArea { id: mg; anchors.fill: parent; hoverEnabled: true; onContainsMouseChanged: root.podpis = containsMouse ? g.modelData.n : ""; onClicked: k.wykonaj(g.modelData.c) } } }
            Napis { anchors.horizontalCenter: parent.horizontalCenter; y: 140; width: 142; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 11; text: root.podpis || (siec.item && siec.item.nazwa ? siec.item.nazwa : "Offline") + ", CH" + root.nrPulpitu }
        }
    }
}
