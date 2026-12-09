-- EXAMPLE SCENE for the example script.txt: 13 lines, one shot per line.
-- Replace the shots and the acting with your own story; keep the shape of this file.
--
-- render.py prepends, so these are always in sync with the spoken words:
--   local A = { L = {start of each script line}, E = {end of each line}, w = {your NAMED word times},
--               dur = total seconds, amp = {30 fps mouth openness} }
local TL = _G.TL
local V, CF, C3 = TL.V, TL.CF, TL.C3
local Ang = CFrame.Angles
local L, E, W = A.L, A.E, A.w
local M = Enum.Material
local P = TL.part
TL.amp = A.amp                       -- lip sync follows the real voice
TL.stage:ClearAllChildren()          -- props built below
TL.actors:ClearAllChildren()         -- the rigs

---------------------------------------------------------------- cast
-- TL.rig(cast name, id): cast names are the files in the skill's assets/cast/ folder.
local cast = {}
local function R(name, id)
	local r = TL.rig(name, id)
	table.insert(cast, r)
	return r
end
local pip = R("milo", "pip")                     -- the hero, in every video of a channel
local gran = R("grandma")
local mail = R("fogg", "mail")
local kids = { R("lily"), R("dex"), R("zoe"), R("nora"), R("jax"), R("mia") }
local locked = R("kai", "locked")                -- the person whose shoes locked

---------------------------------------------------------------- the rule, worn on the hero (the hook)
-- A lit number on the chest: the viewer sees the rule in frame 0 without being told.
local counters = {}
local function counter(r, label)
	local s = r.s
	local rim = P(TL.stage, V(1.74, 1.06, 0.08) * s, TL.FAR, C3(245, 200, 60), M.Metal)
	local scr = P(TL.stage, V(1.56, 0.9, 0.1) * s, TL.FAR, C3(15, 18, 24))
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud, g.LightInfluence, g.Brightness = 100, 0, 1.3
	g.Parent = scr
	local bg = TL.frame(g, 0.5, 0.5, 1, 1, C3(12, 16, 22))
	local num = Instance.new("TextLabel")
	num.Size = UDim2.fromScale(0.92, 0.62)
	num.Position = UDim2.fromScale(0.04, 0.04)
	num.BackgroundTransparency = 1
	num.TextScaled, num.Font = true, Enum.Font.GothamBlack
	num.Parent = bg
	local cap = Instance.new("TextLabel")
	cap.Size = UDim2.fromScale(0.92, 0.3)
	cap.Position = UDim2.fromScale(0.04, 0.66)
	cap.BackgroundTransparency = 1
	cap.TextScaled, cap.Font, cap.Text = true, Enum.Font.GothamBlack, label
	cap.TextColor3 = C3(150, 160, 175)
	cap.Parent = bg
	TL.prop(r, "counter", "torso", { { rim, CF(0, 0.22 * s, -0.53 * s) }, { scr, CF(0, 0.22 * s, -0.565 * s) } })
	r.show.counter = true
	counters[r] = { n = num, bg = bg, last = nil, at = -9 }
end
for _, r in cast do counter(r, "STEPS") end

local function steps(r, n, t)
	local c = counters[r]
	n = math.max(0, math.floor(n + 0.5))
	if c.last ~= n then c.at = (c.last and t) or -9; c.last = n end
	local flash = math.abs(t - c.at) < 0.16
	c.n.Text = tostring(n)
	c.n.TextColor3 = (n == 0 or flash) and C3(255, 255, 255) or C3(255, 215, 70)
	c.bg.BackgroundColor3 = n == 0 and C3(205, 30, 30) or C3(12, 16, 22)
end

---------------------------------------------------------------- props
-- A prop model: build it once, then move it where it is needed and hide it everywhere else.
local function model(build)
	local m = Instance.new("Model")
	m.Parent = TL.stage
	build(m)
	local parts = {}
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then parts[p] = p.CFrame end
	end
	for p in parts do p.CFrame = TL.FAR end
	return parts
end
local function moveModel(parts, cf)
	for p, c0 in parts do p.CFrame = cf and cf * c0 or TL.FAR end
end

