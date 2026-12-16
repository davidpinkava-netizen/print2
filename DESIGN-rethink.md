# TYPE HIGH — the rethink

A rework of the Type High prototype (`prototype2.html`) around a simpler,
more pointed loop: you choose **how sensational** each sheet is, and the
town lives with what you printed. It also folds the original *Cut & Copy*
idea (figures assembled from swappable parts) back in.

Decisions already made:

- **Where:** evolve `prototype2.html`, not a new prototype.
- **The picture:** a base figure with swappable parts.
- **Failure:** arrest ends the game; debt is allowed but has teeth.
- **The apprentice:** you choose for each job whether to print it yourself
  or hand it to the apprentice, and he's there from day one.

## The loop, one day at a time

1. **Morning news.** Pop-up messages: consequences of what you printed
   before, and warnings about the law (see *Sensation* and *Consequences*).
2. **The counter.** Named, recurring characters bring commissions. You
   **accept or refuse** each one. Refusing costs you a little of that
   character's goodwill. Customers who like you come back with better work;
   ones you keep refusing stop coming.
3. **Supplies.** Printing uses **paper** (reams) and **ink** (pots) from
   your store. A paper merchant sells both, cheaper in bulk. If you run out,
   you can't print, and a job you can't print is a job you've refused.
4. **Make the sheet:**
   1. **Choose the text.** Every commission comes with three versions of
      the same story, from plain to sensational to inflammatory. The more
      sensational, the more copies sell and the more you're paid, and the
      more the **sensation meter** rises.
   2. **Make the picture.** Pick a base figure from your stock (a woman, a
      preacher, a soldier, the Devil…) and swap its plugged parts: **head,
      hands, what it holds, and a creature at its feet**. Period shops really
      did this: composite woodcuts with removable plugs. The parts carry
      meaning. Horns, a familiar or a poppet make the sheet more sensational
      and tilt it towards witchcraft. Parts are owned stock you buy or have
      cut. The customer still asks for something, and pays less if the
      picture strays from it.
   3. **Print it.**
      - **Yourself, as master printer:** the hands-on steps (ink the matrix,
        lay the damp paper, fold the frisket, run the bed under the platen,
        pull, hang to dry). A good hand gives better quality and more money.
      - **The apprentice:** instant, lower quality, less money, and a small
        chance he botches it.
5. **Sale.** Pay = the base price × the text's multiplier × print quality ×
   how well the picture matched the ask, minus paper and ink.
6. **The world reacts.** Every sheet has a **tone**, and the town keeps a
   running tally of each tone you've put on its streets.

## Sensation — the law

One meter, 0–100. Sensational and inflammatory texts raise it, and so do
some picture parts. It falls slowly each day, and pious work lowers it
further. Its stages are legible and deterministic, so there's no hidden
dice:

| Meter | Message | What it means |
|---|---|---|
| 40 | *"News of inflammatory prints is getting about."* | A warning; nothing happens yet. |
| 60 | *"Officers of the law are making enquiries."* | Searches become possible. Unsold inflammatory stock can be seized and fined. |
| 80 | *"The magistrate has issued a warrant."* | A countdown of a few days. Get the meter below 60 in time (print pious work, take nothing sensational, or burn your stock) or be raided. |
| 100, or the warrant runs out | Raided and arrested. | **Game over:** the press is broken up and you go to prison. |

This replaces the current licensed/unlicensed flag, licence checkbox and
search dice. The plain text is, in effect, the one a licenser would pass.

## Consequences — the town lives with your prints

Each sheet adds to the tally for its tone. When a tally crosses a
threshold, a news event fires and changes the game:

| Tone | Escalating news (examples) | Effect |
|---|---|---|
| **Witchcraft** | "A widow at Faversham is accused, and your sheet is read aloud at the alehouse." → "Searchers of witches come into Kent." → "Three women are hanged at Faversham." | Demand for witch sheets rises, because the panic feeds itself, and so does the sensation each one brings. Your stock picture turns up described in a deposition: the Cut & Copy idea. |
| **Zealous** | "Apprentices smash the windows of St Mary's." → "A riot at the Exchange; a man is killed." | Sensation rises faster. Some customers stop coming. |
| **Pious** | "Alms are given at Paul's Cross." → "A quiet Sabbath; the parish is calm." | Sensation falls faster. Respectable customers come back. |
| **Wonder** (comets, monsters) | "Crowds gather to watch the sky." | Sells well and is fairly harmless; in excess it feeds the zealous tally. |
| **Political** | "A printer in Southwark is taken up for sedition." | Mostly a warning, and it sharpens the meter. |

**Historical note:** in England, witches were **hanged**, not burned.
Burning was the Scottish and continental practice, and in England was
reserved for crimes like petty treason. The **Faversham** trial (Kent,
1645), a few miles from Whitstable, is real and falls in Hopkins's years,
which makes it a ready-made local anchor. News items should keep to what
English law did.

## Money

- Rent every Saturday, as now.
- **Debt is allowed.** Below zero you owe a **moneylender** character at
  weekly interest. Past a debt limit, the **bailiffs** come: game over.
- Supplies are the other running cost, and ordering ahead in bulk is the
  main money-management skill.

## Characters (first cast, all fictional)

- **Tobias Ward**, ballad-monger: cheap, quick, always wants it hotter.
- **Mistress Ann Rowe**, a stationer's widow: almanacs and steady work.
  Steady pay, and she hates scandal.
- **Master Josiah Crane**, a minister: sermons and warnings, pious or
  zealous depending on the week.
- **Mr Thorne**, a gentleman down from Essex: witch pamphlets, paid well.
  He asks for them as they're "seen".
- **The Westminster clerk**: proclamations. Safe, official, and he lowers
  your sensation.
- **Ezra Pell**, paper merchant: sells paper and ink, and gives credit to
  good customers.
- **Mr Hale**, constable: delivers the warnings in person as the meter
  climbs.
- **Old Mother Gilby**, moneylender.

Real people (Hopkins, Parliament, the King) appear only in the news, never
as characters you deal with.

## What happens to the current prototype

| Now | After the rethink |
|---|---|
| Customers at the counter, picked by weight | Named characters with goodwill; accept or refuse |
| Paper cost per job | A paper and ink store you buy from the merchant |
| Composing type from a letter tray | Choosing one of three texts |
| One fixed block, or stand-in blocks | Base figures with swappable plugged parts |
| Licence checkbox, notice, search dice | A deterministic sensation meter with staged warnings |
| Standing type, routine runs | The apprentice (per-job choice) |
| Rent, game over when short | Rent plus debt, moneylender and bailiffs |
| Journeyman, second press, type case, cutter, freedom | Parked for now; progression comes back after the core works |
| No world reaction | Tone tallies and the news ticker |

Kept as they are: the period art, the bench (cutting a new part is still a
carving job), the press steps, the delivery screen, the season and the
content file. Content stays data-driven.

## Build plan

1. **The core loop:** characters with accept/refuse, the three-text
   choice, the sensation meter with staged messages, warrant and arrest,
   the apprentice-or-yourself choice, the paper and ink store with the
   merchant, and debt with the moneylender.
2. **The picture:** base figures plus plugged parts, a parts inventory,
   and parts that carry tone and sensation.
3. **Consequences:** tone tallies, news events, and their effects on
   demand and on the meter.
4. **Balance:** simulate, tune, then bring back progression.
