# The Luau library (`_G.TL`)

`tools/load.py` runs `lib/core.luau`, `lib/rig.luau`, `lib/director.luau` and then every `lib/places/*.luau`
in name order, so the whole town and all the helpers live in `_G.TL` inside the open place. Read this file
instead of the Luau source; open the source only for something this page does not answer.

Shortcuts every scene starts with: `local V, CF, C3 = TL.V, TL.CF, TL.C3` (= `Vector3.new`, `CFrame.new`,
`Color3.fromRGB`), `TL.FAR` (where hidden things are parked), `TL.M` (= `Enum.Material`).

## Scene contract

`render.py` prepends `local A = {L=..., E=..., w=..., dur=..., amp=...}` and then runs your `scene.luau`,
which must end by setting:

```lua
TL.scene = { dur = A.dur, shots = shots, cast = cast, act = function(t, shot) ... end,
             sky = function(t, shot) return "day" end }
TL.renderFrame(0)
return "scene ok " .. #shots .. " shots, dur " .. A.dur
```

- `A.L[k]` / `A.E[k]`: when script line `k` starts / ends. `A.w.key`: your `NAMED` word times.
- `A.amp`: 30 fps mouth openness from the real voice. Set `TL.amp = A.amp` once, and `talk = true` lip-syncs.
- `act(t, shot)` must place **everything** that is on screen at time `t`, from `t` alone: no state between
  frames, or the recording and the stills will not match. Any actor you do not place is hidden for that frame.

## Camera

| Call | What it does |
|---|---|
| `TL.shot(t0, t1, o)` | a shot. `o.from = {position, look at}`, `o.to = {...}` (eased), `o.fov = 46` or `{a, b}` |
| | `o.ease = "inout"` (default), `"out"`, `"in"`, `"linear"`; `o.punch = time` (fast zoom kick); `o.shake = 1`; `o.roll = radians` |
| `TL.camAt(shot, t)` | the camera's `CFrame` and field of view at `t`: use it to put things in screen space |
| `TL.renderFrame(t)` | one frame: picks the shot, sets the light, calls `act`, moves the camera |

## Actors

`TL.rig(castName, id)` clones a cast member out of `ServerStorage.Cast` and returns a rig `r`.
`r.s` is its size scale, `r.head`, `r.torso`, `r.armL/armR`, `r.legL/legR` its parts.

`TL.act(r, position, lookAt, t, o)` places and poses it, and marks it as used this frame. Options `o`:

- movement: `walk = distance` (drive it with distance travelled, never with `t`), `run = true`,
  `sit = height`, `kneel`, `bow`, `hunch`, `lean`
- arms: `arms = "wave" | "cheer" | "point" | "pointUp" | "facepalm" | "cover" | "cross" | "hips" | "shrug" |
  "hold" | "hug" | "chest" | "reach" | "cane" | "think" | "shy"`, or exactly `armL = {forward, out}`, `armR = {...}`
- head: `headYaw`, `headPitch`, `headRoll`, and `gx`, `gy` for the eyes
- face: `mood = "neutral" | "smile" | "grin" | "laugh" | "sad" | "cry" | "sob" | "happycry" | "shock" |
  "scared" | "angry" | "stern" | "worried" | "smug" | "sneak" | "confused" | "sleepy" | "ashamed" |
  "hopeful" | "love"`, `talk = true` (lip sync) or a number, `shake = 0..1` (body tremble)