local board = model(function(m)                 -- the skateboard: the loophole, made visible
	P(m, V(1.6, 0.25, 4.4), CF(0, 1.1, 0), C3(200, 60, 70), M.WoodPlanks)
	for _, z in { -1.5, 1.5 } do
		P(m, V(1.9, 0.5, 0.5), CF(0, 0.75, z), C3(230, 230, 60), M.Metal)
		for _, x in { -0.95, 0.95 } do
			P(m, V(0.5, 0.7, 0.7), CF(x, 0.6, z) * Ang(0, 0, math.pi / 2), C3(240, 240, 245), M.Plastic, "cyl")
		end
	end
end)
local letters = model(function(m)
	for i = 0, 5 do
		P(m, V(1.6, 0.12, 1.1), CF((i % 3) * 1.1 - 1.1, 3 + i * 0.6, i * 0.8) * Ang(0.2 * i, 0.4 * i, 0),
			C3(250, 246, 235))
	end
end)
local sign = model(function(m)
	P(m, V(0.4, 5, 0.4), CF(0, 2.5, 0), C3(90, 62, 40), M.Wood)
	local p = P(m, V(7, 2.4, 0.3), CF(0, 5.6, 0), C3(250, 245, 225))
	TL.label(p, "ONLY YOUR OWN\nSTEPS COUNT", C3(190, 30, 40), { face = Enum.NormalId.Back, pps = 70 })
end)

---------------------------------------------------------------- pops (big readable words, in screen space)
local popList = {
	rule = { "100 STEPS A DAY", C3(255, 215, 60) },
	zero = { "LOCKED!", C3(255, 70, 60) },
	only = { "ONLY YOUR OWN", C3(110, 255, 150) },
	pip = { "PIP, 9", C3(255, 215, 60) },
	four = { "4 LEFT", C3(255, 215, 60) },
	idea = { "IDEA!", C3(255, 235, 90) },
	roll = { "ROLLING!", C3(110, 255, 150) },
}
for id, d in popList do TL.pop(id, d[1], d[2]) end
local curShot
-- fx, fy: where on the screen (0..1 from the top left), so a pop can never fall outside the frame
local function pop(id, t, t0, dur, fx, fy, wide)
	local k = t - t0
	if k < 0 or k > dur then return end
	local cf, fov = TL.camAt(curShot, t)
	local d = 5
	local fh = 2 * d * math.tan(math.rad(fov) / 2)
	local fw = fh * 9 / 16
	local p = (cf * CF((fx - 0.5) * fw, (0.5 - fy) * fh, -d)).Position
	TL.showPop(id, t, t0, p - V(0, k * 0.8 - math.min(k, 1) * fh * 0.025, 0), dur, wide * fw / 7)
end

---------------------------------------------------------------- places
-- Main Street runs along X at z = 0; the south sidewalk is near z = -15. TL.spots has named places
-- (home, houses, park, parkBenches, school_front, bakery_front, ...). Interiors stand apart at x >= 1000.
local m0 = V(-70, 0.5, -15)                      -- our stretch of sidewalk: no lamp post, no tree, no car
local SCHOOL = TL.spots.school_front.Position + V(0, 0, 3)
local KI = V(1060, 0.1, 120)                     -- the kitchen interior
local TB = CF(KI) * CF(-1, 0, 4)                 -- its table
local function seat(k) return (TB * Ang(0, ({ 0, 2.1, 4.2 })[k], 0) * CF(0, 0, 4.4)).Position end

local function walk(r, t, ta, tb, a, b, o)
	o = o or {}
	local u = TL.ease((t - ta) / (tb - ta))
	local p = a:Lerp(b, u)
	local moving = t > ta and t < tb
	o.walk = moving and (b - a).Magnitude * u * 1.25 or nil   -- the walk cycle follows the distance, never the clock
	TL.act(r, p, o.look or (b + (b - a).Unit * 5), t, o)
end

