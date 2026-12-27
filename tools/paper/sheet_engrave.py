#!/usr/bin/env python3
"""Two steps for the delivered sheet.

1. realistic: the plain sheet (a screenshot of the game's sheet) is printed onto a real 1640s leaf:
   ink that spreads and takes unevenly, type bitten into the paper, the paper's own stains and toning.
2. engraved: that whole picture, paper and all, redrawn as an engraving would draw it, so no plain paper is left:
   lines  one set of swelling lines that follow the page
   cross  lines, with a second set across the darker parts
   stipple dots, bigger where it's darker

    python3 tools/paper/sheet_engrave.py SHEET.png PAPER.jpg OUTDIR [--crop x0,y0,x1,y1] [--ink R,G,B] [--paper R,G,B] [--seed N]

Writes OUTDIR/realistic.png and OUTDIR/engraved-{lines,cross,stipple}.png, all in two colours (plus anti-aliased edges).
"""
import argparse, os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

ap = argparse.ArgumentParser()
ap.add_argument('sheet'); ap.add_argument('paper'); ap.add_argument('out')
ap.add_argument('--crop'); ap.add_argument('--ink', default='38,32,28'); ap.add_argument('--paper-col', default='238,231,214')
ap.add_argument('--seed', type=int, default=4); ap.add_argument('--paper-k', type=float, default=0.5); ap.add_argument('--solid', type=float, default=0.42); ap.add_argument('--lines', type=float, default=0.4);
ap.add_argument('--pull2', type=float, default=1.0)   # ink of the second pull (lower half) against the first; 1 = even
ap.add_argument('--seam', type=float, default=0.0)    # how plainly the two pulls meet (0..1)
ap.add_argument('--holes', action='store_true')       # the two point holes in the margins
ap.add_argument('--folds', type=float, default=0.0)   # sold folded in four: how worn the creases are (0..1)
ap.add_argument('--frisket', type=float, default=0.0) # careless frisket: share of the right edge left unprinted
ap.add_argument('--skew', type=float, default=0.0)    # the printed block a little crooked on the sheet (degrees)
ap.add_argument('--period', type=float, default=9.0)
ap.add_argument('--slur', type=float, default=0.0)   # the paper slid during the pull: doubled edges (pixels)
ap.add_argument('--fill', type=float, default=0.0)   # over-inked: counters fill and strokes swell (0..1)
ap.add_argument('--pick', type=float, default=0.0)   # tacky ink pulls fibres off: white flecks in heavy blacks (0..1)
ap.add_argument('--cut', default='')                 # where the woodcut sits: x,y,w,h in pixels of SHEET
ap.add_argument('--cracks', type=int, default=0)     # cracks along the grain of the block (worn cut)
ap.add_argument('--worms', type=int, default=0)      # wormholes in the block
ap.add_argument('--thumb', default='')               # a real inked thumbprint (alpha PNG) ...
ap.add_argument('--thumb-at', default='0.86,0.9,0.16,-20')  # ... at x,y (share of the sheet), width (share), turn (degrees)
ap.add_argument('--uneven', type=float, default=0.0)  # how unevenly the ink balls inked the forme: lighter patches in the type (0..1)
a = ap.parse_args()
os.makedirs(a.out, exist_ok=True)
rng = np.random.default_rng(a.seed)
INK = np.array([int(v) for v in a.ink.split(',')], float); PAP = np.array([int(v) for v in a.paper_col.split(',')], float)

# ---- the plain sheet: how much ink is meant to be at each point (0..1)
s = np.asarray(Image.open(a.sheet).convert('L'), float)
H, W = s.shape
hi, lo = np.percentile(s, 90), np.percentile(s, 0.5)
ink = np.clip((hi - s) / (hi - lo), 0, 1)

# ---- step 1: printed for real
def noise(scale, octaves=3):
    n = np.zeros((H, W))
    for o in range(octaves):
        sc = scale / (2 ** o)
        small = rng.standard_normal((max(2, int(H / sc)), max(2, int(W / sc))))
        n += nd.zoom(small, (H / small.shape[0], W / small.shape[1]), order=3)[:H, :W] / (2 ** o)
    return (n - n.mean()) / (n.std() + 1e-9)

