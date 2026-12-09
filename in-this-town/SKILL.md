---
name: in-this-town
description: Make vertical (9:16) narrated Roblox story shorts of the viral "In this town, ..." kind, end to end, by driving Roblox Studio over MCP - story, free offline narration with word-exact timings, a prebuilt town and 33-character cast, camera and acting in Luau, music and sound effects, word-by-word captions, and the YouTube metadata. Use when the user wants to make an "In this town" short, a narrated Roblox story video, a Roblox YouTube Short or TikTok, wants to fix or finish one, or asks how such videos are made.
license: MIT
---

# In this town: Roblox story shorts

A whole production line. The user brings the story; this skill builds, records and finishes the video on
their own computer. No AI video generator: every frame is real Roblox, driven by code the user owns.

**First, once per computer:** run the setup in `references/production.md` ("Setting up"). Do not skip it, and
do not ask the user to type commands you can run yourself. If `python <skill>/tools/doctor.py` is not clean,
stop and fix that first.

`<skill>` below is this folder. Find it once and keep using it:
`~/.claude/skills/in-this-town`, `~/.config/opencode/skills/in-this-town`, or the project's `.claude/skills/in-this-town`.

## The rules that are not negotiable

These come from videos that were made, published and measured. Breaking one has cost a video before.

1. **Length about 1:45**, up to 2:00 only if every second earns it. 500-580 words. 68 s was too short; the
   measured 2:01 video lost viewers the whole back half, so do not pad toward 2:00.
2. **The first 12 seconds are the whole game.** Measured retention shows every video leaks hardest here and
   scores worst against peer videos here. Frame 0 shows the hero large, already moving, with the rule visible
   on them (a counter on the chest, an object, a sign) *and* the first spoken line plants the mystery the
   ending answers. Never a calm wide shot, the back of a head, or a line that only states the rule.
3. **One rule, one hero, one running mechanic.** The best-performing video had a live counter on the hero's body.
4. **Eight beats, with the loophole planted in the first 20%** (`references/story.md`). The twist must be the
   hero *using* that planted detail. No loophole planted = rewrite the script.
5. **At least three comic beats**, even in a sad story, plus one running joke that pays off at the end.
6. **Narration pace 4.2-4.5 words a second**, Kokoro voice `am_adam`. This needs the two-step recipe in
   `references/production.md`; asking for 4.4 alone silently gives 3.3.
7. **Every beat hangs on a spoken word**, never on a hand-typed time. That is what `NAMED` in `render.py` is for.
8. **Captions**: rounded bold font about 70 px, at most 3 words, current word in yellow, at 71% of the height.
9. **1080x1920, 30 fps.** No Roblox baseplate; the world is filled to the horizon.
10. **Never upload to YouTube, schedule, or make anything public without the user's yes for that batch.**
    Never create accounts. Never upload images to Roblox without consent. Only the user declares "made for kids".
11. **Do not send stills or half-finished videos for approval.** Check them yourself, fix everything, then send
    the finished mp4 once and open it.

## How a video goes

| # | Step | Command / file | Read |
|---|---|---|---|
| 1 | Story: idea to script, eight beats labelled as `#` comments. **The user approves the script.** | `script.txt` | `references/story.md` |
| 2 | Narration and word times | `tools/narrate.py`, then `tools/speedup.py 1.22` | `references/production.md` |
| 3 | Word anchors, music, sound effects | `NAMED`, `MUSIC`, `EVENTS` in `render.py` | `references/production.md` |
| 4 | Shots and acting | `scene.luau` | `references/directing.md`, `references/library.md` |
| 5 | Look at every shot, fix all of it in one pass | `python render.py stills` | `references/directing.md` |
| 6 | Record (4-second test take first) | `python record.py 0.25 0 4`, then `python record.py` | `references/production.md` |
| 7 | Audio and the finished file | `python render.py audio`, `python render.py finish` | |
| 8 | Quality checklist, then send the mp4 | contact sheet of the mp4 | `references/troubleshooting.md` |
| 9 | Only if asked: title, description, tags, thumbnail | `youtube-post.txt`, `thumb.py` | `references/publishing.md` |

One video per fresh chat. A 1:45-2:00 video takes 3 to 4 hours; say so, and give short honest progress notes.

## Quality checklist (run it twice: before recording, and before sending)

- No baseplate. Ground, trees, hills and sky fill the frame to the horizon.
- Every object the narration names is on screen and modelled, not labelled. A mansion must be a real mansion.
- Camera never inside or behind a desk, a tree, hair, a porch post or a lamp post. Look at a still of every
  shot, plus mid-move times for shots that travel.
- Faces visible and lit. No back-of-head shots, no near-black close-ups, no blown-out rooms.
- Pops ("+1 YEAR", "9 LEFT") upright, fully inside the frame, never clipped at the top.
- Pictures inside their frames; all on-screen text large, readable, facing the camera.
- Eased pose changes, no snapping; the walk cycle driven by distance, not by the clock.
- Contact sheet of the finished mp4 checked for overlays, outlines and bad frames:
  `ffmpeg -i NAME.mp4 -vf "fps=1/4,scale=180:320,tile=6x10" sheet.jpg`
- You cannot hear the audio. Say so, and ask the user to listen to the voice and music.

## Talking to the user

- Plain language, short sentences. Many users are beginners: never say "renderer" or "shell".
- Ask about things they can judge ("which hero?", "should the ending hurt more?"), never about technique, and
  give one recommendation.
- After criticism: measure and look first, change one thing, then show that same moment again.
- Keep every version. Never overwrite an approved one.

## References

- `references/story.md` - the eight beats, the hook, pacing arithmetic, what the measured winners did
- `references/production.md` - setup, every command in order, the narration speed recipe, recording pitfalls
- `references/directing.md` - shots, camera distances, framing, staging, lighting per mood
- `references/library.md` - the Luau API: `TL.*`, the builders, the named places, moods, arm poses, the cast
- `references/troubleshooting.md` - every known failure and its fix
- `references/publishing.md` - titles, descriptions, tags, thumbnails, the retention log, the safety rules
