"""Ages the picture taken by photoshoot.tscn, and traces the man behind it for the dark."""
from PIL import Image, ImageFilter, ImageOps, ImageEnhance, ImageChops
import numpy as np
box = lambda im: im.crop((int(im.width * .2), int(im.height * .14), int(im.width * .2 + im.height * .94 * 1.5 * .72), int(im.height * .14 + im.height * .94 * .72))).resize((1200, 800), Image.LANCZOS)
a, b = box(Image.open('shots/photo_a.png').convert('RGB')), box(Image.open('shots/photo_b.png').convert('L')); W, H = a.size
x = np.asarray(ImageEnhance.Color(a).enhance(.5)).astype(float) * [1.06, .97, .82] + [14, 8, 0]; yy, xx = np.mgrid[-1:1:H * 1j, -1:1:W * 1j]
x *= (1 - .35 * (xx ** 2 + yy ** 2) / 2)[..., None]; x += np.random.default_rng(1).normal(0, 5, (H, W, 1)); Image.fromarray(x.clip(0, 255).astype('uint8')).save('assets/decals/photo.png')
m = b.point(lambda v: 255 if v > 10 else 0).filter(ImageFilter.MedianFilter(9)); e = m.filter(ImageFilter.FIND_EDGES).filter(ImageFilter.GaussianBlur(3)).point(lambda v: min(255, v * 3))
ImageChops.lighter(b.point(lambda v: int(min(255, v * 1.2) * .7)), e).convert('RGB').save('assets/marks/photo.png')
