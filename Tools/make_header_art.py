# App Store "Kopfzeile und Suchergebnisse" artwork: one universal 16:9 PNG (5244 x 2950)
# per language, showing the app on iPad, iPhone Duo open and iPhone Duo closed.
# Key content stays inside the area both crops keep: 21:9 header and 3:2 search result.
# Usage: python3 Tools/make_header_art.py   (needs cairocffi; reads fastlane/screenshots)
import os, sys
import cffi
_orig = cffi.FFI.dlopen
def _dlopen(self, name, flags=0):   # cairocffi cannot find Homebrew's libcairo on its own
    if isinstance(name, str) and "cairo" in name and not name.startswith("/"):
        return _orig(self, "/opt/homebrew/lib/libcairo.2.dylib", flags)
    return _orig(self, name, flags)
cffi.FFI.dlopen = _dlopen
import cairocffi as cairo
from PIL import Image, ImageFilter, ImageDraw, ImageChops

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SHOTS = os.path.join(ROOT, "fastlane", "screenshots")
OUT = os.path.join(ROOT, "fastlane", "header-art")
W, H = 5244, 2950
SAFE = (410, 351, W - 410, H - 351)   # 3:2 crop trims the sides, 21:9 crop the top and bottom
ASSETS = os.path.join(ROOT, "Mycologia", "Assets.xcassets")
TEXTURE = os.path.join(ASSETS, "PaperTexture.imageset", "PaperTexture.jpg")
STAINS = [os.path.join(ASSETS, f"Stain{i}.imageset", f"Stain{i}.png") for i in (2, 4, 5)]
PAPER = (236, 226, 204)

def background():
    bg = Image.new("RGB", (W, H), PAPER)
    tex = Image.open(TEXTURE).convert("RGB").resize((1536, 1536), Image.LANCZOS)
    tiled = Image.new("RGB", (W, H))
    for y in range(0, H, 1536):
        for x in range(0, W, 1536):
            tiled.paste(tex, (x, y))
    bg = ImageChops.multiply(bg, Image.blend(Image.new("RGB", (W, H), (255, 255, 255)), tiled, 0.55))
    q = Image.new("L", (W // 4, H // 4), 0)   # soft vignette at quarter size
    ImageDraw.Draw(q).ellipse((-W // 16, -H // 10, W // 4 + W // 16, H // 4 + H // 10), fill=255)
    q = q.filter(ImageFilter.GaussianBlur(120)).resize((W, H), Image.BILINEAR)
    bg = Image.composite(bg, ImageChops.multiply(bg, Image.new("RGB", (W, H), (196, 178, 145))), q)
    for path, (x, y, s, a) in zip(STAINS, [(140, 180, 700, 60), (4500, 2250, 820, 50), (4650, 120, 520, 45)]):
        st = Image.open(path).convert("RGBA").resize((s, s), Image.LANCZOS)
        st.putalpha(st.getchannel("A").point(lambda v: v * a // 255))
        bg.paste(st.convert("RGB"), (x, y), st)
    return bg

def rrect(ctx, x, y, w, h, r):
    ctx.new_sub_path()
    ctx.arc(x + w - r, y + r, r, -1.5708, 0)
    ctx.arc(x + w - r, y + h - r, r, 0, 1.5708)
    ctx.arc(x + r, y + h - r, r, 1.5708, 3.14159)
    ctx.arc(x + r, y + r, r, 3.14159, 4.71239)
    ctx.close_path()

def device(ctx, shot, x, y, screen_w, screen_h, bezel, radius, crease=False):
    bw, bh = screen_w + 2 * bezel, screen_h + 2 * bezel
    rrect(ctx, x, y, bw, bh, radius + bezel)
    grad = cairo.LinearGradient(x, y, x + bw, y + bh)
    grad.add_color_stop_rgb(0, 0.42, 0.42, 0.44)
    grad.add_color_stop_rgb(0.5, 0.18, 0.18, 0.19)
    grad.add_color_stop_rgb(1, 0.36, 0.36, 0.38)
    ctx.set_source(grad); ctx.fill()
    inset = bezel * 0.18
    rrect(ctx, x + inset, y + inset, bw - 2 * inset, bh - 2 * inset, radius + bezel - inset)
    ctx.set_source_rgb(0.04, 0.04, 0.05); ctx.fill()
    img = cairo.ImageSurface.create_from_png(shot)
    sx, sy = x + bezel, y + bezel
    ctx.save()
    rrect(ctx, sx, sy, screen_w, screen_h, radius); ctx.clip()
    ctx.translate(sx, sy)
    ctx.scale(screen_w / img.get_width(), screen_h / img.get_height())
    ctx.set_source_surface(img, 0, 0)
    ctx.get_source().set_filter(cairo.FILTER_BEST)
    ctx.paint()
    ctx.restore()
    if crease:   # the fold of iPhone Duo's inner display
        cx = sx + screen_w / 2
        g = cairo.LinearGradient(cx - 18, 0, cx + 18, 0)
        g.add_color_stop_rgba(0, 0, 0, 0, 0)
        g.add_color_stop_rgba(0.5, 0, 0, 0, 0.07)
        g.add_color_stop_rgba(1, 0, 0, 0, 0)
        ctx.rectangle(cx - 18, sy, 36, screen_h); ctx.set_source(g); ctx.fill()
    ctx.save()   # glass sheen
    rrect(ctx, sx, sy, screen_w, screen_h, radius); ctx.clip()
    g = cairo.LinearGradient(sx, sy, sx + screen_w * 0.6, sy + screen_h)
    g.add_color_stop_rgba(0, 1, 1, 1, 0.10)
    g.add_color_stop_rgba(0.45, 1, 1, 1, 0.0)
    ctx.rectangle(sx, sy, screen_w, screen_h); ctx.set_source(g); ctx.fill()
    ctx.restore()
    return (x, y, bw, bh, radius + bezel)

def render(locale):
    d = os.path.join(SHOTS, locale)
    bg = background()
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    ctx = cairo.Context(surf)
    bottom = 2425
    boxes = [
        device(ctx, os.path.join(d, "3-ipad-13-02-folio.png"), 590, bottom - 1900, 1350, 1800, 50, 70),
        device(ctx, os.path.join(d, "4-iphone-duo-1-inner-01-folio.png"), 1890, bottom - 1376, 1848, 1300, 38, 88, crease=True),
        device(ctx, os.path.join(d, "4-iphone-duo-2-outer-09-sheet.png"), 3694, bottom - 1368, 893, 1300, 34, 96),
    ]
    surf.flush()
    layer = Image.frombuffer("RGBA", (W, H), bytes(surf.get_data()), "raw", "BGRa", 0, 1).copy()
    q = Image.new("L", (W // 4, H // 4), 0)   # contact shadows at quarter size
    dq = ImageDraw.Draw(q)
    for (x, y, w, h, r) in boxes:
        dq.rounded_rectangle(((x + 30) / 4, (y + 70) / 4, (x + w + 30) / 4, (y + h + 90) / 4), radius=r / 4, fill=140)
    q = q.filter(ImageFilter.GaussianBlur(28)).resize((W, H), Image.BILINEAR)
    out = Image.composite(Image.new("RGB", (W, H), (70, 52, 30)), bg, q.point(lambda v: int(v * 0.55)))
    out = out.convert("RGBA"); out.alpha_composite(layer)
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, f"header-{locale}.png")
    out.convert("RGB").save(path)
    return path

if __name__ == "__main__":
    for loc in sys.argv[1:] or ("de-DE", "en-GB", "en-US"):
        print(render(loc))
