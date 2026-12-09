-- Interiors. TL.room builds a closed lit room; each interior builder returns its model and stores useful spots
-- (seats, marks) in TL.spots[name]. cf = floor centre, the "front" wall (where the camera usually stands) is +Z local.
local TL = _G.TL
local V, CF, C3, M = TL.V, TL.CF, TL.C3, TL.M
local P, W, B = TL.part, TL.wedge, TL.B
local A = CFrame.Angles
TL.spots = TL.spots or {}

function TL.room(parent, cf, w, d, h, o)
	o = o or {}
	local m = Instance.new("Model"); m.Name = o.name or "Room"; m.Parent = parent
	P(m, V(w, 0.4, d), cf * CF(0, -0.2, 0), o.floor or C3(170, 125, 85), o.floorMat or M.WoodPlanks)
	P(m, V(w, 0.4, d), cf * CF(0, h + 0.2, 0), o.ceiling or C3(245, 245, 240))
	local wall, wm = o.wall or C3(235, 225, 205), o.wallMat or M.SmoothPlastic
	local walls = {
		back = P(m, V(w, h, 0.6), cf * CF(0, h / 2, -d / 2 - 0.3), wall, wm),
		front = P(m, V(w, h, 0.6), cf * CF(0, h / 2, d / 2 + 0.3), wall, wm),
		left = P(m, V(0.6, h, d), cf * CF(-w / 2 - 0.3, h / 2, 0), wall, wm),
		right = P(m, V(0.6, h, d), cf * CF(w / 2 + 0.3, h / 2, 0), wall, wm),
	}
	if o.hideFront then walls.front.Transparency = 1; walls.front.CastShadow = false end
	-- baseboards and ceiling lights
	for _, k in { "back", "left", "right" } do
		local wp = walls[k]
		local inward = (cf.Position - wp.Position) * V(1, 0, 1)
		local sz = k == "back" and V(w, 0.6, 0.2) or V(0.2, 0.6, d)
		P(m, sz, CF(wp.Position * V(1, 0, 1) + V(0, cf.Y + 0.3, 0) + inward.Unit * 0.4), o.base or C3(250, 250, 248))
	end
	local nx, nz = math.max(1, math.floor(w / 14)), math.max(1, math.floor(d / 14))
	for i = 1, nx do for j = 1, nz do
		local lp = P(m, V(4, 0.2, 1.6), cf * CF(-w / 2 + (i - 0.5) * w / nx, h - 0.1, -d / 2 + (j - 0.5) * d / nz), C3(225, 220, 205), M.Neon)
		local l = Instance.new("PointLight"); l.Range, l.Brightness, l.Color, l.Shadows = 22, 0.6, C3(255, 236, 205), false; l.Parent = lp
	end end
	m:SetAttribute("w", w); m:SetAttribute("d", d); m:SetAttribute("h", h)
	return m, walls
end
-- window cut into a wall: glass with daylight behind
-- cf sits on the wall's inner surface, local -Z pointing into the room
local function wallWindow(m, cf, w, h, curtain)
	local trim = C3(250, 250, 248)
	local sky = P(m, V(w, h, 0.1), cf, C3(200, 232, 255), M.SmoothPlastic); sky.CastShadow = false
	P(m, V(w * 0.9, h * 0.25, 0.12), cf * CF(0, -h * 0.32, -0.02), C3(130, 200, 115), M.SmoothPlastic).CastShadow = false -- distant lawn
	for _, y in { -1, 1 } do P(m, V(w + 0.6, 0.35, 0.4), cf * CF(0, y * (h / 2 + 0.15), -0.15), trim) end
	for _, x in { -1, 1 } do P(m, V(0.35, h + 0.6, 0.4), cf * CF(x * (w / 2 + 0.15), 0, -0.15), trim) end
	P(m, V(0.15, h, 0.2), cf * CF(0, 0, -0.1), trim); P(m, V(w, 0.15, 0.2), cf * CF(0, 0, -0.1), trim)
	P(m, V(w + 1, 0.3, 0.9), cf * CF(0, -h / 2 - 0.3, -0.4), trim)
	if curtain ~= false then
		for _, x in { -1, 1 } do P(m, V(1.2, h + 1.4, 0.3), cf * CF(x * (w / 2 + 0.8), -0.2, -0.5), curtain or C3(200, 80, 80), M.Fabric) end
		P(m, V(w + 3.4, 0.2, 0.2), cf * CF(0, h / 2 + 0.9, -0.5), C3(120, 90, 60), M.Wood)
	end
