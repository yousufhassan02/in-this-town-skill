-- Detailed reusable props and homes: houses, real mansions, vehicles, fountain, benches, playground.
-- Convention: cf = ground point at the middle of the object; the front faces cf.LookVector (-Z local).
local TL = _G.TL
local V, CF, C3, M = TL.V, TL.CF, TL.C3, TL.M
local P, W = TL.part, TL.wedge
local CS = game:GetService("CollectionService")
TL.B = TL.B or {}
local B = TL.B
local A = CFrame.Angles

local function win(parent, cf, w, h, trim, shutters)
	local g = TL.window(parent, cf, w, h, trim)
	CS:AddTag(g, "Win")
	if shutters then
		for _, s in { -1, 1 } do P(parent, V(w * 0.45, h + 0.2, 0.2), cf * CF(s * (w / 2 + w * 0.25 + 0.3), 0, 0.05), shutters) end
	end
	return g
end
B.win = win

function B.gable(parent, cf, w, d, rise, color, mat)
	-- two wedges meeting at a ridge along local X; cf = centre of the eave line
	W(parent, V(w, rise, d / 2), cf * CF(0, rise / 2, -d / 4), color, mat or M.Slate)
	W(parent, V(w, rise, d / 2), cf * CF(0, rise / 2, d / 4) * A(0, math.pi, 0), color, mat or M.Slate)
end
function B.hip(parent, cf, w, d, rise, color, mat)
	-- hip roof from a gable plus two end wedges
	local inner = math.max(0.5, w - d)
	B.gable(parent, cf, inner, d, rise, color, mat)
	W(parent, V(d, rise, (w - inner) / 2), cf * CF(-(inner / 2 + (w - inner) / 4), rise / 2, 0) * A(0, math.pi / 2, 0), color, mat or M.Slate)
	W(parent, V(d, rise, (w - inner) / 2), cf * CF(inner / 2 + (w - inner) / 4, rise / 2, 0) * A(0, -math.pi / 2, 0), color, mat or M.Slate)
end

-- ordinary family house (1 or 2 floors) with porch, shutters, chimney, mailbox, fence, driveway
function B.house(parent, cf, o)
	o = o or {}
	local m = Instance.new("Model"); m.Name = o.name or "House"; m.Parent = parent
	local w, d = o.w or 22, o.d or 18
	local floors = o.floors or 2
	local h = floors * 9
	local wall, trim, roof = o.wall or C3(214, 196, 160), o.trim or C3(250, 250, 245), o.roof or C3(90, 70, 65)
	P(m, V(w, h, d), cf * CF(0, h / 2 + 0.6, 0), wall, o.mat or M.WoodPlanks)
	P(m, V(w + 0.6, 1.2, d + 0.6), cf * CF(0, 0.6, 0), C3(140, 140, 140), M.Concrete)
	for _, y in { 0, h } do P(m, V(w + 0.4, 0.5, d + 0.4), cf * CF(0, y + 0.85, 0), trim) end
	B.gable(m, cf * CF(0, h + 1.1, 0), w + 1.6, d + 2, d * 0.38, roof)
	local front = cf * CF(0, 0, -d / 2 - 0.15)
	for f = 0, floors - 1 do
		local y = 0.6 + f * 9 + 5
		for _, x in { -w * 0.32, w * 0.32 } do win(m, front * CF(x, y, 0), 3.2, 3.6, trim, o.shutter or C3(60, 80, 110)) end
		if f > 0 then win(m, front * CF(0, y, 0), 3.2, 3.6, trim, o.shutter or C3(60, 80, 110)) end
	end
	TL.door(m, front * CF(0, 4, -0.05), o.door or C3(150, 40, 40))
	-- porch with roof and posts
	P(m, V(10, 0.8, 5), front * CF(0, 0.4, -2.5), C3(170, 130, 95), M.WoodPlanks)
	for _, x in { -4.6, 4.6 } do P(m, V(0.6, 7.6, 0.6), front * CF(x, 4.3, -4.6), trim) end
	W(m, V(11, 1.6, 5.2), front * CF(0, 8.9, -2.6) * A(0, math.pi, 0), roof, M.Slate)
	for i = 1, 3 do P(m, V(4, 0.4, 1), front * CF(0, 0.6 - i * 0.18, -5 - i * 0.9), C3(160, 160, 160), M.Concrete) end
	-- chimney
	P(m, V(2.4, 8, 2.4), cf * CF(w * 0.3, h + 4, d * 0.15), C3(150, 80, 60), M.Brick)
	-- yard: path, driveway, mailbox, fence, bushes, tree
	P(m, V(3, 0.12, 12), front * CF(0, 0.06, -13), C3(190, 185, 175), M.Concrete)
	P(m, V(8, 0.1, 20), front * CF(w / 2 + 5, 0.05, -8), C3(110, 110, 115), M.Asphalt)
	P(m, V(0.3, 3.4, 0.3), front * CF(-3, 1.7, -18.5), C3(90, 60, 40), M.Wood)
	P(m, V(1, 1, 1.8), front * CF(-3, 3.7, -18.5), o.mailbox or C3(40, 70, 140), M.Metal)
	TL.fence(m, (front * CF(-w / 2 - 1, 0, -19)).Position, (front * CF(-2, 0, -19)).Position, C3(250, 250, 248), 2.6)
	TL.fence(m, (front * CF(2, 0, -19)).Position, (front * CF(w / 2, 0, -19)).Position, C3(250, 250, 248), 2.6)
	for _, x in { -w * 0.35, w * 0.25 } do TL.bush(m, (front * CF(x, 0, -2)).Position, 0.9) end
	if o.tree ~= false then TL.tree(m, (front * CF(-w / 2 - 2, 0, -12)).Position, 1.1) end
	return m
