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
"""
import json, os, glob
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SHEET_W, SHEET_H, GAP = 4096, 4096, 2      # 16.7 million pixels: inside every browser's canvas limit
OUT_DIR = os.path.join(ROOT, 'assets', 'sources', 'sheets')

def listed():
    files = []
    s = open(os.path.join(ROOT, 'data', 'sources.js')).read()
    files += [x['file'] for x in json.loads(s[s.index('['):s.rindex(']') + 1])]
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

def main():
    files = listed()
    sizes = {f: Image.open(os.path.join(ROOT, f)).size for f in files}
    place, heights = pack([(f, *sizes[f]) for f in files])
    os.makedirs(OUT_DIR, exist_ok=True)
    for old in glob.glob(os.path.join(OUT_DIR, 'sheet-*.jpg')): os.remove(old)
    out = {}
    for si, h in enumerate(heights):
        sheet = Image.new('RGB', (SHEET_W, h), 'white')
        for f, (s, x, y) in place.items():
            if s == si: sheet.paste(flat(Image.open(os.path.join(ROOT, f))), (x, y))
        name = 'assets/sources/sheets/sheet-%d.jpg' % (si + 1)
        sheet.save(os.path.join(ROOT, name), quality=90)
        for f, (s, x, y) in place.items():
            if s == si: out[f] = [name, x, y, *sizes[f]]
    js = ('/* Where each source picture sits on the packed sheets in assets/sources/sheets/\n'
          ' * (made by tools/sources/sheets.py: run it again after adding pictures).\n'
          ' * file: [sheet, x, y, width, height]. typeHighSource(file) gives a URL for the\n'
          ' * picture, cut from its sheet, or the file itself if it is on no sheet. */\n'
          'window.TYPE_HIGH_SHEETS = {\n' + ',\n'.join('  ' + json.dumps(f) + ': ' + json.dumps(v) for f, v in sorted(out.items())) + '\n};\n'
          + open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sheets-runtime.js')).read())
    open(os.path.join(ROOT, 'data', 'source-sheets.js'), 'w').write(js)
    print(len(out), 'pictures on', len(heights), 'sheets')

if __name__ == '__main__':
    main()
