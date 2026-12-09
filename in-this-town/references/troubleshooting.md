# Troubleshooting

Every one of these happened. The fix is the one that worked.

## Setting up

| What you see | Why | Fix |
|---|---|---|
| `no open Studio place named 'Place1'` | the place is saved under another name, or Studio is not running | open the place; pass the name: `studio.Studio(place="MyPlace")`. The error lists the names it saw. |
| `Roblox Studio's MCP server was not found` | the server is off, or Studio is installed elsewhere | Studio > Assistant > `...` > `Manage MCP Servers` > **Enable Studio as MCP server**. Otherwise set `STUDIO_MCP`. |
| `no cast member <name>` | `tools/cast.py` has not run in this place, or the place was not saved | run `python <skill>/tools/cast.py`, then save the place in Studio. |
| limbs in the wrong places, rig looks broken | `AvatarJointUpgrade` is on | in the place, set `StarterPlayer > AvatarJointUpgrade` to `Disabled` by hand, then rebuild the cast. |
| hats or hair missing from a character | `LoadAsset` failed for that ID | `cast.py` prints `missing <id>`. The ID may be off-sale; remove it from the character's json or pick another. |
| `No caption font was found` | no rounded or bold TTF on this computer | set `TOWN_FONT` to any bold `.ttf`. |
| pip fails building OpenCV for hours (Intel Mac) | no wheel for the newest version | always `pip install --only-binary :all:`. Never use Homebrew on the user's Intel Mac. |

## Narration

| What you see | Why | Fix |
|---|---|---|
| `script.txt has N words but timings.json has M` | the script was edited after narrating | re-run `narrate.py`, then `speedup.py`. Always both. |
| narration is about 3.3 words/s although 4.4 was asked for | `narrate.py` clamps the voice speed to 0.82-1.15 | write about 515 words, `NARR_GAP=0.14`, then `python <skill>/tools/speedup.py 1.22`. |
| the voice rushes some stretches | reading the whole script in one go | already handled: each sentence is generated on its own at one shared speed. Do not change that. |
| the video is too long | too many words | remove whole sentences from the script and narrate again. Never speed the voice past 1.3. |

## Stills and rendering

| What you see | Why | Fix |
|---|---|---|
| `screen capture failed` | the Studio window is covered, or someone clicked in it | keep Studio visible and untouched. The tool already retries eight times. |
| stills all look identical, or show the previous frame | Studio's edit viewport only redraws on a change | already handled: a hidden part is nudged and the frame grabbed twice. |
| `execute_luau` says "not reachable" on a big scene | the reply was lost on a long build | already handled: `load.py` waits for a completion marker and verifies. |
| pops do not appear in the stills | `BillboardGui` is not captured by `screen_capture` | expected. Check pops with a 4-second test recording. |
| a pop is cut off at the top of the frame | it was placed in world space | place it in screen space (`references/library.md`). "72 LIES" was clipped this way once. |
| props reappear after re-running the scene | a stale table from the previous run | already fixed in `director.luau`; re-run `load.py` if an old place file is in use. |
| a prop cannot be hidden | the rig's default won | `o.show.name = false` beats `r.show.name`. |

## Recording (macOS)

| What you see | Why | Fix |
|---|---|---|
| a light blue outline around things | Studio's "Show Hover Over" | already handled: `record.py` turns it off and restores it, and parks the mouse in a top corner. |
| `edge not found`, or `speed factor looks wrong` | Studio was not full screen and in front, or the take was interrupted | full screen, in front, nobody touching the computer. Record a 4-second test take first. |
| `UPSCALED` in the output | the viewport was smaller than 1920x1080 screen pixels | full screen Studio, close Terrain Editor, Toolbox, Explorer and Properties. |
| the Dock slides over the picture | the cursor went near the bottom edge | already handled: the mouse is parked top right. Do not move it. |
| the black lead-in is missing | playback started before the recording did | already handled: `record.py` waits for the file to grow. |
| the recording never stops, the disk fills | an orphaned ffmpeg | already handled: `-t` caps it and it is stopped in a `finally`. If one survives, `pkill -f avfoundation`. |
| the first second after a cut is dim and blue | Studio's lighting lags about a second in live playback | already handled: `render.py finish` colour-matches those frames. |
| the Mac went to sleep overnight and the run paused | the charger was not delivering power | check `pmset -g batt` says `AC Power` before leaving it. |

## Finishing

| What you see | Why | Fix |
|---|---|---|
| `Neither smooth.mp4 nor frames/ exists` | nothing was recorded yet | `python record.py` (macOS) or `python render.py frames`. |
| `audio/final_audio.wav is missing` | the audio step was skipped | `python render.py audio`. |
| captions out of sync | `timings.json` no longer matches the audio | re-narrate, re-speed, then `finish` again. |
| a caption is too wide | a long word | it shrinks itself to fit; nothing to do. Keep chunks at 3 words. |
| the video has no sound effects | no sound library installed | expected; effects are synthesised. See "Sound effects" in `references/production.md`. |
| `ffprobe not found` | only ffmpeg is on the PATH | use ffmpeg instead; nothing in this skill needs ffprobe. |

## Working habits that save hours

- One video per fresh chat. A long chat re-reads its whole history every step.
- Look at a stills sheet as one image, fix everything on it in one pass, then re-render only what changed.
- Never pose and capture frame by frame through single tool calls: run the render script and wait for it.
- Never run a stills pass or an encode while recording.
- Keep every version of a video folder. Never overwrite an approved one.