end

-- a real mansion: two-storey main block with a columned portico and pediment, two wings, hip roofs, dormers,
-- chimneys, balcony, grand double door and steps, circular drive with a tiered fountain, hedges, gate and iron fence
function B.mansion(parent, cf, o)
	o = o or {}
	local m = Instance.new("Model"); m.Name = o.name or "Mansion"; m.Parent = parent
	local wall, trim, roof = o.wall or C3(240, 236, 226), o.trim or C3(255, 255, 252), o.roof or C3(55, 62, 78)
	local mat = o.mat or M.Concrete
	-- main block
	local w, d, h = 40, 24, 22
	P(m, V(w + 2, 1.6, d + 2), cf * CF(0, 0.8, 0), C3(205, 200, 190), M.Marble)
	P(m, V(w, h, d), cf * CF(0, h / 2 + 1.6, 0), wall, mat)
	P(m, V(w + 1.2, 1, d + 1.2), cf * CF(0, 1.6 + h / 2, 0), trim) -- floor band
	P(m, V(w + 1.6, 1.4, d + 1.6), cf * CF(0, h + 2.1, 0), trim) -- cornice
	B.hip(m, cf * CF(0, h + 2.8, 0), w + 1.6, d + 1.6, 9, roof)
	-- wings
	for _, s in { -1, 1 } do
		local wc = cf * CF(s * (w / 2 + 12), 0, 4)
		P(m, V(24, 1.6, 20), wc * CF(0, 0.8, 0), C3(205, 200, 190), M.Marble)
		P(m, V(24, 16, 18), wc * CF(0, 9.6, 0), wall, mat)
		P(m, V(25.4, 1.2, 19.4), wc * CF(0, 18.1, 0), trim)
		B.hip(m, wc * CF(0, 18.7, 0), 25.4, 19.4, 6.5, roof)
		local wf = wc * CF(0, 0, -9.15)
		for _, x in { -7, 0, 7 } do
			win(m, wf * CF(x, 6, 0), 3.4, 5.6, trim, o.shutter)
			win(m, wf * CF(x, 13.4, 0), 3.4, 4.6, trim, o.shutter)
			P(m, V(4.4, 0.6, 0.6), wf * CF(x, 9.4, -0.2), trim) -- window heads
		end
		P(m, V(3, 10, 3), wc * CF(s * 8, 24, 4), C3(170, 100, 80), M.Brick) -- chimney
		P(m, V(3.6, 0.8, 3.6), wc * CF(s * 8, 29.2, 4), trim)
	end
	-- main facade windows (tall, arched heads via round tops)
	local f = cf * CF(0, 0, -d / 2 - 0.15)
	for _, x in { -15, -9, 9, 15 } do
		win(m, f * CF(x, 7, 0), 3.6, 7, trim, o.shutter)
		P(m, V(3.6, 1.8, 0.3), f * CF(x, 11.2, 0) * A(0, 0, math.pi / 2), trim, nil, "cyl").Size = V(0.4, 4.2, 4.2)
		win(m, f * CF(x, 17.6, 0), 3.4, 5, trim, o.shutter)
	end
	-- portico: 6 columns, steps, pediment
	local pc = f * CF(0, 0, -6)
	P(m, V(22, 1.4, 12), f * CF(0, 2.3, -6), C3(225, 222, 215), M.Marble)
	for i = 1, 4 do P(m, V(22 - i * 0, 0.45, 1.4), f * CF(0, 1.6 - i * 0.4, -12 - i * 1.1), C3(220, 218, 210), M.Marble) end
	for i = -2.5, 2.5 do
		local x = i * 3.8
		P(m, V(1.8, 1, 1.8), pc * CF(x, 3.5, -4.5), trim)
		P(m, V(h - 2.6, 1.5, 1.5), pc * CF(x, 3 + (h - 2.6) / 2 + 1, -4.5) * A(0, 0, math.pi / 2), trim, M.Marble, "cyl")
		P(m, V(2, 1, 2), pc * CF(x, h + 1.2, -4.5), trim)
	end
	P(m, V(23, 1.6, 11), pc * CF(0, h + 2.4, -0.5), trim)
	for _, sd in { -1, 1 } do -- triangular pediment facing the front: ridge runs front-to-back
		W(m, V(11, 5, 11.5), pc * CF(sd * 5.75, h + 5.7, -0.5) * A(0, -sd * math.pi / 2, 0), trim)
	end
	P(m, V(23.4, 0.6, 11.4), pc * CF(0, h + 3.4, -0.5), C3(225, 222, 215))
	P(m, V(2.6, 2.6, 0.3), pc * CF(0, h + 4.9, -6.1) * A(0, 0, math.pi / 4), C3(230, 200, 90), M.Metal) -- crest
	-- grand double door with fanlight and lanterns
	TL.door(m, f * CF(0, 5.6, -0.05), C3(40, 30, 28), 5.4, 8, true)
	P(m, V(0.4, 5.8, 5.8), f * CF(0, 10.2, -0.05) * A(0, math.pi / 2, 0) * A(0, 0, math.pi / 2), C3(255, 225, 150), M.Neon, "cyl")
	for _, x in { -4, 4 } do
		local l = P(m, V(0.9, 1.4, 0.9), f * CF(x, 7, -0.7), C3(255, 220, 150), M.Neon)
		CS:AddTag(l, "Lamp")
	end
	-- balcony above portico
	for x = -10, 10, 1.2 do P(m, V(0.3, 2.2, 0.3), pc * CF(x, h + 4.3, -5.6), C3(250, 250, 250)) end
	P(m, V(22, 0.4, 0.5), pc * CF(0, h + 5.4, -5.6), trim)
	-- dormers on roof
	for _, x in { -12, 12 } do
		local dc = cf * CF(x, h + 5.5, -d / 2 + 2.2)
		P(m, V(4, 4, 3), dc, wall, mat)
		W(m, V(4.6, 2, 3.4), dc * CF(0, 3, 0) * A(0, math.pi, 0), roof, M.Slate)
		win(m, dc * CF(0, 0, -1.6), 2.2, 2.6, trim)
	end
	-- forecourt: circular drive, fountain, hedges, topiary, lamps, gate
	local fc = f * CF(0, 0, -34)
	P(m, V(0.2, 46, 46), fc * CF(0, 0.06, 0) * A(0, 0, math.pi / 2), C3(200, 190, 170), M.Pebble, "cyl")
	P(m, V(0.24, 22, 22), fc * CF(0, 0.08, 0) * A(0, 0, math.pi / 2), C3(90, 155, 70), M.Grass, "cyl")
	B.fountain(m, fc)
	P(m, V(12, 0.15, 22), f * CF(0, 0.07, -14), C3(200, 190, 170), M.Pebble)
	for _, s in { -1, 1 } do
		P(m, V(30, 3.2, 2.6), f * CF(s * 33, 1.6, -2), C3(55, 115, 50), M.Grass) -- hedge along the house
		for k = 0, 3 do -- cone topiary
			local tp = f * CF(s * (20 + k * 4.4), 0, -18)
			P(m, V(1.6, 1.4, 1.6), tp * CF(0, 0.7, 0), C3(170, 120, 90), M.Concrete)
			P(m, V(2.4, 2.4, 2.4), tp * CF(0, 2.6, 0), C3(60, 125, 55), M.Grass, "ball")
			P(m, V(1.6, 1.6, 1.6), tp * CF(0, 4.2, 0), C3(60, 125, 55), M.Grass, "ball")
		end
		TL.lamp(m, (f * CF(s * 10, 0, -22)).Position, false)
	end
	-- iron fence with stone pillars and gate
	local gl = f * CF(0, 0, -62)
	for _, s in { -1, 1 } do
		for x = 8, 60, 6 do P(m, V(2, 6, 2), gl * CF(s * x, 3, 0), C3(200, 195, 185), M.Cobblestone); P(m, V(2.4, 0.6, 2.4), gl * CF(s * x, 6.3, 0), trim) end
		for x = 9, 59, 0.9 do if (x - 8) % 6 > 1.1 then P(m, V(0.18, 5, 0.18), gl * CF(s * x, 2.5, 0), C3(25, 25, 28), M.Metal) end end
		for _, y in { 1, 4.6 } do P(m, V(52, 0.2, 0.2), gl * CF(s * 34, y, 0), C3(25, 25, 28), M.Metal) end
		-- gate leaf
		for x = 1, 7, 0.75 do P(m, V(0.18, 6.5 + math.sin(x / 7 * math.pi) * 1.4, 0.18), gl * CF(s * x, 3.2, 0), C3(25, 25, 28), M.Metal) end
		P(m, V(7, 0.25, 0.25), gl * CF(s * 4, 1.2, 0), C3(25, 25, 28), M.Metal)
		P(m, V(7, 0.25, 0.25), gl * CF(s * 4, 5.4, 0), C3(25, 25, 28), M.Metal)
		P(m, V(3, 8.5, 3), gl * CF(s * 8, 4.25, 0), C3(200, 195, 185), M.Cobblestone)
		P(m, V(1.6, 1.6, 1.6), gl * CF(s * 8, 9.3, 0), C3(230, 200, 90), M.Metal, "ball")
	end
	-- lawn trees
	for _, s in { -1, 1 } do TL.tree(m, (f * CF(s * 50, 0, -40)).Position, 1.6) end
	return m
