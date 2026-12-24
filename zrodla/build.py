#!/usr/bin/env python3
"""Generator motywu Smocza Stal: Plasma, Aurorae, kolory, ramki QML."""
import json, os, pathlib, shutil
R = pathlib.Path(__file__).resolve().parent
O = R / "out"
shutil.rmtree(O, ignore_errors=True)

DEFS = '''<defs>
<linearGradient id="gold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f3d797"/><stop offset=".5" stop-color="#b98a45"/><stop offset="1" stop-color="#6e4b22"/></linearGradient>
<linearGradient id="gold2" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ffe9b4"/><stop offset=".45" stop-color="#c99a50"/><stop offset="1" stop-color="#6a4720"/></linearGradient>
<linearGradient id="gem" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#ff7a5c"/><stop offset=".5" stop-color="#b21d18"/><stop offset="1" stop-color="#4d0908"/></linearGradient>
<linearGradient id="tit" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5c1d15"/><stop offset="1" stop-color="#240c09"/></linearGradient>
<linearGradient id="tit0" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2f2720"/><stop offset="1" stop-color="#17120e"/></linearGradient>
<linearGradient id="hp" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff6a4d"/><stop offset=".45" stop-color="#c21f17"/><stop offset="1" stop-color="#5d0a08"/></linearGradient>
<linearGradient id="shE" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#000" stop-opacity="0"/><stop offset=".6" stop-color="#000" stop-opacity=".18"/><stop offset="1" stop-color="#000" stop-opacity=".5"/></linearGradient>
<radialGradient id="shC" cx="1" cy="1" r="1"><stop offset="0" stop-color="#000" stop-opacity=".5"/><stop offset=".4" stop-color="#000" stop-opacity=".18"/><stop offset="1" stop-color="#000" stop-opacity="0"/></radialGradient>
</defs>'''

class Svg:
    """Rozklada kolejne ramki 9-polowe jedna pod druga."""
    def __init__(s): s.b, s.y, s.w = [], 0, 200
    def add(s, x): s.b.append(x)
    def nine(s, prefix, m, corner, edge, center, c=32):
        """corner(m) i edge(c,m) rysuja lewy gorny rog i gorna krawedz; reszta to odbicia."""
        p = prefix + "-" if prefix else ""
        L = m + c + m; y = s.y
        inv = lambda w, h: f'<rect width="{w}" height="{h}" fill="#000" fill-opacity="0.004"/>'
        C, E = inv(m, m) + corner, inv(c, m) + edge
        for n, tr, body in [
            ("topleft", f"translate(0 {y})", C), ("topright", f"translate({L} {y}) scale(-1 1)", C),
            ("bottomleft", f"translate(0 {y+L}) scale(1 -1)", C), ("bottomright", f"translate({L} {y+L}) scale(-1 -1)", C),
            ("top", f"translate({m} {y})", E), ("bottom", f"translate({m} {y+L}) scale(1 -1)", E),
            ("left", f"matrix(0 1 1 0 0 {y+m})", E), ("right", f"matrix(0 1 -1 0 {L} {y+m})", E)]:
            s.add(f'<g id="{p}{n}"><g transform="{tr}">{body}</g></g>')
        s.add(f'<g id="{p}center"><rect x="{m}" y="{y+m}" width="{c}" height="{c}" {center}/></g>')
        s.y += L + 6
    def hints(s, prefix, t, r=None, b=None, l=None, kind="margin"):
        r = t if r is None else r; b = t if b is None else b; l = r if l is None else l
        p = prefix + "-" if prefix else ""
        for i, (n, w, h) in enumerate([("top", 4, t), ("bottom", 4, b), ("left", l, 4), ("right", r, 4)]):
            s.add(f'<rect id="{p}hint-{n}-{kind}" x="{120+i*20}" y="{s.y}" width="{w}" height="{h}" fill="#0f0"/>')
        s.y += 22
    def flag(s, n): s.add(f'<rect id="{n}" x="180" y="{s.y}" width="5" height="5" fill="#f0f"/>'); s.y += 8
    def shadow(s, p):
        s.nine("shadow", p, f'<rect width="{p}" height="{p}" fill="url(#shC)"/>', f'<rect width="32" height="{p}" fill="url(#shE)"/>', 'fill="#000" fill-opacity="0"')
        s.hints("shadow", p)
    def save(s, path):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{s.w}" height="{s.y}" viewBox="0 0 {s.w} {s.y}">{DEFS}{"".join(s.b)}</svg>')

