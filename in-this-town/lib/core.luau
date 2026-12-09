-- Town library core: shared helpers in _G.TL. Load first (build/load.py runs core, rig, then places).
local V, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local TL = {}
_G.TL = TL
TL.V, TL.CF, TL.C3 = V, CF, C3
TL.FAR = CF(0, -500, 0)
TL.M = Enum.Material

local root = workspace:FindFirstChild("Town")
if not root then root = Instance.new("Folder"); root.Name = "Town"; root.Parent = workspace end
TL.root = root
-- rule 1: never a visible baseplate
for _, n in { "Baseplate", "SpawnLocation", "Lineup", "TestBen", "Test" } do local b = workspace:FindFirstChild(n); if b then b:Destroy() end end

function TL.part(parent, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CastShadow, p.Size, p.CFrame, p.Color = true, false, true, size, cf, color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape == "ball" then p.Shape = Enum.PartType.Ball
	elseif shape == "sphere" then local m = Instance.new("SpecialMesh"); m.MeshType = Enum.MeshType.Sphere; m.Parent = p
	elseif shape == "cyl" then p.Shape = Enum.PartType.Cylinder end
	p.Parent = parent
	return p
end
function TL.wedge(parent, size, cf, color, mat)
	local w = Instance.new("WedgePart"); w.Anchored, w.CanCollide, w.Size, w.CFrame, w.Color = true, false, size, cf, color
	w.Material = mat or Enum.Material.SmoothPlastic; w.Parent = parent
	return w
end
function TL.folder(name, parent)
	parent = parent or root
	local f = parent:FindFirstChild(name); if f then f:Destroy() end
	f = Instance.new("Model"); f.Name = name; f.Parent = parent
	return f
end
-- readable text (rule 4): bold rounded font, high contrast, optional outline
function TL.label(p, text, fg, o)
	o = o or {}
	local g = Instance.new("SurfaceGui"); g.Face = o.face or Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = o.pps or 60; g.LightInfluence = o.light or 0.15; g.Parent = p
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(0.9, 0.8); l.Position = UDim2.fromScale(0.05, 0.1); l.BackgroundTransparency = 1
	l.Text, l.TextColor3, l.TextScaled, l.Font = text, fg, true, o.font or Enum.Font.FredokaOne
	l.TextWrapped = true
	if o.stroke then l.TextStrokeTransparency = 0; l.TextStrokeColor3 = o.stroke end
	l.Parent = g
	return p, l
end
function TL.sign(parent, size, cf, bg, text, fg, o)
	o = o or {}
	local p = TL.part(parent, size, cf, bg, o.mat)
	if o.border ~= false then -- framed board
		local b = o.border or C3(60, 45, 35)
		local t = 0.18
		TL.part(parent, V(size.X + t * 2, t, size.Z + 0.08), cf * CF(0, size.Y / 2 + t / 2, 0), b)
		TL.part(parent, V(size.X + t * 2, t, size.Z + 0.08), cf * CF(0, -size.Y / 2 - t / 2, 0), b)
		TL.part(parent, V(t, size.Y, size.Z + 0.08), cf * CF(size.X / 2 + t / 2, 0, 0), b)
		TL.part(parent, V(t, size.Y, size.Z + 0.08), cf * CF(-size.X / 2 - t / 2, 0, 0), b)
	end
	return TL.label(p, text, fg, o)
end
-- GUI frame helper (faces, pictures)
function TL.frame(gui, x, y, w, h, color, round, rot)
	local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(x, y); f.Size = UDim2.fromScale(w, h)
	f.BackgroundColor3, f.BorderSizePixel, f.Rotation = color, 0, rot or 0
	if round then local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(round, 0); u.Parent = f end
	f.Parent = gui
	return f
end
-- picture in a frame (rule 3): content lives in a ClipsDescendants canvas so nothing leaks out
function TL.picture(parent, cf, w, h, draw, frameColor)
	local fr = TL.part(parent, V(w + 0.5, h + 0.5, 0.2), cf * CF(0, 0, 0.06), frameColor or C3(140, 95, 50), Enum.Material.Wood)
	local p = TL.part(parent, V(w, h, 0.1), cf * CF(0, 0, -0.06), C3(235, 235, 230))
	local g = Instance.new("SurfaceGui"); g.Face = Enum.NormalId.Front; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 80; g.LightInfluence = 0.3; g.Parent = p
	local canvas = Instance.new("Frame"); canvas.Size = UDim2.fromScale(1, 1); canvas.BackgroundColor3 = C3(170, 205, 235); canvas.BorderSizePixel = 0
	canvas.ClipsDescendants = true; canvas.Parent = g
	draw(canvas)
	return p, fr
end

function TL.ease(u) u = math.clamp(u, 0, 1); return u * u * (3 - 2 * u) end
function TL.easeOut(u) u = math.clamp(u, 0, 1); return 1 - (1 - u) ^ 3 end
function TL.ramp(t, a, d) return TL.ease((t - a) / (d or 0.35)) end
function TL.mix(a, b, f) return a + (b - a) * f end
function TL.lerpCF(a, b, f) return a:Lerp(b, f) end

-- sky / light presets
local Lighting = game:GetService("Lighting")
function TL.sky(mode)
	pcall(function() Lighting.Technology = Enum.Technology.Future end)
	local atm = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)
	local cc = Lighting:FindFirstChild("TLcc") or Instance.new("ColorCorrectionEffect", Lighting); cc.Name = "TLcc"
	local bloom = Lighting:FindFirstChild("TLbloom") or Instance.new("BloomEffect", Lighting); bloom.Name = "TLbloom"
	bloom.Intensity, bloom.Size, bloom.Threshold = 0.4, 24, 1.6
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 1, 0.6
	Lighting.GlobalShadows = true
	cc.TintColor, cc.Saturation, cc.Contrast, cc.Brightness = C3(255, 255, 255), 0.12, 0.08, 0
	Lighting.ExposureCompensation = 0
	if mode == "day" or mode == nil then
		Lighting.ClockTime, Lighting.Brightness = 14.2, 2.6
		Lighting.Ambient, Lighting.OutdoorAmbient = C3(70, 70, 80), C3(140, 140, 150)
		atm.Density, atm.Haze, atm.Glare, atm.Color, atm.Decay = 0.28, 1.2, 0, C3(199, 220, 240), C3(110, 140, 170)
	elseif mode == "morning" then
		Lighting.ClockTime, Lighting.Brightness = 8, 2.2
		Lighting.Ambient, Lighting.OutdoorAmbient = C3(80, 70, 70), C3(150, 135, 130)
		atm.Density, atm.Haze, atm.Glare, atm.Color, atm.Decay = 0.3, 1.6, 0.2, C3(255, 220, 190), C3(140, 120, 120)
	elseif mode == "sunset" then
		Lighting.ClockTime, Lighting.Brightness = 17.7, 2
		Lighting.Ambient, Lighting.OutdoorAmbient = C3(90, 60, 60), C3(160, 110, 100)
		atm.Density, atm.Haze, atm.Glare, atm.Color, atm.Decay = 0.36, 2, 0.6, C3(255, 170, 120), C3(170, 90, 80)
		cc.TintColor = C3(255, 236, 220)
	elseif mode == "night" then
		Lighting.ClockTime, Lighting.Brightness = 21.5, 1
		Lighting.Ambient, Lighting.OutdoorAmbient = C3(40, 45, 70), C3(70, 80, 120)
		atm.Density, atm.Haze, atm.Glare, atm.Color, atm.Decay = 0.33, 0.6, 0, C3(60, 70, 110), C3(30, 35, 60)
		bloom.Intensity = 0.9
	elseif mode == "memory" then
		Lighting.ClockTime, Lighting.Brightness = 15, 2.6
		Lighting.Ambient, Lighting.OutdoorAmbient = C3(150, 135, 118), C3(185, 170, 148)
		Lighting.ExposureCompensation = 0.2
		atm.Density, atm.Haze, atm.Glare, atm.Color, atm.Decay = 0.4, 2.4, 0.3, C3(240, 220, 180), C3(150, 130, 100)
		cc.Saturation, cc.TintColor = -0.45, C3(255, 235, 205)
	elseif mode == "indoor" then
		Lighting.ClockTime, Lighting.Brightness = 13, 1.2
		Lighting.Ambient, Lighting.OutdoorAmbient = C3(95, 90, 88), C3(120, 116, 112)
		Lighting.ExposureCompensation = -0.35
		bloom.Intensity, bloom.Threshold = 0.25, 2.2
		atm.Density, atm.Haze, atm.Glare, atm.Color, atm.Decay = 0.2, 0, 0, C3(220, 220, 225), C3(120, 120, 130)
	end
