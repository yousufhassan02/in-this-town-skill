"""One video: word anchors, music, sound effects, stills, frames and the finished mp4.

    python render.py stills [t ...]   a contact sheet: one still per shot, or the times you give
    python render.py audio            music + effects, mixed with the narration -> audio/final_audio.wav
    python render.py frames           capture every frame through Studio (slow, works on any computer)
    python render.py finish           smooth.mp4 + audio + captions -> <folder name>.mp4

The usual order is: narrate, stills (fix every bad shot), record.py (or frames), audio, finish.

Edit the three marked blocks for each video: NAMED, MUSIC and EVENTS/AMB. Everything else stays.
"""
import io
import json
import os
import subprocess
import sys
import time

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(HERE)
NAME = os.path.basename(HERE)          # the finished file is named after this folder


def _skill():
    """Find the installed skill, so this video folder can live anywhere."""
    here = os.environ.get("TOWN_SKILL")
    cands = [here] if here else []
    cands += [os.path.join(HERE, "..", ".."), os.path.join(HERE, "..", "..", "..")]
    cands += [os.path.join(os.path.expanduser("~"), ".claude", "skills", "in-this-town"),
              os.path.join(os.path.expanduser("~"), ".config", "opencode", "skills", "in-this-town"),
              os.path.join(os.path.expanduser("~"), ".agents", "skills", "in-this-town")]
    d = HERE
    for _ in range(6):                  # also look upwards for a project-local install
        cands += [os.path.join(d, p, "in-this-town") for p in (".claude/skills", ".opencode/skills", ".agents/skills")]
        d = os.path.dirname(d)
    for c in cands:
        if os.path.isfile(os.path.join(c, "tools", "env.py")):
            return os.path.abspath(c)
    sys.exit("The in-this-town skill was not found. Set the TOWN_SKILL environment variable to the folder "
             "that holds SKILL.md, or install the skill (see its README).")


SKILL = _skill()
sys.path.insert(0, os.path.join(SKILL, "tools"))
import env  # noqa: E402

CAP_FPS, FPS, W, H = 15, 30, 1080, 1920
FFMPEG = env.ffmpeg()
FONT = env.font()

lines = [l.split() for l in open("script.txt", encoding="utf-8").read().strip().split("\n")
         if l.strip() and not l.lstrip().startswith("#")]
timing = json.load(open("timings.json"))
words, i = [], 0
for li, toks in enumerate(lines):
    for tok in toks:
        if i >= len(timing):
            sys.exit("script.txt has more words than timings.json. Re-run tools/narrate.py after editing the script.")
        s, e = timing[i]
        words.append(dict(w=tok, line=li + 1, s=s, e=e))
        i += 1
assert i == len(timing), ("script.txt has %d words but timings.json has %d: re-run tools/narrate.py "
                          "(and tools/speedup.py) after editing the script." % (i, len(timing)))
DUR = words[-1]["e"] + 2.4             # hold the last picture while the music resolves


def norm(w):
    return w.strip('.,?!"\':').lower()


def word(line, text, nth=1):
    """The time the nth `text` on that line of script.txt is spoken (line 1 is the first line)."""
    hits = [w for w in words if w["line"] == line and norm(w["w"]) == text]
    if len(hits) < nth:
        sys.exit("script.txt line %d has no %s%r. The line is: %s"
                 % (line, "%dth " % nth if nth > 1 else "", text, " ".join(w["w"] for w in words if w["line"] == line)))
    return hits[nth - 1]["s"]


# ---------------------------------------------------------------- EDIT ME 1: named word times
# Every beat in scene.luau hangs on a spoken word, so it can never drift out of sync.
#   "wig14": (14, "wig")        -> A.wig14 is the moment "wig" is said on line 14
#   "free46": (46, "free", 2)   -> the second "free" on line 46
#   "q46": [(46, "free"), (46, "free", 2), (46, "free", 3)]   -> a list, as A.q46 = {..}
NAMED = {                       # these match the example script.txt; replace them with your own
    "hundred1": (1, "hundred"),
    "zero3": (3, "zero"),
    "four8": (8, "four"),
    "three9": (9, "three"),
    "skate10": (10, "skateboard"),
    "rolling12": (12, "rolling"),
}


