-- Town buildings, each modelled (not just labelled): bakery, pharmacy, grocery store, bank, city hall, library,
-- police station, fire station, hospital, school. cf = ground centre of the footprint, front faces -Z local.
local TL = _G.TL
local V, CF, C3, M = TL.V, TL.CF, TL.C3, TL.M
local P, W, B = TL.part, TL.wedge, TL.B
local A = CFrame.Angles
local CS = game:GetService("CollectionService")

local function bigSign(m, cf, w, h, text, bg, fg, o)
	o = o or {}
	o.font = o.font or Enum.Font.FredokaOne
	o.pps = o.pps or 50
	return TL.sign(m, V(w, h, 0.4), cf, bg, text, fg, o)
end
local function columns(m, cf, n, span, h, r, color)
	for i = 0, n - 1 do
		local x = -span / 2 + i * span / (n - 1)
		P(m, V(r * 1.4, 0.8, r * 1.4), cf * CF(x, 0.4, 0), color, M.Marble)
		P(m, V(h, r, r), cf * CF(x, h / 2 + 0.8, 0) * A(0, 0, math.pi / 2), color, M.Marble, "cyl")
		P(m, V(r * 1.4, 0.8, r * 1.4), cf * CF(x, h + 1.2, 0), color, M.Marble)
	end
end
local function steps(m, cf, w, n, color)
	for i = 1, n do P(m, V(w, 0.5 * (n - i + 1), 1.2), cf * CF(0, 0.25 * (n - i + 1), -(i - 1) * 1.2), color or C3(200, 198, 190), M.Concrete) end
end

function B.bakery(parent, cf)
	local m = TL.building(parent, cf, { name = "Bakery", w = 26, d = 20, h = 18, floors = 2, wall = C3(196, 120, 90), trim = C3(252, 246, 232), shopfront = true, doorX = 9, doorColor = C3(120, 70, 40), awning = C3(220, 70, 80), roof = "gable", roofColor = C3(110, 60, 50) })
	local f = cf * CF(0, 0, -10.15)
	bigSign(m, f * CF(-2, 10.6, -0.4), 14, 2.8, "BAKERY", C3(255, 246, 225), C3(150, 60, 50), { border = C3(150, 60, 50) })
	-- display: shelves with cakes and bread inside the window
	for _, y in { 2.4, 4.4 } do P(m, V(16, 0.3, 1.4), f * CF(-2, y, -0.9), C3(170, 120, 80), M.Wood) end
	local cols = { C3(250, 200, 210), C3(255, 240, 200), C3(120, 70, 50), C3(250, 250, 245), C3(240, 160, 90) }
	for i = 0, 6 do
		local x = -9 + i * 2.3
		P(m, V(0.9, 1.4, 1.4), f * CF(x, 3.1, -0.9) * A(0, 0, math.pi / 2), cols[i % 5 + 1], nil, "cyl")
		P(m, V(0.3, 0.3, 0.3), f * CF(x, 3.85, -0.9), C3(220, 40, 50), nil, "ball")
		P(m, V(1.6, 0.7, 0.9), f * CF(x, 4.95, -0.9), C3(205, 150, 80), nil, "sphere") -- bread loaf
	end
	-- giant bread on the sign arm, chalkboard, cafe table
	P(m, V(4, 1.8, 1.8), f * CF(-12.5, 13, -1.2), C3(210, 150, 80), nil, "sphere")
	for i = -1, 1 do P(m, V(0.25, 0.3, 1.9), f * CF(-12.5 + i * 0.9, 13.8, -1.2) * A(0, 0, 0.3), C3(240, 210, 160)) end
	local cb = P(m, V(2.6, 3.4, 0.2), f * CF(5.5, 2.2, -2.5) * A(-0.12, 0, 0), C3(40, 50, 45))
	TL.label(cb, "FRESH\nBREAD\n$2", C3(255, 255, 255), { pps = 80 })
	for _, x in { -6, 2 } do
		P(m, V(0.4, 2.8, 0.4), f * CF(x, 1.4, -5), C3(60, 60, 60), M.Metal)
		P(m, V(0.2, 3, 3), f * CF(x, 2.9, -5) * A(0, 0, math.pi / 2), C3(250, 250, 250), nil, "cyl")
		for _, dx in { -2, 2 } do P(m, V(1.4, 0.3, 1.4), f * CF(x + dx, 1.8, -5), C3(220, 70, 80)); P(m, V(0.2, 1.8, 0.2), f * CF(x + dx, 0.9, -5), C3(60, 60, 60), M.Metal) end
	end
	return m