end

-- endless world fill (rule 1): grass to the horizon, distant hills and tree lines, so no edge or void shows
function TL.world()
	local w = TL.folder("World")
	TL.part(w, V(4000, 2, 4000), CF(0, -1, 0), C3(98, 160, 76), Enum.Material.Grass)
	local rng = Random.new(7)
	for i = 1, 70 do -- ring of hills
		local a = i / 70 * math.pi * 2
		local r = rng:NextNumber(900, 1300)
		local s = rng:NextNumber(180, 380)
		TL.part(w, V(s * 2, s, s * 2), CF(math.cos(a) * r, -s * 0.55, math.sin(a) * r), C3(80 + rng:NextInteger(0, 25), 135 + rng:NextInteger(0, 25), 70), Enum.Material.Grass, "sphere")
	end
	return w
end

-- props shared by many places
function TL.tree(parent, pos, s, kind)
	s = s or 1
	local m = Instance.new("Model"); m.Name = "Tree"; m.Parent = parent
	TL.part(m, V(1.4, 8, 1.4) * s, CF(pos + V(0, 4 * s, 0)), C3(105, 72, 48), Enum.Material.Wood)
	local leaf = kind == "autumn" and C3(214, 120, 50) or C3(70, 140, 60)
	local leaf2 = kind == "autumn" and C3(190, 90, 40) or C3(58, 122, 52)
	TL.part(m, V(7, 6, 7) * s, CF(pos + V(0, 9.5 * s, 0)), leaf, Enum.Material.Grass, "ball")
	TL.part(m, V(5, 4.5, 5) * s, CF(pos + V(1.6 * s, 11.6 * s, 0.6 * s)), leaf2, Enum.Material.Grass, "ball")
	TL.part(m, V(4.6, 4, 4.6) * s, CF(pos + V(-1.8 * s, 10.8 * s, -0.8 * s)), leaf, Enum.Material.Grass, "ball")
	return m
