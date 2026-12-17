# App Store "Suchergebnisse" artwork: 3:2, 3840 x 2560 PNG per language.
# Same devices as the header art, larger and tighter so they read at search-result size.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_header_art as m
from make_header_art import cairo, Image, ImageDraw, ImageFilter

m.W, m.H = 3840, 2560
W, H = m.W, m.H
OUT = os.path.join(m.ROOT, "fastlane", "header-art")

def render(locale):
    d = os.path.join(m.SHOTS, locale)
    bg = m.background()
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, W, H)
    ctx = cairo.Context(surf)
    s = 1.12
    def f(v): return int(v * s)
    cy = 1300   # vertical centre line
    boxes = []
    ipad_w, ipad_h = f(1050), f(1400)
    boxes.append(m.device(ctx, os.path.join(d, "3-ipad-13-02-folio.png"),
                          130, cy - (ipad_h + 2 * f(40)) // 2, ipad_w, ipad_h, f(40), f(56)))
    duo_w, duo_h = f(1428), f(1004)
    duo_x = 130 + ipad_w + 2 * f(40) - 110
    boxes.append(m.device(ctx, os.path.join(d, "4-iphone-duo-1-inner-01-folio.png"),
                          duo_x, cy - (duo_h + 2 * f(30)) // 2 + 190, duo_w, duo_h, f(30), f(66), crease=True))
    cl_w, cl_h = f(722), f(1050)
    cl_x = duo_x + duo_w + 2 * f(30) - 110
    boxes.append(m.device(ctx, os.path.join(d, "4-iphone-duo-2-outer-09-sheet.png"),
                          cl_x, cy - (cl_h + 2 * f(28)) // 2 + 110, cl_w, cl_h, f(28), f(72)))
    surf.flush()
    layer = Image.frombuffer("RGBA", (W, H), bytes(surf.get_data()), "raw", "BGRa", 0, 1).copy()
    q = Image.new("L", (W // 4, H // 4), 0)
    dq = ImageDraw.Draw(q)
    for (x, y, w, h, r) in boxes:
        dq.rounded_rectangle(((x + 24) / 4, (y + 56) / 4, (x + w + 24) / 4, (y + h + 70) / 4), radius=r / 4, fill=140)
    q = q.filter(ImageFilter.GaussianBlur(22)).resize((W, H), Image.BILINEAR)
    out = Image.composite(Image.new("RGB", (W, H), (70, 52, 30)), bg, q.point(lambda v: int(v * 0.55)))
    out = out.convert("RGBA"); out.alpha_composite(layer)
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, f"search-{locale}.png")
    out.convert("RGB").save(path)
    return path, boxes[-1][0] + boxes[-1][2]

if __name__ == "__main__":
    for loc in sys.argv[1:] or ("de-DE", "en-GB", "en-US"):
        p, right = render(loc)
        print(p, "right edge", right, "of", W)
