# Load the town library into the open Studio place: core, rig, director, then the named places (or all).
# usage: python tools/load.py [place ...]      e.g. python tools/load.py z_town c_interiors
import glob
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import env  # noqa: E402
import studio  # noqa: E402

LIB = env.lib_dir()


def run(s, path, prefix=""):
    code = prefix + open(path, encoding="utf-8").read()
    name = os.path.basename(path)
    i = code.rindex("return ")  # mark completion so a lost reply on a long build can still be verified
    code = code[:i] + '_G.TL_last = "%s"\n' % name + code[i:]
    s.luau("_G.TL_last = nil")
    try:
        out = s.luau(code)
    except RuntimeError as e:
        if "not reachable" not in str(e):
            raise
        for _ in range(30):  # a long build can lose its reply; wait for the marker instead
            time.sleep(4)
            try:
                if s.luau("return tostring(_G.TL_last)") == name:
                    out = "ok (reply lost, verified)"
                    break
            except RuntimeError:
                pass
        else:
            raise
    print(name, "->", out[:300], flush=True)
    if "error" in out.lower():
        raise SystemExit(out)
    return out


def load(s, places=None):
    """core, rig and director, then every lib/places/*.luau (or only the names given).

    places=[] or None loads every place; places=["none"] loads none of them (helpers only).
    """
    for mod in ("core.luau", "rig.luau", "director.luau"):
        run(s, os.path.join(LIB, mod))
    if places and "none" in places:
        return
    for f in sorted(glob.glob(os.path.join(LIB, "places", "*.luau"))):
        name = os.path.splitext(os.path.basename(f))[0]
        if not places or name in places:
            run(s, f)


if __name__ == "__main__":
    s = studio.Studio()
    load(s, sys.argv[1:])
    s.close()