if a.fill:  # over-inked: the counters of e, a, o close up and strokes thicken
    k = 1 + int(round(4 * a.fill))
    ink = np.maximum(ink, nd.grey_closing(ink, size=(k, k)) * 0.95)
    ink = np.maximum(ink, nd.grey_dilation(ink, size=(1 + int(a.fill * 2), 1 + int(a.fill * 2))) * 0.8)
if a.slur:  # the sheet slid a hair as the platen came down: every stroke gets a ghost edge
    sl = int(round(a.slur))
    ink = np.maximum(ink, 0.8 * np.roll(np.roll(ink, sl, 0), max(1, sl // 2), 1))
if a.skew: ink = nd.rotate(ink, a.skew, reshape=False, order=1)
# two pulls of the press: the lower half comes from the second pull, which can take more or less ink and sit a hair off
mid = int(H * (0.5 + rng.uniform(-0.03, 0.03)))
if a.seam:
    low = np.roll(ink[mid:], int(round(2 * a.seam)), axis=1)
    ink = np.vstack([ink[:mid], low])
# a careless frisket covers a strip of the forme, and that part never prints
if a.frisket:
    fx = int(W * (1 - a.frisket)); edge = fx + (6 * np.sin(np.arange(H) / 37)).astype(int)
    ink = np.where(xx_ := (np.arange(W)[None, :] > edge[:, None]), 0, ink)
spread = nd.gaussian_filter(ink, 0.9)                                  # ink squashes out a little
ink_r = np.clip(spread * 1.25 - 0.1, 0, 1)
take = np.clip(1 - 0.22 * np.clip(noise(40) + 0.6 * noise(6, 2), 0, None), 0.45, 1)  # some places take less ink
ink_r *= take
pull = np.ones((H, W)); pull[mid:] = a.pull2
pull = nd.gaussian_filter(pull, (6, 0))
ink_r = np.clip(ink_r * pull, 0, 1)
ink_r = np.maximum(ink_r, np.clip(nd.gaussian_filter(ink, 3.0) - 0.55, 0, 1) * 0.35)  # a faint squeeze round heavy strokes
bite = nd.gaussian_filter(ink, 2.2)                                    # type pressed into the paper: shadow below-right, light above-left
bite = (np.roll(np.roll(bite, 3, 0), 3, 1) - np.roll(np.roll(bite, -2, 0), -2, 1))

p = Image.open(a.paper).convert('L')
if a.crop: p = p.crop(tuple(int(v) for v in a.crop.split(',')))
p = np.asarray(p.resize((W, H), Image.LANCZOS), float)
light = nd.gaussian_filter(p, W / 6)                                   # take out half the photograph's lighting
p = p - 0.5 * (light - light.mean())
ph, pl = np.percentile(p, 99), np.percentile(p, 1)
paper_d = np.clip((ph - p) / (ph - pl), 0, 1) ** 1.3 * a.paper_k                   # paper darkness: stains, foxing, fibres
paper_d = np.clip(paper_d + 0.04 + 0.12 * bite, 0, 1)
if a.seam:  # where the two pulls overlap the platen leaves a faint line
    band = np.exp(-((np.arange(H) - mid) / 2.5) ** 2)[:, None]
    paper_d = np.clip(paper_d + 0.18 * a.seam * band * (0.6 + 0.4 * np.clip(noise(30, 2), -1, 1)), 0, 1)
if a.folds:  # sold folded in four: a crease down the middle and across, worn darker, and the ink rubbed on it
    yy0, xx0 = np.mgrid[0:H, 0:W]
    fy = H * 0.5 + 4 * np.sin(xx0 / 140); fx2 = W * 0.5 + 3 * np.sin(yy0 / 170)
    cr = np.maximum(np.exp(-((yy0 - fy) / 2.0) ** 2), np.exp(-((xx0 - fx2) / 2.0) ** 2))
    wide = np.maximum(np.exp(-((yy0 - fy) / 14) ** 2), np.exp(-((xx0 - fx2) / 14) ** 2))
    paper_d = np.clip(paper_d + a.folds * (0.35 * cr + 0.07 * wide) * (0.7 + 0.3 * np.clip(noise(20, 2), -1, 1)), 0, 1)
    ink_r = ink_r * (1 - 0.45 * a.folds * cr)
if a.holes:  # the points: a pin hole in each side margin, the paper pushed up round it
    for hx in (int(W * 0.035), int(W * 0.965)):
        hy = int(H * 0.5 + rng.uniform(-8, 8)); r = np.hypot(np.arange(H)[:, None] - hy, np.arange(W)[None, :] - hx)
        paper_d = np.clip(paper_d + 0.35 * np.exp(-((r - 5) / 2.2) ** 2) + (r < 3.2), 0, 1)

D = 1 - (1 - paper_d) * (1 - 0.96 * ink_r)                             # total darkness, 0 = clean paper, 1 = solid ink

def colour(d):
    d = d[..., None]
    return Image.fromarray((PAP * (1 - d) + INK * d).astype(np.uint8))

colour(D).save(os.path.join(a.out, 'realistic.png'))

# ---- step 2: the whole picture engraved
yy, xx = np.mgrid[0:H, 0:W].astype(float)
P = a.period
# the type and cut are cut solid, as an engraver copying a printed sheet would; the lines are spent on the paper
solid = np.maximum(nd.gaussian_filter(ink_r, 0.5), ink * pull * np.where(pull < 1, take, 1)) > a.solid
Dl = nd.gaussian_filter(paper_d, 1.2)
warp = 2.2 * np.sin(yy / 210 + 0.7 * np.sin(xx / 330)) + 2.5 * nd.gaussian_filter(paper_d, 10)  # lines curve gently and swell round forms
def lines(angle, w):
    c, s_ = np.cos(np.radians(angle)), np.sin(np.radians(angle))
    ph = ((xx * c + yy * s_) / P + warp) % 1.0
    return np.abs(ph - 0.5) * 2 > 1 - w                                # a line wide w (share of the period)

out_lines = lines(38, np.clip(0.04 + 1.1 * Dl, 0, 0.8)) | solid
first = lines(38, np.clip(0.04 + 1.0 * Dl, 0, 0.5))
second = lines(-40, np.clip((Dl - 0.22) * 1.3, 0, 0.45))
third = lines(90, np.clip((Dl - 0.42) * 1.6, 0, 0.5))
out_cross = first | second | third | solid

cell = P * 0.95                                                        # stipple: one dot per jittered cell
gy, gx = np.floor(yy / cell), np.floor(xx / cell)
jit = rng.uniform(-0.28, 0.28, (int(H / cell) + 2, int(W / cell) + 2, 2))
cy = (gy + 0.5 + jit[gy.astype(int), gx.astype(int), 0]) * cell
cx = (gx + 0.5 + jit[gy.astype(int), gx.astype(int), 1]) * cell
dist = np.hypot(yy - cy, xx - cx) / (cell / 2)
out_st = (dist < np.clip(0.16 + 1.15 * np.sqrt(Dl), 0, 1.5)) | solid

# A in two colours: the realistic print with 40 in the hundred of the crosshatch, broken into ink-or-paper dots (error diffusion)
def dither(t):
    t = t.copy(); h, w = t.shape; out = np.zeros_like(t, bool)
    for y in range(h):
        row = t[y]
        for x in range(w):
            v = row[x]; o = v > 0.5; out[y, x] = o; e = v - o
            if x + 1 < w: row[x + 1] += e * 7 / 16
            if y + 1 < h:
                if x: t[y + 1, x - 1] += e * 3 / 16
                t[y + 1, x] += e * 5 / 16
                if x + 1 < w: t[y + 1, x + 1] += e / 16
    return out
tone = np.clip((1 - a.lines) * D + a.lines * out_cross, 0, 1)
# uneven inking: broad patches where the balls left less ink, and smaller ones; light type turns speckled, never fainter than 0.62
patch = np.clip(0.75 * noise(160, 2) + 0.45 * noise(28, 2), 0, None)
inkv = np.clip(1 - a.uneven * 0.28 * patch, 0.62, 1)
# where less ink reached the paper, the type doesn't go grey: it breaks up along the paper's grain, leaving crisp specks of paper
from scipy.special import ndtr
grain = ndtr(0.8 * noise(5, 2) + 0.6 * rng.standard_normal((H, W)))     # 0..1, clumped at the size of paper fibres
weight = np.clip(nd.gaussian_filter(ink, 2.5) * 1.6, 0.25, 1)  # thin strokes of small type are spared most
missing = solid & (grain < (1 - inkv) * 1.6 * weight)
yy_, xx_ = np.mgrid[0:H, 0:W]
if a.pick:  # flecks of paper torn up by tacky ink, only in the heavy blacks
    heavy = nd.gaussian_filter(ink, 4) > 0.7
    flecks = nd.binary_dilation(heavy & (rng.random((H, W)) < 0.012 * a.pick), iterations=1)
    missing |= solid & flecks
if a.cut and (a.cracks or a.worms):
    cx0, cy0, cw, ch = [float(v) for v in a.cut.split(',')]
    inbox = (xx_ > cx0) & (xx_ < cx0 + cw) & (yy_ > cy0) & (yy_ < cy0 + ch)
    for c in range(a.cracks):  # a split runs with the grain, down the block, wandering a little
        x0 = cx0 + cw * rng.uniform(0.25, 0.75); y0 = cy0 + ch * rng.uniform(0, 0.3); y1 = y0 + ch * rng.uniform(0.35, 0.8)
        path = x0 + 4 * np.sin((yy_ - y0) / rng.uniform(30, 60)) + 0.04 * (yy_ - y0)
        wid = 0.6 + 1.2 * np.clip((yy_ - y0) / (y1 - y0 + 1), 0, 1) * (1 - np.clip((yy_ - y0) / (y1 - y0 + 1), 0, 1)) * 4
        missing |= solid & inbox & (np.abs(xx_ - path) < wid) & (yy_ > y0) & (yy_ < y1)
    for w_ in range(a.worms):  # wormholes: small round holes that print as white
        wx = cx0 + cw * rng.uniform(0.15, 0.85); wy = cy0 + ch * rng.uniform(0.1, 0.9); wr = rng.uniform(2.2, 4.0)
        missing |= solid & (np.hypot(xx_ - wx, yy_ - wy) < wr)
out_dither = dither(np.where(solid, 1.0, tone)) & ~missing | (solid & ~missing)
if a.thumb:  # the pressman's inky thumb, from a real print
    tx, ty, tw, tr = [float(v) for v in a.thumb_at.split(',')]
    t = Image.open(a.thumb).getchannel('A'); tw_px = int(W * tw); t = t.resize((tw_px, int(tw_px * t.height / t.width)), Image.LANCZOS).rotate(tr, expand=True, resample=Image.BICUBIC)
    T = np.zeros((H, W)); px0, py0 = int(W * tx - t.width / 2), int(H * ty - t.height / 2)
    tt = np.asarray(t, float) / 255; y_a, x_a = max(0, py0), max(0, px0); y_b, x_b = min(H, py0 + t.height), min(W, px0 + t.width)
    T[y_a:y_b, x_a:x_b] = tt[y_a - py0:y_b - py0, x_a - px0:x_b - px0]
    # a stray thumb is soft: ridges half filled, patchy ink, and a slight slide as it lifted
    T = nd.gaussian_filter(T, 0.7)
    T = np.maximum(T, 0.4 * np.roll(np.roll(T, 2, 0), 1, 1))
    patchy = np.clip(0.75 + 0.35 * noise(18, 2), 0.25, 1)
    tt = np.clip(T * 1.05 * patchy, 0, 1)
    out_dither |= dither(tt) & (T > 0.04)

for name, m in [('lines', out_lines), ('cross', out_cross), ('stipple', out_st), ('dither', out_dither)]:
    colour(m.astype(float)).save(os.path.join(a.out, 'engraved-%s.png' % name))
print('ok', W, H)