end

function B.fountain(parent, cf)
	P(parent, V(1.6, 16, 16), cf * CF(0, 0.8, 0) * A(0, 0, math.pi / 2), C3(215, 210, 200), M.Marble, "cyl")
	P(parent, V(1.2, 14.4, 14.4), cf * CF(0, 1.2, 0) * A(0, 0, math.pi / 2), C3(80, 150, 200), M.Glass, "cyl").Transparency = 0.1
	P(parent, V(4, 2, 2), cf * CF(0, 3, 0) * A(0, 0, math.pi / 2), C3(215, 210, 200), M.Marble, "cyl")
	P(parent, V(0.8, 7, 7), cf * CF(0, 5.2, 0) * A(0, 0, math.pi / 2), C3(215, 210, 200), M.Marble, "cyl")
	P(parent, V(0.5, 6, 6), cf * CF(0, 5.5, 0) * A(0, 0, math.pi / 2), C3(110, 180, 225), M.Glass, "cyl")
	P(parent, V(3, 1.2, 1.2), cf * CF(0, 7, 0) * A(0, 0, math.pi / 2), C3(215, 210, 200), M.Marble, "cyl")
	P(parent, V(0.6, 3.6, 3.6), cf * CF(0, 8.4, 0) * A(0, 0, math.pi / 2), C3(215, 210, 200), M.Marble, "cyl")
	local top = P(parent, V(1, 1, 1), cf * CF(0, 9.2, 0), C3(215, 210, 200), M.Marble, "ball")
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(C3(200, 235, 255)); e.LightEmission = 0.4
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.2) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Rate, e.Lifetime, e.Speed, e.SpreadAngle, e.Acceleration = 60, NumberRange.new(0.8, 1.1), NumberRange.new(7, 9), Vector2.new(25, 25), V(0, -20, 0)
	e.Parent = top
