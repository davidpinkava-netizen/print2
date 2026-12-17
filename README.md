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
- [`prototype2.html`](prototype2.html) — playable prototype of the shop,
  rebuilt to the rethink (phase 1): named customers you accept or refuse,
  paper and ink from the merchant, three texts from plain to inflammatory, a
  sensation meter with the constable's warnings, a warrant and arrest, the
  apprentice and a journeyman to hire, debt, and fortune and misfortune, over a
  six-week season. Pictures are built from real 17th-century woodcut figures
  cut apart into a body and swappable plugs (head, what it holds, a creature at
  its feet), with a scene behind for the bigger jobs. You can improve the shop
  (an iron screw, new type, a drying loft, a second press for books), and four
  story threads run through the season: the informer, the secret press, the
  witchfinder and his critic, and the curse. Popups, portraits and the scene
  backgrounds are placeholder art. Each job you print yourself
  goes through the real press steps, staged over period engravings.
- [`data/type-high-content.js`](data/type-high-content.js) — all of Type
  High's content and tuning: the woodblocks (art + carve order), the figure
  bodies and plugs, the characters, the commissions and their three texts, and the economy and
  sensation numbers. Edit this, not the engine.
- [`data/woodcuts.js`](data/woodcuts.js) — generated: where each woodcut
  piece sits (chin, hand, ground), so heads and plugs fit any body.
- [`assets/`](assets/) — public-domain period reference art (Jost Amman,
  1568) used as placeholder backdrops; `assets/cuts/` holds the woodcut
  figures cut into pieces (see Credits).

## Running the prototypes

No build step. `prototype.html` is fully self-contained and opens directly.
`prototype2.html` loads its images from `assets/` and its content from
`data/`, which browsers block under a bare `file://` URL, so serve the
folder locally:

```bash
python3 -m http.server 4173
```

Then visit `http://localhost:4173/prototype.html` or `.../prototype2.html`.

## Credits: the woodcut figures

All cuts are 17th- or early 18th-century, so the designs are in the public
domain. The ones marked *supplied* came as scans without a source: before
release, confirm where each scan came from, because some picture libraries
claim rights in their photographs of old prints.

| Pieces | Source |
|---|---|
| gentleman in his cloak, hat and beard | broadside ballad, "The second Part, to the same Tune" (17th c.), *supplied* |
| goodwife and coif; witch on her broom and witch's hat; horned head, grinning | *The History of Witches and Wizards* (1720), *supplied* |
| the Devil dancing, bearded horned head | witches dancing with devils, *The History of Witches and Wizards* (1720), *supplied* |
| scholar in his gown, cap and beard, the Bible | title cut of Marlowe's *Doctor Faustus* (1620s editions), *supplied* |
| old woman and her hood, black dog | 17th-c. pamphlet cut ("york"), *supplied* |
| woman hanged (whole) | 17th-c. execution cut, *supplied* |
| lady in her ruff, bloody knife | 17th-c. ballad cut (a man at his pipe and his family), *supplied* |
| black hog | *Witches Apprehended, Examined and Executed* (1613), *supplied* |
| man hanged (whole) | *The Shamefull Ende of Bishop Atherton* (1641), via Wikimedia Commons |
| kitten imp (Holt), coney (Sacke & Sugar), fat spaniel imp (Jarmara), Vinegar Tom | frontispiece of Matthew Hopkins, *The Discovery of Witches* (1647), via Wikimedia Commons |

The black cat, toad and snake are drawn stand-ins until real cuts are found.
To replace or retouch any piece, see [`assets/cuts/README.md`](assets/cuts/README.md).
