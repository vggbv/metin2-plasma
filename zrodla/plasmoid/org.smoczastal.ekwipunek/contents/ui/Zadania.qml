import QtQuick
import org.kde.plasma.plasmoid
import "../../../org.smoczastal.misje/contents/dane" as Dane
ListaMisji {  // osobny plik ladowany przez Loader: bez widzetu Misje reszta okna Postaci dziala dalej
    misje: Dane.Misje.lista; onDodaj: t => Dane.Misje.dodaj(t); onPrzelacz: i => Dane.Misje.przelacz(i); onUsun: i => Dane.Misje.usun(i)
    // gdy okienka Misje nie ma na pulpicie, liste trzyma ekwipunek
    Timer { interval: 2500; running: true; onTriggered: if (!Dane.Misje.wczytane) Dane.Misje.wczytaj(Plasmoid.configuration.misjeKopia) }
    Connections { target: Dane.Misje; function onListaChanged() { const t = JSON.stringify(Dane.Misje.lista); if (Dane.Misje.wczytane && Plasmoid.configuration.misjeKopia !== t) Plasmoid.configuration.misjeKopia = t } }
}