end

function B.bench(parent, cf, color)
	color = color or C3(130, 85, 50)
	for i = 0, 2 do P(parent, V(6, 0.25, 0.5), cf * CF(0, 1.9, -0.45 + i * 0.55), color, M.Wood) end
	for i = 0, 1 do P(parent, V(6, 0.5, 0.2), cf * CF(0, 2.9 + i * 0.7, 0.75) * A(-0.2, 0, 0), color, M.Wood) end
	for _, x in { -2.6, 2.6 } do
		P(parent, V(0.3, 1.9, 1.8), cf * CF(x, 0.95, 0), C3(40, 40, 45), M.Metal)
		P(parent, V(0.3, 2, 0.3), cf * CF(x, 3, 0.85) * A(-0.2, 0, 0), C3(40, 40, 45), M.Metal)
	end
end

function B.schoolBus(parent, cf)
	local m = Instance.new("Model"); m.Name = "SchoolBus"; m.Parent = parent
	local y = C3(250, 190, 20)
	P(m, V(8, 7, 30), cf * CF(0, 4.6, 0), y)
	P(m, V(7.6, 3, 5), cf * CF(0, 2.7, -17.4), y) -- hood
	P(m, V(8.1, 0.5, 30.1), cf * CF(0, 3.5, 0), C3(30, 30, 30))
	P(m, V(8.1, 0.5, 30.1), cf * CF(0, 5.2, 0), C3(30, 30, 30))
	for z = -12, 12, 3.2 do for _, s in { -1, 1 } do P(m, V(0.2, 2.4, 2.6), cf * CF(s * 4, 6.4, z), C3(140, 175, 200), M.Glass) end end
	P(m, V(7, 2.6, 0.2), cf * CF(0, 6.4, -15.05), C3(140, 175, 200), M.Glass)
	local sg = P(m, V(5.6, 1.1, 0.1), cf * CF(0, 8.6, -15.05), C3(30, 30, 30))
	TL.label(sg, "SCHOOL BUS", C3(250, 190, 20), { font = Enum.Font.GothamBlack })
	for _, s in { -1, 1 } do
		for _, z in { -14, 10 } do
			P(m, V(1.1, 3.4, 3.4), cf * CF(s * 3.8, 1.7, z) * A(0, 0, math.pi / 2), C3(25, 25, 25), nil, "cyl")
			P(m, V(1.15, 1.6, 1.6), cf * CF(s * 3.85, 1.7, z) * A(0, 0, math.pi / 2), C3(200, 200, 205), M.Metal, "cyl")
		end
		P(m, V(1.2, 0.8, 0.2), cf * CF(s * 2.8, 3, -19.95), C3(255, 250, 220), M.Neon)
		P(m, V(0.8, 0.8, 0.2), cf * CF(s * 3, 8, -15.1), C3(230, 40, 30), M.Neon)
	end
	local st = P(m, V(0.1, 1.6, 1.6), cf * CF(-4.2, 5, -12), C3(200, 20, 20)); TL.label(st, "STOP", C3(255, 255, 255), { face = Enum.NormalId.Left, font = Enum.Font.GothamBlack })
	return m
