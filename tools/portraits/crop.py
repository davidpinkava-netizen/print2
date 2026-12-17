#!/usr/bin/env python3
"""Cut the customers' portraits from their engravings.

    python3 tools/portraits/crop.py            # all of them
    python3 tools/portraits/crop.py kit rowe   # just these

Reads data/portraits.json: for each character id, the scan (`src`), the
centre of the crop (`x`, `y`) and its width (`width`), all as fractions of
the scan's width and height, so the scan can be any size. The crop is 4:5
(it shows as an oval in the game). Writes assets/portraits/<id>.jpg, 320x400,
grey, with the levels stretched so the paper comes out white.
Needs Pillow (pip install pillow).

To give someone a new face: put the engraving in assets/sources/portraits/,
point their `src` at it, and adjust x, y and width until the head sits
in the middle. A new character also needs its id listed in PORTRAITS in
data/type-high-content.js. Or skip all this and drop any 320x400 picture in
as assets/portraits/<id>.jpg.
"""
import json, os, sys
from PIL import Image, ImageOps

root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
recipes = json.load(open(os.path.join(root, 'data', 'portraits.json')))
for cid in sys.argv[1:] or recipes:
    r = recipes[cid]
    im = Image.open(os.path.join(root, r['src'])).convert('L')
    w, h = im.size
    pw = r['width'] * w
    ph = pw * 1.25
    x0, y0 = r['x'] * w - pw / 2, r['y'] * h - ph / 2
    out = im.crop((round(x0), round(y0), round(x0 + pw), round(y0 + ph))).resize((320, 400), Image.LANCZOS)
    out = ImageOps.autocontrast(out, cutoff=(0.5, 1))
    out.save(os.path.join(root, 'assets', 'portraits', cid + '.jpg'), quality=88)
    print(cid)
