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
  cut apart into a body and swappable plugs (head, a creature at its feet),
  with small symbol cuts set beside it (a Bible, a knife, a sword, a poppet);
  up to four symbols and creatures between them and two decorations, each adding its own talk and sales;
  decorations (trees, shrubs) have a row of their own, add no talk, sell 1 in the hundred more (2 for the exclusive ones out of Brandt's Saturday bag: a sunflower, a gnarled stump, barrels; his three named imps, Jarmara, Vinegar Tom and Newes, are exclusive too and sell better than any ordinary familiar), please the customers who like a decorated picture but count as padding to the fussy ones, and stand on the ground like the creatures (the row appears once the first one is cut, from images you supply: kind 'decor' in data/woodcuts.js, a piece with slot 'decor' in data/type-high-content.js);
  the picture is set in a layout, like the furniture of a forme: the figure in the middle (the standard), on the left or on the right, with columns of boxes either side (FIGURE.layouts in the content file): four boxes that take a symbol or a creature, two high and two on the ground, so a flying imp can fly, and two for decorations. The picture runs across the top of the work: click a box in it (or the figure, or the background) and the choices for just that box appear below as picture cards; choosing a piece that is in another box moves it over. A piece always fills its box at the same size; the picture is set tight, each column as wide as its widest piece and close up to the figure's own outline, and a column with nothing in it isn't printed. Empty boxes show faint and dashed, without words, while composing. With a background beside it (the bigger jobs) a picture has only three boxes, one high, one on the ground and one decoration (FIGURE.sceneBoxes), so it doesn't turn into a panorama. Under the picture you choose the border round the whole sheet (any job, figure or block), and, if you like, a second border round a figure picture (an emblem or scene block has its own frame); a small proof of the whole sheet beside it shows how it will be pulled. The borders are pieces like any other: a plain double rule, a heavy black rule, a thick and thin rule and a row of fleurons are in the box of designs to buy or cut from the start; printer's knots and scrollwork panels come out of Hans Brandt's Saturday bag, and the German flower border (white on black, from the Quedlinburg sheet) is his exclusive. Each is one tile in data/woodcuts.js (kind `border`, editable in the picture editor), repeated along every edge; ornaments stand upright in the corners and a rule is mitred. Every bought border sells the same little more (2 in the hundred; Brandt's exclusive 5), so which to use is a matter of the customer's taste (`fancy`, 0–3, says how decorative it is): a customer who likes show (`borders:'fancy'`) is pleased by a decorative one, a sober one (`borders:'plain'`) minds it. Emblem blocks and scene blocks are shown large when you choose between them.
  Only a scene (kind 'Scene') can have a background, and a big picture with a background is two days' work: it is paid for, talked about and judged only on the night its last sheets are dry. If they dry after the day it was due (begun on its last day, or held up because the hand who has it can't work), it is docked like a late book: 80 in the hundred and 2 goodwill.
  A finished book is settled like a big picture: the same rules for pay, lateness, goodwill, talk and laying low, a new word for your name in the news when it changes, and a result page with its title page (it counts twice for your name and for what it does in the world).
  On the season's last night, whatever is still on a press (a big picture or a book) is hurried through and paid, and isn't counted late for the season ending.
  A journeyman let go in the middle of a long job finishes it and goes that night, paid until then.
  Your name mends only after six days with nothing sensational or inflammatory, whether by pious sheets, by what your sheets do in the world, or by a story choice.
  The end of the season lists every penny in and out, under the same headings as the weekly books.
  Crouch's witch scenes print as broadsides, like the other scenes; his portrait of the witch-finder is a one-day job.
  A story choice that prints a sheet of your own (clearing a woman's name, a cunning-woman's notice) takes a ream, a pot and a free pair of hands for the day, and is only offered when you have them.
  A split screw stops the great press only: work on the book press goes on.
  A customer who leaves for good takes their offers with them. Every customer who comes to the counter (the extra one with a journeyman or the loft too) is chosen by the same weighting.
  Anything that would put you in Mother Gilby's debt says so first: purchases and boxwood ask, burning and story payments say what you'd owe.
  Offers near the season's end say when they'd really be due; the counter's profit counts the journeyman's wages to Saturday, as it does the rent.
  Heads go only on a figure of the same kind (a man's, a woman's, the Devil's), and the
  Witch-finder General's body only on the witch-finder's own jobs.
  The box of designs holds your blocks and every piece you own or have been shown, close up, with
  what customers read into it, what it does to a sheet, how often it's asked
  for and where yours came from. The game is laid out for a desktop, but on a
  phone it falls into one column, with the piece choices in rows you swipe. You start with a
  few pieces; each job you accept shows you the new ones it asks for, to cut
  at your own bench (one block a day, a step of its own) or buy dear from the
  figure-seller, who also sells emblem blocks ready-cut (the plainest first; the most
  sensational wait for week 3). On Saturday nights he also brings round a few
  exclusive designs no job asks for, every one of them selling more sheets, the only way to come by them, and always one of
  his own exclusive pieces while any are left: click one to examine it, and buy it there. Customers fussy about pictures mind
  pieces put in only to make talk or sell, and any symbol they didn't ask for. A good name pays: honest customers pay up to
  40 in the hundred more to a godly shop, and two godly patrons, who pay best of
  all, come only to one. A bad name comes easier than a good one: plain work leaves it
  as it is, and only pious work mends it, and only once a week has passed with nothing
  sensational or inflammatory. The week's books on Saturday night list every penny in and out by heading:
  sheets sold, money from Tench, Sly and the rest, rent, wages, paper and ink, blocks,
  fines, Mother Gilby's interest, and what you owe her. The witchfinder's man comes in week 3; working for him costs
  you your name. Two days later, he wants pictures: nine big witch-scene blocks
  (the sabbath dance, the imps, the devils' feast, the storm, devils in a house,
  and four more), two days at the press, dear to cut or buy, very well paid and very hot, worse still
  for your name. His offers wait a week so you can get the block, and each sheet
  you print leads to the next pop-up of his story: a woman swum at Mile End, a
  house broken open in Southwark, questions in the House. You can improve the shop
  (an iron screw, new type, a drying loft, a second press for books), and four
  story threads run through the season: the informer, the secret press, the
  witchfinder and his critic, and the curse (not before week 3). Mr Sparrow asks about Sly only once you have printed for
  Sly; an honest newcomer such as Ashby minds your name as honest customers do, and won't come to a notorious shop.
  Printing Ashby's sermon doesn't keep the witchfinder away: if both come, you must choose between them. The scene backgrounds and most
  pop-up pictures are period woodcuts too, and the customers' portraits are
  cut from period engravings. Each job you print yourself
  goes through the real press steps, staged over period engravings.
- [`data/type-high-content.js`](data/type-high-content.js) — all of Type
  High's content and tuning: the woodblocks (art + carve order), the figure
  bodies and plugs, the characters, the commissions and their three texts, and the economy and
  sensation numbers. Edit this, not the engine.
- [`data/woodcuts.js`](data/woodcuts.js) — every woodcut piece: its recipe
  (outline, ink settings, paint layer) and where it sits (chin, hand, ground),
  so heads and plugs fit any body. Edit it with
  [`cut-editor.html`](cut-editor.html), the Block-Cutter's Bench (its Pop-up pictures list picks each pop-up's picture from a grid of thumbnails; see
  [`tools/woodcuts/README.md`](tools/woodcuts/README.md)).
