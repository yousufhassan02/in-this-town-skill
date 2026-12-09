-- Real R6 cast rigs (ServerStorage.Cast, built by build/cast.py) driven frame by frame in Edit mode:
-- all parts anchored, limbs placed from R6 joint geometry, accessories follow head/torso, drawn face card with
-- ~18 blended expressions, blinking, gaze, tears/sweat/blush/wrinkles and amplitude lip sync.
local TL = _G.TL
local V, CF, C3 = TL.V, TL.CF, TL.C3
local INK = C3(28, 22, 20)
local actors = TL.root:FindFirstChild("Actors") or Instance.new("Folder", TL.root); actors.Name = "Actors"
TL.actors = actors

---------------------------------------------------------------- expressions
-- eh eye height, ew eye width, bro brow angle (+ angry, - sad), by brow y, mouth kind, mw/mh mouth size, my mouth y,
-- teeth, tears, blush, sweat, gx/gy gaze, lid (upper lid droop 0..1)
local base = { eh = 0.2, ew = 0.12, bro = 0, by = 0.2, mouth = "line", mw = 0.26, mh = 0.05, my = 0.74, teeth = 0, tears = 0, blush = 0, sweat = 0, gx = 0, gy = 0, lid = 0 }
local moods = {
	neutral = {},
	smile = { mouth = "smile", mw = 0.34, mh = 0.13 },
	grin = { mouth = "smile", mw = 0.42, mh = 0.18, teeth = 1, eh = 0.16 },
	laugh = { mouth = "smile", mw = 0.42, mh = 0.24, teeth = 1, eh = 0.04, bro = -4, by = 0.17 },
	sad = { bro = -18, mouth = "frown", mw = 0.24, mh = 0.08, gy = 0.03, lid = 0.25 },
	cry = { bro = -24, mouth = "frown", mw = 0.3, mh = 0.12, tears = 1, eh = 0.12, gy = 0.03 },
	sob = { bro = -26, mouth = "open", mw = 0.3, mh = 0.16, tears = 1, eh = 0.05, by = 0.18 },
	happycry = { bro = -14, mouth = "smile", mw = 0.36, mh = 0.16, tears = 1, eh = 0.08 },
	shock = { eh = 0.27, ew = 0.15, by = 0.1, mouth = "open", mw = 0.2, mh = 0.22 },
	scared = { eh = 0.25, ew = 0.13, bro = -20, by = 0.12, mouth = "open", mw = 0.28, mh = 0.08, sweat = 1, gx = -0.03 },
	angry = { bro = 26, by = 0.24, mouth = "frown", mw = 0.3, mh = 0.07, eh = 0.15, lid = 0.3 },
	stern = { bro = 16, by = 0.23, mouth = "line", mw = 0.28 },
	worried = { bro = -22, by = 0.16, mouth = "line", mw = 0.2, mh = 0.045, sweat = 0.6, gx = 0.03 },
	smug = { bro = 10, mouth = "smile", mw = 0.3, mh = 0.08, lid = 0.45, gx = 0.03 },
	sneak = { bro = 14, mouth = "smile", mw = 0.22, mh = 0.06, lid = 0.55, gx = 0.05 },
	confused = { bro = -10, by = 0.17, mouth = "line", mw = 0.18, mh = 0.05, gx = 0.03, gy = -0.02 },
	sleepy = { lid = 0.75, mouth = "line", mw = 0.16 },
	ashamed = { bro = -16, mouth = "frown", mw = 0.18, mh = 0.06, blush = 1, gy = 0.05, lid = 0.4 },
	hopeful = { bro = -8, by = 0.17, mouth = "smile", mw = 0.28, mh = 0.09, gy = -0.02, eh = 0.22 },
	love = { mouth = "smile", mw = 0.34, mh = 0.14, blush = 1, eh = 0.12 },
}
for name, m in moods do for k, v in base do if m[k] == nil then m[k] = v end end end
TL.moods = moods

