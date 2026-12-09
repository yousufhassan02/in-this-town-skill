-- Burger Barn restaurant interior (loads after z_town). cf = floor centre; counter along local -Z, camera side +Z.
local TL = _G.TL
local V, CF, C3, M = TL.V, TL.CF, TL.C3, TL.M
local P, B = TL.part, TL.B
local A = CFrame.Angles

local function sign(m, cf, w, h, text, bg, fg, font)
	local p = P(m, V(w, h, 0.2), cf, bg)
	TL.label(p, text, fg, { face = Enum.NormalId.Back, pps = 50, font = font or Enum.Font.FredokaOne })
	for _, y in { -1, 1 } do P(m, V(w + 0.4, 0.2, 0.3), cf * CF(0, y * (h / 2 + 0.1), 0), C3(90, 40, 30)) end
	for _, x in { -1, 1 } do P(m, V(0.2, h + 0.4, 0.3), cf * CF(x * (w / 2 + 0.1), 0, 0), C3(90, 40, 30)) end
	return p
end
-- upright flat cylinder (disk lying flat): size.X = thickness
local function disk(m, cf, d, t, color, mat) return P(m, V(t, d, d), cf * A(0, 0, math.pi / 2), color, mat, "cyl") end
B.disk = disk
-- a burger with n pickle slices stacked on it; returns {part, offset} list relative to the plate centre
function B.burger(m, cf, n)
	local list = {}
	local function add(p) table.insert(list, { p, cf:Inverse() * p.CFrame }) return p end
	add(disk(m, cf * CF(0, 0.06, 0), 2.2, 0.12, C3(250, 250, 250)))
	add(disk(m, cf * CF(0, 0.34, 0), 1.6, 0.44, C3(224, 160, 80)))
	add(disk(m, cf * CF(0, 0.68, 0), 1.7, 0.26, C3(95, 55, 35)))
	add(P(m, V(1.5, 0.08, 1.5), cf * CF(0, 0.84, 0) * A(0, 0.7, 0), C3(250, 200, 50)))
	local y = 0.94
	local rng = Random.new(n * 13 + 1)
	for i = 1, n do
		local off = CF(rng:NextNumber(-0.18, 0.18), y, rng:NextNumber(-0.18, 0.18))
		add(disk(m, cf * off, 1.05, 0.13, i % 2 == 0 and C3(112, 160, 50) or C3(80, 130, 38)))
		add(disk(m, cf * off * CF(0, 0.02, 0), 0.6, 0.12, C3(170, 200, 90)))
		y += 0.14
	end
	local top = add(P(m, V(1.75, 1.0, 1.75), cf * CF(0, y + 0.3, 0), C3(220, 150, 70), nil, "sphere"))
	add(P(m, V(0.12, 0.7, 0.12), cf * CF(0, y + 1.0, 0), C3(200, 160, 110), M.Wood))
	add(P(m, V(0.6, 0.45, 0.45), cf * CF(0, y + 1.45, 0), C3(90, 140, 45), nil, "sphere"))
	return list
end

