# Directing: shots, framing, staging, light

One shot per script line. The camera is a player's camera: wide lens, above head height, moving a little.

## Shot sizes and distances

| What the line does | Shot | Camera distance | Field of view |
|---|---|---|---|
| the hook, the hero and the rule | close, hero fills the lower half | 8-10 studs | 44-48 |
| a feeling on one face | close | 5-7 studs | 40-44 |
| two people reacting to each other | medium | 8-11 studs | 46-52 |
| a gag that needs its place | wide | 12-18 studs | 54-62 |
| the whole town changing | very wide, higher up | 15-22 studs, 8-12 up | 56-62 |

Every shot moves a little: `from` and `to` about 1.5-3 studs apart, pushing in for tension, pulling out for a
reveal. A still camera looks dead in a Short. Eye height is about 4.2-5.2 studs for a child, 5-6 for an adult.

**The first two shots carry the video.** Measured retention (see `references/story.md`) shows the first
~12 seconds lose the most viewers on every video made so far. So the opening shot is already close on the hero
with the rule readable (the counter, object or sign fills the lower half), already moving, and it changes
angle by about the 3-second mark — no slow single push on a wide establishing shot. Spend your best framing
here, not on the climax.

- `punch = word time` on the shot for the moment a number drops or a shock lands.
- Cut on the word, not between sentences: a shot ends at `A.L[k]` of the next line.
- Never cut twice inside one sentence, and never hold one angle longer than three seconds.

## Keeping the camera out of things

This is the most common failure. The camera ends up inside a tree, a desk, a wall, somebody's hair, or behind
a porch post, and nobody notices until the finished video.

- Render a still of **every** shot (`python render.py stills`), plus a mid-move time for any shot that travels
  far. Look at each one. That is the step that catches it.
- Street shots: stand the camera on the road side, looking at the sidewalk. Indoors, put the camera in the
  open side of the room, never in a corner, never behind furniture.
- Interiors are 14-20 studs high, so a camera 6 up is safe; outdoors do not go above 12 unless it is the
  town-wide shot.

## Staging

- **Face the camera.** A character's `lookAt` should be roughly 4-8 studs behind the camera, not at the camera:
  that gives a three-quarter face, which reads better than a straight-on one and far better than a profile.
  No back-of-head shots, ever.
- **Fill the background with its own people.** A street has townsfolk, a school has children, a park has the
  people who sit in it. An empty place looks unfinished. Two or three extras are enough per shot.
- **Stage the sentence boldly.** Bigger, funnier, stranger, within what the line actually says. Never add
  story the script does not have: random extras, effects and cuts made earlier test videos worse.
- **Show, do not label.** If the line says mansion, build a mansion. A sign saying "MANSION" is a failure.
  Signs are for jokes and for the rule.
- **One prop carries the rule**: a counter on the chest, a number on a shoe, a glowing object. It is on screen
  in almost every shot, and the viewer can read the story from it alone.

## Movement

- `walk = distance travelled` (the template's `walk()` helper does it), never `walk = t`: the legs then match
  the speed instead of sliding.
- Poses change by easing between frames, and faces blend over about 0.15 s, so never snap a pose: move the
  target and let the rig get there.
- Sitting down, falling and tipping: interpolate over 0.4-0.6 s with `TL.ease`, and use `shake` for laughing
  or crying rather than moving limbs by hand.

## Pops (the big words on screen)

- 1-3 words, in capitals. They name the rule, a number or a reaction: "100 STEPS A DAY", "9 LEFT", "FREE!"
- Place them in screen space (see `references/library.md`), at `fy` 0.18-0.32 for the top or 0.7-0.8 for the
  bottom, so they never get clipped and never sit under the captions (captions live at 0.71 of the height).
- One pop at a time, 1.3-2.4 seconds. More than that and the frame turns into noise.
- Stills do **not** show pops: only the recording does. Record a 4-second test take around a pop to check it.

## Light

`"day"` for most of it. `"sunset"` as the deadline approaches. `"memory"` for a flashback: warm and
desaturated, so the viewer knows at once it is the past. `"indoor"` for rooms. `"night"` also lights the
town's windows and lamps.

Do not light a shot darker for drama. Dark close-ups were the single most common reason a shot had to be
re-rendered: the face stops reading and the video loses the viewer.
