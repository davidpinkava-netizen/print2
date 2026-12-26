"""Write library.html, the Picture Library page, from gallery.html.

The Picture Library is the gallery over data/library.js (every cut found in the
Roxburghe and Bagford Ballads, Lilly's black-letter ballads and A Pepysian Garland)
instead of data/sources.js. It is its own artifact, so the game's links are left out
and its list for Claude is kept apart from the Picture Store's.
Run from the repository root after changing gallery.html:  python3 tools/sources/library_page.py
"""
import re
t = open('gallery.html').read()
R = [
    ('<title>Type High · The Picture Store</title>', '<title>Type High · The Picture Library</title>'),
    ('<h1>The Picture Store</h1>', '<h1>The Picture Library</h1>'),
    ('<p>Every source picture, to find what can be cut into the game.',
     '<p>Every woodcut in the Roxburghe Ballads, the Bagford Ballads, Lilly’s black-letter ballads and A Pepysian Garland, kept for later jobs and backgrounds.'),
    ('<script src="data/sources.js"></script>', '<script src="data/library.js"></script>'),
    ('<script src="data/source-sheets.js"></script>', '<script src="data/library-sheets.js"></script>'),
    ("const KEY = 'typeHigh.pictureList.v1';", "const KEY = 'typeHigh.libraryList.v1';"),
    ("r.file.replace('assets/sources/', '')", "r.file.replace('assets/library/', '')"),
]
for a, b in R:
    assert t.count(a) == 1, a
    t = t.replace(a, b)
t = re.sub(r'\s*<a href="index.html" class="sc" id="toShop">.*?</a>\s*<a href="cut-editor.html" class="sc">.*?</a>', '', t, flags=re.S)
t = re.sub(r'\s*<button id="later"[^>]*>.*?</button>', '', t, flags=re.S)
t = t.replace("$('later').onclick", "if($('later')) $('later').onclick")
# the game's back link is not here
t = re.sub(r"\(function\(\)\{\s*const back = \$\('toShop'\);.*?\}\)\(\);", '', t, flags=re.S)
open('library.html', 'w').write(t)
print('library.html written')
