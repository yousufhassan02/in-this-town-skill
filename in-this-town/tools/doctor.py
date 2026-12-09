"""Check this computer has everything the skill needs, and say exactly what to do about anything missing.

    python <skill>/tools/doctor.py            check
    python <skill>/tools/doctor.py --fix      also install the Python packages and download the voice model
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import env  # noqa: E402

PACKAGES = ["numpy", "scipy", "pillow", "soundfile", "pocketsphinx", "kokoro-onnx", "imageio-ffmpeg"]
IMPORTS = {"pillow": "PIL", "kokoro-onnx": "kokoro_onnx", "imageio-ffmpeg": "imageio_ffmpeg"}
ok, bad = [], []


def check(name, fn, hint):
    try:
        ok.append("%-22s %s" % (name, fn()))
    except SystemExit as e:
        bad.append((name, str(e) or hint))
    except Exception as e:
        bad.append((name, "%s\n    %s" % (hint, e)))


def missing_packages():
    out = []
    for p in PACKAGES:
        try:
            __import__(IMPORTS.get(p, p))
        except Exception:
            out.append(p)
    return out


def main():
    fix = "--fix" in sys.argv
    print("Python                 %s  (%s)" % (sys.version.split()[0], sys.executable))
    if sys.version_info < (3, 10):
        bad.append(("Python", "Python 3.10 or newer is needed. Install it from https://www.python.org/downloads/"))

    miss = missing_packages()
    if miss and fix:
        print("installing:", " ".join(miss), flush=True)
        cmd = [sys.executable, "-m", "pip", "install", "--only-binary", ":all:"] + miss
        if subprocess.run(cmd).returncode != 0:
            print("pip could not install everything; see the message above.")
        miss = missing_packages()
    if miss:
        bad.append(("Python packages", "missing: %s\n    Install them with:\n    %s -m pip install --only-binary :all: %s"
                    % (", ".join(miss), sys.executable, " ".join(miss))))
    else:
        ok.append("%-22s %s" % ("Python packages", "all present"))

    check("ffmpeg", env.ffmpeg, "")
    check("caption font", env.font, "")
    check("Roblox Studio MCP", lambda: " ".join(env.studio_mcp_cmd()), "")
    ok.append("%-22s %s" % ("sound effects", env.sfx_dir() or "none (synthesised; see the README)"))

    if not miss:
        import kokoro_model
        if fix:
            check("voice model", lambda: kokoro_model.ensure()[0], "")
        else:
            have = all(os.path.exists(os.path.join(kokoro_model.CACHE, f)) for f in kokoro_model.FILES)
            ok.append("%-22s %s" % ("voice model", "ready" if have else
                                    "not downloaded yet (about 340 MB; run this with --fix)"))

    print("\n".join(ok))
    if bad:
        print("\nSomething is missing:\n")
        for name, hint in bad:
            print("  %s\n    %s\n" % (name, hint))
        print("Fix those, then run this again.")
        return 1
    print("\nEverything is ready. Open your place in Roblox Studio, turn on Assistant > ... > "
          "Manage MCP Servers > \"Enable Studio as MCP server\", then build the cast:\n"
          "    %s %s" % (sys.executable, os.path.join(HERE, "cast.py")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
