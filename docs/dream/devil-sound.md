# The Devil's dream: sound

**Rule:** your steps are bright, dry and central. Anything behind is dull. His step is your step's *late echo*: one of his to every two of yours, and the lateness shrinks as he gains. No music. Cut the present heartbeat: it hides his feet.

## 1. The seven beats (inflammatory dream)

| Beat | Heard | Where | Silence |
|---|---|---|---|
| 1 Lane | Your steps; thin wind; one dull midnight bell | Steps centre, wind wide, bell far left | Wind stops at 5 s. Only you |
| 2 First look | A house-frame groans under weight; first late step | Behind; centre as you turn | Half a second before the groan |
| 3 Bend | Your steps, a natural-seeming echo | Echo dull, on the outer side of the bend | His groans stop: he has left the roofs |
| 4 Narrows | His pelt brushes plaster | Brush left, then right | No wind at all |
| 5 Open place | One bell | You centre, bell right | 1.5 s: turf swallows his steps. No breath, so not yet at your shoulder |
| 6 Last lane | Each sheet rustles as you pass, then again as he does; in-breaths | Yours at the sheet's side, his duller | No wind, no bell |
| 7 Door | Reached: latch, door. Caught: the press closes, he breathes out | Centre | First, 0.6 s of nothing |

## 2. His body and voice by distance

He has no words. He only **breathes in**.

| Gap | Layers | Place and filter | Step lateness |
|---|---|---|---|
| Far, over 30 m | Timber groan, soft step | Centre, low-pass 500 Hz, very quiet | 0.30 s |
| Middle, 30-15 m | Step, some lead rattle | Slightly left and right by foot, 900 Hz | 0.22 s |
| Near, 15-9 m | Step, pelt brush, rattle | Wider, 1,800 Hz | 0.12 s |
| Shoulder, under 9 m (caught at 5) | In-breath, faint step | One side, 3,000 Hz, dry | 0: hidden under yours |

- Glide between rows over 0.4 s; change lateness only between steps.
- As he shrinks, his step rises in pitch (0.55 to 0.85) and loses weight: a falling house becomes a hoof.
- **How the ear knows he gains:** the echo tightens, dullness clears, rattle joins. When the echo vanishes and breath begins, he is there.
- Steer left and he breathes on the right, where there is room.
- **Stumble:** your steps stop for the stumble; his carry on, uncovered.
- **Looking back:** follow the turn of the head (about 0.2 s). His steps move to centre, open to 4,000 Hz and rise 3 dB; yours fall 4 dB; wind dips. His breath *stops* while you look. Turn away and, after 0.3 s, it begins again. Never lower obstacle sounds.
- **Laptop speakers:** put the weight of every sound at 180-900 Hz; nothing important below 150. Lateness and dullness still work in mono.
- **Browser caution:** live filters may fail in Godot's default web playback; test early. Fallback: bake dull and clear versions of his sounds and crossfade.

## 3. Sounds to make, in order

1. **His step**, 0.35 s, 6 takes. Hoof on wood. `knock` with modes 190/340/610 Hz, small `puff`.
2. **Your step**, 0.15 s, 8 takes. Leather on stone. Short `puff` 300-1,800 Hz and a faint 420 Hz knock.
3. **In-breath**, 0.9 s, 5 takes. Air through wood. Noise, 350-1,400 Hz, swelling, cut short.
4. **Sheet rustle**, 0.4 s, 6 takes. Several tiny `puff`s, 600-2,500 Hz.
5. **Lead rattle**, 0.3 s, 5 takes. Loose type in his pelt. Five quiet, lowered `type` knocks.
6. **Timber groan**, 1.4 s, 3 takes. Press frame under load. Irregular quick knocks, 200-500 Hz.
7. **Platen**, 1.2 s, 2 takes. Padded wooden press. Groan, low `block_down`, then paper.
8. **Door and latch**, 0.8 s, 2 takes. Oak. Two knocks, then a 180 Hz thump.
9. **Stumble**, 0.5 s, 4 takes. Hollow wood, cloth. Low knock and soft `puff`.
10. **Pelt brush**, 0.6 s, 4 takes. Ink-ball on plaster. Grainy noise, 300-1,500 Hz.
11. **Dull bell**, 3 s, 1 take. Lead rather than bronze. Four uneven modes, 220-900 Hz.
12. **Wind**, 12 s loop, 1 take. Paper drawn over paper. Slow noise, 250-900 Hz.

## 4. By the words printed

**Plain:** walking steps, bell, long silences; no late step.
When he slips behind you, the wind stops; then one far in-breath. The door barely sounds.

**Sensational:** he walks. His late step is even and never hurries, with little rattle.
More silence between sounds; breath only at the shoulder.

## 5. Keep only this

**The late step.** You hear your own echo. It is a little late. Then less late. Then there is no echo.