end

function B.pharmacy(parent, cf)
	local m = TL.building(parent, cf, { name = "Pharmacy", w = 24, d = 20, h = 16, floors = 2, wall = C3(245, 245, 240), mat = M.SmoothPlastic, trim = C3(40, 150, 90), shopfront = true, doorX = 8, doorColor = C3(40, 150, 90), awning = C3(40, 150, 90) })
	local f = cf * CF(0, 0, -10.15)
	bigSign(m, f * CF(-2, 9.6, -0.4), 13, 2.6, "PHARMACY", C3(40, 150, 90), C3(255, 255, 255), { border = C3(30, 110, 70) })
	-- neon green cross on an arm
	local cx = f * CF(10, 12.5, -2.2)
	P(m, V(0.3, 0.3, 2.2), f * CF(10, 12.5, -1.1), C3(60, 60, 60), M.Metal)
	P(m, V(1.2, 3.6, 0.5), cx, C3(40, 230, 110), M.Neon); P(m, V(3.6, 1.2, 0.5), cx, C3(40, 230, 110), M.Neon)
	-- shelves of boxes behind the glass
	for _, y in { 1.6, 3.3, 5 } do
		P(m, V(15, 0.25, 1.2), f * CF(-2, y, -0.9), C3(230, 230, 230))
		for i = 0, 9 do P(m, V(1, 1.1, 0.8), f * CF(-8.6 + i * 1.5, y + 0.7, -0.9), ({ C3(240, 80, 80), C3(80, 140, 240), C3(250, 250, 250), C3(250, 200, 60) })[i % 4 + 1]) end
	end
	return m
end

function B.store(parent, cf)
	local m = TL.building(parent, cf, { name = "Store", w = 34, d = 24, h = 14, floors = 1, wall = C3(235, 215, 170), mat = M.Brick, trim = C3(200, 60, 50), shopfront = true, door = false })
	local f = cf * CF(0, 0, -12.15)
	bigSign(m, f * CF(0, 11.4, -0.4), 18, 3, "GROCERY", C3(200, 60, 50), C3(255, 255, 255), { border = C3(150, 40, 35) })
	-- sliding glass doors
	for _, x in { 11.5, 14.5 } do P(m, V(3, 7, 0.3), f * CF(x, 3.5, -0.1), C3(160, 200, 220), M.Glass).Transparency = 0.3 end
	P(m, V(7, 0.6, 0.5), f * CF(13, 7.3, -0.2), C3(200, 60, 50))
	-- produce stands outside
	for k, c in { C3(220, 40, 40), C3(255, 150, 30), C3(250, 220, 60), C3(80, 170, 60) } do
		local x = -14 + k * 4.4
		W(m, V(3.6, 1.6, 2.6), f * CF(x, 2.5, -2.2) * A(0, math.pi, 0), C3(150, 105, 65), M.WoodPlanks)
		P(m, V(3.6, 1.8, 2.6), f * CF(x, 0.9, -2.2), C3(150, 105, 65), M.WoodPlanks)
		for i = 0, 5 do P(m, V(0.7, 0.7, 0.7), f * CF(x - 1.3 + (i % 3) * 1.1, 3 + math.floor(i / 3) * 0.35, -2.6 + math.floor(i / 3) * 0.7), c, nil, "ball") end
	end
	-- carts
	for i = 0, 2 do
		local c = f * CF(7 + i * 0.9, 0, -5)
		P(m, V(2, 1.4, 2.8), c * CF(0, 2.2, 0), C3(190, 195, 205), M.DiamondPlate).Transparency = 0.3
		P(m, V(2, 0.15, 0.15), c * CF(0, 3.4, 1.6), C3(220, 50, 50))
		for _, dx in { -0.8, 0.8 } do for _, dz in { -1.1, 1.1 } do P(m, V(0.3, 0.5, 0.5), c * CF(dx, 0.3, dz) * A(0, 0, math.pi / 2), C3(30, 30, 30), nil, "cyl") end end
	end
	return m
