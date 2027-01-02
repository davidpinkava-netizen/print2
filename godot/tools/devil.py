#!/usr/bin/env python3
"""Sculpts the Devil out of the witchfinder's woodcut and writes models/devil.bin (read by scripts/devil.gd).
One skin over a skeleton. All in cm, about 230 high, facing +z, y up. Usage: devil.py [voxel size in cm]
Vertex: place, normal, uv (cm along the hair, cm across it), what it is (0 pelt, 1 bare skin and shank, 2 horn and claw, 3 eye, 4 a lock of hair, 5 the hide of the face, 6 a white line of the cut),
own number, how deep in a hollow, and four bones."""
import sys, struct, os
import numpy as np
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter, map_coordinates
H = float(sys.argv[1]) if len(sys.argv) > 1 else 1.3
rng = np.random.default_rng(1647)

# Measured from the scan assets/sources/wf-drutenzeitung.jpg: 1 cm is 1.775 dots of it. The pale bar and the black shoe behind him there are the
# leg of the man he has hold of, not a tail; his own hands, with long dark nails, are on the man's head.
# ---- bones: name, parent, joint ----
B = [("pelvis", None, (0, 95, -16)), ("waist", "pelvis", (0, 113, -14)), ("chest", "waist", (0, 136, -8)), ("hump", "chest", (0, 158, -10)), ("neck", "chest", (0, 166, 12)),
     ("head", "neck", (0, 184, 27)), ("snout", "head", (0, 190, 46)), ("jaw", "head", (0, 181, 42)), ("crest", "head", (0, 204, 35)), ("horns", "head", (0, 203, 38)), ("eyeL", "head", (8.9, 195.2, 45.6)), ("eyeR", "head", (-8.9, 195.2, 45.6)), ("plume1", "pelvis", (0, 122, -30)), ("plume2", "plume1", (0, 96, -42))]
for s, x in (("L", 1), ("R", -1)):
    B += [("ear" + s, "head", (x * 11, 203, 29)), ("arm" + s, "chest", (x * 23, 155, 6)), ("fore" + s, "arm" + s, (x * 33, 128, 41)), ("hand" + s, "fore" + s, (x * 30, 112, 84)),
          ("thigh" + s, "pelvis", (x * 12, 94, -16)), ("shin" + s, "thigh" + s, (x * 17, 66, 4)), ("shank" + s, "shin" + s, (x * 17, 44, -18)), ("foot" + s, "shank" + s, (x * 18, 6, -10))]
N = {b[0]: i for i, b in enumerate(B)}; J = np.array([b[2] for b in B], float); PA = [-1 if b[1] is None else N[b[1]] for b in B]
HEAD = ("head", "snout", "jaw", "earL", "earR")

