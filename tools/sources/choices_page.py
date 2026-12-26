"""Build the pop-up picture chooser (choices/index.html and its contact sheets).

For every pop-up caption in data/type-high-content.js PICTURES (portrait pop-ups left out:
customer portraits stay as they are), shows the current picture and the alternatives listed in
tools/sources/popup-picks.txt, one line per caption:  <caption index>: <id> <id> ...
  S<n>  data/sources.js entry n      L<n>  data/library.js entry n
  C:<cut id>  a pop-up cut already made  X:<name>  one of EXTRA below
  A ! before an id marks Claude's pick; !keep marks keeping the current picture.
The page saves the choices in the browser and, published as an artifact, in its db (popupChoices).
Run:  python3 tools/sources/choices_page.py   (needs node and Pillow)
"""
import json, os, subprocess, html
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, 'choices')
EXTRA = {'whittington': ('assets/sources/extra/whittington-original-cut.png',
                         'Whittington: the cat catching rats on the table (original sheet, EBBA, Roxburghe III.470), as cut')}
TILE, COLS = 240, 8

js = r'''
global.window = {};
require('./data/type-high-content.js'); require('./data/sources.js');
const S = window.TYPE_HIGH_SOURCES; window.TYPE_HIGH_SOURCES = null;
require('./data/library.js'); const L = window.TYPE_HIGH_SOURCES; require('./data/woodcuts.js');
const C = window.TYPE_HIGH_CUTS;
console.log(JSON.stringify({ P:Object.entries(window.TYPE_HIGH.PICTURES),
  S:S.map(s => [s.file, s.title]), L:L.map(s => [s.file, s.title]),
  C:Object.fromEntries(Object.entries(C).map(([k, c]) => [k, [c.src, c.name || k, (c.cut && c.cut.src) || c.src]])) }));
'''
D = json.loads(subprocess.check_output(['node', '-e', js], cwd=ROOT))

def resolve(x):
    if x.startswith('S'): return D['S'][int(x[1:])]
    if x.startswith('L'): return D['L'][int(x[1:])]
    if x.startswith('C:'): return D['C'][x[2:]][:2]
    if x.startswith('X:'): return list(EXTRA[x[2:]])
    raise ValueError(x)

picks, fresh = {}, set()
for line in open(os.path.join(ROOT, 'tools/sources/popup-picks.txt')):
    head = line.split(':')[0].strip()
    if ':' in line and head.lstrip('*').isdigit():      # a * marks a caption asked again, with new pictures
        i, ids = line.split(':', 1); picks[int(head.lstrip('*'))] = ids.split()
        if head.startswith('*'): fresh.add(int(head.lstrip('*')))

tiles, items, dropped, short = [], [], [], []        # tiles: file paths; items: per caption
def tile_of(path):
    if path not in tiles: tiles.append(path)
    return tiles.index(path)
for i, (cap, cur) in enumerate(D['P']):
    if i not in picks: continue
    cf, cn, cs = (D['C'][cur] if cur in D['C'] else (cur, cur, cur))
    alts, seen = [], {cf, cs}      # a source already shown, as the current picture or cut, is shown once
    rec = None
    for x in picks[i]:
        if x == '!keep': rec = 'current'; continue
        if x.startswith('!'): x = x[1:]; rec = rec or x
        f, t = resolve(x); src = D['C'][x[2:]][2] if x.startswith('C:') else f
        if f in seen or src in seen: dropped.append((i, x)); continue
        seen |= {f, src}; alts.append({'id':x, 'title':t, 'file':f, 't':tile_of(f)})
    if len(alts) < 3: short.append((i, cap, len(alts)))
    items.append({'i':i, 'fresh':i in fresh, 'rec':rec, 'caption':cap, 'cur':{'id':cur, 'title':cn, 't':tile_of(cf)}, 'alts':alts})

os.makedirs(OUT, exist_ok=True)
for f in os.listdir(OUT):
    if f.startswith('sheet-'): os.remove(os.path.join(OUT, f))
per = COLS * COLS; pos = []
for s in range(0, len(tiles), per):
    chunk = tiles[s:s + per]; rows = (len(chunk) + COLS - 1) // COLS
    sheet = Image.new('RGB', (COLS * TILE, rows * TILE), 'white')
    for k, f in enumerate(chunk):
        im = Image.open(os.path.join(ROOT, f))
        if im.mode in ('RGBA', 'LA', 'P'):
            im = im.convert('RGBA'); bg = Image.new('RGBA', im.size, 'white'); bg.alpha_composite(im); im = bg
        im = im.convert('L'); im.thumbnail((TILE - 8, TILE - 8))
        x, y = (k % COLS) * TILE, (k // COLS) * TILE
        sheet.paste(im, (x + (TILE - im.width) // 2, y + (TILE - im.height) // 2))
        pos.append([s // per, x, y])
    sheet.save(os.path.join(OUT, 'sheet-%d.jpg' % (s // per)), quality=78, optimize=True)

import time
data = {'built':int(time.time() * 1000), 'tile':TILE, 'cols':COLS, 'sheets':[[c * TILE, ((len(tiles[s:s + per]) + COLS - 1) // COLS) * TILE]
        for c, s in [(COLS, s) for s in range(0, len(tiles), per)]], 'pos':pos, 'items':items}
tpl = open(os.path.join(ROOT, 'tools/sources/choices_template.html')).read()
open(os.path.join(OUT, 'index.html'), 'w').write(tpl.replace('/*DATA*/null', json.dumps(data, separators=(',', ':'))))
print('dropped as repeats:', dropped); print('fewer than three:', short)
print(len(items), 'captions,', len(tiles), 'pictures,', (len(tiles) + per - 1) // per, 'sheets')
