import QtQuick
// pas z wzorem u gory i u dolu ekranu, jak w kliencie
Item { property bool dol: false; property int wys: 56; height: wys; clip: true
    Image { anchors.fill: parent; source: "m2/pas.png"; fillMode: Image.TileHorizontally; verticalAlignment: Image.AlignTop; mirrorVertically: parent.dol } }