# ---- flesh: bone, from, to, r from, r to, flatness across (x scale), what, how softly it runs into the rest ----
F = []
def f(bone, a, b, ra, rb, what=0, k=7.0, sx=1.0): F.append((bone, np.array(a, float), np.array(b, float), ra, rb, what, k, sx))
f("pelvis", (0, 100, -17), (0, 90, -20), 16, 17, sx=1.15)
f("waist", (0, 113, -14), (0, 128, -10), 14.5, 19, sx=1.15)            # thin in the waist
f("chest", (0, 140, -5), (0, 154, 0), 23, 23, sx=1.2, k=9)
f("hump", (0, 152, -8), (0, 160, -7), 20.5, 20.5, sx=1.2, k=10)
f("neck", (0, 162, 8), (0, 180, 25), 17, 12, k=9)
f("head", (0, 193, 27), (0, 192, 36), 13, 11.5, k=6)                   # skull
f("snout", (0, 192, 43), (0, 185, 56), 8.6, 6.8, k=6)                  # the long blunt muzzle, like a camel's
f("snout", (0, 185, 56), (0, 176, 68), 6.8, 6.4, k=4, sx=1.12)
for x in (1, -1): f("snout", (x * 3.6, 176, 69), (x * 4.0, 171, 70), 5.4, 4.4, k=2.4)   # the divided lip
f("jaw", (0, 181, 39), (0, 169, 52), 7.0, 5.0, k=2.0, sx=1.1); f("jaw", (0, 169, 52), (0, 164.5, 57), 5.0, 3.6, k=1.5, sx=1.1)
for i, y in enumerate((197.6, 194.0, 190.0)): f("snout", (-5.8, y - 1.6, 49 + i * 4.4), (0, y, 50.4 + i * 4.4), 2.7, 2.9, k=1.3); f("snout", (0, y, 50.4 + i * 4.4), (5.8, y - 1.6, 49 + i * 4.4), 2.9, 2.7, k=1.3)   # the skin drawn up in folds across the nose
for s, x in (("L", 1), ("R", -1)):
    f("head", (x * 3.0, 200.0, 47), (x * 9.5, 202.4, 44), 3.4, 3.8, k=2.4); f("head", (x * 9.5, 202.4, 44), (x * 15.5, 196, 36), 3.8, 3.0, k=2.4)      # brow
    f("head", (x * 11, 190, 36), (x * 8, 183, 42), 6.0, 5.0, k=5)              # cheek
    f("ear" + s, (x * 10, 205, 28), (x * 18, 202, 26), 4.6, 5.8, k=3)          # great hanging ears
    f("ear" + s, (x * 18, 202, 26), (x * 21.5, 191, 26), 5.8, 6.0, k=3); f("ear" + s, (x * 21.5, 191, 26), (x * 19, 179, 29), 6.0, 3.0, k=3)
    f("chest", (x * 16, 157, 0), (x * 24, 154, 6), 17, 14, k=8)                # shoulder
    f("arm" + s, (x * 23, 154, 7), (x * 33, 128, 41), 13.5, 10)
    f("fore" + s, (x * 33, 128, 41), (x * 30.5, 113.5, 80), 10, 6.2)
    f("hand" + s, (x * 30, 112, 84), (x * 29.5, 109, 93), 5.2, 5.6, 1, k=3)
    for i, (dx, dy, l) in enumerate(((-5.0, -1.5, 8.5), (-1.7, 1.0, 10.5), (1.9, 1.0, 10.5), (5.2, -1.0, 9))):   # four long fingers with nails like sickles
        p = np.array((x * 29.5 + dx * .8, 109 + dy, 95.5)); q = p + np.array((dx * .35, 1.2, l * .72)); w = q + np.array((dx * .12, -3.2, l * .62)); e1 = w + np.array((0, -4.6, 3.6)); e = e1 + np.array((0, -7.0, -1.4))
        f("hand" + s, p, q, 2.7, 2.2, 1, k=1.6); f("hand" + s, q, w, 2.3, 1.9, 1, k=1.0); f("hand" + s, w, e1, 1.9, 1.35, 2, k=0.5); f("hand" + s, e1, e, 1.35, 0.35, 2, k=0.4)
    p = np.array((x * 25.5, 106, 91.0)); q = p + np.array((-x * 5, -2, 5.5)); w = q + np.array((-x * 1.5, -5, 4.0)); f("hand" + s, p, q, 2.8, 2.1, 1, k=1.6); f("hand" + s, q, w, 1.9, .4, 2, k=.5)   # thumb
    f("thigh" + s, (x * 12, 96, -16), (x * 17, 70, 1), 16.5, 11, k=8)          # shaggy haunch
    f("shin" + s, (x * 17, 67, 2), (x * 17, 52, -11), 10, 5.2, k=5)
    f("shin" + s, (x * 17, 53, -10), (x * 17, 45.5, -17), 4.4, 3.2, 1, k=3)
    # the shank of a wading bird: a knuckle of a joint with its spur, a dry uneven shaft, a sinew standing off behind it, and an ankle that spreads into the toes
    f("shank" + s, (x * 15.6, 44.5, -18), (x * 18.4, 44, -18), 4.1, 4.1, 1, k=1.6); f("shank" + s, (x * 17, 46, -19.5), (x * 17, 42.5, -24.5), 3.0, 1.0, 1, k=1.4)
    W = [((17, 42, -17.4), 3.3), ((17.1, 38, -15.6), 2.35), ((17.4, 31, -13.6), 2.0), ((17.2, 25, -12.4), 2.3), ((17.6, 18, -11.6), 1.95), ((17.9, 12.5, -10.8), 2.4), ((18, 8, -10), 3.3)]
    for (p0, r0), (p1, r1) in zip(W, W[1:]): f("shank" + s, (x * p0[0], p0[1], p0[2]), (x * p1[0], p1[1], p1[2]), r0 * .88, r1 * .88, 1, k=1.0)
    f("shank" + s, (x * 17, 41, -21.5), (x * 17.3, 27, -15.9), 1.5, 1.0, 1, k=.8); f("shank" + s, (x * 17.3, 27, -15.9), (x * 18, 10, -13), 1.0, 1.5, 1, k=.8)
    for a, l in ((-0.40, 22), (0.04, 26), (0.55, 23), (2.95, 14)):               # three toes before, one behind
        d = np.array((np.sin(a) * x, 0, np.cos(a))); p = np.array((x * 18, 6.0, -9.0)); k1 = p + d * l * .52 + np.array((0, 1.2, 0)); k2 = p + d * l + np.array((0, -2.6, 0)); m = k2 + d * 5 + np.array((0, .6, 0)); e = k2 + d * 11 + np.array((0, -2.4, 0))
        f("foot" + s, p, k1, 3.5, 2.0, 1, k=1.8); f("foot" + s, k1, k1, 2.75, 2.75, 1, k=1.0); f("foot" + s, k1, k2, 2.2, 1.6, 1, k=1.0); f("foot" + s, k2, k2, 2.25, 2.25, 1, k=.8); f("foot" + s, k2, m, 2.1, 1.5, 2, k=.6); f("foot" + s, m, e, 1.5, .62, 2, k=.4)
