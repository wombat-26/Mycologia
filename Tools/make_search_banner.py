# App Store "Suchergebnisse" artwork (3:2, 3840 x 2560): headline on top, a half-open
# iPhone Duo in the middle and an iPhone Air in front, on the dark sepia of the header banner.
# Usage: python3 Tools/make_search_banner.py  -> fastlane/header-art/search-<locale>.png
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_header_art as m          # cairo device drawing
from make_header_art import cairo
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 3840, 2560
ROOT, SHOTS = m.ROOT, m.SHOTS
OUT = os.path.join(ROOT, "fastlane", "header-art")
BASK = "/System/Library/Fonts/Supplemental/Baskerville.ttc"
BG, GLOW = (30, 21, 15), (96, 50, 28)
GOLD, CREAM, SOFT = (233, 186, 96), (246, 238, 222), (214, 200, 178)

TEXT = {
    "de": ("Gemacht für iPhone Duo", "Husseys Pilztafeln. Neu entdeckt.",
           "Alle 140 Tafeln von 1847 bis 1855 – mit lateinischen, deutschen und englischen Namen"),
    "en": ("Made for iPhone Duo", "Hussey’s fungus plates. Rediscovered.",
           "All 140 plates from 1847 to 1855 – with Latin, English and German names"),
}

def device_image(shot, sw, sh, bezel, radius, crease=False):
    """Flat device (body + screen) as an RGBA image."""
    bw, bh = sw + 2 * bezel, sh + 2 * bezel
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, bw, bh)
    m.device(cairo.Context(surf), shot, 0, 0, sw, sh, bezel, radius, crease)
    surf.flush()
    return Image.frombuffer("RGBA", (bw, bh), bytes(surf.get_data()), "raw", "BGRa", 0, 1).copy()

def coeffs(dst, src):
    """PIL PERSPECTIVE coefficients mapping output quad dst onto input points src."""
    A, b = [], []
    for (x, y), (u, v) in zip(dst, src):
        A.append([x, y, 1, 0, 0, 0, -u * x, -u * y]); b.append(u)
        A.append([0, 0, 0, x, y, 1, -v * x, -v * y]); b.append(v)
    M = [row + [v] for row, v in zip(A, b)]          # Gauss-Jordan, 8 x 8, no numpy needed
    for c in range(8):
        piv = max(range(c, 8), key=lambda r: abs(M[r][c])); M[c], M[piv] = M[piv], M[c]
        for r in range(8):
            if r != c:
                f = M[r][c] / M[c][c]
                M[r] = [a - f * bb for a, bb in zip(M[r], M[c])]
    return [M[i][8] / M[i][i] for i in range(8)]

def warp(img, quad, size):
    w, h = img.size
    return img.transform(size, Image.PERSPECTIVE, coeffs(quad, [(0, 0), (w, 0), (w, h), (0, h)]), Image.BICUBIC)

def shade(img, left_to_right, strength):
    """Darkens a half towards the hinge."""
    w, h = img.size
    g = Image.linear_gradient("L").rotate(90 if left_to_right else -90).resize((w, h))
    dark = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dark.putalpha(g.point(lambda v: int(v * strength / 255)))
    a = img.getchannel("A")
    out = Image.alpha_composite(img, Image.composite(dark, Image.new("RGBA", (w, h), (0, 0, 0, 0)), a))
    return out

def half_open_duo(shot, x0, y0, sw, sh, bezel=40, radius=70, pinch=70):
    flat = device_image(shot, sw, sh, bezel, radius)
    bw, bh = flat.size
    hw = bw // 2
    L = flat.crop((0, 0, hw, bh)); R = flat.crop((hw, 0, bw, bh))
    L = shade(L, True, 70); R = shade(R, False, 40)
    size = (bw + 40, bh + 40)
    # hinge side recedes: shorter and a little narrower, like the reference
    lq = [(0, 0), (hw - 8, pinch), (hw - 8, bh - pinch), (0, bh)]
    rq = [(hw - 8, pinch), (bw - 16, 0), (bw - 16, bh), (hw - 8, bh - pinch)]
    canvas = Image.new("RGBA", size, (0, 0, 0, 0))
    canvas.alpha_composite(warp(L, lq, size))
    canvas.alpha_composite(warp(R, rq, size))
    d = ImageDraw.Draw(canvas)
    d.line([(hw - 8, pinch + bezel * 0.6), (hw - 8, bh - pinch - bezel * 0.6)], fill=(0, 0, 0, 40), width=4)
    return canvas, (x0, y0)

