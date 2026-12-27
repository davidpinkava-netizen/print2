#!/usr/bin/env python3
"""Turn a photograph of old paper into ink marks for the delivered sheet: no greys, only ink or paper.

    python3 tools/paper/engrave.py SRC OUT.png --mode hatch|stipple|cross [--width 1000] [--crop x0,y0,x1,y1] [--mirror] [--gain 2.4]

Reads the paper's darkness (stains, toning, foxing, fibres), then draws it the way an engraver would:
  stipple  dots, denser where the paper is darker
  hatch    diagonal lines that thicken where it's darker
  cross    hatch, with a second set of lines across the darkest parts
Writes a PNG whose alpha is the ink (1-bit): the game tints it with the week's ink.
"""
import argparse, math, random
from PIL import Image, ImageFilter, ImageOps

ap = argparse.ArgumentParser()
ap.add_argument('src'); ap.add_argument('out')
ap.add_argument('--mode', default='hatch'); ap.add_argument('--width', type=int, default=1000)
ap.add_argument('--crop'); ap.add_argument('--mirror', action='store_true'); ap.add_argument('--aspect', type=float, default=1.47)
ap.add_argument('--gain', type=float, default=0.55); ap.add_argument('--gamma', type=float, default=1.6); ap.add_argument('--flat', type=float, default=0.6); ap.add_argument('--floor', type=float, default=0.0); ap.add_argument('--blur', type=float, default=1.0); ap.add_argument('--period', type=float, default=5.0); ap.add_argument('--seed', type=int, default=7)
a = ap.parse_args()
im = Image.open(a.src).convert('L')
if a.crop: im = im.crop(tuple(int(v) for v in a.crop.split(',')))
if a.mirror: m = Image.new('L', (im.width, im.height * 2)); m.paste(im, (0, 0)); m.paste(ImageOps.flip(im), (0, im.height)); im = m
H = int(a.width * a.aspect)
im = ImageOps.fit(im, (a.width, H), Image.LANCZOS)
im = im.filter(ImageFilter.GaussianBlur(a.blur))
# take out the photograph's lighting (a broad blur), keeping some of the sheet's overall toning (--flat)
big = im.filter(ImageFilter.GaussianBlur(a.width / 8))
mean = sum(big.resize((20, 30)).getdata()) / 600
im = Image.eval(Image.merge('L', [im]), lambda v: v)
I, B = im.load(), big.load()
flat = Image.new('L', im.size); F = flat.load()
for y in range(im.height):
    for x in range(im.width): F[x, y] = max(0, min(255, int(I[x, y] - a.flat * (B[x, y] - mean))))
px = sorted(flat.resize((60, 90)).getdata()); hi = px[int(len(px) * 0.97)]; lo = px[int(len(px) * 0.003)]
d = flat.point(lambda v: max(0, min(255, int(((max(0, hi - v) / max(1, hi - lo)) ** a.gamma) * 255 * a.gain * 1.8))))
D = d.load(); out = Image.new('LA', (a.width, H), (0, 0)); O = out.load()
random.seed(a.seed); P = a.period
for y in range(H):
    for x in range(a.width):
        t = max(0.0, (D[x, y] / 255.0 - a.floor) / (1 - a.floor))
        on = False
        if a.mode == 'stipple':
            on = random.random() < t * 0.4
        else:
            f = ((x + y) / P) % 1.0           # 45 degree lines
            on = f < min(0.38, t * 0.5)
            if a.mode == 'cross' and t > 0.45:
                g = ((x - y) / P) % 1.0
                on = on or g < min(0.3, (t - 0.45) * 0.6)
        if on: O[x, y] = (0, 255)
out.save(a.out, optimize=True)
print(a.out, out.size)