f("plume1", (0, 130, -25), (0, 104, -36), 9, 9.5, k=9, sx=.95); f("plume2", (0, 104, -36), (0, 86, -41), 9.5, 6, k=6, sx=.9)

SM = 0.89; HC = np.array((0, 200, 28.)); UP = np.array((0, 3.0, -1.0))
def hs(p): return HC + (np.array(p, float) - HC) * SM + UP
F = [(q[0], hs(q[1]), hs(q[2]), q[3] * SM, q[4] * SM, q[5], q[6] * SM, q[7]) if q[0] in HEAD else q for q in F]
for i, b in enumerate(B):
    if b[0] in HEAD + ("crest", "horns", "eyeL", "eyeR"): B[i] = (b[0], b[1], tuple(hs(b[2]))); J[i] = hs(b[2])
def seg(p, a, b, ra, rb, sx):
    q = p - a; d = b - a; q = q * np.array((1 / sx, 1, 1), p.dtype); d = d * np.array((1 / sx, 1, 1))
    t = np.clip((q @ d) / max(d @ d, 1e-9), 0, 1); return np.linalg.norm(q - t[..., None] * d, axis=-1) - (ra + (rb - ra) * t), t

lo = np.array((-62., -3., -62.)); hi = np.array((62., 220., 122.)); n = np.ceil((hi - lo) / H).astype(int) + 1
D = np.full(n, 1e3, np.float32); ax = [lo[i] + H * np.arange(n[i]) for i in range(3)]
for (bone, a, b, ra, rb, what, k, sx) in F:
    m = max(ra, rb) * max(sx, 1) + 14; i0 = np.maximum(((np.minimum(a, b) - m - lo) / H).astype(int), 0); i1 = np.minimum(((np.maximum(a, b) + m - lo) / H).astype(int) + 2, n)
    sl = tuple(slice(i0[i], i1[i]) for i in range(3)); P = np.stack(np.meshgrid(*[ax[i][sl[i]] for i in range(3)], indexing="ij"), -1).astype(np.float32)
    d, _ = seg(P, a, b, ra, rb, sx); o = D[sl]; h = np.clip(0.5 + 0.5 * (o - d) / k, 0, 1); D[sl] = o * (1 - h) + d * h - k * h * (1 - h)
def hollow(c, r, k=2.0):   # scooped out: the sockets of the eyes, the nostrils
    global D
    c = np.array(c, float); i0 = np.maximum(((c - r - 6 - lo) / H).astype(int), 0); i1 = np.minimum(((c + r + 6 - lo) / H).astype(int) + 2, n); sl = tuple(slice(i0[i], i1[i]) for i in range(3))
    P = np.stack(np.meshgrid(*[ax[i][sl[i]] for i in range(3)], indexing="ij"), -1); d = -(np.linalg.norm(P - c, axis=-1) - r); o = D[sl]; h = np.clip(0.5 - 0.5 * (o - d) / k, 0, 1); D[sl] = o * (1 - h) + d * h + k * h * (1 - h)
EYE = hs((8.9, 195.2, 45.6))
for x in (1, -1):
    hollow(EYE * (x, 1, 1) + (x * 1.5, -.5, 1.3), 3.6); hollow(hs((x * 6.2, 178.5, 74.4)), 2.0, 1.2)
    for t in np.linspace(0, 1, 6): hollow(hs((x * (19 + 3.2 * np.sin(t * 3.1)), 203 - 17 * t, 32.6)), 3.0 - 1.2 * abs(t - .4), 1.2)      # the shell of the ear
V, T, _, _ = marching_cubes(D, 0.0, spacing=(H,) * 3); V += lo

# ---- which piece each corner belongs to; its place along the hair and round it ----
def place(P):
    best = np.full(len(P), 1e3); pi = np.zeros(len(P), int); ds = np.full((len(P), len(B)), 1e3)
    for i, (bone, a, b, ra, rb, what, k, sx) in enumerate(F):
        d, _ = seg(P, a, b, ra, rb, sx); j = N[bone]; ds[:, j] = np.minimum(ds[:, j], d); m = d < best; best[m] = d[m]; pi[m] = i
    return pi, ds
def grad(P):
    e = 1.0; q = (P - lo) / H; g = np.stack([map_coordinates(D, (q + np.eye(3)[i] * e).T, order=1, mode="nearest") - map_coordinates(D, (q - np.eye(3)[i] * e).T, order=1, mode="nearest") for i in range(3)], -1)
    return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-6)