end

function B.bank(parent, cf)
	local m = Instance.new("Model"); m.Name = "Bank"; m.Parent = parent
	local stone = C3(225, 220, 205)
	P(m, V(30, 20, 22), cf * CF(0, 11.5, 0), stone, M.Limestone)
	P(m, V(32, 1.5, 24), cf * CF(0, 0.75, 0), C3(200, 196, 185), M.Marble)
	local f = cf * CF(0, 0, -11)
	steps(m, f * CF(0, 1.4, -1), 22, 4)
	columns(m, f * CF(0, 1.5, -3), 6, 20, 15.5, 1.5, C3(240, 238, 230))
	P(m, V(24, 2, 5), f * CF(0, 18.8, -2.4), stone, M.Limestone)
	for _, sd in { -1, 1 } do W(m, V(5, 4.5, 12), f * CF(sd * 6, 22, -2.4) * A(0, -sd * math.pi / 2, 0), stone, M.Limestone) end
	P(m, V(31, 1.2, 23), cf * CF(0, 22, 0), C3(240, 238, 230), M.Marble)
	bigSign(m, f * CF(0, 18.8, -5), 14, 1.8, "TOWN BANK", C3(30, 40, 60), C3(240, 200, 90), { border = C3(200, 160, 60), font = Enum.Font.GothamBlack })
	TL.door(m, f * CF(0, 5, -0.2), C3(60, 45, 35), 5, 7, true)
	for _, x in { -11, 11 } do B.win(m, f * CF(x, 7, -0.1), 3, 7, C3(240, 238, 230)) end
	-- gold dollar emblem and ATM
	local em = P(m, V(0.4, 3, 3), f * CF(0, 22, -5.2) * A(0, math.pi / 2, 0) * A(0, 0, math.pi / 2), C3(230, 190, 60), M.Metal, "cyl")
	local es = P(m, V(2.4, 2.4, 0.1), f * CF(0, 22, -5.45), C3(230, 190, 60), M.Metal); es.Transparency = 1
	TL.label(es, "$", C3(120, 90, 20), { font = Enum.Font.GothamBlack })
	local atm = P(m, V(2.4, 4, 1.4), f * CF(13.5, 3.5, -0.8), C3(60, 70, 85), M.Metal)
	P(m, V(1.4, 1, 0.1), f * CF(13.5, 4.3, -1.55), C3(80, 200, 255), M.Neon)
	return m
end