def air(shot, sw):
    sh = int(sw * 2736 / 1260)
    img = device_image(shot, sw, sh, 20, int(sw * 0.14))
    d = ImageDraw.Draw(img)
    iw, ih = sw * 0.29, sw * 0.088
    cx, top = img.width / 2, 20 + sw * 0.03
    d.rounded_rectangle((cx - iw / 2, top, cx + iw / 2, top + ih), radius=ih / 2, fill=(0, 0, 0, 255))
    return img

def font(size, idx):
    return ImageFont.truetype(BASK, size, index=idx)

def render(lang):
    loc = {"de": "de-DE", "en": "en-GB"}[lang]
    d = os.path.join(SHOTS, loc)
    img = Image.new("RGB", (W, H), BG)
    # warm light from below, like the reference
    g = Image.new("L", (W // 4, H // 4), 0)
    ImageDraw.Draw(g).ellipse((W // 4 * 0.1, H // 4 * 0.45, W // 4 * 0.9, H // 4 * 1.35), fill=150)
    g = g.filter(ImageFilter.GaussianBlur(90)).resize((W, H), Image.BILINEAR)
    img = Image.composite(Image.new("RGB", (W, H), GLOW), img, g)
    dr = ImageDraw.Draw(img)
    eyebrow, title, sub = TEXT[lang]
    dr.text((W // 2, 250), eyebrow, font=font(84, 4), fill=GOLD, anchor="mm")
    tf = font(196, 1)
    while tf.getlength(title) > W - 360: tf = font(tf.size - 6, 1)
    dr.text((W // 2, 430), title, font=tf, fill=CREAM, anchor="mm")
    sf = font(80, 0)
    while sf.getlength(sub) > W - 420: sf = font(sf.size - 2, 0)
    dr.text((W // 2, 610), sub, font=sf, fill=SOFT, anchor="mm")

    # half-open iPhone Duo as rendered by Xcode's Device Hub (Tools/devicehub/duo-half-<lang>.png)
    duo = Image.open(os.path.join(ROOT, "Tools", "devicehub", f"duo-half-{lang}.png")).convert("RGBA")
    # true to scale: the Duo's inner screen is about as wide as the Air's screen is tall
    dw = 1960
    duo = duo.resize((dw, round(duo.height * dw / duo.width)), Image.LANCZOS)
    dx = 470
    phone = air(os.path.join(d, "1-iphone-6.9-07-herbarium.png"), 800)
    px, py = dx + dw - 50, H - phone.height - 40
    dy = py + phone.height - duo.height - 30
    # soft shadows from the device shapes, at quarter size
    sh = Image.new("L", (W // 4, H // 4), 0)
    sh.paste(duo.getchannel("A").resize((duo.width // 4, duo.height // 4)), ((dx + 30) // 4, (dy + 90) // 4))
    ps = Image.new("L", (phone.width // 4, phone.height // 4), 0)
    ImageDraw.Draw(ps).rounded_rectangle((0, 0, ps.width - 1, ps.height - 1), radius=30, fill=255)
    sh.paste(ps, ((px - 30) // 4, (py + 70) // 4), ps)
    sh = sh.filter(ImageFilter.GaussianBlur(24)).resize((W, H), Image.BILINEAR)
    img = Image.composite(Image.new("RGB", (W, H), (8, 5, 3)), img, sh.point(lambda v: int(v * 0.6)))
    img = img.convert("RGBA")
    img.alpha_composite(duo, (dx, dy))
    img.alpha_composite(phone, (px, py))
    img = img.convert("RGB")
    os.makedirs(OUT, exist_ok=True)
    paths = []
    for l in {"de": ["de-DE"], "en": ["en-GB", "en-US"]}[lang]:
        p = os.path.join(OUT, f"search-{l}.png"); img.save(p); paths.append(p)
    return paths

if __name__ == "__main__":
    for lang in sys.argv[1:] or ("de", "en"):
        print(*render(lang), sep="\n")
