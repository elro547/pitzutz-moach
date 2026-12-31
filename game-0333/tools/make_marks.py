"""Draws the traces that only show in the dark: shaky finger-painted strokes."""
import random, math, os
from PIL import Image, ImageDraw, ImageFilter
S = 1024
def stroke(d, pts, w):
    p = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(2, int(math.dist((x0, y0), (x1, y1)) / 5))
        p += [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n) for i in range(n)]
    ph = random.random() * 9
    for i, (x, y) in enumerate(p):
        k = i / max(1, len(p)); ww = w * (1.05 - 0.45 * k) * (0.85 + 0.15 * math.sin(i * .21 + ph))
        x += math.sin(i * .11 + ph) * w * .16; y += math.cos(i * .09 + ph) * w * .16
        for _ in range(3):
            q = ww * random.uniform(.55, 1); a, b = random.uniform(-w, w) * .2, random.uniform(-w, w) * .2
            d.ellipse((x + a - q / 2, y + b - q / 2, x + a + q / 2, y + b + q / 2), fill=random.randint(150, 255))
    if random.random() < .7:   # a drip
        x, y = p[-1]
        for i in range(random.randint(30, 120)): d.ellipse((x - 5, y + i, x + 5, y + i + 9), fill=max(40, 200 - i))
def arc(cx, cy, rx, ry, a0, a1, n=26): return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * i / n)), cy + ry * math.sin(math.radians(a0 + (a1 - a0) * i / n))) for i in range(n + 1)]
def digit(n, x, y, s):
    return {'1': [[(x - .18*s, y - .3*s), (x + .05*s, y - .5*s), (x + .03*s, y + .5*s)]],
            '2': [arc(x, y - .22*s, .28*s, .27*s, 190, 395) + [(x - .3*s, y + .48*s), (x + .34*s, y + .46*s)]],
            '7': [[(x - .3*s, y - .48*s), (x + .3*s, y - .47*s), (x - .06*s, y + .5*s)], [(x - .2*s, y + .02*s), (x + .22*s, y)]]}[n]
def finish(im, name):
    im = Image.composite(im, Image.new('L', im.size), Image.effect_noise(im.size, 90).filter(ImageFilter.GaussianBlur(2)).point(lambda v: 255 if v > 84 else 120))
    glow = im.filter(ImageFilter.GaussianBlur(26)).point(lambda v: int(v * .42)); soft = im.filter(ImageFilter.GaussianBlur(1.6))
    out = Image.new('L', im.size); out.paste(soft); from PIL import ImageChops
    ImageChops.lighter(out, glow).resize((512, 512), Image.LANCZOS).convert('RGB').save(f'assets/marks/{name}.png')
os.makedirs('assets/marks', exist_ok=True)
for i, n in enumerate('2711'):
    random.seed(40 + i); im = Image.new('L', (S, S)); d = ImageDraw.Draw(im)
    for st in digit(n, 512, 430, 560): stroke(d, st, 46)
    for k in range(i + 1): stroke(d, [(512 + (k - i / 2) * 74, 800), (506 + (k - i / 2) * 74, 900)], 24)   # which place in the code
    finish(im, f'mark{i+1}')
random.seed(7); im = Image.new('L', (S, S)); d = ImageDraw.Draw(im)
for hx, hy, r in ((330, 330, -12), (680, 420, 14), (430, 740, 5)):
    c = Image.new('L', (S, S)); q = ImageDraw.Draw(c)
    q.ellipse((hx - 70, hy - 50, hx + 70, hy + 95), fill=215)
    for k, (dx, l) in enumerate(((-62, 118), (-24, 150), (16, 155), (54, 128))): stroke(q, [(hx + dx * .85, hy - 40), (hx + dx * 1.15, hy - 40 - l)], 34)
    stroke(q, [(hx + 62, hy + 30), (hx + 140, hy - 26)], 36)
    q.line((hx - 20, hy + 90, hx - 26, hy + 240), fill=90, width=60)
    im.paste(255, mask=c.rotate(r, center=(hx, hy)).point(lambda v: int(v * .8)))
finish(im, 'hands')
