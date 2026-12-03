# Generates alpha-channel overlays for aged cards: stains, creases, edge wear.
import os, math, random, json
from PIL import Image, ImageDraw, ImageFilter, ImageChops
random.seed(1853)
A = os.path.expanduser('~/BritishMycology/Mycologia/Assets.xcassets')

def save(name, im):
    d = os.path.join(A, name + '.imageset'); os.makedirs(d, exist_ok=True)
    im.save(os.path.join(d, name + '.png'), optimize=True)
    json.dump({"images": [{"filename": name + ".png", "idiom": "universal"}],
               "info": {"author": "xcode", "version": 1}}, open(os.path.join(d, 'Contents.json'), 'w'))

def blob_mask(size, r, wobble=0.18, n=48, cx=None, cy=None):
    cx = size / 2 if cx is None else cx; cy = size / 2 if cy is None else cy
    ph = [random.uniform(0, 6.28) for _ in range(4)]
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        rr = r * (1 + wobble * (0.5 * math.sin(3 * a + ph[0]) + 0.3 * math.sin(5 * a + ph[1]) + 0.2 * math.sin(9 * a + ph[2])))
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    m = Image.new('L', (size, size), 0); ImageDraw.Draw(m).polygon(pts, fill=255)
    return m

def colorize(alpha, rgb):
    im = Image.new('RGBA', alpha.size, rgb + (0,)); im.putalpha(alpha); return im

def noise(size, scale, amount):
    n = Image.effect_noise((max(2, size // scale),) * 2, 80).resize((size, size), Image.BICUBIC)
    return n.point(lambda v: int(255 - amount + amount * v / 255))

S = 512
BROWN = (120, 78, 34)
# 1-2 coffee rings
for k in (1, 2):
    outer = blob_mask(S, 200, 0.06)
    inner = blob_mask(S, 186, 0.07)
    ring = ImageChops.subtract(outer, inner).filter(ImageFilter.GaussianBlur(2.5)).point(lambda v: int(v * 0.55))
    fill = outer.filter(ImageFilter.GaussianBlur(6)).point(lambda v: int(v * 0.10))
    a = ImageChops.add(ring, fill)
    if k == 2:  # broken ring
        cut = Image.new('L', (S, S), 255); ImageDraw.Draw(cut).pieslice((0, 0, S, S), 200, 290, fill=60)
        a = ImageChops.multiply(a, cut.filter(ImageFilter.GaussianBlur(20)))
    a = ImageChops.multiply(a, noise(S, 24, 120))
    save(f'Stain{k}', colorize(a, BROWN))
# 3-4 water / tea blotches with tide line
for k in (3, 4):
    m = blob_mask(S, random.randint(150, 190), 0.28)
    soft = m.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * 0.16))
    edge = ImageChops.subtract(m, m.filter(ImageFilter.MinFilter(9))).filter(ImageFilter.GaussianBlur(2)).point(lambda v: int(v * 0.45))
    a = ImageChops.multiply(ImageChops.add(soft, edge), noise(S, 16, 140))
    save(f'Stain{k}', colorize(a, (128, 96, 52)))
# 5 foxing cluster
a = Image.new('L', (S, S), 0); d = ImageDraw.Draw(a)
for _ in range(70):
    ang = random.uniform(0, 6.28); dist = abs(random.gauss(0, 110))
    x = S / 2 + dist * math.cos(ang); y = S / 2 + dist * math.sin(ang); r = random.uniform(2, 11)
    d.ellipse((x - r, y - r, x + r, y + r), fill=random.randint(60, 170))
a = a.filter(ImageFilter.GaussianBlur(2.2))
save('Stain5', colorize(a, (140, 80, 35)))
# 6 drips / splash
a = Image.new('L', (S, S), 0)
for _ in range(9):
    r = random.randint(14, 60); x = random.randint(80, S - 80); y = random.randint(80, S - 80)
    m = blob_mask(S, r, 0.25, cx=x, cy=y)
    e = ImageChops.subtract(m, m.filter(ImageFilter.MinFilter(5))).point(lambda v: int(v * 0.5))
    a = ImageChops.add(a, ImageChops.add(m.point(lambda v: int(v * 0.12)), e))
save('Stain6', colorize(a.filter(ImageFilter.GaussianBlur(1.5)), BROWN))

# creases: dark fold line with a light ridge beside it
W, H = 1600, 64
for k in (1, 2):
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); px = im.load()
    off = [0.0]
    for x in range(1, W): off.append(off[-1] + random.gauss(0, 0.18))
    for x in range(W):
        c = H / 2 + off[x] * (1 if k == 1 else 0.5)
        fade = min(1, x / 120, (W - 1 - x) / 120) * random.uniform(0.75, 1)
        for y in range(H):
            t = y - c
            dark = math.exp(-(t * t) / 1.6) * 0.55 + math.exp(-((t - 3) ** 2) / 30) * 0.18
            light = math.exp(-((t + 3) ** 2) / 6) * 0.55
            if dark > light:
                px[x, y] = (70, 48, 24, int(255 * dark * fade))
            else:
                px[x, y] = (255, 252, 240, int(255 * light * fade))
    save(f'Crease{k}', im.filter(ImageFilter.GaussianBlur(0.4)))

# edge wear: darkened, ragged border
E = 600
a = Image.new('L', (E, E), 0)
inner = Image.new('L', (E, E), 0); ImageDraw.Draw(inner).rectangle((26, 26, E - 26, E - 26), fill=255)
inner = inner.filter(ImageFilter.GaussianBlur(18))
a = ImageChops.invert(inner)
a = ImageChops.multiply(a, noise(E, 40, 170)).filter(ImageFilter.GaussianBlur(3)).point(lambda v: int(v * 0.42))
save('EdgeWear', colorize(a, (110, 72, 30)))
print('ok')
