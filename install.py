#!/usr/bin/env python3
"""Install the in-this-town skill for Claude Code, OpenCode, or both.

    python3 install.py                 for you, in both (whichever are set up on this computer)
    python3 install.py --project       into this folder instead: .claude/skills and .opencode/skills
    python3 install.py --claude        only Claude Code        (~/.claude/skills)
    python3 install.py --opencode      only OpenCode           (~/.config/opencode/skills)
    python3 install.py --deps          also install the Python packages and the free voice model
    python3 install.py --link          point at this folder instead of copying (for working on the skill)
    python3 install.py --uninstall     remove it again
    python3 install.py --where         just print where it would go

Nothing outside the skill folders is touched, and an existing copy is replaced, not merged.
Works with Python 3.8 or newer; the skill itself needs 3.10.
"""
import os
import shutil
import subprocess
import sys

NAME = "in-this-town"
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, NAME)
HOME = os.path.expanduser("~")

# Claude Code reads ~/.claude/skills and <project>/.claude/skills.
# OpenCode reads ~/.config/opencode/skills and <project>/.opencode/skills, and also both .claude paths.
TARGETS = {
    "claude": (os.path.join(HOME, ".claude", "skills"), os.path.join(os.getcwd(), ".claude", "skills")),
    "opencode": (os.path.join(HOME, ".config", "opencode", "skills"),
                 os.path.join(os.getcwd(), ".opencode", "skills")),
}


def existing(kind, project):
    """Where this client's skills live, and whether that client looks set up on this computer."""
    user_dir, proj_dir = TARGETS[kind]
    base = proj_dir if project else user_dir
    marker = os.path.dirname(user_dir)            # ~/.claude or ~/.config/opencode
    return base, (project or os.path.isdir(marker))


def install_one(dest_dir, link):
    dest = os.path.join(dest_dir, NAME)
    os.makedirs(dest_dir, exist_ok=True)
    if os.path.islink(dest):
        os.unlink(dest)
    elif os.path.isdir(dest):
        shutil.rmtree(dest)
    if link:
        os.symlink(SRC, dest)
    else:
        shutil.copytree(SRC, dest, ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
    return dest


def deps():
    req = os.path.join(SRC, "requirements.txt")
    print("\ninstalling the Python packages...", flush=True)
    r = subprocess.run([sys.executable, "-m", "pip", "install", "--only-binary", ":all:", "-r", req])
    if r.returncode:
        print("pip could not install everything. Read its message above, then run:\n"
              "    %s -m pip install --only-binary :all: -r %s" % (sys.executable, req))
        return False
    print("\ndownloading the free voice model (about 340 MB, once)...", flush=True)
    return subprocess.run([sys.executable, os.path.join(SRC, "tools", "kokoro_model.py")]).returncode == 0


def main():
    args = sys.argv[1:]
    if {"-h", "--help"} & set(args):
        print(__doc__)
        return 0
    project = "--project" in args
    link = "--link" in args
    kinds = [k for k in ("claude", "opencode") if "--" + k in args] or ["claude", "opencode"]
    if not os.path.isfile(os.path.join(SRC, "SKILL.md")):
        sys.exit("%s/SKILL.md is missing: run this from inside the cloned repository." % SRC)

    picked = [(k,) + existing(k, project) for k in kinds]
    chosen = [(k, d) for k, d, ready in picked if ready]
    if "--where" in args:
        for k, d, ready in picked:
            print("%-9s %s%s" % (k, os.path.join(d, NAME), "" if ready else "   (not set up on this computer)"))
        return 0
    if not chosen:
        sys.exit("Neither Claude Code nor OpenCode was found for this user. Install one of them, or use "
                 "--project to put the skill in this folder, or --claude / --opencode to force a location.")

    for kind, dest_dir in chosen:
        if "--uninstall" in args:
            dest = os.path.join(dest_dir, NAME)
            if os.path.islink(dest):
                os.unlink(dest)
                print("removed", dest)
            elif os.path.isdir(dest):
                shutil.rmtree(dest)
                print("removed", dest)
            else:
                print("nothing to remove at", dest)
            continue
        print("%-9s -> %s" % (kind, install_one(dest_dir, link)))

    if "--uninstall" in args:
        return 0
    skipped = [k for k, _, ready in picked if not ready]
    if skipped:
        print("skipped %s (not set up on this computer; use --%s to force it)" % (", ".join(skipped), skipped[0]))

    if "--deps" in args and not deps():
        return 1
    print("\nDone. Next:\n"
          "  1. %s %s --fix\n"
          "  2. Open your place in Roblox Studio and turn on Assistant > ... > Manage MCP Servers >\n"
          "     \"Enable Studio as MCP server\".\n"
          "  3. Tell Claude Code or OpenCode: \"make an In This Town short about ...\"\n"
          % (sys.executable, os.path.join(SRC, "tools", "doctor.py")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
