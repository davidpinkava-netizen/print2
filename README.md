# Cut & Copy / Type High

A point-and-click project about printmaking in the witch-trial era —
exploring how woodcut printing standardized images (and rumor) long before
photography, and, in its second direction, what it actually took to run a
jobbing print shop in 1640s London.

## Contents

- [`DESIGN.md`](DESIGN.md) — original concept: a printer's apprentice who
  composes images from reused stock blocks, and watches his prints come back
  as "eyewitness" testimony.
- [`prototype.html`](prototype.html) — playable prototype of that mechanic
  (compose → print → the tale drifts → reprint from the tale → compare).
- [`RESEARCH-printshop.md`](RESEARCH-printshop.md) — research notes on how a
  real 16th/17th-century print shop worked: the common press, the division
  of labor, what shops actually printed, and the Stationers' Company.
- [`DESIGN-printshop.md`](DESIGN-printshop.md) — the pivot: a grounded
  craft/management sim built on that research.
- [`prototype2.html`](prototype2.html) — playable prototype of one
  commission run start to finish (design, cut, compose, lock up, ink, pull,
  dry), staged over real period engravings.
- [`assets/`](assets/) — public-domain period reference art (Jost Amman,
  1568) used as placeholder backdrops.

## Running the prototypes

Both are self-contained HTML files. Easiest: serve the folder locally and
open the file in a browser (needed because `prototype2.html` loads images
from `assets/` via relative paths, which most browsers block under a bare
`file://` URL):

```bash
python3 -m http.server 4173
```

Then visit `http://localhost:4173/prototype.html` or `.../prototype2.html`.
