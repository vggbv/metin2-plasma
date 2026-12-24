import QtQuick
Napis {  // poziom postaci: liczba lat od roku startu, 1 stycznia wskakuje kolejny
    id: p
    property int rokStartu: 2001
    property int rok: new Date().getFullYear()
    property string przed: ""
    function dla(r) { return Math.max(1, r - rokStartu) }
    text: przed + dla(rok)
    Timer { interval: 60000; repeat: true; running: true; triggeredOnStart: true; onTriggered: p.rok = new Date().getFullYear() }
}
