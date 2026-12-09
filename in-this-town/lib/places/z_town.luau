-- Town layout: places every builder, fills the world, and records named spots (TL.spots) for staging.
-- Main Street runs along X at z=0. North side: shops and civic buildings. South side: school, park, houses.
-- Hill Road (z=130) has the mansion row. Maple Lane (z=-160) has family houses. Interiors stand apart at x>=1000.
local TL = _G.TL
local V, CF, C3, M = TL.V, TL.CF, TL.C3, TL.M
local P, W, B = TL.part, TL.wedge, TL.B
local A = CFrame.Angles
local CS = game:GetService("CollectionService")
TL.spots = TL.spots or {}
local S = TL.spots

local town = TL.folder("TownMap")
TL.world()
TL.sky("day")

local function road(cf, len, width, lines)
	P(town, V(len, 0.1, width), cf * CF(0, 0.05, 0), C3(62, 64, 70), M.Asphalt)
	if lines ~= false then for x = -len / 2 + 3, len / 2 - 3, 10 do P(town, V(5, 0.02, 0.45), cf * CF(x, 0.11, 0), C3(250, 210, 60)) end end
	for _, s in { -1, 1 } do
		P(town, V(len, 0.6, 0.5), cf * CF(0, 0.3, s * (width / 2 + 0.25)), C3(170, 170, 170), M.Concrete) -- curb
		P(town, V(len, 0.5, 8), cf * CF(0, 0.25, s * (width / 2 + 4.5)), C3(200, 198, 192), M.Concrete) -- sidewalk
		for x = -len / 2, len / 2, 4 do P(town, V(0.1, 0.02, 8), cf * CF(x, 0.51, s * (width / 2 + 4.5)), C3(175, 173, 168)) end
	end
end
local function crosswalk(cf, width)
	for i = -width / 2 + 1, width / 2 - 1, 2.2 do P(town, V(1.2, 0.03, 6), cf * CF(i, 0.12, 0), C3(250, 250, 250)) end
end
local function trafficLight(cf)
	P(town, V(0.5, 12, 0.5), cf * CF(0, 6, 0), C3(40, 42, 48), M.Metal)
	P(town, V(1.4, 4, 1.2), cf * CF(0, 11, -0.8), C3(30, 30, 34), M.Metal)
	for k, c in { C3(255, 40, 30), C3(255, 190, 30), C3(40, 220, 90) } do
		local l = P(town, V(0.9, 0.9, 0.2), cf * CF(0, 12.2 - (k - 1) * 1.2, -1.45), k == 3 and c or c:Lerp(C3(20, 20, 20), 0.7), k == 3 and M.Neon or M.SmoothPlastic)
	end
end
local function hydrant(pos)
	P(town, V(1.2, 2.2, 1.2), CF(pos + V(0, 1.1, 0)), C3(220, 40, 30))
	P(town, V(1.4, 1.4, 1.4), CF(pos + V(0, 2.3, 0)), C3(220, 40, 30), nil, "ball")
	P(town, V(2.2, 0.5, 0.5), CF(pos + V(0, 1.4, 0)), C3(200, 30, 25))
end
local function trash(pos)
	P(town, V(2.4, 3, 2.4), CF(pos + V(0, 1.5, 0)) * A(0, 0, math.pi / 2), C3(60, 90, 70), M.Metal, "cyl")
	P(town, V(0.3, 2.6, 2.6), CF(pos + V(0, 3.1, 0)) * A(0, 0, math.pi / 2), C3(50, 75, 60), M.Metal, "cyl")
end
local function busStop(cf)
	P(town, V(10, 0.3, 4), cf * CF(0, 8, 0), C3(60, 70, 85), M.Metal)
	for _, x in { -4.8, 4.8 } do P(town, V(0.3, 8, 0.3), cf * CF(x, 4, 1.8), C3(60, 70, 85), M.Metal) end
	P(town, V(10, 7, 0.2), cf * CF(0, 4.3, 1.9), C3(170, 210, 230), M.Glass).Transparency = 0.5
	B.bench(town, cf * CF(0, 0, 0.6), C3(60, 70, 85))
	local s = P(town, V(2.4, 2.4, 0.2), cf * CF(5.6, 9.6, -1), C3(40, 110, 200)); TL.label(s, "BUS", C3(255, 255, 255), { font = Enum.Font.GothamBlack })
	P(town, V(0.3, 9, 0.3), cf * CF(5.6, 4.5, -0.8), C3(160, 160, 165), M.Metal)
end