- [`assets/`](assets/) — public-domain period reference art (Jost Amman,
  1568) used as placeholder backdrops; `assets/cuts/` holds the woodcut
  figures cut into pieces (see Credits).

## Pictures kept for later

Pictures the designer likes that have no job yet. Each pop-up has exactly one
picture; these are already backgrounds, and should go to a new job, block or
message when one fits.

| cut | what it shows | idea |
|---|---|---|
| `popbflying` | witches on brooms, a dragon and a devil | a witch-flight commission or broadside |
| `popbstars` | an astrologer pointing at the stars, a globe | an almanac or prophecy job |
| `popbupside` | the world turned upside down: sun and moon in the sea, the town in the sky | a "strange news" or topsy-turvy ballad job |
| `popbring` | a ring of dancers under a sun with a face | a May Day, fairy or country-dance job |

### Wellcome Collection pictures

| pictures | source and licence |
|---|---|
| 25 alchemy, John Dee, Prague-court and mandrake pictures (`assets/sources/wellcome-*.jpg`) | Wellcome Collection, public domain or CC BY 4.0 (Bruegel's *Alchemist*, the Stradanus laboratory and the two Agricola cuts are CC BY: credit Wellcome Collection); two are tagged too-late |

### The 26 period blocks of the workshop (2027-01-02)

`godot/data/period_cuts.py` cuts them and names the scan of each: cuts from Rollins's *A Pepysian Garland* and the
Roxburghe Ballads (`assets/library/`), *Witches Apprehended* (1613), Jost Amman's astronomer (1568) and ballad cuts in
`assets/sources/` listed above. All public domain. The five for the witch-finder's jobs: four cuts (`guazzo-1608-*.jpg`) from
Francesco Maria Guazzo, *Compendium maleficarum* (Milan, 1608), the scan
https://archive.org/details/compendiummalefi00guaz, and one (`molitor-1498-serpent.jpg`) from Ulrich Molitor, *De lamiis et
pythonicis mulieribus* (1498), https://archive.org/details/de-lamiis-et-pythonicis-mulieribus-1498.

### The Picture Library

`library.html` (its own artifact, *Type High · The Picture Library*) is the Picture Store over
`data/library.js`: 764 woodcuts (`assets/library/*.jpg`) taken from Internet Archive scans of
*The Roxburghe Ballads* (Ballad Society, 1871–99, all volumes and the supplement), *The Bagford
Ballads* (1878), Lilly's *Collection of Seventy-Nine Black-Letter Ballads and Broadsides* (1867)
and Rollins's *A Pepysian Garland* (1922). Text, ornaments too small to use and cuts showing
1700s fashions were left out. All are public domain. Many Roxburghe and Bagford cuts are
copies redrawn for those editions; the Pepysian Garland ones are photographs of the originals
(1595–1639). Rebuild the page with `python3 tools/sources/library_page.py`, its thumbnails with
`python3 tools/sources/thumbs.py --library` and its sheets with `python3 tools/sources/sheets.py --library`.

### Choosing pop-up pictures

`python3 tools/sources/choices_page.py` builds `choices/index.html`: every pop-up caption (portrait pop-ups left out) with its current picture and the alternatives listed in `tools/sources/popup-picks.txt` (S = data/sources.js, L = data/library.js, C: = a cut already made, X: = an extra in `assets/sources/extra/`). Clicking a picture picks it; picks and notes are saved in the browser and, in the artifact, in its db (`popupChoices`). The contact sheets are rebuilt by the script and not kept in git.

## Reusing pieces without repeating jobs

Owning pieces pays off without any job coming back twice:

1. **Jobs ask for roles.** A job names kinds of piece (a gallows, a witch, a ship), and whatever in the box shows them will do. A job already delivered comes back only when nothing new is left to offer (`pickCommission`), so new jobs should be written once each, with `once:true`.
2. **Big pictures later.** Jobs with `minWeek` open only from that week on. The `big-*` jobs ask for four or five things in one picture, pay well and want an answer the same day. A new shop can't cut that much in time; a well-stocked one says yes.
3. **Seen before.** A piece the town has seen on more than one sheet in the last six days (not the body, nor the border) sells less: `ECONOMY.seen`. The job's tally and the result page say which pieces.
4. **Reprints.** While a kind of news is in demand, a sheet of that kind printed a few days back shows up on the counter as a reprint: a day's work for one hand, no customer, no cutting, part of the first pay (`ECONOMY.reprint`). Once each.

## Running the prototypes

No build step. `prototype.html` is fully self-contained and opens directly.
`prototype2.html` loads its images from `assets/` and its content from
`data/`, which browsers block under a bare `file://` URL, so serve the
folder locally:

```bash
python3 -m http.server 4173
```

Then visit `http://localhost:4173/prototype.html` or `.../prototype2.html`.

After editing the content, check it for broken references (unknown customers,
jobs no figure can show, missing picture files):

```bash
node tools/check-content.js
```

## Credits: the woodcut figures

All cuts are 17th- or early 18th-century, so the designs are in the public
domain. The ones marked *supplied* came as scans without a source: before
release, confirm where each scan came from, because some picture libraries
claim rights in their photographs of old prints.

| Pieces | Source |
|---|---|
| gentleman in his cloak, hat and beard | broadside ballad, "The second Part, to the same Tune" (17th c.), *supplied* |
| goodwife and coif; horned head, grinning | *The History of Witches and Wizards* (1720), *supplied* |
| witch on her broom and her hat, the Devil riding a broomstick | the witches' flight cut of *The History of Witches and Wizards* (1720), a larger copy, *supplied* |
| the Devil dancing, bearded horned head | witches dancing with devils, *The History of Witches and Wizards* (1720), *supplied* |
| scholar in his gown, cap and beard, the Bible | title cut of Marlowe's *Doctor Faustus* (1620s editions), *supplied* |
| old woman and her hood, black dog | 17th-c. pamphlet cut ("york"), *supplied* |
| woman hanged (whole) | 17th-c. execution cut, *supplied* |
| lady in her ruff, bloody knife | 17th-c. ballad cut (a man at his pipe and his family), *supplied* |
| black hog | *Witches Apprehended, Examined and Executed* (1613), *supplied* |
| man hanged (whole) | *The Shamefull Ende of Bishop Atherton* (1641), via Wikimedia Commons |
| the Witch-finder General and his hat; kitten imp (Holt), coney (Sacke & Sugar), fat spaniel imp (Jarmara), Vinegar Tom, polecat imp (Newes) | frontispiece of Matthew Hopkins, *The Discovery of Witches* (1647); the British Museum's photograph (image 352672001), *supplied* |
| witch in a long gown and her hat; witch with her hand on a chain and her hat; the horned beast, chained | 18th-c. chapbook woodcut of two witches and a chained beast, from a Polish web page marking it public domain, *supplied* |
| the Devil with bat's wings and his lyre-horned head; the wax poppet; three flying imps | woodcut of witches offering poppets to a winged devil (*The History of Witches and Wizards*, 1720, probably), *supplied* |
| the witch of Newbury and her hat, crow, raven | title cut of *A Most Certain, Strange, and true Discovery of a Witch* (John Hammond, 1643), a Flickr photograph, *supplied* |
| striped cat | a 16th/17th-c. natural-history cut (Gesner or Topsell, probably), a Flickr photograph, *supplied* |
| serpent, winged serpent | "De Dracone", a 16th-c. natural history (Gesner's *Historiae animalium*, probably), *supplied* |
| badger | a 16th/17th-c. natural-history cut (Gesner or Topsell, probably), *supplied* |
| alderman in his furred gown and his cap | *A comfortable new Ballad of a Dreame of a Sinner* (printed for E. Wright), Pepys Ballads, *supplied* |
| physician with his roll and his cap | *A maruellous Medicine to cure a great paine* (printed for H.G.), Pepys Ballads, *supplied* |
| captain with his cane and his plumed hat; lady in her farthingale and her head-dress | *The New Broome* (printed for F. Coles), Pepys Ballads, *supplied* |
| gallant with cloak and sword and his hat; citizen's wife with her fan and her head | *Tis a wise Child that knows his own Father* (R. Oulton for John Wright), *supplied* |
| soldier with his halberd and his morion | *A Country new Iigge betweene Simon and Susan* (printed for H. Gosson), Pepys Ballads, *supplied* |
| young officer with drawn sword and his broad hat | "Gyant Desborough, Meek Knight, Lamberto" (1659), British Museum (image 352990001), *supplied* |
| woman crying out, arms wide, and her hood | the witches' flight cut of *The History of Witches and Wizards* (1720), *supplied* |
| black dog dancing, three imps riding a black dog, owl with a cat's face, raven with bat's wings | iStock image 1337598312 (a stock photograph of a witchcraft woodcut), *supplied*: a licensed stock image, so check its licence before release |
| the four backgrounds (gallows, domes and towers, tiled room, open country) and 22 pop-up pictures (church, room, hearth, wagon, riders, hanging, river, devil's book, conjurer, the company of soldiers, the witches' meeting, and others) | *The History of Witches and Wizards* (1720), page cuts, *supplied* |
| the nine witch-scene blocks, the witch-finder pop-ups and the backgrounds drhouse, drstreet, drpool, fairyring, ringoffire and farmyard | woodcuts and pamphlet pages sent in as *witchery.zip* (assets/sources/wf-*.jpg), *supplied* |
| lovers (emblem block) | *A constant wife, and a kind wife* (17th-c. ballad), *supplied* |
| royal arms (emblem block) | *The Royall Subjects Joy* (Euing Ballads 1.309), *supplied* |
| the blazing star, the sun and the stars (emblem blocks) | broadside of the comet of 1618, Augsburg, via Wikimedia Commons (public domain) |
| rats in the paper store | *Cats Castle besieged and stormed by the Rats* (John Overton), *supplied* |
| frost, Smithfield crowds | frost-fair prints of 1683–84, British Museum (images 599816001, 599792001), *supplied* |
| the journeyman in the gutter | *'Tis Money makes a Man* (Crawford Ballads 940), *supplied* |
| a man writing at his desk (manuscripts, the apprentice's strange sheet) | 17th-c. cut, *supplied* |
| the printing house (pop-up for the shop) | an early printing-house woodcut, screenshot, *supplied* |
| a printer in the pillory (pop-up for the beadle, prison and warrant) | *Mercurius Aulicus* pillory cut (1645), British Museum (image 352667001), *supplied* |
| ballad-style trial pop-ups (`popb…`: tavern tables, the Brown Dozen brawl, duel, pedlar, gallows, bargain, quarrel, household in alarm, dog-baiting crowd) | John Ashton's facsimiles of 1640s ballad and pamphlet cuts, *Humour, Wit, & Satire of the Seventeenth Century* (1883), Internet Archive `humourwitsatireo00ashtuoft` (public domain); Ashton's monogram erased |
| second batch of ballad-style pop-ups (`popbsickbed`, `popbringdance`, `popbflying`, `popbimps`, `popbcircle`, `popbgallows`, `popbwreck`, `popbstars`, `popbupside`, `popbsermon` and others) | John Ashton's facsimiles in *A Century of Ballads* (1887, Internet Archive centuryofballads00asht) and *Chap-books of the Eighteenth Century* (1882, chapbooksofeight00ashtuoft), and *Humour, Wit, & Satire*; public domain |
| 465 source pictures `assets/sources/ashton-*.jpg` and `bb-*.jpg`, in the Picture Store | every cut found in those three books by John Ashton (Internet Archive scans, public domain); the file name gives the book and the scan page. 165 chapbook cuts with 1700s fashions are tagged `too-late` and hidden in the Picture Store unless asked for |

The toad is a drawn stand-in until a real cut is found. The scans themselves
are in `assets/sources/` (greyscale copies) so every piece can be re-cut.
To replace or retouch any piece, see [`assets/cuts/README.md`](assets/cuts/README.md).


## Credits: the customers' portraits

Cut from 17th-century engraved portraits (most by Wenceslaus Hollar; several
from the British Museum collection), *supplied*, except Gilby's and Harrow's,
found on Wikimedia Commons. The sitters are real people
used only for their faces: the characters are fictional. Recut them with
`python3 tools/portraits/crop.py`; the crops are in `data/portraits.js`.

| character | engraving |
|---|---|
| tobias | Fortunius Licetus (1639) |
| rowe | a woman in a ruff (Hollar, 1640s) |
| crane | John Diodati, minister in Geneva |
| thorne | Jacobus van Es (Hollar) |
| clerk | William Fiennes, Viscount Saye and Sele |
| kit | a young man at a window |
| sly | a man with a moustache |
| hobbes | Thomas Howard, Earl of Arundel (Hollar) |
| pell | Marcus Gheeraerts the Younger (Hollar) |
| hale | a man with a paper (Hollar) |
| brandt | Cornelis de Wael, from Lucas and Cornelis de Wael (after Van Dyck) |
| gilby | Head of an old woman in a cap (17th century); Rijksmuseum RP-P-OB-12.581, public domain (CC0), via Wikimedia Commons |
| sparrow | Sir Robert Heath, Chief Justice |
| tench | David Bailly (Coenraet Waumans) |
| crouch | Thomas Wentworth, Earl of Strafford |
| ashby | Richard Bernard, pastor of Batcombe (1641) |
| harrow | Mother Louse, alewife of Louse Hall near Oxford, by David Loggan (c. 1673); British Museum 1848,0911.483, public domain, via Wikimedia Commons |
| pye | Luis de Requesens |

## The design lab

`design-lab.html` (the link under the shop opens it over the game, and "Back to the game" returns to it as you left it; or open the game with `?lab`, or use the link in the block-cutter's bench) tries any figure, head, symbol, creature, decoration, background, layout and border, on any job's sheet, drawn by the game's own code (data/design-lab.js). Everything counts as owned there and nothing touches a game in progress. Under the picture it lists problems: a piece overlapping the figure or another piece, one running off the picture, a head on the wrong sort of body, a background on a job that isn't a scene. The sweeps draw whole families at once (every figure with every head, every symbol and creature in every box, every decoration, background, layout and border, or 200 random pictures), outlining any with a problem; "only those with problems" hides the rest, and clicking one opens it. "Copy this picture" gives it as a line of text to paste into a bug report, and "Load" opens one.