function B.burgerBarn(parent, cf)
	local m = TL.room(parent, cf, 36, 30, 14, { name = "BurgerBarn", floor = C3(235, 230, 220), floorMat = M.Concrete, wall = C3(250, 226, 170) })
	local back = cf * CF(0, 0, -15)
	for x = -8, 8 do for z = -6, 6 do if (x + z) % 2 == 0 then P(m, V(2, 0.05, 2), cf * CF(x * 2, 0.03, z * 2), C3(190, 55, 45)) end end end
	-- red tiled lower wall and trim
	P(m, V(36, 4.2, 0.2), back * CF(0, 2.1, 0.15), C3(190, 50, 40))
	P(m, V(36, 0.35, 0.3), back * CF(0, 4.35, 0.2), C3(250, 250, 245))
	for _, s in { -1, 1 } do
		P(m, V(0.2, 4.2, 30), cf * CF(s * 17.85, 2.1, 0), C3(190, 50, 40))
		P(m, V(0.3, 0.35, 30), cf * CF(s * 17.8, 4.35, 0), C3(250, 250, 245))
	end
	sign(m, back * CF(0, 12.1, 0.5), 16, 2.6, "BURGER BARN", C3(180, 35, 30), C3(255, 225, 80), Enum.Font.LuckiestGuy)
	sign(m, back * CF(-7.2, 8.7, 0.45), 8, 3.4, "BURGER $4\nFRIES $2\nDRINK $1", C3(35, 40, 38), C3(255, 255, 255))
	sign(m, back * CF(7.2, 8.7, 0.45), 8, 3.4, "PICKLES\nON EVERYTHING", C3(60, 120, 45), C3(255, 255, 220), Enum.Font.LuckiestGuy)
	sign(m, back * CF(0, 8.7, 0.45), 5, 2.6, "ORDER\nFAST", C3(250, 245, 230), C3(180, 35, 30))
	-- kitchen hatch with grill behind the cook
	P(m, V(9, 0.3, 2), back * CF(-8, 3.6, 1.2), C3(180, 185, 190), M.Metal)
	P(m, V(9, 3.4, 1.8), back * CF(-8, 1.8, 1.2), C3(150, 155, 160), M.Metal)
	for i = 0, 3 do disk(m, back * CF(-11 + i * 2, 3.85, 1.2), 1.3, 0.2, C3(100, 60, 40)) end
	P(m, V(9, 1.4, 2), back * CF(-8, 6.2, 1.1), C3(170, 175, 180), M.Metal)
	-- order counter
	local ct = cf * CF(0, 0, -7)
	P(m, V(20, 3, 2.6), ct * CF(0, 1.5, 0), C3(160, 40, 35))
	P(m, V(20.6, 0.35, 3.1), ct * CF(0, 3.15, 0), C3(245, 240, 228))
	for x = -8, 8, 4 do P(m, V(2.8, 1.8, 0.1), ct * CF(x, 1.5, 1.36), C3(250, 215, 90)) end
	P(m, V(1.8, 1.1, 1.3), ct * CF(-4.6, 3.9, 0), C3(60, 60, 66), M.Metal) -- till
	P(m, V(1.5, 0.9, 0.15), ct * CF(-4.6, 4.8, -0.3) * A(-0.25, 0, 0), C3(60, 200, 120), M.Neon)
	P(m, V(20.6, 0.12, 0.35), ct * CF(0, 3.36, -1.4), C3(190, 45, 40))
	for _, x in { -3, 3.1 } do
		P(m, V(1.9, 0.14, 1.3), ct * CF(x, 3.4, -0.5), C3(190, 45, 40))
		P(m, V(0.6, 0.65, 0.35), ct * CF(x - 0.4, 3.75, -0.5), C3(220, 40, 30))
		for i = 0, 5 do P(m, V(0.1, 0.55, 0.1), ct * CF(x - 0.62 + i * 0.09, 4.15 + (i % 3) * 0.07, -0.5) * A(0, 0, (i - 2.5) * 0.07), C3(250, 205, 70)) end
		P(m, V(0.7, 0.5, 0.5), ct * CF(x + 0.45, 3.72, -0.5) * A(0, 0, math.pi / 2), C3(245, 245, 245), nil, "cyl")
	end
	-- giant pickle jar
	local jar = ct * CF(6, 3.33, 0)
	for i = 0, 8 do
		local a = i * 2.4
		P(m, V(0.5, 1.5, 0.5), jar * CF(math.cos(a) * 0.55, 0.85 + (i % 3) * 0.3, math.sin(a) * 0.55) * A(math.sin(a) * 0.3, 0, math.cos(a) * 0.3), C3(95, 140, 45), nil, "sphere")
	end
	local gl = disk(m, jar * CF(0, 1.3, 0), 2.2, 2.6, C3(200, 235, 210), M.Glass); gl.Transparency = 0.7; gl.CastShadow = false
	disk(m, jar * CF(0, 2.75, 0), 2.35, 0.35, C3(200, 40, 35))
	-- booths on both sides, tables with ketchup
	TL.spots.booths = {}
	for _, s in { -1, 1 } do
		for _, z in { 0, 8 } do
			local t = cf * CF(s * 12.5, 0, z)
			P(m, V(4.4, 0.3, 3), t * CF(0, 2.5, 0), C3(250, 248, 240))
			P(m, V(0.5, 2.4, 0.5), t * CF(0, 1.2, 0), C3(160, 160, 165), M.Metal)
			for _, dz in { -1, 1 } do
				P(m, V(5, 1.4, 1.8), t * CF(0, 0.9, dz * 2.7), C3(185, 45, 40), M.Fabric)
				P(m, V(5, 3.4, 0.6), t * CF(0, 2.6, dz * 3.7), C3(165, 38, 35), M.Fabric)
			end
			P(m, V(0.45, 1, 0.45), t * CF(1.4, 3.15, 0.5), C3(220, 30, 25))
			P(m, V(0.45, 1, 0.45), t * CF(0.7, 3.15, 0.5), C3(245, 200, 30))
			table.insert(TL.spots.booths, t)
		end
	end
	for _, x in { -17.6, 17.6 } do
		for _, z in { -6, 4 } do
			local w = cf * CF(x, 8.4, z)
			P(m, V(0.2, 5, 6), w, C3(190, 228, 255)).CastShadow = false
			P(m, V(0.35, 0.3, 6.5), w * CF(0, 2.6, 0), C3(250, 250, 248)); P(m, V(0.35, 0.3, 6.5), w * CF(0, -2.6, 0), C3(250, 250, 248))
			P(m, V(0.35, 5.2, 0.3), w, C3(250, 250, 248))
		end
	end
	-- front wall: glass door, windows and a house rule (seen from behind the counter)
	local fr = cf * CF(0, 0, 14.9)
	P(m, V(36, 4.2, 0.2), fr * CF(0, 2.1, -0.05), C3(190, 50, 40))
	TL.door(m, fr * CF(0, 3.5, -0.25), C3(190, 50, 40), 6, 6.6, true)
	for _, x in { -10, 10 } do
		P(m, V(8, 5, 0.15), fr * CF(x, 7.4, -0.1), C3(190, 228, 255)).CastShadow = false
		P(m, V(8.5, 0.3, 0.3), fr * CF(x, 4.8, -0.2), C3(250, 250, 248)); P(m, V(8.5, 0.3, 0.3), fr * CF(x, 10, -0.2), C3(250, 250, 248))
		P(m, V(0.3, 5.2, 0.3), fr * CF(x, 7.4, -0.2), C3(250, 250, 248))
	end
	local rule = P(m, V(12, 2.4, 0.2), fr * CF(0, 9.6, -0.35), C3(250, 245, 230))
	TL.label(rule, "0 WORDS?\nWE CANNOT HELP YOU", C3(180, 35, 30), { face = Enum.NormalId.Front, pps = 50 })
	TL.spots.barn = cf
	TL.spots.barnCounter = ct
	return m
