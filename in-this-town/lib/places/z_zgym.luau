-- School gym set up for picture day (loads after z_town). cf = floor centre; backdrop at local -Z, camera side +Z.
local TL = _G.TL
local V, CF, C3, M = TL.V, TL.CF, TL.C3, TL.M
local P, B = TL.part, TL.B
local A = CFrame.Angles

function B.gym(parent, cf)
	local m = TL.room(parent, cf, 46, 40, 20, { name = "Gym", floor = C3(205, 150, 90), floorMat = M.WoodPlanks, wall = C3(225, 230, 238) })
	local back = cf * CF(0, 0, -20)
	local function board(c, w, h, bg, text, fg, font)
		local p = P(m, V(w, h, 0.2), c, bg)
		TL.label(p, text, fg, { face = Enum.NormalId.Back, pps = 40, font = font or Enum.Font.LuckiestGuy })
		return p
	end
	-- padded lower wall, court lines
	for i = -22, 20, 4 do P(m, V(3.8, 5, 0.4), back * CF(i + 1.9, 2.5, 0.3), (i / 4) % 2 < 1 and C3(45, 80, 160) or C3(55, 95, 185), M.Fabric) end
	for _, s in { -1, 1 } do P(m, V(0.4, 5, 40), cf * CF(s * 22.7, 2.5, 0), C3(45, 80, 160), M.Fabric) end
	P(m, V(46, 0.04, 0.35), cf * CF(0, 0.03, 4), C3(245, 245, 245))
	P(m, V(0.05, 14, 14), cf * CF(0, 0.02, 4) * A(0, 0, math.pi / 2), C3(190, 60, 50), nil, "cyl")
	P(m, V(0.07, 13, 13), cf * CF(0, 0.025, 4) * A(0, 0, math.pi / 2), C3(205, 150, 90), M.WoodPlanks, "cyl")
	-- picture day backdrop on a stand, with banner
	for _, x in { -9, 9 } do P(m, V(0.4, 12, 0.4), back * CF(x, 6, 3), C3(60, 60, 66), M.Metal); P(m, V(2.4, 0.3, 2.4), back * CF(x, 0.15, 3), C3(60, 60, 66), M.Metal) end
	P(m, V(18, 11.4, 0.3), back * CF(0, 6, 2.7), C3(90, 140, 205), M.Fabric)
	local rng = Random.new(5)
	for i = 1, 40 do local d = rng:NextNumber(0.5, 1.8); local p = P(m, V(d, d, 0.1), back * CF(rng:NextNumber(-8, 8), rng:NextNumber(1.2, 10.8), 2.88), C3(130, 175, 230), nil, "sphere"); p.Transparency = 0.45 end
	board(back * CF(0, 13.6, 3), 15, 2.6, C3(250, 210, 60), "PICTURE DAY!", C3(180, 40, 40))
	board(back * CF(-15.5, 11.5, 0.6), 8, 3.4, C3(250, 248, 240), "SMILE!\nNO PRESSURE", C3(40, 60, 120), Enum.Font.FredokaOne)
	board(back * CF(15.5, 11.5, 0.6), 8, 3.4, C3(250, 248, 240), "THINK HAPPY\nTHOUGHTS", C3(60, 120, 60), Enum.Font.FredokaOne)
	-- basketball hoops
	for _, s in { -1, 1 } do
		local h = cf * CF(s * 22.2, 11, 6)
		P(m, V(0.3, 3.6, 5), h, C3(250, 250, 250))
		P(m, V(0.35, 1.2, 1.6), h * CF(0, -0.6, 0), C3(220, 70, 40))
		for i = 0, 9 do local a = i / 10 * math.pi * 2; P(m, V(0.35, 0.18, 0.5), h * CF(-s * (1.2 + math.cos(a) * 0.9), -1.2, math.sin(a) * 0.9) * A(0, -a, 0), C3(235, 100, 30)) end
	end
	-- stage lights beside the backdrop
	for _, x in { -12, 12 } do
		local l = back * CF(x, 0, 7)
		P(m, V(0.3, 7, 0.3), l * CF(0, 3.5, 0), C3(40, 40, 45), M.Metal)
		P(m, V(2.2, 2.6, 0.8), l * CF(0, 7.6, 0) * A(-0.2, x < 0 and 0.5 or -0.5, 0), C3(40, 40, 45), M.Metal)
		P(m, V(1.9, 2.3, 0.2), l * CF(0, 7.6, 0) * A(-0.2, x < 0 and 0.5 or -0.5, 0) * CF(0, 0, 0.45), C3(255, 245, 215), M.Neon)
	end
	-- door on the right wall, with exit sign
	local dr = cf * CF(22.8, 0, -4) * A(0, math.pi / 2, 0)
	TL.door(m, dr * CF(0, 4, 0), C3(160, 50, 45), 5, 7.6, true)
	local ex = P(m, V(0.2, 1.1, 2.8), cf * CF(22.6, 9.2, -4), C3(30, 160, 80), M.Neon)
	TL.label(ex, "EXIT", C3(255, 255, 255), { face = Enum.NormalId.Left, pps = 60 })
	-- front wall: bleachers and a trophy shelf
	for i = 0, 2 do P(m, V(30, 1.1, 1.8), cf * CF(0, 0.55 + i * 1.1, 15.4 + i * 1.6), C3(150, 105, 65), M.Wood) end
	TL.spots.gym = cf
	return m
end

local inside = TL.root:FindFirstChild("Interiors") or TL.folder("Interiors")
B.gym(inside, CF(1260, 0.1, 0))
return "gym ok"