end

function B.fireTruck(parent, cf)
	local m = Instance.new("Model"); m.Name = "FireTruck"; m.Parent = parent
	local red = C3(200, 25, 25)
	P(m, V(8, 5, 26), cf * CF(0, 4, 2), red)
	P(m, V(8, 7, 7), cf * CF(0, 5, -12.5), red) -- cab
	P(m, V(7.6, 2.6, 0.2), cf * CF(0, 6.8, -16.05), C3(140, 175, 200), M.Glass)
	for _, s in { -1, 1 } do P(m, V(0.2, 2.4, 4), cf * CF(s * 4.05, 6.8, -12.6), C3(140, 175, 200), M.Glass) end
	P(m, V(6, 0.7, 1.2), cf * CF(0, 8.9, -13), C3(240, 30, 30), M.Neon) -- light bar
	P(m, V(8.1, 0.6, 26.1), cf * CF(0, 3.2, 2), C3(235, 235, 235), M.Metal) -- stripe
	for i = 0, 5 do P(m, V(7.4, 0.5, 3.6), cf * CF(0, 1.9, -6 + i * 3.9), C3(190, 190, 195), M.DiamondPlate) end
	-- ladder
	for _, x in { -1.6, 1.6 } do P(m, V(0.4, 0.5, 24), cf * CF(x, 7.2, 3), C3(210, 210, 215), M.Metal) end
	for z = -8.5, 14.5, 1.4 do P(m, V(3.2, 0.25, 0.25), cf * CF(0, 7.2, z), C3(210, 210, 215), M.Metal) end
	-- compartments, hose reel
	for z = -6, 12, 4.5 do for _, s in { -1, 1 } do P(m, V(0.2, 3, 3.8), cf * CF(s * 4.05, 4.4, z), C3(220, 220, 225), M.DiamondPlate) end end
	P(m, V(3, 2.4, 2.4), cf * CF(4.6, 4, 12) * A(0, 0, math.pi / 2), C3(230, 200, 60), nil, "cyl")
	for _, s in { -1, 1 } do
		for _, z in { -11, 6, 11 } do
			P(m, V(1.2, 3.6, 3.6), cf * CF(s * 3.7, 1.8, z) * A(0, 0, math.pi / 2), C3(25, 25, 25), nil, "cyl")
			P(m, V(1.25, 1.8, 1.8), cf * CF(s * 3.75, 1.8, z) * A(0, 0, math.pi / 2), C3(200, 200, 205), M.Metal, "cyl")
		end
		P(m, V(1.2, 0.9, 0.2), cf * CF(s * 2.8, 4.2, -16.05), C3(255, 250, 220), M.Neon)
	end
	local sg = P(m, V(0.1, 1.4, 7), cf * CF(-4.15, 5, -1), red); TL.label(sg, "FIRE DEPT", C3(255, 230, 120), { face = Enum.NormalId.Left, font = Enum.Font.GothamBlack })
	local sg2 = P(m, V(0.1, 1.4, 7), cf * CF(4.15, 5, -1), red); TL.label(sg2, "FIRE DEPT", C3(255, 230, 120), { face = Enum.NormalId.Right, font = Enum.Font.GothamBlack })
	return m
