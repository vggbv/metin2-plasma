#!/usr/bin/env python3
"""Motyw okien z tekstur klasycznego klienta (Szablon-Okno-* z wiki). Nadpisuje wynik build.py."""
from build import *
import io, base64, re
from glob import escape as glob_esc
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
U = R / "wiki/ui"; op = lambda n: Image.open(U / n).convert("RGBA")
RAM, TLO, SLOT = op("Szablon-Okno-Ramka.png"), op("Szablon-Okno-Tło.png"), op("Wolny_Slot.png")
TL, TS, TP = (op(f"Szablon-Okno-Tytuł-{n}.png") for n in ("Lewo", "Środek", "Prawo"))
def tile(t, w, h):
    o = Image.new("RGBA", (w, h)); [o.paste(t, (x, y)) for x in range(0, w, t.width) for y in range(0, h, t.height)]; return o
def ramka(w, h, m=32):  # kamienne okno z brazowa listwa, dowolny rozmiar
    o = Image.new("RGBA", (w, h)); o.paste(tile(TLO, w-2*m, h-2*m), (m, m)); n = 192
    o.paste(tile(RAM.crop((m, 0, n-m, m)), w-2*m, m), (m, 0)); o.paste(tile(RAM.crop((m, n-m, n-m, n)), w-2*m, m), (m, h-m)); o.paste(tile(RAM.crop((0, m, m, n-m)), m, h-2*m), (0, m)); o.paste(tile(RAM.crop((n-m, m, n, n-m)), m, h-2*m), (w-m, m))
    for x, y, a, b in ((0, 0, 0, 0), (n-m, 0, w-m, 0), (0, n-m, 0, h-m), (n-m, n-m, w-m, h-m)): o.paste(RAM.crop((x, y, x+m, y+m)), (a, b))
    return o
def tytul(w):
    o = Image.new("RGBA", (w, 23)); o.paste(tile(TS, w-64, 23), (32, 0)); o.paste(TL, (0, 0)); o.paste(TP, (w-32, 0)); return o
def uri(im): b = io.BytesIO(); im.save(b, "PNG"); return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()
def el(s, id_, im, x, y): s.add(f'<g id="{id_}"><rect x="{x}" y="{y}" width="{im.width}" height="{im.height}" fill="#000" fill-opacity="0.004"/><image x="{x}" y="{y}" width="{im.width}" height="{im.height}" xlink:href="{uri(im)}"/></g>')
def img9(s, prefix, im, l, t=None, r=None, b=None):
    t = l if t is None else t; r = l if r is None else r; b = l if b is None else b; p = prefix + "-" if prefix else ""; W, H = im.size
    X, Y = (0, l, W-r, W), (0, t, H-b, H)
    for j, v in enumerate(("top", "", "bottom")):
        for i, h in enumerate(("left", "", "right")): el(s, p + ((v + h) or "center"), im.crop((X[i], Y[j], X[i+1], Y[j+1])), X[i], s.y + Y[j])
    s.y += H + 6; s.w = max(s.w, W + 4)
def save(s, path): s.save(path); t = path.read_text(); path.write_text(t.replace('<svg xmlns=', '<svg xmlns:xlink="http://www.w3.org/1999/xlink" xmlns=', 1))
F0 = ramka(192, 192)
def okno(m, margin, shadow, thick=None):
    s = Svg(); img9(s, "", F0, m); s.hints("", margin)
    if thick is not None: s.hints("thick", thick)
    s.nine("mask", m, f'<path d="M7 2H{m}V{m}H2V7Z"/>', f'<rect y="2" width="32" height="{m-2}"/>', 'fill="#000"')
    if shadow: s.shadow(shadow)
    s.flag("hint-tile-center"); return s
for sub in ("", "translucent", "solid", "opaque"):
    b = P / sub if sub else P
    save(okno(16, 11, 14), b / "dialogs/background.svg"); save(okno(16, 13, 0), b / "widgets/background.svg")
    save(okno(16, 3, 10, 3), b / "widgets/panel-background.svg"); save(okno(12, 8, 8), b / "widgets/tooltip.svg")