function B.cityHall(parent, cf)
	local m = Instance.new("Model"); m.Name = "CityHall"; m.Parent = parent
	local stone, white = C3(232, 226, 212), C3(248, 246, 240)
	P(m, V(60, 1.6, 30), cf * CF(0, 0.8, 0), C3(200, 196, 185), M.Marble)
	P(m, V(56, 24, 26), cf * CF(0, 13.6, 0), stone, M.Limestone)
	P(m, V(58, 1.6, 28), cf * CF(0, 26.4, 0), white, M.Marble)
	local f = cf * CF(0, 0, -13)
	for fl = 0, 1 do for i = -3, 3 do if math.abs(i) > 1 or fl == 1 then B.win(m, f * CF(i * 7.4, 7 + fl * 11, -0.1), 3.4, 6.4, white) end end end
	steps(m, f * CF(0, 1.6, -1), 26, 5)
	columns(m, f * CF(0, 1.6, -4), 6, 22, 21, 1.6, white)
	for _, sd in { -1, 1 } do W(m, V(7, 6, 13.5), f * CF(sd * 6.75, 30.2, -4) * A(0, -sd * math.pi / 2, 0), white, M.Marble) end
	P(m, V(28, 2, 8), f * CF(0, 26.2, -4), white, M.Marble)
	-- dome with clock tower
	P(m, V(10, 16, 16), cf * CF(0, 31, 0) * A(0, 0, math.pi / 2), stone, M.Limestone, "cyl")
	P(m, V(16, 16, 16), cf * CF(0, 39, 0), C3(90, 140, 120), M.Metal, "ball")
	P(m, V(6, 2, 2), cf * CF(0, 49, 0) * A(0, 0, math.pi / 2), C3(220, 190, 80), M.Metal, "cyl")
	local clock = P(m, V(0.6, 6.4, 6.4), cf * CF(0, 31, -8.1) * A(0, math.pi / 2, 0) * A(0, 0, 0), white, nil, "cyl")
	clock.CFrame = cf * CF(0, 31, -8.1) * A(0, math.pi / 2, 0)
	P(m, V(0.3, 2.6, 0.3), cf * CF(0, 32.1, -8.5), C3(30, 30, 30)); P(m, V(0.3, 1.8, 0.3), cf * CF(0.7, 31.3, -8.5) * A(0, 0, -1.2), C3(30, 30, 30))
	bigSign(m, f * CF(0, 26.2, -8.1), 18, 2.2, "CITY HALL", white, C3(40, 50, 70), { border = C3(180, 150, 70), font = Enum.Font.GothamBlack })
	TL.door(m, f * CF(0, 6, -0.2), C3(70, 50, 35), 6, 9, true)
	-- flag poles
	for k, x in { -24, 24 } do
		P(m, V(0.5, 26, 0.5), f * CF(x, 13, -16), C3(200, 200, 205), M.Metal)
		local flag = P(m, V(6, 3.6, 0.15), f * CF(x + 3, 23.6, -16), C3(220, 40, 50))
		for i = 0, 3 do P(m, V(6, 0.45, 0.17), f * CF(x + 3, 22.2 + i * 0.9, -16), C3(250, 250, 250)) end
		P(m, V(2.4, 1.6, 0.17), f * CF(x + 1.2, 24.6, -16), C3(40, 60, 150))
	end
	return m
end

function B.library(parent, cf)
	local m = Instance.new("Model"); m.Name = "Library"; m.Parent = parent
	local wall = C3(210, 190, 160)
	P(m, V(36, 18, 22), cf * CF(0, 10, 0), wall, M.Brick)
	P(m, V(38, 1, 24), cf * CF(0, 0.5, 0), C3(200, 196, 185), M.Concrete)
	B.hip(m, cf * CF(0, 19, 0), 38, 24, 7, C3(90, 70, 60))
	local f = cf * CF(0, 0, -11)
	steps(m, f * CF(0, 1, -1), 16, 3)
	columns(m, f * CF(0, 1, -3.2), 4, 12, 13.6, 1.3, C3(240, 236, 225))
	P(m, V(15, 1.6, 4.6), f * CF(0, 16.6, -2.4), C3(240, 236, 225))
	for _, sd in { -1, 1 } do W(m, V(4.6, 3.6, 7.5), f * CF(sd * 3.75, 19.2, -2.4) * A(0, -sd * math.pi / 2, 0), C3(240, 236, 225)) end
	bigSign(m, f * CF(0, 16.6, -4.8), 12, 1.8, "PUBLIC LIBRARY", C3(60, 40, 30), C3(250, 232, 190), { border = C3(150, 110, 60) })
	TL.door(m, f * CF(0, 4.2, -0.2), C3(110, 60, 35), 4.4, 7, true)
	for _, x in { -14, -9, 9, 14 } do B.win(m, f * CF(x, 6, -0.1), 3, 6, C3(240, 236, 225)); B.win(m, f * CF(x, 13.4, -0.1), 3, 4.4, C3(240, 236, 225)) end
	-- hanging banners and book return
	for _, x in { -5.5, 5.5 } do
		local bn = P(m, V(2.2, 5, 0.15), f * CF(x, 11.5, -0.4), C3(40, 90, 160))
		TL.label(bn, "READ", C3(255, 255, 255), { pps = 60 })
	end
	local br = P(m, V(3, 4, 2.4), f * CF(13, 2.6, -6), C3(40, 90, 160), M.Metal)
	local brs = P(m, V(2.6, 1.2, 0.1), f * CF(13, 3.4, -7.25), C3(250, 250, 250)); TL.label(brs, "BOOK RETURN", C3(40, 90, 160), { pps = 80 })
	return m
