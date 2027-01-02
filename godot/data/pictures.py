"""The pictures the orders need, from the web game's own files: blocks, faces and borders, as grey PNGs."""
import json, os, subprocess, sys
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
# ---- the pieces of the figure pictures: DOT dots to the web game's unit (a picture is 300 units high), clear round the outline
DOT = 2.4
def fine(a, w, h):
    """Few greys, clear outside: laid beside each other as the web lays them."""
    a = a.convert('RGBA'); s = min(1, w * DOT / a.width, h * DOT / a.height); b = Image.new('RGBA', a.size, (255, 255, 255, 0)); b.alpha_composite(a)
    # shrunk by what each dot covers, so that the clear part never bleeds dark into the edge
    g = np.asarray(b).astype(float); al = g[..., 3:] / 255; k = np.concatenate([g[..., :3] * al, al * 255], 2)
    size = (max(1, round(a.width * s)), max(1, round(a.height * s)))
    ch = [np.asarray(Image.fromarray(k[..., i].astype('float32')).resize(size, Image.BOX if s < .5 else Image.LANCZOS)) for i in (0, 3)]
    al = np.clip(ch[1], 0, 255); v = np.where(al > 0, np.clip(ch[0] / np.maximum(al, 1e-3) * 255, 0, 255), 255)
    a_, v_ = np.round(al / 85).astype(int), np.round(v / 51).astype(int); v_[a_ == 0] = 5   # four steps of clearness, six of grey
    im = Image.fromarray(np.uint8(a_ * 6 + v_), 'P'); im.putpalette([x for i in range(24) for x in [i % 6 * 51] * 3])
    im.info['transparency'] = bytes(i // 6 * 85 for i in range(24)); return im
def pieces():
    d = json.load(open(os.path.join(here, 'designs.json'))); os.makedirs(f'{art}/parts', exist_ok=True); total = 0
    for k, p in d['parts'].items():
        if p['none'] or p.get('retired'): continue
        at = p['at']; f = f'{art}/parts/{k}.png'
        if p['slot'] == 'border': a = Image.open(f'{root}/assets/cuts/{p["src"]}.png'); a = a.rotate(-at['turn'], expand=True); w, h = 1e9, 24   # one tile, lying along the top edge
        elif p.get('drawn'):   # the web game's own drawing, not a cut
            svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -85 40 100" width="400" height="1000" style="color:#000">{p["drawn"].replace("var(--ink)", "#000").replace("var(--paper)", "#fff")}</svg>'
            t = '/tmp/drawn'; open(t + '.html', 'w').write(f'<body style="margin:0;background:transparent">{svg}')
            subprocess.run(['node', '-e', f"const {{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const g=await b.newPage({{viewport:{{width:400,height:1000}}}});await g.goto('file://{t}.html');await g.screenshot({{path:'{t}.png',omitBackground:true}});await b.close()}})()"], check=True)
            a = Image.open(t + '.png'); w, h = at['w'], at['h']
        else:
            a = Image.open(f'{root}/assets/cuts/{p["src"]}.png')
            if p['slot'] == 'scene': w, h = at['w'], 300
            elif p['slot'] == 'head': b = max([x for x in d['parts'].values() if x.get('natural') == k] or [None], key=lambda x: x['at'].get('face', 30) if x else 30); s = (b['at'].get('face', 30) if b else 30) / at['face']; w, h = at['w'] * s, at['h'] * s
            elif p['slot'] == 'base': w, h = at['w'], at['h']
            else: s = min((95 if p['slot'] == 'decor' else 220) / at['w'], at['size'] / at['h']); w, h = at['w'] * s, at['h'] * s
        fine(a, w, h).save(f, optimize=True); total += os.path.getsize(f)
    a = Image.open(f'{root}/assets/rules/double.png'); fine(a, 1e9, 24).save(f'{art}/parts/noborder.png', optimize=True)
    print(round(total / 1e6, 1), 'MB of pieces')
def blocks():
    os.makedirs(f'{art}/relief', exist_ok=True)
    for k in d['blocks']:
        a = flat(f'{root}/assets/cuts/{k}.png'); s = 960 / max(a.size); a = a.resize((round(a.width * s), round(a.height * s)), Image.LANCZOS); a.point(lambda v: round(v / 255 * 7) * 255 // 7).save(f'{art}/blocks/{k}.png', optimize=True)   # eight greys: the web page's one file has a limit
        r = relief(a); r.thumbnail((480, 480), Image.LANCZOS); r.save(f'{art}/relief/{k}.png', optimize=True)
if sys.argv[1:] == ['blocks']: blocks(); sys.exit()
if sys.argv[1:] == ['parts']: pieces(); sys.exit()
pieces()
blocks()
for k, p in d['people'].items():
    if p['face']:
        a = Image.open(f'{root}/assets/portraits/{k}.jpg').convert('L'); a.thumbnail((560, 560), Image.LANCZOS); a.save(f'{art}/faces/{k}.png')
# a border is one tile, laid along each edge and turned with it; W x H is the page the type stands on
W, H = 1024, 1400
SPEC = json.load(open(os.path.join(here, 'borders.json')))
for k, s in SPEC.items():
    a = flat(f'{root}/' + s.get('src', f'assets/cuts/{k}.png')).rotate(-90 * s.get('turn', 0), expand=True); t = s['thick']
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
