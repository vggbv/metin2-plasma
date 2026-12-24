pragma Singleton
import QtQuick
QtObject {  // wspolna lista misji dla okienka na pulpicie i zakladki Zadania w oknie Postaci
    property var lista: []
    property bool wczytane: false
    readonly property int gotowe: lista.filter(m => m.ok).length
    function wczytaj(t) { try { lista = JSON.parse(t) } catch (e) { lista = [] } wczytane = true }
    function dodaj(t) { t = t.trim(); if (t) lista = lista.concat([{ t: t, ok: false }]) }
    function przelacz(i) { lista = lista.map((m, j) => j === i ? { t: m.t, ok: !m.ok } : m) }
    function usun(i) { lista = lista.filter((m, j) => j !== i) }
}