---------------------------------------------------------------- streets
road(CF(0, 0, 0), 560, 24)
road(CF(-90, 0, -95) * A(0, math.pi / 2, 0), 166, 24)   -- south cross street to Maple Lane
road(CF(100, 0, 75) * A(0, math.pi / 2, 0), 126, 24)    -- north cross street to Hill Road
road(CF(0, 0, -160), 560, 20)                            -- Maple Lane
road(CF(0, 0, 130), 560, 20)                             -- Hill Road
for _, x in { -90, 100 } do
	P(town, V(24, 0.12, 24), CF(x, 0.06, 0), C3(62, 64, 70), M.Asphalt)
	crosswalk(CF(x - 15, 0, 0) * A(0, math.pi / 2, 0), 24); crosswalk(CF(x + 15, 0, 0) * A(0, math.pi / 2, 0), 24)
	trafficLight(CF(x - 14, 0.5, 15) * A(0, math.pi, 0)); trafficLight(CF(x + 14, 0.5, -15))
end
-- sidewalk furniture along Main Street
for x = -270, 270, 30 do
	if math.abs(x + 90) > 18 and math.abs(x - 100) > 18 then
		TL.lamp(town, V(x, 0.5, 14.5), false); TL.lamp(town, V(x + 15, 0.5, -14.5), false)
		if x % 60 == 0 then TL.tree(town, V(x + 7, 0.5, -17), 0.8); TL.tree(town, V(x - 8, 0.5, 17.5), 0.8) end
	end