- props: `show = { name = true }` turns a prop on for this frame (a `false` here beats the rig's default)

`TL.prop(r, name, attach, {{part, offsetCF}, ...})` attaches a prop group; `attach` is `"head"`, `"handR"`,
`"handL"` or anything else for the torso. `r.show.name = true` makes it visible by default.
`TL.borrowHair(r, "grandma", greyColor)` swaps the hair for another cast member's.

Faces are drawn, not decals: about 18 expressions, blinking, gaze, tears, sweat, blush and wrinkles
(`r.age = 0..1`). They blend over about 0.15 s, so changing mood between frames is smooth by itself.

## Floating words and effects

```lua
TL.pop("id", "9 LEFT", C3(255, 215, 60))      -- once, at the top of the scene
TL.showPop("id", t, t0, worldPosition, dur, scale)
```
Pops always face the camera. Place them in **screen space** so they can never be cut off: take
`TL.camAt(shot, t)`, work out the frame height from the field of view, and offset by a fraction of it
(the template's `pop(id, t, t0, dur, fx, fy, wide)` does exactly this; copy it).

`TL.puff("id", t, t0, position, size, color)` is a deterministic smoke puff.
Particles must be avoided for anything that has to look the same in a still and in the recording.

## Light

`TL.sky(mode)`: `"day"`, `"morning"`, `"sunset"`, `"night"`, `"memory"` (warm, desaturated: flashbacks),
`"indoor"`. Return the mode from `TL.scene.sky(t, shot)` and the frame switches automatically.
`TL.night(true)` also lights the town's windows and lamp posts.

After a cut between outdoor and indoor, live playback stays dim and blue for about a second. `render.py finish`
finds those frames and colour-matches them, so do not try to fix it in the scene.

## Building things

Core: `TL.part(parent, size, cf, color, material, shape)` where shape is `nil`, `"ball"`, `"sphere"` or
`"cyl"`; `TL.wedge`, `TL.folder`, `TL.label(part, text, color, o)`, `TL.sign`, `TL.frame`, `TL.picture`,
`TL.window`, `TL.door`, `TL.building`, `TL.tree`, `TL.bush`, `TL.lamp`, `TL.fence`, `TL.car`, `TL.world`.
Easing: `TL.ease` (smooth both ends), `TL.easeOut`, `TL.ramp`, `TL.mix`.

Builders in `TL.B`: `house`, `mansion`, `bakery`, `pharmacy`, `store`, `bank`, `cityHall`, `library`, `police`,
`fireStation`, `hospital`, `school`, `fountain`, `bench`, `playground`, `schoolBus`, `fireTruck`, `policeCar`,
`ambulance`, `gable`, `hip`, `disk`, `burger`, and the interiors `classroom`, `hallway`, `livingRoom`,
`kitchen`, `bedroom`, `hospitalRoom`, `bakeryInside`, `burgerBarn`, `gym`. `TL.room(parent, cf, w, d, h, o)`
makes a new room shell. `B.house(parent, cf, o)` takes `o.wall`, `o.trim`, `o.roof`, `o.shutter`, `o.door`,
`o.floors`, `o.w`, `o.d`, `o.name`.

## The town, and where everything is

Main Street runs along X at z = 0 (road 24 wide, sidewalks near z = ±16). Cross streets at x = -90 and x = 100.
Maple Lane at z = -160 with family houses at z = -208. Hill Road at z = 130 with three mansions at z = 214.
The park is centred at (10, -66) and is 130 by 84.

`TL.spots`: `bakery_front`, `pharmacy_front`, `store_front`, `bank_front`, `cityhall_front`, `library_front`,
`police_front`, `fire_front`, `hospital_front`, `school_front`, `park`, `parkBenches` (4 benches facing the
fountain), `houses` (10 on Maple Lane), `home` (= `houses[5]`), `mansions` (3).

Interiors stand apart so they never show in an outdoor shot:

| Room | Position |
|---|---|
| classroom | `(1000, 0.1, 0)` |
| hallway | `(1080, 0.1, 0)` |
| burger barn | `(1180, 0.1, 0)` |
| gym | `(1260, 0.1, 0)` |
| living room | `(1000, 0.1, 120)` |
| kitchen | `(1060, 0.1, 120)` |
| bedroom | `(1110, 0.1, 120)` |
| hospital room | `(1000, 0.1, 220)` |
| bakery inside | `(1060, 0.1, 220)` |

Pick a street spot with no lamp post, tree, hydrant or parked car in it: lamps sit every 30 studs at
z = ±14.5, trees where x is a multiple of 60, hydrants at x = -230, -60, 70, 180 (z = 13.5), bins at
x = -160, -20, 140 (z = -15). `(-70, 0.5, -15)` is a clear stretch and is what the template uses.

## The cast

33 characters in `assets/cast/*.json`, built into the place by `tools/cast.py`:

`ben, dad, dad_rain, dex, doctor, doctor_suit, fogg, gary, grandma, holly, ivy, jax, kai, lily, lunchlady,
mayor, mia, milo, mom, mrsclaus, nora, pip, pizza_guy, principal, red, remy, rosa, santa, skye, teacher,
tess, theo, zoe`

Children are about 1.0 tall, `holly` and `pip` 0.85, adults 1.1-1.25. Each file is body colours plus Roblox
shirt, trousers and accessory IDs; edit a copy to make a new character, then run `tools/cast.py newname`.
A recurring hero matters more than variety: pick one and keep them.

## Adding a place

Write `lib/places/<name>.luau` in the same shape as the others (they load in name order, so a file that uses
`TL.B` helpers must sort after `a_props.luau`), build it somewhere unused, record its position in `TL.spots`,
end with `return "<name> ok"`, and run `tools/load.py <name>`. Save the place in Studio afterwards. Never
rebuild a place that already exists.
