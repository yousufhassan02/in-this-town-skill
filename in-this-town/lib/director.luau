-- Director: shots with eased camera moves (push-in, pull-out reveal, zoom punch, handheld), floating text pops,
-- smoke puffs, per-frame actor bookkeeping (unused actors are hidden), and the live player used for recording.
-- A scene defines TL.scene = { dur, shots = {...}, act = function(t, shot) ... end, sky = function(t) return mode end }.
local TL = _G.TL
local V, CF, C3 = TL.V, TL.CF, TL.C3
local RunService = game:GetService("RunService")
local cam = workspace.CurrentCamera
local stage = TL.root:FindFirstChild("Stage") or Instance.new("Folder", TL.root); stage.Name = "Stage"
TL.stage = stage
stage:ClearAllChildren()

---------------------------------------------------------------- shots
-- TL.shot(t0, t1, {from = {pos, look}, to = {pos, look}, fov = n or {a, b}, ease = "inout"|"out"|"linear",
--                 punch = time (fast zoom-in kick), shake = amount, roll = radians})
function TL.shot(t0, t1, o) o.t0, o.t1 = t0, t1; return o end
local function easeF(kind, u)
	u = math.clamp(u, 0, 1)
	if kind == "linear" then return u end
	if kind == "out" then return 1 - (1 - u) ^ 3 end
	if kind == "in" then return u ^ 3 end
	return u * u * (3 - 2 * u)
end
function TL.camAt(sh, t)
	local u = easeF(sh.ease, (t - sh.t0) / math.max(0.01, sh.t1 - sh.t0))
	local to = sh.to or sh.from
	local pos = sh.from[1]:Lerp(to[1], u)
	local look = sh.from[2]:Lerp(to[2], u)
	local fov = type(sh.fov) == "table" and TL.mix(sh.fov[1], sh.fov[2], u) or (sh.fov or 55)
	if sh.punch and t >= sh.punch then -- zoom punch: fast FOV kick in, slight overshoot, settle
		local k = (t - sh.punch) / 0.22
		local p = k < 1 and easeF("out", k) or 1 + math.sin(math.min((k - 1) * 3, math.pi)) * 0.06
		fov = fov * (1 - 0.32 * p)
	end
	local cf = CFrame.lookAt(pos, look)
	if sh.shake then
		local a = sh.shake
		cf = cf * CFrame.Angles(math.sin(t * 2.1) * 0.004 * a + math.sin(t * 5.3) * 0.002 * a, math.sin(t * 1.7 + 1) * 0.005 * a, 0)
	end
	if sh.roll then cf = cf * CFrame.Angles(0, 0, sh.roll * (1 - u)) end
	return cf, fov
end

---------------------------------------------------------------- pops (readable floating text, always facing camera)
local pops = {}
function TL.pop(id, text, color)
	if pops[id] and pops[id].p.Parent then return pops[id] end -- a rerun scene clears the stage
	local p = TL.part(stage, V(0.2, 0.2, 0.2), TL.FAR, C3(0, 0, 0)); p.Transparency = 1; p.Name = "Pop_" .. id
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(7, 2.4); bb.LightInfluence = 0; bb.AlwaysOnTop = true; bb.Parent = p
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Text = text
	l.TextColor3 = color or C3(255, 220, 60); l.Font = Enum.Font.FredokaOne; l.TextScaled = true
	l.TextStrokeTransparency = 0; l.TextStrokeColor3 = C3(40, 20, 10); l.Parent = bb
	pops[id] = { p = p, bb = bb, l = l }
	return pops[id]
end
-- show pop id at pos from t0 for dur seconds: overshoot scale-in, drift up, fade out
function TL.showPop(id, t, t0, pos, dur, scale)
	local q = pops[id]; if not q then return end
	dur, scale = dur or 1.6, scale or 1
	local k = t - t0
	if k < 0 or k > dur then q.p.CFrame = TL.FAR; return end
	local s = k < 0.18 and easeF("out", k / 0.18) * 1.15 or (k < 0.3 and TL.mix(1.15, 1, (k - 0.18) / 0.12) or 1)
	if TL.roll then -- recording rolls the camera 90 degrees and post rotates it back: pre-rotate the text the other way
		q.bb.Size = UDim2.fromScale(2.4 * s * scale, 7 * s * scale)
		q.l.AnchorPoint, q.l.Position, q.l.Size, q.l.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(7 / 2.4, 2.4 / 7), 90
	else
		q.bb.Size = UDim2.fromScale(7 * s * scale, 2.4 * s * scale)
		q.l.AnchorPoint, q.l.Position, q.l.Size, q.l.Rotation = Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 0
	end
	q.p.CFrame = CF(pos + V(0, k * 0.8, 0))
	local fade = math.clamp((k - (dur - 0.35)) / 0.35, 0, 1)
	q.l.TextTransparency, q.l.TextStrokeTransparency = fade, fade
end