def bands(m, bs, fill, c=32, extra=""):
    """bs: [(grubosc, kolor)] od zewnatrz. Zwraca (rog, krawedz)."""
    co = ed = ""; d = 0
    for t, col in bs:
        e = d + t
        co += f'<path d="M{d} {d}H{m}V{e}H{e}V{m}H{d}Z" fill="{col}"/>'
        ed += f'<rect y="{d}" width="{c}" height="{t}" fill="{col}"/>'; d = e
    co += f'<rect x="{d}" y="{d}" width="{m-d}" height="{m-d}" {fill}/>'
    ed += f'<rect y="{d}" width="{c}" height="{m-d}" {fill}/>'
    return co + extra, ed

f = lambda col, a=1: f'fill="{col}" fill-opacity="{a}"'
# okucie narozne ze szlifowanym kamieniem
ORN = ('<g transform="translate(.5 .5)"><path d="M0 0H19L15 4.5H9L7.5 7.5L4.5 9V15L0 19Z" fill="url(#gold2)" stroke="#120b06" stroke-width=".8"/>'
       '<path d="M6 2.2L9.6 6L6 9.8L2.4 6Z" fill="url(#gem)" stroke="#2a0f08" stroke-width=".8"/><path d="M6 3.4L7.6 5.4L6 5.6L4.6 5.2Z" fill="#ffc9b4" fill-opacity=".7"/></g>')
ORN_S = '<path transform="translate(.5 .5)" d="M0 0H11L8 3.4H3.4V8L0 11Z" fill="url(#gold2)" stroke="#120b06" stroke-width=".7"/>'
FR = [(1, "#0a0705"), (2, "url(#gold)"), (1, "#0a0705"), (1, "#4a3520")]
BG = "#17110d"

P = O / "plasma/SmoczaStal"
def framed(alpha, m=20, orn=ORN, margin=10, shadow=16, mask=True, thick=None):
    s = Svg(); c, e = bands(m, FR, f(BG, alpha), extra=orn)
    s.nine("", m, c, e, f(BG, alpha)); s.hints("", margin)
    if thick is not None: s.hints("thick", thick)
    if mask:
        r = f'<rect width="{m}" height="{m}"/>'; s.nine("mask", m, r, f'<rect width="32" height="{m}"/>', 'fill="#000"')
    if shadow: s.shadow(shadow)
    s.flag("hint-stretch-borders"); return s

for sub, a in (("", .93), ("translucent", .86), ("solid", 1), ("opaque", 1)):
    b = P / sub if sub else P
    framed(a).save(b / "dialogs/background.svg")
    framed(a, margin=12, shadow=0).save(b / "widgets/background.svg")
    framed(a, margin=5, thick=7).save(b / "widgets/panel-background.svg")
    framed(a, m=12, orn=ORN_S, margin=7, shadow=8).save(b / "widgets/tooltip.svg")

def slot(border, fill, a, m=6, glow=None):
    bs = [(1, "#080504"), (1, border)] + ([(1, glow)] if glow else [(1, "#050302")])
    return (m, *bands(m, bs, f(fill, a)), f(fill, a))

# taskbar = sloty umiejetnosci
s = Svg()
for n, a in {"normal": ("#5d452a", "#0d0907", .7), "minimized": ("#3b2d1e", "#0d0907", .45), "hover": ("#f0cd86", "#4a3218", .75, 6, "#8a6430"),
             "focus": ("#dba955", "#5a1812", .85, 6, "#7a5226"), "attention": ("#ff6a4d", "#8c1a14", .9, 6, "#c0392b"), "progress": ("#7fb2e6", "#1b4a7d", .8)}.items():
    s.nine(n, *slot(*a))
s.hints("normal", 5)
for i, n in enumerate(("top", "bottom", "left", "right")):
    x = i * 14; s.add(f'<path id="group-expander-{n}" d="M{x+4} {s.y}l4 4l-4 4l-4 -4z" fill="url(#gold2)" stroke="#120b06" stroke-width=".6"/>')
s.y += 12; s.flag("hint-stretch-borders"); s.save(P / "widgets/tasks.svg")

