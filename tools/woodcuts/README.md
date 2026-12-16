# Woodcut cutting tools

How the figure pieces in `assets/cuts/` were made. The source scans are not in
the repository (see Credits in the top README); put them where `spec.json`
says (`user/N.*`, `wm/full_NN.png`) under a working folder and point `S` in the
scripts at it.

- `grid.py src out x0 y0 x1 y1 step scale` — a scan with a labelled grid, to read outline coordinates off.
- `spec.json` — each piece: its scan, outline polygon (scan pixels) and ink threshold.
- `ov.py name` — draws a piece's outline on its scan, to check it.
- `cut.py spec.json [names]` — cuts the pieces: black ink, white inside, clear outside.
- `build.py` — anchors (chin, face size, hand, feet) for each piece; writes
  `assets/cuts/*.png` and `data/woodcuts.js`. `R` must point at the repository.