end
local function picture(m, cf, w, h, kind)
	return TL.picture(m, cf, w, h, function(c)
		local F = TL.frame
		if kind == "family" then
			c.BackgroundColor3 = C3(170, 210, 240)
			F(c, 0.5, 0.92, 1, 0.3, C3(110, 170, 90))
			F(c, 0.3, 0.62, 0.22, 0.5, C3(70, 90, 140), 0.2); F(c, 0.3, 0.3, 0.18, 0.18, C3(240, 200, 160), 0.5) -- dad
			F(c, 0.6, 0.67, 0.2, 0.42, C3(200, 80, 90), 0.2); F(c, 0.6, 0.39, 0.16, 0.16, C3(240, 200, 160), 0.5) -- mom
			F(c, 0.45, 0.78, 0.12, 0.26, C3(240, 180, 40), 0.2); F(c, 0.45, 0.6, 0.11, 0.11, C3(240, 200, 160), 0.5) -- kid
			F(c, 0.85, 0.2, 0.14, 0.14, C3(255, 220, 80), 0.5)
		elseif kind == "landscape" then
			c.BackgroundColor3 = C3(250, 200, 140)
			F(c, 0.5, 0.75, 1.2, 0.5, C3(90, 120, 90), 0.5); F(c, 0.7, 0.35, 0.22, 0.22, C3(255, 240, 160), 0.5)
		else
			c.BackgroundColor3 = C3(240, 236, 220)
			F(c, 0.5, 0.5, 0.6, 0.6, C3(200, 90, 90), 0.5)
		end
	end)
end
TL.wallPicture = picture

-- shared furniture
local function chair(m, cf, color)
	P(m, V(1.8, 0.3, 1.8), cf * CF(0, 1.7, 0), color or C3(200, 150, 90), M.Wood)
	P(m, V(1.8, 2, 0.25), cf * CF(0, 2.9, 0.8), color or C3(200, 150, 90), M.Wood)
	for _, x in { -0.75, 0.75 } do for _, z in { -0.75, 0.75 } do P(m, V(0.2, 1.6, 0.2), cf * CF(x, 0.8, z), C3(70, 70, 75), M.Metal) end end
end
B.chair = chair
local function desk(m, cf)
	P(m, V(3, 0.25, 2), cf * CF(0, 2.6, 0), C3(220, 190, 140), M.Wood)
	for _, x in { -1.3, 1.3 } do for _, z in { -0.8, 0.8 } do P(m, V(0.2, 2.5, 0.2), cf * CF(x, 1.25, z), C3(70, 70, 75), M.Metal) end end
	P(m, V(2.8, 0.6, 1.8), cf * CF(0, 2.2, 0), C3(90, 90, 95), M.Metal)
end
local function bookshelf(m, cf, w, h)
	P(m, V(w, h, 1.4), cf * CF(0, h / 2, 0), C3(130, 85, 55), M.Wood)
	local rng = Random.new(math.floor(cf.X * 7 + cf.Z))
	for y = 1, h - 1.5, 1.8 do
		P(m, V(w - 0.3, 0.15, 1.3), cf * CF(0, y - 0.1, -0.1), C3(110, 70, 45), M.Wood)
		local x = -w / 2 + 0.4
		while x < w / 2 - 0.5 do
			local bw = rng:NextNumber(0.25, 0.5)
			P(m, V(bw, rng:NextNumber(1.1, 1.5), 1), cf * CF(x + bw / 2, y + 0.65, -0.2), Color3.fromHSV(rng:NextNumber(), 0.55, rng:NextNumber(0.5, 0.85)))
			x += bw + 0.03
		end
	end
end
B.bookshelf = bookshelf
local function plant(m, pos)
	P(m, V(1.4, 1.4, 1.4), CF(pos + V(0, 0.7, 0)), C3(190, 110, 80), M.Concrete)
	TL.bush(m, pos + V(0, 1.4, 0), 0.6)
