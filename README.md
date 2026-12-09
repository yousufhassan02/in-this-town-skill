# In this town — Roblox story shorts, made by your coding agent

A skill for **Claude Code** and **OpenCode** that makes vertical (9:16) narrated Roblox story shorts of the
viral *"In this town, ..."* kind, from an idea to a finished 1080x1920 mp4.

The agent drives Roblox Studio itself: it builds the town, dresses the characters, writes the camera moves and
the acting, narrates the script with a free offline voice, anchors every beat to a spoken word, adds music,
sound effects and word-by-word captions, records the whole thing and masters the file. No AI video generator
is involved — every frame is real Roblox, made by code you own and can change.

It also ships what was learned the hard way: a 33-character cast, a whole prebuilt town with interiors, the
measured story formula, and about 40 known failure modes with their fixes.

---

## Before you install

You need all of these. The checker (`tools/doctor.py`) tells you which ones are missing and how to get them.

| What | Why | Notes |
|---|---|---|
| **Roblox Studio** | it draws every frame | Free: https://create.roblox.com/docs/studio/setup . Needs a Roblox account. Windows and macOS only — Roblox Studio does not run on Linux. |
| **Studio's built-in MCP server, turned on** | how the agent talks to Studio | In Studio: open **Assistant**, click **...** > **Manage MCP Servers**, turn on **Enable Studio as MCP server**. ([Roblox's guide](https://create.roblox.com/docs/studio/mcp)) |
| **Claude Code or OpenCode** | the agent that uses the skill | [Claude Code](https://claude.com/claude-code) (needs a Claude plan) or [OpenCode](https://opencode.ai/docs/) (`curl -fsSL https://opencode.ai/v2/install \| bash`). Either one works; both read this skill. |
| **Python 3.10 or newer** | all the tools | https://www.python.org/downloads/ . On an Intel Mac, install packages with `pip`/`uv` and `--only-binary :all:`; do not use Homebrew. |
| **ffmpeg** | sound and video | https://ffmpeg.org/download.html , or let the installer pull the `imageio-ffmpeg` package, which brings its own. |
| **Python packages** | voice, images, maths | `numpy scipy pillow soundfile pocketsphinx kokoro-onnx imageio-ffmpeg` — `install.py --deps` does it. |
| **About 5 GB free disk space** | a 2-minute take is ~2.5 GB of raw screen recording, plus 340 MB for the voice model | the raw recording can be deleted afterwards. |
| **Internet, the first time** | the free voice model downloads once (about 340 MB) | after that the voice works offline. |
| **A bold font** | the captions | A rounded bold font looks best (macOS has Arial Rounded Bold; Windows has `ARLRDBD.TTF`). Any bold `.ttf` works: set `TOWN_FONT`. |

Nice to have:

- **macOS** for the fast recording path (about 8 minutes for a 2-minute video). On Windows or Linux the same
  video is made frame by frame instead — slower, but it needs nothing from your screen and you can leave it.
- **A YouTube channel**, if you want to publish. The skill prepares the title, description, tags and
  thumbnail, but it will never upload or publish anything without you saying so each time.

You do **not** need: Blender, a GPU, a paid voice, any API key, or any asset shop.

---

## Install

**From a clone (works everywhere):**

```bash
git clone https://github.com/YOUR-GITHUB-USER/in-this-town-skill.git
cd in-this-town-skill
./install.sh --deps            # Windows: python install.py --deps
```

**One line, if you have `git` and a shell:**

```bash
REPO=https://github.com/YOUR-GITHUB-USER/in-this-town-skill.git \
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/YOUR-GITHUB-USER/in-this-town-skill/main/install.sh)" -- --deps
```

**Or just tell your agent:** *"Install the skill from https://github.com/YOUR-GITHUB-USER/in-this-town-skill
and set it up."* It will clone the repository, run the installer and the checker, and walk you through the
Studio settings.

The installer copies the skill to wherever your agent looks for skills:

| Agent | For you | For one project (`--project`) |
|---|---|---|
| Claude Code | `~/.claude/skills/in-this-town` | `.claude/skills/in-this-town` |
| OpenCode | `~/.config/opencode/skills/in-this-town` | `.opencode/skills/in-this-town` |

Other options: `--claude` or `--opencode` for one of them only, `--link` to point at your clone instead of
copying (for working on the skill), `--where` to see the paths, `--uninstall` to remove it.
On Windows, copy the `in-this-town` folder into `%USERPROFILE%\.claude\skills\` by hand if you prefer.

---

## Set it up (once)

```bash
python3 ~/.claude/skills/in-this-town/tools/doctor.py --fix
```

That installs anything missing and downloads the voice model. Then, in Roblox Studio:

1. Open a new baseplate place and save it. The tools look for a place called `Place1` by default.
2. Turn on **Enable Studio as MCP server** (Assistant > **...** > Manage MCP Servers).
3. In the Explorer, select `StarterPlayer` and set **AvatarJointUpgrade** to **Disabled** in Properties.
   Posing by code needs the classic joints.
4. Build the cast and the town, then save the place:

```bash
python3 ~/.claude/skills/in-this-town/tools/cast.py     # 33 characters into ServerStorage.Cast
python3 ~/.claude/skills/in-this-town/tools/load.py     # the town, the interiors and all the helpers
```

Keep that place file and reuse it for every video.

---

## Make a video

Open Claude Code or OpenCode in a folder of your own and say what you want:

> *Make an In This Town short: in this town, every lie makes you one year older.*

> *Give me three ideas with a loophole twist.*

> *Here is my script, use it word for word: ...*

The agent writes the script, gets your yes, narrates it, builds the shots, checks every frame, records, and
hands you the finished mp4. A 1:45–2:00 video takes about 3 to 4 hours, most of it rendering, and you can
use the computer during all of it except the recording take itself (about 8 minutes, macOS).

### Or do it yourself in a terminal

The skill is plain Python and Luau; the agent is not required.

```bash
S=~/.claude/skills/in-this-town
cp -R $S/templates/video my-video && cd my-video
# write script.txt: 500-580 words, one sentence per line, the eight beats as # comments

NARR_GAP=0.14 python3 $S/tools/narrate.py script.txt . am_adam 4.4   # free offline voice + word times
python3 $S/tools/speedup.py 1.22                                     # land on ~4.4 words a second

# edit render.py (NAMED, music, sound effects) and scene.luau (shots, acting)
python3 render.py stills        # look at every shot, fix everything
python3 record.py 0.25 0 4      # a 4-second test take (macOS)
python3 record.py               # the whole video -> smooth.mp4
#   on Windows/Linux instead:   python3 render.py frames
python3 render.py audio         # music + effects + narration
python3 render.py finish        # captions and the final mp4
python3 thumb.py 12.5 "9 LEFT" "FOREVER"
```

`in-this-town/references/production.md` explains every step, and
`in-this-town/references/troubleshooting.md` lists what goes wrong and what to do.

---

## What is inside

| Path | What it is |
|---|---|
| `in-this-town/SKILL.md` | the rules and the workflow the agent follows |
| `in-this-town/references/story.md` | the eight-beat story formula, pacing arithmetic, measured results |
| `in-this-town/references/production.md` | setup and every command, in order |
| `in-this-town/references/directing.md` | shot sizes, camera distances, framing, staging, light |
| `in-this-town/references/library.md` | the Luau API, the town's coordinates, the cast list |
| `in-this-town/references/troubleshooting.md` | every known failure and its fix |
| `in-this-town/references/publishing.md` | titles, tags, thumbnails, the retention log, the safety rules |
| `in-this-town/lib/` | the town: core helpers, rigs with drawn faces, the director, and the places |
| `in-this-town/tools/` | Studio client, cast and town builders, narration, mixing, checks |
| `in-this-town/templates/video/` | a working example video to copy for each new one |
| `in-this-town/assets/cast/` | 33 character descriptions |

Check the tools still work after changing them:

```bash
python3 ~/.claude/skills/in-this-town/tools/selfcheck.py
```

It runs the example script through the word anchors, captions, music and sound effects without needing
Roblox Studio or a voice.

---

## Optional: sound effects and music

Out of the box, sound effects are synthesised (whoosh, pop, sparkle, ding, thud, tick and a few more) and the
music is generated from the word times, so nothing needs a licence and nothing needs downloading.

For real samples and room ambience, put `.wav` files in `in-this-town/assets/sfx/` (or set `TOWN_SFX` to a
folder) named `name.wav` or `name_0.wav` … `name_4.wav`. Free CC0 packs: [Kenney](https://kenney.nl/assets)
and [BigSoundBank](https://bigsoundbank.com). For a real music bed, drop an instrumental in as
`audio/music.mp3` in the video folder. Add only sounds and music you have the rights to.

---

## Fair play

- Use your own stories and characters. Never copy another channel's rule, hero, script or look.
- Nothing is uploaded to Roblox or YouTube without your explicit go-ahead, every time.
- "Made for kids" is your declaration, not the agent's.
- Roblox lets creators make and monetise videos of Roblox content — check its current terms yourself.

## Licence

MIT, see [LICENSE](LICENSE). Parts come from Town Story Engine (MIT) and are credited there.
Roblox and Roblox Studio are trademarks of Roblox Corporation; this project is not affiliated with Roblox.
