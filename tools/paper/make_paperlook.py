#!/usr/bin/env python3
"""Make the game's printed-sheet sources (data/paper-look.js is NOT written; the data URIs go into
data/type-high-content.js as TYPE_HIGH.PAPERLOOK, between the PAPERLOOK markers).

Each paper is a greyscale map of how dark the real leaf is (white = clean, black = darkest stain), with the
photograph's lighting taken half out, as tools/paper/sheet_engrave.py does. The thumb is Galton's print, grey = ink.

    python3 tools/paper/make_paperlook.py FINE.jpg COARSE.jpg THUMB.png
"""
import sys, io, base64, re
import numpy as np
from PIL import Image
from scipy import ndimage as nd

def paper_map(path, w=360, h=530):
    p = np.asarray(Image.open(path).convert('L').resize((w, h), Image.LANCZOS), float)
    light = nd.gaussian_filter(p, w / 6); p = p - 0.5 * (light - light.mean())
    ph, pl = np.percentile(p, 99), np.percentile(p, 1)
    d = np.clip((ph - p) / (ph - pl), 0, 1) ** 1.3
    return Image.fromarray((255 - d * 255).astype(np.uint8))

def uri(im, fmt, **kw):
    b = io.BytesIO(); im.save(b, fmt, **kw); return 'data:image/%s;base64,' % fmt.lower() + base64.b64encode(b.getvalue()).decode()

fine, coarse, thumb = sys.argv[1:4]
t = Image.open(thumb).getchannel('A'); t = Image.eval(t, lambda v: 255 - v); t = t.resize((t.width * 3 // 4, t.height * 3 // 4), Image.LANCZOS)
d = {'fine': uri(paper_map(fine), 'JPEG', quality=72), 'coarse': uri(paper_map(coarse), 'JPEG', quality=72), 'thumb': uri(t, 'PNG', optimize=True)}
js = '  /* PAPERLOOK: the real sources of the delivered sheet (tools/paper/make_paperlook.py). fine: a blank leaf of Philaster (1634),\n' \
     '   * Boston Public Library; coarse: the endpaper of A Necessary Warning (1643), Princeton; both on archive.org. thumb: Francis\n' \
     '   * Galton\'s right forefinger, Finger Prints (1892), Wellcome Collection L0032696 (CC BY). Greyscale: white is clean paper. */\n' \
     '  const PAPERLOOK = ' + repr(d).replace("'", '"') + ';\n  /* /PAPERLOOK */\n'
p = 'data/type-high-content.js'; s = open(p).read()
if '/* PAPERLOOK:' in s: s = re.sub(r'  /\* PAPERLOOK:.*?/\* /PAPERLOOK \*/\n', lambda m: js, s, flags=re.S)
else: s = s.replace('  window.TYPE_HIGH = {', js + '  window.TYPE_HIGH = {', 1)
open(p, 'w').write(s)
print({k: len(v) for k, v in d.items()})
