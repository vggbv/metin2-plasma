#!/usr/bin/env python3
"""Tapety i ekran ladowania Shinsoo z oryginalnych grafik (de/pl/fr wiki). Tylko kadrowanie, skalowanie i rozjasnienie."""
import pathlib, shutil
from PIL import Image, ImageFilter, ImageEnhance, ImageDraw
R = pathlib.Path(__file__).resolve().parent; U = R / "wiki/ui"; W, H = 1920, 1080
op = lambda n: Image.open(U / n).convert("RGB")
def skala(im, w, h): return im.resize((w, h), Image.LANCZOS).filter(ImageFilter.UnsharpMask(2.2, 70, 2))
def jasniej(im, g): return im.point([round(255 * (i / 255) ** g) for i in range(256)] * 3)
reich = skala(jasniej(op("Shinsoo-Reich.jpg").crop((28, 28, 996, 572)), .74), W, H); reich.save(R / "tapety/shinsoo-m1.png")
fl = Image.open(U / "Empireshinsoo.png").convert("RGB"); print("flaga", [fl.getpixel((128, y)) for y in range(0, 22, 2)])
def pas(w, k=2):  # zlocony szlak z brzegu flagi
    s = fl.crop((0, 0, 256, 15)).resize((256*k, 15*k), Image.LANCZOS); o = Image.new("RGB", (w, 15*k)); [o.paste(s, (x, 0)) for x in range(0, w, 256*k)]; return o
def panorama(nazwa, plik, g=1.0, tlo=None):
    p = jasniej(op(nazwa), g); h = round(W * p.height / p.width); p = skala(p, W, h); y = (H - h) // 2 - 40
    o = ImageEnhance.Brightness((tlo or p).resize((W, H)).filter(ImageFilter.GaussianBlur(26))).enhance(.34); b = pas(W)
    o.paste(p, (0, y)); o.paste(b, (0, y - b.height)); o.paste(b.transpose(Image.FLIP_TOP_BOTTOM), (0, y + h)); o.save(plik); return y, h
print("jayang", panorama("Jayang-Panorama.png", R / "tapety/shinsoo-m2.png", .9)); I = R / "splash/SmoczaStal/contents/splash/img"
print("yongan", panorama("Yongan-Panorama.jpg", I / "background.png", 1, reich)); fl.resize((256, 128)).save(I / "flaga.png")
for n in ("hp", "hp0", "ramka", "tytul"): shutil.copy(R / f"plasmoid/org.smoczastal.postac/contents/ui/m2/{n}.png", I)
