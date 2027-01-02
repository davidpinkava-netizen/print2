# The cards: their own look, and smaller

Done 2026-12-30. The look panel (F2) has two halves, **The shop** and **The cards**, each with a day and a night.

- Cards: 10 colours and 23 settings (`CARD_COLOURS`, `CARD_DIALS` in `looks.gd`), four starting styles (`CARD_STYLES`: plain, worn, redletter, candlelit). Paper in `card.gdshader`, bars in `bar.gdshader`, worn ink, slip, grain and the room's colours in `over.gdshader`, laid only over the cards.
- `Hud` has six colours (INK, PAPER, HEAD, BTN, BAR, BARWORD), each a hair off the one chosen, so that two alike can be told apart when one is changed.
- The panel hangs seven sheets and sets out a sample forme while it is open, and lets no click through to the game. Nothing it does is written in the ledger.
- Everything flat is drawn at `c_size` (0.78 to begin with, the same day and night). Whatever goes from the room to the cards has to be divided by `hud.scale.x`.
- Order cards rest small at the foot of the room and open under the mouse (`folding` in `counter.gd`; not in the lesson).
- Settings copied before the cards had a look of their own leave the cards alone (they have no `bar`).
- Older tests run at full size with the cards open; `design cards` runs at the small size.
