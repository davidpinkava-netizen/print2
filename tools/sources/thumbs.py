#!/usr/bin/env python3
"""Make the small copies of the source pictures for the Picture Store.

Each picture in data/sources.js gets a copy at most 216 pixels each way, laid
on a grid of 14 x 12 cells on JPEG contact sheets in assets/sources/thumbs/, and
its `thumb` entry is rewritten to say where it sits. Pictures keep their order,
so adding pictures at the end of the list leaves the earlier sheets as they were.

Run it after adding entries to data/sources.js:   python3 tools/sources/thumbs.py
then python3 tools/sources/sheets.py.
With --library it does the same for the Picture Library (data/library.js).
"""
import json, os
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import sys
LIB = '--library' in sys.argv           # the Picture Library: data/library.js, assets/library/thumbs/
SRC = os.path.join(ROOT, 'data', 'library.js' if LIB else 'sources.js')
REL = 'assets/library/thumbs' if LIB else 'assets/sources/thumbs'
OUT = os.path.join(ROOT, REL)
CELL, COLS, ROWS, MAX = 220, 14, 12, 216
SW, SH = CELL * COLS, CELL * ROWS

def main():
    text = open(SRC).read()
    a, b = text.index('['), text.rindex(']') + 1
    items = json.loads(text[a:b])
    per = COLS * ROWS
    sheets = {}
    for i, s in enumerate(items):
        n, k = i // per + 1, i % per
        im = Image.open(os.path.join(ROOT, s['file']))
        s['w'], s['h'] = im.size
        im = im.convert('RGB'); im.thumbnail((MAX, MAX), Image.LANCZOS)
        x, y = 2 + (k % COLS) * CELL, 2 + (k // COLS) * CELL
        sheet = sheets.setdefault(n, Image.new('RGB', (SW, SH), 'white'))
        sheet.paste(im, (x, y))
        s['thumb'] = {'sheet': REL + '/sheet-%d.jpg' % n, 'x': x, 'y': y,
                      'w': im.size[0], 'h': im.size[1], 'sw': SW, 'sh': SH}
    os.makedirs(OUT, exist_ok=True)
    for n, sheet in sheets.items():
        sheet.save(os.path.join(OUT, 'sheet-%d.jpg' % n), quality=82, optimize=True)
    keys = ['file', 'thumb', 'w', 'h', 'title', 'desc', 'tags']
    lines = ['  ' + json.dumps({k: s[k] for k in keys if k in s} | {k: v for k, v in s.items() if k not in keys}, ensure_ascii=False)
             for s in items]
    open(SRC, 'w').write(text[:a] + '[\n' + ',\n'.join(lines) + '\n]' + text[b:])
    print(len(items), 'pictures on', len(sheets), 'sheets')

if __name__ == '__main__':
    main()
