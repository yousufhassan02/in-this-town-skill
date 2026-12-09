# usage: fromrec.py <screen recording.mov>
# The scene was played live at 1/4 speed with the camera rolled 90 degrees and a black card before t=0 and after the end.
# This finds the Studio viewport (the black area), the exact first and last scene frames, rotates upright,
# speeds it back to real time, crops 9:16 at 1080x1920 -> smooth.mp4, then render.finish() adds captions + audio.
import re, subprocess, sys
import numpy as np
import render

FF = render.FFMPEG
src = sys.argv[1]
T0, T1 = (float(sys.argv[2]), float(sys.argv[3])) if len(sys.argv) > 3 else (0.0, render.DUR)
OUT = sys.argv[4] if len(sys.argv) > 4 else "smooth.mp4"
SPEED = float(sys.argv[5]) if len(sys.argv) > 5 else 0.25   # the speed record.py played the scene at
info = subprocess.run([FF, "-i", src], capture_output=True, text=True).stderr
W0, H0 = map(int, re.search(r"Video:.*?(\d{3,5})x(\d{3,5})", info).groups())
dur = sum(float(x) * m for x, m in zip(re.search(r"Duration: (\d+):(\d+):([\d.]+)", info).groups(), (3600, 60, 1)))
print("recording", W0, "x", H0, "%.1f s" % dur)


def grab(t0, t1, fps, w):
    h = round(H0 * w / W0)
    raw = subprocess.run([FF, "-loglevel", "error", "-ss", "%.3f" % t0, "-t", "%.3f" % (t1 - t0), "-i", src, "-vf", "fps=%g,scale=%d:%d" % (fps, w, h),
                          "-f", "rawvideo", "-pix_fmt", "gray", "-"], capture_output=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, h, w), h


# 1) coarse scan at 2 fps, 1/8 size
coarse, ch = grab(0, dur, 2, W0 // 8)
# the viewport: the biggest area that is black (< 8) in the darkest frames of the lead-in
dark = [i for i, f in enumerate(coarse) if (f < 8).mean() > 0.25]
assert dark, "no black lead-in found"
from scipy import ndimage
lab, n = ndimage.label(ndimage.binary_closing(coarse[dark[0]] < 8, np.ones((5, 5))))  # closing: thin UI lines can split the black viewport
biggest = 1 + int(np.argmax(ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))))
ys, xs = np.where(lab == biggest)  # the viewport, not the black menu bar or notch
box = [xs.min(), ys.min(), xs.max() + 1, ys.max() + 1]
print("viewport (1/8 scale)", box, "first black sample at %.1f s" % (dark[0] / 2))
x0, y0, x1, y1 = box
vp = lambda f: f[y0 + 1:y1 - 1, x0 + 1:x1 - 1]
isblack = np.array([np.median(vp(f)) < 8 for f in coarse])
# scene = the long run of non-black samples after the first black one
first = dark[0]
start_c = next(i for i in range(first, len(isblack)) if not isblack[i])
end_c = next((i for i in range(start_c, len(isblack)) if all(isblack[i:i + 4]) and i + 4 <= len(isblack)), len(isblack))  # 2 s of black = end card, not a dark shot
print("coarse scene %.1f .. %.1f s" % (start_c / 2, end_c / 2))


def edge(tc, rising):
    fps = 60
    fr, h = grab(max(0, tc - 1.0), tc + 0.6, fps, W0 // 8)
    b = [np.median(vp(f)) < 8 for f in fr]
    for i in range(1, len(b)):
        if (b[i - 1] and not b[i]) if rising else (not b[i - 1] and b[i]):
            return max(0, tc - 1.0) + i / fps
    raise RuntimeError("edge not found near %.1f" % tc)


t_start = edge(start_c / 2, True)
t_end = edge(end_c / 2, False)
factor = (t_end - t_start) / (T1 - T0)
print("scene %.3f .. %.3f s real, speed factor %.3f" % (t_start, t_end, factor))
assert abs(factor - 1 / SPEED) < 1.2, ("speed factor %.2f, expected about %.2f: the start or end of the scene "
                                       "was not found in the recording. Record a short test take first "
                                       "(python record.py 0.25 0 4)." % (factor, 1 / SPEED))

# 2) full-size crop box (even numbers), rotate upright, back to real time, 9:16 crop, 1080x1920
sx = W0 / (W0 // 8)
X0, Y0, X1, Y1 = [int(round(v * sx)) for v in box]
X0, Y0 = X0 + 4, Y0 + 4
X1, Y1 = X1 - 4, Y1 - 4
cw, chh = (X1 - X0) // 2 * 2, (Y1 - Y0) // 2 * 2
# after a 90 degree turn the video is chh wide and cw tall; keep the middle 9:16
outw, outh = chh, cw
if outw / outh > 9 / 16:
    cropw, croph = round(outh * 9 / 16) // 2 * 2, outh
else:
    cropw, croph = outw, round(outw * 16 / 9) // 2 * 2
sharpen = ",unsharp=5:5:0.4" if cropw < render.W else ""  # only sharpen when upscaling
print("source %dx%d -> %dx%d%s" % (cropw, croph, render.W, render.H, " (UPSCALED: make Studio full screen)" if cropw < render.W else " (native or better)"))
vf = ("crop=%d:%d:%d:%d,transpose=2,crop=%d:%d,setpts=(PTS-STARTPTS)/%.6f,fps=30,scale=%d:%d:flags=lanczos%s"
      % (cw, chh, X0, Y0, cropw, croph, factor, render.W, render.H, sharpen))
print(vf)
subprocess.run([FF, "-y", "-loglevel", "error", "-ss", "%.4f" % t_start, "-t", "%.4f" % (t_end - t_start), "-i", src, "-vf", vf, "-an",
                "-c:v", "h264_videotoolbox", "-b:v", "40M", "-pix_fmt", "yuv420p", OUT], check=True)
print("wrote", OUT)