NO = grad(V); pi, ds = place(V)
what = np.array([q[5] for q in F])[pi]; bone = np.array([N[q[0]] for q in F])[pi]
near = np.zeros((len(B), len(B)), bool)
for i, p in enumerate(PA):
    near[i, i] = True
    if p >= 0: near[i, p] = near[p, i] = True
def weights(ds, bone, soft=5.0):
    w = np.exp(-(ds - ds.min(1, keepdims=True)) / soft) * near[bone]; ix = np.argsort(-w, 1)[:, :4]; w = np.take_along_axis(w, ix, 1); w[w < .02] = 0; return ix, w / w.sum(1, keepdims=True)
# the hair runs down from the head, back over the hump, and along each limb
def flow(P, bone):
    d = np.zeros_like(P); d[:] = (0, -1, -0.35)
    for i, b in enumerate(B):
        ch = [j for j, p in enumerate(PA) if p == i]
        if b[0][:3] in ("arm", "for", "thi", "shi", "sha") and ch: d[bone == i] = J[ch[0]] - J[i]
    for s in "LR": d[bone == N["fore" + s]] = (0, -1.0, 0.75); d[bone == N["arm" + s]] = (0, -.9, .55); d[bone == N["ear" + s]] = (0, -1, 0)
    d[bone == N["head"]] = (0, -.5, -.8); d[bone == N["snout"]] = (0, -.62, .78); d[bone == N["jaw"]] = (0, -.62, .78); d[bone == N["neck"]] = (0, -.6, -.6); d[bone == N["plume1"]] = (0, -.75, -.75); d[bone == N["plume2"]] = (0, -.9, -.6)
    return d / np.linalg.norm(d, axis=1, keepdims=True)
def hollowness(P, no):   # how shut in a place is: light that comes from all round reaches it less
    s = np.zeros(len(P)); G = gaussian_filter((D < 0).astype(np.float32), 5.0 / H); 
    for r in (6.0, 14.0): s += map_coordinates(G, ((P + no * r - lo) / H).T, order=1, mode="nearest")
    return np.clip(s, 0, 1)

# ---- the pelt is modelled: clumps of hair raised from the skin ----
def noise(p):
    i = np.floor(p).astype(int); fr = p - i; fr = fr * fr * (3 - 2 * fr); r = 0
    h = lambda a: np.modf(np.abs(np.sin(a @ np.array((127.1, 311.7, 74.7))[:a.shape[1]]) * 43758.5453))[0]
    for c in np.ndindex(*(2,) * p.shape[1]): r = r + h(i + np.array(c)) * np.prod(np.where(np.array(c), fr, 1 - fr), 1)
    return r
fl = flow(V, bone); fl = fl - NO * (fl * NO).sum(1, keepdims=True); fl /= np.maximum(np.linalg.norm(fl, axis=1, keepdims=True), 1e-6); side = np.cross(NO, fl)
q = V + 5 * (noise(V / 21)[:, None] - .5); al = (q * fl).sum(1); ac = (q * side).sum(1)
legs = np.isin(bone, [N["shankL"], N["shankR"]]) | ((what == 1) & np.isin(bone, [N["shinL"], N["shinR"]])); what[legs] = 0   # the fur goes down to the feet
pelt = what == 0; face = np.isin(bone, [N[q] for q in HEAD])
V = V + NO * ((noise(np.stack((q[:, 0] / 5.5, q[:, 1] / 17, q[:, 2] / 5.5), 1)) - .5) * np.where(face | legs, 1.0, 4.6) * pelt)[:, None]

# ---- to corners: along the limb, round the limb, told apart for each triangle so that no line jumps ----
out = []   # place, normal, uv, what, number, hollow, bones, weights
AO = hollowness(V, NO); ix, w = weights(ds, bone)
def uv_of(P, i):
    bone_, a, b, ra, rb, wh, k, sx = F[i]; d = (b - a) / max(np.linalg.norm(b - a), 1e-6)
    if wh == 0 and bone_[:4] in ("pelv", "wais", "ches", "hump", "neck", "plum"): a = np.array((0, 0, -4.0)); d = np.array((0, -1.0, 0)); ra = rb = 25
    if bone_ in ("head", "snout", "jaw"): a = hs((0, 196, 22.)); d = np.array((0, -.55, .83)); ra = rb = 11
    if bone_[:4] == "fore": d = np.array((0, -.9, .43))
    u = np.array((1.0, 0, 0)); u -= d * (u @ d); u /= np.linalg.norm(u); z = np.cross(d, u); r = P - a
    return r @ d, np.arctan2(r @ z, r @ u), max(ra, rb) * max(sx, 1), bone_
