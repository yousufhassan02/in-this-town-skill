# Production: setup and every command in order

`<skill>` is this skill's folder. `python` must be the one that has the packages (see "Setting up").

## Setting up (once per computer)

1. **Check everything.** `python <skill>/tools/doctor.py --fix`
   It installs the Python packages, finds ffmpeg and the caption font, downloads the free voice model
   (about 340 MB, checksum-verified) and locates Roblox Studio's MCP server. Do not go on until it is clean.
   On an Intel Mac, never install with Homebrew: use `uv` or `pip`, and add `--only-binary :all:` so pip does
   not try to build OpenCV from source for hours.
2. **Roblox Studio**: open a new baseplate place, save it under a clear name (the tools look for `Place1`
   by default; `studio.Studio(place="MyPlace")` for anything else). In Studio open Assistant, click
   `...` > `Manage MCP Servers`, and turn on **Enable Studio as MCP server**.
3. **In that place**, set `StarterPlayer > AvatarJointUpgrade` to `Disabled` by hand in the Properties window.
   Posing by code needs the classic joints; without this, limbs go to the wrong places.
4. **Build the cast**: `python <skill>/tools/cast.py`
   This makes 33 real R6 characters in `ServerStorage.Cast` from `assets/cast/*.json`. It is slow (it loads
   each hat and hair from Roblox). Then **save the place in Studio** so the rigs stay.
5. **Build the town**: `python <skill>/tools/load.py` with the place open. Then save the place again.
   Keep this place file and reuse it for every video. Never rebuild places that already exist.

## One video

Make a folder for it and copy the template into it:

```
cp -R <skill>/templates/video my-video        # Windows: xcopy /E /I <skill>\templates\video my-video
cd my-video
```

### 1. Script
Write `script.txt`: 500-580 words, one sentence or beat per line, the eight beats labelled as `#` comments
(`references/story.md`). The user approves it before anything else happens.

### 2. Narration and word times
```
NARR_GAP=0.14 python <skill>/tools/narrate.py script.txt . am_adam 4.4
python <skill>/tools/speedup.py 1.22
```
This is a two-step recipe on purpose. `narrate.py` clamps the voice's own speed to 0.82-1.15, so asking for
4.4 words a second gives only about 3.3-3.6. Writing about 515 words, narrating with a 0.14 s gap between
sentences, then speeding the finished audio up by 1.22 (pitch kept) lands on about 118 s at 4.4 words a second.
`speedup.py` keeps the original in `audio/raw/`, so running it again re-speeds from the original.

Narration takes several minutes; run it in the background. Then check `audio/narration_report.json`:
`words_per_second` must be 4.2-4.5 and `seconds` must be 105-120.

**After any edit to `script.txt`, run both commands again.** The word count must match `timings.json` exactly,
and the render refuses to start if it does not.

A recorded human voice can be used instead: drop it in as `audio/voice_source.mp3` (or `.wav`, `.m4a`) before
running `narrate.py`, and the words are aligned to it. `VOICE_FIT=4.4` speeds a recorded voice to that pace.

### 3. Anchors, music, sound effects
Edit the three marked blocks in `render.py`:
- `NAMED`: every beat you need as `"key": (line number, "word")`. `scene.luau` reads them as `W.key`.
- the arrangement in `music()`: one line per stretch of story. `bounce()` for funny, `arps()` for sad or tense.
- `EVENTS` and `AMB` in `sfx()`: sound effects on word times.

### 4. Shots and acting
Edit `scene.luau`: one shot per script line, and the acting per shot. `references/directing.md` for framing,
`references/library.md` for the API. The example in the template is a working 13-shot scene; keep its shape.

### 5. Look at it
```
python render.py stills             # one still per shot -> stills.jpg
python render.py stills 12.5 31.0   # only these times (use mid-move times for shots that travel)
```
Studio must stay visible while this runs. Fix **everything** you see in one pass, then re-render only the
times you changed. This is the step that catches the camera inside a tree and the face turned away.

### 6. Record
macOS, fast (about 8 minutes for a 2-minute video, then about 15 minutes to convert):
```
python record.py 0.25 0 4     # a 4-second test take FIRST: look at part.mp4
python record.py              # the whole thing -> smooth.mp4
```
Before recording, the user puts Studio in full screen and closes Terrain Editor, Toolbox, Explorer and
Properties. For a native 1080x1920 picture the viewport must be at least 1920x1080 screen pixels; `fromrec.py`
prints `UPSCALED` if it was smaller. Studio must stay in front and untouched for the whole take; say how long
it will be. Close QuickTime, YouTube Studio and anything else first. Check free disk space: about 4 GB per
2 minutes. Keep `rec.mov` until the user agrees it can go.

Windows, Linux, or an unattended machine: `python render.py frames` instead. It captures every frame through
Studio. Slower, but it needs nothing from the screen and `render.py finish` picks the frames up by itself.

### 7. Finish
```
python render.py audio      # music + effects + narration -> audio/final_audio.wav
python render.py finish     # captions, light fix, mux -> <folder name>.mp4
```

### 8. Check and deliver
Run the quality checklist in `SKILL.md` twice, make a contact sheet of the finished mp4, fix anything, then
send the file once and `open` it. Never send stills or a half-finished cut for approval.

## Sound effects

Without a sound library every effect is synthesised from the names `whoosh, pop, sparkle, ding, boing, thud,
sad, rise, fall, tick`. That is enough to finish a video.

For real samples and room ambience, point `TOWN_SFX` at a folder of `.wav` files, or put them in
`<skill>/assets/sfx/`. Files are looked up as `name.wav` or `name_0.wav … name_4.wav` (a variant is chosen by
the event time). Free CC0 sources: [Kenney](https://kenney.nl/assets) (Impact, RPG Audio, Interface Sounds)
and [BigSoundBank](https://bigsoundbank.com). With those in place, the names used by the measured videos work:
`ui_pop, ui_error, ui_glitch, ui_toggle, step_concrete, step_grass, step_wood, wood_knock, plate, metal, bird,
bodyfall, hit_soft_light, whoosh` and the beds `amb_street, amb_house, amb_park, amb_night, amb_suburb,
amb_school_hall`. Add only music and sounds the user has the rights to.

## Music

`music()` builds its own score from the word times, so nothing to license. To use a real track instead, drop
it in as `audio/music.mp3` and delete the `music()` call from `audio()`. Free instrumentals: the YouTube Audio
Library, or pixabay.com/music.

## Timings seen on this pipeline

| Step | Time |
|---|---|
| narration (2 minutes of speech) | 5-15 min, run it in the background |
| stills pass | 6-20 min (slower while something else is encoding) |
| recording (macOS) | about 8 min for 2 minutes of video |
| converting the recording | about 15 min |
| audio | 2-5 min |
| finish (captions frame by frame) | 20-25 min |

Never run a stills pass or an encode while recording. A whole video is 3 to 4 hours.
