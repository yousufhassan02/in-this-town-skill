# Studio's lighting lags ~1 s (video time) after a cut between outdoor and indoor sets during live playback:
# the first frames are dim and blue, then jump to the right look. Find those jumps and colour-match the dim
# frames to the first correct one (per-channel histogram match).  usage: lightfix.py smooth.mp4  (prints ranges)
import os, subprocess, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import env
FF, W, H = env.ffmpeg(), 108, 192


def frames(path):
    p = subprocess.Popen([FF, "-loglevel", "error", "-i", path, "-vf", "scale=%d:%d" % (W, H), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    while True:
        b = p.stdout.read(W * H * 3)
        if len(b) < W * H * 3:
            return
        yield np.frombuffer(b, np.uint8).reshape(H, W, 3)


def corr(a, b):
    a, b = a.mean(2).ravel(), b.mean(2).ravel()
    return float(np.corrcoef(a, b)[0, 1])


def lut(dim, good):
    out = []
    for c in range(3):
        d = np.cumsum(np.bincount(dim[..., c].ravel(), minlength=256)) / dim[..., c].size
        g = np.cumsum(np.bincount(good[..., c].ravel(), minlength=256)) / good[..., c].size
        out.append(np.maximum.accumulate(np.interp(d, g, np.arange(256))))
    return np.stack(out).round().astype(np.uint8)  # 3 x 256


def detect(path, skip=()):
    """-> [(first, end_exclusive, lut)] frame ranges; skip = times (s) of intentional flashes."""
    prev, cut, pcut, hist, found = None, 0, -99, [], []
    for k, f in enumerate(frames(path)):
        if prev is not None:
            c = corr(prev, f)
            ratio = (f.mean() + 1) / (prev.mean() + 1)
            if c < 0.5:
                pcut, cut = cut, k
            elif ratio > 1.25 and c > 0.6 and 0 < k - cut <= 55 and not any(abs(k / 30 - s) < 0.6 for s in skip):
                found.append([pcut if cut - pcut <= 12 else cut, k, prev, f])
        prev = f
    return [(a, b, lut(d, g)) for a, b, d, g in found]


def apply(rgb, k, ranges):
    for a, b, t in ranges:
        if a <= k < b:
            return np.stack([t[c][rgb[..., c]] for c in range(3)], axis=-1)
    return rgb


if __name__ == "__main__":
    for a, b, t in detect(sys.argv[1]):
        print("dim frames %d..%d  (%.2f..%.2f s)" % (a, b, a / 30, b / 30))
