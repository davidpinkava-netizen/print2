"""Makes fonts/signs.ttf: + − … / and Æ, which the Fell types lack, drawn from their own dash, full stop and capitals."""
import os
from fontTools.ttLib import TTFont
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.transformPen import TransformPen
from math import cos, sin, pi
here = os.path.dirname(os.path.abspath(__file__)); f = TTFont(here + '/../fonts/IMFellEnglish.ttf')
gs, cm = f.getGlyphSet(), f.getBestCmap(); bounds = f['glyf']
def box(c): g = bounds[cm[ord(c)]]; return g.xMin, g.yMin, g.xMax, g.yMax
DASH = '—' if 0x2014 in cm else '-'
glyphs, wide = {}, {}
def make(name, w, parts):
    pen = TTGlyphPen(None)
    for c, m in parts:
        r = DecomposingRecordingPen(gs); gs[cm[ord(c)]].draw(r); r.replay(TransformPen(pen, m))
    glyphs[name] = pen.glyph(); wide[name] = w
x0, y0, x1, y1 = box(DASH); L = 800; k = L / (x1 - x0); cx, cy = (x0 + x1) / 2, (y0 + y1) / 2; W = 1000; H = 620
def bar(a, k=k, x=W / 2, y=H): c, s = cos(a), sin(a); return (DASH, (k * c, k * s, -s * 1.15, c * 1.15, x - k * c * cx + s * 1.15 * cy, y - k * s * cx - c * 1.15 * cy))
make('.notdef', 500, []); make('space', 500, [])
make('plus', W, [bar(0), bar(pi / 2)]); make('minus', W, [bar(0)])
make('slash', 700, [bar(1.2, k * 1.9, 350, 600)])
a = f['hmtx'][cm[ord('.')]][0]; make('ellipsis', a * 3, [('.', (1, 0, 0, 1, a * i, 0)) for i in range(3)])
wa = f['hmtx'][cm[ord('A')]][0]; we = f['hmtx'][cm[ord('E')]][0]; make('AE', int(wa * .72 + we), [('A', (1, 0, 0, 1, 0, 0)), ('E', (1, 0, 0, 1, int(wa * .72), 0))])
b = FontBuilder(2048, isTTF=True); b.setupGlyphOrder(list(glyphs)); b.setupCharacterMap({32: 'space', 43: 'plus', 0x2212: 'minus', 47: 'slash', 0x2026: 'ellipsis', 0xC6: 'AE'})
b.setupGlyf(glyphs); b.setupHorizontalMetrics({n: (wide[n], getattr(glyphs[n], 'xMin', 0) or 0) for n in glyphs})
h = f['hhea']; b.setupHorizontalHeader(ascent=h.ascent, descent=h.descent); b.setupNameTable({'familyName': 'Type High signs', 'styleName': 'Regular'}); b.setupOS2(); b.setupPost(); b.save(here + '/../fonts/signs.ttf')