def anchors():
    """(line starts, line ends, named word times). scene.luau gets these as A.L, A.E and A.w."""
    Ls = [0.0] + [max(0, next(w for w in words if w["line"] == k)["s"] - 0.12) for k in range(2, len(lines) + 1)]
    Es = [max(w["e"] for w in words if w["line"] == k) for k in range(1, len(lines) + 1)]
    named = {}
    for key, spec in NAMED.items():
        named[key] = [round(word(*s), 3) for s in spec] if isinstance(spec, list) else word(*spec)
    return Ls, Es, named


def amp():
    """30 fps mouth openness from the voice: RMS envelope, normalised, lightly smoothed."""
    import wave
    if not os.path.exists("audio/vo.wav"):
        return np.zeros(int(DUR * 30))
    w = wave.open("audio/vo.wav")
    sr = w.getframerate()
    x = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float) / 32768
    w.close()
    hop = sr // 30
    n = len(x) // hop
    r = np.sqrt(np.array([np.mean(x[i * hop:(i + 1) * hop] ** 2) for i in range(n)]))
    r = r / (np.percentile(r[r > 1e-4], 90) + 1e-9)
    r = np.clip(r, 0, 1)
    r = np.convolve(r, [0.25, 0.5, 0.25], "same")
    r[r < 0.08] = 0
    return r


def luau_anchors():
    Ls, Es, named = anchors()
    w = ", ".join("%s={%s}" % (k, ",".join(map(str, v))) if isinstance(v, list) else "%s=%.3f" % (k, v)
                  for k, v in named.items())
    am = ",".join("%.2f" % v for v in amp())
    return ("local A = {L={%s}, E={%s}, w={%s}, dur=%.3f, amp={%s}}\n"
            % (",".join("%.3f" % x for x in Ls), ",".join("%.3f" % x for x in Es), w, DUR, am))


def connect(reload=True):
    """Open Studio, load the town library if needed, then run scene.luau."""
    sys.path.insert(0, os.path.join(SKILL, "tools"))
    import load
    import studio
    s = studio.Studio()
    if reload or "nil" in s.luau("return tostring(_G.TL and _G.TL.spots and _G.TL.spots.home)"):
        load.load(s)
    out = s.luau(luau_anchors() + open("scene.luau", encoding="utf-8").read())
    print(out)
    if "error" in out.lower() or not out.strip():
        raise SystemExit("scene.luau did not load: " + out)
    return s


def shot(s, t):
    """Still of the real camera (position, look and FOV exactly as the video uses), centre 9:16 crop."""
    import base64
    key = s.luau("local cf,fov,k=_G.TL.renderFrame(%.4f) return k" % t)

    def grab():
        for attempt in range(8):  # Studio now and then answers "not reachable"; it recovers after a few seconds
            try:
                for c in s.tool("screen_capture", {"studio_id": s.id, "capture_id": "c%d" % s.n}, raw=True):
                    if c["type"] == "image":
                        return base64.b64decode(c["data"])
            except (RuntimeError, TimeoutError) as e:
                print("capture retry:", str(e)[:80], flush=True)
            time.sleep(3 + attempt * 2)
        raise RuntimeError("screen capture failed. Keep the Studio window visible and do not click in it.")

    # Studio's edit viewport only redraws when something changes: poke a hidden part, then grab twice
    s.luau("local d=workspace:FindFirstChild('Redraw') or Instance.new('Part'); d.Name='Redraw'; d.Anchored=true; "
           "d.Transparency=1; d.CanQuery=false; d.Position=Vector3.new(0,-900,math.random()); d.Parent=workspace")
    grab()
    time.sleep(0.3)
    s.shot_key = key
    im = Image.open(io.BytesIO(grab())).convert("RGB")
    cw = round(im.height * 9 / 16) // 2 * 2
    x = (im.width - cw) // 2
    return im.crop((x, 0, x + cw, im.height))


# ---------------------------------------------------------------- captions
def chunks():
    """Group the words into caption chunks of at most 3 words / 16 characters, never across a line."""
    out, cur = [], []
    for i, w in enumerate(words):
        cur.append(w)
        nxt = words[i + 1] if i + 1 < len(words) else None
        text = " ".join(c["w"] for c in cur)
        if (not nxt or nxt["line"] != w["line"] or w["w"][-1] in ".,?!\":"
                or len(text + " " + nxt["w"]) > 16 or len(cur) == 3):
            out.append(cur)
            cur = []
    assert sum(len(c) for c in out) == len(words), "captions lost a word"
    return out