end
function TL.bush(parent, pos, s)
	s = s or 1
	TL.part(parent, V(3, 2.2, 3) * s, CF(pos + V(0, 1 * s, 0)), C3(62, 128, 56), Enum.Material.Grass, "ball")
	TL.part(parent, V(2.2, 1.8, 2.2) * s, CF(pos + V(1.2 * s, 0.9 * s, 0.4 * s)), C3(74, 140, 62), Enum.Material.Grass, "ball")
end
function TL.lamp(parent, pos, on)
	TL.part(parent, V(0.4, 9, 0.4), CF(pos + V(0, 4.5, 0)), C3(40, 42, 48), Enum.Material.Metal)
	TL.part(parent, V(0.8, 0.4, 0.8), CF(pos + V(0, 0.2, 0)), C3(40, 42, 48), Enum.Material.Metal)
	local bulb = TL.part(parent, V(1.1, 1.3, 1.1), CF(pos + V(0, 9.4, 0)), on and C3(255, 230, 170) or C3(230, 230, 220), on and Enum.Material.Neon or Enum.Material.Glass)
	TL.part(parent, V(1.5, 0.3, 1.5), CF(pos + V(0, 10.2, 0)), C3(40, 42, 48), Enum.Material.Metal)
	local l = Instance.new("PointLight"); l.Range, l.Brightness, l.Color, l.Enabled = 24, on and 2 or 0, C3(255, 210, 150), on and true or false; l.Parent = bulb
	game:GetService("CollectionService"):AddTag(bulb, "Lamp")
	return bulb
end
function TL.fence(parent, a, b, color, h)
	h = h or 3
	local d = (b - a); local n = math.max(1, math.floor(d.Magnitude / 2))
	local look = CFrame.lookAt(a, b)
	for i = 0, n do TL.part(parent, V(0.35, h, 0.35), CF(a + d * (i / n) + V(0, h / 2, 0)), color) end
	for _, y in { h * 0.4, h * 0.85 } do TL.part(parent, V(0.2, 0.3, d.Magnitude), look * CF(0, y, -d.Magnitude / 2), color) end
