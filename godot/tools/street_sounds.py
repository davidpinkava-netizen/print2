# Makes the sounds of the street and the weather, and the quiet ones of the bar, the planing-block and the candle.
# python3 tools/street_sounds.py  ->  art/sound/*.wav
import numpy as np
from scipy.signal import butter, sosfilt, sosfiltfilt
from scipy.io import wavfile
import os
OUT = os.path.join(os.path.dirname(__file__), '..', 'art', 'sound')
r = np.random.default_rng(1647)
def band(x, lo, hi, sr, n=2):
    if lo: x = sosfiltfilt(butter(n, lo, 'high', fs=sr, output='sos'), x)
    return sosfiltfilt(butter(n, hi, 'low', fs=sr, output='sos'), x) if hi else x
def save(name, x, sr, peak):
    x = x - x.mean()
    if not name.endswith('loop'): m = np.arange(len(x)); x = x * np.minimum(m / (0.002 * sr), 1) * np.minimum((len(x) - 1 - m) / (0.02 * sr), 1)   # no click at either end
    x = x / np.abs(x).max() * peak
    wavfile.write(os.path.join(OUT, name + '.wav'), sr, (x * 32767).astype(np.int16))
def loop(x, sr, s=1.5):   # the end runs over into the beginning without a seam
    n = int(s * sr); a = np.linspace(0, np.pi / 2, n); y = x[:-n].copy(); y[:n] = x[:n] * np.sin(a) + x[-n:] * np.cos(a); return y
def slow(n, sr, hz): v = band(r.normal(size=n + sr * 4), 0, hz, sr, 1)[sr * 2:-sr * 2]; return v / np.abs(v).max()
def ring(sr, sec, parts):   # (hz, loudness, seconds to die)
    t = np.arange(int(sr * sec)) / sr; return sum(a * np.sin(2 * np.pi * f * t + r.uniform(0, 6)) * np.exp(-t / d) for f, a, d in parts)

# the street behind the window: a far murmur that swells and sinks, and now and then a step or a bump
sr = 11025; n = sr * 18
bed = band(r.normal(size=n), 90, 420, sr) * (1 + 0.5 * slow(n, sr, 0.25)) + 0.35 * band(r.normal(size=n), 420, 1100, sr) * (1 + 0.8 * slow(n, sr, 0.5)); bed /= np.abs(bed).max()
for k in range(26):
    at = r.integers(sr, n - sr); h = ring(sr, 0.16, [(r.uniform(120, 260), 1, 0.03), (r.uniform(400, 700), 0.3, 0.012)]); bed[at:at + len(h)] += h * r.uniform(0.05, 0.22)
save('street_loop', loop(band(bed, 60, 1300, sr), sr), sr, 0.5)

# a cart goes by: iron tyres on cobbles, a loose board, one horse
for take, (sec, pace) in enumerate([(8.5, 0.56), (10.0, 0.66)], 1):
    n = int(sr * sec); x = np.zeros(n); t = 0.0
    while t < sec - 0.4:
        h = ring(sr, 0.12, [(r.uniform(85, 150), 1, 0.035), (r.uniform(230, 420), 0.45, 0.018)]); i = int(t * sr); x[i:i + len(h)] += h * r.uniform(0.2, 1.0); t += r.exponential(0.055) + 0.02
    x += 0.8 * band(r.normal(size=n), 50, 260, sr) * 2; t = 0.2
    while t < sec - 0.6:
        for d in (0, 0.13):
            h = ring(sr, 0.1, [(r.uniform(300, 370), 1, 0.022), (r.uniform(620, 720), 0.4, 0.010)]); i = int((t + d + r.normal() * 0.01) * sr); x[i:i + len(h)] += h * 1.3
        t += pace
    e = np.sin(np.linspace(0, np.pi, n)) ** 2.2; save('cart_%d' % take, band(x, 45, 950, sr) * e, sr, 0.6)

# rain on the leads and the panes
sr = 22050; n = sr * 14
rain = 0.5 * band(r.normal(size=n), 500, 4200, sr) * (1 + 0.25 * slow(n, sr, 0.4)); rain /= np.abs(rain).max(); rain *= 0.5
for k in range(420):
    at = r.integers(0, n - sr // 4); h = ring(sr, 0.05, [(r.uniform(700, 2300), 1, r.uniform(0.003, 0.009))]); rain[at:at + len(h)] += h * r.uniform(0.02, 0.28) ** 1.3
save('rain_loop', loop(band(rain, 200, 2300, sr), sr), sr, 0.5)

# a church bell some streets away: hum, prime, tierce, quint, nominal; the strike itself is dulled by the walls
f = 233.0
bell = ring(sr, 6.5, [(f * 0.5, 0.55, 3.2), (f, 0.8, 2.1), (f * 1.19, 0.6, 1.6), (f * 1.51, 0.25, 0.9), (f * 2.0, 0.5, 0.8), (f * 2.67, 0.14, 0.4), (f * 3.02, 0.10, 0.3), (f * 1.004, 0.4, 2.0)])
e = np.minimum(np.arange(len(bell)) / (0.012 * sr), 1) * np.minimum((len(bell) - np.arange(len(bell))) / (0.8 * sr), 1)
b = bell * e; far = np.zeros(len(b))
for d, g in [(0, 1), (0.09, 0.35), (0.17, 0.25), (0.31, 0.14)]: k = int(d * sr); far[k:] += b[:len(b) - k] * g
save('church_bell', band(far, 70, 1100, sr), sr, 0.6)

def knock(sec, parts, noise, lo, hi, decay):
    x = ring(sr, sec, parts); m = len(x); q = band(r.normal(size=m), lo, hi, sr); q /= np.abs(q).max()
    return (x + noise * q * np.exp(-np.arange(m) / sr / decay)) * np.minimum(np.arange(m) / (0.0016 * sr), 1) * np.minimum((m - np.arange(m)) / (0.02 * sr), 1)
for k in range(1, 5):
    v = r.uniform(0.95, 1.06)
    # the mallet on the planing-block, over a page of type: broad, dull, with a little lead in it
    save('plane_%d' % k, band(knock(0.22, [(168 * v, 1, 0.030), (410 * v, 0.5, 0.016), (980 * v, 0.14, 0.008)], 0.5, 300, 2600, 0.012), 70, 3200, sr), sr, 0.6)
for k in range(1, 4):
    v = r.uniform(0.94, 1.06)
    # the bar laid back on its catch: iron on oak, set down, not let go
    save('bar_rest_%d' % k, band(knock(0.30, [(128 * v, 1, 0.045), (305 * v, 0.4, 0.03), (742 * v, 0.10, 0.05)], 0.22, 200, 1500, 0.03), 60, 1900, sr), sr, 0.5)
for k in range(1, 4):   # a timber settling at night: two or three small dry cracks, far apart
    x = np.zeros(int(sr * 1.1)); at = 0.02
    for q in range(r.integers(2, 4)):
        h = knock(0.09, [(r.uniform(240, 420), 1, 0.012), (r.uniform(700, 1100), 0.4, 0.006)], 0.6, 300, 2200, 0.006); i = int(at * sr); x[i:i + len(h)] += h * r.uniform(0.35, 1); at += r.uniform(0.08, 0.38)
    save('timber_%d' % k, band(x, 120, 2200, sr), sr, 0.5)
# a breath, and the candle is out
n = int(sr * 0.55); t = np.arange(n) / sr
save('puff', band(r.normal(size=n), 180, 1500, sr) * np.minimum(t / 0.05, 1) * np.exp(-np.maximum(t - 0.10, 0) / 0.09), sr, 0.45)
