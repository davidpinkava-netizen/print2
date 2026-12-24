"""Cut the lines the interface is drawn with from the woodcut scans.

Each rule is a strip of a real block's frame: thresholded to pure black on
transparent, trimmed to the band the line wanders in, and saved to
assets/rules/<name>.png. The game tints them to the week's ink and lays
them round its panels, cards and buttons (see makeRules in prototype2.html).

Run: python3 tools/ui-rules.py
"""
from PIL import Image, ImageFilter
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, 'assets', 'sources')
OUT = os.path.join(ROOT, 'assets', 'rules')

# name: source, (x0, y0, x1, y1) of the strip, threshold, and the line(s) in it: the row each runs along
RULES = {
    'thin':   ('wf-mowingdevil.jpg',       (560, 60, 890, 88), 120, [0.5]),        # the inner line of the Mowing-Devil's frame
    'thick':  ('hanging-ladder-crowd.jpg', (130, 26, 690, 60), 128, [0.5]),        # the outer rule of the hanging, crowd and all
    'double': ('wf-mowingdevil.jpg',       (560, 40, 890, 88), 120, [0.3, 0.72]),  # the Mowing-Devil's thick and thin together
}

def cut(src, box, thr, lines):
    im = Image.open(os.path.join(SRC, src)).convert('L').crop(box)
    im = im.filter(ImageFilter.GaussianBlur(0.5))
    a = im.point(lambda v: 255 if v < thr else 0)
    # keep only the line: in each column, the run of ink that crosses (or comes nearest) the row the line
    # runs along, found as the inkiest row near each guess. Specks and the picture below are dropped.
    W, H = a.size; px = a.load()
    keep = Image.new('L', a.size, 0); kp = keep.load()
    for g in lines:
        lo, hi = int(H * max(0, g - 0.22)), int(H * min(1, g + 0.22))
        row = max(range(lo, hi), key=lambda y: sum(1 for x in range(W) if px[x, y]))
        for x in range(W):
            ys = [y for y in range(H) if px[x, y]]
            if not ys: continue
            near = min(ys, key=lambda y: abs(y - row))
            if abs(near - row) > H * 0.25: continue
            y0 = near
            while y0 > 0 and px[x, y0 - 1]: y0 -= 1
            y1 = near
            while y1 < H - 1 and px[x, y1 + 1]: y1 += 1
            for y in range(y0, y1 + 1): kp[x, y] = 255
    a = keep
    # trim to the rows that hold ink
    bb = a.getbbox()
    if bb: a = a.crop((0, bb[1], a.width, bb[3]))
    a = a.crop((5, 0, a.width - 5, a.height))
    # followed by its own mirror image, so the strip's two ends meet at the same height and it repeats without a jump
    from PIL import ImageOps
    a2 = Image.new('L', (a.width * 2, a.height), 0); a2.paste(a, (0, 0)); a2.paste(ImageOps.mirror(a), (a.width, 0))
    out = Image.new('RGBA', a2.size, (0, 0, 0, 0))
    out.putalpha(a2)
    return out

os.makedirs(OUT, exist_ok=True)
for name, (src, box, thr, lines) in RULES.items():
    im = cut(src, box, thr, lines)
    im.save(os.path.join(OUT, name + '.png'))
    print(name, im.size)
