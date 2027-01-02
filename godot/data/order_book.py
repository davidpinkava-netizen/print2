"""The open page of the order book on the table in the hearth room: python3 godot/data/order_book.py -> art/strewn/order-book.png. A secretary hand, seen from too far off to read."""
import os, numpy as np
from PIL import Image, ImageDraw, ImageFilter
r = np.random.default_rng(1647); K = 2; W, H = 1120, 800; im = Image.new('L', (W * K, H * K), 255); d = ImageDraw.Draw(im)
def stroke(p, w):
    for a, b in zip(p, p[1:]):
        t = w * (1.25 if b[1] > a[1] + .6 else .62); d.line([a[0] * K, a[1] * K, b[0] * K, b[1] * K], fill=0, width=max(1, round(t * 1.5 * K)))
def word(x, y, n, s=1.0, w=1.5):
    p = []; px = x
    for i in range(n):
        k = r.integers(0, 8); u = np.linspace(0, 1, 9); wide = s * (6.5 if k in (2, 5) else 4.6); up = s * (15 if k in (0, 3) else 7); dn = s * (9 if k in (4, 6) else 0)
        ys = -up * np.sin(u * np.pi) ** .8 + dn * np.clip(np.sin(u * 2 * np.pi - 1.0), 0, 1); xs = px + wide * u + s * (3.2 * np.sin(u * np.pi) - 2.2 * np.sin(u * 2 * np.pi) * (k % 2)); p += [(a, y + b) for a, b in zip(xs, ys)]; px += wide
    stroke(p, w); return px
def line(x0, x1, y, s=1.0, w=1.5):
    x = x0
    while True:
        n = int(r.integers(2, 9)); 
        if x + n * 5 * s > x1: return x
        x = word(x, y + r.normal(0, .6), n, s, w) + 7 * s
for side in (0, 1):
    ox = 46 + side * 560; x1 = ox + 468
    for x in (ox + 62, ox + 380, ox + 424): d.line([x * K, 46 * K, (x + r.normal(0, 1)) * K, 764 * K], fill=120, width=K)
    line(ox + 150, ox + 340, 42, 1.5, 2.2); y = 84
    while y < 740 - (190 if side else 0):
        word(ox + 6, y, 4, 1.05, 1.6); rows = int(r.integers(2, 4)); top = y
        for q in range(rows): line(ox + 72, ox + (372 if q < rows - 1 else r.integers(180, 360)), y, 1.0 if q else 1.15, 1.9 if q == 0 else 1.35); y += 25
        word(ox + 388, y - 25, 3, 1.0, 1.5); word(ox + 430, y - 25, 4, 1.0, 1.5)
        if r.random() < (.62 if side == 0 else .2): stroke([(ox + 66, top - 12 + r.normal(0, 3)), (ox + 220, (top + y) / 2 - 14), (ox + 374, y - 30)], 2.0)   # done, and struck out
        y += 17
for _ in range(7): x, y, a = r.uniform(40, 1080), r.uniform(60, 760), r.uniform(1.5, 6); d.ellipse([(x - a) * K, (y - a) * K, (x + a) * K, (y + a * 1.1) * K], fill=30)
im = im.filter(ImageFilter.GaussianBlur(.8)).resize((W, H), Image.LANCZOS); im.quantize(16).convert('L').save(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art', 'strewn', 'order-book.png'), optimize=True)
