"""The small sounds of handling, made from struck modes and soft noise: python3 tools/sounds.py  ->  godot/art/sound/
Rule (docs/decisions.md): close, dry, soft at the edge, woody or papery, never shrill, several takes of each."""
import numpy as np, wave, os
R = 44100; OUT = os.path.join(os.path.dirname(__file__), '..', 'godot', 'art', 'sound'); rng = np.random.default_rng(1647)

def band(n, lo, hi, slope=2.0):            # noise between two pitches, with soft shoulders
    s = np.fft.rfft(rng.standard_normal(n)); f = np.fft.rfftfreq(n, 1 / R) + 1
    a = np.fft.irfft(s / (1 + (lo / f) ** (2 * slope)) ** .5 / (1 + (f / hi) ** (2 * slope)) ** .5, n); return a / abs(a).max()
def knock(n, at, modes, force=1.0, soft=.0025):   # one touch of wood: each mode (Hz, loudness, seconds it rings), a rounded start
    t = np.arange(n) / R - at; on = t >= 0; t = np.where(on, t, 0); out = np.zeros(n)
    for f, g, d in modes:
        f *= rng.uniform(.975, 1.025); out += g * rng.uniform(.8, 1.2) * np.sin(2 * np.pi * f * t) * np.exp(-t / d)
    return out * on * (1 - np.exp(-t / soft)) * force
def puff(n, at, lo, hi, rise, fall, force):
    t = np.arange(n) / R - at; e = np.where(t < 0, 0, (1 - np.exp(-np.maximum(t, 0) / rise)) * np.exp(-np.maximum(t, 0) / fall)); return band(n, lo, hi) * e * force
def room(a, wet=.10):                      # a small room full of wood and paper: a few dull early answers
    out = a.copy()
    for ms, g in [(7, .5), (13, .4), (21, .3), (34, .2), (49, .12)]:
        k = int(R * ms / 1000 * rng.uniform(.95, 1.05)); b = np.convolve(a, np.hanning(41) / np.hanning(41).sum(), 'same'); out[k:] += b[:-k] * g * wet * 2
    return out
def save(name, a, peak):
    n = len(a); a = room(a); f = min(n, int(.03 * R)); a[-f:] *= np.linspace(1, 0, f); a *= peak / abs(a).max()
    w = wave.open(os.path.join(OUT, name + '.wav'), 'wb'); w.setparams((1, 2, R, 0, 'NONE', '')); w.writeframes((a * 32767).astype('<i2').tobytes()); w.close()

BOX = [(168, 1.0, .050), (322, .75, .036), (590, .42, .022), (985, .20, .012), (1540, .08, .006)]   # a block of boxwood set down among wood and metal
for i in range(5):                         # set down: it touches with one edge, then sits
    n = int(.42 * R); gap = rng.uniform(.016, .034); a = knock(n, .004, BOX, .38) + knock(n, .004 + gap, BOX, 1.0) + puff(n, .004, 300, 1700, .002, .016, .20) + puff(n, .004 + gap, 180, 1300, .002, .030, .22)
    save('block_down_%d' % (i + 1), a, .42)
for i in range(4):                         # drawn up: a breath of wood on wood, and it is free
    n = int(.34 * R); a = puff(n, .005, 350, 1900, .045, .050, .55); grain = 1 + .5 * np.sign(band(n, 25, 70)) * band(n, 25, 70) ** 2; a *= grain
    a += knock(n, rng.uniform(.10, .125), [(410, .5, .020), (760, .28, .012), (1250, .1, .007)], .45); save('block_up_%d' % (i + 1), a, .20)
for i in range(5):                         # a finger on wood: every small click in the shop
    n = int(.14 * R); a = knock(n, .003, [(520, .8, .014), (905, .5, .010), (1480, .2, .005)], 1.0, .0018) + puff(n, .003, 400, 2200, .001, .006, .18); save('tap_%d' % (i + 1), a, .24)
for i in range(6):                         # type dropping into its line: small, leaden, muffled
    n = int(.13 * R); a = knock(n, .003, [(880, .6, .009), (1730, .45, .007), (2650, .14, .004)], 1.0, .0012) + knock(n, .003 + rng.uniform(.010, .022), [(840, .5, .008), (1690, .3, .005)], .5) + puff(n, .003, 500, 2600, .001, .008, .2); save('type_%d' % (i + 1), a, .20)