end
local function clock(m, cf)
	P(m, V(0.3, 2.2, 2.2), cf * A(0, math.pi / 2, 0), C3(250, 250, 250), nil, "cyl")
	P(m, V(0.12, 0.9, 0.12), cf * CF(0, 0.4, 0.2), C3(20, 20, 20)); P(m, V(0.6, 0.12, 0.12), cf * CF(0.25, 0, 0.2), C3(20, 20, 20))
end

---------------------------------------------------------------- classroom
function B.classroom(parent, cf)
	local m, walls = TL.room(parent, cf, 44, 36, 14, { name = "Classroom", floor = C3(200, 190, 170), floorMat = M.Concrete, wall = C3(240, 232, 200) })
	local back = cf * CF(0, 0, -18) -- chalkboard wall
	-- chalkboard with readable text surface (TL.board(text) changes it)
	P(m, V(24, 9, 0.3), back * CF(0, 7.5, 0.3), C3(140, 100, 60), M.Wood)
	local board = P(m, V(23, 8, 0.3), back * CF(0, 7.5, 0.55), C3(40, 70, 55))
	board.CFrame = back * CF(0, 7.5, 0.55) * A(0, math.pi, 0)
	local _, lbl = TL.label(board, "", C3(245, 245, 235), { pps = 40, font = Enum.Font.PatrickHand })
	lbl.Size = UDim2.fromScale(0.92, 0.84); lbl.Position = UDim2.fromScale(0.04, 0.08)
	function TL.board(text) lbl.Text = text end
	P(m, V(23, 0.3, 0.6), back * CF(0, 3.4, 0.8), C3(140, 100, 60), M.Wood)
	clock(m, back * CF(16, 11.5, 0.5))
	-- alphabet strip
	local strip = P(m, V(40, 1.2, 0.1), back * CF(0, 12.8, 0.4), C3(250, 250, 250)); strip.CFrame = back * CF(0, 12.8, 0.4) * A(0, math.pi, 0)
	TL.label(strip, "A  B  C  D  E  F  G  H  I  J  K  L  M  N  O  P", C3(200, 60, 60), { pps = 40 })
	-- teacher desk + apple + globe
	local td = back * CF(-12, 0, 6)
	P(m, V(7, 0.4, 3.4), td * CF(0, 3, 0), C3(130, 85, 55), M.Wood)
	P(m, V(6.6, 2.8, 3), td * CF(0, 1.5, 0), C3(120, 78, 50), M.Wood)
	P(m, V(0.7, 0.7, 0.7), td * CF(2.4, 3.55, 0), C3(220, 30, 30), nil, "ball")
	P(m, V(1.6, 1.6, 1.6), td * CF(-2.2, 4.2, 0), C3(60, 130, 200), nil, "ball")
	P(m, V(0.3, 0.6, 0.3), td * CF(-2.2, 3.3, 0), C3(140, 110, 60), M.Metal)
	for i = 0, 2 do P(m, V(1.6, 0.25, 2.2), td * CF(0.4, 3.32 + i * 0.25, 0), ({ C3(200, 60, 60), C3(60, 100, 200), C3(60, 160, 90) })[i + 1]) end
	chair(m, td * CF(0, 0, 3.2) * A(0, math.pi, 0), C3(90, 60, 40))
	-- 4 x 3 student desks facing the board
	TL.spots.classSeats = {}
	for row = 0, 2 do for col = 0, 3 do
		local sc = back * CF(-10.5 + col * 7, 0, 14 + row * 6.5) * A(0, math.pi, 0)
		desk(m, sc)
		chair(m, sc * CF(0, 0, -2.2) * A(0, math.pi, 0), C3(60, 120, 200))
		table.insert(TL.spots.classSeats, sc * CF(0, 0, -2.2) * A(0, math.pi, 0)) -- seat behind the desk; sitter faces the board (-Z world)
		P(m, V(1.6, 0.15, 1.2), sc * CF(-0.4, 2.8, 0) * A(0, 0.3, 0), C3(250, 250, 245)) -- paper
	end end
	-- windows on the left wall, posters and cubbies on the right
	for z = -10, 10, 10 do wallWindow(m, cf * CF(-22, 7.5, z) * A(0, -math.pi / 2, 0), 6, 6, C3(60, 110, 190)) end
	for k, z in { -8, 0, 8 } do
		local p = P(m, V(0.1, 4, 3), cf * CF(21.95, 9, z), ({ C3(250, 220, 80), C3(120, 200, 240), C3(240, 140, 160) })[k])
		TL.label(p, ({ "BE KIND", "TELL THE\nTRUTH", "READ\nEVERY DAY" })[k], C3(40, 40, 60), { face = Enum.NormalId.Left, pps = 50 })
	end
	for i = 0, 5 do for j = 0, 1 do
		local c = cf * CF(21.4, 1.4 + j * 2.2, 2 + i * 2.2)
		P(m, V(1, 2, 2), c, C3(250, 250, 245)); P(m, V(0.4, 1.4, 1.5), c * CF(-0.4, 0, 0), ({ C3(240, 80, 80), C3(80, 150, 240), C3(250, 200, 60) })[(i + j) % 3 + 1])
	end end
	bookshelf(m, cf * CF(16, 0, -14) * A(0, -math.pi / 2, 0) * A(0, math.pi / 2, 0) * CF(0, 0, 0), 6, 7)
	TL.door(m, cf * CF(21.9, 3.4, -12) * A(0, -math.pi / 2, 0), C3(150, 100, 60))
	TL.spots.classroom = cf
	TL.spots.board = back * CF(0, 0, 4) -- teacher's mark in front of the board, facing the class (+Z)
	return m