s = Svg()
E0 = (6, "", "", 'fill="#000" fill-opacity="0"')
for n, a, mg in [("normal", slot("#8a673a", "#3a2719", 1), 6), ("hover", slot("#f0cd86", "#5a3c20", 0, glow="#a87b3c"), 1), ("pressed", slot("#dba955", "#5a1812", 1), 6),
                 ("focus", slot("#dba955", "#000", 0), 1), ("shadow", E0, 1), ("toolbutton-hover", slot("#a87b3c", "#4a3218", .55), 6),
                 ("toolbutton-focus", slot("#dba955", "#000", 0), 6), ("toolbutton-pressed", slot("#dba955", "#5a1812", .85), 6)]:
    s.nine(n, *a); s.hints(n, mg)
s.flag("hint-stretch-borders"); s.save(P / "widgets/button.svg")

s = Svg()
s.nine("normal", *E0)
for n, a in {"hover": ("#a87b3c", "#4a3218", .55), "selected": ("#dba955", "#5a1812", .8), "selected+hover": ("#f0cd86", "#74211a", .85)}.items(): s.nine(n, *slot(*a, m=5))
s.flag("hint-stretch-borders"); s.save(P / "widgets/viewitem.svg")

# naglowki okienek: ciemna czerwien ze zlota linia
s = Svg(); m, c = 6, 32
for n, lines in (("header", "bottom"), ("footer", "top")):
    y = s.y; F = f("#4a1610", .6)
    for r, (ry, rh) in {"top": (0, m), "": (m, c), "bottom": (m + c, m)}.items():
        for k, (cx, cw) in {"left": (0, m), "": (m, c), "right": (m + c, m)}.items():
            nm = (r + k) or "center"; g = f'<rect x="{cx}" y="{y+ry}" width="{cw}" height="{rh}" {F}/>'
            if r == lines:
                ly = y + ry + (rh - 2 if lines == "bottom" else 0)
                g += f'<rect x="{cx}" y="{ly}" width="{cw}" height="1" fill="#b98a45"/><rect x="{cx}" y="{ly+1}" width="{cw}" height="1" fill="#0a0705"/>'
            s.add(f'<g id="{n}-{nm}">{g}</g>')
    s.y += 50
s.hints("", 6); s.flag("hint-stretch-borders"); s.save(P / "widgets/plasmoidheading.svg")

s = Svg()
s.nine("bar-inactive", 4, *bands(4, [(1, "#080504"), (1, "#6e4b22")], f("#0a0705")), f("#0a0705"))
s.nine("bar-active", 4, *bands(4, [(1, "#080504"), (1, "#e8583f")], f("#b3211a")), f("#b3211a"))
s.add(f'<rect id="hint-bar-size" x="150" y="{s.y}" width="10" height="10" fill="#0f0"/>'); s.y += 12
s.flag("hint-stretch-borders"); s.save(P / "widgets/bar_meter_horizontal.svg")

(P / "metadata.json").write_text(json.dumps({"KPlugin": {"Id": "SmoczaStal", "Name": "Smocza Stal", "Description": "Interfejs w klimacie MMORPG: brąz, złoto i krwawa czerwień", "Version": "1.0", "License": "GPL-3.0", "Authors": [{"Name": "SmoczaStal"}]}, "X-Plasma-API": "5.0"}, ensure_ascii=False, indent=1))
(P / "plasmarc").write_text("[ContrastEffect]\nenabled=true\ncontrast=0.9\nsaturation=1.2\n\n[AdaptiveTransparency]\nenabled=true\n")

