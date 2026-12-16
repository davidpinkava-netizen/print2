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
- [`DESIGN-rethink.md`](DESIGN-rethink.md) — the planned rework of Type High:
  named characters, supplies, three texts from plain to inflammatory, plugged
  composite pictures, a staged sensation meter, and the town's reactions.
- [`prototype2.html`](prototype2.html) — playable prototype of the shop: a
  six-week season at the counter (commissions, purse, Saturday rent, a shelf
  of owned woodblocks, the Stationers' Company's searchers, staff and
  improvements to buy), with each job run through the real steps (design, cut,
  compose, lock up, ink, pull, dry), staged over real period engravings.
- [`data/type-high-content.js`](data/type-high-content.js) — all of Type
  High's content and tuning: the woodblocks (art + carve order), the
  commission templates, the shop improvements, and the economy and risk
  numbers. Edit this, not the engine.
- [`assets/`](assets/) — public-domain period reference art (Jost Amman,
  1568) used as placeholder backdrops.

## Running the prototypes

No build step. `prototype.html` is fully self-contained and opens directly.
`prototype2.html` loads its images from `assets/` and its content from
`data/`, which browsers block under a bare `file://` URL, so serve the
folder locally:

```bash
python3 -m http.server 4173
```

Then visit `http://localhost:4173/prototype.html` or `.../prototype2.html`.