def kol(im, k, tint=None, a=1):
    o = ImageEnhance.Brightness(im).enhance(k)
    if tint:
        g = im.convert("L").point(lambda v: 255 if v > 45 else 0); g = Image.composite(g, Image.new("L", im.size), im.getchannel("A")); o = Image.composite(Image.new("RGBA", im.size, tint), o, g)
    if a < 1: o.putalpha(o.getchannel("A").point(lambda v: int(v*a)))
    return o
s = Svg()
for n, im in {"normal": SLOT, "minimized": kol(SLOT, .8, a=.75), "hover": kol(SLOT, 1.8, "#c9b08a"), "focus": kol(SLOT, 1.6, "#ffd98a"), "attention": kol(SLOT, 1.5, "#ff5a3c"), "progress": kol(SLOT, 1.4, "#6aa0ff")}.items(): img9(s, n, im, 10)
s.hints("normal", 0)
for i, n in enumerate(("top", "bottom", "left", "right")): s.add(f'<path id="group-expander-{n}" d="M{i*14+4} {s.y}l4 4l-4 4l-4 -4z" fill="#ffd98a" stroke="#120b06" stroke-width=".6"/>')
s.y += 12; save(s, P / "widgets/tasks.svg")
def przycisk(base, hi, lo, tex=None):
    o = Image.new("RGBA", (40, 40), "#0a0908"); d = ImageDraw.Draw(o); d.rectangle((1, 1, 38, 38), fill=hi); d.rectangle((2, 2, 38, 38), fill=lo); d.rectangle((2, 2, 37, 37), fill=base)
    if tex: o.paste(tile(tex.crop((0, 4, 32, 19)), 36, 36), (2, 2))
    return o
N, HV, PR = przycisk("#4a403a", "#9a8a80", "#26201c"), przycisk("#6a5c54", "#c8b8ac", "#332a25"), przycisk("#5a200a", "#b89a80", "#2a1206", TS)
Z = Image.new("RGBA", (40, 40)); FO = Z.copy(); ImageDraw.Draw(FO).rectangle((0, 0, 39, 39), outline="#ffd98a")
s = Svg()
for n, im, mg in (("normal", N, 6), ("hover", FO, 1), ("pressed", PR, 6), ("focus", FO, 1), ("shadow", Z, 1), ("toolbutton-hover", HV, 6), ("toolbutton-focus", FO, 6), ("toolbutton-pressed", PR, 6)): img9(s, n, im, 4); s.hints(n, mg)
save(s, P / "widgets/button.svg")
s = Svg()
for n, im in (("normal", Z), ("hover", kol(HV, .8, a=.8)), ("selected", PR), ("selected+hover", kol(PR, 1.25))): img9(s, n, im, 4)
save(s, P / "widgets/viewitem.svg")
# kolory jak w kliencie: czarny kamien, braz, rdzawa czerwien
m = {"Button": ("62,54,49", "76,66,60"), "Complementary": ("18,17,16", "28,26,25"), "Header": ("32,29,27", "26,24,23"), "Header][Inactive": ("26,25,24", "22,21,20"), "Selection": ("112,42,14", "92,34,12", "255,238,206"), "Tooltip": ("22,21,20", "32,30,28"), "View": ("14,13,13", "22,21,20"), "Window": ("28,26,25", "36,34,32")}
t = (O / "colors/SmoczaStal.colors").read_text()
for n, a in m.items(): t = re.sub(rf"\[Colors:{re.escape(n)}\]\n.*?\n\n", lambda _: f"[Colors:{n}]\n{colset(*a)}\n", t, flags=re.S)
t = t.replace("activeBackground=60,22,16", "activeBackground=74,30,10").replace("Background=30,23,18", "Background=28,26,25"); (O / "colors/SmoczaStal.colors").write_text(t); (P / "colors").write_text(t)
mj = P / "metadata.json"; mj.write_text(mj.read_text().replace('"Version": "1.0"', '"Version": "2.0"'))
# ramki okien
PAD, top, sd, c = 18, 18+33, 18+7+32, 128; s = Svg()
for pre, k in (("decoration", 1), ("decoration-inactive", .5)):
    W, H = 2*sd + c, top + c + sd; sh = Image.new("L", (W, H)); ImageDraw.Draw(sh).rectangle((PAD+2, PAD+4, W-PAD-3, H-PAD-2), fill=190); im = Image.new("RGBA", (W, H), "#000000"); im.putalpha(sh.filter(ImageFilter.GaussianBlur(7)))
    im.alpha_composite(ramka(W-2*PAD+4, H-2*PAD+4), (PAD-2, PAD-2)); t = tytul(W-2*PAD-14); a = t.getchannel("A")
    if k < 1: t = ImageEnhance.Brightness(ImageEnhance.Color(t).enhance(.35)).enhance(.55); t.putalpha(a)
    im.alpha_composite(t, (PAD+7, PAD+6)); img9(s, pre, im, sd, top)