tp = pi[T]; own = np.where(tp[:, 1] == tp[:, 2], tp[:, 1], tp[:, 0]); body = [i for i, q in enumerate(F) if q[0][:4] in ("pelv", "wais", "ches", "hump", "neck", "plum")]; own = np.where(np.isin(own, body), body[0], own); face_ = [i for i, q in enumerate(F) if q[0] in ("head", "snout", "jaw")]; own = np.where(np.isin(own, face_), face_[0], own)
what = np.where((what == 0) & face, 5, what)
verts = []; faces = []; cnt = 0
for i in np.unique(own):
    t = T[own == i]; P = V[t]; y, a, r, bn = uv_of(P.reshape(-1, 3), i); a = a.reshape(-1, 3)
    a = a - np.round((a - a[:, :1]) / (2 * np.pi)) * 2 * np.pi; t = t.reshape(-1); key = np.stack((t, np.round(a.reshape(-1) / (2 * np.pi) * 4000).astype(int)), 1)
    _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); t = t[first]; a = a.reshape(-1)[first]; y = y[first]
    verts.append(np.column_stack((V[t], NO[t], y, a * r, what[t], np.full(len(t), i / len(F)), AO[t], ix[t], w[t], np.zeros((len(t), 3))))); faces.append(inv.reshape(-1, 3) + cnt); cnt += len(t)

def shape(P, no, uv, wh, num, ao, ix, w, tr, root=None):
    global cnt
    k = len(P); verts.append(np.column_stack((P, no, uv, np.full(k, wh), np.full(k, num), np.broadcast_to(ao, k), np.broadcast_to(ix, (k, 4)), np.broadcast_to(w, (k, 4)), P - root if root is not None else np.zeros((k, 3))))); faces.append(np.array(tr) + cnt); cnt += k