end

---------------------------------------------------------------- hallway with lockers
function B.hallway(parent, cf)
	local m = TL.room(parent, cf, 16, 80, 13, { name = "Hallway", floor = C3(225, 225, 220), floorMat = M.Concrete, wall = C3(235, 235, 225) })
	for z = -38, 38, 2.4 do for _, s in { -1, 1 } do
		local lc = cf * CF(s * 7.4, 3.8, z)
		P(m, V(1.2, 7.4, 2.3), lc, s < 0 and C3(60, 110, 190) or C3(200, 70, 60), M.Metal)
		for i = 0, 2 do P(m, V(0.1, 0.12, 1.4), lc * CF(-s * 0.62, 2.8 - i * 0.3, 0), C3(30, 30, 40)) end
		P(m, V(0.15, 0.6, 0.15), lc * CF(-s * 0.65, 0, 0.7), C3(200, 200, 205), M.Metal)
	end end
	for z = -30, 30, 20 do
		P(m, V(0.3, 0.6, 30), cf * CF(0, 12.8, z), C3(255, 250, 235), M.Neon)
	end
	-- floor stripe, banner, trophy case at the end
	P(m, V(3, 0.05, 80), cf * CF(0, 0.03, 0), C3(60, 110, 190))
	local bn = P(m, V(12, 2.4, 0.1), cf * CF(0, 11, -39.6), C3(60, 110, 190)); TL.label(bn, "GO MAPLE!", C3(255, 255, 255), { face = Enum.NormalId.Back, font = Enum.Font.GothamBlack })
	P(m, V(10, 6, 1.6), cf * CF(0, 4, -39.2), C3(130, 85, 55), M.Wood)
	P(m, V(9.4, 5.4, 0.2), cf * CF(0, 4, -38.35), C3(170, 210, 230), M.Glass).Transparency = 0.4
	for i = -1, 1 do P(m, V(1, 1.8, 1), cf * CF(i * 3, 4.4, -39.2), C3(230, 190, 60), M.Metal) end
	TL.spots.hallway = cf
	return m
end

