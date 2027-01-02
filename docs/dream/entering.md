# Entering the dream (the designer's idea, 2026-12-31; built)

1. The candle is out and the shop is dark. The words "You dream" appear.
2. As the words fade, the candle comes back on by itself.
3. From somewhere in the workshop the sheet the dream is based on flies up slowly until it fills the screen.
4. Its printed text melts and runs together into something like instructions, in the voice of the sheet: "Run before he catcheth you."
5. The workshop behind it fades into darkness.
6. The sheet is torn in half, and through the tear the dream world slowly appears around you.

## Notes for building it
- The sheet is the player's own, as printed: its words, its ink, its faults. It should leave the place where it really hangs or lies.
- The new words must hold everything the player needs: run, steer, look back. Old spelling is right here, since it is a printed sheet.
- The flight can use what the finished sheet already does when it flies off the press.
- The tear follows a ragged line with pale fibres, and has a sound of its own.
- Every dream can use the same way in, each with its own sheet and its own line.
- It must be possible to skip it after the first time.

## As built (godot/scripts/threshold.gd, shaders/threshold.gdshader; pictures: way-in.jpg)
- The sheet leaves the far line, where it hangs until the week is out, and is back there in the morning.
- Only the words melt. The woodcut stays whole, Devil and all, and moves over to its new place (a version with the Devil gone out of the picture was tried: the designer found it awkward).
- The new headline is "Look behind thee" (the designer's). The verses under it are the instructions. Each of the three tones has its own.
- A click tears the sheet, or eleven seconds. After the first time, a click also hurries the rest.
- The lane is empty and nothing moves until the player looks behind. Then he is there, stirs, and it begins. In the plain dream nobody is behind; when you turn back, he stands at the end of the lane.
- Not yet built: the seven beats, his shrinking at every look back, the sounds in devil-sound.md.