for n, col in (("decoration-maximized-center", "#4a1e0a"), ("decoration-maximized-inactive-center", "#1c1a19")): s.add(f'<rect id="{n}" x="0" y="{s.y}" width="32" height="32" fill="{col}"/>'); s.y += 36
save(s, A / "decoration.svg")
rc = (A / "SmoczaStalrc").read_text()
for a, b in {"ActiveTextColor": "250,232,208", "InactiveTextColor": "140,130,120", "BorderLeft": 5, "BorderRight": 5, "BorderBottom": 5, "TitleEdgeTop": 7, "TitleEdgeBottom": 6, "TitleHeight": 20, "TitleEdgeLeft": 26, "TitleEdgeRight": 25, "ButtonWidth": 18, "ButtonHeight": 18, "ButtonSpacing": 2, "ButtonMarginTop": 1}.items(): rc = re.sub(rf"(?m)^{a}=.*$", f"{a}={b}", rc)
(A / "SmoczaStalrc").write_text(rc)
X = op("Ekwipunek.jpg").crop((303, 18, 321, 36)); pusty = X.copy(); ImageDraw.Draw(pusty).rectangle((3, 3, 14, 14), fill="#3a3a3a")
G = {"minimize": [(5, 12, 12, 12), (5, 11, 12, 11)], "maximize": [(5, 5, 12, 5), (5, 6, 12, 6), (5, 12, 12, 12), (5, 5, 5, 12), (12, 5, 12, 12)], "restore": [(7, 4, 13, 4), (13, 4, 13, 10), (4, 7, 10, 7), (4, 13, 10, 13), (4, 7, 4, 13), (10, 7, 10, 13)], "keepabove": [(5, 10, 8, 6), (9, 6, 12, 10)], "keepbelow": [(5, 7, 8, 11), (9, 11, 12, 7)], "alldesktops": [(8, 5, 12, 9), (12, 9, 8, 13), (8, 13, 4, 9), (4, 9, 8, 5)], "help": [(6, 6, 11, 6), (11, 6, 11, 9), (11, 9, 8, 9), (8, 9, 8, 11), (8, 13, 8, 13)]}
for n in ["close", *G]:
    b = X.copy() if n == "close" else pusty.copy(); d = ImageDraw.Draw(b); [d.line(l_, fill="#f0f0f0") for l_ in G.get(n, [])]; s = Svg(); x = 0
    for st, k in (("active", 1), ("hover", 1.45), ("pressed", .65), ("inactive", .6), ("deactivated", .4)): el(s, f"{st}-center", ImageEnhance.Brightness(b).enhance(k), x, 0); x += 22
    s.y, s.w = 18, x; save(s, A / f"{n}.svg")
