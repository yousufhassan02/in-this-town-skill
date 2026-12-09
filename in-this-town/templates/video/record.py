"""Record the whole video by playing it live in Studio and screen-recording it (macOS only, fast).

    python record.py                 the whole video        (about 8 min for 2 minutes of video, then ~15 min to convert)
    python record.py 0.25 0 4        a 4-second test take first: always do this

It loads the library and the scene, brings Studio to the front, starts an ffmpeg screen recording, plays the
scene at a quarter speed with the camera rolled 90 degrees (so the wide viewport fills a tall video), stops the
recording, then calls fromrec.py, which finds the viewport, rotates it upright and speeds it back to real time.

While it records, Studio must stay in front and untouched. Do not move the mouse, switch apps or let the screen
sleep. On Windows and Linux use `python render.py frames` instead: slower, but it needs nothing from the screen.
"""
import ctypes
import ctypes.util
import os
import shutil
import subprocess
import sys
import time

import render

HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(HERE)

if sys.platform != "darwin":
    sys.exit("record.py captures the screen with macOS tools. On this computer use:\n"
             "    python render.py frames\n"
             "then `python render.py audio` and `python render.py finish`.")

speed = float(sys.argv[1]) if len(sys.argv) > 1 else 0.25
t0, t1 = (float(sys.argv[2]), float(sys.argv[3])) if len(sys.argv) > 3 else (0.0, render.DUR)
SCREEN = os.environ.get("TOWN_SCREEN", "1")   # avfoundation screen index; list them with:
#   ffmpeg -f avfoundation -list_devices true -i ""
OUT = "smooth.mp4" if (t0, t1) == (0.0, render.DUR) else "part.mp4"

free = shutil.disk_usage(HERE).free / 1e9
need = 2.2 * (t1 - t0) / speed / 60        # about 2.2 GB a minute of recording at 60 Mbit/s
if free < need + 2:
    sys.exit("Not enough free disk space: the recording needs about %.0f GB and %.0f GB is free. "
             "The raw rec.mov can be deleted after the video is finished." % (need, free))

s = render.connect()
# Studio's hover outline is light blue and showed up in recordings: off while recording, restored afterwards
s.luau('settings().Studio["Show Hover Over"] = false')
import atexit
atexit.register(lambda: s.luau('settings().Studio["Show Hover Over"] = true'))
s.luau("pcall(function() settings().Rendering.EditQualityLevel = Enum.QualityLevel.Level21 end)")
s.luau("_G.TL.speed = %g; _G.TL.roll = true; _G.TL.renderFrame(%g)" % (speed, t0))
# warm-up pass over the whole scene so every texture and clothing asset is loaded before recording
for k in range(int(t0 * 2), int(t1 * 2) + 1):
    s.luau("_G.TL.renderFrame(%g)" % (k / 2))
s.luau("_G.TL.renderFrame(%g)" % t0)
subprocess.run(["osascript", "-e", 'tell application "RobloxStudio" to activate'])


# park the mouse in a top corner: Studio draws a hover outline on whatever the cursor is over, and the Dock
# slides up if the cursor goes near the bottom edge
class _Pt(ctypes.Structure):
    _fields_ = [("x", ctypes.c_double), ("y", ctypes.c_double)]


_cg = ctypes.cdll.LoadLibrary(ctypes.util.find_library("CoreGraphics"))
_cg.CGWarpMouseCursorPosition.argtypes = [_Pt]
_cg.CGMainDisplayID.restype = ctypes.c_uint32
_cg.CGDisplayPixelsWide.argtypes = [ctypes.c_uint32]
_cg.CGDisplayPixelsWide.restype = ctypes.c_size_t
disp = _cg.CGMainDisplayID()
park = _Pt(max(40, _cg.CGDisplayPixelsWide(disp) - 80), 130)
_cg.CGWarpMouseCursorPosition(park)
_cg.CGEventCreateMouseEvent.restype = ctypes.c_void_p
_cg.CGEventCreateMouseEvent.argtypes = [ctypes.c_void_p, ctypes.c_uint32, _Pt, ctypes.c_uint32]
_cg.CGEventPost.argtypes = [ctypes.c_uint32, ctypes.c_void_p]
_cg.CGEventPost(0, _cg.CGEventCreateMouseEvent(None, 5, park, 0))  # a real mouse-moved event, so Studio drops the outline
time.sleep(2)

rec = "rec.mov"
if os.path.exists(rec):
    os.remove(rec)
ff = subprocess.Popen([render.FFMPEG, "-loglevel", "error", "-f", "avfoundation", "-pixel_format", "nv12",
                       "-framerate", "30", "-capture_cursor", "0",
                       "-t", "%d" % (60 + (t1 - t0) / speed), "-i", SCREEN + ":none",
                       "-c:v", "h264_videotoolbox", "-b:v", "60M", rec], stdin=subprocess.PIPE)
for _ in range(40):  # ffmpeg takes a few seconds to really start; do not miss the black lead-in
    if os.path.exists(rec) and os.path.getsize(rec) > 200000:
        break
    time.sleep(0.5)
time.sleep(1)
try:  # always stop ffmpeg, or it records until the disk is full
    s.luau("_G.TL.play(5, %g, %g)" % (t0, t1))
    total = 5 + (t1 - t0) / speed + 4
    print("recording %.0f s: leave Studio in front and do not touch the computer" % total, flush=True)
    time.sleep(total)
    print("live stats:", s.luau("local x=_G.TL.stats return x and (x.n..' frames, worst '.."
                               "string.format('%.3f',x.worst)) or 'none'"))
finally:
    ff.communicate(b"q", timeout=30)
s.luau("_G.TL.stop(); workspace.CurrentCamera.CameraType = Enum.CameraType.Fixed")
s.close()
subprocess.run([sys.executable, "fromrec.py", rec, str(t0), str(t1), OUT, str(speed)], check=True)
