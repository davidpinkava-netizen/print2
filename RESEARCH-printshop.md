# How a 16th/17th-century print shop actually worked

Research notes for the "printmaking workshop simulator" pivot. Sources at the
bottom; everything here is standard print-history consensus, not a single
contested claim.

## 1. It was three trades wearing one roof, not one job

A print didn't come from one pair of hands:

- **The designer/artist** drew the image — on paper to be pasted face-down on
  the block, or directly onto the block in reverse.
- **The block-cutter (Formschneider)** carved it. This was skilled, separately
  guilded work — famous ones (Hieronymus Andreae, Hans Lützelburger, Jost de
  Negker) ran their own workshops and are credited alongside the designers.
  A designer did not normally touch a knife.
- **The printer** (who might also be the publisher/financier, or might be
  working for one) set any accompanying type, inked, and pulled the press.

This matters for the game: "apprentice does everything" is a simplification,
not the history. A historically sharper version has the player as the
**press owner**, who must *commission or employ* a block-cutter for new
images (cost + turnaround time) rather than carving freely — which also
explains, mechanically and honestly, why shops reused the same old blocks
for years.

## 2. The physical steps, in order

1. **Design.** Commission comes in; the image is sketched to the required
   size.
2. **Transfer.** Drawing pasted/traced onto a block of close-grained wood
   (pear, box, cherry) planed to **type height** — in English practice
   **0.918 in / 23.3 mm**, the exact height of a piece of metal type. This is
   the detail that makes everything else work: a woodcut this height can be
   locked into the *same forme* as movable type and printed in a single pull.
3. **Cutting.** The block-cutter removes all wood except the lines meant to
   print (relief method) — carving away the "white," leaving the drawing
   standing proud. Laborious, slow, expensive; mistakes can't be patched.
4. **Composing.** Separately, a compositor sets any accompanying text from a
   type case (upper case = capitals, lower case = the rest — literally where
   those terms come from), reading the manuscript pinned beside the case.
5. **Imposing & locking up.** Type and woodblock(s) are arranged page-side-
   down in a metal frame (the **chase**) with wooden spacing (**furniture**)
   and wedged tight with **quoins** — this assembled, locked unit is the
   **forme**.
6. **Inking.** Ink — lampblack soot ground into linseed-oil varnish — is
   beaten onto the forme with a pair of leather **ink balls** (stuffed pads
   on handles), worked by a dedicated "beater." Rollers don't exist yet.