---------------------------------------------------------------- home: living room, kitchen, kid bedroom
function B.livingRoom(parent, cf)
	local m = TL.room(parent, cf, 34, 28, 12, { name = "LivingRoom", floor = C3(165, 115, 75), wall = C3(225, 210, 185) })
	local back = cf * CF(0, 0, -14)
	-- sofa facing the TV
	local sofa = cf * CF(0, 0, 5)
	P(m, V(12, 1.8, 4.4), sofa * CF(0, 1.4, 0), C3(90, 110, 140), M.Fabric)
	P(m, V(12, 3.6, 1.2), sofa * CF(0, 3, 1.8), C3(80, 100, 130), M.Fabric)
	for _, x in { -6.4, 6.4 } do P(m, V(1.2, 3, 4.4), sofa * CF(x, 2, 0), C3(80, 100, 130), M.Fabric) end
	for _, x in { -3, 0, 3 } do P(m, V(2.8, 0.6, 3.6), sofa * CF(x, 2.6, -0.2), C3(100, 120, 150), M.Fabric) end
	P(m, V(1.6, 1.6, 0.6), sofa * CF(-4.6, 3.6, 0.8) * A(0, 0, 0.4), C3(240, 190, 80), M.Fabric)
	TL.spots.sofa = { sofa * CF(-2.8, 0, -0.4) * A(0, 0, 0), sofa * CF(2.8, 0, -0.4) } -- sit height 2.4, facing -Z
	-- dad's armchair (empty) at the side
	local ac = cf * CF(-12, 0, -2) * A(0, -0.8, 0)
	P(m, V(4.4, 1.8, 4.4), ac * CF(0, 1.4, 0), C3(120, 70, 50), M.Leather)
	P(m, V(4.4, 4.4, 1.2), ac * CF(0, 3.4, 1.8), C3(110, 62, 45), M.Leather)
	for _, x in { -2.4, 2.4 } do P(m, V(1, 2.8, 4.4), ac * CF(x, 2, 0), C3(110, 62, 45), M.Leather) end
	TL.spots.armchair = ac
	-- TV wall: cabinet, TV, family photos (clipped), window
	P(m, V(12, 2.4, 2.4), back * CF(0, 1.2, 1.6), C3(110, 75, 50), M.Wood)
	local tv = P(m, V(9, 5, 0.4), back * CF(0, 5.6, 1.4), C3(20, 20, 24))
	P(m, V(8.4, 4.5, 0.1), back * CF(0, 5.6, 1.65), C3(25, 30, 45), M.Glass)
	TL.spots.tv = tv
	picture(m, back * CF(-10, 7, 0.45) * A(0, math.pi, 0), 3, 3.6, "family")
	picture(m, back * CF(10, 7, 0.45) * A(0, math.pi, 0), 4, 3, "landscape")
	wallWindow(m, cf * CF(17, 6, 0) * A(0, math.pi / 2, 0), 7, 6)
	-- rug, coffee table, lamp, shelf, plant
	P(m, V(0.1, 16, 16), cf * CF(0, 0.05, -2) * A(0, 0, math.pi / 2), C3(170, 60, 60), M.Fabric, "cyl")
	P(m, V(6, 0.4, 3), cf * CF(0, 1.8, -2), C3(120, 80, 55), M.Wood)
	for _, x in { -2.6, 2.6 } do for _, z in { -1.2, 1.2 } do P(m, V(0.3, 1.6, 0.3), cf * CF(x, 0.8, -2 + z), C3(80, 55, 40), M.Wood) end end
	P(m, V(1.2, 0.2, 1.2), cf * CF(-1, 2.1, -2), C3(250, 250, 250)) -- mug
	P(m, V(0.3, 7, 0.3), cf * CF(10, 3.5, 6), C3(40, 40, 40), M.Metal)
	local shade = P(m, V(2, 1.8, 2), cf * CF(10, 7.6, 6), C3(250, 235, 200), M.Fabric)
	local l = Instance.new("PointLight"); l.Range, l.Brightness, l.Color = 14, 1, C3(255, 210, 150); l.Parent = shade
	bookshelf(m, cf * CF(-16.3, 0, 8) * A(0, math.pi / 2, 0), 6, 8)
	plant(m, (cf * CF(14, 0, -11)).Position)
	TL.door(m, cf * CF(-6, 3.4, 13.9), C3(150, 100, 60))
	TL.spots.living = cf
	return m
end