def caption(im, t, groups):
    """Draw the chunk being spoken at time t, the current word highlighted."""
    for i, g in enumerate(groups):
        end = groups[i + 1][0]["s"] if i + 1 < len(groups) else DUR
        if g[0]["s"] - 0.05 <= t < min(end - 0.03, g[-1]["e"] + 0.5):
            toks = [w["w"].strip('"').upper() for w in g]
            font = ImageFont.truetype(FONT, 70)
            while font.getlength(" ".join(toks)) > W - 200:
                font = font.font_variant(size=font.size - 2)
            pop = min(1.0, (t - g[0]["s"] + 0.05) / 0.09)
            if pop < 1:
                font = font.font_variant(size=max(10, int(font.size * (0.85 + 0.15 * pop))))
            d = ImageDraw.Draw(im)
            total = font.getlength(" ".join(toks))
            x = (W - total) / 2
            y = H * 0.71
            for w, tok in zip(g, toks):
                cur = w["s"] - 0.03 <= t < (w["e"] + 0.15)
                d.text((x, y), tok, font=font, anchor="lm", fill=(255, 222, 40) if cur else (255, 255, 255),
                       stroke_width=7, stroke_fill=(20, 20, 30))
                x += font.getlength(tok + " ")
            return im
    return im


# ---------------------------------------------------------------- music
SR = 48000


