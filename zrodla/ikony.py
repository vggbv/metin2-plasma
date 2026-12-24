#!/usr/bin/env python3
"""Zestaw ikon i kursor z oryginalnych grafik z pl-wiki.metin2.gameforge.com (do uzytku prywatnego)."""
import pathlib, shutil, os, re, glob, struct
from PIL import Image, ImageDraw, ImageFilter
R = pathlib.Path(__file__).resolve().parent; I = R / "out/icons/Metin2Woj"; shutil.rmtree(R / "out/icons", ignore_errors=True)
SZ = (16, 22, 32, 48, 64, 96, 128, 256); miss = set()
def load(n, tall=False):
    f = [p for e in ("png", "gif", "jpg", "jpeg") if (p := R / f"wiki/{n}.{e}").exists()]
    if not f: miss.add(n); return Image.new("RGBA", (32, 32))
    im = Image.open(f[0]).convert("RGBA")
    for c in ((0, 0), (im.width-1, 0), (0, im.height-1), (im.width-1, im.height-1)):  # biale rogi ikon umiejetnosci
        q = im.getpixel(c)
        if q[3] and min(q[:3]) > 200: ImageDraw.floodfill(im, c, (0, 0, 0, 0), thresh=90)
    b = im.getbbox(); im = im.crop(b) if b else im
    if tall and im.height > im.width * 1.5:  # waskie przedmioty: miecze ukosem, zbroje i helmy z bliska
        if "Zbroja" in n: im = im.crop((0, 0, im.width, round(im.height * .66)))
        else: im = im.resize((im.width*8, im.height*8), 0).rotate(-27 if n != "Kilof" else 0, Image.BICUBIC, expand=True); im = im.crop(im.getbbox()); im = im.convert("RGBa").resize((im.width//8, im.height//8), Image.BOX).convert("RGBA")
    return im
def fit(im, w):  # ostre piksele: najblizszy sasiad x8, potem usrednienie
    k = w / max(im.size); t = (max(1, round(im.width*k)), max(1, round(im.height*k)))
    if k < 1: return im.convert("RGBa").resize(t, Image.LANCZOS).convert("RGBA")
    if abs(k - round(k)) < .01: return im.resize(t, Image.NEAREST)
    return im.resize((im.width*8, im.height*8), Image.NEAREST).convert("RGBa").resize(t, Image.BOX).convert("RGBA")
def slot(s):
    im = Image.new("RGBA", (s, s), "#0a0705"); d = ImageDraw.Draw(im); u = max(1, round(s/48)); 
    d.rectangle([u, u, s-1-u, s-1-u], fill="#b98a45"); d.rectangle([u, u, s-1-u, 2*u-1], fill="#f3d797"); d.rectangle([2*u, 2*u, s-1-2*u, s-1-2*u], fill="#0a0705"); d.rectangle([3*u, 3*u, s-1-3*u, s-1-3*u], fill="#1b130d"); return im
def make(n, s, framed, badge=None):
    im = load(n, True); full = "ikona" in n.lower() or n.endswith("-P"); big = max(im.size)
    if framed and s >= 48:
        o = slot(s); inner = s - 6*max(1, round(s/48)); k = inner // big
        w = inner if full else (big*k if k and big*k >= inner*.74 else round(inner*.94))
    else: o = Image.new("RGBA", (s, s)); w = s if full or s < 32 or big > 32 else max(round(s*.92), min(s, big * (s // big or 1)))
    x = fit(im, w); o.alpha_composite(x, ((s-x.width)//2, (s-x.height)//2))
    if badge and s >= 32: b = fit(load(badge), round(s*.56)); o.alpha_composite(b, (s-b.width, s-b.height))
    return o
D = {}
# programy doinstalowane (nie czesc systemu) zachowuja wlasne ikony
OBCE = set("google-chrome google-chrome-stable firefox chromium chromium-browser bitwarden spotify spotify-client discord vscode code obsidian claude-desktop claude com.anthropic.Claude minecraft-launcher minecraft curseforge postman heidisql org.wireshark.Wireshark wireshark m2-firefox m2-chromium m2-bitwarden m2-spotify m2-discord m2-code m2-postman".split())
def put(ctx, n, names, framed=False, badge=None):
    names = " ".join(x for x in names.split() if x.removesuffix("-przedmiot") not in OBCE)
    if not names: return
    for s in SZ:
        t = I / f"{s}x{s}/{ctx}"; t.mkdir(parents=True, exist_ok=True); first = None
        for m in names.split():
            f = t / f"{m}.png"
            if f.exists() or f.is_symlink(): continue
            if first is None: make(n, s, framed, badge).save(f); first = m
            else: f.symlink_to(first + ".png")
import json
P = json.load(open(R / "przedmioty.json")); BODY = ("Aura_Miecza", "Berserk", "Trzystronne_Cięcie", "Szarża", "Wir_Miecza", "Wola_Życia")
AL_ = {"utilities-terminal": "org.kde.konsole konsole", "preferences-system": "systemsettings org.kde.systemsettings", "plasmadiscover": "org.kde.discover", "org.kde.dolphin": "system-file-manager file-manager", "m2-spotify": "spotify spotify-client", "google-chrome": "google-chrome-stable", "m2-code": "vscode code",
       "claude-desktop": "claude com.anthropic.Claude", "m2-firefox": "firefox", "m2-bitwarden": "bitwarden", "minecraft-launcher": "minecraft", "m2-postman": "postman", "m2-chromium": "chromium chromium-browser", "gwenview": "org.kde.gwenview", "kate": "org.kde.kate", "okular": "org.kde.okular", "utilities-system-monitor": "org.kde.plasma-systemmonitor",
       "org.wireshark.Wireshark": "wireshark", "ark": "org.kde.ark", "kwrite": "org.kde.kwrite", "dragonplayer": "org.kde.dragonplayer", "accessories-calculator": "kcalc org.kde.kcalc", "partitionmanager": "org.kde.partitionmanager", "elisa": "org.kde.elisa", "juk": "org.kde.juk"}
WAZNE = "utilities-terminal preferences-system plasmadiscover org.kde.dolphin utilities-system-monitor kate gwenview okular ark kwrite elisa org.gnome.Nautilus m2-app-center org.gnome.Terminal libreoffice-writer libreoffice-calc libreoffice-impress libreoffice-startcenter accessories-calculator org.gnome.TextEditor dragonplayer partitionmanager kwalletmanager org.gnome.Settings".split()
USTAL = dict(zip(WAZNE[:6], ("Aura_Miecza-P", "Berserk-P", "Trzystronne_Cięcie-P", "Szarża-P", "Wir_Miecza-P", "Wola_Życia-P")))
POZIOM = [b + p for p in ("-G", "-M", "") for b in BODY]; WSPOLNE = {"dialog-information", "input-keyboard", "preferences-system-network", "preferences-system-bluetooth", "help-browser"}  # uzywane tez poza paskiem
kol_ = WAZNE + sorted(set(P) - set(WAZNE) - WSPOLNE); w_ = iter(POZIOM * 9)
for n in kol_:
    if n not in USTAL: USTAL[n] = next(w_)
for n, u in USTAL.items(): put("apps", u, n + " " + AL_.get(n, ""))  # pasek: tylko skille wojownika body
for n, g_ in P.items(): put("apps", g_, " ".join(x + "-przedmiot" for x in (n + " " + AL_.get(n, "")).split()))  # ekwipunek: przedmioty
for n in WSPOLNE: put("apps", P[n], n, True)
print("skille na pasku:", {n: USTAL[n] for n in WAZNE})
A = {"Zwój_Boga_Smoków": "input-keyboard preferences-desktop-keyboard org.kde.plasma.keyboardlayout", "Moneta": "start-here-kde start-here start-here-kde-plasma start-here-kde-symbolic start-here-symbolic start-here-kde-plasma-symbolic distributor-logo distributor-logo-kubuntu distributor-logo-ubuntu kde plasma",
 "Miecz_Pełni_Księżyca": "utilities-terminal org.kde.konsole konsole yakuake", "Krwawy_Miecz": "org.gnome.Terminal org.gnome.Ptyxis", "Długi_Miecz": "gvim vim",
 "Lwia_Zbroja_Płytowa": "preferences-system systemsettings org.kde.systemsettings org.gnome.Settings", "Smocza_Zbroja_Płytowa": "kmenuedit nvidia-settings applications-other jockey javaws ibus-setup preferences-desktop",
 "Olimpijska_Skrzynia": "org.kde.dolphin system-file-manager file-manager org.gnome.Nautilus", "Nieb._Ebonit._Szkatułka": "ark utilities-file-archiver org.gnome.FileRoller",
 "Skrzynia_Blasku_Księżyca": "plasmadiscover org.kde.discover software-store system-software-install m2-app-center", "Kryształ_Energii": "utilities-system-monitor org.kde.plasma-systemmonitor org.gnome.SystemMonitor net.nokyan.Resources",
 "Kula_Błogosławieństwa": "claude-desktop claude com.anthropic.Claude", "Lwia_Tarcza": "bitwarden m2-bitwarden", "Medal_Konny": "curseforge", "Kilof": "minecraft-launcher minecraft",
 "Pierścień_Teleportacji": "google-chrome google-chrome-stable", "Kula_Rybaka": "chromium chromium-browser m2-chromium", "Zwój_Ognia": "firefox m2-firefox",
 "Złoty_Dzwon": "spotify spotify-client m2-spotify", "Srebrny_Dzwon": "elisa org.kde.elisa kasts alligator", "Jadeitowy_Dzwon": "juk org.kde.juk", "Pawi_Wachlarz": "discord m2-discord", "Wachlarz_Feniksa": "org.kde.tokodon kmouth",
 "Księga_Odnowy": "vscode code m2-code", "Kamień_Duszy_Magii": "obsidian", "Kamień_Duszy_Wojownika": "umbrello okteta kompare kapptemplate lokalize kuiviewer heidisql",
 "Bojowa_Tarcza": "kleopatra org.kde.kwatchgnupg security-high", "Pięciokątna_Tarcza": "m2-security", "Złoty_Klucz": "kgpg openjdk-8 dialog-password preferences-desktop-user-password org.gnome.seahorse.Application", "Złota_Sztab.(1mln._Yang)": "kwalletmanager kwalletmanager5 kwalletmanager2",
 "Karp": "org.wireshark.Wireshark wireshark", "Ognista_Strzała": "org.kde.kget kget", "Zapieczętowany_List": "m2-postman postman internet-mail mail-client kmail thunderbird", "Zwój_Błogosławieństwa": "kate org.kde.kate", "Zwój_Powrotu": "kwrite org.kde.kwrite accessories-text-editor org.gnome.TextEditor",
 "List_Od_Kowala": "utilities-log-viewer org.gnome.Logs", "Zwój_Korekcji": "org.gnome.font-viewer accessories-character-map org.gnome.Characters kcharselect", "Księga_Młodego_Zwierza": "libreoffice-startcenter libreoffice-main", "Księga_Misji_(Trudna)": "libreoffice-writer", "Jasnozielona_Ebonitowa_Szkatułka": "libreoffice-calc",
 "Księga_Misji_(ekspert)": "libreoffice-impress", "Księga_Misji_(Normalna)": "libreoffice-draw", "Księga_Klątw": "libreoffice-base", "Księga_Misji_(Łatwa)": "libreoffice-math", "Księga": "okular org.kde.okular org.gnome.Papers evince",
 "Krwawa_Perła": "gwenview org.kde.gwenview org.gnome.Loupe", "Niebieska_Perła": "kamoso org.kde.qrca kimagemapeditor spectacle org.kde.spectacle", "Kula_Polimorfii": "dragonplayer org.kde.dragonplayer vlc haruna org.kde.haruna", "Yang": "accessories-calculator org.gnome.Calculator kcalc", "Zegarek_Kieszonkowy": "org.gnome.clocks ktimer preferences-system-time clock",
 "Mapa_Skarbów": "krdc krfb preferences-system-network applications-internet preferences-desktop-locale", "Auto_Łowy_Ikona": "kfind", "Losowa_Skrzynka": "help-browser org.gnome.Yelp system-help khelpcenter dialog-information", "Kamień_Duszy_Obrony": "partitionmanager org.gnome.DiskUtility kdf kwikdisk", "Kamień_Duszy_Penetracji": "filelight org.gnome.baobab",
 "Zielona_Mikstura(D)": "system-software-update update-manager m2-firmware", "Eliksir_Księżyca_(D)": "hwinfo kinfocenter", "Fioletowa_Mikstura(D)": "sweeper org.gnome.Sysprof kcachegrind", "Czerwony_Barwnik": "preferences-desktop-theme preferences-desktop-theme-global kcolorchooser org.kde.kontrast", "Niebieski_Barwnik": "kolourpaint org.kde.kolourpaint", "Żelazny_Hełm": "system-users preferences-desktop-user user-info"}
for n, m in A.items():
    put("apps", n, m, n != "Moneta"); put("apps", n, " ".join(x + "-przedmiot" for x in m.split()))
for n, m in {"Zwój_Błogosławieństwa": "applications-office", "Czerwony_Barwnik": "applications-graphics", "Tradycyjny_Hełm": "applications-games", "Mapa_Skarbów": "applications-internet applications-network", "Złoty_Dzwon": "applications-multimedia", "Lwia_Zbroja_Płytowa": "applications-system preferences-system preferences-other",
             "Księga_Odnowy": "applications-development", "Eliksir_Słońca_(D)": "applications-science applications-education", "Skórzana_Sakiewka": "applications-utilities applications-all", "Losowa_Skrzynka": "applications-help"}.items(): put("categories", n, m, True)
F = "Drog._Ebonit._Szkatułka"
put("places", F, "folder inode-directory " + " ".join("folder-"+c for c in "blue brown yellow red green grey violet orange cyan magenta black".split())); put("places", "Olimpijska_Skrzynia", "folder-open folder-drag-accept document-open-folder")
for b, m in {"Zwój_Powrotu": "folder-documents folder-text folder-templates", "Drewniana_Strzała": "folder-download folder-downloads", "Złoty_Dzwon": "folder-music folder-sound", "Krwawa_Perła": "folder-pictures folder-images folder-image", "Kula_Polimorfii": "folder-videos folder-video", "Żelazny_Hełm": "folder-games", "Mapa_Skarbów": "folder-remote folder-network folder-publicshare folder-public",
             "Złoty_Klucz": "folder-locked folder-encrypted", "Yang": "folder-favorites folder-bookmark", "Księga_Odnowy": "folder-development folder-script folder-git", "Moneta": "user-desktop"}.items(): put("places", F, m, badge=b)
for n, m in {"Żelazny_Hełm": "user-home go-home folder-home", "Skórzana_Sakiewka": "user-trash trash-empty", "Sakiewka_z_Monetami": "user-trash-full", "Mapa_Skarbów": "network-workgroup network-server folder-cloud", "Zegarek_Kieszonkowy": "document-open-recent folder-recent", "Moneta": "start-here-kde start-here start-here-kde-plasma distributor-logo"}.items(): put("places", n, m)
for n, m in {"Kamień_Duszy_Obrony": "drive-harddisk drive-harddisk-root drive-harddisk-solidstate", "Kamień_Duszy_Penetracji": "drive-removable-media drive-removable-media-usb media-flash media-flash-sd-mmc", "Kamień_Duszy_Wojownika": "drive-harddisk-encrypted"}.items(): put("devices", n, m)
M = [("^image", "Krwawa_Perła"), ("^audio", "Złoty_Dzwon"), ("^video", "Kula_Polimorfii"), ("^font", "Zwój_Korekcji"), ("python", "Księga_Młodego_Zwierza"), ("shell|script$|x-script|executable|sharedlib|ms-dos", "Długi_Miecz"), ("html|xml|css|json|yaml|javascript|java", "Księga_Odnowy"), ("c.*src|c.*hdr|rust|go|ruby|php|perl|sql", "Księga_Klątw"), ("pdf", "Księga"), ("zip|tar|rar|7z|compress|archive|gzip|package|deb|rpm|xz|bzip", "Nieb._Ebonit._Szkatułka"),
     ("spreadsheet|excel|calc|csv", "Jasnozielona_Ebonitowa_Szkatułka"), ("presentation|powerpoint", "Księga_Misji_(ekspert)"), ("word|document|writer|rtf", "Księga_Misji_(Trudna)"), ("font", "Zwój_Korekcji"), ("cd-image|iso", "Kamień_Duszy"), ("key|cert|pgp", "Srebrny_Klucz")]
names = {pathlib.Path(f).stem for f in glob.glob(os.path.expanduser("~/.local/share/icons/candy-icons/mimetypes/scalable/*.svg"))} | set("text-x-generic text-plain text-x-script text-markdown unknown application-octet-stream image-x-generic image-png image-jpeg audio-x-generic video-x-generic application-pdf application-zip package-x-generic application-x-executable application-json application-javascript text-x-python application-x-shellscript text-html text-css text-csv font-x-generic application-x-compressed-tar application-vnd.oasis.opendocument.text application-vnd.oasis.opendocument.spreadsheet".split())
grp = {}
mt = {l.strip().replace("/", "-") for l in open("/usr/share/mime/types") if l.split("/")[0] in ("application", "text", "image", "audio", "video", "font")}
names = {n for n in names if n.split("-")[0] in ("application", "text")} | mt | {"unknown"}
names = {n for n in names if not n.endswith("-generic") and n != "text-x-script"}  # ogolne przejmowalyby np. audio-volume-*
for n in sorted(names): grp.setdefault(next((v for q, v in M if re.search(q, n)), "List_Od_Kowala"), []).append(n)
for v, ns in grp.items(): put("mimetypes", v, " ".join(ns))
for n, m in {"Ognisko": "system-shutdown", "Wola_Życia_ikona": "system-reboot system-restart", "Zwój_Powrotu": "system-log-out", "Eliksir_Księżyca_(D)": "system-suspend system-hibernate system-suspend-hibernate", "Srebrny_Klucz": "system-lock-screen", "Kula_Polimorfii": "system-switch-user"}.items(): put("actions", n, m, True)
for n in sorted(OBCE):  # oryginalne logo z hicolor/pixmaps, zeby odziedziczony candy-icons go nie podmienial
    f_ = [f for s_ in (256, 128, 512, 64, 48) if (f := pathlib.Path(f"/usr/share/icons/hicolor/{s_}x{s_}/apps/{n}.png")).exists()] or [f for f in (pathlib.Path(f"/usr/share/pixmaps/{n}.png"),) if f.exists()]
    if f_:
        im = Image.open(f_[0]).convert("RGBA")
        for s_ in SZ: im.resize((s_, s_), Image.LANCZOS).save(I / f"{s_}x{s_}/apps/{n}.png")
C = {"apps": "Applications", "categories": "Categories", "places": "Places", "devices": "Devices", "mimetypes": "MimeTypes", "actions": "Actions"}; ds = [f"{s}x{s}/{c}" for s in SZ for c in C]
(I / "index.theme").write_text("[Icon Theme]\nName=Metin2 Woj Body\nComment=Oryginalne ikony z wiki Metin2\nInherits=candy-icons,breeze-dark,Adwaita,hicolor\nDirectories=" + ",".join(ds) + "\n\n" + "\n".join(f"[{d}]\nSize={d.split('x')[0]}\nContext={C[d.split('/')[1]]}\nType={'Scalable' if d.startswith('256') else 'Threshold'}\n" + ("MinSize=129\nMaxSize=512\n" if d.startswith("256") else "") for d in ds))

# ---- oryginalny kursor z gry (pt-wiki: Cursor_Metin2.png); czubek w (8, 8), kropki to znacznik edytora
K = I.parent / "Metin2WojKursor"; (K / "cursors").mkdir(parents=True)
oko = Image.open(R / "wiki/ui/Cursor_Metin2.png").convert("RGBA").crop((8, 8, 40, 40)); px = oko.load()
for t in range(1, 32):
    for q in ((t, 0), (0, t)): px[q] = (0, 0, 0, 0)
def xc(name, lit):
    im = oko.copy()
    if lit:  # na linkach oko swieci
        p = im.load()
        for x in range(32):
            for y in range(32):
                r, g, b, a = p[x, y]
                if a and g > r + 25: p[x, y] = (min(255, r + 60), min(255, int(g * 1.6)), min(255, int(b * 1.6)), a)
    toc, body, sz = b"", b"", (24, 32, 36, 48, 64); base = 16 + 12*len(sz)
    for s in sz:
        w = round(s * 4 / 3); o = Image.new("RGBA", (w, w)); o.alpha_composite(fit(im, w)); d = b"".join(struct.pack("<I", (a << 24) | (r*a//255 << 16) | (g*a//255 << 8) | (b*a//255)) for r, g, b, a in o.getdata())
        toc += struct.pack("<III", 0xfffd0002, s, base + len(body)); body += struct.pack("<9I", 36, 0xfffd0002, s, 1, w, w, 0, 0, 0) + d
    (K / "cursors" / name).write_bytes(b"Xcur" + struct.pack("<III", 16, 0x10000, len(sz)) + toc + body)
xc("left_ptr", False); xc("pointer", True)
S = pathlib.Path(os.path.expanduser("~/.icons/Sweet-cursors/cursors"))
AL = {**dict.fromkeys("default arrow top_left_arrow".split(), "left_ptr"), **dict.fromkeys("hand1 hand2 pointing_hand link 9d800788f1b08800ae810202380a0822 e29285e634086352946a0e7090d73106".split(), "pointer")}
for n in sorted(({p.name for p in S.iterdir()} if S.exists() else set()) | set(AL)):
    t = K / "cursors" / n
    if not t.exists() and not t.is_symlink(): t.symlink_to(AL[n] if n in AL else S / n)
(K / "index.theme").write_text("[Icon Theme]\nName=Metin2 klasyczny\nComment=Oryginalny kursor z gry\nInherits=" + ("Sweet-cursors" if S.exists() else "breeze_cursors") + "\n")
print("brakuje grafik:", miss or "nic"); print(sum(1 for f in I.rglob("*.png") if not f.is_symlink()), "plikow PNG")