end

function B.police(parent, cf)
	local m = TL.building(parent, cf, { name = "Police", w = 32, d = 22, h = 18, floors = 2, wall = C3(70, 90, 130), mat = M.Concrete, trim = C3(240, 240, 245), doorX = 0, doorColor = C3(40, 55, 90), double = true, doorW = 5 })
	local f = cf * CF(0, 0, -11.15)
	bigSign(m, f * CF(0, 11.2, -0.4), 13, 2.6, "POLICE", C3(240, 240, 245), C3(30, 50, 110), { border = C3(30, 50, 110), font = Enum.Font.GothamBlack })
	-- badge
	local bd = P(m, V(0.5, 3, 3), f * CF(0, 15.2, -0.4) * A(0, math.pi / 2, 0), C3(230, 190, 60), M.Metal, "cyl")
	P(m, V(1.8, 1.8, 0.2), f * CF(0, 15.2, -0.7) * A(0, 0, math.pi / 4), C3(30, 50, 110))
	-- canopy with blue lamps
	P(m, V(10, 0.6, 5), f * CF(0, 8, -2.4), C3(240, 240, 245))
	for _, x in { -4.4, 4.4 } do P(m, V(0.5, 7.7, 0.5), f * CF(x, 3.9, -4.6), C3(240, 240, 245)); local l = P(m, V(0.9, 1.2, 0.9), f * CF(x, 9, -4.6), C3(60, 120, 255), M.Neon); CS:AddTag(l, "Lamp") end
	B.policeCar(m, f * CF(-11, 0, -9) * A(0, math.pi / 2, 0))
	return m
end

