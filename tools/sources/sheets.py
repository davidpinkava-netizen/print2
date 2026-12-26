#!/usr/bin/env python3
"""Pack the source pictures onto a few big sheets, for the published artifact.

The artifact may hold only so many files, and the source pictures (one file
each) were most of them. This packs every picture in data/sources.js, and the
portrait engravings in data/portraits.js, at full size onto JPEG sheets in
assets/sources/sheets/, and writes data/source-sheets.js: for each picture,
the sheet and the box it sits in. The Picture Store (gallery.html) and the
cut editor take a picture from its sheet (data/source-sheets.js,
typeHighSource); the originals stay in the repository, and tools/woodcuts/
build.js still cuts from them.

Run it after adding source pictures:   python3 tools/sources/sheets.py
Then publish assets/sources/sheets/ and data/source-sheets.js with the rest.
With --library it packs the Picture Library (data/library.js) instead.
"""
import json, os, glob
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SHEET_W, SHEET_H, GAP = 4096, 4096, 2      # 16.7 million pixels: inside every browser's canvas limit
import sys
LIB = '--library' in sys.argv           # the Picture Library: data/library.js -> assets/library/sheets/, data/library-sheets.js
REL_DIR = 'assets/library/sheets' if LIB else 'assets/sources/sheets'
OUT_DIR = os.path.join(ROOT, REL_DIR)
MAP = os.path.join(ROOT, 'data', 'library-sheets.js' if LIB else 'source-sheets.js')

def listed():
    files = []
    s = open(os.path.join(ROOT, 'data', 'library.js' if LIB else 'sources.js')).read()
    files += [x['file'] for x in json.loads(s[s.index('['):s.rindex(']') + 1])]
    if LIB: return files
    p = open(os.path.join(ROOT, 'data', 'portraits.js')).read()
    files += [r['src'] for r in json.loads(p[p.index('{'):p.rindex('}') + 1]).values()]
    seen, out = set(), []
    for f in files:
        if f not in seen and os.path.exists(os.path.join(ROOT, f)): seen.add(f); out.append(f)
    return out

def flat(im):
    if im.mode in ('RGBA', 'LA') or (im.mode == 'P' and 'transparency' in im.info):
        im = im.convert('RGBA'); bg = Image.new('RGB', im.size, 'white'); bg.paste(im, mask=im.split()[-1]); return bg
    return im.convert('RGB')

def pack(items):
    """Shelf packing, tallest first: [(file, w, h)] -> {file: (sheet, x, y)}."""
    items = sorted(items, key=lambda t: (-t[2], -t[1]))
    sheets, place = [], {}             # each sheet: list of shelves [y, height, x used]
    for f, w, h in items:
        assert w <= SHEET_W and h <= SHEET_H, f + ' is bigger than a sheet'
        done = False
        for si, shelves in enumerate(sheets):
            for sh in shelves:
                if h <= sh[1] and sh[2] + w <= SHEET_W:
                    place[f] = (si, sh[2], sh[0]); sh[2] += w + GAP; done = True; break
            if done: break
            top = shelves[-1][0] + shelves[-1][1] + GAP if shelves else 0
            if top + h <= SHEET_H:
                shelves.append([top, h, w + GAP]); place[f] = (si, 0, top); done = True; break
        if not done:
            sheets.append([[0, h, w + GAP]]); place[f] = (len(sheets) - 1, 0, 0)
    heights = [max(s[0] + s[1] for s in shelves) for shelves in sheets]
    return place, heights

def previous():
    """The placements in the last data/source-sheets.js whose sheets are still on disk."""
    p = MAP
    if not os.path.exists(p): return {}
    s = open(p).read(); s = s[s.index('{'):s.index('\n};') + 2]
    old = json.loads(s)
    if not all(os.path.exists(os.path.join(ROOT, v[0])) for v in old.values()): return {}
    return old

def main():
    """Pictures already on a sheet stay where they are, so the old sheets need not be
    sent again; new pictures go on new sheets. --all packs everything afresh."""
    import sys
    files = listed()
    sizes = {f: Image.open(os.path.join(ROOT, f)).size for f in files}
    old = {} if '--all' in sys.argv else previous()
    out = {f: v for f, v in old.items() if f in sizes and tuple(v[3:5]) == sizes[f]}
    first = max([int(v[0].rsplit('-', 1)[1].split('.')[0]) for v in old.values()] or [0])
    fresh = [f for f in files if f not in out]
    os.makedirs(OUT_DIR, exist_ok=True)
    if not old:
        for o in glob.glob(os.path.join(OUT_DIR, 'sheet-*.jpg')): os.remove(o)
    place, heights = pack([(f, *sizes[f]) for f in fresh])
    for si, h in enumerate(heights):
        sheet = Image.new('RGB', (SHEET_W, h), 'white')
        for f, (s, x, y) in place.items():
            if s == si: sheet.paste(flat(Image.open(os.path.join(ROOT, f))), (x, y))
        name = REL_DIR + '/sheet-%d.jpg' % (first + si + 1)
        sheet.save(os.path.join(ROOT, name), quality=90)
        print('new sheet', name)
        for f, (s, x, y) in place.items():
            if s == si: out[f] = [name, x, y, *sizes[f]]
    js = ('/* Where each source picture sits on the packed sheets in assets/sources/sheets/\n'
          ' * (made by tools/sources/sheets.py: run it again after adding pictures).\n'
          ' * file: [sheet, x, y, width, height]. typeHighSource(file) gives a URL for the\n'
          ' * picture, cut from its sheet, or the file itself if it is on no sheet. */\n'
          'window.TYPE_HIGH_SHEETS = {\n' + ',\n'.join('  ' + json.dumps(f) + ': ' + json.dumps(v) for f, v in sorted(out.items())) + '\n};\n'
          + open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sheets-runtime.js')).read())
    open(MAP, 'w').write(js)
    print(len(out), 'pictures,', len(heights), 'new sheets')

if __name__ == '__main__':
    main()