---------------------------------------------------------------- shots: one per script line
-- add(id, from line, to line, camera). from/to = {position, what it looks at}; the camera eases between them.
-- Keep the camera above head height, 6-12 studs away, and never inside a wall, a tree or a person.
local shots, ids = {}, {}
local function add(id, t0, t1, o)
	table.insert(shots, TL.shot(t0, t1, o))
	ids[#shots] = id
end
add("hook", 0, L[2], { from = { m0 + V(0.4, 4.6, -9.4), m0 + V(0, 3.8, 0) },
	to = { m0 + V(-0.2, 4.4, -10), m0 + V(0, 3.9, -0.8) }, fov = 46 })
add("chest", L[2], L[3], { from = { m0 + V(0.2, 4.2, -8.2), m0 + V(0, 3.6, -0.8) },
	to = { m0 + V(0, 3.8, -5.4), m0 + V(0, 3.65, -0.8) }, fov = 44 })
add("locked", L[3], L[4], { from = { m0 + V(13, 5.2, -9), m0 + V(13, 3.8, 0) },
	to = { m0 + V(13, 4.6, -6), m0 + V(13, 3.9, 0) }, fov = 46, punch = W.zero3 })
add("mail", L[4], L[5], { from = { m0 + V(-9, 6, -12), m0 + V(-7, 4, 0) },
	to = { m0 + V(-7.5, 5.6, -10), m0 + V(-7, 4, 0) }, fov = 56 })
add("school", L[5], L[6], { from = { SCHOOL + V(4, 6.4, -14), SCHOOL + V(0, 4, 2) },
	to = { SCHOOL + V(2, 6, -11.5), SCHOOL + V(0, 4, 2) }, fov = 58 })
add("bus", L[6], L[7], { from = { m0 + V(22, 6.6, -13), m0 + V(20, 4, 2) },
	to = { m0 + V(20.5, 6.2, -11), m0 + V(20, 4, 2) }, fov = 58 })
add("only", L[7], L[8], { from = { m0 + V(4, 5.4, -9), m0 + V(1.5, 4.4, 0) },
	to = { m0 + V(3, 5.2, -7.6), m0 + V(1.5, 4.4, 0) }, fov = 48 })
add("pip", L[8], L[9], { from = { m0 + V(2.4, 5, -9.5), m0 + V(0, 4.1, 0) },
	to = { m0 + V(1.8, 4.9, -8.6), m0 + V(0, 4.2, 0) }, fov = 46 })
add("count", L[9], L[10], { from = { m0 + V(0.2, 4.4, -7), m0 + V(0, 3.7, 0) },
	to = { m0 + V(0, 3.9, -4.4), m0 + V(0, 3.7, 0) }, fov = 44 })
add("sit", L[10], L[11], { from = { m0 + V(-3, 4.4, -8.6), m0 + V(0, 2.6, 0) },
	to = { m0 + V(-2, 4.2, -7), m0 + V(0, 2.4, 0) }, fov = 50, punch = W.skate10 })
add("roll", L[11], L[12], { from = { m0 + V(-6, 5.6, -12), m0 + V(2, 3, 0) },
	to = { m0 + V(-2, 5.2, -10.5), m0 + V(6, 3, 0) }, fov = 56 })
add("town", L[12], L[13], { from = { m0 + V(6, 8.4, -18), m0 + V(2, 3.6, 2) },
	to = { m0 + V(3, 7.8, -15), m0 + V(2, 3.6, 2) }, fov = 60 })
add("end", L[13], A.dur + 1, { from = { KI + V(-5, 6.2, -1.2), KI + V(-1, 4.9, 8.4) },
	to = { KI + V(-4.2, 6, -0.4), KI + V(-1, 4.9, 8.4) }, fov = 50 })

---------------------------------------------------------------- acting
-- The hero's number: it only ever goes down, and only on the words that say so.
local function pipN(t)
	if t >= W.three9 then return 3 end
	if t >= W.four8 then return 4 end
	return 100
end

local function townsfolk(t, n, mood)
	for k, r in kids do
		if k <= (n or #kids) then
			local x = ({ -16, 15, -11, 9, -21, 20 })[k]
			TL.act(r, m0 + V(x, 0, 2.6 + k * 0.7), m0 + V(x * 0.3, 0, -8), t, { mood = mood or "neutral" })
			steps(r, ({ 64, 31, 77, 88, 40, 19 })[k], t)
		end
	end
end

local function act(t, sh)
	local i
	for k, s in shots do if s == sh then i = ids[k] end end
	curShot = sh
	for id in popList do TL.showPop(id, t, -99, V(), 1) end      -- every pop off, then the ones this shot wants
	for _, mdl in { board, letters, sign } do moveModel(mdl, nil) end

	if i == "hook" or i == "chest" then
		local p = i == "hook" and m0 + V(0, 0, 0.6 - math.min(t, 3) * 0.4) or m0 + V(0, 0, -0.8)
		TL.act(pip, p, p + V(0.3, 0, -8), t, { walk = i == "hook" and t * 6 or nil, mood = "smile", talk = true })
		steps(pip, 100, t)
		townsfolk(t, 2)
		if i == "hook" then pop("rule", t, W.hundred1, 2.4, 0.5, 0.2, 0.9) end
	elseif i == "locked" then
		local p = m0 + V(13, 0, 0)
		TL.act(locked, p, p + V(-0.4, 0, -8), t, { mood = t >= W.zero3 and "shock" or "worried", arms = "hips" })
		steps(locked, 0, t)
		TL.act(kids[1], p + V(3.2, 0, 1.4), p + V(-1, 0, 0), t, { mood = "worried" })
		steps(kids[1], 31, t)
		pop("zero", t, W.zero3, 1.8, 0.5, 0.22, 0.6)
	elseif i == "mail" then
		local mp = m0 + V(-7, 0, 1)
		TL.act(mail, mp, mp + V(0.4, 0, -9), t, { mood = "grin", talk = true, armR = { 2.6 + math.sin(t * 9) * 0.5, 0.4 } })
		steps(mail, 2, t)
		moveModel(letters, CF(mp + V(1.2, 1.4, -2.4)) * Ang(0, math.sin(t * 2) * 0.3, 0))
	elseif i == "school" then
		for k, r in kids do
			local a = (k - 3.5) * 0.5
			TL.act(r, SCHOOL + V(a * 2.2, 0, 2 + (k % 2) * 1.2), SCHOOL + V(0, 0, -8), t,
				{ mood = k % 2 == 0 and "worried" or "smile", arms = "cross" })
			steps(r, ({ 64, 31, 77, 88, 40, 19 })[k], t)
		end
	elseif i == "bus" then
		for k, r in kids do
			if k <= 4 then
				TL.act(r, m0 + V(18 + k * 1.6, 0, 2.2), m0 + V(20, 0, -8), t,
					{ mood = "shock", talk = true, armR = { 2.9, 0.2 } })
				steps(r, ({ 64, 31, 77, 88 })[k], t)
			end
		end
	elseif i == "only" then
		moveModel(sign, CF(m0 + V(1.5, 0, 1.6)) * Ang(0, math.pi, 0))
		TL.act(pip, m0 + V(-1.4, 0, -2), m0 + V(1.5, 3, 0), t, { mood = "confused", arms = "think" })
		steps(pip, 100, t)
		pop("only", t, L[7] + 0.2, 1.8, 0.5, 0.78, 0.8)
	elseif i == "pip" then
		TL.act(pip, m0, m0 + V(0.6, 0, -8), t, { mood = "grin", talk = true, armR = { 2.8, 0.4 } })
		steps(pip, pipN(t), t)
		townsfolk(t, 2)
		pop("pip", t, L[8] + 0.1, 1.6, 0.5, 0.18, 0.5)
		pop("four", t, W.four8, 1.5, 0.72, 0.3, 0.45)
	elseif i == "count" then
		TL.act(pip, m0, m0 + V(0.2, 0, -8), t, { mood = "worried", arms = "chest" })
		steps(pip, pipN(t), t)
	elseif i == "sit" then
		-- sitting on the board: the hero stops walking, so the counter stops
		local u = math.clamp((t - W.skate10) / 0.6, 0, 1)
		moveModel(board, CF(m0 + V(0, 0, -0.4)) * Ang(0, math.pi / 2, 0))
		TL.act(pip, m0 + V(0, 0, -0.4), m0 + V(0.4, 0, -8), t,
			{ sit = TL.mix(2.0 * pip.s, 1.25, u), mood = u > 0.4 and "grin" or "hopeful" })
		steps(pip, 3, t)
		pop("idea", t, W.skate10 + 0.1, 1.5, 0.5, 0.2, 0.5)
	elseif i == "roll" or i == "town" then
		local rolling = i == "town"
		local x = TL.mix(-1, 9, TL.ease((t - sh.t0) / math.max(0.6, sh.t1 - sh.t0)))
		moveModel(board, CF(m0 + V(x, 0, -0.4)) * Ang(0, math.pi / 2, 0))
		TL.act(pip, m0 + V(x, 0, -0.4), m0 + V(x + 6, 0, -1), t, { sit = 1.25, mood = "laugh", shake = 0.2 })
		steps(pip, 3, t)
		if rolling then
			for k, r in kids do
				local kx = ({ -14, -6, 4, 12, -20, 18 })[k]
				TL.act(r, m0 + V(kx, 0, 3.4), m0 + V(kx + 6, 0, 2.6), t, { sit = 1.25, mood = "laugh", shake = 0.2 })
				steps(r, ({ 64, 31, 77, 88, 40, 19 })[k], t)
			end
			TL.act(mail, m0 + V(-2, 0, 5.4), m0 + V(6, 0, 5), t, { sit = 1.25, mood = "grin", shake = 0.3 })
			steps(mail, 2, t)
			pop("roll", t, W.rolling12, 1.8, 0.5, 0.18, 0.8)
		else
			townsfolk(t, 3, "shock")
		end
	else -- "end": grandma's kitchen
		TL.act(gran, seat(1), TB.Position, t, { sit = 2.4, mood = "smile", talk = true })
		steps(gran, 7, t)
		TL.act(pip, seat(2), TB.Position, t, { sit = 2.4, mood = "grin", arms = "chest" })
		steps(pip, 4, t)
		pop("four", t, L[13] + 0.6, 1.8, 0.5, 0.18, 0.5)
	end
end

---------------------------------------------------------------- light per shot
local function skyFor(i)
	if i == "count" or i == "sit" then return "sunset" end
	if i == "end" then return "indoor" end
	return "day"
end

TL.scene = {
	dur = A.dur,
	shots = shots,
	cast = cast,
	act = act,
	sky = function(t, sh)
		local i
		for k, s in shots do if s == sh then i = ids[k] end end
		return skyFor(i)
	end,
}
TL.renderFrame(0)
return "scene ok " .. #shots .. " shots, dur " .. A.dur