function B.fireStation(parent, cf)
	local m = Instance.new("Model"); m.Name = "FireStation"; m.Parent = parent
	local brick, trim = C3(160, 60, 45), C3(240, 236, 225)
	P(m, V(40, 20, 30), cf * CF(0, 10, 0), brick, M.Brick)
	P(m, V(41, 1.2, 31), cf * CF(0, 20.6, 0), trim)
	local f = cf * CF(0, 0, -15)
	-- two bay doors: left one open (truck visible), right one closed with panels
	P(m, V(14, 13, 0.4), f * CF(-9, 6.6, 0.4), C3(30, 28, 28)) -- dark bay interior
	P(m, V(15.4, 0.8, 0.6), f * CF(-9, 13.4, -0.1), trim)
	P(m, V(14, 2.2, 0.4), f * CF(-9, 12, -0.05), C3(230, 230, 230))
	local closed = f * CF(9, 6.6, -0.05)
	P(m, V(14, 13, 0.3), closed, C3(230, 230, 230))
	for i = 0, 5 do P(m, V(14, 0.15, 0.35), closed * CF(0, -6 + i * 2.2, 0), C3(200, 200, 200)) end
	for i = 0, 3 do P(m, V(2.8, 1.4, 0.35), closed * CF(-5.2 + i * 3.45, 2.6, 0), C3(150, 190, 215), M.Glass) end
	P(m, V(15.4, 0.8, 0.6), f * CF(9, 13.4, -0.1), trim)
	for _, x in { -17, 0, 17 } do P(m, V(1.6, 14, 1), f * CF(x, 7, -0.2), trim) end
	bigSign(m, f * CF(0, 17, -0.4), 20, 2.8, "FIRE STATION", trim, C3(190, 30, 30), { border = C3(120, 40, 30), font = Enum.Font.GothamBlack })
	-- floor number
	local n = P(m, V(3, 3, 0.3), f * CF(0, 17, -0.2), trim); n.CFrame = f * CF(-17, 17, -0.4)
	TL.label(n, "7", C3(190, 30, 30), { font = Enum.Font.GothamBlack })
	-- hose tower and siren
	P(m, V(8, 34, 8), cf * CF(16, 17, 8), brick, M.Brick)
	P(m, V(9, 1, 9), cf * CF(16, 34.4, 8), trim)
	W(m, V(9, 4, 4.5), cf * CF(16, 36.9, 5.75) * A(0, 0, 0), C3(90, 50, 40), M.Slate)
	W(m, V(9, 4, 4.5), cf * CF(16, 36.9, 10.25) * A(0, math.pi, 0), C3(90, 50, 40), M.Slate)
	for _, y in { 22, 28 } do B.win(m, cf * CF(16, y, 3.85), 2.2, 3.4, trim) end
	P(m, V(1.6, 1.6, 2), cf * CF(10, 22, -14.6), C3(220, 40, 30), M.Neon)
	-- apron, truck inside the open bay, hydrant
	P(m, V(36, 0.1, 18), f * CF(0, 0.05, -9), C3(150, 150, 150), M.Concrete)
	B.fireTruck(m, f * CF(-9, 0, 9) * A(0, 0, 0))
	local hy = f * CF(16, 0, -12)
	P(m, V(1.4, 2.6, 1.4), hy * CF(0, 1.3, 0), C3(220, 40, 30), nil, "cyl").CFrame = hy * CF(0, 1.3, 0) * A(0, 0, math.pi / 2)
	P(m, V(1.6, 1.6, 1.6), hy * CF(0, 2.7, 0), C3(220, 40, 30), nil, "ball")
	P(m, V(0.6, 2.4, 0.6), hy * CF(0, 1.8, 0) * A(0, 0, math.pi / 2), C3(200, 30, 25), nil, "cyl")
	return m
end

function B.hospital(parent, cf)
	local m = Instance.new("Model"); m.Name = "Hospital"; m.Parent = parent
	local white, blue = C3(245, 247, 250), C3(80, 140, 200)
	P(m, V(50, 40, 28), cf * CF(0, 20, 0), white, M.SmoothPlastic)
	P(m, V(30, 14, 30), cf * CF(-34, 7, 2), white, M.SmoothPlastic)
	local f = cf * CF(0, 0, -14.15)
	for fl = 1, 4 do -- blue glass bands
		P(m, V(46, 4, 0.3), f * CF(0, 6 + fl * 7.4, 0), C3(120, 170, 215), M.Glass)
		for x = -22, 22, 4.6 do P(m, V(0.4, 4, 0.4), f * CF(x, 6 + fl * 7.4, -0.05), white) end
	end
	P(m, V(18, 9, 0.3), f * CF(0, 4.5, 0), C3(140, 185, 220), M.Glass)
	for _, x in { -2.2, 2.2 } do P(m, V(4.2, 7, 0.3), f * CF(x, 3.5, -0.1), C3(170, 210, 230), M.Glass).Transparency = 0.25 end
	P(m, V(22, 0.8, 10), f * CF(0, 9.4, -5), white)
	for _, x in { -10, 10 } do P(m, V(0.8, 9, 0.8), f * CF(x, 4.6, -9.6), white) end
	bigSign(m, f * CF(0, 11.8, -9.6), 16, 2.4, "HOSPITAL", white, C3(210, 30, 40), { border = C3(210, 30, 40), font = Enum.Font.GothamBlack })
	local cx = f * CF(0, 36, -0.4)
	P(m, V(3, 9, 0.6), cx, C3(230, 30, 40), M.Neon); P(m, V(9, 3, 0.6), cx, C3(230, 30, 40), M.Neon)
	local er = P(m, V(10, 2.2, 0.3), cf * CF(-34, 11.2, -13.2), C3(210, 30, 40)); TL.label(er, "EMERGENCY", C3(255, 255, 255), { font = Enum.Font.GothamBlack })
	P(m, V(12, 8, 0.3), cf * CF(-34, 4, -13.1), C3(150, 190, 215), M.Glass)
	B.ambulance(m, cf * CF(-34, 0, -24) * A(0, math.pi, 0))
	return m
