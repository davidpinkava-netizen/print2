"""Tint the woodcut rules (assets/rules/*.png, cut from the source scans by tools/ui-rules.py)
into ready-made border tiles, one per rule and week's ink: assets/rules/tiles/<rule>-<ink>.png.

The game used to build these in the browser on a canvas; some views (the small artifact window)
didn't show the result, so they are made here once, the same way, and loaded as plain files.
Run it again whenever the rules are re-cut or a week's ink changes:  python3 tools/rule-tiles.py
"""
import os, re
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = 24   # the tile's edge thickness: the border-image slice in the CSS
inks = sorted(set(re.findall(r"ink:'(#[0-9a-fA-F]{6})'", open(os.path.join(ROOT, 'data/type-high-content.js')).read())))
out = os.path.join(ROOT, 'assets/rules/tiles'); os.makedirs(out, exist_ok=True)
for name in ['thin', 'thick', 'double']:
    src = Image.open(os.path.join(ROOT, 'assets/rules', name + '.png')).convert('RGBA')
    Lt = round(src.width * T / src.height); N = 2 * T + Lt
    strip = src.resize((Lt, T), Image.LANCZOS)
    edge = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    x = -Lt // 2
    while x < N: edge.alpha_composite(strip, (x, 0)) if x >= 0 else edge.paste(strip, (x, 0), strip); x += Lt
    tile = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    for k in range(4): tile = Image.alpha_composite(tile, edge.rotate(-90 * k))
    alpha = tile.getchannel('A')
    for ink in inks:
        r, g, b = (int(ink[i:i + 2], 16) for i in (1, 3, 5))
        im = Image.new('RGBA', (N, N), (r, g, b, 255)); im.putalpha(alpha)
        im.save(os.path.join(out, '%s-%s.png' % (name, ink[1:].lower())), optimize=True)
print(len(inks), 'inks:', ' '.join(inks))
