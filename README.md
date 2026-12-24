**Body pluje, mental zlizuje. Shinsoo górą, pzdr**

# Metin2 na pulpit Linuksa

Pulpit w stylu klasycznego Metina: pasek z HP i skillami, ekwipunek zamiast menu, terminal jak czat, misje i wybór kanału na ekranie blokady.

![Pulpit z otwartym ekwipunkiem](zdjecia/pulpit.jpg)

![Ekran blokady z wyborem konta i kanału](zdjecia/blokada.jpg)

Całość zajmuje około 5 minut. W każdej chwili wrócisz do poprzedniego wyglądu.

## 1. Sprawdź, czy zadziała

Otwórz terminal (**Konsole**), wklej to i naciśnij Enter. W terminalu wkleja się skrótem **Ctrl+Shift+V**.

```bash
plasmashell --version; echo $XDG_SESSION_TYPE
```

Potrzebujesz `plasmashell 6.` (dalsze cyfry dowolne) i słowa `wayland`.

- **Jest „nie znaleziono polecenia” albo wersja 5:** nie zadziała. Potrzebny jest system z KDE Plasma 6, np. aktualne Kubuntu albo Fedora KDE.
- **Jest `x11`:** wyloguj się i na ekranie logowania wybierz sesję **Plasma (Wayland)**.

## 2. Zainstaluj potrzebne programy

Wklej jedną linię, tę dla swojego systemu. Terminal poprosi o hasło. Podczas pisania nic nie widać, to normalne.

Ubuntu, Kubuntu, Debian:
```bash
sudo apt install python3-pil konsole libglib2.0-bin
```
Fedora:
```bash
sudo dnf install python3-pillow konsole glib2
```
Arch, Manjaro:
```bash
sudo pacman -S --needed python-pillow konsole glib2
```

## 3. Pobierz i rozpakuj

1. Na tej stronie kliknij zielony przycisk **Code**, potem **Download ZIP**.
2. Otwórz folder **Pobrane**, kliknij plik prawym przyciskiem i wybierz rozpakowanie.
3. Wejdź do rozpakowanego folderu, tak żeby widzieć plik `install.sh`.

## 4. Zainstaluj

W tym folderze naciśnij **F4**. Na dole okna otworzy się terminal. Wklej:

```bash
bash install.sh
```

Pasek zniknie na kilka sekund i wróci już w nowym stylu. Na końcu powinno być napisane **Gotowe!**

Chcesz zostawić swoją tapetę? Użyj `bash install.sh --bez-tapety`.

## 5. Sprawdź ekran blokady, zanim się wylogujesz

Instalator wypisał na końcu polecenie z `kscreenlocker_greet`. Skopiuj je, wklej i wpisz swoje hasło.

- **Okno się zamknęło:** wszystko gra. Wyloguj się i zaloguj ponownie.
- **Hasło nie działa:** kliknij terminal, naciśnij Ctrl+C i uruchom `bash install.sh --bez-blokady`. Zostanie zwykły ekran blokady.

Jeśli okno testu zasłania terminal, przełącz się skrótem Alt+Tab.

## 6. Ekran logowania (opcjonalnie)

```bash
sudo bash ~/.local/share/metin2-plasma/zrodla/logowanie.sh
```

Cofnięcie:
```bash
sudo bash ~/.local/share/metin2-plasma/zrodla/logowanie.sh --usun
```

## Jak się tego używa

| Co | Jak |
|---|---|
| Ekwipunek (programy) | złota moneta albo klawisz Windows |
| Szukanie programów, folderów i plików | otwórz ekwipunek i pisz, Enter otwiera |
| Ulubione | przeciągnij ikonkę na wolny slot przy postaci |
| Zakładki I–IV | moje programy / internet, grafika, muzyka / dokumenty i narzędzia / system |
| Ostatnio używane | pięć slotów pod plecakiem |
| Cztery małe przyciski przy postaci | ostatnie pliki, Pobrane, katalog domowy, kosz |
| Terminal | kliknij czat na środku paska, Esc go zwija |
| Misje | wpisz na dole okienka, kliknięcie odhacza |
| HP / SP / ST | bateria (bez baterii: wolny RAM) / wolne miejsce na dysku / wolny procesor |
| Kule EXP | zajęty RAM, każda kula to 25% |

## Odinstalowanie

```bash
bash ~/.local/share/metin2-plasma/zrodla/uninstall.sh
```

Potem wyloguj się i zaloguj ponownie.

## Gdy coś nie działa

- **„Brakuje biblioteki Pillow” albo „Brakuje programu…”:** wróć do kroku 2.
- **„Nie udalo sie pobrac”:** sprawdź internet i uruchom `bash install.sh` jeszcze raz. Pobierze tylko to, czego brakuje.
- **Pasek nie wrócił:** naciśnij Alt+F2, wpisz `plasmashell` i naciśnij Enter.
- **Inny problem:** wyślij osobie, od której masz ten motyw, to, co wypisał terminal.

Sprawdzone na Ubuntu 26.04 z Plasmą 6.6. Na innych systemach jeszcze nikt tego nie testował.

---
Fanowski motyw, niezwiązany z Gameforge ani Webzen. Poza dwoma zdjęciami podglądowymi nie ma tu grafik z gry: instalator pobiera je z oficjalnej wiki na Twój komputer. Nie wrzucaj ich nigdzie publicznie.

Kod: licencja [GPL-3.0](LICENSE). Ekran blokady korzysta z fragmentów KDE Plasma (GPL-2.0-or-later). Licencja nie obejmuje grafik ani nazwy Metin2.