end

function B.school(parent, cf, name)
	local m = Instance.new("Model"); m.Name = "School"; m.Parent = parent
	local brick, trim = C3(170, 85, 60), C3(245, 240, 225)
	P(m, V(80, 22, 30), cf * CF(0, 11, 0), brick, M.Brick)
	P(m, V(82, 1.4, 32), cf * CF(0, 22.6, 0), trim)
	P(m, V(82, 1, 32), cf * CF(0, 0.5, 0), C3(160, 160, 160), M.Concrete)
	local f = cf * CF(0, 0, -15.15)
	for fl = 0, 1 do for x = -36, 36, 6 do if math.abs(x) > 8 or fl == 1 then B.win(m, f * CF(x, 6 + fl * 10, 0), 3.6, 5, trim) end end end
	P(m, V(82, 0.6, 0.6), f * CF(0, 11, -0.1), trim)
	-- entrance block with gable, clock and name
	P(m, V(18, 26, 6), f * CF(0, 13, -2.8), C3(180, 95, 70), M.Brick)
	for _, sd in { -1, 1 } do W(m, V(6, 6, 9.5), f * CF(sd * 4.75, 29, -2.8) * A(0, -sd * math.pi / 2, 0), trim) end
	local ck = P(m, V(0.5, 4.4, 4.4), f * CF(0, 28.6, -5.9) * A(0, math.pi / 2, 0), trim, nil, "cyl")
	P(m, V(0.2, 1.6, 0.2), f * CF(0, 29.2, -6.2), C3(30, 30, 30)); P(m, V(1.2, 0.2, 0.2), f * CF(0.5, 28.6, -6.2), C3(30, 30, 30))
	bigSign(m, f * CF(0, 21.5, -6.1), 16, 3.2, name or "MAPLE\nELEMENTARY", trim, C3(40, 60, 120), { border = C3(40, 60, 120), font = Enum.Font.GothamBlack })
	TL.door(m, f * CF(0, 4.4, -5.95), C3(40, 80, 150), 7, 8, true)
	B.win(m, f * CF(0, 13, -5.95), 8, 4, trim)
	steps(m, f * CF(0, 1, -6.4), 14, 2)
	-- flag pole, bike rack, bus, playground, tree line
	P(m, V(0.5, 30, 0.5), f * CF(-14, 15, -14), C3(200, 200, 205), M.Metal)
	P(m, V(6, 3.6, 0.15), f * CF(-11, 27.6, -14), C3(220, 40, 50))
	for i = 0, 3 do P(m, V(6, 0.45, 0.17), f * CF(-11, 26.2 + i * 0.9, -14), C3(250, 250, 250)) end
	P(m, V(2.4, 1.6, 0.17), f * CF(-12.8, 28.6, -14), C3(40, 60, 150))
	for i = 0, 5 do P(m, V(0.2, 2.4, 2.4), f * CF(14 + i * 1.2, 1.2, -9) * A(0, 0, math.pi / 2) * A(0, 0, 0), C3(60, 60, 70), M.Metal, "cyl").CFrame = f * CF(14 + i * 1.2, 1.2, -9) * A(0, math.pi / 2, 0) * A(0, 0, math.pi / 2) end
	B.schoolBus(m, f * CF(26, 0, -26) * A(0, math.pi / 2, 0))
	B.playground(m, cf * CF(-64, 0, -8))
	return m
end

return "buildings ok"