# ---- kolory
def colset(bg, alt, fg="232,218,190"):
    return f"""BackgroundAlternate={alt}
BackgroundNormal={bg}
DecorationFocus=201,154,80
DecorationHover=232,190,116
ForegroundActive=243,205,130
ForegroundInactive=158,140,112
ForegroundLink=226,172,92
ForegroundNegative=235,92,72
ForegroundNeutral=236,160,62
ForegroundNormal={fg}
ForegroundPositive=140,190,92
ForegroundVisited=186,142,170
"""
cs = "[ColorEffects:Disabled]\nColor=40,32,26\nColorAmount=0\nColorEffect=0\nContrastAmount=0.65\nContrastEffect=1\nIntensityAmount=0.1\nIntensityEffect=2\n\n[ColorEffects:Inactive]\nChangeSelectionColor=true\nColor=80,66,50\nColorAmount=0.025\nColorEffect=2\nContrastAmount=0.1\nContrastEffect=2\nEnable=false\nIntensityAmount=0\nIntensityEffect=0\n\n"
for n, a in {"Button": ("56,40,27", "70,50,33"), "Complementary": ("20,15,11", "30,22,16"), "Header": ("38,22,16", "30,21,15"), "Header][Inactive": ("28,21,16", "24,18,14"),
             "Selection": ("126,30,22", "104,24,18", "255,238,206"), "Tooltip": ("26,19,14", "36,26,19"), "View": ("20,15,12", "27,20,16"), "Window": ("30,23,18", "38,29,22")}.items():
    cs += f"[Colors:{n}]\n{colset(*a)}\n"
cs += "[General]\nColorScheme=SmoczaStal\nName=Smocza Stal\nshadeSortColumn=true\n\n[KDE]\ncontrast=4\n\n[WM]\nactiveBackground=60,22,16\nactiveBlend=243,205,130\nactiveForeground=243,215,151\ninactiveBackground=30,23,18\ninactiveBlend=110,94,72\ninactiveForeground=150,132,104\n"
(O / "colors").mkdir(parents=True); (O / "colors/SmoczaStal.colors").write_text(cs); (P / "colors").write_text(cs)

# ---- ramki okien (Aurorae)
A = O / "aurorae/SmoczaStal"; PAD, H, M = 18, 30, 26
s = Svg()
for pre, tit, gold, orn in (("decoration", "url(#tit)", "url(#gold)", ORN), ("decoration-inactive", "url(#tit0)", "#4f3c26", "")):
    y = s.y; m = PAD + M; hT = PAD + H; c = 32
    W = m + c + m
    def grp(n, x, yy, w, h, body): s.add(f'<g id="{pre}-{n}"><g transform="translate({x} {yy})"><rect width="{w}" height="{h}" fill="#000" fill-opacity="0.004"/>{body}</g></g>')
    def frame(w, h, side):  # gorny rog / krawedz w ukladzie lewym
        q = PAD if side else 0
        b = f'<rect x="{q}" y="{PAD}" width="{w-q}" height="{h-PAD}" fill="{tit}"/>'
        b += f'<rect x="{q}" y="{PAD}" width="{w-q}" height="1" fill="#0a0705"/><rect x="{q}" y="{PAD+1}" width="{w-q}" height="2" fill="{gold}"/><rect x="{q}" y="{PAD+3}" width="{w-q}" height="1" fill="#0a0705"/>'
        b += f'<rect x="{q}" y="{h-2}" width="{w-q}" height="1" fill="{gold if gold[0]=="#" else "#b98a45"}"/><rect x="{q}" y="{h-1}" width="{w-q}" height="1" fill="#0a0705"/>'
        if side:
            b += f'<rect x="{PAD}" y="{PAD}" width="1" height="{h-PAD}" fill="#0a0705"/><rect x="{PAD+1}" y="{PAD+1}" width="2" height="{h-PAD-1}" fill="{"#b98a45" if orn else gold}"/><rect x="{PAD+3}" y="{PAD+3}" width="1" height="{h-PAD-3}" fill="#0a0705"/>'
            b += f'<rect width="{PAD}" height="{PAD}" fill="url(#shC)"/><g transform="translate({PAD} 0)"><rect width="{w-PAD}" height="{PAD}" fill="url(#shE)"/></g><g transform="translate(0 {h}) rotate(-90)"><rect width="{h-PAD}" height="{PAD}" fill="url(#shE)"/></g>' + (f'<g transform="translate({PAD} {PAD})">{orn}</g>' if orn else "")
        else: b += f'<rect width="{w}" height="{PAD}" fill="url(#shE)"/>'
        return b
    grp("topleft", 0, y, m, hT, frame(m, hT, 1)); grp("top", m, y, c, hT, frame(c, hT, 0))
    s.add(f'<g id="{pre}-topright"><g transform="translate({W} {y}) scale(-1 1)"><rect width="{m}" height="{hT}" fill="#000" fill-opacity="0.004"/>{frame(m, hT, 1)}</g></g>')
    g1 = "#b98a45" if orn else gold; y2 = y + hT; hB = m
    side = f'<rect x="{PAD}" width="{m-PAD}" height="{c}" fill="#17110d"/><rect x="{PAD}" width="1" height="{c}" fill="#0a0705"/><rect x="{PAD+1}" width="2" height="{c}" fill="{g1}"/><rect x="{PAD+3}" width="1" height="{c}" fill="#0a0705"/><g transform="matrix(0 1 1 0 0 0)"><rect width="{c}" height="{PAD}" fill="url(#shE)"/></g>'
    s.add(f'<g id="{pre}-left"><g transform="translate(0 {y2})">{side}</g></g><g id="{pre}-right"><g transform="translate({W} {y2}) scale(-1 1)">{side}</g></g>')
    s.add(f'<rect id="{pre}-center" x="{m}" y="{y2}" width="{c}" height="{c}" fill="#17110d"/>')
    bc = f'<rect x="{PAD}" y="{PAD}" width="{m-PAD}" height="{m-PAD}" fill="#17110d"/><path d="M{PAD} {PAD}H{m}V{PAD+1}H{PAD+1}V{m}H{PAD}Z" fill="#0a0705"/><path d="M{PAD+1} {PAD+1}H{m}V{PAD+3}H{PAD+3}V{m}H{PAD+1}Z" fill="{g1}"/><path d="M{PAD+3} {PAD+3}H{m}V{PAD+4}H{PAD+4}V{m}H{PAD+3}Z" fill="#0a0705"/><rect width="{PAD}" height="{PAD}" fill="url(#shC)"/><g transform="translate({PAD} 0)"><rect width="{m-PAD}" height="{PAD}" fill="url(#shE)"/></g><g transform="matrix(0 1 1 0 0 {PAD})"><rect width="{m-PAD}" height="{PAD}" fill="url(#shE)"/></g>'
    be = f'<rect y="{PAD}" width="{c}" height="{m-PAD}" fill="#17110d"/><rect y="{PAD}" width="{c}" height="1" fill="#0a0705"/><rect y="{PAD+1}" width="{c}" height="2" fill="{g1}"/><rect y="{PAD+3}" width="{c}" height="1" fill="#0a0705"/><rect width="{c}" height="{PAD}" fill="url(#shE)"/>'
    yb = y2 + c + hB
    s.add(f'<g id="{pre}-bottomleft"><g transform="translate(0 {yb}) scale(1 -1)">{bc}</g></g><g id="{pre}-bottomright"><g transform="translate({W} {yb}) scale(-1 -1)">{bc}</g></g><g id="{pre}-bottom"><g transform="translate({m} {yb}) scale(1 -1)">{be}</g></g>')
    s.y = yb + 8