7. **The pull**, on the **common press** (unchanged in essentials from
   Gutenberg to c.1800):
   - Damp paper (dampened the night before — dry paper won't take ink evenly)
     is laid on the **tympan** and pinned.
   - The **frisket**, a parchment-covered frame cut with windows over the
     printing areas, folds down over it to keep ink off the margins.
   - Tympan+frisket fold down onto the **forme**, which sits on the
     **coffin** (the press's stone bed).
   - The whole assembly is rolled under the **platen** by turning the
     **rounce**.
   - The pressman pulls the **bar**, which drives the platen down via the
     screw — one "pull" per impression.
   - Rolled back out, frisket and tympan lifted, sheet peeled off, hung to
     dry on overhead lines, next sheet begun. A two-person press team
     (beater + puller) was standard.
8. **Proofing & correction.** An early pull is checked by a corrector against
   copy; errors mean re-cutting type or (worse) the block, not just an edit.
9. **The run.** Thereafter it's just repetition — hundreds of identical
   pulls for a print run, which is *the* defining drudgery of the trade.
10. **Finishing.** Sheets dry, get folded/gathered into signatures for a book,
    or for cheap single-sheet work (ballads, broadsides) just trimmed and
    bundled flat for the hawker.

## 3. What the shop physically contained

Confirmed by two period image-sets that are themselves perfect in-game
reference art (both public domain):

- **Jost Amman, "Der Buchdrucker" ("The Printer"), 1568**, from *Das
  Ständebuch*. Shows the compositor's type cases and manuscript pinned up,
  a youth inking the forme with ink balls, a finished sheet being lifted off
  the press's hinged frame. (`Buchdrucker-1568.png`, Wikimedia Commons —
  the same series has matching plates for the papermaker, type-caster and
  bookbinder, i.e. the whole supply chain around the print shop.)
- **Abraham Bosse, "Imprimerie" / "A Printer's Workshop," c.1642.** French
  engraving, very legible: the full common press with its bar and frisket,
  the inking station, a second press, apprentices moving between stations.
  (`Abraham Bosse - A Printer's Workshop - WGA02669.jpg`, also in the Met's
  collection.)

So a game-accurate workshop layout is: **one or two common presses**, a
**compositor's bench** with type cases, an **imposing stone** for locking up
formes, an **ink station** (ink balls + ink block/slab), **block storage**
(the valuable, reusable woodblocks — this is literally your "inventory" of
owned imagery), **drying lines** overhead, a **paper stock**, and a
**counter/doorway** where commissioning characters appear. This is close to
your original "Cut & Copy" layout instinct, just populated with the real
machinery instead of an abstracted "case."

## 4. What they actually printed — witches were one line item among many

Woodcut + letterpress shops were jobbing businesses. Roughly, by volume and
reliability of income:

- **Bread-and-butter, steady:** almanacs (hugely profitable, predictable
  annual reprint), **ballads/broadside songs** (sold for up to a penny on
  the street — cheap, fast, constant demand), **proclamations and legal
  notices** (official, low-risk, guaranteed payment), **religious print**
  (psalters, catechisms, sermons, devotional sheets).
- **Bespoke, higher value, slower:** books proper — herbals, legal texts,
  title pages and printers' devices, maps.
- **Topical, risky, spiky income — the "wonder" trade:** single-sheet news
  reports of anything sensational: monstrous births, comets, executions,
  disasters, battles — and **witch trial pamphlets/broadsides** are simply
  the supernatural end of this same genre (e.g. *Newes from Scotland*, 1591;
  Matthew Hopkins's *The Discovery of Witches*, 1647, whose frontispiece —
  Hopkins flanked by two accused women and five named familiars — is on
  Wikimedia Commons and is almost certainly the exact image in the reference
  set you sent me). These paid well precisely because they were scandalous,
  which is also what made them a licensing target.
- A print shop that printed *only* witch pamphlets would be historically
  false — the real ones made their rent on almanacs and ballads, and
  witch-panic pamphlets were a lucrative but occasional and risky sideline.
  That's a better game economy anyway: steady low-margin jobs plus rare
  high-risk/high-reward ones.

## 5. The guild and the law were part of the job

- Printing in England was a **chartered monopoly**: the Stationers' Company
  (royal charter, 1557) controlled who could print at all, and enforced it —
  they could search premises, seize unlicensed stock, and destroy presses.
- The **1643 Printing Ordinance** (Parliament, Civil War period) required
  licensing for anything printed, and specifically empowered seizure of
  "scandalous and lying Pamphlets" — which is exactly the news/wonder/witch
  category above. Milton's *Areopagitica* (1644) was itself an unlicensed
  pamphlet protesting this law.
- Apprenticeship ran ~7 years; a shop's reputation and its master's
  standing with the Company gated what you could safely take on.

This gives a ready-made, *real* risk/reward lever: a legitimate almanac job
is safe and modest; a sensational unlicensed witch-pamphlet commission pays
far better and can get your press seized.

## 6. The detail that justifies reusing your "Cut & Copy" instinct

Woodblocks were expensive, slow to make, and durable (they could print tens
of thousands of impressions). Shops and publishers routinely **reused,
sold, and lent blocks** between different books and events — a stock witch
illustration wasn't a shortcut invented for this game, it's literally why
the same hook-nosed-hag-on-a-broomstick kept reappearing across unrelated
pamphlets for a century. If you want that insight to survive the pivot into
the new, more simulation-driven design, "which blocks you already own vs.
which you'd have to commission cut" is the natural place to carry it.

---

**Sources**
- [Printing press — Wikipedia](https://en.wikipedia.org/wiki/Printing_presses)
- [NIU Common Press](https://www.niu.edu/university-libraries/sca/about/commonpress.shtml)
- [Woodcut — Wikipedia](https://en.wikipedia.org/wiki/Woodcut)
- [Jost Amman, Das Ständebuch (1568) — Wikimedia Commons category](https://commons.wikimedia.org/wiki/Category:Das_St%C3%A4ndebuch_(1568))
- [Jost Amman, "The Printer," 1568 — background notes](http://www.booktryst.com/2012/03/printer-1568.html)
- [Abraham Bosse, "A Printer's Workshop," c.1642 — Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Abraham_Bosse_-_A_Printer's_Workshop_-_WGA02669.jpg)
- [The discovery of witches, Matthew Hopkins, 1647 — Wikimedia Commons](https://commons.wikimedia.org/wiki/File:The_discovery_of_witches,_Matthew_Hopkins.jpg)
- [Licensing Order of 1643 — Wikipedia](https://en.wikipedia.org/wiki/Licensing_Order_of_1643)
- [Printing Ordinance of 1643 — First Amendment Encyclopedia](https://firstamendment.mtsu.edu/article/printing-ordinance-of-1643/)
- [Broadside ballad — Wikipedia](https://en.wikipedia.org/wiki/Broadside_ballad)
- [Type-high — definition and practice](https://www.dictionary.com/browse/type-high)