def music():
    """A simple score built from the word times, so it turns with the story. Mono wav -> audio/music.wav."""
    Ls, Es, A = anchors()

    def L(k):
        return Ls[k - 1] if k <= len(Ls) else DUR

    n = int((DUR + 0.5) * SR)
    out = np.zeros(n + SR * 4)

    def tt(d):
        return np.arange(int(d * SR)) / SR

    def put(x, t, g=1.0):
        i = int(t * SR)
        if 0 <= i < len(out):
            m = min(len(x), len(out) - i)
            out[i:i + m] += x[:m] * g

    def piano(f, d=1.6, bright=1.0):
        t = tt(d)
        return sum(h * np.sin(2 * np.pi * f * (k + 1) * t + k) * np.exp(-t * (2.2 + k * 1.5))
                   for k, h in enumerate((1, 0.45 * bright, 0.2 * bright, 0.08))) * np.minimum(1, t / 0.006)

    def pad(fs, d, a=0.8):
        t = tt(d)
        x = sum(np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 1.003 * t + 1)
                + 0.25 * np.sin(2 * np.pi * f * 2.001 * t) for f in fs)
        e = np.minimum(1, t / a) * np.minimum(1, (d - t) / a)
        return x * np.clip(e, 0, 1) / len(fs)

    def kick():
        t = tt(0.3)
        return np.sin(2 * np.pi * np.cumsum(50 + 110 * np.exp(-t * 30)) / SR) * np.exp(-t * 11)

    def pluck(f, d=0.35):
        t = tt(d)
        return (np.sin(2 * np.pi * f * t) + 0.3 * np.sin(4 * np.pi * f * t)) * np.exp(-t * 11) * np.minimum(1, t / 0.003)

    def nt(name):
        semis = "C C# D D# E F F# G G# A A# B".split().index(name[:-1]) - 9 + 12 * (int(name[-1]) - 4)
        return 440 * 2 ** (semis / 12)

    def chord(names):
        return [nt(x) for x in names.split()]

    def arps(t0, t1, bpm, gain, prog, pat=(0, 2, 3, 4, 3, 2, 1, 2), kicks=False):
        """Flowing piano: thoughtful, sad or tense stretches."""
        bar, t, b = 60 / bpm * 4, t0, 0
        while t < t1 - 0.2:
            ch = prog[b % 4]
            put(pad(ch[:3], min(bar + 0.4, t1 - t + 0.5), 0.5), t, gain * 0.7)
            for j, idx in enumerate(pat):
                if t + j * bar / 8 < t1:
                    put(piano(ch[idx], 1.6, 0.8), t + j * bar / 8, gain if j else gain * 1.3)
            if kicks:
                for j in range(4):
                    if t + j * bar / 4 < t1:
                        put(kick(), t + j * bar / 4, 0.18)
            b += 1
            t = t0 + b * bar

    def bounce(t0, t1, bpm, gain, prog):
        """Plucked oom-pah: the comedy and the gags."""
        beat, t, b = 60 / bpm, t0, 0
        while t < t1 - 0.15:
            ch = prog[(b // 4) % 4]
            put(pluck(ch[0] / 2, 0.5), t, gain * 1.4)
            put(pluck(ch[[2, 3, 4, 3][b % 4]], 0.3), t + beat / 2, gain)
            put(pluck(ch[[1, 2, 3, 2][b % 4]] * 2, 0.2), t + beat * 0.75, gain * 0.5)
            if b % 2 == 0:
                put(kick(), t, 0.16)
            b += 1
            t = t0 + b * beat

    happy = [chord("C3 G3 C4 E4 G4"), chord("A2 E3 A3 C4 E4"), chord("F2 C3 F3 A3 C4"), chord("G2 D3 G3 B3 D4")]
    sad = [chord("A2 E3 A3 C4 E4"), chord("F2 C3 F3 A3 C4"), chord("C3 G3 C4 E4 G4"), chord("G2 D3 G3 B3 D4")]
    lift = [chord("F2 C3 F3 A3 C4"), chord("G2 D3 G3 B3 D4"), chord("A2 E3 A3 C4 E4"), chord("C3 G3 C4 E4 G4")]

    # ------------------------------------------------------------ EDIT ME 2: the arrangement
    # One line per stretch of the story, from one script line to another. Keep it simple: funny stretches
    # bounce, sad and tense stretches arp, the ending resolves. Gains stay near 0.2-0.34.
    bounce(0, L(7), 112, 0.30, happy)                 # the rule and the gags
    arps(L(7), L(9), 70, 0.24, sad)                   # the hero's problem
    arps(L(9), L(10), 96, 0.30, lift, kicks=True)     # the escalation
    bounce(L(10), DUR - 1.4, 116, 0.30, happy)        # the twist pays off
    for j, f in enumerate(chord("C4 E4 G4 C5")):      # last chord
        put(piano(f, 3.0), DUR - 1.4 + j * 0.08, 0.4)
    # ------------------------------------------------------------ end EDIT ME 2

    out = out[:n]
    out *= np.minimum(1, np.arange(n) / (0.05 * SR))
    out /= np.abs(out).max() + 1e-9
    os.makedirs("audio", exist_ok=True)
    import wave
    w = wave.open("audio/music.wav", "w")
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes((out * 0.9 * 32767).astype(np.int16).tobytes())
    w.close()


def sfx():
    """sfx.json ([[time, name, gain], ...]) and amb.json ([[t0, t1, name, dB under the voice], ...])."""
    Ls, Es, A = anchors()

    def L(k):
        return Ls[k - 1] if k <= len(Ls) else DUR

    # ------------------------------------------------------------ EDIT ME 3: sounds
    # Names tools/mix.py knows without a sound library: whoosh, pop, sparkle, ding, boing, thud, sad, rise,
    # fall, tick. With a sound library (README) also: ui_pop, ui_error, ui_glitch, step_*, wood_knock, plate,
    # bird, bodyfall, hit_soft_light, amb_street, amb_house, amb_park, amb_night, amb_suburb, amb_school_hall.
    ev = [
        [A["hundred1"], "sparkle", 0.45],
        [A["zero3"], "thud", 0.5],
        [A["four8"], "tick", 0.5],
        [A["three9"], "tick", 0.5],
        [A["skate10"], "whoosh", 0.5],
        [A["rolling12"], "ding", 0.4],
    ]
    amb = [
        # Ambience needs a sound library (README: "Sound effects"); without one these lines are ignored.
        # [0, L(10), "amb_street", 28],
        # [L(10), DUR, "amb_suburb", 28],
    ]
    # ------------------------------------------------------------ end EDIT ME 3

    json.dump(sorted([[round(float(e[0]), 3)] + list(e[1:]) for e in ev]), open("sfx.json", "w"))
    json.dump(amb, open("amb.json", "w"))


def audio():
    music()
    sfx()
    env2 = dict(os.environ, MUSIC_DB="17", PATH=env.ffmpeg_dir() + os.pathsep + os.environ.get("PATH", ""))
    subprocess.run([sys.executable, os.path.join(SKILL, "tools", "mix.py"), "%.2f" % DUR], check=True, env=env2)


# ---------------------------------------------------------------- main
def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else sys.exit(__doc__)
    if cmd == "audio":
        return audio()
    if cmd == "finish":
        return finish()
    if cmd not in ("stills", "frames"):
        sys.exit(__doc__)
    s = connect()
    try:
        s.luau("pcall(function() settings().Rendering.EditQualityLevel = Enum.QualityLevel.Level21 end)")
        shot(s, 0)
        if cmd == "stills":
            groups = chunks()
            ts = [float(x) for x in sys.argv[2:]]
            if not ts:  # one still per shot, at its middle
                mids = s.luau("local o={} for _,sh in _G.TL.scene.shots do table.insert(o, "
                              "string.format('%.3f', math.min((sh.t0+sh.t1)/2, sh.t0+2))) end return table.concat(o, ',')")
                ts = [float(x) for x in mids.split(",")]
            cols = 6
            sheet = Image.new("RGB", (300 * cols, 560 * ((len(ts) + cols - 1) // cols)), "black")
            for k, t in enumerate(ts):
                pos = (300 * (k % cols), 560 * (k // cols))
                im = caption(shot(s, t).resize((W, H), Image.LANCZOS), t, groups)
                sheet.paste(im.resize((300, 533)), pos)
                ImageDraw.Draw(sheet).text((pos[0] + 6, pos[1] + 538), "t=%.2f" % t, fill="white")
            sheet.save("stills.jpg", quality=85)
            print("stills done -> stills.jpg", flush=True)
            return
        os.makedirs("frames", exist_ok=True)
        n, t0 = int(DUR * CAP_FPS), time.time()
        for k in range(n):
            f = "frames/%05d.png" % k
            if not os.path.exists(f):
                shot(s, k / CAP_FPS).save(f + ".part.png")
                os.replace(f + ".part.png", f)
            if k % 30 == 0:
                print("frame %d/%d  %.0f s" % (k, n, time.time() - t0), flush=True)
        print("frames done in %.0f s" % (time.time() - t0))
    finally:
        s.luau("workspace.CurrentCamera.CameraType = Enum.CameraType.Fixed; "
               "pcall(function() settings().Rendering.EditQualityLevel = Enum.QualityLevel.Automatic end)")
        s.close()


def finish():
    """smooth.mp4 (from record.py, or built here from frames/) + audio + captions -> <folder>.mp4"""
    groups = chunks()
    if not os.path.exists("smooth.mp4"):
        if not os.path.isdir("frames"):
            sys.exit("Neither smooth.mp4 nor frames/ exists. Run record.py (fast, macOS) or "
                     "`python render.py frames` (slower, any computer) first.")
        # frames: 15 -> 30 fps motion interpolation at native size, then a clean upscale
        subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-framerate", str(CAP_FPS), "-i", "frames/%05d.png",
                        "-vf", "minterpolate=fps=30:mi_mode=mci:mc_mode=aobmc:me_mode=bidir:vsbmc=1:scd=fdiff:"
                               "scd_threshold=8,scale=%d:%d:flags=lanczos,unsharp=5:5:0.6" % (W, H),
                        "-c:v", "libx264", "-crf", "12", "-preset", "fast", "-pix_fmt", "yuv420p",
                        "smooth.mp4"], check=True)
    if not os.path.exists("audio/final_audio.wav"):
        sys.exit("audio/final_audio.wav is missing. Run `python render.py audio` first.")
    dec = subprocess.Popen([FFMPEG, "-loglevel", "error", "-i", "smooth.mp4", "-f", "rawvideo",
                            "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    enc = subprocess.Popen([FFMPEG, "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24",
                            "-s", "%dx%d" % (W, H), "-r", str(FPS), "-i", "-",
                            "-i", "audio/final_audio.wav", "-c:v", "libx264", "-crf", "17", "-preset", "medium",
                            "-pix_fmt", "yuv420p", "-af", "loudnorm=I=-15:TP=-1.5:LRA=11", "-ar", "48000",
                            "-c:a", "aac", "-b:a", "192k", "-t", "%.2f" % DUR, "-movflags", "+faststart",
                            NAME + ".mp4"], stdin=subprocess.PIPE)
    sys.path.insert(0, os.path.join(SKILL, "tools"))
    import lightfix
    A = anchors()[2]
    skip = [A["flashed"]] if "flashed" in A else []   # a deliberate camera flash is meant to jump
    lag = [x for x in lightfix.detect("smooth.mp4", skip) if x[1] - x[0] >= 15]
    print("relit", [(a, b) for a, b, _ in lag], flush=True)
    k, size = 0, W * H * 3
    while True:
        buf = dec.stdout.read(size)
        if len(buf) < size:
            break
        rgb = lightfix.apply(np.frombuffer(buf, np.uint8).reshape(H, W, 3), k, lag)
        im = caption(Image.fromarray(np.ascontiguousarray(rgb)), k / FPS, groups)
        enc.stdin.write(im.tobytes())
        k += 1
    enc.stdin.close()
    enc.wait()
    dec.wait()
    print("done ->", NAME + ".mp4", k, "frames")


if __name__ == "__main__":
    main()
