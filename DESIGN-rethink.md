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

## Phase 1 — as built

The core loop is in `prototype2.html`. All numbers live in
`data/type-high-content.js` (`CHARACTERS`, `COMMISSIONS`, `ECONOMY`).

- **Each day:** a morning news dialog when there's news (quiet mornings
  don't interrupt). Three commissions at the counter: **accept** one into
  the order book, or **refuse** it (−1 goodwill). Work you accepted and miss
  costs −2. You print **one job a day yourself**, and the **apprentice runs
  one more**. Then *Close up for the night*.
- **Customers:** six characters, each with goodwill 0–10 shown as pips.
  Delivering gives +1, more if you printed the tier they like (Tobias Ward
  and Mr Thorne like it hot). Printing a tier they dislike costs −2 (Mistress
  Rowe won't have inflammatory). Each point above or below 5 is ±4% pay. At
  0 they take their trade elsewhere for good. Goodwill also weights who
  comes to the counter.
- **Three texts:** each commission offers 1–3 versions, each with its own
  headline, gist, pay multiplier, effect on the meter (negative for pious
  and official work) and tone (stored for phase 3).
- **Supplies:** paper (reams) and ink (pots), bought from Ezra Pell, a
  ream at 1s or six for 5s, a pot at 8d or four for 2s 4d. A job you lack
  stock for can't be printed.
- **Yourself or the apprentice:** your own run goes through the press
  room. The apprentice sets the type now, so composing is gone and it's
  lock-up and ink, pull, hang. The quality comes from your inking. The
  apprentice's run is instant: 45% good, 40% pale, 15% botched (pays half),
  and his rough work pays 85% overall. A new block can only be cut by you.
- **The sensation meter:** falls 6 a day. At 40 and 60, Mr Hale's
  warnings. From 60, each inflammatory sheet printed in the last 3 days is
  traced to you and fined 3s. At 80, a warrant: be below 60 within 3 days or
  you're arrested. At 100, arrested at once. From 60 you can **burn your
  unsold sheets** once a day: −15 on the meter, 4s in lost sales.
- **Money:** rent £1 4s every Saturday. The purse may go negative (owed to
  Old Mother Gilby, 10% interest a week). Owing more than £1 on a Saturday
  night brings the bailiffs: game over.
- **Parked:** the journeyman, second press, type case, block-cutter and
  Company freedom, plus standing type, routine runs, licences and search
  dice, are all out of the game for now. They're in git history before this
  commit.

**Balance check** (simulated, 6-week season, 2,000 seasons per row; the
player accepts work up to 3 open orders and keeps paper and ink topped up):

| Strategy | Survives | Arrested | Bailiffs | Purse at the end |
|---|---|---|---|---|
| Plain texts only | 73% | 0% | 27% | ~6s |
| Sensational while the meter's under 30, plain above | 100% | 0% | 0% | ~68s |
| Bold: inflammatory under 30, sensational under 50, plain above | 100% | 0% | 0% | ~74s |
| Inflammatory unless the meter's at 60 or there's a warrant | 100% | 0% | 0% | ~62s |
| Always the hottest text | 0% | 99% | 0% | — |

Plain work alone barely pays the rent, so you're pushed to print what
sells. Printing what sells without watching the meter ends in prison.

## Playtest round 1 — changes

From the first play of phase 1:

- **Supplies:** your purse is shown under Ezra Pell's buttons, with what
  you've spent with him today. Buying anything you can't cover from the
  purse asks first ("Borrow from Mother Gilby?").
- **Greyed-out buttons say why**, in brackets. For example: *Print It
  Yourself (you've printed today)*, *Give It to the Apprentice (only you can
  cut a new block)*, *(not enough paper)*, *(ill today)*, *(the press is down
  today)*.
- **Deadlines:** orders due tomorrow get a dashed *Due tomorrow* tag, and
  orders due today a solid one. Each morning's news lists what's due that
  day. *Close Up for the Night* with work still due asks first.
- **Popups have an illustration slot.** For now it's a hatched placeholder
  naming the picture wanted (e.g. *The broken press*, *Mr Hale, the
  constable, at the door*). An event with an `img` set shows that picture
  instead.
- **The meter cools faster if you lay low.** It falls 6 each night, and 10
  if you printed nothing sensational or inflammatory that day. A line under
  the meter says so. Pious and official texts still lower it at once.
- **The journeyman is back:** hire him at the counter for 2s a day, paid
  with the rent on Saturday. He prints one more job a day (95% pay, rarely
  botched), and one more customer comes to the counter each day. You can let
  him go.
- **Burning the unsold sheets asks first**, saying the cost and how far the
  meter will drop. When the morning news brings the constable and burning is
  possible, the news popup offers it.
- **Customer portraits:** an oval placeholder with initials, at the
  counter, in the order book, on the work panel, in the news and in the
  customer list. A character with `portrait` set shows that picture instead.
- **Fortune and misfortune:** each morning after the first there's a 12%
  chance of an event, shown in its own popup. The events are listed in
  `ECONOMY.events`.
  - Misfortunes: fire in the drying loft (half your paper), the press screw
    splits (pay the joiner 15s, or nobody prints today), rats (2 reams),
    frost (2 pots of ink), a cutpurse (3s), the apprentice falls ill.
  - Fortunes: a Bristol reprint (+4s), Ezra Pell overstocked (+3 reams), a
    bigger scandal elsewhere (meter −12), a godly gift (+5s).

**Balance check** (same simulation; journeyman hired from week 2):

| Strategy | Before | Laying low | Plus the journeyman (2s a day) |
|---|---|---|---|
| Plain only, survives | 73% | 73% | 71% |
| Mixed, purse at the end | 67s | 72s | 99s |
| Bold, purse at the end | 74s | 80s | 106s |
| Always the hottest text, arrested | 99% | 100% | 100% |

The journeyman roughly pays for himself and about 25s more, if you keep him
in work.

## Playtest round 2 — customers, reputation, the week's books

- **Personalities.** Each customer has traits, shown as small tags on their
  offers and in the work panel. All of them are set in `CHARACTERS` in the
  content file.
  - *Haggles* or *Pays well*: `payMult`.
  - *Tight deadlines*: `dueShift`.
  - *Impatient* or *Patient*: `patience`, the days an offer waits.
  - *Fussy about pictures*: `picky`.
  - *Wants it hot*, *Likes a sensation*, *Disapproves of scandal*, *No
    inflammatory work* and *Finds plain work dull*: `likes` and `dislikes`.
- **Wrong work upsets people.**
  - A text they dislike costs −2 goodwill.
  - A stand-in picture costs a fussy customer −2. Anyone else loses 1 if
    the stand-in is a poor match (pays under 75%).
  - A botched run costs −1.
  - The delivery report says why, and what mood the customer is in now:
    Loyal, Friendly, Content, Cool or Angry.
  - Lower goodwill means fewer commissions from that customer. At zero they
    leave for good.
- **Offers don't wait forever.** An offer stays at the counter for 2 days
  (1 for impatient customers, 3 for patient ones). Each card says how long.
  If you leave it unanswered, the customer goes elsewhere: −1 goodwill and a
  line in the news.
- **Your name** (0 godly – 100 notorious, starting at 25):
  - It moves with every sheet: pious −5, plain −2, sensational +4,
    inflammatory +8.
  - Honest customers (Mistress Rowe, Master Crane, the Westminster clerk)
    come less above 30, and not at all from 70.
  - Shady customers start coming at 40 and are at full strength by 70. They
    pay well, give tight deadlines, want it hot and find plain work dull.
    There are two: Nathaniel Sly, pamphlet-seller, and Captain Hobbes,
    disbanded officer.
  - Three new commissions came with them: a Popish plot, a witch-hunting
    pamphlet, and the army's grievances.
- **Mishaps are rarer.**
  - The apprentice now botches 7% of runs (was 15%), and the journeyman 3%.
  - Your own clean run can still blot now and then (5%).
- **The profit bar** ("This week"): takings against costs, rent and wages
  for the week included, with the profit or loss so far.
- **The week's books:** a Saturday-night report showing takings, costs,
  profit or loss, the purse, sheets printed by tier, your name and its
  direction, the sensation meter, and which customers think better or worse
  of you, are new, have gone, or stay away because of your name.
- **When nobody can print any more** that day, a popup asks whether to close
  up. It lists anything still due that can no longer be printed.

**Balance check** (simulated; laying low on; the new traits and name in
play; offers waiting at the counter not modelled):

| Strategy | Survives | Arrested | Purse at the end | Name, on average |
|---|---|---|---|---|
| Plain only | 67% | 0% | ~7s | godly |
| Mixed | 100% | 0% | ~53s | ~44 |
| Bold | 99% | 1% | ~57s | ~46 |
| Hot (inflammatory until the meter's at 60) | 90% | 9% | ~48s | ~40 |
| Always the hottest text | 0% | 99% | — | ends ~72 |

Hot play is now riskier than before. The shady customers it attracts bring
hotter work on tighter deadlines.

## Phase 2 — as built: the picture

Figures are composites, as period shops kept them. A body block has holes for
plugs that can be knocked out and swapped. All of it is data: `FIGURE` in
`data/type-high-content.js`.

- **Slots:** a figure (body), then a head, the hands, what the hands hold,
  and something at the feet.
  - Each part is drawn relative to its socket. The hands part sets where a
    held object sits (`grip`).
  - Arms are cut with a thin white edge so they read against black bodies.
- **Parts:** 32 in all.
  - 5 bodies: a woman, a citizen, a minister, a soldier and the winged Devil.
  - 8 heads, including a witch's hat, a horned head, a crown and a death's
    head.
  - 5 pairs of hands: praying, pointing, raised, holding out, and clawed.
  - 8 things to hold, including a Bible, a proclamation, a sword, a bloody
    knife, a broom, a poppet and a pitchfork.
  - 6 things for the feet, including a dog, a black cat, a toad, a serpent,
    and a skull and bones.
- **What a part does:**
  - `tags` say what it shows.
  - `heat` adds to the meter, so a lurid picture makes even a plain text
    hotter. Praying hands and a Bible calm it.
  - `sell` raises the pay.
  - `tone` is stored for phase 3.
- **Commissions ask for what they want shown** (`ask`, as tags):
  - Tobias wants the Devil.
  - Mistress Rowe wants a minister with a Bible.
  - Master Crane wants a minister with his hands raised, or a man with Death.
  - Mr Thorne and Nathaniel Sly want a woman with a familiar, or a witch.
  - Kit Barlow wants a man with a knife.
  - Sly also wants a minister with a knife (a Jesuit).
  - Captain Hobbes wants a soldier with a sword.
  - The emblem jobs (almanac, proclamations, comet, love ballad) still use
    whole blocks.
- **The composer:** a live preview with a checklist of what was asked for,
  what the picture adds to the talk and sales, and warnings. It opens with a
  best first try from the parts you own. Every part is a button.
  - Parts you don't own show dashed, with their cutting cost.
- **Getting parts:**
  - Buy them from Hans Brandt, the block-cutter, at the counter: bodies 8s,
    plugs 2s–4s.
  - Or cut them yourself at the bench, as part of printing the job with your
    own hand: 2s of boxwood for a body, 1s for a plug. The apprentice and
    journeyman can only use parts you already own.
- **Pay and goodwill:**
  - Each thing asked for that the picture doesn't show multiplies the pay by
    0.7, and costs goodwill: 1, or 2 if the customer is fussy.
  - An honest customer given a lurid picture loses 1 more ("finds the
    picture lurid").
  - A picture with heat 3 or more spoils laying low, like a hot text.
- **The start:** you begin with the woman, the citizen, the minister, the
  Devil, their heads, three pairs of hands and a Bible. The Devil, witch
  and preacher whole blocks are retired (in git history).

**Balance check** (approximate; parts modelled as about 5s bought early,
+3 heat and +7% sales a sheet): plain-only play survives about 90% of
seasons, mixed and bold about 100%. Hot play (inflammatory text until the
meter is near the warrant) is arrested about 14% of the time, 31% with a
journeyman. Always printing the hottest text is arrested every time. Lurid
pictures push careful players towards plainer texts.

**Next for the art:** the parts are placeholder drawings. The plan is to
replace them with figures cut from real public-domain 1640s woodcuts (the
Hopkins *Discovery of Witches* frontispiece, ballad stock figures), traced to
black and white and fitted to the same sockets.

## Phase 3, first pass — what your sheets do

- **Numbers on the sensation meter:** the current value (e.g. 47 / 100), and
  the stage marks labelled 0, 40, 60, 80 and 100.
- **Consequences** (`ECONOMY.consequences`):
  - Every sheet adds to a tally for its tone: plain 1, sensational 2,
    inflammatory 3, plus 1 for each picture part with a tone (a black cat
    adds to witchcraft).
  - Tallies fade by 15% each morning.
  - When a tone's tally passes a stage, there's a 50% chance that morning of
    a popup naming the last sheet of that tone and who it was printed for.
    For example: "As a result of *Witches in Every Parish*, the pamphlet you
    printed for Mr Thorne, searchers of witches are sent for in Colchester."
  - At most one consequence a morning, and at least 3 days apart for the
    same tone.
- **The stages:**
  - **Witchcraft:** talk at Manningtree → searchers sent for in Colchester
    → five women hanged at Chelmsford → an old woman swum in a millpond and
    drowned.
  - **Zealous:** windows broken in Cheapside → a Catholic priest beaten by a
    Protestant mob in Drury Lane → a church in Southwark stripped.
  - **Political:** soldiers refuse to march → blood at Westminster.
  - **Scandal:** a husband swears revenge (you pay a lawyer) → a brawl at
    the Bear.
  - **Wonder:** crowds on London Bridge; wonder sheets sell out.
  - **Pious** (the good ones): read in the churches → a collection for the
    poor (and a gift) → a drunkard reformed. They lower the meter, mend your
    name and win honest customers' goodwill.
- **Effects:** sensation, your name, the purse, and "demand": that tone's
  commissions come twice as often for 5 days. The panic feeds itself.
- **Historical note:** English witches were hanged, not burned. Burning was
  the Scottish and continental practice, so the popups say hanged.

## Real woodcuts — as built

The drawn figure parts are replaced by real 17th-century cuts, cut apart the
way printers plugged their blocks (sources in README.md, Credits).

- **How a piece is made.** Each figure is outlined by hand on its scan,
  thresholded to pure black, and saved as a PNG: ink black, the inside of the
  outline paper-white, the outside clear. The white backing lets a plug cover
  what's under it, as a real plug filled its hole.
- **How the pieces fit.** The head is cut off every body and kept as that
  body's natural head plug. A body records where its chin was, how big its
  face was, where its hand is and which side has free ground. A head is set
  chin to chin and scaled by face size, so any head fits any body; a held
  thing goes in the hand; a creature stands on the free ground. The numbers
  live in `data/woodcuts.js`, generated with the cut-outs.
- **The hands slot is gone.** Real cuts can't swap arms, so a gesture belongs
  to the body (the old woman's hands are raised, the scholar's hand holds the
  book). Tags that lived on hands moved to bodies and held things.
- **Bodies (8):** gentleman, goodwife, scholar in his gown (the minister), old
  woman, witch on her broom, the Devil, a man hanged, a woman hanged.
  Heads (10), held (Bible, knife; the sword is still drawn), and six creatures,
  four of them Hopkins's named imps.
- **Commissions changed:** the sermon now asks for a minister with the Bible;
  the warning ballad's "death" is a hanging; Captain Hobbes asks for a man with
  a sword (no soldier figure yet: the pikemen and musketeer in the supplied
  cuts overlap too much to cut apart).
- **Still to find:** a soldier, a sword, a crowned head, and a death's head.

### Revisions after the first look

- **The hanged are whole cuts.** Head and rope stay on; the head can't be
  swapped and the hands hold nothing (the composer says so in place of the
  choices). The noose heads are gone as plugs.
- **White behind every picture.** The page's grey paper made the white plug
  backing show; picture areas are now white, and so is the drawn art's "paper".
- **Traditional familiars.** A black cat, a toad and a snake join Hopkins's
  imps, as drawn stand-ins until real cuts are supplied. Jarmara is now
  "a fat spaniel imp" and counts as a familiar: in Hopkins's own frontispiece
  she is one of the named imps, and dogs were common familiars.
- **Creature pictures are drop-in.** Any picture in `assets/cuts/<name>.png`
  is fitted to the creature's height and stood at the free side of the figure;
  a white ground drops out (multiply). See `assets/cuts/README.md`.

- **The picture's tally.** Under the composed picture: accuracy (how many of
  the asked-for things it shows, and the pay cut for what's missing),
  sensation (+ or calms), extra sales, and what the picture does to the pay
  overall (accuracy × sales). A line below adds the chosen text: "With the
  inflammatory text: sensation +25 in all", and it updates as you pick a text.

## Shop growth and the stories — as built

**Improving the shop** (the joiner, the smith and the founder; bought once):

| | Cost | Does |
|---|---|---|
| An iron screw | 8s | Your own runs never blot by mischance; the "screw has split" misfortune can't happen |
| A new fount of type | 12s | Apprentice good/pale/botched .72/.25/.03; journeyman .88/.11/.01 |
| A drying loft | 10s | One more commission at the counter each morning |
| A second press | £2 10s | Book work |

No grades of quality for designs: Hans Brandt sells one kind of each.

**Books.** With the second press, a bookseller may come to the counter on a
morning when the press is free (40%). A book takes 4–6 days of one pair of
hands — yours or the journeyman's, never the apprentice's — and pays £1 15s –
£3 when the last sheet is dry, at the close of its last day. Late (an event can
pie a forme), it pays 80 in the hundred and the customer is put out. It counts
double toward your name and the talk. Seven books: herbal (Rowe), sermons
(Crane), ordinances (the clerk), a witch discourse (Thorne), a ballad garland
(Tobias), and two that only the stories bring: the witchfinder's own book and
a reprint of Scot's *Discoverie*.

**Scenes.** A Background slot sits behind the figure: plain paper, a gallows,
a town, a room, open country (3s each from Brandt, or cut at the bench).
Four scene commissions ask for one. They pay more and take two days: whoever
prints one is busy tomorrow too.

**Events**: 22 now, at one morning in four, some only when they make sense
(a pied forme only with a book on the press; the split screw only without
the iron one; the journeyman drunk only if you have one).

**Stories**: steps in four threads, each happening once, at most one a
morning (data: `STORIES` in `data/type-high-content.js`).

- *The informer.* Once Nathaniel Sly has been at your counter, Mr Sparrow of the
  Committee of Examinations asks you to report on him. Agree, agree and warn
  Sly, or refuse. Telling Sparrow the truth loses you Sly, brings a brick through
  the window, and earns a favour: the next warrant is not served. Lying pays
  the same, until Sparrow finds out.
- *The secret press.* Amos Tench of Coleman Street prints at night in your
  cellar for 2s a night (4s once the army debates at Putney). Every night
  there's a chance of a raid, more if the talk is high, Sparrow suspects or the
  apprentice talks. A false wall hides the press; otherwise bluff (even odds
  of arrest) or give up Tench.
- *Witchfinder / sceptic.* The witchfinder's man offers steady witch work at a
  good price; a vicar who has watched the searchers asks you to print his
  sermon against them. Have both and you must choose. With the second press,
  each offers a book. Late in the season, news comes that the witchfinder is dead.
- *The curse.* Print a hot witch sheet and an old woman who was named in it
  comes to your door. Shut it, and the house is cursed: only misfortunes, twice
  as often, until you pay the parson, bury a witch bottle, print her name
  clear, or ride it out. Whether the curse is real is left open.

Story characters join the customer list only once met. A raid that goes
wrong ends the game like a warrant.