-- lip sync: TL.amp = {30 fps values 0..1} set by the scene; TL.ampAt(t)
function TL.ampAt(t)
	local a = TL.amp; if not a then return 0.5 + 0.5 * math.sin(t * 22) end
	local f = t * 30 + 1; local i = math.floor(f)
	local x, y = a[i] or 0, a[i + 1] or 0
	return x + (y - x) * (f - i)
end

---------------------------------------------------------------- rig
local function gui(p, pps)
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps; g.LightInfluence = 0.35; g.Parent = p
	return g
end

function TL.rig(name, id, o)
	o = o or {}
	id = id or name
	local src = game.ServerStorage.Cast:FindFirstChild(name)
	assert(src, "no cast member " .. name)
	local old = actors:FindFirstChild(id); if old then old:Destroy() end
	local m = src:Clone(); m.Name = id; m.Parent = actors
	local hum = m:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	local r = { m = m, id = id, name = name, fs = nil, lastT = nil, blink = (#id * 0.77) % 3.3, extra = {}, show = {} }
	r.torso, r.head = m.Torso, m.Head
	r.armL, r.armR, r.legL, r.legR = m["Left Arm"], m["Right Arm"], m["Left Leg"], m["Right Leg"]
	r.hrp = m:FindFirstChild("HumanoidRootPart")
	r.s = r.torso.Size.Y / 2
	local s = r.s
	-- accessories: place each handle from its attachment matched to the rig part's attachment of the same name
	r.acc = {}
	for _, a in m:GetChildren() do
		if a:IsA("Accessory") then table.insert(r.acc, TL.accOffset(m, a.Handle, 1)) end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("JointInstance") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CastShadow = true end
	end
	if r.hrp then r.hrp.Transparency = 1 end
	r.headRest = r.torso.CFrame:Inverse() * r.head.CFrame
	-- face card replaces the decal face
	local dec = r.head:FindFirstChild("face"); if dec then dec:Destroy() end
	local card = TL.part(m, V(1.02, 0.92, 0.05) * s, r.head.CFrame, r.head.Color); card.Name = "FaceCard"; card.Transparency = 1; card.CastShadow = false
	r.card = card
	local g = gui(card, 220 / s)
	local F = TL.frame
	r.f = {}
	local f = r.f
	local skin = r.head.Color
	local wc = skin:Lerp(C3(40, 25, 20), 0.35)
	f.wr = { F(g, 0.5, 0.06, 0.34, 0.022, wc, 0.5, 0), F(g, 0.5, 0.11, 0.26, 0.022, wc, 0.5, 0), F(g, 0.14, 0.44, 0.07, 0.018, wc, 0.5, 70), F(g, 0.86, 0.44, 0.07, 0.018, wc, 0.5, -70),
		F(g, 0.27, 0.7, 0.09, 0.02, wc, 0.5, 55), F(g, 0.73, 0.7, 0.09, 0.02, wc, 0.5, -55) } -- wrinkles: forehead, crow's feet, smile lines
	f.blushL = F(g, 0.17, 0.6, 0.16, 0.08, C3(240, 130, 140), 0.5); f.blushR = F(g, 0.83, 0.6, 0.16, 0.08, C3(240, 130, 140), 0.5)
	f.eyeL = F(g, 0.31, 0.44, 0.12, 0.2, INK, 0.5); f.eyeR = F(g, 0.69, 0.44, 0.12, 0.2, INK, 0.5)
	f.shineL = F(f.eyeL, 0.36, 0.3, 0.38, 0.28, C3(255, 255, 255), 0.5); f.shineR = F(f.eyeR, 0.36, 0.3, 0.38, 0.28, C3(255, 255, 255), 0.5)
	f.lidL = F(g, 0.31, 0.32, 0.18, 0.12, skin); f.lidR = F(g, 0.69, 0.32, 0.18, 0.12, skin) -- skin-colored lids slide down over the eyes
	f.browL = F(g, 0.31, 0.2, 0.2, 0.045, o.brow or INK, 0.5); f.browR = F(g, 0.69, 0.2, 0.2, 0.045, o.brow or INK, 0.5)
	-- mouth: a clipping window over an ellipse; which half shows decides smile/frown, whole = open
	f.mwin = F(g, 0.5, 0.74, 0.3, 0.1, skin); f.mwin.BackgroundTransparency = 1; f.mwin.ClipsDescendants = true
	f.mouth = F(f.mwin, 0.5, 0.5, 1, 1, INK, 0.5)
	f.teeth = F(f.mouth, 0.5, 0.12, 0.8, 0.26, C3(250, 250, 250), 0.3)
	f.tongue = F(f.mouth, 0.5, 0.86, 0.6, 0.34, C3(220, 90, 100), 0.5)
	f.tearL = F(g, 0.27, 0.64, 0.07, 0.15, C3(110, 195, 255), 0.5); f.tearR = F(g, 0.73, 0.64, 0.07, 0.15, C3(110, 195, 255), 0.5)
	f.sweat = F(g, 0.9, 0.22, 0.08, 0.14, C3(150, 215, 255), 0.5)
	for _, x in f.wr do x.BackgroundTransparency = 1 end
	r.age = 0
	return r
end

-- offset of an accessory handle relative to the rig part it belongs on (k = size ratio when borrowed from another rig)
function TL.accOffset(m, h, k)
	local ha = h:FindFirstChildWhichIsA("Attachment")
	if ha then
		for _, pn in { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" } do
			local part = m:FindFirstChild(pn)
			local pa = part and part:FindFirstChild(ha.Name)
			if pa and pa:IsA("Attachment") then
				local hc = CF(ha.CFrame.Position * k) * ha.CFrame.Rotation
				return { h = h, part = part, off = pa.CFrame * hc:Inverse() }
			end
		end
	end
	return { h = h, part = m.Head, off = CF(0, 0.6 * (m.Torso.Size.Y / 2), 0) }
end

local function lerpTable(a, b, k)
	for key, v in b do if type(v) == "number" then a[key] = a[key] + (v - a[key]) * k end end
	a.mouth = b.mouth
end

-- mood can be a name or {name, weight, name2} blend; o.talk = true uses TL.ampAt(t) (or a number for amplitude)
function TL.face(r, mood, t, o)
	o = o or {}
	local target = table.clone(moods[mood or "neutral"] or moods.neutral)
	if o.gx then target.gx = o.gx end
	if o.gy then target.gy = o.gy end
	if not r.fs or not r.lastT or math.abs(t - r.lastT) > 0.4 then r.fs = table.clone(target)
	else lerpTable(r.fs, target, 1 - math.exp(-math.abs(t - r.lastT) * 14)) end -- ~0.15 s expression blend
	r.lastT = t
	local s = r.fs
	local f = r.f
	local eh, mw, mh, kind = s.eh, s.mw, s.mh, s.mouth
	if o.talk then
		local a = type(o.talk) == "number" and o.talk or TL.ampAt(t)
		a = math.clamp(a, 0, 1)
		if kind == "smile" then mh = math.max(mh, 0.07 + a * 0.16); kind = "smileopen"
		else kind = "open"; mw = math.max(0.2, mw * 0.85) + a * 0.05; mh = 0.035 + a * 0.19 end
	end
	local bk = (t + r.blink) % 3.3
	if bk < 0.13 and (mood ~= "shock") then eh = math.min(eh, 0.025) end
	f.eyeL.Size = UDim2.fromScale(s.ew, eh); f.eyeR.Size = UDim2.fromScale(s.ew, eh)
	f.eyeL.Position = UDim2.fromScale(0.31 + s.gx, 0.44 + s.gy); f.eyeR.Position = UDim2.fromScale(0.69 + s.gx, 0.44 + s.gy)
	f.shineL.Visible, f.shineR.Visible = eh > 0.08, eh > 0.08
	local lidH = 0.06 + s.lid * eh * 0.9
	f.lidL.Size = UDim2.fromScale(0.2, lidH * 2); f.lidR.Size = UDim2.fromScale(0.2, lidH * 2)
	f.lidL.Position = UDim2.fromScale(0.31 + s.gx, 0.44 + s.gy - eh / 2 - 0.06 + lidH * 0.0); f.lidR.Position = f.lidL.Position + UDim2.fromScale(0.38, 0)
	f.lidL.Rotation, f.lidR.Rotation = -s.bro * 0.5, s.bro * 0.5
	f.lidL.Visible, f.lidR.Visible = s.lid > 0.02, s.lid > 0.02
	f.browL.Rotation, f.browR.Rotation = s.bro, -s.bro
	f.browL.Position, f.browR.Position = UDim2.fromScale(0.31, s.by), UDim2.fromScale(0.69, s.by)
	-- mouth
	local win = f.mwin
	if kind == "smile" or kind == "smileopen" then
		win.Size = UDim2.fromScale(mw, mh); win.Position = UDim2.fromScale(0.5, s.my - 0.02 + mh / 2)
		f.mouth.Size = UDim2.fromScale(1, 2); f.mouth.Position = UDim2.fromScale(0.5, 0)
		f.teeth.Visible = s.teeth > 0.5 or kind == "smileopen"; f.teeth.Size = UDim2.fromScale(0.8, 0.14); f.teeth.Position = UDim2.fromScale(0.5, 0.57)
		f.tongue.Visible = mh > 0.15; f.tongue.Position = UDim2.fromScale(0.5, 0.9); f.tongue.Size = UDim2.fromScale(0.5, 0.18)
	elseif kind == "frown" then
		win.Size = UDim2.fromScale(mw, mh); win.Position = UDim2.fromScale(0.5, s.my + 0.02 - mh / 2)
		f.mouth.Size = UDim2.fromScale(1, 2); f.mouth.Position = UDim2.fromScale(0.5, 1)
		f.teeth.Visible = false; f.tongue.Visible = false
	elseif kind == "open" then
		win.Size = UDim2.fromScale(mw, mh); win.Position = UDim2.fromScale(0.5, s.my)
		f.mouth.Size = UDim2.fromScale(1, 1); f.mouth.Position = UDim2.fromScale(0.5, 0.5)
		f.teeth.Visible = mh > 0.09; f.teeth.Size = UDim2.fromScale(0.7, 0.2); f.teeth.Position = UDim2.fromScale(0.5, 0.1)
		f.tongue.Visible = mh > 0.12; f.tongue.Size = UDim2.fromScale(0.6, 0.32); f.tongue.Position = UDim2.fromScale(0.5, 0.86)
	else -- line
		win.Size = UDim2.fromScale(mw, 0.045); win.Position = UDim2.fromScale(0.5, s.my)
		f.mouth.Size = UDim2.fromScale(1, 1); f.mouth.Position = UDim2.fromScale(0.5, 0.5)
		f.teeth.Visible = false; f.tongue.Visible = false
	end
	f.blushL.BackgroundTransparency = 1 - s.blush * 0.75; f.blushR.BackgroundTransparency = f.blushL.BackgroundTransparency
	local tv = s.tears > 0.5
	f.tearL.Visible, f.tearR.Visible = tv, tv
	if tv then local d = (t * 0.9) % 1; f.tearL.Position = UDim2.fromScale(0.27, 0.56 + d * 0.36); f.tearR.Position = UDim2.fromScale(0.73, 0.56 + ((d + 0.45) % 1) * 0.36)
		f.tearL.BackgroundTransparency = d * 0.6; f.tearR.BackgroundTransparency = ((d + 0.45) % 1) * 0.6 end
	f.sweat.Visible = s.sweat > 0.5
	if s.sweat > 0.5 then f.sweat.Position = UDim2.fromScale(0.9, 0.2 + (t * 0.25) % 0.25) end
	for _, w in f.wr do w.BackgroundTransparency = 1 - r.age * 0.8 end
end

---------------------------------------------------------------- body
-- arm presets: {fwd, out} per arm, may depend on t
local A = {}
function A.wave(t) return nil, { 2.9, 0.35 + math.sin(t * 9) * 0.35 } end
function A.cheer(t) local b = math.sin(t * 8) * 0.15; return { 2.9, -0.3 + b }, { 2.9, 0.3 - b } end
function A.point() return nil, { 1.57, 0 } end
function A.pointUp() return nil, { 2.9, 0.1 } end
function A.facepalm() return nil, { 2.2, -0.75 } end
function A.cover() return { 2.25, 0.6 }, { 2.25, -0.6 } end -- hands over face (crying)
function A.cross() return { 1.2, 0.95 }, { 1.2, -0.95 } end
function A.hips() return { 0.2, 0.75 }, { 0.2, 0.75 } end
function A.shrug() return { 0.6, 0.5 }, { 0.6, 0.5 } end
function A.hold() return { 1.1, -0.25 }, { 1.1, -0.25 } end -- holding something in front
function A.hug() return { 1.5, -0.55 }, { 1.5, -0.55 } end
function A.chest() return nil, { 1.2, -0.9 } end -- hand on heart
function A.reach() return nil, { 1.45, 0.1 } end
function A.cane() return { 0.5, 0.05 }, nil end
function A.think() return nil, { 2.5, -0.55 } end -- hand to chin
function A.shy() return { 0.35, -0.3 }, { 0.35, -0.3 } end -- hands together in front
TL.arms = A

-- o: walk (true or phase number), run, sit (seat height above ground), kneel, bow, hunch, lean,
--    arms (preset name), armL/armR {fwd,out}, headYaw, headPitch, headRoll, mood, talk, gx, gy, shake (0..1 body tremble)
function TL.pose(r, pos, look, t, o)
	o = o or {}
	local s = r.s
	local flat = Vector3.new(look.X, pos.Y, look.Z)
	if (flat - pos).Magnitude < 0.01 then flat = pos + V(0, 0, -1) end
	local base = CFrame.lookAt(pos, flat)
	local ph = type(o.walk) == "number" and o.walk or t * (o.run and 13 or 8.5)
	local walking = o.walk ~= nil and o.walk ~= false
	local amp = o.run and 1 or (o.old and 0.28 or 0.62)
	local sw = walking and math.sin(ph) * amp or 0
	local bob = walking and (math.abs(math.cos(ph)) * (o.run and 0.25 or 0.12) - 0.06) * s or math.sin(t * 2.2 + r.blink) * 0.025 * s
	local drop = (o.kneel and 1.05 or 0)
	local hipY
	if o.sit then hipY = o.sit else hipY = (2 - drop) * s + bob end
	if o.shake then base = base * CF(math.sin(t * 47) * 0.04 * o.shake, 0, math.cos(t * 39) * 0.04 * o.shake) end
	local hip = base * CF(0, hipY, 0)
	-- legs
	local la, ra = sw, -sw
	if o.sit then la, ra = 1.57, 1.57 end
	if o.kneel then la, ra = 1.45, -0.05 end
	local function leg(p, side, a)
		local piv = hip * CF(side * 0.5 * s, 0, 0) * CFrame.Angles(a, 0, 0)
		local c = piv * CF(0, -s, 0)
		if o.sit then c = piv * CF(0, -s, 0) end
		p.CFrame = c
	end
	leg(r.legL, -1, la); leg(r.legR, 1, ra)
	if o.kneel then -- shin of the kneeling leg: fold down under the thigh visually (R6 leg is one piece; tilt instead)
		r.legL.CFrame = hip * CF(-0.5 * s, 0, 0) * CFrame.Angles(1.0, 0, 0) * CF(0, -s, 0)
	end
	-- upper body
	local lean = (o.bow or 0) + (o.hunch or 0) + (o.run and 0.2 or 0) + (o.lean or 0)
	local twist = walking and math.sin(ph) * 0.06 or 0
	local upper = hip * CFrame.Angles(-lean, twist, 0)
	if o.sob then upper = upper * CFrame.Angles(math.sin(t * 7) * 0.04, 0, 0) end
	local torso = upper * CF(0, s, 0)
	r.torso.CFrame = torso
	if r.hrp then r.hrp.CFrame = torso end
	local idle = math.sin(t * 1.6 + r.blink) * 0.04
	local pl, pr = nil, nil
	if o.arms and A[o.arms] then pl, pr = A[o.arms](t) end
	pl = o.armL or pl or { -sw * 0.9 + idle, 0.025 }
	pr = o.armR or pr or { sw * 0.9 - idle, 0.025 }
	-- out: positive = away from body
	local function arm2(p, side, a)
		p.CFrame = torso * CF(side * 1.5 * s, 0.5 * s, 0) * CFrame.Angles(0, 0, side * a[2]) * CFrame.Angles(a[1], 0, 0) * CF(0, -0.5 * s, 0)
	end
	arm2(r.armL, -1, pl); arm2(r.armR, 1, pr)
	-- head (counter-rotates the hunch a little so the face stays readable)
	local hy = (o.headYaw or 0) - twist * 0.8 + (walking and 0 or math.sin(t * 0.9 + r.blink) * 0.03)
	local hp = (o.headPitch or 0) + lean * 0.55
	local neck = torso * CF(0, s, 0) * CFrame.Angles(0, hy, 0) * CFrame.Angles(hp, 0, o.headRoll or 0)
	r.head.CFrame = neck * CF(0, 0.5 * s, 0)
	r.card.CFrame = r.head.CFrame * CF(0, -0.02 * s, -0.6 * s)
	for _, a in r.acc do
		a.h.CFrame = a.part.CFrame * a.off
	end
	for name, it in r.extra do -- props: {part, attach, offset}; visible when o.show[name] or r.show[name]
		local on = o.show and o.show[name]
		if on == nil then on = r.show[name] end -- a per-frame false must beat the default
		local at = it.attach == "head" and r.head.CFrame or it.attach == "handR" and (r.armR.CFrame * CF(0, -s, 0)) or it.attach == "handL" and (r.armL.CFrame * CF(0, -s, 0)) or torso
		for _, p in it.parts do p[1].CFrame = on and at * p[2] or TL.FAR end
	end
	TL.face(r, o.mood, t, o)
end

-- attach a prop group (list of {part, offsetCF}) to a rig
function TL.prop(r, name, attach, parts)
	for _, p in parts do p[1].Parent = r.m end
	r.extra[name] = { attach = attach, parts = parts }
end
function TL.hideRig(r) r.m:PivotTo(TL.FAR) ; for _, d in r.m:GetDescendants() do if d:IsA("BasePart") then d.CFrame = TL.FAR end end end

-- swap a rig's accessories for another cast member's (e.g. grey hair from grandma)
function TL.borrowHair(r, fromName, grey)
	for _, a in r.acc do a.h.Parent:Destroy() end
	r.acc = {}
	local src = game.ServerStorage.Cast:FindFirstChild(fromName)
	local k = r.s / (src.Torso.Size.Y / 2)
	for _, a in src:GetChildren() do
		if a:IsA("Accessory") then
			local c = a:Clone(); c.Parent = r.m
			local h = c.Handle
			for _, j in h:GetDescendants() do if j:IsA("JointInstance") then j:Destroy() end end
			h.Anchored = true; h.CanCollide = false
			local mesh = h:FindFirstChildWhichIsA("SpecialMesh"); if mesh then mesh.Scale = mesh.Scale * k end
			if h:IsA("MeshPart") then h.Size = h.Size * k end
			if grey then -- untextured silver-grey hair/beard
				if h:IsA("MeshPart") then h.TextureID = "" end
				if mesh then mesh.TextureId = "" end
				h.Color = grey; h.Material = Enum.Material.SmoothPlastic
			end
			table.insert(r.acc, TL.accOffset(r.m, h, k))
		end
	end
end

return "rig ok"
