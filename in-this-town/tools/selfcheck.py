"""Check the parts of the video pipeline that do not need Roblox Studio or a voice.

    python <skill>/tools/selfcheck.py

It copies the video template into a temporary folder, invents word times for the example script, and then
checks the word anchors, the caption grouping, the music and the sound-effect file. Run it after changing
anything in templates/video/render.py. Nothing in your own video folders is touched.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
TEMPLATE = os.path.join(os.path.dirname(HERE), "templates", "video")

DRIVER = r'''
import json, os, sys, wave
import render

words, lines = render.words, render.lines
Ls, Es, named = render.anchors()
assert len(Ls) == len(lines) == len(Es), (len(Ls), len(lines), len(Es))
assert Ls == sorted(Ls), "line starts must not go backwards"
assert all(a <= b for a, b in zip(Ls, Es)), "a line cannot end before it starts"
assert render.DUR > words[-1]["e"], "the video must outlast the last word"
assert set(named) == set(render.NAMED), "every NAMED entry must resolve to a time"
for k, v in named.items():
    vs = v if isinstance(v, list) else [v]
    for x in vs:
        assert 0 <= x <= render.DUR, (k, x)

groups = render.chunks()
assert sum(len(g) for g in groups) == len(words), "captions lost a word"
assert all(len(g) <= 3 for g in groups), "a caption chunk may hold at most 3 words"
assert all(g[0]["line"] == g[-1]["line"] for g in groups), "a chunk may not cross a script line"

from PIL import Image
im = render.caption(Image.new("RGB", (render.W, render.H)), words[len(words) // 2]["s"] + 0.01, groups)
assert im.getbbox() is not None, "the caption drew nothing while a word was being spoken"
assert render.caption(Image.new("RGB", (render.W, render.H)), render.DUR + 5, groups).getbbox() is None, \
    "a caption showed after the video ended"

try:
    render.word(1, "definitelynotinthescript")
    raise AssertionError("word() must refuse a word that is not on that line")
except SystemExit:
    pass

render.music()
w = wave.open("audio/music.wav")
secs = w.getnframes() / w.getframerate()
w.close()
assert abs(secs - render.DUR) < 1.0, ("music is %.1f s but the video is %.1f s" % (secs, render.DUR))

render.sfx()
ev = json.load(open("sfx.json"))
assert ev == sorted(ev), "sound effects must come out in time order"
assert all(0 <= e[0] <= render.DUR for e in ev), "a sound effect falls outside the video"
assert all(isinstance(e[1], str) and isinstance(e[2], (int, float)) for e in ev), "bad sound effect entry"
print("checked %d words, %d lines, %d caption chunks, %d sound effects" % (len(words), len(lines), len(groups), len(ev)))
'''


def build(tmp, scale=1.0):
    """A throwaway video folder: the template plus invented word times."""
    for f in ("render.py", "scene.luau", "script.txt"):
        shutil.copy(os.path.join(TEMPLATE, f), tmp)
    lines = [l.split() for l in open(os.path.join(tmp, "script.txt"), encoding="utf-8").read().strip().split("\n")
             if l.strip() and not l.lstrip().startswith("#")]
    n = sum(len(l) for l in lines)
    n = max(1, int(n * scale))
    json.dump([[round(i * 0.25, 3), round(i * 0.25 + 0.2, 3)] for i in range(n)],
              open(os.path.join(tmp, "timings.json"), "w"))
    return n


def main():
    fails = 0
    with tempfile.TemporaryDirectory() as tmp:
        n = build(tmp)
        open(os.path.join(tmp, "_driver.py"), "w").write(DRIVER)
        r = subprocess.run([sys.executable, "_driver.py"], cwd=tmp, env=dict(os.environ, TOWN_SKILL=os.path.dirname(HERE)))
        if r.returncode:
            fails += 1
        else:
            print("ok: %d words of the example script went through the whole chain" % n)

    # a script that no longer matches its word times must stop the render, not quietly shift every caption
    with tempfile.TemporaryDirectory() as tmp:
        build(tmp, scale=0.8)
        r = subprocess.run([sys.executable, "render.py", "stills"], cwd=tmp, capture_output=True, text=True,
                           env=dict(os.environ, TOWN_SKILL=os.path.dirname(HERE)))
        msg = r.stdout + r.stderr
        if r.returncode == 0 or "narrate" not in msg:
            print("FAIL: a script/timings mismatch was not caught:\n" + msg[-400:])
            fails += 1
        else:
            print("ok: a script that does not match timings.json is refused")

    print("selfcheck: " + ("all good" if not fails else "%d check(s) FAILED" % fails))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