end

local inside = TL.root:FindFirstChild("Interiors") or TL.folder("Interiors")
B.burgerBarn(inside, CF(1180, 0.1, 0))
---------------------------------------------------------------- outdoor detail: clouds and grass tufts in the park and lawns
local cl = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds", workspace.Terrain)
cl.Cover, cl.Density, cl.Color = 0.58, 0.5, C3(255, 255, 255)
local tf = TL.folder("Tufts")
local rng = Random.new(21)
local pc = TL.spots.park
for i = 1, 1400 do
	local x, z = rng:NextNumber(-60, 60), rng:NextNumber(-39, 39)
	if math.abs(x) > 4 and math.abs(z) > 4 and Vector2.new(x, z).Magnitude > 10.5 and (V(x, 0, z) - V(38, 0, 22)).Magnitude > 16 and (V(x, 0, z) - V(-40, 0, 20)).Magnitude > 10 then
		local base = pc * CF(x, -0.25, z)
		for k = -1, 1 do
			local h = rng:NextNumber(0.35, 0.75)
			local w = TL.wedge(tf, V(0.06, h, 0.22), base * A(0, rng:NextNumber(0, 6.3), 0) * CF(k * 0.18, h / 2, 0) * A(0, 0, k * -0.3), C3(90 + rng:NextInteger(0, 30), 160 + rng:NextInteger(0, 35), 65), M.Grass)
			w.CastShadow = false
		end
		if i % 11 == 0 then P(tf, V(0.28, 0.28, 0.28), base * CF(0.3, 0.55, 0.2), ({ C3(255, 255, 255), C3(255, 215, 70), C3(240, 120, 170) })[i % 3 + 1], nil, "ball").CastShadow = false end
	end
end
return "burger ok"
