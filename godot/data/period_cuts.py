"""Cuts of the 1640s and before, for the jobs that want a whole block: python3 godot/data/period_cuts.py
They take the places of cuts from the History of Witches and Wizards (1720) and the chapbooks of the eighteenth century. Writes
assets/cuts/<name>.png and godot/data/period_cuts.json, the recipes the block-cutter's bench opens them with."""
import json, os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, label
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
# name: (scan, what it is, crop as fractions of the scan (left, top, right, bottom), darker than this is ink)
L = 'assets/library/'; A = 'assets/sources/'
CUTS = {
 # the storyline jobs of the witch-finder (pictures only, 2027-01-02): Guazzo's Compendium maleficarum, Milan 1608, and Molitor's De lamiis, 1498
 'bksabbath': (A + 'guazzo-1608-dance.jpg', "The Witches' Ring Dance", (0.0576, 0.0783, 0.9555, 0.9094), 120),
 'bkfeast': (A + 'guazzo-1608-feast.jpg', "The Devils' Feast", (0.0603, 0.0940, 0.9521, 0.9236), 120),
 'bkgoatflight': (A + 'guazzo-1608-goat.jpg', "A Witch Riding to the Meeting", (0.0565, 0.0949, 0.9351, 0.8987), 120),
 'bkgifts': (A + 'guazzo-1608-throne.jpg', "The Devil and his New-made Witches", (0.0620, 0.0943, 0.9643, 0.9282), 120),
 'bkserpent': (A + 'molitor-1498-serpent.jpg', "Witches Conjuring with a Serpent", (0.0205, 0.0678, 0.7616, 0.9206), 105),
 'bkdoor': (L + 'pepys-p160-4.jpg', 'A maid with a basket, and an old woman at her door', None, 120),
 'bkpipe': (L + 'rox2-p308-96.jpg', 'A man at his pipe, and his family', None, 120),
 'bkfast': (L + 'pepys-p164-5.jpg', 'A woman lying in bed, and bread on the table', None, 120),
 'bkcrones': (L + 'pepys-p132-2.jpg', 'Three witches and their familiars, 1619', None, 120),
 'bkshopwife': (A + 'woman-shop-window.jpg', 'A woman at her shop window by candle', None, 120),
 'bkfish': (L + 'pepys-p473-19.jpg', 'Two monstrous fishes', None, 120),
 'bkladle': (L + 'rox2-p694-203.jpg', 'A wife beats her husband with a ladle', None, 120),
 'bkhellmouth': (L + 'rox1-p435-144.jpg', 'The mouth of hell', None, 95),
 'bklantern': (A + 'lantern-men-clouds.jpg', 'Two men with lanterns under a strange sky', None, 120),
 'bkhalberds': (A + 'halberdiers-rider.jpg', 'A rider taken among halberds', (0, 0, 1, .975), 120),
 'bkships': (L + 'rox1-p049-4.jpg', 'Two ships in a gale', None, 90),
 'bktown': (L + 'pepys-p193-8.jpg', 'A great man before a town, and the dead', None, 120),
 'bkswim': (A + 'user2.jpg', 'Witches apprehended: the swimming, 1613', None, 120),
 'bkcounter': (L + 'rox1-p233-66.jpg', 'A great man and his clerks, and two suitors', None, 120),
 'bkdeathbed': (L + 'rox1-p467-155.jpg', 'A minister at a sickbed', None, 120),
 'bkmaypole': (A + 'maypole-town.jpg', 'A maypole in the town', None, 105),
 'bkscaffold': (L + 'rox1-p359-114.jpg', 'A woman goes up to the scaffold', None, 120),
 'bklambe': (L + 'pepys-p313-12.jpg', 'Doctor Lambe in his circle, 1628', (0, 0, 1, .634), 120),
 'bkplough': (L + 'pepys-p408-17.jpg', 'A ploughman sees a rider in the air', None, 120),
 'bkastronomer': (A + 'amman-astronomer-1568.jpg', 'The astronomer, by Jost Amman, 1568', None, 120),
 'bkhorns': (A + 'wife-saws-horns.jpg', 'A wife saws off her husband’s horns', None, 120),
}
def trim(ink):
    """To the picture's own frame: the outermost rows and columns that hold real ink."""
    r, c = ink.mean(1), ink.mean(0); ys, xs = np.where(r > .03)[0], np.where(c > .03)[0]; return xs[0], ys[0], xs[-1] + 1, ys[-1] + 1
out = {}
for k, (src, name, crop, thr) in CUTS.items():
    a = Image.open(f'{root}/{src}').convert('L'); W, H = a.size
    x0, y0, x1, y1 = [round(f * n) for f, n in zip(crop or (0, 0, 1, 1), (W, H, W, H))]
    g = gaussian_filter(np.asarray(a).astype(float)[y0:y1, x0:x1], .6); ink = g < thr
    l, n = label(ink, np.ones((3, 3))); size = np.bincount(l.ravel()); ink &= size[l] >= 10   # specks of the paper
    b = trim(ink); p = [x0 + b[0], y0 + b[1], x0 + b[2], y0 + b[3]]
    big = Image.fromarray(np.uint8(np.where(size[l] >= 10, g, 255)[b[1]:b[3], b[0]:b[2]])); s = max(1, 1100 / max(big.size)); big = big.resize((round(big.width * s), round(big.height * s)), Image.LANCZOS)
    v = np.asarray(big).astype(float); Image.fromarray(np.uint8(np.clip((v - thr) * 6 + 128, 0, 255))).save(f'{root}/assets/cuts/{k}.png', optimize=True)
    out[k] = {'kind': 'block', 'src': f'assets/cuts/{k}.png', 'w': int(p[2] - p[0]), 'h': int(p[3] - p[1]), 'ox': int(p[0]), 'oy': int(p[1]), 'name': name,
              'cut': {'src': src, 'thr': thr, 'poly': [[int(p[0]), int(p[1])], [int(p[2]), int(p[1])], [int(p[2]), int(p[3])], [int(p[0]), int(p[3])]], 'blur': .6, 'minblob': 10, 'close': 3}}
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'period_cuts.json'), 'w'), indent=1, ensure_ascii=False); print(len(out), 'cuts')