end
for _, x in { -230, -60, 70, 180 } do hydrant(V(x, 0.5, 13.5)) end
for _, x in { -160, -20, 140 } do trash(V(x, 0.5, -15)) end
busStop(CF(-30, 0.5, 15.5) * A(0, math.pi, 0))
-- parked cars
local carCols = { C3(200, 40, 40), C3(40, 90, 180), C3(240, 240, 240), C3(40, 40, 45), C3(250, 190, 40), C3(60, 150, 90) }
for i, x in { -245, -160, -55, 30, 75, 165, 230 } do TL.car(town, CF(x, 0.1, (i % 2 == 0) and 8.5 or -8.5) * A(0, math.pi / 2, 0), carCols[i % #carCols + 1]) end

---------------------------------------------------------------- north side: shops and civic
local function north(x, d) return CF(x, 0.5, 22 + d / 2) end
local function south(x, d) return CF(x, 0.5, -22 - d / 2) * A(0, math.pi, 0) end
B.bakery(town, north(-210, 20))
B.pharmacy(town, north(-183, 20))
B.store(town, north(-150, 24))
B.bank(town, north(-120, 22) * CF(0, 0, 6))
B.cityHall(town, north(-40, 30) * CF(0, 0, 10))
B.library(town, north(20, 22) * CF(0, 0, 8))
B.police(town, north(60, 22) * CF(0, 0, 4))
B.fireStation(town, north(140, 30) * CF(0, 0, 2))
B.hospital(town, north(215, 28) * CF(0, 0, 8))
S.bakery_front = CF(-210, 0.5, 18); S.pharmacy_front = CF(-183, 0.5, 18); S.store_front = CF(-150, 0.5, 18)
S.bank_front = CF(-120, 0.5, 18); S.cityhall_front = CF(-40, 0.5, 16); S.library_front = CF(20, 0.5, 18)
S.police_front = CF(60, 0.5, 18); S.fire_front = CF(140, 0.5, 18); S.hospital_front = CF(215, 0.5, 18)
-- plazas/lawns between buildings so no bare gaps show
for _, x in { -197, -103, -76, 2, 38, 82, 162, 188 } do TL.bush(town, V(x, 0.5, 24), 0.9) end

---------------------------------------------------------------- south side: school, park, houses
B.school(town, south(-190, 30) * CF(0, 0, 4))
S.school_front = CF(-190, 0.5, -18)
-- park between the cross streets
local park = TL.folder("Park", town)
local pc = CF(10, 0.5, -66)
P(park, V(130, 0.2, 84), pc * CF(0, -0.35, 0), C3(104, 168, 80), M.Grass)
TL.fence(park, V(-55, 0.5, -24), V(75, 0.5, -24), C3(30, 30, 34), 3)
P(park, V(130, 0.12, 6), pc * CF(0, -0.2, 0), C3(205, 190, 160), M.Pebble)
P(park, V(6, 0.12, 84), pc * CF(0, -0.2, 0), C3(205, 190, 160), M.Pebble)
B.fountain(park, pc * CF(0, -0.2, 0))
P(park, V(0.2, 18, 18), pc * CF(0, -0.14, 0) * A(0, 0, math.pi / 2), C3(205, 190, 160), M.Pebble, "cyl")
local pond = pc * CF(38, 0, 22)
P(park, V(0.3, 30, 30), pond * CF(0, -0.15, 0) * A(0, 0, math.pi / 2), C3(150, 140, 120), M.Rock, "cyl")
P(park, V(0.3, 27, 27), pond * CF(0, -0.05, 0) * A(0, 0, math.pi / 2), C3(70, 140, 190), M.Glass, "cyl")
for i = 0, 2 do -- ducks
	local d = pond * CF(-5 + i * 4, 0.3, -2 + (i % 2) * 4)
	P(park, V(1.2, 0.8, 1.8), d, C3(250, 250, 245), nil, "sphere"); P(park, V(0.7, 0.7, 0.7), d * CF(0, 0.6, -0.8), C3(250, 250, 245), nil, "ball"); P(park, V(0.3, 0.2, 0.5), d * CF(0, 0.6, -1.3), C3(250, 160, 30))
end
-- gazebo
local gz = pc * CF(-40, 0, 20)
P(park, V(1, 16, 16), gz * CF(0, 0.3, 0) * A(0, 0, math.pi / 2), C3(240, 236, 225), M.WoodPlanks, "cyl")
for i = 0, 7 do local a = i / 8 * math.pi * 2; P(park, V(0.6, 9, 0.6), gz * CF(math.cos(a) * 7, 5, math.sin(a) * 7), C3(250, 250, 250)) end
P(park, V(1, 17, 17), gz * CF(0, 9.6, 0) * A(0, 0, math.pi / 2), C3(250, 250, 250), nil, "cyl")
P(park, V(15, 6, 15), gz * CF(0, 11, 0), C3(110, 60, 50), M.Slate, "sphere")
P(park, V(1.2, 1.2, 1.2), gz * CF(0, 14, 0), C3(230, 190, 60), M.Metal, "ball")
-- benches facing the fountain, trees, flower beds, lamps
S.parkBenches = {}
for k, a in { 0.6, 2.2, 3.8, 5.4 } do
	local bc = pc * A(0, a, 0) * CF(0, 0, 16)
	B.bench(park, bc * A(0, math.pi, 0) * A(0, math.pi, 0))
	table.insert(S.parkBenches, bc)
end
local rng = Random.new(3)
for i = 1, 18 do
	local x, z = rng:NextNumber(-60, 60), rng:NextNumber(-38, 38)
	if math.abs(x) > 10 and math.abs(z) > 10 and (V(x, 0, z) - V(38, 0, 22)).Magnitude > 20 and (V(x, 0, z) - V(-40, 0, 20)).Magnitude > 14 then TL.tree(park, (pc * CF(x, -0.3, z)).Position, rng:NextNumber(0.9, 1.3), i % 5 == 0 and "autumn" or nil) end
end
for k, c in { C3(240, 80, 120), C3(250, 200, 60), C3(160, 90, 220), C3(250, 250, 250) } do
	local fb = pc * CF(-20 + k * 8, -0.2, -12)
	P(park, V(6, 0.6, 3), fb * CF(0, 0.3, 0), C3(110, 75, 50), M.Ground)
	for i = 0, 9 do P(park, V(0.6, 0.6, 0.6), fb * CF(-2.4 + (i % 5) * 1.2, 0.9, -0.6 + math.floor(i / 5) * 1.2), c, nil, "ball") end
end
for _, x in { -30, 30 } do TL.lamp(park, (pc * CF(x, -0.3, 4)).Position, false) end
TL.sign(park, V(10, 2.4, 0.3), CF(10, 4.5, -24.5) * A(0, math.pi, 0), C3(40, 90, 60), "TOWN PARK", C3(255, 250, 230), { font = Enum.Font.FredokaOne })
for _, x in { 5, 15 } do P(park, V(0.4, 4, 0.4), CF(x - 0, 2.5, -24.5), C3(80, 55, 40), M.Wood) end
S.park = pc
B.playground(park, pc * CF(-40, -0.3, -24))

-- houses on Main Street south-east
for i, x in { 128, 172, 216, 258 } do B.house(town, south(x, 18) * CF(0, 0, 10), { wall = ({ C3(214, 196, 160), C3(180, 200, 220), C3(230, 210, 210), C3(200, 220, 190) })[i], floors = i % 2 + 1 }) end

---------------------------------------------------------------- Maple Lane: family houses on both sides
S.houses = {}
local palettes = {
	{ wall = C3(214, 196, 160), shutter = C3(60, 80, 110), door = C3(150, 40, 40) },
	{ wall = C3(180, 205, 225), shutter = C3(250, 250, 250), door = C3(40, 60, 110), roof = C3(70, 70, 80) },
	{ wall = C3(235, 215, 200), shutter = C3(120, 60, 50), door = C3(60, 110, 70) },
	{ wall = C3(205, 225, 195), shutter = C3(70, 90, 60), door = C3(200, 150, 50) },
	{ wall = C3(245, 240, 230), shutter = C3(40, 40, 45), door = C3(40, 40, 45), roof = C3(50, 55, 65) },
}
for i, x in { -230, -186, -142, -46, -2, 42, 86, 130, 174, 218 } do
	local o = table.clone(palettes[i % #palettes + 1]); o.floors = (i % 3 == 0) and 1 or 2; o.name = "House" .. i
	local h = B.house(town, CF(x, 0.5, -208) * A(0, math.pi, 0), o)
	S.houses[i] = CF(x, 0.5, -208) * A(0, math.pi, 0)
end
for i, x in { -230, -186, 130, 174, 218 } do
	local o = table.clone(palettes[(i + 2) % #palettes + 1]); o.name = "HouseN" .. i
	B.house(town, CF(x, 0.5, -112), o)
end
S.home = S.houses[5]   -- the boy's house (x = -2), front door faces Maple Lane (+Z)

---------------------------------------------------------------- Hill Road: the mansion row
S.mansions = {}
for i, x in { -150, 0, 150 } do
	local cf = CF(x, 0.5, 214) * A(0, 0, 0)
	-- front faces -Z toward Hill Road; gate line sits at z = 140
	B.mansion(town, cf, ({ {}, { wall = C3(245, 238, 220), roof = C3(70, 50, 45), shutter = C3(40, 60, 50) }, { wall = C3(225, 230, 240), roof = C3(40, 45, 60), shutter = C3(30, 35, 50) } })[i])
	S.mansions[i] = cf
end
for x = -270, 270, 30 do TL.lamp(town, V(x, 0.5, 125.5), false); TL.lamp(town, V(x + 15, 0.5, -155.5), false) end

---------------------------------------------------------------- world edge: tree belts so the town never ends in bare grass
local belt = TL.folder("TreeBelt", town)
local r2 = Random.new(11)
for i = 1, 90 do
	local side = i % 4
	local x, z
	if side == 0 then x, z = r2:NextNumber(-320, 320), r2:NextNumber(300, 340)
	elseif side == 1 then x, z = r2:NextNumber(-320, 320), r2:NextNumber(-260, -230)
	elseif side == 2 then x, z = r2:NextNumber(-340, -300), r2:NextNumber(-260, 340)
	else x, z = r2:NextNumber(300, 340), r2:NextNumber(-260, 340) end
	TL.tree(belt, V(x, 0, z), r2:NextNumber(1.2, 1.9))
end

---------------------------------------------------------------- interiors (raised 0.1 so floors never z-fight the ground)
local inside = TL.folder("Interiors")
B.classroom(inside, CF(1000, 0.1, 0))
B.hallway(inside, CF(1080, 0.1, 0))
B.livingRoom(inside, CF(1000, 0.1, 120))
B.kitchen(inside, CF(1060, 0.1, 120))
B.bedroom(inside, CF(1110, 0.1, 120))
B.hospitalRoom(inside, CF(1000, 0.1, 220))
B.bakeryInside(inside, CF(1060, 0.1, 220))

---------------------------------------------------------------- night switch
function TL.night(on)
	TL.sky(on and "night" or "day")
	local i = 0
	for _, g in CS:GetTagged("Win") do
		i += 1
		local lit = on and (i * 7919) % 10 < 6
		if g:GetAttribute("c0") == nil then g:SetAttribute("c0", g.Color); g:SetAttribute("m0", g.Material.Name) end
		g.Material = lit and M.Neon or Enum.Material[g:GetAttribute("m0")]
		g.Color = lit and C3(255, 214, 140) or g:GetAttribute("c0")
	end
	for _, l in CS:GetTagged("Lamp") do
		l.Material = on and M.Neon or M.Glass
		l.Color = on and C3(255, 225, 160) or C3(235, 235, 225)
		local pl = l:FindFirstChildOfClass("PointLight"); if pl then pl.Enabled = on; pl.Brightness = 2 end
	end
end

return "town ok"