# ---- grafiki dla widzetow
PN, SZ_ = op("Pasek_Narzędzi.png"), op("SzeptwGrze.jpg"); EG, ST_ = op("Ekwipunek_Góra.png"), op("Okno_Statusu_w_grze.jpg"); C1 = op("Czat1.png")
D = {}
D["ramka"] = F0; D["tytul"] = tytul(96); D["slot"] = SLOT; D["slot-jasny"] = kol(SLOT, 1.8, "#ffd98a"); D["przycisk"] = N; D["przycisk-jasny"] = przycisk("#8c7a70", "#d8c8bc", "#3a302a"); D["zamknij"] = X
D["hp"], D["sp"], D["st"] = op("Hpbar.png"), op("Manapasek.png"), op("Pasek_staminy.png"); D["kula1"] = PN.crop((160, 58, 184, 82)); D["kula0"] = SZ_.crop((239, 761, 263, 785))
for i, n in enumerate(("postac", "ekwipunek", "znajomi", "system")): D["b-" + n] = SZ_.crop((883 + 34*i, 758, 915 + 34*i, 790))
D["lv"], D["exp"] = ST_.crop((23, 58, 49, 77)), ST_.crop((140, 58, 166, 77)); D["enter"], D["log"] = C1.crop((527, 137, 547, 155)), C1.crop((577, 137, 597, 155)); D["portret"] = ST_.crop((6, 3, 56, 53))
# moneta w pierscieniu: strzalka z opisu zakrywa prawa polowe, wiec pierscien odbijam z lewej
q = PN.crop((5, 44, 28, 89)); mo = Image.new("RGBA", (46, 45)); mo.paste(q, (0, 0)); mo.paste(q.transpose(Image.FLIP_LEFT_RIGHT), (23, 0)); y = Image.open(R / "wiki/Moneta.png").convert("RGBA"); y = y.crop(y.getbbox()); mo.alpha_composite(y, (23 - y.width//2, 23 - y.height//2)); D["moneta"] = mo
# lalka ekwipunku bez numerkow z opisu
l_ = EG.crop((8, 30, 163, 216)); wz = EG.crop((118, 130, 160, 158)); ox, oy = 8, 30
for yy in range(160, 214, 28): l_.paste(wz.crop((0, 0, 42, min(28, 214-yy))), (118-ox, yy-oy))
ImageDraw.Draw(l_).rectangle((0, 0, 154, 185), outline="#6a625c"); 
q = l_.load()  # przygas resztki sylwetki miedzy slotami
for x in range(1, 154):
    for y_ in range(1, 185):
        r, g, b, a = q[x, y_]
        if max(r, g, b) > 92: q[x, y_] = (60, 48, 44, a)
CX = {29: (50, 82, 113, 154, 192), 65: (50, 82, 113, 154, 192), 101: (50, 82, 113, 154, 192), 141: (50, 82, 113)}
for cx, ys in CX.items():
    for cy in ys: l_.alpha_composite(SLOT, (cx-16-ox, cy-16-oy))
# czysta sylwetka i cienie sprzetu ze zrzutu klienta (en-wiki: User_Interface.png), uklad 5 rzedow jak w klasycznym oknie
ui = op("User_Interface.png"); nw = ui.crop((1518, 406, 1671, 541)); w0 = nw.copy()
for y_ in range(46, 66): nw.paste(w0.crop((4, 40 + (y_ - 46) % 5, 36, 41 + (y_ - 46) % 5)), (4, y_))  # numerek opisu na mieczu
kom = lambda src, x, y_: src.crop((x - 16, y_ - 16, x + 16, y_ + 16))
l_.paste(nw.crop((2, 2, 151, 100)), (3, 3)); l_.paste(kom(nw, 57, 116), (57 - 16, 124 - 16)); l_.paste(kom(nw, 20, 116), (57 - 16, 162 - 16)); l_.paste(kom(nw, 93, 116), (93 - 16, 124 - 16))
for x in (21, 93): l_.paste(ui.crop((1522, 551, 1554, 583)), (x - 16, 162 - 16))
l_.paste(EG.crop((124, 178, 156, 209)), (124 - ox, 178 - oy))
D["lalka"] = l_
for k in ("hp", "sp", "st"):  # pusty pasek: te same koncowki, ciemny srodek
    im = D[k].copy(); w, h = im.size; mid = im.crop((5, 2, w-5, h-2)); mid = ImageEnhance.Brightness(ImageEnhance.Color(mid).enhance(.5)).enhance(.22); mid.putalpha(255); im.paste(mid, (5, 2)); D[k + "0"] = im
pr = D["portret"].copy(); ImageDraw.Draw(pr).rectangle((5, 5, 44, 44), fill=(0, 0, 0, 0)); D["portret-ramka"] = pr
z1 = Image.open(R / "wiki/Zwój_Błogosławieństwa.png").convert("RGBA"); z1 = z1.crop(z1.getbbox()); D["zwoj"] = z1; D["zwoj-ok"] = ImageEnhance.Brightness(ImageEnhance.Color(z1).enhance(.1)).enhance(.6)
D["yang"] = Image.open(R / "wiki/Yang.jpg").convert("RGBA")
for d in sorted((R / "plasmoid").glob("org.smoczastal.*")):
    ui = d / "contents/ui"; shutil.rmtree(ui / "m2", ignore_errors=True); (ui / "m2").mkdir(); q = (ui / "main.qml").read_text(); [im.save(ui / f"m2/{k}.png") for k, im in D.items()]
    for f_ in (R / "wspolne").glob("*.qml"): shutil.copy(f_, ui)
    if "skille/" in q:
        (ui / "m2/skille").mkdir()
        for n in set(re.findall(r'\{ i: "([^"]+)", n:', q)):
            e = next((R / "wiki").glob(n + ".*")); Image.open(e).convert("RGBA").save(ui / f"m2/skille/{n}.png")
print("lalka", l_.size, "sloty", [(cx-ox, cy-oy) for cx, ys in CX.items() for cy in ys])
# ---- minimapa: ramka z przyciskami ze zrzutu klienta, w srodku mapa Yongan (M1)
mk = op("SzeptwGrze.jpg").crop((885, 22, 1027, 184)); ma = Image.new("L", (142*4, 162*4)); md = ImageDraw.Draw(ma); kolo = lambda x, y_, r, f_: md.ellipse([(x-r)*4, (y_-r)*4, (x+r)*4, (y_+r)*4], fill=f_)
kolo(73.5, 69.5, 64.5, 255); kolo(73.5, 69.5, 56.5, 0); [kolo(x, y_, r, 255) for x, y_, r in ((25.7, 21.7, 12), (126.5, 17.7, 14), (128.7, 112.3, 11.5), (114.3, 126, 11.5))]
mk.putalpha(ma.resize((142, 162), Image.LANCZOS)); MMD = R / "plasmoid/org.smoczastal.minimapa/contents/ui/m2"; mk.save(MMD / "mm-ramka.png")
yo = op("Yongan-mapa.png").convert("RGB"); b_ = min(yo.size) * 0.46; cx_, cy_ = yo.width * 0.62, yo.height * 0.45; yo = ImageEnhance.Brightness(yo.crop((round(cx_-b_/2), round(cy_-b_/2), round(cx_+b_/2), round(cy_+b_/2))).resize((236, 236), Image.LANCZOS)).enhance(1.15).convert("RGBA")
mo_ = Image.new("L", (944, 944)); ImageDraw.Draw(mo_).ellipse([4, 4, 940, 940], fill=255); yo.putalpha(mo_.resize((236, 236), Image.LANCZOS)); yo.save(MMD / "mm-mapa.png")
sz_ = Image.new("RGBA", (13, 14)); sd_ = op("SzeptwGrze.jpg").crop((885 + 67, 22 + 63, 885 + 80, 22 + 77)); [sz_.putpixel((x, y_), sd_.getpixel((x, y_))[:3] + (255,)) for x in range(13) for y_ in range(14) if sum(sd_.getpixel((x, y_))[:3]) > 470]
sz_.save(MMD / "mm-strzalka.png")
# ---- okno Postaci: oryginalne ikonki statystyk, zakladek i uchwyt; przelaczniki to stare przedmioty
SD = R / "plasmoid/org.smoczastal.ekwipunek/contents/ui/m2/stat"; SD.mkdir(exist_ok=True)
for n_, (x, y_) in {"wit": (34.5, 157), "int": (34.5, 188), "sil": (34.5, 219), "zr": (34.5, 250), "pz": (132, 157), "pm": (132, 188), "atak": (132, 219), "obrona": (132, 250), "ruch": (34.5, 284), "szybkosc": (34.5, 315), "magia": (34.5, 346), "matak": (132, 284), "mobrona": (132, 315), "uniki": (132, 346)}.items(): ST_.crop((round(x-12), round(y_-12), round(x+12), round(y_+12))).save(SD / f"{n_}.png")
for i_, x in enumerate((32, 94, 157, 218)): ST_.crop((x-17, 371, x+17, 395)).save(SD / f"karta{i_}.png")
ST_.crop((243, 119, 250, 221)).save(SD / "uchwyt.png")
for n_ in ("Ząb_dzika", "Trzecia_Ręka", "Pajęcza_sieć", "Marmur_Rybaka", "Zielona_mikstura(d)"): Image.open(sorted((R / "wiki").glob(glob_esc(n_) + ".*"), key=lambda p_: p_.suffix != ".png")[0]).convert("RGBA").save(SD.parent / f"skille/{n_}.png")
# dzwiek i mikrofon: zwykle ikonki systemowe w kremowym kolorze napisow (w grze nic nie pasuje); -0 = wyciszone
for n_, p_ in (("dzwiek", "audio-volume"), ("mikrofon", "microphone-sensitivity")):
    for st_, k_ in (("1", "high"), ("0", "muted")):
        zr_ = next((x for x in (pathlib.Path(f"/usr/share/icons/{m_}/status/24/{p_}-{k_}.svg") for m_ in ("breeze-dark", "breeze")) if x.is_file()), None)
        if zr_: (SD.parent / f"skille/{n_}-{st_}.svg").write_text(re.sub(r"\.ColorScheme-Text ?\{[^}]*\}", ".ColorScheme-Text { color: #f0dfc0; }", zr_.read_text()))
# ---- ekwipunek: ktory program jest jakim sprzetem (surowe, wysokie grafiki z gry)
import json
PJ = json.load(open(R / "przedmioty.json")); TYP = {"bron": "Miecz|Ostrze", "zbroja": "Zbroja", "helm": "Hełm", "tarcza": "Tarcza", "bransoleta": "Bransoleta", "buty": "Buty|Kozaki", "naszyjnik": "Naszyjnik", "kolczyki": "Kolczyki", "pas": "^Pas_", "pierscien": "Pierścień"}
eq = R / "plasmoid/org.smoczastal.ekwipunek/contents/ui"; (eq / "m2/eq").mkdir(); ty = {}
for ik, g in PJ.items():
    t_ = next((t for t, q in TYP.items() if re.search(q, g)), None)
    if t_:
        im = Image.open(next((R / "wiki").glob(glob_esc(g) + ".*"))).convert("RGBA"); im.crop(im.getbbox()).save(eq / f"m2/eq/{ik}.png"); ty[ik] = t_
# kolejnosc w plecaku: najpierw programy doinstalowane, potem przedmioty rodzajami
RODZ = ["Skrzyni|Szkatu|Sakiew|Pudeł|Przesył|Tobół", "Księg|Podręcz|Pamiętnik$|Dokument|Sztuka_|Przewodnik|[Dd]oktryna|Wytwarz|Weiliao|Opaska|Misje", "Zwój|Zwoj|Strona|Rada_|List|Notatka|Mapa|Instr|Amulet_Karmy|Kupon", "Klucz|Kilof|Młot|Grot|Igła|Wykrywacz|Flet|Wstęga|Szpon|Maska|Ręka|[Ss]ieć|Szkło", "Kamień|Perła|Kryszta|Kula|Oko|Klejnot|Glina|Kość|Język|Łuska|Marmur|Małż|Futro", "[Mm]ikstur|Eliksir|farba|Butelka|Grzaniec|Wzmocnienie|Zaczarowanie|Żywica|Petardy|Piasek|Grzyb|Dynia|Kwiat|grzywa", "Miecz|Ostrze|Zbroja|Hełm|Tarcza|Bransoleta|Buty|Kozaki|Naszyjnik|Kolczyki|^Pas_|Pierścień|[Dd]zwon"]
kolej = {ik: next((i + 1 for i, q in enumerate(RODZ) if re.search(q, g)), 9) for ik, g in PJ.items()}
K1 = "org.gnome.Loupe gwenview kolourpaint kcolorchooser org.kde.kontrast kamoso kimagemapeditor kmag elisa juk kasts alligator dragonplayer org.kde.tokodon kmouth org.kde.kget krdc krfb preferences-desktop-emoticons org.kde.qrca preferences-system-bluetooth".split()
K2 = "okular org.gnome.Papers kate kwrite org.gnome.TextEditor ark org.kde.dolphin org.gnome.Nautilus kfind accessories-calculator org.gnome.Calculator org.gnome.clocks ktimer org.gnome.Characters accessories-character-map org.gnome.font-viewer kompare lokalize umbrello okteta kapptemplate kuiviewer gvim".split()
kat = {ik: 1 if ik in K1 else 2 if ik in K2 or ik.startswith("libreoffice") else 3 for ik in PJ}
(eq / "Typy.js").write_text(".pragma library\nvar typy = " + json.dumps(ty) + ";\nvar kolejnosc = " + json.dumps(kolej) + ";\nvar kategoria = " + json.dumps(kat) + ";\n")
# ---- logowanie i splash: te same nazwy ramek, tekstury z gry
def ramka_svg(im): return f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="64" height="64" viewBox="0 0 64 64"><image width="64" height="64" xlink:href="{uri(im)}"/></svg>'
def plyta(fill, hi, lo, tex=None):
    o = Image.new("RGBA", (64, 64), "#0a0908"); d = ImageDraw.Draw(o); d.rectangle((1, 1, 62, 62), fill=lo); d.rectangle((1, 1, 61, 61), fill=hi); d.rectangle((2, 2, 61, 61), fill=fill)
    if tex: o.paste(tile(tex, 60, 60), (2, 2))
    return o
pf = ramka(64, 64); ImageDraw.Draw(pf).rectangle((6, 6, 57, 57), fill=(0, 0, 0, 0)); czer = TS.crop((0, 4, 32, 19))
L_ = {"frame": ramka(64, 64), "portrait": pf, "field": plyta("#000000", "#6a625c", "#6a625c"), "field-focus": plyta("#0c0806", "#ffd98a", "#ffd98a"), "btn": plyta("#5a200a", "#b8a898", "#5a4a40", czer), "btn-hover": plyta("#8a3a14", "#ffd98a", "#8a6430", ImageEnhance.Brightness(czer).enhance(1.6)),
      "slot": plyta("#0c0b0a", "#6a5844", "#6a5844"), "slot-hover": plyta("#3a1a0c", "#ffd98a", "#ffd98a")}
for d in (R / "splash/SmoczaStal/contents/splash/img",):
    for k, im in L_.items(): (d / f"{k}.svg").write_text(ramka_svg(im))
# ---- okno wyboru konta i kanalu: ekran logowania i blokady
cz = op("Czat2.jpg").crop((0, 0, 11, 11)); q_ = cz.load()  # naroze okna klienta (okno szeptu)
for x in range(11):
    for y_ in range(11):
        if x > 1 and y_ > 1 and max(q_[x, y_][:3]) < 60: q_[x, y_] = (0, 0, 0, 0)
D["naroze"] = cz
wz_ = R / "prywatne/wzor-logowania.webp"
if wz_.exists():  # meander z wlasnego zrzutu klienta
    ps = Image.open(wz_).convert("RGB").crop((0, 0, 980, 50))
else:  # w paczce: zloty szlak z flagi Shinsoo (wiki)
    sz = op("Empireshinsoo.png").convert("RGB").crop((0, 2, 256, 15)); ps = Image.new("RGB", (256, 50), "#0a0908"); ps.paste(ImageEnhance.Brightness(sz).enhance(.35), (0, 16)); ps.paste(sz.resize((256, 9), Image.LANCZOS), (0, 41))
D["pas"] = ps.resize((round(ps.width*56/50), 56), Image.LANCZOS)
WY = R / "splash/SmoczaStal/contents/logout"; shutil.rmtree(WY / "m2", ignore_errors=True); (WY / "m2").mkdir()
for k in ("ramka", "tytul", "portret-ramka"): D[k].save(WY / f"m2/{k}.png")
for f_ in ("wspolne/Okno.qml", "wspolne/Napis.qml", "wspolne/Poziom.qml", "wspolne/logowanie/Guzik.qml"): shutil.copy(R / f_, WY)
# paski postepu Plasmy (dymki glosnosci i jasnosci, bateria) = pasek HP z gry
s = Svg()
for n_, k in (("bar-inactive", "hp0"), ("bar-active", "hp")): img9(s, n_, D[k].crop((0, 0, D[k].width, 13)), 6, 6, 6, 6)
s.add(f'<rect id="hint-bar-size" x="150" y="{s.y}" width="13" height="13" fill="#0f0"/>'); s.y += 16; save(s, P / "widgets/bar_meter_horizontal.svg")
for d in (R / "sddm/smocza-stal", R / "blokada/org.smoczastal.blokada/contents/lockscreen"):
    shutil.rmtree(d / "m2", ignore_errors=True); (d / "m2").mkdir(parents=True)
    for k in "naroze pas portret-ramka".split(): D[k].save(d / f"m2/{k}.png")
    for f_ in ("Okno", "Napis"): shutil.copy(R / f"wspolne/{f_}.qml", d)
    for f_ in (R / "wspolne/logowanie").glob("*.qml"): shutil.copy(f_, d)