def blade(pts, up, wide, thick, wh, num, ao, ix, w, ring=6, grows=False, aos=None):   # a lock or a horn: a flattened, pointed thing along a line
    pts = np.array(pts); m = len(pts); d = np.gradient(pts, axis=0); d /= np.linalg.norm(d, axis=1, keepdims=True); sd = np.cross(d, up); sd /= np.maximum(np.linalg.norm(sd, axis=1, keepdims=True), 1e-6); u2 = np.cross(sd, d)
    far = np.concatenate(([0], np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1)))); P = []; Q = []; U = []; A = []
    for i in range(m):
        for j in range(ring + 1):
            t = 2 * np.pi * j / ring; c, s = np.cos(t), np.sin(t); P.append(pts[i] + sd[i] * c * wide[i] + u2[i] * s * thick[i]); q = sd[i] * c * max(thick[i], .05) + u2[i] * s * max(wide[i], .05) * 1.0; Q.append(q / np.linalg.norm(q)); U.append((far[i] / far[-1], j / ring) if wh in (4, 6) else (far[i], t / (2 * np.pi) * 2.6 * wide[max(1, m // 3)])); A.append(ao * (1 - .8 * i / (m - 1)))
    tr = [];
    for i in range(m - 1):
        for j in range(ring): a = i * (ring + 1) + j; b = a + ring + 1; tr += [(a, a + 1, b), (a + 1, b + 1, b)]
    shape(np.array(P), np.array(Q), np.array(U), wh, num, np.array(A) if aos is None else aos, ix, w, tr, pts[0] if grows else None)

def crom(p, k=5):
    p = np.array(p, float); o = []
    for i in range(len(p) - 1):
        a, b, c, d = p[max(i - 1, 0)], p[i], p[i + 1], p[min(i + 2, len(p) - 1)]
        for t in np.arange(k) / k: o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(o + [p[-1]])
# ---- locks: long, lying close, each following the current of the hair as it is cut: over the hip and forward round the haunch, down the
# arms to a jagged hem, down the back, and out behind in a ragged tail ----
def sd_(p): return float(map_coordinates(D, ((np.asarray(p) - lo) / H).reshape(3, 1), order=1, mode="nearest")[0])
def current(nm, p, n0):
    x, y, z = p
    if nm in ("pelvis", "thigh", "shin", "waist"):
        if nm != "waist" and z > -34: t = np.clip((y - 66) / 34, 0, 1); d = np.array((0, -1 + .35 * t, -.22 + 1.15 * t))
        else: d = np.array((0, -1, .15 if nm == "waist" else -.35))
    elif nm in ("chest", "hump"): t = np.clip((z + 14) / 26, 0, 1); d = np.array((0, -1, -.30 + .85 * t))
    elif nm == "neck": d = np.array((0, -.85, .35))
    elif nm in ("arm", "fore"): d = np.array((0, -.80, .62 if nm == "arm" else .78))
    elif nm == "ear": d = np.array((np.sign(x) * .1, -1, -.15))
    elif nm == "shank": d = np.array((0, -1, -.10 if z < -14 else .12))
    elif nm == "head": d = np.array((0, -.65, -.75))
    else: d = np.array((0, -.35 - .5 * (y < 104), -1.0))
    return d / np.linalg.norm(d)
LONG = {"pelvis": 30, "waist": 24, "chest": 30, "hump": 30, "neck": 24, "head": 10, "arm": 25, "fore": 19, "thigh": 32, "shin": 20, "shank": 15, "plume1": 11, "plume2": 14, "ear": 10}
APART = {"shank": 4.2, "neck": 6.6, "head": 4.4, "ear": 4.6, "plume1": 5.6, "plume2": 5.6, "fore": 5.4, "arm": 6.2}
from scipy.spatial import cKDTree
skin_tree = cKDTree(V); idx = np.flatnonzero(pelt); idx = idx[rng.permutation(len(idx))]; grid = {}; nl = 0
def free(p, r):
    c = tuple((p // r).astype(int))
    for q in np.ndindex(3, 3, 3):
        for o in grid.get((r, c[0] + q[0] - 1, c[1] + q[1] - 1, c[2] + q[2] - 1), ()):
            if ((o - p) ** 2).sum() < r * r: return False
    grid.setdefault((r,) + c, []).append(p); return True
def ring_weights(P):
    k = skin_tree.query(P)[1]; full = np.zeros((len(P), len(B)))
    for a in range(4): np.add.at(full, (np.arange(len(P)), ix[k][:, a]), w[k][:, a])
    pad = np.vstack((full[:1].repeat(3, 0), full, full[-1:].repeat(3, 0))); full = sum(pad[3 + o:3 + o + len(P)] * g for o, g in ((-3, .08), (-2, .14), (-1, .18), (0, .20), (1, .18), (2, .14), (3, .08)))   # a lock over a joint bends, it does not break
    top = np.argsort(-full, 1)[:, :4]; q = np.take_along_axis(full, top, 1); return top, q / q.sum(1, keepdims=True), AO[k]
def lock(P, up, wide, num, body=.34):
    P = np.array(P); t = np.linspace(0, 1, len(P)); pr = np.interp(t, (0, .10, .28, .60, .82, 1), (.03, .55, 1.0, .88, .52, .02)) * wide
    i_, w_, a_ = ring_weights(P); m = 9; blade(P, up, pr, pr * body, 4, num, 0.0, np.repeat(i_, m, 0), np.repeat(w_, m, 0), m - 1, True, np.repeat(a_ * (1 - .7 * t), m))
for i in idx:
    nm = B[bone[i]][0]; nm = nm[:-1] if nm[-1] in "LR" else nm
    if nm not in LONG or (nm == "head" and V[i][2] > 34) or (nm == "ear" and NO[i][2] > .35): continue
    if not free(V[i], APART.get(nm, 8.0)): continue
    L = LONG[nm] * rng.uniform(.75, 1.2); n0 = NO[i].copy(); hem = nm in ("arm", "fore") and n0[1] < -.45      # under the arms it hangs free, in points
    if hem: L = rng.uniform(11, 17)
    tail = nm[:5] == "plume"; steps = 11; q = V[i] - n0 * 1.6; P = [q.copy()]; sway = rng.uniform(-.5, .5); ph = rng.uniform(0, 6.28); d0 = None; ups = [n0]
    for k in range(1, steps + 1):
        t = k / steps; d = current(nm, q, n0); d = d + np.cross(n0, d) * sway * np.sin(t * 4.2 + ph) * .55; 
        if tail and t > .15: d = d * .6 + n0 * .5
        if hem: d = np.array((0, -1, .12 + .5 * (1 - t)))
        d = d - n0 * (d @ n0) * (0 if tail or hem else min(1, 1.35 - t * .9)); d /= np.linalg.norm(d)
        if d0 is not None: d = d0 * .45 + d * .55; d /= np.linalg.norm(d)
        q = q + d * L / steps; d0 = d; want = .9 + 2.6 * t * t; s_ = sd_(q); g = grad(q[None])[0]
        if s_ < want: q = q + g * (want - s_)                                   # never into the skin
        elif s_ < want + 2.5 and not (tail or hem) and t < .75: q = q - g * (s_ - want) * .7      # and close along it, until it hangs over an edge
        if np.linalg.norm(g) > .5 and s_ < 6: n0 = n0 * .4 + g * .6; n0 /= np.linalg.norm(n0)
        P.append(q.copy()); ups.append(n0.copy())
    lock(P, np.array(ups), rng.uniform(2.9, 4.4) * {"head": .45, "ear": .5, "plume1": .62, "plume2": .72, "fore": .72, "arm": .85, "neck": .8}.get(nm, 1.0) * (.52 if nm == "shank" else 1.0), rng.random()); nl += 1
for p in ([(0, 92, -44), (1, 84, -50), (2, 78, -56), (3, 77, -65)], [(0, 88, -42), (-2, 78, -47), (-3, 70, -52), (-4, 63, -59)], [(2, 100, -44), (4, 95, -50), (5, 92, -56), (6, 93, -61)]):   # the long tufts the tail ends in
    lock(crom(p, 3), np.array((1., .3, 0)), 3.6, rng.random(), .5)
# ---- the forelock like flames; eyes ----
def one(b): return np.array((N[b], 0, 0, 0)), np.array((1., 0, 0, 0))
def flame(p, r, flat=.62):
    q = crom([hs(v) for v in p], 4); t = np.linspace(0, 1, len(q)); rr = .92 * r * np.minimum(1, .55 + 1.6 * t) * (1 - t) ** .8 + .10; i_, w_ = one("crest"); blade(q, np.array((1., 0, .02)), rr * flat, rr, 4, rng.random(), 0.1, i_, w_, 8)
flame([(0, 201, 36), (0, 209, 31), (0, 216, 23), (0, 222, 22), (0, 227, 25)], 5.6); flame([(-2, 202, 31), (-3, 207, 25), (-3, 210, 19), (-4, 215, 13)], 4.8)
for x in (1, -1): flame([(x * 4, 202, 33), (x * 6, 209, 28), (x * 6, 214, 22), (x * 8, 219, 21)], 4.2); flame([(x * 8, 203, 29), (x * 10, 207, 23), (x * 11, 209, 17), (x * 14, 213, 13)], 3.8)
for x in (1, -1):   # the horns: small, ringed at the root, bent back and then forward to a point
    q = crom([hs(v) for v in ((x * 5.2, 200, 42.5), (x * 6.8, 206.5, 41), (x * 9.4, 212.5, 37), (x * 11.6, 218.5, 35.5), (x * 11.8, 224, 38), (x * 10.8, 227, 41))], 7); t = np.linspace(0, 1, len(q))
    rr = 3.5 * (1 - t) ** .72 * (1 + .085 * np.sin(np.minimum(t / .72, 1) * 2 * np.pi * 7) * (t < .72)) + .12; i_, w_ = one("horns"); blade(q, np.array((1., 0, .02)), rr, rr * 1.12, 2, x * .5 + .5, .1, i_, w_, 14)
# ---- the white lines of the cut that make his face ----
def white(p, wide, raw=False, off=.12):
    q = crom([np.array(v, float) if raw else hs(v) for v in p], 5)
    for _ in range(4): q = q - grad(q) * (map_coordinates(D, ((q - lo) / H).T, order=1, mode="nearest") - off)[:, None]
    t = np.linspace(0, 1, len(q)); pr = wide * SM * np.maximum(np.sin(np.pi * np.clip(t * .94 + .03, 0, 1)) ** .6, .05); k = skin_tree.query(q)[1]; m = 7; blade(q, NO[k], pr, np.minimum(pr * .3, .30), 6, rng.random(), 0.0, np.repeat(ix[k], m, 0), np.repeat(w[k], m, 0), m - 1)
for x in (1, -1):
    white([(x * 3.5, 200, 53), (x * 7.5, 204.5, 49), (x * 13, 203, 43), (x * 16, 197, 37)], 1.05)                       # the brow
    white([(x * 17, 201, 34), (x * 19.5, 194, 34), (x * 20.5, 187, 34), (x * 19, 180, 33)], 1.0)                       # the rim of the ear
    white([(x * 8, 184, 62), (x * 8.5, 180, 67), (x * 8, 176, 71)], 2.3); white([(x * 8, 184, 44), (x * 7.6, 176, 49), (x * 6.4, 169, 54)], 1.1); white([(x * 12, 190, 41), (x * 12, 186, 42), (x * 11, 183, 42)], 1.2)
white([(-3.2, 192.4, 60), (0, 193.2, 60.5), (3.2, 192.4, 60)], .8); white([(-5.2, 188.6, 61), (-3, 187.9, 63), (0, 187.6, 64), (3, 187.9, 63), (5.2, 188.6, 61)], .65)      # the folds over the nose: a dab, a line like a smile,
for x in (1, -1): white([(x * 2.4, 197.2, 55.5), (x * 5.6, 196.0, 53)], .75)      # and two small ones above
for x in (1, -1):
    i_, w_ = one("head")
    c = (EYE + (-.7, -.2, -.8)) * (x, 1, 1); a = np.linspace(0, np.pi, 9); b = np.linspace(0, 2 * np.pi, 13); G = np.array([(np.sin(s) * np.cos(t), np.cos(s), np.sin(s) * np.sin(t)) for s in a for t in b]); tr = []
    for i in range(8):
        for j in range(12): k = i * 13 + j; tr += [(k, k + 13, k + 1), (k + 1, k + 13, k + 14)]
    look = np.array((x * .45, -.05, 1.0)); look /= np.linalg.norm(look); shape(c + G * 2.0, G, np.column_stack((G @ look, G[:, 1])), 3, x * .5 + .5, 0.0, *one("eyeL" if x > 0 else "eyeR"), tr)

for x in (1, -1):   # the long white line down the shank as in the cut, on both sides of it, and one along each toe
    for o in (1, -1): white([(x * 17.2 + o * 3, 41, -16.8), (x * 17.4 + o * 3, 31, -13.4), (x * 17.4 + o * 3, 22, -12), (x * 17.9 + o * 3, 10, -10)], .95, True, 2.6)
    for a, l in ((-0.40, 22), (0.04, 26), (0.55, 23)): white([(x * 18 + np.sin(a) * x * l * t, 9.5 - 3 * t, -9 + np.cos(a) * l * t) for t in (.25, .5, .75, 1.0)], .7, True)
E_ = np.linalg.norm(V[T] - V[np.roll(T, 1, 1)], axis=2).max(); print("longest edge of the skin", round(float(E_), 1))
A = np.concatenate(verts).astype(np.float32); T = np.concatenate(faces)
# every triangle turned so that its outside is where its corners' normals point
P = A[:, :3]; nn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); bad = (nn * A[T[:, 0], 3:6]).sum(1) > 0; T[bad] = T[bad][:, [0, 2, 1]]
# ---- the cut's own lines: he is put into the pose of the cut, and every corner is told where on the scan it then lies ----
here = os.path.dirname(os.path.abspath(__file__)); import json
def cut_places():
    M = json.load(open(os.path.join(here, "devil_cut.json"))); M = np.array([np.array(M[b[0]]).reshape(3, 4) for b in B]); bi = A[:, 11:15].astype(int); bw = A[:, 15:19]
    R = (M[bi] * bw[:, :, None, None]).sum(1); p = np.einsum("nij,nj->ni", R[:, :, :3], A[:, :3]) + R[:, :, 3]
    n = NO[skin_tree.query(A[:, :3])[1]]; n = np.einsum("nij,nj->ni", R[:, :, :3], n); names = np.array([b[0].rstrip("LR") in ("pelvis", "waist", "chest", "hump", "neck", "arm", "fore", "thigh", "shin") for b in B])
    sure = np.clip((np.abs(n[:, 0]) - .15) / .35, 0, 1) * (names[bi] * bw).sum(1)
    return np.column_stack(((425 - 3.55 * p[:, 2]) / 654, (845 - 3.55 * p[:, 1]) / 880, sure))
CUT = cut_places()
o = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "models"); os.makedirs(o, exist_ok=True)
import json
hd = json.dumps({"bones": [[b[0], PA[i], [float(v) for v in b[2]]] for i, b in enumerate(B)], "verts": len(A), "tris": len(T)}).encode(); hd += b" " * (-len(hd) % 4)
q = np.zeros(len(A), np.dtype([("p", "<f4", 3), ("n", "<f4", 3), ("uv", "<f4", 2), ("c", "<f4", 4), ("b", "<i4", 4), ("w", "<f4", 4), ("t", "<f4", 4), ("l", "<f4", 2)]))
q["p"] = A[:, :3]; q["n"] = A[:, 3:6]; q["uv"] = A[:, 6:8]; q["c"][:, :3] = A[:, 8:11] / (8, 1, 1); q["c"][:, 3] = 1; q["b"] = A[:, 11:15].astype(int); q["w"] = A[:, 15:19]; ln = np.linalg.norm(A[:, 19:22], axis=1); q["l"][:, 0] = ln; q["t"][:, :3] = np.where(ln[:, None] > .01, A[:, 19:22] / np.maximum(ln, .01)[:, None], (0, 1, 0)); q["t"][:, 3] = 1
import gzip
q["p"] = np.round(q["p"] * 64) / 64; q["n"] = np.round(q["n"] * 64) / 64; q["uv"] = np.round(q["uv"] * 16) / 16; q["c"] = np.round(q["c"] * 256) / 256; q["w"] = np.round(q["w"] * 64) / 64; q["t"] = np.round(q["t"] * 64) / 64; q["l"] = np.round(q["l"] * 16) / 16   # rounded, so that it packs small
raw = hd + b"".join(q[k].tobytes() for k in ("p", "n", "uv", "c", "b", "w", "t", "l")) + T.astype("<i4").tobytes() + (np.round(CUT * 2048) / 2048).astype("<f4").tobytes()
with open(os.path.join(o, "devil.bin"), "wb") as fh: fh.write(struct.pack("<4sII", b"DEVL", len(hd), len(raw)) + gzip.compress(raw, 9, mtime=0))
print(len(A), "corners", len(T), "triangles", nl, "locks", "from", P.min(0), "to", P.max(0))