function B.kitchen(parent, cf)
	local m = TL.room(parent, cf, 30, 24, 12, { name = "Kitchen", floor = C3(230, 230, 225), floorMat = M.Concrete, wall = C3(245, 238, 215) })
	local back = cf * CF(0, 0, -12)
	-- counters with cabinets, sink, stove, fridge
	P(m, V(22, 3.4, 3), back * CF(-2, 1.7, 1.6), C3(250, 250, 245))
	P(m, V(22.4, 0.4, 3.2), back * CF(-2, 3.6, 1.6), C3(70, 70, 75), M.Granite)
	for x = -11, 7, 3.6 do P(m, V(3.2, 2.6, 0.1), back * CF(x + 0.8, 1.7, 3.15), C3(235, 235, 230)); P(m, V(0.8, 0.15, 0.2), back * CF(x + 0.8, 2.7, 3.25), C3(160, 160, 165), M.Metal) end
	P(m, V(3.6, 3.4, 1.8), back * CF(-11.2, 9, 1), C3(250, 250, 245)); P(m, V(11.4, 3.4, 1.8), back * CF(3.3, 9, 1), C3(250, 250, 245))
	P(m, V(3.4, 0.6, 2.2), back * CF(-6, 3.6, 1.6), C3(180, 185, 190), M.Metal) -- sink
	P(m, V(0.3, 1.4, 0.3), back * CF(-6, 4.4, 0.6), C3(190, 190, 195), M.Metal)
	P(m, V(4, 0.3, 2.6), back * CF(3, 3.9, 1.6), C3(30, 30, 30)) -- stove
	for _, x in { 2, 4 } do P(m, V(0.1, 1, 1), back * CF(x, 4.06, 1.6) * A(0, 0, math.pi / 2), C3(80, 80, 80), nil, "cyl") end
	P(m, V(1.6, 1, 1.6), back * CF(2, 4.6, 1.6) * A(0, 0, math.pi / 2), C3(180, 180, 185), M.Metal, "cyl")
	local fr = back * CF(12.5, 0, 2)
	P(m, V(4.4, 10, 3.6), fr * CF(0, 5, 0), C3(220, 225, 230), M.Metal)
	P(m, V(0.2, 3, 0.3), fr * CF(-1.6, 6.8, -1.9), C3(150, 150, 155), M.Metal)
	P(m, V(4.45, 0.1, 3.65), fr * CF(0, 7, 0), C3(160, 160, 165))
	-- drawing on the fridge (clipped)
	TL.picture(m, fr * CF(0.6, 5, -1.95), 1.6, 1.8, function(c)
		c.BackgroundColor3 = C3(255, 255, 255)
		TL.frame(c, 0.5, 0.35, 0.3, 0.3, C3(255, 200, 40), 0.5); TL.frame(c, 0.3, 0.75, 0.15, 0.4, C3(60, 100, 200), 0.3); TL.frame(c, 0.65, 0.72, 0.2, 0.5, C3(60, 100, 200), 0.3)
	end, C3(240, 80, 80))
	wallWindow(m, back * A(0, math.pi, 0) * CF(6, 7.6, 0), 6, 3.4, false)
	-- table with three chairs
	local tb = cf * CF(-1, 0, 4)
	P(m, V(0.3, 8, 8), tb * CF(0, 2.9, 0) * A(0, 0, math.pi / 2), C3(160, 115, 75), M.Wood, "cyl")
	P(m, V(0.6, 2.8, 0.6), tb * CF(0, 1.4, 0), C3(120, 85, 55), M.Wood)
	TL.spots.kitchenSeats = {}
	for k, a in { 0, 2.1, 4.2 } do
		local c = tb * A(0, a, 0) * CF(0, 0, 4.4) * A(0, 0, 0)
		chair(m, c, C3(170, 120, 80))
		table.insert(TL.spots.kitchenSeats, c)
	end
	-- plates; the third plate has nobody (dad's place)
	for k, a in { 0, 2.1, 4.2 } do P(m, V(0.12, 1.6, 1.6), tb * A(0, a, 0) * CF(0, 3.1, 2.4) * A(0, 0, math.pi / 2), C3(250, 250, 250), nil, "cyl") end
	P(m, V(1, 0.6, 1), tb * CF(0, 3.3, 0), C3(250, 160, 60), nil, "ball")
	TL.door(m, cf * CF(15, 3.4, 4) * A(0, math.pi / 2, 0), C3(150, 100, 60))
	TL.spots.kitchen = cf
	return m
end

function B.bedroom(parent, cf)
	local m = TL.room(parent, cf, 26, 24, 11, { name = "Bedroom", floor = C3(175, 130, 90), wall = C3(170, 200, 230) })
	local back = cf * CF(0, 0, -12)
	-- bed
	local bed = back * CF(-6, 0, 5)
	P(m, V(6, 1.6, 10), bed * CF(0, 1.2, 0), C3(140, 95, 60), M.Wood)
	P(m, V(5.8, 1, 9.6), bed * CF(0, 2.4, 0.2), C3(250, 250, 250), M.Fabric)
	P(m, V(5.9, 0.6, 6.4), bed * CF(0, 3, 1.8), C3(60, 120, 200), M.Fabric)
	P(m, V(4, 0.9, 2), bed * CF(0, 3.2, -3.6), C3(250, 250, 250), M.Fabric)
	P(m, V(6.4, 5, 0.6), bed * CF(0, 2.6, -5), C3(120, 80, 50), M.Wood)
	TL.spots.bed = bed
	-- nightstand + lamp, desk with chair, mirror (for "looks old" reveal), wardrobe, poster, window, toys
	P(m, V(2.4, 2.4, 2.4), back * CF(-11, 1.2, 1.6), C3(120, 80, 50), M.Wood)
	local lampB = P(m, V(1.2, 1.2, 1.2), back * CF(-11, 3.2, 1.6), C3(255, 225, 160), M.Neon)
	local l = Instance.new("PointLight"); l.Range, l.Brightness, l.Color = 12, 0.8, C3(255, 210, 150); l.Parent = lampB
	local dk = back * CF(6, 0, 1.8)
	P(m, V(7, 0.4, 3), dk * CF(0, 3, 0), C3(220, 190, 140), M.Wood)
	for _, x in { -3.2, 3.2 } do P(m, V(0.4, 3, 2.8), dk * CF(x, 1.5, 0), C3(220, 190, 140), M.Wood) end
	chair(m, dk * CF(0, 0, 2.4) * A(0, math.pi, 0), C3(200, 60, 60))
	for i = 0, 2 do P(m, V(1.8, 0.25, 2.4), dk * CF(-2 + i * 0.1, 3.33 + i * 0.25, 0), ({ C3(240, 80, 80), C3(80, 150, 240), C3(250, 200, 60) })[i + 1]) end
	-- mirror on the right wall
	local mr = cf * CF(12.6, 0, 3) * A(0, -math.pi / 2, 0)
	P(m, V(4.4, 8, 0.3), mr * CF(0, 5, 0.1), C3(140, 95, 60), M.Wood)
	local glass = P(m, V(3.8, 7.4, 0.1), mr * CF(0, 5, -0.1), C3(210, 225, 235), M.Glass); glass.Reflectance = 0.6
	TL.spots.mirror = mr * CF(0, 0, -4) -- stand here facing the mirror (+Z of this cf faces away)
	P(m, V(6, 10, 3), back * CF(10, 5, 9) * A(0, 0, 0), C3(150, 100, 65), M.Wood).CFrame = cf * CF(10.8, 5, -3) * A(0, math.pi / 2, 0)
	local po = P(m, V(4, 5, 0.1), back * CF(0, 7, 0.35), C3(30, 40, 90)); po.CFrame = back * CF(0, 7, 0.35) * A(0, math.pi, 0)
	TL.label(po, "SPACE\nHERO", C3(255, 220, 80), { font = Enum.Font.GothamBlack })
	wallWindow(m, cf * CF(-13, 6, -2) * A(0, -math.pi / 2, 0), 5, 5, C3(250, 210, 80))
	P(m, V(1.4, 1.4, 1.4), cf * CF(2, 0.7, 6), C3(240, 80, 80), nil, "ball")
	P(m, V(2, 1, 1.2), cf * CF(4, 0.5, 7), C3(60, 150, 240))
	picture(m, back * CF(-6, 7.6, 0.45) * A(0, math.pi, 0), 2.4, 3, "family")
	TL.door(m, cf * CF(6, 3.4, 11.9), C3(250, 250, 245))
	TL.spots.bedroom = cf
	return m
end

---------------------------------------------------------------- hospital room, bakery counter
function B.hospitalRoom(parent, cf)
	local m = TL.room(parent, cf, 26, 22, 11, { name = "HospitalRoom", floor = C3(225, 230, 230), floorMat = M.Concrete, wall = C3(220, 235, 240) })
	local back = cf * CF(0, 0, -11)
	local bed = back * CF(0, 0, 6)
	P(m, V(5, 2.6, 10), bed * CF(0, 1.9, 0), C3(230, 230, 235), M.Metal)
	P(m, V(4.8, 0.8, 9.6), bed * CF(0, 3.5, 0), C3(250, 250, 250), M.Fabric)
	P(m, V(4.9, 0.5, 6), bed * CF(0, 4, 1.8), C3(150, 190, 220), M.Fabric)
	P(m, V(3.4, 0.9, 1.6), bed * CF(0, 4.2, -3.8), C3(250, 250, 250), M.Fabric)
	TL.spots.hospitalBed = bed
	local mon = back * CF(5, 0, 1.6)
	P(m, V(0.3, 6, 0.3), mon * CF(0, 3, 0), C3(180, 180, 185), M.Metal)
	P(m, V(2.6, 2, 0.6), mon * CF(0, 6.4, 0), C3(40, 40, 45))
	P(m, V(2.2, 1.6, 0.1), mon * CF(0, 6.4, 0.35), C3(30, 220, 120), M.Neon)
	P(m, V(0.2, 7, 0.2), back * CF(-4.5, 3.5, 2), C3(190, 190, 195), M.Metal)
	P(m, V(1, 1.4, 0.4), back * CF(-4.5, 7, 2), C3(220, 235, 250), M.Glass)
	wallWindow(m, cf * CF(-13, 6, 0) * A(0, -math.pi / 2, 0), 7, 5, C3(150, 200, 210))
	chair(m, cf * CF(7, 0, 4) * A(0, 0.6, 0), C3(90, 150, 200))
	TL.door(m, cf * CF(13, 3.4, 5) * A(0, math.pi / 2, 0), C3(240, 240, 240))
	TL.spots.hospitalRoom = cf
	return m
end

function B.bakeryInside(parent, cf)
	local m = TL.room(parent, cf, 28, 20, 12, { name = "BakeryInside", floor = C3(150, 100, 70), floorMat = M.WoodPlanks, wall = C3(250, 236, 215) })
	local back = cf * CF(0, 0, -10)
	P(m, V(18, 3.6, 3), back * CF(0, 1.8, 6), C3(150, 95, 60), M.Wood)
	P(m, V(18, 3, 2.6), back * CF(0, 5.1, 6), C3(200, 225, 235), M.Glass).Transparency = 0.5
	for i = 0, 7 do P(m, V(1.6, 0.8, 1.6), back * CF(-7 + i * 2, 4, 6) * A(0, 0, math.pi / 2), ({ C3(250, 200, 210), C3(120, 70, 50), C3(255, 240, 200) })[i % 3 + 1], nil, "cyl") end
	for _, y in { 4.2, 6.6 } do
		P(m, V(16, 0.3, 1.6), back * CF(0, y, 1.1), C3(130, 85, 55), M.Wood)
		for i = 0, 6 do P(m, V(1.6, 0.8, 0.9), back * CF(-6.6 + i * 2.2, y + 0.55, 1.1), C3(205, 150, 80), nil, "sphere") end
	end
	local menu = P(m, V(12, 3, 0.2), back * CF(0, 9.9, 0.4), C3(40, 50, 45)); menu.CFrame = back * CF(0, 9.9, 0.4) * A(0, math.pi, 0)
	TL.label(menu, "BREAD $2  CAKE $5\nCOOKIE $1", C3(255, 255, 255), { pps = 50 })
	P(m, V(1.6, 1.2, 1.4), back * CF(7, 4.2, 6), C3(60, 60, 65), M.Metal) -- till
	TL.spots.bakeryCounter = back * CF(0, 0, 9) -- customer mark facing the counter (-Z)
	TL.spots.bakery = cf
	return m
end

return "interiors ok"