end

function B.policeCar(parent, cf)
	local m = TL.car(parent, cf, C3(245, 245, 245))
	P(m, V(5.65, 1.1, 5), cf * CF(0, 1.9, -0.4), C3(25, 30, 60))
	P(m, V(2, 0.5, 0.8), cf * CF(-1.1, 4.15, 0.6), C3(30, 80, 255), M.Neon)
	P(m, V(2, 0.5, 0.8), cf * CF(1.1, 4.15, 0.6), C3(255, 40, 40), M.Neon)
	for _, s in { -1, 1 } do local sg = P(m, V(0.1, 0.9, 4), cf * CF(s * 2.86, 2, 0), C3(25, 30, 60)); TL.label(sg, "POLICE", C3(255, 255, 255), { face = s < 0 and Enum.NormalId.Left or Enum.NormalId.Right, font = Enum.Font.GothamBlack }) end
	return m
end

function B.ambulance(parent, cf)
	local m = Instance.new("Model"); m.Name = "Ambulance"; m.Parent = parent
	P(m, V(7, 7, 13), cf * CF(0, 4.6, 2), C3(250, 250, 250))
	P(m, V(7, 4.6, 5), cf * CF(0, 3.4, -7), C3(250, 250, 250))
	P(m, V(6.6, 2, 0.2), cf * CF(0, 4.6, -9.55), C3(140, 175, 200), M.Glass)
	P(m, V(7.05, 0.8, 18.1), cf * CF(0, 3.4, -0.5), C3(220, 30, 30))
	for _, s in { -1, 1 } do
		P(m, V(0.12, 2.4, 0.7), cf * CF(s * 3.55, 6, 2), C3(220, 30, 30)); P(m, V(0.12, 0.7, 2.4), cf * CF(s * 3.55, 6, 2), C3(220, 30, 30))
		for _, z in { -6.5, 5.5 } do
			P(m, V(1, 3, 3), cf * CF(s * 3.2, 1.5, z) * A(0, 0, math.pi / 2), C3(25, 25, 25), nil, "cyl")
			P(m, V(1.05, 1.5, 1.5), cf * CF(s * 3.25, 1.5, z) * A(0, 0, math.pi / 2), C3(200, 200, 205), M.Metal, "cyl")
		end
	end
	P(m, V(5, 0.6, 1), cf * CF(0, 8.4, -3.6), C3(255, 40, 40), M.Neon)
	local sg = P(m, V(5.6, 1, 0.1), cf * CF(0, 7, -4.55), C3(250, 250, 250)); TL.label(sg, "AMBULANCE", C3(220, 30, 30), { font = Enum.Font.GothamBlack })
	return m
