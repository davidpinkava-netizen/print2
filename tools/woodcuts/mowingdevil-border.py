# The Mowing-Devil (1678) was printed without its right-hand border: the rules stop short.
# Make a copy of the scan with the border finished, as the left-hand one: wf-mowingdevil.jpg.
from PIL import Image
import numpy as np
import os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')   # run: python3 tools/woodcuts/mowingdevil-border.py
src=os.path.join(ROOT, 'assets/sources/wf-flamemaze.jpg')
a=np.asarray(Image.open(src).convert('RGB')).astype(np.int16)
H,W,_=a.shape
S=86; X0=1590; W2=X0+S                  # the left border strip, cols 0..85, mirrored at X0..X0+85
strip=a[:, :S][:, ::-1]
out=np.zeros((H,W2,3),np.int16); out[:, :W]=a
out[:, W:]=strip[:, W-X0:]             # the ground beyond the old edge
# 1. the top and bottom rules, straight, from where they flare to the new outer line
rules=list(range(20,87))+list(range(890,956))
END=X0+S-32                              # the outer edge of the new outer line
for x in range(1490, END):
    out[rules, x]=a[rules, 1380+(x-1490)%60]
# 2. the two vertical lines, from the middle of the left-hand border, top rule to bottom rule
# (row for row from the left-hand border; across the rules, from rows just inside them)
for y in range(42, 935):
    c=strip[y] if 100 <= y <= 870 else strip[100 + (y - 42) % 40] if y < 100 else strip[830 + (y - 870) % 40]
    for i in range(S):
        x=X0+i
        if x>=W and y not in rules and x<W2: out[y, x]=c[i]
        else: out[y, x]=np.minimum(out[y, x], c[i])
Image.fromarray(out.clip(0,255).astype(np.uint8)).save(os.path.join(ROOT, 'assets/sources/wf-mowingdevil.jpg'), quality=92)
print(W2,H)