for n, col in (("decoration-maximized-center", "#3c1610"), ("decoration-maximized-inactive-center", "#1e1712")):
    s.add(f'<rect id="{n}" x="0" y="{s.y}" width="32" height="32" fill="{col}"/>'); s.y += 36
s.save(A / "decoration.svg")

GL = {"close": '<path d="M6.5 6.5L13.5 13.5M13.5 6.5L6.5 13.5" {}/>', "minimize": '<path d="M6 13H14" {}/>', "maximize": '<path d="M6.5 6.5H13.5V13.5H6.5Z" {}/>',
      "restore": '<path d="M8.5 8.5V6H14V11.5H11.5M6 8.5H11.5V14H6Z" {}/>', "keepabove": '<path d="M6 12L10 7.5L14 12" {}/>', "keepbelow": '<path d="M6 8L10 12.5L14 8" {}/>',
      "alldesktops": '<path d="M10 6L14 10L10 14L6 10Z" {}/>', "help": '<path d="M7.5 8C7.5 5.5 12.5 5.5 12.5 8C12.5 9.8 10 9.6 10 11.5M10 13.4V14.2" {}/>'}
for n, g in GL.items():
    x = 0; b = ""; red = n == "close"
    for st, bd, bg_, gl in (("active", "#b98a45", "#7a1d15" if red else "#33231a", "#f3d797"), ("hover", "#ffe0a0", "#c2281c" if red else "#6a4824", "#fff3d6"), ("pressed", "#dba955", "#3f0c08", "#f3d797"),
                        ("inactive", "#4f3c26", "#1c1510", "#8a7654"), ("deactivated", "#3a2d1e", "#17110d", "#54452f")):
        k = f'fill="none" stroke="{gl}" stroke-width="1.7" stroke-linecap="square"'
        b += f'<g id="{st}-center"><g transform="translate({x} 0)"><rect width="20" height="20" fill="#0a0705"/><rect x="1" y="1" width="18" height="18" fill="{bd}"/><rect x="2" y="2" width="16" height="16" fill="#0a0705"/><rect x="3" y="3" width="14" height="14" fill="{bg_}"/><rect x="3" y="3" width="14" height="5" fill="#fff" fill-opacity=".07"/>{g.format(k)}</g></g>'; x += 24
    (A / f"{n}.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{x}" height="20" viewBox="0 0 {x} 20">{b}</svg>')
(A / "SmoczaStalrc").write_text(f"""[General]
ActiveTextColor=243,215,151
InactiveTextColor=150,132,104
UseTextShadow=true
ActiveTextShadowColor=0,0,0,220
InactiveTextShadowColor=0,0,0,160
TextShadowOffsetX=1
TextShadowOffsetY=1
TitleAlignment=Center
TitleVerticalAlignment=Center
Animation=120
Shadow=true

[Layout]
BorderLeft=4
BorderRight=4
BorderBottom=4
TitleEdgeTop=5
TitleEdgeBottom=5
TitleEdgeLeft=22
TitleEdgeRight=22
TitleEdgeTopMaximized=4
TitleEdgeBottomMaximized=4
TitleEdgeLeftMaximized=6
TitleEdgeRightMaximized=6
TitleBorderLeft=6
TitleBorderRight=6
TitleHeight=20
ButtonWidth=20
ButtonHeight=20
ButtonSpacing=4
ButtonMarginTop=0
ExplicitButtonSpacer=8
PaddingTop={PAD}
PaddingBottom={PAD}
PaddingLeft={PAD}
PaddingRight={PAD}
""")
(A / "metadata.desktop").write_text("[Desktop Entry]\nName=Smocza Stal\nX-KDE-PluginInfo-Author=SmoczaStal\nX-KDE-PluginInfo-License=GPLv3\nX-KDE-PluginInfo-Name=SmoczaStal\nX-KDE-PluginInfo-Version=1.0\n")

# ---- ramki dla QML (logowanie, splash, pasek postaci)
def img(path, w, h, body):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{DEFS}{body}</svg>')
def full(m, bs, fill, orn="", L=64):
    c, _ = bands(m, bs, 'fill="none"', extra=""); d = sum(t for t, _ in bs); b = f'<rect width="{L}" height="{L}" {fill}/>'; q = 0
    for t, col in bs: b += f'<path fill-rule="evenodd" d="M{q} {q}H{L-q}V{L-q}H{q}ZM{q+t} {q+t}V{L-q-t}H{L-q-t}V{q+t}Z" fill="{col}"/>'; q += t
    for tr in ("", f"translate({L} 0) scale(-1 1)", f"translate(0 {L}) scale(1 -1)", f"translate({L} {L}) scale(-1 -1)"): b += f'<g transform="{tr}">{orn}</g>'
    return b
IMG = {"frame": full(20, FR, f(BG, .9), ORN), "portrait": full(20, FR, 'fill="none"', ORN), "field": full(6, [(1, "#080504"), (1, "#8a673a"), (1, "#050302")], f("#0b0806", .92)),
       "field-focus": full(6, [(1, "#080504"), (1, "#f0cd86"), (1, "#7a5226")], f("#140d09", .95)), "btn": full(6, [(1, "#080504"), (1, "url(#gold)"), (1, "#2a0b08")], 'fill="url(#tit)"', ORN_S),
       "btn-hover": full(6, [(1, "#080504"), (1, "#ffe0a0"), (1, "#a87b3c")], 'fill="url(#hp)"', ORN_S), "slot": full(6, [(1, "#080504"), (1, "#8a673a"), (1, "#050302")], f("#1a120d", .9)),
       "slot-hover": full(6, [(1, "#080504"), (1, "#f0cd86"), (1, "#8a6430")], f("#4a3218", .95))}
for d in (R / "splash/SmoczaStal/contents/splash/img",):
    for n, b in IMG.items(): img(d / f"{n}.svg", 64, 64, b)
print("ok")
