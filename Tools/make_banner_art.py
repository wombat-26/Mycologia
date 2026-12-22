# App Store header banner (3840 x 1646, 21:9) in the style of a tilted card wall:
# all 140 plates as small specimen cards, darkened towards the centre, with a title on top.
# Usage: python3 Tools/make_banner_art.py   -> fastlane/header-art/banner-<locale>.png
import os, sys, json, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
RES = os.path.join(ROOT, "Mycologia", "Resources")
OUT = os.path.join(ROOT, "fastlane", "header-art")
TEXTURE = os.path.join(ROOT, "Mycologia", "Assets.xcassets", "PaperTexture.imageset", "PaperTexture.jpg")
W, H = 3840, 1646
NY = "/System/Library/Fonts/NewYork.ttf"
NYI = "/System/Library/Fonts/NewYorkItalic.ttf"
BG = (30, 21, 15)
PAPER = (232, 221, 196)
INK = (62, 46, 32)
GOLD = (233, 186, 96)
CREAM = (246, 238, 222)

TEXT = {
    "de": ("Mycologia", "Historische Pilze", "140 handkolorierte Tafeln, 1847–1855  ·  Anna Maria Hussey & Frances Reed", "TAFEL"),
    "en": ("Mycologia", "Vintage Mushrooms", "140 hand-coloured plates, 1847–1855  ·  Anna Maria Hussey & Frances Reed", "PLATE"),
}

BASK = "/System/Library/Fonts/Supplemental/Baskerville.ttc"
STYLE = {"Regular": 0, "Bold": 1, "Italic": 2, "Semibold": 4}

def font(path, size, var="Regular"):
    # static Baskerville: the variable New York font loses crossbars and dashes in Pillow
    return ImageFont.truetype(BASK, size, index=STYLE["Italic" if path == NYI else var])

def roman(n):
    out = ""
    for v, s in ((50, "L"), (40, "XL"), (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I")):
        while n >= v: out += s; n -= v
    return out

def plates():
    items = []
    for name, prefix, series in (("plates.json", "Thumb", 1), ("plates2.json", "S2Thumb", 2)):
        for p in json.load(open(os.path.join(RES, name))):
            path = os.path.join(RES, "Thumbs", f"{prefix}{p['n']:02d}.jpg")
            if not os.path.exists(path):
                path = os.path.join(RES, "Thumbs", f"{prefix}{p['n']}.jpg")
            if os.path.exists(path):
                items.append((p, path, series))
    return items

CW, CH = 460, 430
def card(p, path, series, label, tex):
    c = Image.new("RGB", (CW, CH), PAPER)
    t = tex.crop((x := random.randint(0, tex.width - CW), y := random.randint(0, tex.height - CH), x + CW, y + CH))
    c = ImageChops.multiply(c, Image.blend(Image.new("RGB", (CW, CH), (255, 255, 255)), t, 0.5))
    im = Image.open(path).convert("RGB")
    im.thumbnail((CW - 56, CH - 128), Image.LANCZOS)
    c.paste(im, ((CW - im.width) // 2, 28 + (CH - 128 - im.height) // 2))
    d = ImageDraw.Draw(c)
    num = f"{label} {roman(p['n'])}" + ("  ·  II" if series == 2 else "")
    f1 = font(NY, 17, "Semibold"); f2 = font(NYI, 25)
    d.text((CW // 2, CH - 86), num, font=f1, fill=(120, 96, 70), anchor="mm")
    name = p["latin"]
    while f2.getlength(name) > CW - 40: name = name[:-2] + "…" if not name.endswith("…") else name[:-2] + "…"
    d.text((CW // 2, CH - 52), name, font=f2, fill=INK, anchor="mm")
    mask = Image.new("L", (CW, CH), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, CW - 1, CH - 1), radius=22, fill=255)
    return c, mask

def render(lang, items):
    random.seed(7)
    tex = Image.open(TEXTURE).convert("RGB").resize((1400, 1400))
    label = TEXT[lang][3]
    GW, GH = 6000, 4200
    grid = Image.new("RGB", (GW, GH), BG)
    gap = 44
    order = items[:]; random.shuffle(order)
    i = 0
    for row, y in enumerate(range(-60, GH, CH + gap)):
        off = -(row % 2) * (CW + gap) // 2 - 80
        for x in range(off, GW, CW + gap):
            p, path, s = order[i % len(order)]; i += 1
            c, m = card(p, path, s, label, tex)
            fade = random.choice((1.0, 0.9, 0.78, 0.62))
            if fade < 1: c = Image.blend(Image.new("RGB", c.size, BG), c, fade)
            grid.paste(c, (x, y), m)
    grid = grid.rotate(-9, resample=Image.BICUBIC, fillcolor=BG)
    img = grid.crop(((GW - W) // 2, (GH - H) // 2, (GW + W) // 2, (GH + H) // 2))
    # darken everything, most of all behind the title
    q = Image.new("L", (W // 4, H // 4), 0)
    ImageDraw.Draw(q).ellipse((W // 4 * 0.22, H // 4 * 0.12, W // 4 * 0.78, H // 4 * 0.88), fill=255)
    q = q.filter(ImageFilter.GaussianBlur(70)).resize((W, H), Image.BILINEAR)
    dark = Image.new("RGB", (W, H), BG)
    img = Image.blend(img, dark, 0.38)
    img = Image.composite(Image.blend(img, dark, 0.78), img, q)
    # warm glow in the middle, like the reference's red light
    glow = Image.new("L", (W // 4, H // 4), 0)
    ImageDraw.Draw(glow).ellipse((W // 4 * 0.3, H // 4 * 0.2, W // 4 * 0.7, H // 4 * 0.8), fill=90)
    glow = glow.filter(ImageFilter.GaussianBlur(80)).resize((W, H), Image.BILINEAR)
    img = Image.composite(Image.new("RGB", (W, H), (92, 46, 26)), img, glow)
    # title
    d = ImageDraw.Draw(img)
    t1, t2, sub, _ = TEXT[lang]
    f1 = font(NY, 230, "Bold"); f2 = font(NY, 200, "Bold"); f3 = font(NY, 62, "Regular")
    cx = W // 2
    shadow = Image.new("L", (W, H), 0); ds = ImageDraw.Draw(shadow)
    for (txt, f, y) in ((t1, f1, 590), (t2, f2, 830), (sub, f3, 1010)):
        ds.text((cx, y), txt, font=f, fill=200, anchor="mm")
    shadow = shadow.filter(ImageFilter.GaussianBlur(18))
    img = Image.composite(Image.new("RGB", (W, H), (10, 6, 4)), img, shadow)
    d = ImageDraw.Draw(img)
    d.text((cx, 590), t1, font=f1, fill=CREAM, anchor="mm")
    d.text((cx, 830), t2, font=f2, fill=GOLD, anchor="mm")
    d.text((cx, 1010), sub, font=f3, fill=(226, 212, 190), anchor="mm")
    os.makedirs(OUT, exist_ok=True)
    out = []
    for loc in {"de": ["de-DE"], "en": ["en-GB", "en-US"]}[lang]:
        path = os.path.join(OUT, f"banner-{loc}.png"); img.save(path); out.append(path)
    return out

if __name__ == "__main__":
    items = plates()
    print(len(items), "plates")
    for lang in sys.argv[1:] or ("de", "en"):
        print(*render(lang, items), sep="\n")
