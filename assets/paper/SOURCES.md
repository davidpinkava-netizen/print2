# Paper textures (for the delivered sheet; mock-up stage)

- stained-leaf.png: toning, a water stain and show-through, lifted from a blank-ish leaf of
  *Maison rustique, or the Countrey Farme* (1616), Wellcome Collection L0064358 (CC BY).
  The printing was removed with a grey closing filter and a blur; the darkness was turned into an alpha mask,
  so the game can tint it with the week's ink.
- watermark-pot.png: pot watermark no. 12893, from C.-M. Briquet, *Les Filigranes* vol. 4 (1907), p. 250
  (archive.org BriquetLesFiligranes4), public domain. Alpha mask, as above.
- leaf-stipple.png, leaf-hatch.png, leaf-cross.png: the stains and toning of a blank endpaper bound with
  *A Necessary Warning to the Ministerie of the Kirk of Scotland* (1643), Princeton copy on archive.org
  (necessarywarning00chur, leaf 3), drawn as stipple, hatching or crosshatching by tools/paper/engrave.py,
  with the source's photographic lighting taken out. Only ink or paper, no greys.
- watermark-pot-dots.png: the Briquet pot, drawn in dots.
- tools/paper/sheet_engrave.py (mock-up stage): prints a screenshot of the sheet onto the same endpaper
  (realistic: ink spread, uneven take, type bite), then engraves the whole page (lines, crosshatch or stipple),
  keeping type and cuts solid.
- thumb-galton.png: Francis Galton's right forefinger, from the title page of his *Finger Prints* (1892),
  Wellcome Collection L0032696 (CC BY). Galton's ridges as printed; only the oval outline and the lighter side were added.
- Good paper for the mock-ups: a blank leaf from Boston Public Library's *Philaster* (1634), archive.org philasterorlovel00beau_1, leaf 3.
- In the game (TYPE_HIGH.PAPERLOOK, made by tools/paper/make_paperlook.py): source-fine-philaster-1634.jpg (the Philaster leaf above)
  and source-coarse-necessary-warning-1643.jpg (*A Necessary Warning*, 1643, Princeton, archive.org necessarywarning00chur, leaf 3,
  turned a quarter), each as a greyscale map of its stains; and thumb-galton.png at three quarters size.