end
function TL.car(parent, cf, color)
	local m = Instance.new("Model"); m.Name = "Car"; m.Parent = parent
	TL.part(m, V(5.6, 1.6, 11), cf * CF(0, 1.6, 0), color, Enum.Material.SmoothPlastic)
	TL.part(m, V(5.2, 1.6, 6), cf * CF(0, 3.1, 0.6), color)
	TL.part(m, V(5.25, 1.2, 0.2), cf * CF(0, 3.1, -2.45) * CFrame.Angles(-0.35, 0, 0), C3(150, 190, 220), Enum.Material.Glass).Transparency = 0.2
	TL.part(m, V(5.25, 1.2, 0.2), cf * CF(0, 3.1, 3.65) * CFrame.Angles(0.35, 0, 0), C3(150, 190, 220), Enum.Material.Glass).Transparency = 0.2
	for _, s in { -1, 1 } do
		TL.part(m, V(0.1, 1.1, 2.4), cf * CF(s * 2.62, 3.15, -0.6), C3(150, 190, 220), Enum.Material.Glass)
		TL.part(m, V(0.1, 1.1, 2.4), cf * CF(s * 2.62, 3.15, 2), C3(150, 190, 220), Enum.Material.Glass)
		for _, z in { -3.4, 3.4 } do
			TL.part(m, V(0.9, 2.2, 2.2), cf * CF(s * 2.5, 1.1, z) * CFrame.Angles(0, 0, math.pi / 2), C3(30, 30, 34), nil, "cyl")
			TL.part(m, V(0.95, 1.1, 1.1), cf * CF(s * 2.52, 1.1, z) * CFrame.Angles(0, 0, math.pi / 2), C3(190, 190, 200), Enum.Material.Metal, "cyl")
		end
		TL.part(m, V(1, 0.6, 0.2), cf * CF(s * 1.9, 1.9, -5.5), C3(255, 250, 220), Enum.Material.Neon)
		TL.part(m, V(1, 0.5, 0.2), cf * CF(s * 1.9, 1.9, 5.5), C3(200, 30, 30), Enum.Material.Neon)
	end
	TL.part(m, V(5.7, 0.5, 0.3), cf * CF(0, 1, -5.6), C3(180, 180, 190), Enum.Material.Metal)
	TL.part(m, V(5.7, 0.5, 0.3), cf * CF(0, 1, 5.6), C3(180, 180, 190), Enum.Material.Metal)
	return m
end

-- generic building shell with real windows/doors; returns the model. o: w,d,h,floors,wall,trim,roof,mat,door,awning,sign
function TL.window(parent, cf, w, h, frameColor, lit)
	TL.part(parent, V(w + 0.4, h + 0.4, 0.3), cf * CF(0, 0, 0.05), frameColor or C3(245, 245, 240))
	local g = TL.part(parent, V(w, h, 0.32), cf, lit and C3(255, 220, 150) or C3(120, 160, 190), lit and Enum.Material.Neon or Enum.Material.Glass)
	if not lit then g.Reflectance = 0.15 end
	TL.part(parent, V(0.15, h, 0.36), cf, frameColor or C3(245, 245, 240))
	TL.part(parent, V(w, 0.15, 0.36), cf, frameColor or C3(245, 245, 240))
	TL.part(parent, V(w + 0.8, 0.25, 0.6), cf * CF(0, -h / 2 - 0.25, -0.15), frameColor or C3(245, 245, 240))
	return g
end
function TL.door(parent, cf, color, w, h, double)
	w, h = w or 3.2, h or 6.4
	TL.part(parent, V(w + 0.6, h + 0.4, 0.3), cf * CF(0, 0.2, 0.05), C3(245, 245, 240))
	if double then
		TL.part(parent, V(w / 2 - 0.05, h, 0.3), cf * CF(-w / 4, 0, 0), color)
		TL.part(parent, V(w / 2 - 0.05, h, 0.3), cf * CF(w / 4, 0, 0), color)
		for _, s in { -1, 1 } do TL.part(parent, V(w / 2 - 0.6, h * 0.45, 0.32), cf * CF(s * w / 4, h * 0.15, 0), C3(150, 190, 220), Enum.Material.Glass) end
	else
		TL.part(parent, V(w, h, 0.3), cf, color)
		TL.part(parent, V(w - 0.8, h * 0.35, 0.32), cf * CF(0, h * 0.2, 0), C3(color.R * 200, color.G * 200, color.B * 200))
		TL.part(parent, V(w - 0.8, h * 0.35, 0.32), cf * CF(0, -h * 0.22, 0), C3(color.R * 200, color.G * 200, color.B * 200))
	end
	TL.part(parent, V(0.3, 0.3, 0.5), cf * CF(w * 0.35, 0, -0.2), C3(215, 180, 70), Enum.Material.Metal, "ball")