end

function B.playground(parent, cf)
	local m = Instance.new("Model"); m.Name = "Playground"; m.Parent = parent
	P(m, V(40, 0.2, 30), cf * CF(0, 0.1, 0), C3(220, 190, 140), M.Sand)
	-- swings
	local sw = cf * CF(-10, 0, 0)
	for _, x in { -7, 7 } do for _, z in { -1.6, 1.6 } do P(m, V(0.5, 11, 0.5), sw * CF(x, 5.3, z * 0) * CF(0, 0, z) * A(z > 0 and -0.15 or 0.15, 0, 0), C3(220, 60, 50), M.Metal) end end
	P(m, V(15, 0.6, 0.6), sw * CF(0, 10.5, 0), C3(220, 60, 50), M.Metal)
	for _, x in { -3.5, 0, 3.5 } do
		for _, dx in { -0.8, 0.8 } do P(m, V(0.1, 7, 0.1), sw * CF(x + dx, 7, 0), C3(60, 60, 60), M.Metal) end
		P(m, V(2.2, 0.3, 1), sw * CF(x, 3.4, 0), C3(40, 120, 200))
	end
	-- slide tower
	local sl = cf * CF(10, 0, 0)
	for _, x in { -2.5, 2.5 } do for _, z in { -2.5, 2.5 } do P(m, V(0.6, 10, 0.6), sl * CF(x, 5, z), C3(40, 120, 200), M.Metal) end end
	P(m, V(6, 0.5, 6), sl * CF(0, 6, 0), C3(250, 200, 40))
	W(m, V(6.6, 2.4, 6.6), sl * CF(0, 11.2, 0), C3(220, 60, 50))
	P(m, V(3, 0.4, 12), sl * CF(0, 3.2, 8.2) * A(0.52, 0, 0), C3(60, 180, 90))
	for i = 0, 5 do P(m, V(2.6, 0.3, 0.6), sl * CF(0, 1 + i, -3.2 - i * 0.35), C3(250, 200, 40)) end
	return m
end

return "props ok"
