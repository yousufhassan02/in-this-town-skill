"""Speed the finished narration up (or down) without changing its pitch, and move the word times with it.

    python <skill>/tools/speedup.py 1.22        run this inside the video folder

Why this exists: tools/narrate.py clamps the voice's own speed to 0.82-1.15, so a script written for
4.4 words a second comes out at about 3.3-3.6. Writing ~515 words and then speeding the result up by
1.22 lands on about 4.4 words a second without the voice sounding rushed inside a sentence.

The unsped voice and times are kept in audio/raw/, so running this again re-speeds from the original
instead of stacking. Re-run tools/narrate.py after any edit to script.txt, then run this again.
"""
import json
import os
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import env  # noqa: E402

f = float(sys.argv[1]) if len(sys.argv) > 1 else sys.exit(__doc__)
if not 0.5 <= f <= 2.0:
    sys.exit("factor must be between 0.5 and 2.0 (ffmpeg's atempo limit); 1.22 is the tested value.")

os.makedirs("audio/raw", exist_ok=True)
if not os.path.exists("audio/raw/vo.wav"):          # first run: keep the original to re-speed from
    shutil.copy("audio/vo.wav", "audio/raw/vo.wav")
    shutil.copy("timings.json", "audio/raw/timings.json")

subprocess.run([env.ffmpeg(), "-y", "-loglevel", "error", "-i", "audio/raw/vo.wav",
                "-filter:a", "atempo=%g" % f, "-ar", "48000", "audio/vo.wav"], check=True)
t = json.load(open("audio/raw/timings.json"))
json.dump([[round(a / f, 3), round(b / f, 3)] for a, b in t], open("timings.json", "w"))
words = len(t)
secs = t[-1][1] / f
print("narration x%g: %.1f s, %d words, %.2f words/s" % (f, secs, words, words / secs))
