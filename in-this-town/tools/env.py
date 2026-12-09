"""Where things are on this computer: ffmpeg, the caption font, Roblox Studio's MCP server.

Every tool in this skill asks here instead of hardcoding a path, so the same code runs on
macOS, Windows and Linux. Each answer can be overridden with an environment variable:

    FFMPEG        full path to an ffmpeg binary
    TOWN_FONT     full path to a .ttf for the captions (a rounded bold font looks best)
    STUDIO_MCP    full path to Roblox Studio's MCP server binary
    TOWN_SFX      folder of .wav sound effects for tools/mix.py (optional; it synthesises if absent)
"""
import glob
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SKILL = os.path.dirname(HERE)


def ffmpeg():
    """An ffmpeg binary: $FFMPEG, then PATH, then the one that ships with the imageio-ffmpeg package."""
    p = os.environ.get("FFMPEG")
    if p and os.path.isfile(p):
        return p
    p = shutil.which("ffmpeg")
    if p:
        return p
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception:
        sys.exit("ffmpeg was not found. Install it (https://ffmpeg.org/download.html), or run:\n"
                 "    pip install imageio-ffmpeg\n"
                 "or set the FFMPEG environment variable to its full path.")


def ffmpeg_dir():
    return os.path.dirname(ffmpeg())


FONT_CANDIDATES = [
    # macOS
    "/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf",
    "/Library/Fonts/Arial Rounded Bold.ttf",
    # Windows
    r"C:\Windows\Fonts\ARLRDBD.TTF",
    r"C:\Windows\Fonts\segoeuib.ttf",
    r"C:\Windows\Fonts\arialbd.ttf",
    # Linux
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
]


def font():
    """A bold .ttf for the captions. Rounded if this computer has one, bold otherwise."""
    p = os.environ.get("TOWN_FONT")
    if p and os.path.isfile(p):
        return p
    for c in FONT_CANDIDATES:
        if os.path.isfile(c):
            return c
    for pat in ("/usr/share/fonts/**/*Bold*.ttf", os.path.expanduser("~/.fonts/**/*Bold*.ttf")):
        hits = sorted(glob.glob(pat, recursive=True))
        if hits:
            return hits[0]
    sys.exit("No caption font was found. Set the TOWN_FONT environment variable to a .ttf file "
             "(a rounded bold font such as Arial Rounded Bold looks best).")


def studio_mcp_cmd():
    """The command that starts Roblox Studio's built-in MCP server, as a list for subprocess."""
    p = os.environ.get("STUDIO_MCP")
    if p:
        return [p] if os.path.isfile(p) else sys.exit("STUDIO_MCP is set to a file that does not exist: " + p)
    if sys.platform == "darwin":
        mac = "/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP"
        if os.path.isfile(mac):
            return [mac]
    elif sys.platform == "win32":
        bat = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Roblox", "mcp.bat")
        if os.path.isfile(bat):
            return ["cmd.exe", "/c", bat]
    sys.exit("Roblox Studio's MCP server was not found. Install Roblox Studio, open Assistant, click "
             "... > Manage MCP Servers and turn on \"Enable Studio as MCP server\". If Studio is installed "
             "somewhere unusual, set the STUDIO_MCP environment variable to the StudioMCP binary.")


def sfx_dir():
    """Folder of sound-effect .wav files, or None (then tools/mix.py synthesises its own)."""
    p = os.environ.get("TOWN_SFX") or os.path.join(SKILL, "assets", "sfx")
    return p if os.path.isdir(p) else None


def cast_dir():
    return os.path.join(SKILL, "assets", "cast")


def lib_dir():
    return os.path.join(SKILL, "lib")


if __name__ == "__main__":
    print("ffmpeg:    ", ffmpeg())
    print("font:      ", font())
    print("sfx:       ", sfx_dir() or "(none: synthesised)")
    print("studio mcp:", " ".join(studio_mcp_cmd()))