end
function TL.building(parent, cf, o)
	local m = Instance.new("Model"); m.Name = o.name or "Building"; m.Parent = parent
	local w, d, h = o.w, o.d, o.h
	local wall, trim = o.wall, o.trim or C3(245, 245, 240)
	local mat = o.mat or Enum.Material.Brick
	TL.part(m, V(w, h, d), cf * CF(0, h / 2, 0), wall, mat)
	TL.part(m, V(w + 0.6, 0.8, d + 0.6), cf * CF(0, 0.4, 0), C3(150, 150, 150), Enum.Material.Concrete)
	TL.part(m, V(w + 1, 1, d + 1), cf * CF(0, h + 0.5, 0), trim)
	if o.roof == "flat" or not o.roof then
		TL.part(m, V(w + 0.4, 1.4, d + 0.4), cf * CF(0, h + 1.2, 0), wall, mat)
	elseif o.roof == "gable" then
		local rc = o.roofColor or C3(110, 60, 50)
		TL.wedge(m, V(w + 1.6, d * 0.32, d / 2 + 0.8), cf * CF(0, h + 1 + d * 0.16, -d / 4 - 0.2), rc, Enum.Material.Slate)
		TL.wedge(m, V(w + 1.6, d * 0.32, d / 2 + 0.8), cf * CF(0, h + 1 + d * 0.16, d / 4 + 0.2) * CFrame.Angles(0, math.pi, 0), rc, Enum.Material.Slate)
	end
	local floors = o.floors or math.max(1, math.floor(h / 9))
	local fh = h / floors
	local front = cf * CF(0, 0, -d / 2 - 0.15)
	for f = 0, floors - 1 do
		local y = f * fh + fh * 0.55
		local cols = math.max(2, math.floor(w / 7))
		for c = 0, cols - 1 do
			local x = -w / 2 + (c + 0.5) * w / cols
			if not (f == 0 and o.doorX and math.abs(x - o.doorX) < 4) and not (f == 0 and o.shopfront) then
				TL.window(m, front * CF(x, y, 0), 3, fh * 0.42, trim, o.lit)
			end
		end
		if f > 0 then TL.part(m, V(w + 0.3, 0.4, 0.4), front * CF(0, f * fh, 0), trim) end
	end
	if o.shopfront then -- big glass shop window across the ground floor
		-- lit shop interior backing, goods go between it and the glass (local z -0.3 .. -1.6)
		TL.part(m, V(w - 6, fh * 0.6, 0.1), front * CF(-2, fh * 0.45, -0.05), C3(255, 242, 220))
		local gl = TL.part(m, V(w - 6, fh * 0.6, 0.15), front * CF(-2, fh * 0.45, -1.9), C3(190, 220, 235), Enum.Material.Glass); gl.Transparency = 0.6
		for _, sx in { -1, 1 } do TL.part(m, V(0.5, fh * 0.6, 2), front * CF(-2 + sx * ((w - 6) / 2 + 0.25), fh * 0.45, -1), trim) end
		TL.part(m, V(w - 5, 0.5, 2.1), front * CF(-2, fh * 0.45 + fh * 0.3 + 0.25, -1), trim)
		TL.part(m, V(w - 5, fh * 0.15 + 0.4, 2.1), front * CF(-2, fh * 0.075, -1), trim)
	end
	if o.door ~= false then TL.door(m, front * CF(o.doorX or 0, 3.4, -0.05), o.doorColor or C3(120, 70, 45), o.doorW, nil, o.double) end
	if o.awning then
		for i = 0, math.floor(w / 1.6) - 1 do
			TL.wedge(m, V(1.6, 1.4, 3), front * CF(-w / 2 + 0.8 + i * 1.6, fh * 0.86, -1.4) * CFrame.Angles(0, math.pi, 0), i % 2 == 0 and o.awning or C3(250, 250, 245))
		end
	end
	if o.sign then
		TL.sign(m, V(math.min(w * 0.7, #o.sign * 1.4 + 3), 2.4, 0.3), front * CF(0, (o.signY or fh * 1.02), -0.2), o.signBg or C3(250, 245, 230), o.sign, o.signFg or C3(40, 30, 30))
	end
	return m
end

return "core ok"
