"""Draws the handwriting, signs, posters and wall damage of the level."""
import random, math, os, re
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
from fontTools.ttLib import TTFont
os.makedirs('assets/decals', exist_ok=True); os.makedirs('/tmp/ttf', exist_ok=True)
def font(n, s):
    p = f'/tmp/ttf/{n}.ttf'
    if not os.path.exists(p): f = TTFont(f'assets/fonts/{n}.woff2'); f.flavor = None; f.save(p)
    return ImageFont.truetype(p, s)
HAND, SIGN, DIRT, TEXT, LAT = 'gveret-levin-hebrew-400-normal', 'secular-one-hebrew-400-normal', 'rubik-dirt-hebrew-400-normal', 'rubik-hebrew-400-normal', 'rubik-latin-400-normal'
def rtl(s): return s   # the drawing library orders Hebrew by itself
def text(d, xy, s, f, fill, anchor='mm', bold=0):
    """Hebrew right to left; digits fall back to a second face when the first has none."""
    d.text(xy, rtl(s), font=f, fill=fill, anchor=anchor, stroke_width=bold, stroke_fill=fill)
def noise(w, h, s, seed):
    r = np.random.default_rng(seed); out = np.zeros((h, w)); a = 1
    while s >= 2:
        g = Image.fromarray((r.random((h // s + 2, w // s + 2)) * 255).astype('uint8')).resize((w, h), Image.BICUBIC); out += np.asarray(g) / 255 * a; a *= .55; s //= 2
    return (out - out.min()) / (out.max() - out.min())
def rgba(c, a): h, w = a.shape; o = np.zeros((h, w, 4), 'uint8'); o[..., :3] = c; o[..., 3] = (np.clip(a, 0, 1) * 255).astype('uint8'); return Image.fromarray(o)
def save(im, n): im.save(f'assets/decals/{n}.png')
# ---- heights on the wall: 0.5 x 2.0 m
S = 1024
def heights(rows, col, name, seed):
    random.seed(seed); im = Image.new('RGBA', (S // 2, S * 2), (0, 0, 0, 0)); d = ImageDraw.Draw(im); f = font(HAND, 92); k = S * 2 / 2.0
    for h, t in rows:
        y = S * 2 - h * k; x0 = 60 + random.randint(-12, 12); pts = [(x0 + i * 12, y + math.sin(i * .4 + h * 9) * 2.2 + random.uniform(-1, 1)) for i in range(16)]
        d.line(pts, fill=col, width=7); d.line([(p[0] + 2, p[1] + 3) for p in pts[3:]], fill=col[:3] + (col[3] // 2,), width=3)
        d.text((x0 + 210, y - 10), rtl('ערן'), font=f, fill=col, anchor='lm', stroke_width=2, stroke_fill=col); d.text((x0 + 210 + 168, y - 8), t, font=font(LAT, 62), fill=col, anchor='lm', stroke_width=1, stroke_fill=col)
    return im
save(heights([(1.0, '4'), (1.13, '6'), (1.23, '7')], (34, 32, 40, 240), '', 3), 'heights')
g = heights([(1.36, '9'), (1.49, '12'), (1.64, '15'), (1.755, '18'), (1.86, '23')], (255, 255, 255, 255), '', 4).split()[3]
ImageChops.lighter(g, g.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * .55))).convert('RGB').save('assets/marks/heights.png')
def glow(w, h, draw, name):
    im = Image.new('L', (w, h)); draw(ImageDraw.Draw(im)); ImageChops.lighter(im, im.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * .5))).convert('RGB').save(f'assets/marks/{name}.png')
# ---- paper: calendar, notes, a child's drawing, posters
def paper(w, h, c=(226, 218, 196), seed=1):
    n = noise(w, h, 128, seed)[..., None]; a = np.array(c)[None, None] * (.86 + .16 * n); e = np.minimum.reduce([np.arange(w)[None].repeat(h, 0), np.arange(w)[::-1][None].repeat(h, 0), np.arange(h)[:, None].repeat(w, 1), np.arange(h)[::-1][:, None].repeat(w, 1)]) / 40
    a *= (.82 + .18 * np.clip(e, 0, 1))[..., None]; return Image.fromarray(a.clip(0, 255).astype('uint8'))
im = paper(700, 940); d = ImageDraw.Draw(im); d.rectangle((0, 0, 700, 170), fill=(150, 44, 36)); text(d, (350, 86), 'נובמבר', font(SIGN, 110), (240, 230, 210))
for i, c in enumerate('אבגדהוש'): text(d, (650 - i * 100, 215), c, font(SIGN, 40), (120, 60, 50))
for n in range(1, 31):
    i = n + 0 - 1; x, y = 650 - (i % 7) * 100, 290 + (i // 7) * 118; d.text((x, y), str(n), font=font(LAT, 44), fill=(60, 54, 50), anchor='mm')
i = 26; x, y = 650 - (i % 7) * 100, 290 + (i // 7) * 118
for k in range(3): d.ellipse((x - 48 - k, y - 44 + k, x + 50 + k, y + 46 - k), outline=(176, 30, 28), width=4)
text(d, (380, 852), 'יום הולדת לערן', font(HAND, 88), (20, 30, 110), bold=2); d.text((84, 852), '7', font=font(LAT, 76), fill=(30, 42, 120), anchor='mm'); save(im, 'calendar')
glow(700, 940, lambda d: (d.line([(40, 800), (130, 905)], fill=255, width=16), d.line([(130, 800), (40, 905)], fill=255, width=16), d.text((92, 735), '23', font=font(LAT, 120), fill=255, anchor='mm')), 'calendar')
im = paper(620, 440, (238, 226, 150), 5); d = ImageDraw.Draw(im)
for i, s in enumerate(('ערן', 'השארתי לך שניצל במקרר', 'חתכתי לך כבר', 'סבתא')): text(d, (310, 80 + i * 92), s, font(HAND, 66 if i else 100), (16, 26, 100), bold=2)
save(im, 'note')
random.seed(5); im = paper(820, 600, (240, 236, 226), 6); d = ImageDraw.Draw(im)
def wob(p, c, w):
    d.line([(x + random.uniform(-3, 3), y + random.uniform(-3, 3)) for x, y in p], fill=c, width=w, joint='curve')
for k, (x, h, c) in enumerate(((190, 210, (196, 50, 60)), (400, 250, (40, 90, 170)), (600, 150, (40, 140, 70)))):
    b = 500; wob([(x, b - h * .3), (x, b - h * .72)], c, 11); wob([(x, b - h * .3), (x - 34, b)], c, 10); wob([(x, b - h * .3), (x + 34, b)], c, 10); wob([(x - 60, b - h * .5), (x, b - h * .64), (x + 60, b - h * .5)], c, 10)
    wob([(x + 38 * math.cos(a / 9 * math.tau), b - h * .86 + 38 * math.sin(a / 9 * math.tau)) for a in range(11)], c, 9); wob([(x - 15, b - h * .83), (x, b - h * .79), (x + 15, b - h * .83)], c, 5)
wob([(20, 505), (800, 498)], (70, 150, 60), 12); wob([(700 + 46 * math.cos(a / 12 * math.tau), 90 + 46 * math.sin(a / 12 * math.tau)) for a in range(14)], (240, 180, 30), 14)
for x, s in ((190, 'סבתא'), (400, 'אני גדול'), (600, 'אני')): text(d, (x, 552), s, font(HAND, 74), (30, 30, 40), bold=2)
save(im, 'drawing')
def poster(n, head, rows, c, seed):
    im = paper(640, 860, c, seed); d = ImageDraw.Draw(im); text(d, (320, 120), head, font(DIRT, 130), (30, 26, 24)); d.line((50, 210, 590, 212), fill=(40, 34, 30), width=6)
    for i, s in enumerate(rows): text(d, (320, 300 + i * 84), s, font(SIGN, 64), (20, 18, 16))
    a = np.asarray(im).astype(float); w = noise(640, 860, 64, seed + 9); a *= (.72 + .36 * w)[..., None]; im = Image.fromarray(a.clip(0, 255).astype('uint8')).convert('RGBA')
    im.putalpha(Image.fromarray(((noise(640, 860, 48, seed + 3) + np.linspace(.9, .3, 860)[:, None] > .42) * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(1))); save(im, n)
poster('poster1', 'נמצא', ['חצי מטאטא', 'קומה ראשונה', '', 'מוטי', 'לא לדפוק אחרי עשר'], (222, 210, 180), 11)
poster('poster2', 'דרוש', ['מישהו שזוכר', 'איפה החניתי', '', 'סובארו לבנה', 'מאז החתונה'], (196, 214, 210), 12)
poster('poster3', 'אבד', ['חתול אפור', 'עונה לשם שלוש', '', 'היו לנו ארבעה'], (226, 196, 190), 13)
im = Image.new('RGB', (1024, 330), (22, 60, 126)); d = ImageDraw.Draw(im); d.rounded_rectangle((16, 16, 1008, 314), 22, outline=(235, 235, 235), width=9); text(d, (560, 165), 'רחוב הזית', font(SIGN, 150), (240, 240, 240)); d.text((130, 165), '7', font=font(LAT, 150), fill=(240, 240, 240), anchor='mm'); save(im, 'sign')
im = Image.new('RGB', (1400, 300)); d = ImageDraw.Draw(im); text(d, (700, 150), 'פיצוחי מזל', font(SIGN, 210), (255, 255, 255)); core = im.filter(ImageFilter.GaussianBlur(2)); ImageChops.lighter(core, im.filter(ImageFilter.GaussianBlur(22)).point(lambda v: int(v * .6))).save('assets/decals/neon.png')
# ---- wall damage
for k in range(3):
    w, h = 512, 1024; r = np.random.default_rng(60 + k); a = np.zeros((h, w))
    for _ in range(26):
        x = r.integers(40, w - 40); L = int(r.integers(200, 980)); ww = r.uniform(5, 30); xs = np.arange(w)[None]; ys = np.arange(h)[:, None]; cx = x + np.cumsum(r.normal(size=h))[:, None] * .5
        a += np.exp(-((xs - cx) / ww) ** 2) * np.clip(1 - ys / L, 0, 1) ** .8 * r.uniform(.12, .42)
    a *= .45 + .9 * noise(w, h, 64, 70 + k); a *= np.clip(np.minimum(np.arange(w), np.arange(w)[::-1]) / 60, 0, 1)[None]; save(rgba((44, 34, 20), a * .62), f'leak{k}')
for k in range(2):
    a = np.clip((noise(768, 768, 256, 90 + k) - .5) * 3.2, 0, 1); yy, xx = np.mgrid[-1:1:768j, -1:1:768j]; a *= np.clip(1.15 - np.hypot(xx, yy) * 1.2, 0, 1); a *= .6 + .6 * noise(768, 768, 24, 95 + k); save(rgba((30, 27, 20), a * .8), f'grime{k}')
for k in range(2):
    random.seed(30 + k); im = Image.new('L', (768, 768)); d = ImageDraw.Draw(im)
    def crack(x, y, a, L, w):
        for i in range(int(L / 9)):
            a += random.gauss(0, .3); nx, ny = x + math.cos(a) * 9, y + math.sin(a) * 9; d.line((x, y, nx, ny), fill=235, width=max(1, int(w * (1 - i * 9 / L)))); x, y = nx, ny
            if random.random() < .07 and w > 1.5: crack(x, y, a + random.choice((-1, 1)) * random.uniform(.5, 1.1), L * .45, w * .6)
    crack(40, 60, .75, 950, 5); save(rgba((20, 17, 13), np.asarray(im.filter(ImageFilter.GaussianBlur(.8))) / 255 * .9), f'crack{k}')
a = np.zeros((512, 512)); r = np.random.default_rng(4); yy, xx = np.mgrid[:512, :512]
for _ in range(34):
    x, y, t, l = r.integers(40, 470), r.integers(40, 470), r.random() * 6.3, r.uniform(12, 26); u = (xx - x) * math.cos(t) + (yy - y) * math.sin(t); v = -(xx - x) * math.sin(t) + (yy - y) * math.cos(t); a = np.maximum(a, (np.hypot(u / l, v / (l * .45 * (1 - np.clip(u / l, -1, 1) * .5))) < 1) * r.uniform(.7, 1))
save(rgba((74, 52, 24), a), 'leaves')
