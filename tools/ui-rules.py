"""Cut the lines the interface is drawn with from the woodcut scans.

Each rule is a strip of a real block's frame: thresholded to pure black on
transparent, set straight (keeping a pixel of the cut's rough edge), and saved to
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

# How far a line's thickness may stray from its usual width, in pixels of the scan: the woodcut's rough
# edge is kept, its drift up and down and its breaks are not (a straight rule reads better on a page).
ROUGH = 1
# Per rule, how many columns the rough edge is evened over (1: as cut, the woodcut's own edge). The thick
# and double rules keep the block's edge; the thin rule, drawn round small cards and buttons, is evened over
# its whole length into a clean, straight line of the cut's own weight.
SMOOTH = {'thin': 10 ** 6}

def cut(src, box, thr, lines, smooth=1):
    from PIL import ImageOps
    im = Image.open(os.path.join(SRC, src)).convert('L').crop(box)
    im = im.filter(ImageFilter.GaussianBlur(0.5))
    a = im.point(lambda v: 255 if v < thr else 0)
    W, H = a.size; px = a.load()
    # each line: in each column, the run of ink that crosses (or comes nearest) the row it runs along
    runs = []
    for g in lines:
        lo, hi = int(H * max(0, g - 0.22)), int(H * min(1, g + 0.22))
        row = max(range(lo, hi), key=lambda y: sum(1 for x in range(W) if px[x, y]))
        col = []
        for x in range(W):
            ys = [y for y in range(H) if px[x, y]]
            near = min(ys, key=lambda y: abs(y - row)) if ys else None
            if near is None or abs(near - row) > H * 0.25: col.append(None); continue
            y0 = near
            while y0 > 0 and px[x, y0 - 1]: y0 -= 1
            y1 = near
            while y1 < H - 1 and px[x, y1 + 1]: y1 += 1
            col.append((y0, y1))
        runs.append(col)
    # laid out straight: each line at its usual height and width, its edge only a pixel rough either way
    med = lambda v: sorted(v)[len(v) // 2]
    thick = [med([b - a_ + 1 for r in col if r for a_, b in [r]]) for col in runs]
    mids = [med([(r[0] + r[1]) / 2 for r in col if r]) for col in runs]
    top = min(m - t / 2 for m, t in zip(mids, thick)) - ROUGH - 1
    Hh = int(max(m + t / 2 for m, t in zip(mids, thick)) - top + ROUGH + 2)
    out = Image.new('L', (W, Hh), 0); op = out.load()
    for col, t, m in zip(runs, thick, mids):
        prev = (t, 0); raw = []
        for x in range(W):
            r = col[x]
            if r:
                tt = max(t - ROUGH, min(t + ROUGH, r[1] - r[0] + 1))
                # which way the extra (or missing) ink goes: as in the scan, above or below
                off = max(-ROUGH, min(ROUGH, round((r[0] + r[1]) / 2 - m)))
                prev = (tt, off)
            raw.append(prev)
        if smooth == 1:
            for x, (tt, off) in enumerate(raw):
                y0 = round(m - top - tt / 2 + off / 2)
                for y in range(y0, y0 + tt): op[x, y] = 255
            continue
        # evened over a few columns, with soft edges: the line swells and thins gently instead of jumping a pixel
        k = smooth // 2
        for x in range(W):
            win = raw[max(0, x - k):x + k + 1]
            tt = sum(v[0] for v in win) / len(win); off = sum(v[1] for v in win) / len(win)
            yc = m - top + off / 2; y_lo, y_hi = yc - tt / 2, yc + tt / 2
            for y in range(int(y_lo), int(y_hi) + 1):
                cover = max(0.0, min(y + 1, y_hi) - max(y, y_lo))
                if cover > 0: op[x, y] = max(op[x, y], int(255 * cover))
    a = out.crop((5, 0, W - 5, Hh))
    # followed by its own mirror image, so the strip's two ends meet and it repeats without a jump
    a2 = Image.new('L', (a.width * 2, a.height), 0); a2.paste(a, (0, 0)); a2.paste(ImageOps.mirror(a), (a.width, 0))
    res = Image.new('RGBA', a2.size, (0, 0, 0, 0))
    res.putalpha(a2)
    return res

os.makedirs(OUT, exist_ok=True)
for name, (src, box, thr, lines) in RULES.items():
    im = cut(src, box, thr, lines, SMOOTH.get(name, 1))
    im.save(os.path.join(OUT, name + '.png'))
    print(name, im.size)
