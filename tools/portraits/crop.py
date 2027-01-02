#!/usr/bin/env python3
"""Cut the customers' portraits from their engravings.

    python3 tools/portraits/crop.py            # all of them
    python3 tools/portraits/crop.py kit rowe   # just these

Reads data/portraits.js: for each character id, the scan (`src`), the
centre of the crop (`x`, `y`) and its width (`width`), all as fractions of
the scan's width and height, so the scan can be any size. The crop is 4:5
(it shows as an oval in the game). Writes assets/portraits/<id>.jpg, 320x400,
grey, with the levels stretched so the paper comes out white.
Needs Pillow (pip install pillow).

Easiest: edit them in cut-editor.html (Portraits). Or by hand. To give someone a new face: put the engraving in assets/sources/portraits/,
point their `src` at it, and adjust x, y and width until the head sits
in the middle. For a grey scan, add `denoise` and `levels` (see
below). A new character also needs its id listed in PORTRAITS in
data/type-high-content.js. Or skip all this and drop any 320x400 picture in
as assets/portraits/<id>.jpg.
"""
import json, os, sys
from PIL import Image, ImageFilter, ImageOps

root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
text = open(os.path.join(root, 'data', 'portraits.js')).read()
recipes = json.loads(text[text.index('{'):text.rindex('}') + 1])
for cid in sys.argv[1:] or recipes:
    r = recipes[cid]
    im = Image.open(os.path.join(root, r['src'])).convert('L')
    w, h = im.size
    pw = r['width'] * w
    ph = pw * 1.25
    x0, y0 = r['x'] * w - pw / 2, r['y'] * h - ph / 2
    out = im.crop((round(x0), round(y0), round(x0 + pw), round(y0 + ph)))
    # optional, for a grey or speckled scan: `denoise` smooths the paper's
    # grain first (3 or 5), `levels` [black, white] makes everything darker
    # than black solid ink and everything lighter than white clean paper
    if r.get('denoise'): out = out.filter(ImageFilter.MedianFilter(r['denoise']))
    out = out.resize((320, 400), Image.LANCZOS)
    if r.get('levels'):
        lo, hi = r['levels']
        out = out.point(lambda v: 0 if v < lo else 255 if v > hi else int((v - lo) / (hi - lo) * 255))
    else:
        out = ImageOps.autocontrast(out, cutoff=(0.5, 1))
    out.save(os.path.join(root, 'assets', 'portraits', cid + '.jpg'), quality=88)
    print(cid)
