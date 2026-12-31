#!/usr/bin/env python3
"""The white lines inside the Devil of the Drutenzeitung, taken out of the scan: art/dream/devil_scan.png -> art/dream/devil_lines.png"""
import os, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
d = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "dream"); a = np.asarray(Image.open(d + "/devil_scan.png").convert("L")).astype(float)
m = Image.new("L", (654, 880), 0)   # his body in the cut, without the head, the man, and what is seen between his arms and his knee
ImageDraw.Draw(m).polygon([(300, 245), (345, 212), (430, 200), (500, 240), (512, 345), (520, 370), (548, 440), (545, 500), (532, 545), (500, 565), (490, 640), (440, 640), (405, 640), (383, 570), (392, 510), (425, 480), (416, 405), (352, 405), (335, 428), (290, 428), (240, 425), (250, 385), (262, 350)], fill=255)
b = nd.gaussian_filter(a, 1.2); w = (b > 118) & (np.asarray(m) > 0); lab, n = nd.label(w); size = nd.sum(w, lab, range(1, n + 1)); keep = np.isin(lab, 1 + np.flatnonzero(size > 45))
f = np.clip((nd.gaussian_filter(a, 1.2) - 60) / 120, 0, 1) * nd.gaussian_filter(nd.binary_dilation(keep, iterations=3).astype(float), 1.0)
g = nd.gaussian_filter((np.asarray(m) > 0).astype(float), 6)   # green: where the cut can be trusted; elsewhere he has strokes of our own
Image.fromarray((np.dstack((np.clip(f, 0, 1), g, g * 0)) * 255).astype(np.uint8)).save(d + "/devil_lines.png"); print(n, "white places,", int((size > 45).sum()), "lines kept")
