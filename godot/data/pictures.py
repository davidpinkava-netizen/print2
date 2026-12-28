"""The pictures the orders need, from the web game's own files: blocks, faces and borders, as grey PNGs."""
import json, os
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.join(here, '..', '..'); art = os.path.join(here, '..', 'art')
d = json.load(open(os.path.join(here, 'orders.json')))
def flat(p):
    a = Image.open(p).convert('RGBA'); b = Image.new('RGBA', a.size, 'white'); b.alpha_composite(a); return b.convert('L')
def relief(a):
    """How high the cut wood stands: the black is left at full height, the rest slopes away from it, deeper where there is more room, with the furrows of the gouge."""
    s = 640 / max(a.size); a = a.resize((round(a.width * s), round(a.height * s)), Image.LANCZOS)
    black = np.asarray(a) < 128; d = distance_transform_edt(~black)
    deep = 1 - np.exp(-d / 2.2)
    y, x = np.mgrid[0:a.height, 0:a.width]; r = np.random.default_rng(3)
    way = gaussian_filter(r.standard_normal(black.shape), 40) * 60
    furrow = np.abs(np.sin((x * np.sin(way) + y * np.cos(way)) / 3.4)) * np.clip(d / 9, 0, 1) * .16
    return Image.fromarray(np.uint8(255 * np.clip(1 - deep + furrow * np.clip((d - 6) / 6, 0, 1), 0, 1)))
os.makedirs(f'{art}/relief', exist_ok=True)
for k in d['blocks']:
    a = flat(f'{root}/assets/cuts/{k}.png'); s = 960 / max(a.size); a = a.resize((round(a.width * s), round(a.height * s)), Image.LANCZOS); a.save(f'{art}/blocks/{k}.png')
    relief(a).save(f'{art}/relief/{k}.png')
for k, p in d['people'].items():
    if p['face']:
        a = Image.open(f'{root}/assets/portraits/{k}.jpg').convert('L'); a.thumbnail((560, 560), Image.LANCZOS); a.save(f'{art}/faces/{k}.png')
# a border is one tile, laid along each edge and turned with it; W x H is the page the type stands on
W, H = 1024, 1400
SPEC = json.load(open(os.path.join(here, 'borders.json')))
for k, s in SPEC.items():
    a = flat(f'{root}/assets/cuts/{k}.png').rotate(-90 * s.get('turn', 0), expand=True); t = s['thick']
    a = a.resize((max(1, round(a.width * t / a.height)), t), Image.LANCZOS)
    page = Image.new('L', (W, H), 255)
    for turn, n in ((0, W), (1, H), (2, W), (3, H)):
        inner = n if s['corner'] == 'mitre' else n - 2 * t; k2 = max(1, round(inner / a.width))
        strip = Image.new('L', (n, t), 255); x0 = (n - inner) // 2
        for i in range(k2):
            l, r = x0 + round(i * inner / k2), x0 + round((i + 1) * inner / k2); strip.paste(a.resize((r - l, t), Image.LANCZOS), (l, 0))
        if s['corner'] == 'mitre':
            m = Image.new('L', (n, t), 0)
            for y in range(t): m.paste(255, (y, y, n - y, y + 1))
        else:
            m = Image.new('L', (n, t), 255)
            c = Image.new('L', (t, t), 255); q = a.crop(((a.width - t) // 2, 0, (a.width + t) // 2, t)) if a.width > t else a; c.paste(q, ((t - q.width) // 2, 0)); strip.paste(c, (0, 0)); strip.paste(c, (n - t, 0))
        r = lambda im: im.rotate(-90 * turn, expand=True)
        at = [(0, 0), (W - t, 0), (0, H - t), (0, 0)][turn]; page.paste(r(strip), at, r(m))
    page.save(f'{art}/borders/{k}.png')

# the pictures of the stories and events: black or white only, as big as they are ever shown
st = json.load(open(os.path.join(here, 'stories.json'))); os.makedirs(f'{art}/pops', exist_ok=True)
for k in st['gear']: a = flat(f'{root}/assets/cuts/gear{k}.png'); a.thumbnail((360, 300), Image.LANCZOS); a.quantize(16).save(f'{art}/pops/gear{k}.png', optimize=True)
pops = {x['art'] for x in st['stories'] + st['fortunes'] + list(st['world'].values())} | {'poplondon', 'popprintshop', 'poppillory', 'popwagon', 'popcounting', 'popbonfire', 'popcountryman', 'popprisonrider'}
for k in sorted(p for p in pops if p and not p.startswith('face:')):
    a = flat(f'{root}/assets/cuts/{k}.png'); s = min(1, 860 / a.width, 720 / a.height); a = a.resize((round(a.width * s), round(a.height * s)), Image.LANCZOS)
    a.quantize(16).save(f'{art}/pops/{k}.png', optimize=True)