---------------------------------------------------------------- smoke puff (deterministic, part based)
local puffs = {}
function TL.puff(id, t, t0, pos, size, color)
	local list = puffs[id]
	if not list then
		list = {}
		for i = 1, 7 do local b = TL.part(stage, V(1, 1, 1), TL.FAR, color or C3(235, 235, 240), Enum.Material.SmoothPlastic, "ball"); b.CastShadow = false; list[i] = b end
		puffs[id] = list
	end
	local k = t - t0
	for i, b in list do
		if k < 0 or k > 0.9 then b.CFrame = TL.FAR
		else
			local a = i / 7 * math.pi * 2
			local u = easeF("out", k / 0.9)
			local r = (size or 1.5) * (0.4 + u)
			b.Size = V(1, 1, 1) * r
			b.CFrame = CF(pos + V(math.cos(a) * u * 1.6, u * 1.4 + (i % 2) * 0.4, math.sin(a) * u * 1.6) * (size or 1.5) * 0.7)
			b.Transparency = 0.15 + u * 0.85
		end
	end
end

---------------------------------------------------------------- frame
local skyMode
local lastShot
function TL.renderFrame(t)
	local sc = TL.scene
	local sh
	for i, s in sc.shots do if t >= s.t0 and t < s.t1 then sh = s; lastShot = i; break end end
	sh = sh or sc.shots[#sc.shots]
	local mode = sc.sky and sc.sky(t, sh) or "day"
	if mode ~= skyMode then skyMode = mode; if mode == "night" and TL.night then TL.night(true) elseif TL.night then TL.night(false); TL.sky(mode) else TL.sky(mode) end end
	TL.used = {}
	sc.act(t, sh)
	for _, r in sc.cast do if not TL.used[r] then if r.visible ~= false then TL.hideRig(r); r.visible = false end else r.visible = true end end
	local cf, fov = TL.camAt(sh, t)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame, cam.FieldOfView = cf, fov
	return cf, fov, lastShot
end
-- pose wrapper that marks the actor as used this frame
function TL.act(r, pos, look, t, o) TL.used[r] = true; TL.pose(r, pos, look, t, o) end

---------------------------------------------------------------- live player (for screen recording)
-- plays at _G.TL.speed (e.g. 0.25) with a black card before and after; _G.TL.roll turns the camera 90 degrees so the
-- landscape viewport's long side becomes the 9:16 video's height (rotate back in post).
local black
local function makeBlack()
	-- a viewport GUI, not a part: fog and sunset atmosphere tinted the black part pink
	local g = game:GetService("CoreGui"):FindFirstChild("TLBlack") or Instance.new("ScreenGui")
	g.Name, g.IgnoreGuiInset, g.DisplayOrder, g.Enabled = "TLBlack", true, 1000, false
	g:ClearAllChildren()
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = C3(0, 0, 0); f.BorderSizePixel = 0; f.Parent = g
	g.Parent = game:GetService("CoreGui")
	black = g
end
makeBlack()
local conn
-- Studio's dragger draws a hover outline and guide lines in the edit viewport; switch them off every frame while recording
local function hideStudioUI()
	local cg = game:GetService("CoreGui")
	for _, n in { "DraggerUI", "LightGuides", "TransformTempAdornments" } do
		local f = cg:FindFirstChild(n)
		if f then
			for _, d in f:GetDescendants() do
				if d:IsA("Highlight") then d.Enabled = false
				elseif d:IsA("GuiBase3d") then d.Visible = false
				elseif d:IsA("LayerCollector") then d.Enabled = false end
			end
		end
	end
end
local conn
function TL.stop() if conn then conn:Disconnect(); conn = nil end; if black then black.Enabled = false end end
function TL.play(delay, tStart, tEnd)
	TL.stop()
	if not black.Parent then makeBlack() end
	pcall(function() game:GetService("Selection"):Set({}) end) -- no selection outline in the recording
	tStart, tEnd = tStart or 0, tEnd or TL.scene.dur
	local speed = TL.speed or 1
	local c0 = os.clock() + (delay or 3)
	local n, worst, last = 0, 0, os.clock()
	conn = RunService.RenderStepped:Connect(function()
		local now = os.clock()
		pcall(hideStudioUI)
		worst = math.max(worst, now - last); last = now; n += 1
		local t = tStart + (now - c0) * speed
		local cf, fov
		if t < tStart or t > tEnd then
			cf, fov = TL.renderFrame(math.clamp(t, tStart, tEnd))
			black.Enabled = true
			if t > tEnd + 2 * speed then TL.stop() end
		else
			black.Enabled = false
			cf, fov = TL.renderFrame(t)
		end
		if TL.roll then
			cam.FieldOfView = math.deg(2 * math.atan(math.tan(math.rad(fov) / 2) * 9 / 16))
			cam.CFrame = cam.CFrame * CFrame.Angles(0, 0, math.pi / 2)
		end
		TL.stats = { n = n, worst = worst, t = t }
	end)
end

return "director ok"
