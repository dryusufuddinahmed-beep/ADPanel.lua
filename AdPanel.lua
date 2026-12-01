-- ==========================================
-- PART 1: AD PANEL CORE, SCROLL SIDEBAR & UI HELPERS
-- ==========================================
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera

local isOpen, flying, noclip, god, invis, f3x = true, false, false, false, false, false
local flySpd, noclipSpd = 50, 50
local f3xMode, selPart = "Move", nil
local bg, bv, selBox, handles, startCF, startSz
local savedCFrame = nil

local bpCheck = workspace:FindFirstChild("Baseplate")
if bpCheck then bpCheck.Locked = true end

local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
gui.Name, gui.ResetOnSpawn, gui.ZIndexBehavior = "ADPanelUltra", false, Enum.ZIndexBehavior.Sibling

local main = Instance.new("Frame", gui)
main.Size, main.Position, main.BackgroundColor3, main.ClipsDescendants = UDim2.new(0, 440, 0, 305), UDim2.new(0.04, 0, 0.22, 0), Color3.fromRGB(15, 17, 23), true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color, mainStroke.Thickness = Color3.fromRGB(65, 145, 255), 1.4

local top = Instance.new("Frame", main)
top.Size, top.BackgroundColor3, top.BorderSizePixel = UDim2.new(1, 0, 0, 38), Color3.fromRGB(22, 25, 34), 0

local topAccent = Instance.new("Frame", top)
topAccent.Size, topAccent.Position, topAccent.BackgroundColor3, topAccent.BorderSizePixel = UDim2.new(1, 0, 0, 2), UDim2.new(0, 0, 1, -2), Color3.fromRGB(65, 145, 255), 0

local title = Instance.new("TextLabel", top)
title.Size, title.Position, title.BackgroundTransparency, title.Text, title.TextColor3, title.Font, title.TextSize, title.TextXAlignment, title.Visible = UDim2.new(1, -45, 1, 0), UDim2.new(0, 12, 0, 0), 1, "AD Panel [RShift]", Color3.new(1, 1, 1), Enum.Font.GothamBold, 14, Enum.TextXAlignment.Left, false

local minBtn = Instance.new("TextButton", top)
minBtn.Size, minBtn.Position, minBtn.BackgroundColor3, minBtn.Text, minBtn.TextColor3, minBtn.Font, minBtn.TextSize = UDim2.new(0, 26, 0, 26), UDim2.new(1, -32, 0, 6), Color3.fromRGB(215, 65, 75), "-", Color3.new(1, 1, 1), Enum.Font.GothamBold, 15
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local body = Instance.new("Frame", main)
body.Size, body.Position, body.BackgroundTransparency = UDim2.new(1, 0, 1, -38), UDim2.new(0, 0, 0, 38), 1

local side = Instance.new("ScrollingFrame", body)
side.Size, side.BackgroundColor3, side.BorderSizePixel, side.ScrollBarThickness, side.ScrollBarImageColor3, side.CanvasSize = UDim2.new(0, 118, 1, 0), Color3.fromRGB(19, 22, 29), 0, 3, Color3.fromRGB(65, 145, 255), UDim2.new(0, 0, 0, 620)

local container = Instance.new("Frame", body)
container.Size, container.Position, container.BackgroundTransparency = UDim2.new(1, -128, 1, -10), UDim2.new(0, 123, 0, 5), 1

local tabs, pages = {}, {}
local function addTab(name, ord)
	local b = Instance.new("TextButton", side)
	b.Size, b.Position = UDim2.new(1, -12, 0, 32), UDim2.new(0, 6, 0, 8 + (ord - 1) * 38)
	b.BackgroundColor3 = (ord == 1) and Color3.fromRGB(65, 145, 255) or Color3.fromRGB(28, 32, 42)
	b.Text, b.TextColor3, b.Font, b.TextSize = name, Color3.new(1, 1, 1), Enum.Font.GothamBold, 11
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

	local p = Instance.new("Frame", container)
	p.Size, p.BackgroundTransparency, p.Visible = UDim2.new(1, 0, 1, 0), 1, (ord == 1)
	tabs[name], pages[name] = b, p

	b.MouseButton1Click:Connect(function()
		for k, btn in pairs(tabs) do
			pages[k].Visible = (k == name)
			btn.BackgroundColor3 = (k == name) and Color3.fromRGB(65, 145, 255) or Color3.fromRGB(28, 32, 42)
		end
	end)
	return p
end

local function addSlider(parent, y, text, minV, maxV, defV, cb)
	local f = Instance.new("Frame", parent)
	f.Size, f.Position, f.BackgroundColor3 = UDim2.new(1, 0, 0, 46), UDim2.new(0, 0, 0, y), Color3.fromRGB(24, 28, 37)
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
	local lbl = Instance.new("TextLabel", f)
	lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment = UDim2.new(1, -12, 0, 20), UDim2.new(0, 8, 0, 3), 1, text .. ": " .. defV, Color3.new(1, 1, 1), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left
	local bar = Instance.new("Frame", f)
	bar.Size, bar.Position, bar.BackgroundColor3 = UDim2.new(1, -16, 0, 8), UDim2.new(0, 8, 0, 28), Color3.fromRGB(48, 54, 68)
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	local fill = Instance.new("Frame", bar)
	fill.Size, fill.BackgroundColor3 = UDim2.new((defV - minV) / (maxV - minV), 0, 1, 0), Color3.fromRGB(65, 145, 255)
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	local drag = false
	local function set(x)
		local pct = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = math.floor(minV + (maxV - minV) * pct)
		fill.Size, lbl.Text = UDim2.new(pct, 0, 1, 0), text .. ": " .. v
		cb(v)
	end
	bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true set(i.Position.X) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
	UIS.InputChanged:Connect(function(i) if drag and i.UserInputType == Enum.UserInputType.MouseMovement then set(i.Position.X) end end)
	return function(v)
		local pct = math.clamp((v - minV) / (maxV - minV), 0, 1)
		fill.Size, lbl.Text = UDim2.new(pct, 0, 1, 0), text .. ": " .. v
		cb(v)
	end
end

local function addBtn(parent, x, w, y, text, col, cb)
	local b = Instance.new("TextButton", parent)
	b.Size, b.Position, b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize = UDim2.new(w, -4, 0, 32), UDim2.new(x, 2, 0, y), col, text, Color3.new(1, 1, 1), Enum.Font.GothamBold, 12
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	b.MouseButton1Click:Connect(cb)
	return b
end

local function addCheck(parent, y, text, cb)
	local row = Instance.new("TextButton", parent)
	row.Size, row.Position, row.BackgroundColor3, row.Text = UDim2.new(1, 0, 0, 34), UDim2.new(0, 0, 0, y), Color3.fromRGB(24, 28, 37), ""
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
	local box = Instance.new("TextLabel", row)
	box.Size, box.Position, box.BackgroundColor3, box.Text, box.TextColor3, box.Font, box.TextSize = UDim2.new(0, 20, 0, 20), UDim2.new(0, 8, 0.5, -10), Color3.fromRGB(45, 50, 62), "", Color3.new(1, 1, 1), Enum.Font.GothamBold, 14
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
	local lbl = Instance.new("TextLabel", row)
	lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment = UDim2.new(1, -38, 1, 0), UDim2.new(0, 36, 0, 0), 1, text, Color3.new(1, 1, 1), Enum.Font.GothamBold, 12, Enum.TextXAlignment.Left
	local on = false
	row.MouseButton1Click:Connect(function()
		on = not on
		box.BackgroundColor3, box.Text = on and Color3.fromRGB(65, 145, 255) or Color3.fromRGB(45, 50, 62), on and "✓" or ""
		cb(on)
	end)
end

local function toggleMenu()
	isOpen = not isOpen
	body.Visible = isOpen
	main.Size = isOpen and UDim2.new(0, 440, 0, 305) or UDim2.new(0, 145, 0, 38)
	minBtn.Text, minBtn.BackgroundColor3 = isOpen and "-" or "+", isOpen and Color3.fromRGB(215, 65, 75) or Color3.fromRGB(50, 175, 95)
end
minBtn.MouseButton1Click:Connect(toggleMenu)
UIS.InputBegan:Connect(function(i, g) if not g and i.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end end)

local drag, dStart, sPos
top.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true dStart = i.Position sPos = main.Position end end)




-- Finish top-bar dragging
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
UIS.InputChanged:Connect(function(i)
	if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
		local d = i.Position - dStart
		main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
	end
end)

-- ==========================================
-- PART 2: PLAYER & GOD TAB
-- ==========================================
local pPlayer = addTab("Player & God", 1)

local setSpd = addSlider(pPlayer, 4, "Local Player Speed", 16, 100, 16, function(v)
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if h then h.WalkSpeed = v end
end)

addBtn(pPlayer, 0, 1, 58, "Reset Speed (16)", Color3.fromRGB(48, 54, 68), function()
	setSpd(16)
end)

local function setGod(state)
	god = state
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Dead, not god)
		h.MaxHealth = god and math.huge or 100
		h.Health = god and math.huge or 100
		if god and not c:FindFirstChild("ADGodFF") then
			local ff = Instance.new("ForceField", c)
			ff.Name, ff.Visible = "ADGodFF", false
		elseif not god and c:FindFirstChild("ADGodFF") then
			c.ADGodFF:Destroy()
		end
	end
end

addCheck(pPlayer, 98, "God Mode (Immortal)", setGod)

local function setInvis(state)
	invis = state
	local c = player.Character
	if not c then return end
	for _, o in ipairs(c:GetDescendants()) do
		if (o:IsA("BasePart") and o.Name ~= "HumanoidRootPart") or o:IsA("Decal") or o:IsA("Texture") then
			o.Transparency = invis and 1 or 0
		end
	end
end

addCheck(pPlayer, 138, "Invisible Mode", setInvis)

RunService.Heartbeat:Connect(function()
	if god and player.Character then
		local h = player.Character:FindFirstChildOfClass("Humanoid")
		if h then
			h:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
			if h.Health < h.MaxHealth or h.Health <= 0 then
				h.MaxHealth = math.huge
				h.Health = math.huge
			end
		end
	end
end)

player.CharacterAdded:Connect(function()
	task.wait(0.2)
	if god then setGod(true) end
	if invis then setInvis(true) end
end)

-- ==========================================
-- PART 3: FLY & NOCLIP TAB
-- ==========================================
local pMove = addTab("Fly & Noclip", 2)

local flyBtn
flyBtn = addBtn(pMove, 0, 1, 4, "Fly Mode: OFF", Color3.fromRGB(48, 54, 68), function()
	flying = not flying
	flyBtn.Text = flying and "Fly Mode: ON" or "Fly Mode: OFF"
	flyBtn.BackgroundColor3 = flying and Color3.fromRGB(45, 175, 95) or Color3.fromRGB(48, 54, 68)
	local c = player.Character
	local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
	if flying and r and h then
		h.PlatformStand = true
		bg = Instance.new("BodyGyro", r)
		bg.P, bg.MaxTorque, bg.CFrame = 9e4, Vector3.new(9e9, 9e9, 9e9), r.CFrame
		bv = Instance.new("BodyVelocity", r)
		bv.MaxForce, bv.Velocity = Vector3.new(9e9, 9e9, 9e9), Vector3.zero
	else
		if bg then bg:Destroy() bg = nil end
		if bv then bv:Destroy() bv = nil end
		if h then h.PlatformStand = false end
	end
end)

addSlider(pMove, 42, "Fly Speed", 10, 500, 50, function(v)
	flySpd = v
end)

local ncBtn
ncBtn = addBtn(pMove, 0, 1, 98, "Noclip Mode: OFF", Color3.fromRGB(48, 54, 68), function()
	noclip = not noclip
	ncBtn.Text = noclip and "Noclip Mode: ON" or "Noclip Mode: OFF"
	ncBtn.BackgroundColor3 = noclip and Color3.fromRGB(130, 85, 245) or Color3.fromRGB(48, 54, 68)
	local c = player.Character
	if not noclip and c then
		local h = c:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = 16 end
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = true end
		end
	end
end)

addSlider(pMove, 136, "Noclip Speed", 16, 300, 50, function(v)
	noclipSpd = v
end)

RunService.Stepped:Connect(function()
	if noclip and player.Character then
		local h = player.Character:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = noclipSpd end
		for _, p in ipairs(player.Character:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if flying and bg and bv then
		local d = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then d += camera.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then d -= camera.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then d -= camera.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then d += camera.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then d += Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then d -= Vector3.yAxis end
		bv.Velocity = (d.Magnitude > 0 and d.Unit or Vector3.zero) * (noclip and noclipSpd or flySpd)
		bg.CFrame = camera.CFrame
	end
end)

player.CharacterAdded:Connect(function()
	flying = false
	flyBtn.Text = "Fly Mode: OFF"
	flyBtn.BackgroundColor3 = Color3.fromRGB(48, 54, 68)
	if bg then bg:Destroy() bg = nil end
	if bv then bv:Destroy() bv = nil end
end)



-- ==========================================
-- PART 4: ULTRA-MODERN F3X BTOOLS BUILDER
-- ==========================================
local pF3X = addTab("F3X BTools", 3)

local function updateF3X()
	if selBox then selBox:Destroy() selBox = nil end
	if handles then handles:Destroy() handles = nil end
	if not f3x or not selPart or not selPart.Parent then return end

	selBox = Instance.new("SelectionBox", gui)
	selBox.Adornee = selPart
	selBox.Color3 = Color3.fromRGB(0, 195, 255)
	selBox.LineThickness = 0.05

	if f3xMode == "Rotate" then
		handles = Instance.new("ArcHandles", gui)
		handles.Adornee = selPart
		handles.Color3 = Color3.fromRGB(255, 180, 45)
		handles.MouseButton1Down:Connect(function() startCF = selPart.CFrame end)
		handles.MouseDrag:Connect(function(ax, ang)
			selPart.CFrame = startCF * CFrame.fromAxisAngle(Vector3.FromAxis(ax), math.rad(math.floor(math.deg(ang) / 15 + 0.5) * 15))
		end)
	else
		handles = Instance.new("Handles", gui)
		handles.Style = (f3xMode == "Scale") and Enum.HandlesStyle.Resize or Enum.HandlesStyle.Movement
		handles.Adornee = selPart
		handles.Color3 = (f3xMode == "Scale") and Color3.fromRGB(50, 215, 120) or Color3.fromRGB(65, 165, 255)
		handles.MouseButton1Down:Connect(function() startCF = selPart.CFrame startSz = selPart.Size end)
		handles.MouseDrag:Connect(function(face, dist)
			local s, ax = math.floor(dist + 0.5), Vector3.FromNormalId(face)
			if f3xMode == "Move" then
				selPart.CFrame = startCF * CFrame.new(ax * s)
			else
				local ns = startSz + Vector3.new(math.abs(ax.X), math.abs(ax.Y), math.abs(ax.Z)) * s
				if ns.X >= 1 and ns.Y >= 1 and ns.Z >= 1 then
					selPart.Size = ns
					selPart.CFrame = startCF * CFrame.new(ax * (s / 2))
				end
			end
		end)
	end
end

local f3xBtn
f3xBtn = addBtn(pF3X, 0, 1, 4, "Give F3X & BTools (OFF)", Color3.fromRGB(65, 145, 255), function()
	f3x = not f3x
	f3xBtn.Text = f3x and "F3X & BTools: ON (Click Parts)" or "Give F3X & BTools (OFF)"
	f3xBtn.BackgroundColor3 = f3x and Color3.fromRGB(45, 175, 95) or Color3.fromRGB(65, 145, 255)
	if f3x then
		local bp = player:FindFirstChildOfClass("Backpack")
		if bp then
			for _, t in ipairs({Enum.BinType.Grab, Enum.BinType.Clone, Enum.BinType.Hammer}) do
				Instance.new("HopperBin", bp).BinType = t
			end
		end
	else
		selPart = nil
		updateF3X()
	end
end)

local mBtns = {}
local function setF3XMode(m)
	f3xMode = m
	for k, b in pairs(mBtns) do
		b.BackgroundColor3 = (k == m) and Color3.fromRGB(65, 145, 255) or Color3.fromRGB(36, 41, 52)
	end
	updateF3X()
end

mBtns["Move"] = addBtn(pF3X, 0, 0.33, 42, "Move", Color3.fromRGB(65, 145, 255), function() setF3XMode("Move") end)
mBtns["Scale"] = addBtn(pF3X, 0.33, 0.33, 42, "Scale", Color3.fromRGB(36, 41, 52), function() setF3XMode("Scale") end)
mBtns["Rotate"] = addBtn(pF3X, 0.66, 0.34, 42, "Rotate", Color3.fromRGB(36, 41, 52), function() setF3XMode("Rotate") end)

addBtn(pF3X, 0, 0.5, 80, "+ Spawn Part", Color3.fromRGB(45, 175, 95), function()
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local p = Instance.new("Part", workspace)
	p.Size, p.Anchored, p.Color = Vector3.new(6, 1, 6), true, Color3.fromRGB(65, 145, 255)
	p.Position = r and (r.Position + r.CFrame.LookVector * 10) or Vector3.new(0, 10, 0)
	f3x, selPart = true, p
	f3xBtn.Text, f3xBtn.BackgroundColor3 = "F3X & BTools: ON (Click Parts)", Color3.fromRGB(45, 175, 95)
	setF3XMode("Move")
end)

addBtn(pF3X, 0.5, 0.5, 80, "Clone Part", Color3.fromRGB(48, 54, 68), function()
	if selPart then
		local c = selPart:Clone()
		c.Position += Vector3.new(0, 2, 0)
		c.Parent = selPart.Parent
		selPart = c
		updateF3X()
	end
end)

addBtn(pF3X, 0, 0.5, 118, "Toggle Anchor", Color3.fromRGB(48, 54, 68), function()
	if selPart then selPart.Anchored = not selPart.Anchored end
end)

addBtn(pF3X, 0.5, 0.5, 118, "Delete Part", Color3.fromRGB(215, 65, 75), function()
	if selPart then selPart:Destroy() selPart = nil updateF3X() end
end)

mouse.Button1Down:Connect(function()
	if not f3x or #player.PlayerGui:GetGuiObjectsAtPosition(mouse.X, mouse.Y) > 0 then return end
	local t = mouse.Target
	if t and t:IsA("BasePart") and t.Name ~= "Baseplate" and not t:IsDescendantOf(player.Character) then
		selPart = t
		updateF3X()
	end
end)


-- ==========================================
-- PART 5: OBBY TAB (DROPDOWN SPAWNER + BUILDING TOOLS)
-- ==========================================
local pObby = addTab("Obby Spawner", 4)
local activeSpinners = {}
local selectedObbyItem = "Cylinder"

-- Live Spinning Laser Loop
RunService.Heartbeat:Connect(function(dt)
	for i = #activeSpinners, 1, -1 do
		local sp = activeSpinners[i]
		if sp and sp.Parent then
			sp.CFrame *= CFrame.Angles(0, math.rad(110) * dt, 0)
		else
			table.remove(activeSpinners, i)
		end
	end
end)

local function spawnObbyPart(partType)
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local spawnPos = r and (r.Position + r.CFrame.LookVector * 10) or Vector3.new(0, 10, 0)

	if partType == "Truss" then
		local p = Instance.new("TrussPart", workspace)
		p.Name = "ObbyTruss"
		p.Size = Vector3.new(2, 12, 2)
		p.Anchored = true
		p.Color = Color3.fromRGB(95, 105, 120)
		p.Material = Enum.Material.Metal
		p.Position = spawnPos + Vector3.new(0, 4, 0)
		f3x, selPart = true, p
		updateF3X()
		return
	end

	local p = Instance.new("Part", workspace)
	p.Anchored = true
	p.Position = spawnPos

	if partType == "Cylinder" then
		p.Name = "ObbyCylinder"
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(2, 8, 8)
		p.CFrame = CFrame.new(spawnPos) * CFrame.Angles(0, 0, math.rad(90))
		p.Color = Color3.fromRGB(65, 145, 255)
		p.Material = Enum.Material.SmoothPlastic

	elseif partType == "Sphere" then
		p.Name = "ObbySphere"
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(6, 6, 6)
		p.Color = Color3.fromRGB(165, 85, 255)
		p.Material = Enum.Material.SmoothPlastic

	elseif partType == "Laser (KillBrick)" then
		p.Name = "KillBrick"
		p:AddTag("KillBrick")
		p.Size = Vector3.new(8, 1, 1)
		p.Color = Color3.fromRGB(255, 45, 45)
		p.Material = Enum.Material.Neon
		p.Touched:Connect(function(hit)
			if not god then
				local h = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
				if h then h.Health = 0 end
			end
		end)

	elseif partType == "Spinning Laser" then
		p.Name = "Spinner"
		p:AddTag("Spinner")
		p.Size = Vector3.new(16, 1.2, 1.2)
		p.Color = Color3.fromRGB(255, 155, 35)
		p.Material = Enum.Material.Neon
		table.insert(activeSpinners, p)
		p.Touched:Connect(function(hit)
			if not god then
				local h = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
				if h then h.Health = 0 end
			end
		end)

	elseif partType == "FadePart" then
		p.Name = "FadePart"
		p:AddTag("FadePart")
		p.Size = Vector3.new(6, 1, 6)
		p.Color = Color3.fromRGB(85, 175, 255)
		p.Material = Enum.Material.SmoothPlastic
		local busy = false
		p.Touched:Connect(function(hit)
			local h = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
			if h and not busy then
				busy = true
				for i = 1, 10 do p.Transparency = i / 10 task.wait(0.05) end
				p.CanCollide = false
				task.wait(2)
				p.Transparency, p.CanCollide, busy = 0, true, false
			end
		end)

	elseif partType == "BouncePad" then
		p.Name = "BouncePad"
		p:AddTag("BouncePad")
		p.Size = Vector3.new(6, 1, 6)
		p.Color = Color3.fromRGB(50, 225, 115)
		p.Material = Enum.Material.Neon
		p.Touched:Connect(function(hit)
			local root = hit.Parent and hit.Parent:FindFirstChild("HumanoidRootPart")
			if root then
				root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 90, root.AssemblyLinearVelocity.Z)
			end
		end)
	end

	f3x, selPart = true, p
	updateF3X()
end

-- 1. Dropdown Toggle Button ("Obby Parts: Cylinder ▼")
local dropOpen = false
local dropBtn
local dropFrame = Instance.new("ScrollingFrame", pObby)
dropFrame.Size = UDim2.new(1, -4, 0, 128)
dropFrame.Position = UDim2.new(0, 2, 0, 38)
dropFrame.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
dropFrame.BorderSizePixel = 0
dropFrame.Visible = false
dropFrame.ZIndex = 10
dropFrame.ScrollBarThickness = 3
dropFrame.ScrollBarImageColor3 = Color3.fromRGB(65, 145, 255)
Instance.new("UICorner", dropFrame).CornerRadius = UDim.new(0, 8)
local dropStroke = Instance.new("UIStroke", dropFrame)
dropStroke.Color = Color3.fromRGB(65, 145, 255)

local dropLayout = Instance.new("UIListLayout", dropFrame)
dropLayout.Padding = UDim.new(0, 3)

local obbyChoices = {
	"Cylinder",
	"Sphere",
	"Truss",
	"Laser (KillBrick)",
	"Spinning Laser",
	"FadePart",
	"BouncePad"
}

dropBtn = addBtn(pObby, 0, 1, 4, "Obby Parts: Cylinder  ▼", Color3.fromRGB(36, 42, 56), function()
	dropOpen = not dropOpen
	dropFrame.Visible = dropOpen
	dropBtn.Text = "Obby Parts: " .. selectedObbyItem .. (dropOpen and "  ▲" or "  ▼")
end)

for _, choice in ipairs(obbyChoices) do
	local opt = Instance.new("TextButton", dropFrame)
	opt.Size = UDim2.new(1, -6, 0, 26)
	opt.BackgroundColor3 = Color3.fromRGB(30, 35, 46)
	opt.Text = "  " .. choice
	opt.TextColor3 = Color3.new(1, 1, 1)
	opt.Font = Enum.Font.GothamBold
	opt.TextSize = 11
	opt.TextXAlignment = Enum.TextXAlignment.Left
	opt.ZIndex = 11
	Instance.new("UICorner", opt).CornerRadius = UDim.new(0, 5)

	opt.MouseButton1Click:Connect(function()
		selectedObbyItem = choice
		dropOpen = false
		dropFrame.Visible = false
		dropBtn.Text = "Obby Parts: " .. choice .. "  ▼"
	end)
end
dropFrame.CanvasSize = UDim2.new(0, 0, 0, #obbyChoices * 29 + 6)

-- 2. Spawn Selected Obby Part Button
addBtn(pObby, 0, 1, 44, "+ Spawn Selected Obby Part", Color3.fromRGB(45, 175, 95), function()
	spawnObbyPart(selectedObbyItem)
end)

-- 3. Give Actual Building Tools (Grab, Clone, Hammer + Activates F3X Handles)
addBtn(pObby, 0, 1, 86, "+ Give Building Tools (BTools & F3X)", Color3.fromRGB(65, 145, 255), function()
	f3x = true
	if f3xBtn then
		f3xBtn.Text = "F3X & BTools: ON (Click Parts)"
		f3xBtn.BackgroundColor3 = Color3.fromRGB(45, 175, 95)
	end
	local bp = player:FindFirstChildOfClass("Backpack")
	if bp then
		local tools = {
			{Name = "MoveTool", Type = Enum.BinType.Grab},
			{Name = "CloneTool", Type = Enum.BinType.Clone},
			{Name = "DeleteTool", Type = Enum.BinType.Hammer}
		}
		for _, info in ipairs(tools) do
			if not bp:FindFirstChild(info.Name) then
				local bin = Instance.new("HopperBin", bp)
				bin.Name = info.Name
				bin.BinType = info.Type
			end
		end
	end
end)


-- ==========================================
-- PART 6: ADVANCED PART PROPERTIES (5 ACCORDION DROPDOWNS)
-- ==========================================
local pColor = addTab("Part Props", 5)

local propScroll = Instance.new("ScrollingFrame", pColor)
propScroll.Size = UDim2.new(1, 0, 1, 0)
propScroll.BackgroundTransparency = 1
propScroll.BorderSizePixel = 0
propScroll.ScrollBarThickness = 4
propScroll.ScrollBarImageColor3 = Color3.fromRGB(65, 145, 255)

local curHue, curSat, curVal = 0, 1, 1
local lockedPart = nil
local copiedColor = Color3.new(1, 1, 1)

local secState = {
	wheel = true,
	canvas = false,
	text3d = false,
	classicMat = false,
	modernMat = false
}

-- Helper: Get the proper visible face for Blocks, Cylinders (Right/Left circular face), and Spheres (Front)
local function getBestSurfaceFace(part)
	if part:IsA("Part") then
		if part.Shape == Enum.PartType.Cylinder then
			return Enum.NormalId.Right -- Circular flat face of a cylinder
		elseif part.Shape == Enum.PartType.Ball then
			return Enum.NormalId.Front -- Front face projected onto sphere
		end
	end
	return Enum.NormalId.Top
end

-- ==========================================
-- 1. PRO HARMONY RING COLOR WHEEL (PALETTON-STYLE)
-- ==========================================
local wheelBtn = addBtn(propScroll, 0, 1, 2, "Advanced Color Wheel  ▲", Color3.fromRGB(36, 42, 56), function() end)
local wheelPanel = Instance.new("Frame", propScroll)
wheelPanel.Size = UDim2.new(1, -4, 0, 226)
wheelPanel.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
wheelPanel.BorderSizePixel = 0
Instance.new("UICorner", wheelPanel).CornerRadius = UDim.new(0, 8)

local harmonyMode = "Triad" -- Mono, Comp, Triad, Tetrad
local curHue, curSat, curVal = 0.71, 0.85, 0.95

-- Top Harmony Mode Buttons (Like the top bar in your screenshot)
local modeNames = {"Mono", "Comp", "Triad", "Tetrad"}
local modeBtns = {}
for idx, mName in ipairs(modeNames) do
	local mb = Instance.new("TextButton", wheelPanel)
	mb.Size = UDim2.new(0, 34, 0, 22)
	mb.Position = UDim2.new(0, 6 + (idx - 1) * 37, 0, 6)
	mb.BackgroundColor3 = (mName == harmonyMode) and Color3.fromRGB(65, 145, 255) or Color3.fromRGB(34, 39, 50)
	mb.Text = mName
	mb.TextColor3 = Color3.new(1, 1, 1)
	mb.Font = Enum.Font.GothamBold
	mb.TextSize = 9
	Instance.new("UICorner", mb).CornerRadius = UDim.new(0, 5)
	modeBtns[mName] = mb
end

-- Hue Degree Readout Pill ("Hue: 255°")
local hueDegLbl = Instance.new("TextLabel", wheelPanel)
hueDegLbl.Size, hueDegLbl.Position = UDim2.new(0, 66, 0, 18), UDim2.new(0, 6, 0, 32)
hueDegLbl.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
hueDegLbl.Text = "Hue: 255°"
hueDegLbl.TextColor3 = Color3.fromRGB(200, 215, 240)
hueDegLbl.Font = Enum.Font.GothamBold
hueDegLbl.TextSize = 10
Instance.new("UICorner", hueDegLbl).CornerRadius = UDim.new(0, 4)

-- Outer Rainbow Hue Ring (146x146)
local outerRing = Instance.new("ImageLabel", wheelPanel)
outerRing.Size = UDim2.new(0, 146, 0, 146)
outerRing.Position = UDim2.new(0, 8, 0, 54)
outerRing.BackgroundTransparency = 1
outerRing.Image = "rbxassetid://6020299385"
Instance.new("UICorner", outerRing).CornerRadius = UDim.new(1, 0)

-- Inner Center Saturation / Brightness Disc (Like the center circle in your screenshot)
local innerDisc = Instance.new("Frame", outerRing)
innerDisc.Size = UDim2.new(0, 84, 0, 84)
innerDisc.Position = UDim2.new(0.5, -42, 0.5, -42)
innerDisc.BackgroundColor3 = Color3.fromHSV(curHue, 1, 1)
innerDisc.BorderSizePixel = 0
Instance.new("UICorner", innerDisc).CornerRadius = UDim.new(1, 0)
local discStroke = Instance.new("UIStroke", innerDisc)
discStroke.Color, discStroke.Thickness = Color3.fromRGB(18, 21, 28), 3

-- White-to-Transparent Saturation Gradient + Black Value Overlay on Inner Disc
local satOverlay = Instance.new("Frame", innerDisc)
satOverlay.Size = UDim2.new(1, 0, 1, 0)
satOverlay.BackgroundColor3 = Color3.new(1, 1, 1)
satOverlay.BorderSizePixel = 0
Instance.new("UICorner", satOverlay).CornerRadius = UDim.new(1, 0)
local satGrad = Instance.new("UIGradient", satOverlay)
satGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1))
satGrad.Transparency = NumberSequence.new(0, 1)

local valOverlay = Instance.new("Frame", innerDisc)
valOverlay.Size = UDim2.new(1, 0, 1, 0)
valOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
valOverlay.BorderSizePixel = 0
Instance.new("UICorner", valOverlay).CornerRadius = UDim.new(1, 0)
local valGrad = Instance.new("UIGradient", valOverlay)
valGrad.Rotation = 90
valGrad.Transparency = NumberSequence.new(1, 0)

-- Outer Ring Primary Cursor + 3 Harmony Companion Dots
local function makeDot(size, borderCol)
	local d = Instance.new("Frame", outerRing)
	d.Size = UDim2.new(0, size, 0, size)
	d.AnchorPoint = Vector2.new(0.5, 0.5)
	d.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
	Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
	local s = Instance.new("UIStroke", d)
	s.Color, s.Thickness = borderCol, 2
	return d
end

local mainRingDot = makeDot(13, Color3.new(1, 1, 1))
local harmDots = { makeDot(9, Color3.fromRGB(180, 190, 210)), makeDot(9, Color3.fromRGB(180, 190, 210)), makeDot(9, Color3.fromRGB(180, 190, 210)) }

-- Inner Disc Shade Cursor
local innerDot = Instance.new("Frame", innerDisc)
innerDot.Size = UDim2.new(0, 11, 0, 11)
innerDot.AnchorPoint = Vector2.new(0.5, 0.5)
innerDot.Position = UDim2.new(0.85, 0, 0.15, 0)
innerDot.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
Instance.new("UICorner", innerDot).CornerRadius = UDim.new(1, 0)
local inStroke = Instance.new("UIStroke", innerDot)
inStroke.Color, inStroke.Thickness = Color3.new(1, 1, 1), 2

-- Right Column: Base RGB / Hex Box + Clickable Harmony Swatches + Actions
local preview = Instance.new("Frame", wheelPanel)
preview.Size, preview.Position = UDim2.new(0, 128, 0, 38), UDim2.new(0, 162, 0, 6)
preview.BackgroundColor3 = Color3.fromHSV(curHue, curSat, curVal)
Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 7)

local rgbLbl = Instance.new("TextLabel", preview)
rgbLbl.Size, rgbLbl.BackgroundTransparency = UDim2.new(1, 0, 1, 0), 1
rgbLbl.TextColor3, rgbLbl.Font, rgbLbl.TextSize = Color3.new(1, 1, 1), Enum.Font.GothamBold, 10
rgbLbl.TextStrokeTransparency = 0.5

-- 4 Clickable Harmony Swatch Boxes
local swatchBtns = {}
for sIdx = 1, 4 do
	local sb = Instance.new("TextButton", wheelPanel)
	sb.Size = UDim2.new(0, 29, 0, 28)
	sb.Position = UDim2.new(0, 162 + (sIdx - 1) * 33, 0, 50)
	sb.Text = ""
	Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 6)
	swatchBtns[sIdx] = sb
	sb.MouseButton1Click:Connect(function()
		local target = lockedPart or selPart
		if target and target.Parent and target.Name ~= "Baseplate" then
			target.Color = sb.BackgroundColor3
		end
	end)
end

local function getHarmonyOffsets()
	if harmonyMode == "Comp" then return {0.5}
	elseif harmonyMode == "Triad" then return {0.333, 0.666}
	elseif harmonyMode == "Tetrad" then return {0.25, 0.5, 0.75}
	end
	return {}
end

local function updateProWheel()
	local col = Color3.fromHSV(curHue, curSat, curVal)
	local r, g, b = math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5)

	preview.BackgroundColor3 = col
	innerDisc.BackgroundColor3 = Color3.fromHSV(curHue, 1, 1)
	hueDegLbl.Text = string.format("Hue: %d°", math.floor(curHue * 360 + 0.5) % 360)
	rgbLbl.Text = string.format("Base RGB: %d,%d,%d\n#%02X%02X%02X", r, g, b, r, g, b)

	-- Position primary dot on outer ring (radius = 58px)
	local ringR = 58
	local ang = curHue * 2 * math.pi
	mainRingDot.Position = UDim2.new(0.5, math.cos(ang) * ringR, 0.5, math.sin(ang) * ringR)

	-- Update harmony companion dots & swatches
	local offsets = getHarmonyOffsets()
	swatchBtns[1].BackgroundColor3 = col
	for i = 1, 3 do
		local off = offsets[i]
		if off then
			local h2 = (curHue + off) % 1
			local a2 = h2 * 2 * math.pi
			harmDots[i].Visible = true
			harmDots[i].Position = UDim2.new(0.5, math.cos(a2) * ringR, 0.5, math.sin(a2) * ringR)
			swatchBtns[i + 1].Visible = true
			swatchBtns[i + 1].BackgroundColor3 = Color3.fromHSV(h2, curSat, curVal)
		else
			harmDots[i].Visible = false
			swatchBtns[i + 1].Visible = false
		end
	end

	local target = lockedPart or selPart
	if target and target.Parent and target.Name ~= "Baseplate" then
		target.Color = col
	end
end

for mName, mb in pairs(modeBtns) do
	mb.MouseButton1Click:Connect(function()
		harmonyMode = mName
		for k, btn in pairs(modeBtns) do
			btn.BackgroundColor3 = (k == mName) and Color3.fromRGB(65, 145, 255) or Color3.fromRGB(34, 39, 50)
		end
		updateProWheel()
	end)
end

addBtn(wheelPanel, 0.55, 0.21, 86, "Copy", Color3.fromRGB(48, 54, 68), function()
	copiedColor = Color3.fromHSV(curHue, curSat, curVal)
end)
addBtn(wheelPanel, 0.77, 0.21, 86, "Paste", Color3.fromRGB(48, 54, 68), function()
	local target = lockedPart or selPart
	if target and target.Parent and target.Name ~= "Baseplate" then
		target.Color = copiedColor
		preview.BackgroundColor3 = copiedColor
	end
end)
addBtn(wheelPanel, 0.55, 0.43, 124, "Toggle Neon", Color3.fromRGB(65, 145, 255), function()
	local target = lockedPart or selPart
	if target and target.Parent and target.Name ~= "Baseplate" then
		target.Material = (target.Material == Enum.Material.Neon) and Enum.Material.SmoothPlastic or Enum.Material.Neon
	end
end)
addBtn(wheelPanel, 0.55, 0.43, 162, "Reset Shade", Color3.fromRGB(48, 54, 68), function()
	curSat, curVal = 1, 1
	innerDot.Position = UDim2.new(0.88, 0, 0.12, 0)
	updateProWheel()
end)

-- Drag Handlers for Outer Hue Ring & Inner Shade Disc
local dragTarget = nil -- "ring" or "disc"

local function handleWheelDrag(pos)
	if dragTarget == "ring" then
		local center = outerRing.AbsolutePosition + (outerRing.AbsoluteSize / 2)
		local offset = Vector2.new(pos.X - center.X, pos.Y - center.Y)
		curHue = (math.atan2(offset.Y, offset.X) / (2 * math.pi)) % 1
		updateProWheel()
	elseif dragTarget == "disc" then
		local relX = math.clamp((pos.X - innerDisc.AbsolutePosition.X) / innerDisc.AbsoluteSize.X, 0, 1)
		local relY = math.clamp((pos.Y - innerDisc.AbsolutePosition.Y) / innerDisc.AbsoluteSize.Y, 0, 1)
		curSat = relX
		curVal = 1 - relY
		innerDot.Position = UDim2.new(relX, 0, relY, 0)
		updateProWheel()
	end
end

innerDisc.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		if selPart and selPart.Name ~= "Baseplate" then lockedPart = selPart end
		dragTarget = "disc"
		handleWheelDrag(i.Position)
	end
end)

outerRing.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 and dragTarget == nil then
		if selPart and selPart.Name ~= "Baseplate" then lockedPart = selPart end
		dragTarget = "ring"
		handleWheelDrag(i.Position)
	end
end)

UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		if dragTarget and lockedPart then selPart = lockedPart updateF3X() end
		dragTarget = nil
	end
end)

UIS.InputChanged:Connect(function(i)
	if dragTarget and i.UserInputType == Enum.UserInputType.MouseMovement then
		handleWheelDrag(i.Position)
	end
end)

updateProWheel()


-- ==========================================
-- 2. SMOOTH FREEHAND 3D CANVAS PAINTER (WORKS ON BLOCKS, CYLINDERS & SPHERES)
-- ==========================================
local canvasBtn = addBtn(propScroll, 0, 1, 256, "3D Part Canvas Painter  ▼", Color3.fromRGB(36, 42, 56), function() end)
local canvasPanel = Instance.new("Frame", propScroll)
canvasPanel.Size = UDim2.new(1, -4, 0, 224)
canvasPanel.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
canvasPanel.BorderSizePixel = 0
canvasPanel.Visible = false
Instance.new("UICorner", canvasPanel).CornerRadius = UDim.new(0, 8)

local brushHue, brushSat, brushVal = 0, 1, 1
local brushThickness = 8

local hueBar = Instance.new("TextButton", canvasPanel)
hueBar.Size, hueBar.Position, hueBar.BackgroundColor3, hueBar.Text, hueBar.AutoButtonColor = UDim2.new(0, 132, 0, 16), UDim2.new(0, 152, 0, 8), Color3.new(1, 1, 1), "", false
Instance.new("UICorner", hueBar).CornerRadius = UDim.new(0, 5)
local hueGrad = Instance.new("UIGradient", hueBar)
hueGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
	ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
	ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
	ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
})

local shadeBar = Instance.new("TextButton", canvasPanel)
shadeBar.Size, shadeBar.Position, shadeBar.BackgroundColor3, shadeBar.Text, shadeBar.AutoButtonColor = UDim2.new(0, 132, 0, 16), UDim2.new(0, 152, 0, 28), Color3.new(1, 1, 1), "", false
Instance.new("UICorner", shadeBar).CornerRadius = UDim.new(0, 5)
local shadeGrad = Instance.new("UIGradient", shadeBar)
shadeGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(1.0, Color3.new(0, 0, 0))
})

local brushPreview = Instance.new("Frame", canvasPanel)
brushPreview.Size, brushPreview.Position, brushPreview.BackgroundColor3 = UDim2.new(0, 132, 0, 20), UDim2.new(0, 152, 0, 48), Color3.fromRGB(255, 0, 0)
Instance.new("UICorner", brushPreview).CornerRadius = UDim.new(0, 5)
local bpTxt = Instance.new("TextLabel", brushPreview)
bpTxt.Size, bpTxt.BackgroundTransparency, bpTxt.Text, bpTxt.TextColor3, bpTxt.Font, bpTxt.TextSize = UDim2.new(1,0,1,0), 1, "Active Brush Color", Color3.new(1,1,1), Enum.Font.GothamBold, 10

local function refreshBrushColor()
	shadeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.5, Color3.fromHSV(brushHue, 1, 1)),
		ColorSequenceKeypoint.new(1.0, Color3.new(0, 0, 0))
	})
	brushPreview.BackgroundColor3 = Color3.fromHSV(brushHue, brushSat, brushVal)
end

local hDrag, sDrag = false, false
hueBar.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		hDrag = true
		brushHue = math.clamp((i.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 0.999)
		refreshBrushColor()
	end
end)
shadeBar.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		sDrag = true
		local pct = math.clamp((i.Position.X - shadeBar.AbsolutePosition.X) / shadeBar.AbsoluteSize.X, 0, 1)
		if pct <= 0.5 then brushSat = pct * 2 brushVal = 1 else brushSat = 1 brushVal = 1 - ((pct - 0.5) * 2) end
		refreshBrushColor()
	end
end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then hDrag, sDrag = false, false end end)
UIS.InputChanged:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseMovement then
		if hDrag then
			brushHue = math.clamp((i.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 0.999)
			refreshBrushColor()
		elseif sDrag then
			local pct = math.clamp((i.Position.X - shadeBar.AbsolutePosition.X) / shadeBar.AbsoluteSize.X, 0, 1)
			if pct <= 0.5 then brushSat = pct * 2 brushVal = 1 else brushSat = 1 brushVal = 1 - ((pct - 0.5) * 2) end
			refreshBrushColor()
		end
	end
end)

local canvasPad = Instance.new("TextButton", canvasPanel)
canvasPad.Size, canvasPad.Position, canvasPad.BackgroundColor3, canvasPad.BorderSizePixel, canvasPad.ClipsDescendants, canvasPad.Text, canvasPad.AutoButtonColor = UDim2.new(0, 136, 0, 136), UDim2.new(0, 8, 0, 8), Color3.new(1, 1, 1), 0, true, "", false
Instance.new("UICorner", canvasPad).CornerRadius = UDim.new(0, 6)

-- Universal 3D Surface Projection (Works on Blocks, Cylinders, Spheres & Wedges!)
local function getOrCreateUniversalCanvas(target)
	if not target or not target.Parent or target.Name == "Baseplate" then return nil end
	local isSphere = target:IsA("Part") and target.Shape == Enum.PartType.Ball
	local holder = target
	-- For Spheres, create an invisible tight-fitting projection box welded to the sphere so SurfaceGui renders cleanly!
	if isSphere then
		holder = target:FindFirstChild("ADSphereCanvasWrap")
		if not holder then
			holder = Instance.new("Part")
			holder.Name = "ADSphereCanvasWrap"
			holder.Size = target.Size * 0.92
			holder.CFrame = target.CFrame
			holder.Transparency = 1
			holder.CanCollide = false
			holder.Massless = true
			holder.Parent = target
			local w = Instance.new("WeldConstraint", holder)
			w.Part0, w.Part1 = target, holder
		end
	end
	local sg = holder:FindFirstChild("ADPartCanvas")
	if not sg then
		sg = Instance.new("SurfaceGui", holder)
		sg.Name = "ADPartCanvas"
		sg.Face = getBestSurfaceFace(target)
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(272, 272)
		sg.ClipsDescendants = true
	end
	return sg
end
local function stampStroke(normX, normY, col, normSize)
	local dot = Instance.new("Frame", canvasPad)
	dot.Size, dot.AnchorPoint, dot.Position, dot.BackgroundColor3, dot.BorderSizePixel = UDim2.new(normSize, 0, normSize, 0), Vector2.new(0.5, 0.5), UDim2.new(normX, 0, normY, 0), col, 0
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	local sg = getOrCreateUniversalCanvas(selPart)
	if sg then
		local pDot = Instance.new("Frame", sg)
		pDot.Size, pDot.AnchorPoint, pDot.Position, pDot.BackgroundColor3, pDot.BorderSizePixel = UDim2.new(normSize, 0, normSize, 0), Vector2.new(0.5, 0.5), UDim2.new(normX, 0, normY, 0), col, 0
		Instance.new("UICorner", pDot).CornerRadius = UDim.new(1, 0)
	end
end
local isFreeDrawing, lastNormPos = false, nil
local function drawAtMouse(screenPos)
	local relX = math.clamp((screenPos.X - canvasPad.AbsolutePosition.X) / canvasPad.AbsoluteSize.X, 0, 1)
	local relY = math.clamp((screenPos.Y - canvasPad.AbsolutePosition.Y) / canvasPad.AbsoluteSize.Y, 0, 1)
	local curNorm = Vector2.new(relX, relY)
	local col = Color3.fromHSV(brushHue, brushSat, brushVal)
	local normSize = brushThickness / 136
	if lastNormPos then
		local dist = (curNorm - lastNormPos).Magnitude
		local steps = math.max(1, math.floor(dist / (normSize * 0.25)))
		for s = 1, steps do
			local interp = lastNormPos:Lerp(curNorm, s / steps)
			stampStroke(interp.X, interp.Y, col, normSize)
		end
	else
		stampStroke(relX, relY, col, normSize)
	end
	lastNormPos = curNorm
end
canvasPad.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		isFreeDrawing = true
		lastNormPos = nil
		drawAtMouse(i.Position)
	end
end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then isFreeDrawing, lastNormPos = false, nil end end)
UIS.InputChanged:Connect(function(i) if isFreeDrawing and i.UserInputType == Enum.UserInputType.MouseMovement then drawAtMouse(i.Position) end end)
addSlider(canvasPanel, 152, "Brush Thickness", 2, 32, 8, function(v) brushThickness = v end)
addBtn(canvasPanel, 0.51, 0.47, 76, "Clear Canvas & Part", Color3.fromRGB(215, 65, 75), function()
	for _, ch in ipairs(canvasPad:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
	if selPart then
		if selPart:FindFirstChild("ADPartCanvas") then selPart.ADPartCanvas:Destroy() end
		if selPart:FindFirstChild("ADSphereCanvasWrap") then selPart.ADSphereCanvasWrap:Destroy() end
	end
end)
-- ==========================================
-- 3. LIVE 3D PART TEXT WRITER DROPDOWN
-- ==========================================
local textBtn = addBtn(propScroll, 0, 1, 300, "3D Part Text Writer  ▼", Color3.fromRGB(36, 42, 56), function() end)
local textPanel = Instance.new("Frame", propScroll)
textPanel.Size = UDim2.new(1, -4, 0, 96)
textPanel.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
textPanel.BorderSizePixel = 0
textPanel.Visible = false
Instance.new("UICorner", textPanel).CornerRadius = UDim.new(0, 8)
local textBox = Instance.new("TextBox", textPanel)
textBox.Size = UDim2.new(1, -16, 0, 36)
textBox.Position = UDim2.new(0, 8, 0, 8)
textBox.BackgroundColor3 = Color3.fromRGB(34, 40, 52)
textBox.PlaceholderText = "Select a part, then type text here..."
textBox.PlaceholderColor3 = Color3.fromRGB(145, 155, 175)
textBox.Text = ""
textBox.TextColor3 = Color3.new(1, 1, 1)
textBox.Font = Enum.Font.GothamBold
textBox.TextSize = 12
textBox.ClearTextOnFocus = false
Instance.new("UICorner", textBox).CornerRadius = UDim.new(0, 6)
local function applyLiveTextToPart(str)
	local target = selPart
	if not target or not target.Parent or target.Name == "Baseplate" then return end
	local isSphere = target:IsA("Part") and target.Shape == Enum.PartType.Ball
	local holder = target
	if isSphere then
		holder = target:FindFirstChild("ADSphereTextWrap")
		if not holder then
			holder = Instance.new("Part")
			holder.Name = "ADSphereTextWrap"
			holder.Size = target.Size * 0.94
			holder.CFrame = target.CFrame
			holder.Transparency = 1
			holder.CanCollide = false
			holder.Massless = true
			holder.Parent = target
			local w = Instance.new("WeldConstraint", holder)
			w.Part0, w.Part1 = target, holder
		end
	end
	local sg = holder:FindFirstChild("ADPartTextGui")
	if not sg then
		sg = Instance.new("SurfaceGui", holder)
		sg.Name = "ADPartTextGui"
		sg.Face = getBestSurfaceFace(target)
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(300, 300)
		local lbl = Instance.new("TextLabel", sg)
		lbl.Name = "LiveTextLabel"
		lbl.Size = UDim2.new(1, -16, 1, -16)
		lbl.Position = UDim2.new(0, 8, 0, 8)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.TextStrokeTransparency = 0.2
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.TextWrapped = true
	end
	local lbl = sg:FindFirstChild("LiveTextLabel")
	if lbl then
		lbl.Text = str
	end
end
textBox:GetPropertyChangedSignal("Text"):Connect(function()
	applyLiveTextToPart(textBox.Text)
end)
addBtn(textPanel, 0, 0.5, 52, "White Text", Color3.fromRGB(48, 54, 68), function()
	if selPart then
		local h = selPart:FindFirstChild("ADSphereTextWrap") or selPart
		local sg = h:FindFirstChild("ADPartTextGui")
		if sg and sg:FindFirstChild("LiveTextLabel") then sg.LiveTextLabel.TextColor3 = Color3.new(1, 1, 1) end
	end
end)
addBtn(textPanel, 0.5, 0.5, 52, "Clear Text", Color3.fromRGB(215, 65, 75), function()
	textBox.Text = ""
	if selPart then
		if selPart:FindFirstChild("ADPartTextGui") then selPart.ADPartTextGui:Destroy() end
		if selPart:FindFirstChild("ADSphereTextWrap") then selPart.ADSphereTextWrap:Destroy() end
	end
end)
-- ==========================================
-- 4. CLASSIC ROBLOX MATERIALS DROPDOWN
-- ==========================================
local classicBtn = addBtn(propScroll, 0, 1, 400, "Classic Roblox Materials  ▼", Color3.fromRGB(36, 42, 56), function() end)
local classicPanel = Instance.new("ScrollingFrame", propScroll)
classicPanel.Size = UDim2.new(1, -4, 0, 145)
classicPanel.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
classicPanel.BorderSizePixel = 0
classicPanel.Visible = false
classicPanel.ScrollBarThickness = 4
classicPanel.ScrollBarImageColor3 = Color3.fromRGB(65, 145, 255)
Instance.new("UICorner", classicPanel).CornerRadius = UDim.new(0, 8)
local cGrid = Instance.new("UIGridLayout", classicPanel)
cGrid.CellSize, cGrid.CellPadding = UDim2.new(0.47, 0, 0, 28), UDim2.new(0.03, 0, 0, 5)
local classicMaterials = {
	"StudBlock", Enum.Material.Plastic, Enum.Material.SmoothPlastic, Enum.Material.Neon,
	Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Slate, Enum.Material.Concrete,
	Enum.Material.Brick, Enum.Material.Cobblestone, Enum.Material.Granite, Enum.Material.Marble,
	Enum.Material.Metal, Enum.Material.CorrodedMetal, Enum.Material.DiamondPlate, Enum.Material.Foil,
	Enum.Material.Grass, Enum.Material.Ice, Enum.Material.Sand, Enum.Material.Fabric,
	Enum.Material.Pebble, Enum.Material.Glass, Enum.Material.ForceField
}
local function clearStudTextures(part)
	for _, c in ipairs(part:GetChildren()) do if c:IsA("Texture") and c.Name == "ClassicStudTex" then c:Destroy() end end
end
local function applyStudBlock(part)
	clearStudTextures(part)
	part.Material, part.TopSurface, part.BottomSurface = Enum.Material.Plastic, Enum.SurfaceType.Studs, Enum.SurfaceType.Inlet
	for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
		local tex = Instance.new("Texture", part)
		tex.Name, tex.Face = "ClassicStudTex", face
		tex.Texture = (face == Enum.NormalId.Bottom) and "rbxassetid://1042748802" or "rbxassetid://6927295847"
		tex.StudsPerTileU, tex.StudsPerTileV, tex.Transparency = 2, 2, 0.25
	end
end
for _, item in ipairs(classicMaterials) do
	local dName = (item == "StudBlock") and "Stud Block" or item.Name
	local b = Instance.new("TextButton", classicPanel)
	b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize = Color3.fromRGB(30, 35, 46), dName, Color3.new(1, 1, 1), Enum.Font.GothamBold, 11
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function()
		local target = selPart
		if target and target.Parent and target.Name ~= "Baseplate" then
			if item == "StudBlock" then
				applyStudBlock(target)
			else
				clearStudTextures(target)
				target.TopSurface, target.BottomSurface, target.Material = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth, item
			end
			updateF3X()
		end
	end)
end
classicPanel.CanvasSize = UDim2.new(0, 0, 0, math.ceil(#classicMaterials / 2) * 33 + 8)
-- ==========================================
-- 5. NEW / MODERN ROBLOX MATERIALS DROPDOWN
-- ==========================================
local modernBtn = addBtn(propScroll, 0, 1, 550, "New Roblox Materials  ▼", Color3.fromRGB(36, 42, 56), function() end)
local modernPanel = Instance.new("ScrollingFrame", propScroll)
modernPanel.Size = UDim2.new(1, -4, 0, 130)
modernPanel.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
modernPanel.BorderSizePixel = 0
modernPanel.Visible = false
modernPanel.ScrollBarThickness = 4
modernPanel.ScrollBarImageColor3 = Color3.fromRGB(65, 145, 255)
Instance.new("UICorner", modernPanel).CornerRadius = UDim.new(0, 8)
local mGrid = Instance.new("UIGridLayout", modernPanel)
mGrid.CellSize, mGrid.CellPadding = UDim2.new(0.47, 0, 0, 28), UDim2.new(0.03, 0, 0, 5)
local modernMaterials = {
	Enum.Material.Asphalt, Enum.Material.Basalt, Enum.Material.CrackedLava,
	Enum.Material.Glacier, Enum.Material.Ground, Enum.Material.LeafyGrass,
	Enum.Material.Limestone, Enum.Material.Mud, Enum.Material.Pavement,
	Enum.Material.Rock, Enum.Material.Salt, Enum.Material.Sandstone,
	Enum.Material.Snow
}
for _, matEnum in ipairs(modernMaterials) do
	local b = Instance.new("TextButton", modernPanel)
	b.BackgroundColor3, b.Text, b.TextColor3, b.Font, b.TextSize = Color3.fromRGB(30, 35, 46), matEnum.Name, Color3.new(1, 1, 1), Enum.Font.GothamBold, 11
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function()
		local target = selPart
		if target and target.Parent and target.Name ~= "Baseplate" then
			clearStudTextures(target)
			target.TopSurface, target.BottomSurface, target.Material = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth, matEnum
			updateF3X()
		end
	end)
end
modernPanel.CanvasSize = UDim2.new(0, 0, 0, math.ceil(#modernMaterials / 2) * 33 + 8)
-- ==========================================
-- ACCORDION LAYOUT CONTROLLER FOR ALL 5 DROPDOWNS
-- ==========================================
local function refreshPropLayout()
	local y = 2
	wheelBtn.Position = UDim2.new(0, 2, 0, y)
	wheelBtn.Text = "Advanced Color Wheel" .. (secState.wheel and "  ▲" or "  ▼")
	y += 36
	wheelPanel.Visible = secState.wheel
	if secState.wheel then wheelPanel.Position = UDim2.new(0, 2, 0, y) y += 218 end
	canvasBtn.Position = UDim2.new(0, 2, 0, y)
	canvasBtn.Text = "3D Part Canvas Painter" .. (secState.canvas and "  ▲" or "  ▼")
	y += 36
	canvasPanel.Visible = secState.canvas
	if secState.canvas then canvasPanel.Position = UDim2.new(0, 2, 0, y) y += 230 end
	textBtn.Position = UDim2.new(0, 2, 0, y)
	textBtn.Text = "3D Part Text Writer" .. (secState.text3d and "  ▲" or "  ▼")
	y += 36
	textPanel.Visible = secState.text3d
	if secState.text3d then textPanel.Position = UDim2.new(0, 2, 0, y) y += 102 end
	classicBtn.Position = UDim2.new(0, 2, 0, y)
	classicBtn.Text = "Classic Roblox Materials" .. (secState.classicMat and "  ▲" or "  ▼")
	y += 36
	classicPanel.Visible = secState.classicMat
	if secState.classicMat then classicPanel.Position = UDim2.new(0, 2, 0, y) y += 151 end
	modernBtn.Position = UDim2.new(0, 2, 0, y)
	modernBtn.Text = "New Roblox Materials" .. (secState.modernMat and "  ▲" or "  ▼")
	y += 36
	modernPanel.Visible = secState.modernMat
	if secState.modernMat then modernPanel.Position = UDim2.new(0, 2, 0, y) y += 136 end
	propScroll.CanvasSize = UDim2.new(0, 0, 0, y + 10)
end
wheelBtn.MouseButton1Click:Connect(function() secState.wheel = not secState.wheel refreshPropLayout() end)
canvasBtn.MouseButton1Click:Connect(function() secState.canvas = not secState.canvas refreshPropLayout() end)
textBtn.MouseButton1Click:Connect(function() secState.text3d = not secState.text3d refreshPropLayout() end)
classicBtn.MouseButton1Click:Connect(function() secState.classicMat = not secState.classicMat refreshPropLayout() end)
modernBtn.MouseButton1Click:Connect(function() secState.modernMat = not secState.modernMat refreshPropLayout() end)
refreshPropLayout()



-- ==========================================
-- PART 7: GUN MODIFIER & GUNCLIENT TAB (WITH ANIMATED PILL TOGGLE)
-- ==========================================
local pGunMod = addTab("Gun Modifier", 6)
local TweenService = game:GetService("TweenService")

local modScroll = Instance.new("ScrollingFrame", pGunMod)
modScroll.Size = UDim2.new(1, 0, 1, 0)
modScroll.BackgroundTransparency = 1
modScroll.BorderSizePixel = 0
modScroll.ScrollBarThickness = 4
modScroll.ScrollBarImageColor3 = Color3.fromRGB(65, 145, 255)

-- Global Mod Settings (Read live by Item Giver weapons & patched onto equipped tools)
local meleeMods = { damage = 25, cooldown = 0.5 }
local gunMods = { damage = 32, cooldown = 0.15, spread = 1, autoFire = false }

local meleeDropOpen = true
local gunDropOpen = false

-- Live Status Banner showing currently equipped weapon
local eqStatus = Instance.new("TextLabel", modScroll)
eqStatus.Size, eqStatus.Position, eqStatus.BackgroundTransparency = UDim2.new(1, -4, 0, 20), UDim2.new(0, 2, 0, 2), 1
eqStatus.Text = "Equipped Weapon: None (Equip a weapon first)"
eqStatus.TextColor3, eqStatus.Font, eqStatus.TextSize = Color3.fromRGB(165, 210, 255), Enum.Font.GothamBold, 11
eqStatus.TextXAlignment = Enum.TextXAlignment.Left

RunService.Heartbeat:Connect(function()
	local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
	if tool then
		eqStatus.Text = "Equipped Weapon: " .. tool.Name
	else
		eqStatus.Text = "Equipped Weapon: None (Equip a weapon first)"
	end
end)

-- Helper: Decimal & Exponential Slider (0.1s - 10.0s and 1 - 99,999,999)
local function addCustomSlider(parent, y, labelTxt, minV, maxV, defV, isDecimal, isExpDamage, onChange)
	local f = Instance.new("Frame", parent)
	f.Size, f.Position, f.BackgroundColor3 = UDim2.new(1, -8, 0, 46), UDim2.new(0, 4, 0, y), Color3.fromRGB(28, 33, 44)
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 7)

	local lbl = Instance.new("TextLabel", f)
	lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -12, 0, 20), UDim2.new(0, 8, 0, 3), 1
	lbl.Text = labelTxt .. ": " .. tostring(defV)
	lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment = Color3.new(1, 1, 1), Enum.Font.GothamBold, 11, Enum.TextXAlignment.Left

	local bar = Instance.new("Frame", f)
	bar.Size, bar.Position, bar.BackgroundColor3 = UDim2.new(1, -16, 0, 8), UDim2.new(0, 8, 0, 28), Color3.fromRGB(48, 54, 68)
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame", bar)
	fill.Size = UDim2.new(0.05, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(65, 145, 255)
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local drag = false
	local function set(x)
		local pct = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		local val
		if isExpDamage then
			val = math.floor(1 + (99999998 * (pct ^ 4)))
			lbl.Text = labelTxt .. ": " .. val
		elseif isDecimal then
			val = math.floor((minV + (maxV - minV) * pct) * 10 + 0.5) / 10
			lbl.Text = string.format("%s: %.1fs", labelTxt, val)
		else
			val = math.floor(minV + (maxV - minV) * pct)
			lbl.Text = labelTxt .. ": " .. val
		end
		onChange(val)
	end

	bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true set(i.Position.X) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
	UIS.InputChanged:Connect(function(i) if drag and i.UserInputType == Enum.UserInputType.MouseMovement then set(i.Position.X) end end)
end

-- ==========================================
-- DROPDOWN 1: MELEE MODIFIER (Damage 1 - 99,999,999 | Cooldown 0.1s - 10s)
-- ==========================================
local meleeDropBtn = addBtn(modScroll, 0, 1, 24, "Melee Modifier  ▲", Color3.fromRGB(36, 42, 56), function() end)
local meleePanel = Instance.new("Frame", modScroll)
meleePanel.Size = UDim2.new(1, -4, 0, 146)
meleePanel.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
meleePanel.BorderSizePixel = 0
Instance.new("UICorner", meleePanel).CornerRadius = UDim.new(0, 8)

local pendingMeleeDmg = 25
local pendingMeleeCD = 0.5

addCustomSlider(meleePanel, 6, "Melee Damage", 1, 99999999, 25, false, true, function(v)
	pendingMeleeDmg = v
end)

addCustomSlider(meleePanel, 58, "Cooldown Time", 0.1, 10.0, 0.5, true, false, function(v)
	pendingMeleeCD = v
end)

addBtn(meleePanel, 0, 1, 108, "Apply Melee Mods to Equipped Weapon", Color3.fromRGB(45, 175, 95), function()
	meleeMods.damage = pendingMeleeDmg
	meleeMods.cooldown = pendingMeleeCD

	local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
	if tool then
		tool:SetAttribute("ModDamage", pendingMeleeDmg)
		tool:SetAttribute("ModCooldown", pendingMeleeCD)
		for _, desc in ipairs(tool:GetDescendants()) do
			if (desc:IsA("NumberValue") or desc:IsA("IntValue")) and string.find(string.lower(desc.Name), "damage") then
				desc.Value = pendingMeleeDmg
			end
		end
		eqStatus.Text = "Applied " .. pendingMeleeDmg .. " DMG (" .. pendingMeleeCD .. "s CD) to " .. tool.Name .. "!"
	else
		eqStatus.Text = "Saved Melee Mods (" .. pendingMeleeDmg .. " DMG)!"
	end
end)

-- ==========================================
-- DROPDOWN 2: GUNCLIENT MODIFIER (Damage, Cooldown, Spread & Pill Switch)
-- ==========================================
local gunDropBtn = addBtn(modScroll, 0, 1, 212, "GunClient Modifier  ▼", Color3.fromRGB(36, 42, 56), function() end)
local gunPanel = Instance.new("Frame", modScroll)
gunPanel.Size = UDim2.new(1, -4, 0, 236)
gunPanel.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
gunPanel.BorderSizePixel = 0
gunPanel.Visible = false
Instance.new("UICorner", gunPanel).CornerRadius = UDim.new(0, 8)

local pendingGunDmg = 32
local pendingGunCD = 0.1
local pendingGunSpread = 0
local pendingAutoFire = false

addCustomSlider(gunPanel, 6, "Gun Damage", 1, 99999999, 32, false, true, function(v)
	pendingGunDmg = v
end)

addCustomSlider(gunPanel, 58, "Fire Cooldown", 0.1, 10.0, 0.1, true, false, function(v)
	pendingGunCD = v
end)

addCustomSlider(gunPanel, 110, "Bullet Spread (Degrees)", 0, 25, 0, false, false, function(v)
	pendingGunSpread = v
end)

-- Animated Pill Toggle Switch (Mint Green ON / Dark Slate OFF + Sliding Knob)
do
	local switchRow = Instance.new("TextButton", gunPanel)
	switchRow.Size, switchRow.Position = UDim2.new(1, -8, 0, 34), UDim2.new(0, 4, 0, 160)
	switchRow.BackgroundColor3 = Color3.fromRGB(28, 33, 44)
	switchRow.Text = ""
	switchRow.AutoButtonColor = false
	Instance.new("UICorner", switchRow).CornerRadius = UDim.new(0, 8)

	local swLbl = Instance.new("TextLabel", switchRow)
	swLbl.Size, swLbl.Position, swLbl.BackgroundTransparency = UDim2.new(1, -66, 1, 0), UDim2.new(0, 10, 0, 0), 1
	swLbl.Text = "Super Automatic Rapid Fire"
	swLbl.TextColor3, swLbl.Font, swLbl.TextSize = Color3.new(1, 1, 1), Enum.Font.GothamBold, 11
	swLbl.TextXAlignment = Enum.TextXAlignment.Left

	local pillTrack = Instance.new("Frame", switchRow)
	pillTrack.Size, pillTrack.Position = UDim2.new(0, 48, 0, 24), UDim2.new(1, -56, 0.5, -12)
	pillTrack.BackgroundColor3 = Color3.fromRGB(64, 76, 84)
	pillTrack.BorderSizePixel = 0
	Instance.new("UICorner", pillTrack).CornerRadius = UDim.new(1, 0)

	local trackStroke = Instance.new("UIStroke", pillTrack)
	trackStroke.Color = Color3.fromRGB(115, 125, 135)
	trackStroke.Thickness = 2

	local knob = Instance.new("Frame", pillTrack)
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 3, 0.5, -9)
	knob.BackgroundColor3 = Color3.fromRGB(205, 232, 248)
	knob.BorderSizePixel = 0
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local tInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	switchRow.MouseButton1Click:Connect(function()
		pendingAutoFire = not pendingAutoFire
		gunMods.autoFire = pendingAutoFire

		if pendingAutoFire then
			TweenService:Create(pillTrack, tInfo, {BackgroundColor3 = Color3.fromRGB(118, 224, 152)}):Play()
			TweenService:Create(knob, tInfo, {Position = UDim2.new(1, -21, 0.5, -9)}):Play()
		else
			TweenService:Create(pillTrack, tInfo, {BackgroundColor3 = Color3.fromRGB(64, 76, 84)}):Play()
			TweenService:Create(knob, tInfo, {Position = UDim2.new(0, 3, 0.5, -9)}):Play()
		end
	end)
end

addBtn(gunPanel, 0, 1, 198, "Apply Gun Mods to Equipped Weapon", Color3.fromRGB(65, 145, 255), function()
	gunMods.damage = pendingGunDmg
	gunMods.cooldown = pendingGunCD
	gunMods.spread = pendingGunSpread
	gunMods.autoFire = pendingAutoFire

	local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
	if tool then
		tool:SetAttribute("ModDamage", pendingGunDmg)
		tool:SetAttribute("ModCooldown", pendingGunCD)
		tool:SetAttribute("ModSpread", pendingGunSpread)
		tool:SetAttribute("ModAutoFire", pendingAutoFire)
		for _, desc in ipairs(tool:GetDescendants()) do
			if (desc:IsA("NumberValue") or desc:IsA("IntValue")) and string.find(string.lower(desc.Name), "damage") then
				desc.Value = pendingGunDmg
			end
		end
		eqStatus.Text = "Applied " .. pendingGunDmg .. " DMG (" .. pendingGunCD .. "s CD) to " .. tool.Name .. "!"
	else
		eqStatus.Text = "Saved Gun Mods (" .. pendingGunDmg .. " DMG)!"
	end
end)

-- Super Automatic Rapid Fire Loop when holding Left Mouse Button
local holdingFire = false
UIS.InputBegan:Connect(function(i, g)
	if not g and i.UserInputType == Enum.UserInputType.MouseButton1 then
		holdingFire = true
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		holdingFire = false
	end
end)

task.spawn(function()
	while task.wait(0.02) do
		if holdingFire and gunMods.autoFire and player.Character then
			local tool = player.Character:FindFirstChildOfClass("Tool")
			if tool and (tool.Name == "TacticalPistol" or tool.Name == "BrookhavenShotgun" or tool:GetAttribute("ModAutoFire")) then
				tool:Activate()
			end
		end
	end
end)

-- Dynamic Accordion Layout for Gun Modifier Tab


-- ==========================================
-- PART 8: REALISTIC ARMORY & ITEM GIVER TAB (8 WEAPONS + CLASSIC CROSSHAIR)
-- ==========================================
local pItems = addTab("Item Giver", 7)

local itemScroll = Instance.new("ScrollingFrame", pItems)
itemScroll.Size = UDim2.new(1, 0, 1, 0)
itemScroll.BackgroundTransparency = 1
itemScroll.BorderSizePixel = 0
itemScroll.ScrollBarThickness = 4
itemScroll.ScrollBarImageColor3 = Color3.fromRGB(65, 145, 255)

local itemGrid = Instance.new("UIGridLayout", itemScroll)
itemGrid.CellSize = UDim2.new(0.47, 0, 0, 74)
itemGrid.CellPadding = UDim2.new(0.03, 0, 0, 6)
itemGrid.SortOrder = Enum.SortOrder.LayoutOrder

-- Classic Roblox Gun Crosshair + Reloading Cursor Icons
local CROSSHAIR_READY = "rbxasset://textures/GunCursor.png"
local CROSSHAIR_WAIT = "rbxasset://textures/GunWaitCursor.png"
local origMouseIcon = mouse.Icon

local function attachClassicCrosshair(tool)
	tool.Equipped:Connect(function()
		origMouseIcon = mouse.Icon
		mouse.Icon = CROSSHAIR_READY
	end)
	tool.Unequipped:Connect(function()
		mouse.Icon = origMouseIcon
	end)
end

-- Helper: Weld 3D weapon sub-parts cleanly
local function addWPart(tool, handle, size, cf, col, mat, shape)
	local p = Instance.new("Part")
	p.Size = size
	p.Color = col
	p.Material = mat or Enum.Material.Metal
	if shape then p.Shape = shape end
	p.CanCollide = false
	p.Massless = true
	p.CFrame = handle.CFrame * cf
	p.Parent = tool
	local w = Instance.new("WeldConstraint", p)
	w.Part0, w.Part1 = handle, p
	return p
end

-- Helper: Realistic Ballistics, Muzzle Flash, Brass Shell, Smoke & Recoil
local function fireBallisticRound(muzzle, targetPos, baseSpread, baseDmg, recoilKick, tracerColor, isExplosive)
	local dmg = gunMods and gunMods.damage or baseDmg
	local spread = (gunMods and gunMods.spread > 0) and gunMods.spread or baseSpread

	-- Muzzle Flash Light
	local flash = Instance.new("PointLight", muzzle)
	flash.Color = Color3.fromRGB(255, 195, 65)
	flash.Brightness = 5
	flash.Range = 14
	Debris:AddItem(flash, 0.06)

	-- Muzzle Smoke Puff
	local smoke = Instance.new("Part", workspace)
	smoke.Anchored, smoke.CanCollide, smoke.Material = true, false, Enum.Material.SmoothPlastic
	smoke.Color = Color3.fromRGB(210, 210, 215)
	smoke.Transparency = 0.55
	smoke.Shape = Enum.PartType.Ball
	smoke.Size = Vector3.new(0.9, 0.9, 0.9)
	smoke.CFrame = muzzle.CFrame * CFrame.new(0, 0, -0.4)
	Debris:AddItem(smoke, 0.25)

	-- Eject Spinning Brass Casing
	if not isExplosive then
		local shell = Instance.new("Part", workspace)
		shell.Size = Vector3.new(0.1, 0.1, 0.28)
		shell.Color = Color3.fromRGB(235, 185, 55)
		shell.Material = Enum.Material.Metal
		shell.CFrame = muzzle.CFrame * CFrame.new(0.3, 0.2, 0.8)
		shell.AssemblyLinearVelocity = (muzzle.CFrame.RightVector * 11) + Vector3.new(0, 7, 0)
		Debris:AddItem(shell, 1.4)
	end

	-- Camera Recoil Kick
	camera.CFrame *= CFrame.Angles(math.rad(recoilKick), math.rad(math.random(-8, 8) / 10), 0)

	local origin = muzzle.Position
	local dir = (targetPos - origin).Unit
	if spread > 0 then
		local rx = math.rad(math.random(-spread * 10, spread * 10) / 10)
		local ry = math.rad(math.random(-spread * 10, spread * 10) / 10)
		dir = (CFrame.lookAt(Vector3.zero, dir) * CFrame.Angles(rx, ry, 0)).LookVector
	end

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {player.Character}
	params.FilterType = Enum.RaycastFilterType.Exclude

	local res = workspace:Raycast(origin, dir * 500, params)
	local hitPos = res and res.Position or (origin + dir * 500)

	-- High-Velocity Tracer Beam
	local dist = (hitPos - origin).Magnitude
	local beam = Instance.new("Part", workspace)
	beam.Anchored, beam.CanCollide, beam.Material = true, false, Enum.Material.Neon
	beam.Color = tracerColor or Color3.fromRGB(255, 225, 100)
	beam.Transparency = 0.2
	beam.Size = isExplosive and Vector3.new(0.35, 0.35, dist) or Vector3.new(0.08, 0.08, dist)
	beam.CFrame = CFrame.lookAt(origin, hitPos) * CFrame.new(0, 0, -dist / 2)
	Debris:AddItem(beam, isExplosive and 0.14 or 0.05)

	if isExplosive then
		local exp = Instance.new("Explosion", workspace)
		exp.Position = hitPos
		exp.BlastRadius = 18
		exp.BlastPressure = 500000
		exp.Hit:Connect(function(part)
			local hum = part.Parent and part.Parent:FindFirstChildOfClass("Humanoid")
			if hum and part.Parent ~= player.Character then
				hum:TakeDamage(dmg)
			end
		end)
	else
		local spark = Instance.new("Part", workspace)
		spark.Anchored, spark.CanCollide, spark.Material = true, false, Enum.Material.Neon
		spark.Color = Color3.fromRGB(255, 145, 35)
		spark.Size = Vector3.new(0.35, 0.35, 0.35)
		spark.CFrame = CFrame.new(hitPos)
		Debris:AddItem(spark, 0.12)

		if res and res.Instance then
			local hum = res.Instance.Parent and res.Instance.Parent:FindFirstChildOfClass("Humanoid")
			if hum then hum:TakeDamage(dmg) end
		end
	end
end

-- Helper: Create Visual Armory Card with Weapon Image
local cardOrder = 0
local function addWeaponCard(titleTxt, imageId, accentCol, onGive)
	cardOrder += 1
	local card = Instance.new("TextButton", itemScroll)
	card.LayoutOrder = cardOrder
	card.BackgroundColor3 = Color3.fromRGB(24, 28, 37)
	card.Text = ""
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", card)
	st.Color = accentCol
	st.Thickness = 1

	local icon = Instance.new("ImageLabel", card)
	icon.Size = UDim2.new(0, 38, 0, 38)
	icon.Position = UDim2.new(0.5, -19, 0, 6)
	icon.BackgroundTransparency = 1
	icon.Image = imageId
	icon.ScaleType = Enum.ScaleType.Fit

	local lbl = Instance.new("TextLabel", card)
	lbl.Size = UDim2.new(1, -8, 0, 22)
	lbl.Position = UDim2.new(0, 4, 1, -24)
	lbl.BackgroundTransparency = 1
	lbl.Text = titleTxt
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11

	card.MouseButton1Click:Connect(onGive)
end

-- 1. CLASSIC LINKED SWORD (Uses Melee Modifier Damage & Cooldown)
addWeaponCard("Linked Sword", "rbxasset://textures/Sword128.png", Color3.fromRGB(65, 145, 255), function()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp or bp:FindFirstChild("LinkedSword") then return end
	local tool = Instance.new("Tool")
	tool.Name = "LinkedSword"
	tool.GripForward, tool.GripPos, tool.GripRight, tool.GripUp = Vector3.new(-1,0,0), Vector3.new(0,0,-1.5), Vector3.new(0,1,0), Vector3.new(0,0,1)
	local h = Instance.new("Part", tool) h.Name, h.Size = "Handle", Vector3.new(1, 0.8, 4)
	local m = Instance.new("SpecialMesh", h) m.MeshType, m.MeshId, m.TextureId = Enum.MeshType.FileMesh, "rbxasset://fonts/sword.mesh", "rbxasset://textures/SwordTexture.png"
	local sSlash = Instance.new("Sound", h) sSlash.SoundId = "rbxasset://sounds//swordslash.wav"
	local cd = false
	tool.Activated:Connect(function()
		if cd then return end
		cd = true
		local a = Instance.new("StringValue", tool) a.Name, a.Value = "toolanim", "Slash"
		sSlash:Play()
		task.wait(meleeMods and meleeMods.cooldown or 0.4)
		cd = false
	end)
	h.Touched:Connect(function(hit)
		if tool.Parent ~= player.Character then return end
		local hum = hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
		if hum and hit.Parent ~= player.Character then hum:TakeDamage(meleeMods and meleeMods.damage or 25) end
	end)
	tool.Parent = bp
end)

-- 2. TACTICAL PISTOL (GUN)
addWeaponCard("Tactical Gun", "rbxassetid://6862780932", Color3.fromRGB(110, 125, 150), function()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp or bp:FindFirstChild("TacticalGun") then return end
	local tool = Instance.new("Tool") tool.Name, tool.GripPos = "TacticalGun", Vector3.new(0, -0.35, 0.35)
	tool:SetAttribute("ModAutoFire", true)
	attachClassicCrosshair(tool)

	local h = Instance.new("Part", tool) h.Name, h.Size, h.Color, h.Material = "Handle", Vector3.new(0.32, 0.85, 0.45), Color3.fromRGB(30, 32, 36), Enum.Material.SmoothPlastic
	local slide = addWPart(tool, h, Vector3.new(0.36, 0.34, 1.55), CFrame.new(0, 0.45, -0.45), Color3.fromRGB(58, 63, 72))
	local muzzle = addWPart(tool, h, Vector3.new(0.2, 0.2, 0.3), CFrame.new(0, 0.45, -1.3), Color3.fromRGB(18, 18, 20))
	addWPart(tool, h, Vector3.new(0.08, 0.1, 0.12), CFrame.new(0, 0.65, -1.1), Color3.fromRGB(0, 255, 130), Enum.Material.Neon)

	local snd = Instance.new("Sound", muzzle) snd.SoundId, snd.Volume = "rbxassetid://131072261", 1.2
	local cd = false
	tool.Activated:Connect(function()
		if cd then return end
		cd = true mouse.Icon = CROSSHAIR_WAIT snd:Play()
		slide.CFrame = h.CFrame * CFrame.new(0, 0.45, -0.2)
		fireBallisticRound(muzzle, mouse.Hit.Position, 0.8, 32, 1.6)
		task.wait(0.06) slide.CFrame = h.CFrame * CFrame.new(0, 0.45, -0.45)
		task.wait(math.max(0.03, (gunMods and gunMods.cooldown or 0.15) - 0.06))
		if tool.Parent == player.Character then mouse.Icon = CROSSHAIR_READY end
		cd = false
	end)
	tool.Parent = bp
end)

-- 3. CLASSIC PUMP SHOTGUN (7-Pellet Spread + Pump Animation)
addWeaponCard("Classic Shotgun", "rbxassetid://6862780405", Color3.fromRGB(215, 85, 75), function()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp or bp:FindFirstChild("ClassicShotgun") then return end
	local tool = Instance.new("Tool") tool.Name, tool.GripPos = "ClassicShotgun", Vector3.new(0, -0.25, 0.6)
	tool:SetAttribute("ModAutoFire", true)
	attachClassicCrosshair(tool)

	local h = Instance.new("Part", tool) h.Name, h.Size, h.Color = "Handle", Vector3.new(0.38, 0.55, 1.4), Color3.fromRGB(35, 38, 42)
	addWPart(tool, h, Vector3.new(0.34, 0.65, 1.3), CFrame.new(0, -0.15, 1.25)*CFrame.Angles(math.rad(-12),0,0), Color3.fromRGB(115, 68, 38), Enum.Material.Wood)
	local pump = addWPart(tool, h, Vector3.new(0.42, 0.36, 1.1), CFrame.new(0, -0.08, -1.35), Color3.fromRGB(115, 68, 38), Enum.Material.Wood)
	addWPart(tool, h, Vector3.new(0.22, 0.22, 2.6), CFrame.new(0, 0.16, -1.9), Color3.fromRGB(25, 27, 30))
	addWPart(tool, h, Vector3.new(0.2, 0.2, 2.2), CFrame.new(0, -0.05, -1.7), Color3.fromRGB(45, 48, 52))
	local muzzle = addWPart(tool, h, Vector3.new(0.24, 0.24, 0.2), CFrame.new(0, 0.16, -3.25), Color3.fromRGB(15, 15, 18))
	local blastSnd = Instance.new("Sound", muzzle) blastSnd.SoundId, blastSnd.Volume = "rbxassetid://138083993", 1.5
	local pumpSnd = Instance.new("Sound", pump) pumpSnd.SoundId = "rbxassetid://138084889"
	local cd = false
	tool.Activated:Connect(function()
		if cd then return end
		cd = true mouse.Icon = CROSSHAIR_WAIT blastSnd:Play()
		for _ = 1, 7 do fireBallisticRound(muzzle, mouse.Hit.Position, 5.5, 20, 0.7) end
		task.wait(0.22) pumpSnd:Play() pump.CFrame = h.CFrame * CFrame.new(0, -0.08, -0.85)
		task.wait(0.18) pump.CFrame = h.CFrame * CFrame.new(0, -0.08, -1.35)
		task.wait(math.max(0.05, (gunMods and gunMods.cooldown or 0.7) - 0.4))
		if tool.Parent == player.Character then mouse.Icon = CROSSHAIR_READY end
		cd = false
	end)
	tool.Parent = bp
end)
-- 4. AK-47 ASSAULT RIFLE (Curved Mag, Wood Furniture & Full-Auto Capable)
addWeaponCard("AK-47 Rifle", "rbxassetid://6862780015", Color3.fromRGB(235, 145, 45), function()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp or bp:FindFirstChild("AK47") then return end
	local tool = Instance.new("Tool") tool.Name, tool.GripPos = "AK47", Vector3.new(0, -0.25, 0.5)
	tool:SetAttribute("ModAutoFire", true)
	attachClassicCrosshair(tool)
	local h = Instance.new("Part", tool) h.Name, h.Size, h.Color = "Handle", Vector3.new(0.36, 0.55, 1.6), Color3.fromRGB(36, 38, 42)
	addWPart(tool, h, Vector3.new(0.32, 0.62, 1.35), CFrame.new(0, -0.15, 1.35)*CFrame.Angles(math.rad(-10),0,0), Color3.fromRGB(135, 72, 32), Enum.Material.Wood) -- Wood Stock
	addWPart(tool, h, Vector3.new(0.38, 0.38, 1.15), CFrame.new(0, 0.05, -1.3), Color3.fromRGB(135, 72, 32), Enum.Material.Wood) -- Handguard
	addWPart(tool, h, Vector3.new(0.28, 1.15, 0.42), CFrame.new(0, -0.65, -0.35)*CFrame.Angles(math.rad(18),0,0), Color3.fromRGB(42, 44, 48)) -- Curved Banana Mag
	addWPart(tool, h, Vector3.new(0.18, 0.18, 2.2), CFrame.new(0, 0.14, -2.2), Color3.fromRGB(25, 27, 30)) -- Barrel
	local muzzle = addWPart(tool, h, Vector3.new(0.22, 0.22, 0.25), CFrame.new(0, 0.14, -3.35), Color3.fromRGB(18, 18, 20))
	local snd = Instance.new("Sound", muzzle) snd.SoundId, snd.Volume = "rbxassetid://131072261", 1.3
	local cd = false
	tool.Activated:Connect(function()
		if cd then return end
		cd = true snd:Play()
		fireBallisticRound(muzzle, mouse.Hit.Position, 1.5, 28, 1.1)
		task.wait(math.max(0.04, gunMods and gunMods.cooldown or 0.1))
		cd = false
	end)
	tool.Parent = bp
end)
-- 5. BARRETT M108 HEAVY ANTI-MATERIEL SNIPER RIFLE
addWeaponCard("Barrett M108", "rbxassetid://6862780694", Color3.fromRGB(50, 185, 130), function()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp or bp:FindFirstChild("BarrettM108") then return end
	local tool = Instance.new("Tool") tool.Name, tool.GripPos = "BarrettM108", Vector3.new(0, -0.25, 0.7)
	tool:SetAttribute("ModAutoFire", true)
	attachClassicCrosshair(tool)
	local h = Instance.new("Part", tool) h.Name, h.Size, h.Color = "Handle", Vector3.new(0.42, 0.65, 2.1), Color3.fromRGB(48, 52, 46)
	addWPart(tool, h, Vector3.new(0.38, 0.72, 1.4), CFrame.new(0, -0.1, 1.65), Color3.fromRGB(42, 46, 40)) -- Heavy Stock
	addWPart(tool, h, Vector3.new(0.26, 0.26, 3.2), CFrame.new(0, 0.15, -2.5), Color3.fromRGB(30, 32, 34)) -- Fluted Heavy Barrel
	addWPart(tool, h, Vector3.new(0.34, 0.34, 1.5), CFrame.new(0, 0.56, -0.2), Color3.fromRGB(22, 24, 28)) -- Sniper Scope
	addWPart(tool, h, Vector3.new(0.36, 0.9, 0.65), CFrame.new(0, -0.65, -0.4), Color3.fromRGB(38, 40, 44)) -- .50 Cal Box Mag
	local muzzle = addWPart(tool, h, Vector3.new(0.46, 0.32, 0.45), CFrame.new(0, 0.15, -4.2), Color3.fromRGB(20, 20, 22)) -- Muzzle Brake
	local snd = Instance.new("Sound", muzzle) snd.SoundId, snd.Volume = "rbxassetid://138083993", 1.8
	local cd = false
	tool.Activated:Connect(function()
		if cd then return end
		cd = true mouse.Icon = CROSSHAIR_WAIT snd:Play()
		fireBallisticRound(muzzle, mouse.Hit.Position, 0, 100, 3.5, Color3.fromRGB(100, 225, 255))
		task.wait(math.max(0.08, gunMods and gunMods.cooldown or 1.1))
		if tool.Parent == player.Character then mouse.Icon = CROSSHAIR_READY end
		cd = false
	end)
	tool.Parent = bp
end)
-- 6. CLASSIC .44 MAGNUM REVOLVER
addWeaponCard("Revolver", "rbxassetid://6862780932", Color3.fromRGB(195, 165, 75), function()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp or bp:FindFirstChild("MagnumRevolver") then return end
	local tool = Instance.new("Tool") tool.Name, tool.GripPos = "MagnumRevolver", Vector3.new(0, -0.35, 0.35)
	tool:SetAttribute("ModAutoFire", true)
	attachClassicCrosshair(tool)
	local h = Instance.new("Part", tool) h.Name, h.Size, h.Color, h.Material = "Handle", Vector3.new(0.3, 0.85, 0.45), Color3.fromRGB(115, 65, 32), Enum.Material.Wood
	addWPart(tool, h, Vector3.new(0.36, 0.42, 0.85), CFrame.new(0, 0.42, -0.25), Color3.fromRGB(185, 192, 205)) -- Chrome Frame
	addWPart(tool, h, Vector3.new(0.44, 0.44, 0.55), CFrame.new(0, 0.42, -0.25)*CFrame.Angles(0,math.rad(90),0), Color3.fromRGB(150, 158, 170), Enum.Material.Metal, Enum.PartType.Cylinder) -- Cylinder
	local muzzle = addWPart(tool, h, Vector3.new(0.22, 0.26, 1.35), CFrame.new(0, 0.48, -1.25), Color3.fromRGB(190, 198, 210)) -- Long Chrome Barrel
	local snd = Instance.new("Sound", muzzle) snd.SoundId, snd.Volume = "rbxassetid://131072261", 1.5
	local cd = false
	tool.Activated:Connect(function()
		if cd then return end
		cd = true mouse.Icon = CROSSHAIR_WAIT snd:Play()
		fireBallisticRound(muzzle, mouse.Hit.Position, 0.3, 55, 2.6, Color3.fromRGB(255, 210, 75))
		task.wait(math.max(0.06, gunMods and gunMods.cooldown or 0.45))
		if tool.Parent == player.Character then mouse.Icon = CROSSHAIR_READY end
		cd = false
	end)
	tool.Parent = bp
end)
-- 7. FLINTLOCK MUSKET (Long Wood Body, Brass Bands & Heavy Smoke Blast)
addWeaponCard("Flintlock Musket", "rbxassetid://6862780405", Color3.fromRGB(165, 110, 65), function()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp or bp:FindFirstChild("FlintlockMusket") then return end
	local tool = Instance.new("Tool") tool.Name, tool.GripPos = "FlintlockMusket", Vector3.new(0, -0.25, 0.7)
	tool:SetAttribute("ModAutoFire", true)
	attachClassicCrosshair(tool)
	local h = Instance.new("Part", tool) h.Name, h.Size, h.Color, h.Material = "Handle", Vector3.new(0.32, 0.45, 3.8), Color3.fromRGB(125, 72, 34), Enum.Material.Wood
	addWPart(tool, h, Vector3.new(0.34, 0.7, 1.2), CFrame.new(0, -0.15, 2.2)*CFrame.Angles(math.rad(-14),0,0), Color3.fromRGB(125, 72, 34), Enum.Material.Wood) -- Curved Buttstock
	addWPart(tool, h, Vector3.new(0.2, 0.2, 3.6), CFrame.new(0, 0.24, -1.1), Color3.fromRGB(50, 52, 56)) -- Long Steel Barrel
	addWPart(tool, h, Vector3.new(0.35, 0.32, 0.15), CFrame.new(0, 0.12, -1.6), Color3.fromRGB(220, 175, 55)) -- Brass Barrel Band
	local muzzle = addWPart(tool, h, Vector3.new(0.24, 0.24, 0.2), CFrame.new(0, 0.24, -2.95), Color3.fromRGB(35, 35, 38))
	local snd = Instance.new("Sound", muzzle) snd.SoundId, snd.Volume = "rbxassetid://138083993", 1.7
	local cd = false
	tool.Activated:Connect(function()
		if cd then return end
		cd = true mouse.Icon = CROSSHAIR_WAIT snd:Play()
		fireBallisticRound(muzzle, mouse.Hit.Position, 1.2, 85, 3.0, Color3.fromRGB(255, 185, 90))
		task.wait(math.max(0.08, gunMods and gunMods.cooldown or 1.4))
		if tool.Parent == player.Character then mouse.Icon = CROSSHAIR_READY end
		cd = false
	end)
	tool.Parent = bp
end)
-- 8. ROCKET LAUNCHER (RPG-7 WITH LIVE EXPLOSIONS)
addWeaponCard("RPG Launcher", "rbxassetid://6862780694", Color3.fromRGB(235, 65, 65), function()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp or bp:FindFirstChild("RPGLauncher") then return end
	local tool = Instance.new("Tool") tool.Name, tool.GripPos = "RPGLauncher", Vector3.new(0, -0.35, 0.4)
	tool:SetAttribute("ModAutoFire", true)
	attachClassicCrosshair(tool)
	local h = Instance.new("Part", tool) h.Name, h.Size, h.Color = "Handle", Vector3.new(0.35, 0.75, 0.45), Color3.fromRGB(45, 48, 42)
	addWPart(tool, h, Vector3.new(0.55, 0.55, 4.4), CFrame.new(0, 0.52, -0.3)*CFrame.Angles(0,math.rad(90),0), Color3.fromRGB(68, 82, 58), Enum.Material.Metal, Enum.PartType.Cylinder) -- Launch Tube
	addWPart(tool, h, Vector3.new(0.6, 0.6, 1.3), CFrame.new(0, 0.52, -0.1), Color3.fromRGB(130, 76, 36), Enum.Material.Wood) -- Wood Heat Shield
	local muzzle = addWPart(tool, h, Vector3.new(0.62, 0.62, 0.8), CFrame.new(0, 0.52, -2.75), Color3.fromRGB(48, 62, 42)) -- Warhead Cone
	local snd = Instance.new("Sound", muzzle) snd.SoundId, snd.Volume = "rbxassetid://138083993", 1.8
	local cd = false
	tool.Activated:Connect(function()
		if cd then return end
		cd = true mouse.Icon = CROSSHAIR_WAIT snd:Play()
		muzzle.Transparency = 1
		fireBallisticRound(muzzle, mouse.Hit.Position, 0.5, 120, 4.0, Color3.fromRGB(255, 110, 40), true)
		task.wait(math.max(0.15, gunMods and gunMods.cooldown or 1.6))
		muzzle.Transparency = 0
		if tool.Parent == player.Character then mouse.Icon = CROSSHAIR_READY end
		cd = false
	end)
	tool.Parent = bp
end)
itemScroll.CanvasSize = UDim2.new(0, 0, 0, math.ceil(cardOrder / 2) * 80 + 10)

-- ==========================================
-- PART 9: TELEPORT TAB (SAVE PLACE & TP TO SAVED PLACE)
-- ==========================================
local pTP = addTab("Teleport", 8)
local savedSpotCF = nil

-- Status Display Card showing saved coordinates
local tpCard = Instance.new("Frame", pTP)
tpCard.Size, tpCard.Position = UDim2.new(1, -4, 0, 48), UDim2.new(0, 2, 0, 4)
tpCard.BackgroundColor3 = Color3.fromRGB(24, 28, 37)
Instance.new("UICorner", tpCard).CornerRadius = UDim.new(0, 8)

local tpStatus = Instance.new("TextLabel", tpCard)
tpStatus.Size, tpStatus.Position, tpStatus.BackgroundTransparency = UDim2.new(1, -16, 1, 0), UDim2.new(0, 10, 0, 0), 1
tpStatus.Text = "Saved Place: None\nGo to a spot and click Save Place!"
tpStatus.TextColor3, tpStatus.Font, tpStatus.TextSize = Color3.fromRGB(185, 205, 235), Enum.Font.GothamBold, 11
tpStatus.TextXAlignment = Enum.TextXAlignment.Left

-- 1. Save Current Place Button (Persists even if you die & respawn!)
addBtn(pTP, 0, 1, 60, "Save Place", Color3.fromRGB(45, 175, 95), function()
	local char = player.Character
	local r = char and char:FindFirstChild("HumanoidRootPart")
	if r then
		savedSpotCF = r.CFrame
		local pos = savedSpotCF.Position
		tpStatus.Text = string.format("Saved Place: X: %d, Y: %d, Z: %d\nReady to teleport anytime!", math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z))
		tpStatus.TextColor3 = Color3.fromRGB(115, 235, 155)
	end
end)

-- 2. Teleport to Saved Place Button (Works after dying/respawning too!)
addBtn(pTP, 0, 1, 102, "TP to Saved Place", Color3.fromRGB(65, 145, 255), function()
	if not savedSpotCF then
		tpStatus.Text = "No place saved yet! Click Save Place first."
		tpStatus.TextColor3 = Color3.fromRGB(255, 115, 115)
		return
	end
	local char = player.Character
	local r = char and char:FindFirstChild("HumanoidRootPart")
	if r then
		r.AssemblyLinearVelocity = Vector3.zero
		r.CFrame = savedSpotCF + Vector3.new(0, 2.5, 0)
	end
end)

-- 3. Auto-TP on Respawn Checkbox (Optional toggle if you want automatic respawn TP)
local autoRespawnTP = false
addCheck(pTP, 144, "Auto-TP to Saved Place on Respawn", function(isChecked)
	autoRespawnTP = isChecked
end)

player.CharacterAdded:Connect(function(newChar)
	if autoRespawnTP and savedSpotCF then
		local r = newChar:WaitForChild("HumanoidRootPart", 5)
		if r then
			task.wait(0.15)
			r.CFrame = savedSpotCF + Vector3.new(0, 2.5, 0)
		end
	end
end)

-- ==========================================
-- PART 9: TELEPORT TAB (SAVE PLACE & TP TO SAVED PLACE)
-- ==========================================
local pTP = addTab("Teleport", 8)
local savedSpotCF = nil

-- Status Display Card showing saved coordinates
local tpCard = Instance.new("Frame", pTP)
tpCard.Size, tpCard.Position = UDim2.new(1, -4, 0, 48), UDim2.new(0, 2, 0, 4)
tpCard.BackgroundColor3 = Color3.fromRGB(24, 28, 37)
Instance.new("UICorner", tpCard).CornerRadius = UDim.new(0, 8)

local tpStatus = Instance.new("TextLabel", tpCard)
tpStatus.Size, tpStatus.Position, tpStatus.BackgroundTransparency = UDim2.new(1, -16, 1, 0), UDim2.new(0, 10, 0, 0), 1
tpStatus.Text = "Saved Place: None\nGo to a spot and click Save Place!"
tpStatus.TextColor3, tpStatus.Font, tpStatus.TextSize = Color3.fromRGB(185, 205, 235), Enum.Font.GothamBold, 11
tpStatus.TextXAlignment = Enum.TextXAlignment.Left

-- 1. Save Current Place Button (Persists even if you die & respawn!)
addBtn(pTP, 0, 1, 60, "Save Place", Color3.fromRGB(45, 175, 95), function()
	local char = player.Character
	local r = char and char:FindFirstChild("HumanoidRootPart")
	if r then
		savedSpotCF = r.CFrame
		local pos = savedSpotCF.Position
		tpStatus.Text = string.format("Saved Place: X: %d, Y: %d, Z: %d\nReady to teleport anytime!", math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z))
		tpStatus.TextColor3 = Color3.fromRGB(115, 235, 155)
	end
end)

-- 2. Teleport to Saved Place Button (Works after dying/respawning too!)
addBtn(pTP, 0, 1, 102, "TP to Saved Place", Color3.fromRGB(65, 145, 255), function()
	if not savedSpotCF then
		tpStatus.Text = "No place saved yet! Click Save Place first."
		tpStatus.TextColor3 = Color3.fromRGB(255, 115, 115)
		return
	end
	local char = player.Character
	local r = char and char:FindFirstChild("HumanoidRootPart")
	if r then
		r.AssemblyLinearVelocity = Vector3.zero
		r.CFrame = savedSpotCF + Vector3.new(0, 2.5, 0)
	end
end)

-- 3. Auto-TP on Respawn Checkbox (Optional toggle if you want automatic respawn TP)
local autoRespawnTP = false
addCheck(pTP, 144, "Auto-TP to Saved Place on Respawn", function(isChecked)
	autoRespawnTP = isChecked
end)

player.CharacterAdded:Connect(function(newChar)
	if autoRespawnTP and savedSpotCF then
		local r = newChar:WaitForChild("HumanoidRootPart", 5)
		if r then
			task.wait(0.15)
			r.CFrame = savedSpotCF + Vector3.new(0, 2.5, 0)
		end
	end
end)

-- ==========================================
-- PART 11: ESP, TRAP RADAR & FREECAM DRONE TAB
-- ==========================================
local pESP = addTab("ESP & Freecam", 10)
side.CanvasSize = UDim2.new(0, 0, 0, 820)

local plrESPOn = false
local trapESPOn = false
local freecamOn = false
local espObjects = {}

local function clearESP(tagFilter)
	for i = #espObjects, 1, -1 do
		local item = espObjects[i]
		if not tagFilter or item.Kind == tagFilter then
			if item.Obj and item.Obj.Parent then item.Obj:Destroy() end
			table.remove(espObjects, i)
		end
	end
end

-- 1. Player ESP (Glowing Outline + Floating Name & Studs Distance Tag)
addCheck(pESP, 4, "Player ESP (See Through Walls)", function(isChecked)
	plrESPOn = isChecked
	clearESP("Player")
	if not plrESPOn then return end

	local function addPlrESP(plr)
		if plr == player then return end
		local function setupChar(char)
			if not plrESPOn then return end
			local head = char:WaitForChild("Head", 5)
			if not head then return end

			local hl = Instance.new("Highlight", char)
			hl.Name = "ADPlayerESP"
			hl.FillColor = Color3.fromRGB(65, 165, 255)
			hl.OutlineColor = Color3.new(1, 1, 1)
			hl.FillTransparency = 0.55
			table.insert(espObjects, {Kind = "Player", Obj = hl})

			local bb = Instance.new("BillboardGui", head)
			bb.Name = "ADNameTag"
			bb.Size = UDim2.new(0, 140, 0, 34)
			bb.StudsOffset = Vector3.new(0, 2.5, 0)
			bb.AlwaysOnTop = true
			table.insert(espObjects, {Kind = "Player", Obj = bb})

			local txt = Instance.new("TextLabel", bb)
			txt.Size = UDim2.new(1, 0, 1, 0)
			txt.BackgroundTransparency = 1
			txt.Text = plr.Name
			txt.TextColor3 = Color3.fromRGB(130, 215, 255)
			txt.TextStrokeTransparency = 0.2
			txt.Font = Enum.Font.GothamBlack
			txt.TextSize = 12
		end
		if plr.Character then task.spawn(setupChar, plr.Character) end
		plr.CharacterAdded:Connect(setupChar)
	end

	for _, p in ipairs(Players:GetPlayers()) do addPlrESP(p) end
end)

-- 2. Trap & Obby Laser ESP (Highlights KillBricks, Spinners & FadeParts)
addCheck(pESP, 44, "Trap & Laser ESP (Spot Secret Traps)", function(isChecked)
	trapESPOn = isChecked
	clearESP("Trap")
	if not trapESPOn then return end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and (obj:HasTag("KillBrick") or obj:HasTag("Spinner") or obj:HasTag("FadePart") or obj.Name == "KillBrick") then
			local hl = Instance.new("Highlight", obj)
			hl.Name = "ADTrapESP"
			hl.FillColor = obj:HasTag("FadePart") and Color3.fromRGB(65, 185, 255) or Color3.fromRGB(255, 45, 55)
			hl.OutlineColor = Color3.fromRGB(255, 225, 65)
			hl.FillTransparency = 0.35
			table.insert(espObjects, {Kind = "Trap", Obj = hl})
		end
	end
end)

-- 3. Freecam Drone Mode (Detach Camera & Fly Anywhere with WASD + Space/Ctrl)
local camPos = Vector3.zero
local camYaw, camPitch = 0, 0

addCheck(pESP, 84, "Freecam Drone Mode (WASD + Q/E)", function(isChecked)
	freecamOn = isChecked
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if freecamOn then
		camPos = camera.CFrame.Position
		local rx, ry, _ = camera.CFrame:ToEulerAnglesYXZ()
		camPitch, camYaw = rx, ry
		camera.CameraType = Enum.CameraType.Scriptable
		if r then r.Anchored = true end
	else
		camera.CameraType = Enum.CameraType.Custom
		if r then r.Anchored = false end
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if not freecamOn then return end
	if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local delta = UIS:GetMouseDelta()
		camYaw -= delta.X * 0.004
		camPitch = math.clamp(camPitch - delta.Y * 0.004, -1.5, 1.5)
	end
	local rot = CFrame.fromEulerAnglesYXZ(camPitch, camYaw, 0)
	local move = Vector3.zero
	if UIS:IsKeyDown(Enum.KeyCode.W) then move += rot.LookVector end
	if UIS:IsKeyDown(Enum.KeyCode.S) then move -= rot.LookVector end
	if UIS:IsKeyDown(Enum.KeyCode.A) then move -= rot.RightVector end
	if UIS:IsKeyDown(Enum.KeyCode.D) then move += rot.RightVector end
	if UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
	if UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end

	local spd = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 140 or 55
	camPos += (move.Magnitude > 0 and move.Unit or Vector3.zero) * spd * dt
	camera.CFrame = CFrame.new(camPos) * rot
end)


-- ==========================================
-- PART 12: TROLLS & CHAOS TAB (SPIN FLING, TP BEHIND, ORBIT, FAKE LAG)
-- ==========================================
local pTroll = addTab("Trolls", 11)
side.CanvasSize = UDim2.new(0, 0, 0, 880)

local trollTarget = nil
local spinFlingOn = false
local orbitOn = false
local fakeLagOn = false
local upsideDownOn = false

-- 1. Target Player Cycler Bar
local targetBtn = addBtn(pTroll, 0, 1, 4, "Target Player: None (Click to Cycle)", Color3.fromRGB(36, 42, 56), function()
	local others = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then table.insert(others, p) end
	end
	if #others == 0 then
		trollTarget = nil
		targetBtn.Text = "Target Player: No Other Players"
		return
	end
	local idx = trollTarget and table.find(others, trollTarget) or 0
	trollTarget = others[(idx % #others) + 1]
	targetBtn.Text = "Target Player: " .. trollTarget.Name
end)

-- 2. Teleport Behind Target Button
addBtn(pTroll, 0, 0.5, 42, "TP Behind Target", Color3.fromRGB(65, 145, 255), function()
	if not trollTarget or not trollTarget.Character then return end
	local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local tRoot = trollTarget.Character:FindFirstChild("HumanoidRootPart")
	if myRoot and tRoot then
		myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3.5)
	end
end)

-- 3. Drop Cage Trap Around Target Button
addBtn(pTroll, 0.5, 0.5, 42, "Cage Target (Box)", Color3.fromRGB(235, 135, 45), function()
	if not trollTarget or not trollTarget.Character then return end
	local tRoot = trollTarget.Character:FindFirstChild("HumanoidRootPart")
	if not tRoot then return end
	local center = tRoot.Position
	local walls = {
		{Vector3.new(8, 8, 0.6), Vector3.new(0, 1, 4)},
		{Vector3.new(8, 8, 0.6), Vector3.new(0, 1, -4)},
		{Vector3.new(0.6, 8, 8), Vector3.new(4, 1, 0)},
		{Vector3.new(0.6, 8, 8), Vector3.new(-4, 1, 0)},
		{Vector3.new(8, 0.6, 8), Vector3.new(0, 5, 0)}
	}
	for _, w in ipairs(walls) do
		local p = Instance.new("Part", workspace)
		p.Anchored = true
		p.Size = w[1]
		p.Position = center + w[2]
		p.Color = Color3.fromRGB(255, 65, 75)
		p.Material = Enum.Material.Neon
		p.Transparency = 0.35
		Debris:AddItem(p, 12)
	end
end)

-- 4. Spin Fling (Touch Anyone to Launch Them!)
local flingVel = nil
addCheck(pTroll, 82, "Supersonic Spin Fling (Touch to Launch)", function(isChecked)
	spinFlingOn = isChecked
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if spinFlingOn and r then
		flingVel = Instance.new("BodyAngularVelocity", r)
		flingVel.MaxTorque = Vector3.new(0, math.huge, 0)
		flingVel.AngularVelocity = Vector3.new(0, 120, 0)
	else
		if flingVel then flingVel:Destroy() flingVel = nil end
	end
end)

-- 5. Orbit Around Target Player Checkbox
addCheck(pTroll, 122, "Orbit Around Target Player", function(isChecked)
	orbitOn = isChecked
end)

-- 6. Fake 9999 Ping (Rubberband Stutter) Checkbox
addCheck(pTroll, 162, "Fake 9999 Ping (Lag Stutter)", function(isChecked)
	fakeLagOn = isChecked
end)

-- 7. Flip Character Upside-Down Checkbox
addCheck(pTroll, 202, "Flip Character Upside-Down", function(isChecked)
	upsideDownOn = isChecked
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.HipHeight = isChecked and 1.5 or 0
	end
end)

-- Active Troll Loops
local orbitAngle = 0
RunService.Heartbeat:Connect(function(dt)
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then return end

	if spinFlingOn then
		for _, part in ipairs(myChar:GetDescendants()) do
			if part:IsA("BasePart") then part.CanCollide = false end
		end
	end

	if orbitOn and trollTarget and trollTarget.Character then
		local tRoot = trollTarget.Character:FindFirstChild("HumanoidRootPart")
		if tRoot then
			orbitAngle += dt * 8
			local offset = Vector3.new(math.cos(orbitAngle) * 5.5, 0, math.sin(orbitAngle) * 5.5)
			myRoot.CFrame = CFrame.lookAt(tRoot.Position + offset, tRoot.Position)
		end
	end

	if upsideDownOn then
		myRoot.CFrame = CFrame.new(myRoot.Position) * CFrame.Angles(0, select(2, myRoot.CFrame:ToOrientation()), math.rad(180))
	end
end)

task.spawn(function()
	while task.wait(0.35) do
		if fakeLagOn and player.Character then
			local r = player.Character:FindFirstChild("HumanoidRootPart")
			if r and r.AssemblyLinearVelocity.Magnitude > 2 then
				local savedPos = r.CFrame
				task.wait(0.22)
				if fakeLagOn and r and r.Parent then
					r.CFrame = savedPos
				end
			end
		end
	end
end)


-- ==========================================
-- PART 13: PERMISSIONS & SPECTATE TAB (CLIENT-ONLY, OWNER-LOCKED)
-- ==========================================
local pPerm = addTab("Permissions", 12)
side.CanvasSize = UDim2.new(0, 0, 0, 940)

local selectedTargetPlr = nil

local function isGameOwner(plr)
	return plr.UserId == game.CreatorId or (game.CreatorId == 0 and plr == player)
end

local grantedUsers = {
	[player.UserId] = isGameOwner(player)
}

local function syncMyAccess()
	gui.Enabled = isGameOwner(player) or (grantedUsers[player.UserId] == true)
end
syncMyAccess()

-- Silent HipHeight Signal Watcher (No ServerScriptService, No Chat)
local function watchOwnerChar(char)
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end
	local baseHeight = hum.HipHeight

	hum:GetPropertyChangedSignal("HipHeight"):Connect(function()
		local diff = hum.HipHeight - baseHeight
		if math.abs(diff) >= 0.005 then
			local code = math.floor((diff * 100) + (diff > 0 and 0.5 or -0.5))
			local all = Players:GetPlayers()
			table.sort(all, function(a, b) return a.UserId < b.UserId end)

			local target = all[math.abs(code)]
			if target and not isGameOwner(target) then
				grantedUsers[target.UserId] = (code > 0) and true or nil
				syncMyAccess()
			end
		end
	end)
end

local function hookOwner(plr)
	if isGameOwner(plr) then
		if plr.Character then watchOwnerChar(plr.Character) end
		plr.CharacterAdded:Connect(watchOwnerChar)
	end
end

for _, p in ipairs(Players:GetPlayers()) do hookOwner(p) end
Players.PlayerAdded:Connect(hookOwner)

local function sendSilentPerm(targetPlr, allow)
	if not isGameOwner(player) or not targetPlr or isGameOwner(targetPlr) then return end
	grantedUsers[targetPlr.UserId] = allow and true or nil

	local all = Players:GetPlayers()
	table.sort(all, function(a, b) return a.UserId < b.UserId end)
	local idx = table.find(all, targetPlr)
	if not idx then return end

	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		local orig = hum.HipHeight
		hum.HipHeight = orig + ((allow and 1 or -1) * idx * 0.01)
		task.delay(0.15, function()
			if hum and hum.Parent then hum.HipHeight = orig end
		end)
	end
end

-- Status Header
local statusLbl = Instance.new("TextLabel", pPerm)
statusLbl.Size, statusLbl.Position, statusLbl.BackgroundTransparency = UDim2.new(1, -4, 0, 20), UDim2.new(0, 2, 0, 2), 1
statusLbl.Text = "Tap a player to Grant, Ungrant, or Spectate:"
statusLbl.TextColor3, statusLbl.Font, statusLbl.TextSize = Color3.fromRGB(200, 210, 230), Enum.Font.GothamBold, 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Left

-- Scrollable Player Roster
local plrScroll = Instance.new("ScrollingFrame", pPerm)
plrScroll.Size, plrScroll.Position = UDim2.new(1, 0, 1, -66), UDim2.new(0, 0, 0, 24)
plrScroll.BackgroundTransparency, plrScroll.BorderSizePixel = 1, 0
plrScroll.ScrollBarThickness = 4
plrScroll.ScrollBarImageColor3 = Color3.fromRGB(65, 145, 255)

local listLayout = Instance.new("UIListLayout", plrScroll)
listLayout.Padding = UDim.new(0, 5)
listLayout.SortOrder = Enum.SortOrder.Name

local function refreshPlayerList()
	for _, child in ipairs(plrScroll:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	local allPlrs = Players:GetPlayers()
	for _, targetPlr in ipairs(allPlrs) do
		local row = Instance.new("TextButton", plrScroll)
		row.Name = targetPlr.Name
		row.Size = UDim2.new(1, -6, 0, 32)
		row.BackgroundColor3 = (selectedTargetPlr == targetPlr) and Color3.fromRGB(65, 145, 255) or Color3.fromRGB(25, 29, 38)
		row.Text = ""
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

		local nameLbl = Instance.new("TextLabel", row)
		nameLbl.Size, nameLbl.Position, nameLbl.BackgroundTransparency = UDim2.new(0.62, 0, 1, 0), UDim2.new(0, 10, 0, 0), 1
		nameLbl.Text = targetPlr.Name
		nameLbl.TextColor3, nameLbl.Font, nameLbl.TextSize = Color3.new(1, 1, 1), Enum.Font.GothamBold, 12
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left

		local badge = Instance.new("TextLabel", row)
		badge.Size, badge.Position, badge.BackgroundTransparency = UDim2.new(0.35, 0, 1, 0), UDim2.new(0.62, 0, 0, 0), 1
		badge.Font, badge.TextSize, badge.TextXAlignment = Enum.Font.GothamBold, 11, Enum.TextXAlignment.Right

		if isGameOwner(targetPlr) then
			badge.Text = "OWNER"
			badge.TextColor3 = Color3.fromRGB(255, 200, 60)
		elseif grantedUsers[targetPlr.UserId] then
			badge.Text = "ADMIN"
			badge.TextColor3 = Color3.fromRGB(75, 225, 125)
		else
			badge.Text = "PLAYER"
			badge.TextColor3 = Color3.fromRGB(150, 160, 180)
		end

		row.MouseButton1Click:Connect(function()
			selectedTargetPlr = targetPlr
			if isGameOwner(targetPlr) then
				statusLbl.Text = targetPlr.Name .. " is Owner (Locked)"
			else
				statusLbl.Text = "Selected: " .. targetPlr.Name
			end
			refreshPlayerList()
		end)
	end

	plrScroll.CanvasSize = UDim2.new(0, 0, 0, #allPlrs * 37 + 6)
end

-- Bottom Action Row: Green Grant | Red Ungrant | Blue Spectate/Unspectate
addBtn(pPerm, 0, 0.33, 218, "Grant", Color3.fromRGB(45, 175, 95), function()
	if not selectedTargetPlr then
		statusLbl.Text = "Select a player first!"
		return
	end
	if isGameOwner(selectedTargetPlr) then
		statusLbl.Text = "Owner is already locked!"
		return
	end
	sendSilentPerm(selectedTargetPlr, true)
	statusLbl.Text = "Granted Admin to " .. selectedTargetPlr.Name
	refreshPlayerList()
end)

addBtn(pPerm, 0.33, 0.33, 218, "Ungrant", Color3.fromRGB(215, 65, 75), function()
	if not selectedTargetPlr then
		statusLbl.Text = "Select a player first!"
		return
	end
	if isGameOwner(selectedTargetPlr) then
		statusLbl.Text = "Locked: Cannot ungrant Owner!"
		return
	end
	sendSilentPerm(selectedTargetPlr, false)
	statusLbl.Text = "Ungranted " .. selectedTargetPlr.Name
	refreshPlayerList()
end)

local spectatingNow = false
local specBtn
specBtn = addBtn(pPerm, 0.66, 0.34, 218, "Spectate", Color3.fromRGB(65, 145, 255), function()
	if spectatingNow then
		local myHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if myHum then camera.CameraSubject = myHum end
		spectatingNow = false
		specBtn.Text = "Spectate"
		statusLbl.Text = "Stopped spectating"
	else
		local target = selectedTargetPlr
		if not target or target == player then
			statusLbl.Text = "Select another player to spectate!"
			return
		end
		local tHum = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
		if tHum then
			camera.CameraSubject = tHum
			spectatingNow = true
			specBtn.Text = "Unspectate"
			statusLbl.Text = "Spectating: " .. target.Name
		end
	end
end)

Players.PlayerAdded:Connect(function()
	task.wait(0.2)
	refreshPlayerList()
end)

Players.PlayerRemoving:Connect(function(plr)
	grantedUsers[plr.UserId] = nil
	if selectedTargetPlr == plr then
		selectedTargetPlr = nil
		if spectatingNow then
			local myHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if myHum then camera.CameraSubject = myHum end
			spectatingNow = false
			specBtn.Text = "Spectate"
		end
	end
	task.wait(0.1)
	refreshPlayerList()
end)

refreshPlayerList()


-- ==========================================
-- PART 14: WORLD & GLASS TAB (ROUND 8-PHASE TIME WHEEL + GLASS CONTROLS)
-- ==========================================
local pWorld = addTab("World & Glass", 13)
side.CanvasSize = UDim2.new(0, 0, 0, 1000)

-- 1. Round 24-Hour Time Wheel Container
local clockRing = Instance.new("Frame", pWorld)
clockRing.Size = UDim2.new(0, 166, 0, 166)
clockRing.Position = UDim2.new(0, 6, 0, 4)
clockRing.BackgroundColor3 = Color3.fromRGB(24, 29, 40)
clockRing.BorderSizePixel = 0
Instance.new("UICorner", clockRing).CornerRadius = UDim.new(1, 0)

local ringStroke = Instance.new("UIStroke", clockRing)
ringStroke.Color = Color3.fromRGB(65, 145, 255)
ringStroke.Thickness = 2

-- Day-to-Night Sky Gradient inside the Round Time Wheel
local ringGrad = Instance.new("UIGradient", clockRing)
ringGrad.Rotation = 90
ringGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(65, 155, 255)),  -- Noon Top
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(165, 85, 130)),  -- Dusk/Dawn Sides
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(14, 18, 32))     -- Midnight Bottom
})

-- Inner Center Readout Circle ("12:00 PM | Noon")
local centerHub = Instance.new("Frame", clockRing)
centerHub.Size = UDim2.new(0, 86, 0, 86)
centerHub.Position = UDim2.new(0.5, -43, 0.5, -43)
centerHub.BackgroundColor3 = Color3.fromRGB(16, 19, 27)
centerHub.BorderSizePixel = 0
Instance.new("UICorner", centerHub).CornerRadius = UDim.new(1, 0)
local hubStroke = Instance.new("UIStroke", centerHub)
hubStroke.Color, hubStroke.Thickness = Color3.fromRGB(48, 56, 74), 1.5

local timePhaseLbl = Instance.new("TextLabel", centerHub)
timePhaseLbl.Size, timePhaseLbl.Position, timePhaseLbl.BackgroundTransparency = UDim2.new(1, -8, 0, 34), UDim2.new(0, 4, 0.5, -17), 1
timePhaseLbl.Text = "Noon\n12:00"
timePhaseLbl.TextColor3 = Color3.new(1, 1, 1)
timePhaseLbl.Font = Enum.Font.GothamBlack
timePhaseLbl.TextSize = 11
timePhaseLbl.TextWrapped = true

-- Draggable Sun / Moon Orb Handle on the Wheel
local timeOrb = Instance.new("Frame", clockRing)
timeOrb.Size = UDim2.new(0, 18, 0, 18)
timeOrb.AnchorPoint = Vector2.new(0.5, 0.5)
timeOrb.Position = UDim2.new(0.5, 0, 0.5, -66)
timeOrb.BackgroundColor3 = Color3.fromRGB(255, 220, 65)
timeOrb.ZIndex = 5
Instance.new("UICorner", timeOrb).CornerRadius = UDim.new(1, 0)
local orbStroke = Instance.new("UIStroke", timeOrb)
orbStroke.Color, orbStroke.Thickness = Color3.new(1, 1, 1), 2

-- All 8 Time Stops Around the Wheel
local timeStops = {
	{Name = "Noon",        Hour = 12.0, AngleDeg = -90,  FogCol = Color3.fromRGB(190, 215, 255), FogEnd = 100000},
	{Name = "Afternoon",   Hour = 15.0, AngleDeg = -45,  FogCol = Color3.fromRGB(210, 220, 240), FogEnd = 100000},
	{Name = "Evening",     Hour = 17.8, AngleDeg = 0,    FogCol = Color3.fromRGB(255, 145, 85),  FogEnd = 1500},
	{Name = "Night",       Hour = 21.0, AngleDeg = 45,   FogCol = Color3.fromRGB(25, 32, 55),    FogEnd = 1100},
	{Name = "Midnight",    Hour = 0.0,  AngleDeg = 90,   FogCol = Color3.fromRGB(12, 15, 26),    FogEnd = 800},
	{Name = "Late Night",  Hour = 2.5,  AngleDeg = 135,  FogCol = Color3.fromRGB(10, 12, 22),    FogEnd = 750},
	{Name = "After Night", Hour = 5.2,  AngleDeg = 180,  FogCol = Color3.fromRGB(95, 85, 130),   FogEnd = 1400},
	{Name = "Day",         Hour = 9.0,  AngleDeg = -135, FogCol = Color3.fromRGB(185, 215, 255), FogEnd = 100000}
}

local function getPhaseNameFromHour(hr)
	if hr >= 7 and hr < 11 then return "Day"
	elseif hr >= 11 and hr < 13.5 then return "Noon"
	elseif hr >= 13.5 and hr < 16.5 then return "Afternoon"
	elseif hr >= 16.5 and hr < 19.5 then return "Evening"
	elseif hr >= 19.5 and hr < 23 then return "Night"
	elseif hr >= 23 or hr < 1.5 then return "Midnight"
	elseif hr >= 1.5 and hr < 4.2 then return "Late Night"
	else return "After Night" end
end

local function applyClockTime(hourVal, customPhaseName)
	local h = hourVal % 24
	Lighting.ClockTime = h

	-- Position orb around the 66px wheel track (Noon = top -90 deg, Midnight = bottom +90 deg)
	local rad = math.rad(((h - 12) / 24) * 360 - 90)
	timeOrb.Position = UDim2.new(0.5, math.cos(rad) * 66, 0.5, math.sin(rad) * 66)

	-- Switch orb color between Golden Sun (Day) and Silver-Blue Moon (Night)
	local isDaytime = (h >= 6 and h <= 18.2)
	timeOrb.BackgroundColor3 = isDaytime and Color3.fromRGB(255, 215, 55) or Color3.fromRGB(145, 195, 255)

	local hrInt = math.floor(h)
	local minInt = math.floor((h - hrInt) * 60)
	local phase = customPhaseName or getPhaseNameFromHour(h)
	timePhaseLbl.Text = string.format("%s\n%02d:%02d", phase, hrInt, minInt)
end

-- Place Clickable Marker Dots for All 8 Time Stops on the Ring
for _, st in ipairs(timeStops) do
	local r = math.rad(st.AngleDeg)
	local dot = Instance.new("TextButton", clockRing)
	dot.Size = UDim2.new(0, 12, 0, 12)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.new(0.5, math.cos(r) * 66, 0.5, math.sin(r) * 66)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	dot.BackgroundTransparency = 0.35
	dot.Text = ""
	dot.ZIndex = 3
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	dot.MouseButton1Click:Connect(function()
		Lighting.FogColor = st.FogCol
		Lighting.FogEnd = st.FogEnd
		applyClockTime(st.Hour, st.Name)
	end)
end

-- Smooth Dragging Around the Round Time Wheel
local draggingClock = false
local function updateClockFromMouse(pos)
	local center = clockRing.AbsolutePosition + (clockRing.AbsoluteSize / 2)
	local deg = math.deg(math.atan2(pos.Y - center.Y, pos.X - center.X))
	local hr = (12 + ((deg + 90) / 360) * 24) % 24
	applyClockTime(hr)
end

clockRing.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		draggingClock = true
		updateClockFromMouse(i.Position)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingClock = false end
end)
UIS.InputChanged:Connect(function(i)
	if draggingClock and i.UserInputType == Enum.UserInputType.MouseMovement then
		updateClockFromMouse(i.Position)
	end
end)

-- Right Side Controls: Selected Part Transparency & Ghost Block
local transSliderWrap = Instance.new("Frame", pWorld)
transSliderWrap.Size, transSliderWrap.Position, transSliderWrap.BackgroundTransparency = UDim2.new(0, 126, 0, 166), UDim2.new(0, 178, 0, 4), 1

addSlider(transSliderWrap, 0, "Part Glass %", 0, 100, 0, function(v)
	if selPart and selPart.Parent and selPart.Name ~= "Baseplate" then
		selPart.Transparency = v / 100
	end
end)

addBtn(transSliderWrap, 0, 1, 54, "Ghost Block (Collide)", Color3.fromRGB(130, 85, 245), function()
	if selPart and selPart.Parent and selPart.Name ~= "Baseplate" then
		selPart.CanCollide = not selPart.CanCollide
		selPart.Transparency = selPart.CanCollide and 0 or 0.45
	end
end)

local bloomEffect = nil
addBtn(transSliderWrap, 0, 1, 94, "Toggle Neon Bloom", Color3.fromRGB(65, 145, 255), function()
	if not bloomEffect then
		bloomEffect = Instance.new("BloomEffect", Lighting)
		bloomEffect.Intensity, bloomEffect.Size, bloomEffect.Threshold = 1.2, 24, 0.95
	else
		bloomEffect:Destroy()
		bloomEffect = nil
	end
end)

addBtn(transSliderWrap, 0, 1, 134, "Reset Sky & Fog", Color3.fromRGB(48, 54, 68), function()
	Lighting.FogEnd = 100000
	applyClockTime(12, "Noon")
end)

applyClockTime(12, "Noon")


-- ==========================================
-- PART 15: SOUNDBOARD & BOOMBOX (ROUND GREEN START / RED STOP BUTTONS)
-- ==========================================
local pSound = addTab("Soundboard", 14)
side.CanvasSize = UDim2.new(0, 0, 0, 1080)

local boomboxSound = Instance.new("Sound", gui)
boomboxSound.Name = "ADPanelBoombox"
boomboxSound.Volume = 1.2
boomboxSound.Looped = true

-- 1. Custom Roblox Audio ID Input Box (Left side)
local audioBox = Instance.new("TextBox", pSound)
audioBox.Size, audioBox.Position = UDim2.new(1, -86, 0, 36), UDim2.new(0, 2, 0, 6)
audioBox.BackgroundColor3 = Color3.fromRGB(28, 33, 44)
audioBox.PlaceholderText = "Audio ID (e.g. 142376088)..."
audioBox.PlaceholderColor3 = Color3.fromRGB(145, 155, 175)
audioBox.Text = ""
audioBox.TextColor3 = Color3.new(1, 1, 1)
audioBox.Font = Enum.Font.GothamBold
audioBox.TextSize = 11
Instance.new("UICorner", audioBox).CornerRadius = UDim.new(0, 8)

-- 2. Round Green Start Song Button (▶)
local greenStartBtn = Instance.new("TextButton", pSound)
greenStartBtn.Size = UDim2.new(0, 36, 0, 36)
greenStartBtn.Position = UDim2.new(1, -78, 0, 6)
greenStartBtn.BackgroundColor3 = Color3.fromRGB(45, 195, 95)
greenStartBtn.Text = "▶"
greenStartBtn.TextColor3 = Color3.new(1, 1, 1)
greenStartBtn.Font = Enum.Font.GothamBlack
greenStartBtn.TextSize = 15
Instance.new("UICorner", greenStartBtn).CornerRadius = UDim.new(1, 0)
local gStroke = Instance.new("UIStroke", greenStartBtn)
gStroke.Color, gStroke.Thickness = Color3.fromRGB(140, 255, 175), 1.2

greenStartBtn.MouseButton1Click:Connect(function()
	local id = string.match(audioBox.Text, "%d+")
	if id then
		boomboxSound.SoundId = "rbxassetid://" .. id
		boomboxSound:Play()
	elseif boomboxSound.SoundId ~= "" then
		boomboxSound:Play()
	end
end)

-- 3. Round Red Stop Song Button (■)
local redStopBtn = Instance.new("TextButton", pSound)
redStopBtn.Size = UDim2.new(0, 36, 0, 36)
redStopBtn.Position = UDim2.new(1, -38, 0, 6)
redStopBtn.BackgroundColor3 = Color3.fromRGB(225, 60, 70)
redStopBtn.Text = "■"
redStopBtn.TextColor3 = Color3.new(1, 1, 1)
redStopBtn.Font = Enum.Font.GothamBlack
redStopBtn.TextSize = 14
Instance.new("UICorner", redStopBtn).CornerRadius = UDim.new(1, 0)
local rStroke = Instance.new("UIStroke", redStopBtn)
rStroke.Color, rStroke.Thickness = Color3.fromRGB(255, 150, 155), 1.2

redStopBtn.MouseButton1Click:Connect(function()
	boomboxSound:Stop()
end)

-- 4. Volume Slider
addSlider(pSound, 50, "Volume", 0, 100, 50, function(v)
	boomboxSound.Volume = (v / 100) * 3
end)

-- 5. Classic Meme & Admin Sound Effects Grid (Includes It's Raining Tacos!)
local sfxList = {
	{Name = "Raining Tacos",   ID = "rbxassetid://142376088", IsMusic = true},
	{Name = "Classic Oof",     ID = "rbxassetid://12222253",  IsMusic = false},
	{Name = "Vine Boom",       ID = "rbxassetid://6308606116", IsMusic = false},
	{Name = "Victory Fanfare", ID = "rbxassetid://131961136", IsMusic = false},
	{Name = "Explosion Boom",  ID = "rbxassetid://138083993", IsMusic = false},
	{Name = "Airhorn",         ID = "rbxassetid://130778839", IsMusic = false}
}

for idx, sfx in ipairs(sfxList) do
	local colIdx = (idx - 1) % 2
	local rowIdx = math.floor((idx - 1) / 2)
	local btnCol = sfx.IsMusic and Color3.fromRGB(235, 145, 35) or Color3.fromRGB(36, 42, 56)

	addBtn(pSound, colIdx * 0.5, 0.5, 104 + (rowIdx * 36), sfx.Name, btnCol, function()
		if sfx.IsMusic then
			audioBox.Text = "142376088"
			boomboxSound.SoundId = sfx.ID
			boomboxSound:Play()
		else
			local oneShot = Instance.new("Sound", gui)
			oneShot.SoundId = sfx.ID
			oneShot.Volume = boomboxSound.Volume
			oneShot:Play()
			Debris:AddItem(oneShot, 4)
		end
	end)
end


-- ==========================================
-- PART 16: TOWER HELPER TAB (WIN PAD, CHECKPOINT & SECRET ADMIN-ONLY PART)
-- ==========================================
local pTower = addTab("Tower Helper", 15)
side.CanvasSize = UDim2.new(0, 0, 0, 1140)

local startY = 0

-- 1. Live Altitude / Height Readout Card
local altCard = Instance.new("Frame", pTower)
altCard.Size, altCard.Position = UDim2.new(1, -4, 0, 42), UDim2.new(0, 2, 0, 4)
altCard.BackgroundColor3 = Color3.fromRGB(24, 28, 37)
Instance.new("UICorner", altCard).CornerRadius = UDim.new(0, 8)

local altLabel = Instance.new("TextLabel", altCard)
altLabel.Size, altLabel.Position, altLabel.BackgroundTransparency = UDim2.new(1, -16, 1, 0), UDim2.new(0, 10, 0, 0), 1
altLabel.Text = "Tower Height: 0 Studs"
altLabel.TextColor3, altLabel.Font, altLabel.TextSize = Color3.fromRGB(100, 215, 255), Enum.Font.GothamBold, 13
altLabel.TextXAlignment = Enum.TextXAlignment.Left

RunService.Heartbeat:Connect(function()
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if r then
		local h = math.max(0, math.floor(r.Position.Y - startY))
		altLabel.Text = "Tower Height: " .. h .. " Studs"
	end
end)

-- 2. Calibrate Ground Height (Set 0 Studs)
addBtn(pTower, 0, 1, 52, "Set Current Spot as 0 Studs (Ground)", Color3.fromRGB(48, 54, 68), function()
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if r then startY = r.Position.Y end
end)

-- 3. Spawn Golden Win Pad
addBtn(pTower, 0, 1, 90, "+ Spawn Golden Win Pad", Color3.fromRGB(235, 175, 35), function()
	local pad = spawnObbyPart and nil or Instance.new("Part", workspace)
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	pad.Size = Vector3.new(12, 1.5, 12)
	pad.Anchored = true
	pad.Color = Color3.fromRGB(255, 215, 40)
	pad.Material = Enum.Material.Neon
	pad.Position = r and (r.Position + r.CFrame.LookVector * 12) or Vector3.new(0, 10, 0)
	pad.Name = "TowerWinPad"
	pad:AddTag("WinPad")
	f3x, selPart = true, pad
	updateF3X()

	local sparkles = Instance.new("Sparkles", pad)
	sparkles.SparkleColor = Color3.fromRGB(255, 230, 80)

	local winSnd = Instance.new("Sound", pad)
	winSnd.SoundId = "rbxassetid://131961136"
	winSnd.Volume = 1.5

	local cd = false
	pad.Touched:Connect(function(hit)
		local char = hit.Parent
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum and root and not cd then
			cd = true
			winSnd:Play()
			altLabel.Text = "WINNER! Reached " .. math.floor(pad.Position.Y - startY) .. " Studs!"
			task.wait(1.5)
			root.CFrame = savedSpotCF and (savedSpotCF + Vector3.new(0, 3, 0)) or CFrame.new(0, startY + 5, 0)
			task.wait(1)
			cd = false
		end
	end)
end)

-- 4. Spawn Checkpoint Pad (Updates your Teleport tab's Saved Place!)
addBtn(pTower, 0, 1, 128, "+ Spawn Checkpoint Pad", Color3.fromRGB(45, 175, 95), function()
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local cp = Instance.new("Part", workspace)
	cp.Size = Vector3.new(8, 1, 8)
	cp.Anchored = true
	cp.Color = Color3.fromRGB(50, 225, 115)
	cp.Material = Enum.Material.Neon
	cp.Position = r and (r.Position + r.CFrame.LookVector * 10) or Vector3.new(0, 10, 0)
	cp.Name = "CheckpointPad"
	cp:AddTag("Checkpoint")
	f3x, selPart = true, cp
	updateF3X()

	cp.Touched:Connect(function(hit)
		if hit.Parent == player.Character then
			savedSpotCF = cp.CFrame + Vector3.new(0, 3, 0)
			cp.Color = Color3.fromRGB(65, 165, 255)
			altLabel.Text = "Checkpoint Saved at " .. math.floor(cp.Position.Y - startY) .. " Studs!"
		end
	end)
end)

-- 5. Spawn Secret Troll-Only Invisible Path (Visible ONLY to you / Admins!)
addBtn(pTower, 0, 1, 166, "+ Spawn Secret Admin-Only Bridge", Color3.fromRGB(130, 85, 245), function()
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local secret = Instance.new("Part", workspace)
	secret.Name = "SecretAdminPath"
	secret:AddTag("SecretAdminPart")
	secret.Size = Vector3.new(6, 1, 16)
	secret.Anchored = true
	secret.CanCollide = true
	secret.Color = Color3.fromRGB(170, 85, 255)
	secret.Material = Enum.Material.ForceField
	-- Local-only glowing visibility for you, while 100% invisible (Transparency = 1) to regular players!
	secret.LocalTransparencyModifier = 0
	secret.Transparency = 0.35
	secret.Position = r and (r.Position + r.CFrame.LookVector * 12) or Vector3.new(0, 10, 0)
	f3x, selPart = true, secret
	updateF3X()

	-- Floating owner-only indicator tag so you always spot your secret path
	local bb = Instance.new("BillboardGui", secret)
	bb.Size = UDim2.new(0, 130, 0, 26)
	bb.StudsOffset = Vector3.new(0, 2, 0)
	bb.AlwaysOnTop = true
	local lbl = Instance.new("TextLabel", bb)
	lbl.Size, lbl.BackgroundTransparency = UDim2.new(1, 0, 1, 0), 1
	lbl.Text = "SECRET PATH (ONLY YOU)"
	lbl.TextColor3 = Color3.fromRGB(200, 135, 255)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 10
end)





-- ==========================================
-- PART 17: CUSTOM GLOWING LOGO BADGE & MODERN BRANDING ("AD Panel")
-- ==========================================
do
	-- Hide old stock header text
	title.Visible = false

	-- 1. Glowing Gradient Emblem Badge ("AD")
	local logoBadge = Instance.new("Frame", top)
	logoBadge.Name = "ADLogoBadge"
	logoBadge.Size = UDim2.new(0, 28, 0, 26)
	logoBadge.Position = UDim2.new(0, 8, 0.5, -13)
	logoBadge.BackgroundColor3 = Color3.fromRGB(65, 145, 255)
	logoBadge.BorderSizePixel = 0
	Instance.new("UICorner", logoBadge).CornerRadius = UDim.new(0, 7)

	local logoGrad = Instance.new("UIGradient", logoBadge)
	logoGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 215, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 75, 255))
	})
	logoGrad.Rotation = 45

	local badgeStroke = Instance.new("UIStroke", logoBadge)
	badgeStroke.Color = Color3.fromRGB(170, 230, 255)
	badgeStroke.Thickness = 1.2

	local logoIconText = Instance.new("TextLabel", logoBadge)
	logoIconText.Size = UDim2.new(1, 0, 1, 0)
	logoIconText.BackgroundTransparency = 1
	logoIconText.Text = "AD"
	logoIconText.TextColor3 = Color3.new(1, 1, 1)
	logoIconText.Font = Enum.Font.GothamBlack
	logoIconText.TextSize = 13

	-- 2. Modern Branded Title ("AD Panel")
	local brandTitle = Instance.new("TextLabel", top)
	brandTitle.Name = "ADBrandTitle"
	brandTitle.Size = UDim2.new(0, 95, 1, 0)
	brandTitle.Position = UDim2.new(0, 42, 0, 0)
	brandTitle.BackgroundTransparency = 1
	brandTitle.Text = "AD Panel"
	brandTitle.TextColor3 = Color3.new(1, 1, 1)
	brandTitle.Font = Enum.Font.GothamBlack
	brandTitle.TextSize = 15
	brandTitle.TextXAlignment = Enum.TextXAlignment.Left

	local titleGrad = Instance.new("UIGradient", brandTitle)
	titleGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(145, 205, 255))
	})

	-- 3. Sleek Keybind Pill Badge ("RShift")
	local keyPill = Instance.new("Frame", top)
	keyPill.Name = "KeybindPill"
	keyPill.Size = UDim2.new(0, 56, 0, 20)
	keyPill.Position = UDim2.new(0, 124, 0.5, -10)
	keyPill.BackgroundColor3 = Color3.fromRGB(34, 39, 50)
	keyPill.BorderSizePixel = 0
	Instance.new("UICorner", keyPill).CornerRadius = UDim.new(0, 5)

	local pillStroke = Instance.new("UIStroke", keyPill)
	pillStroke.Color = Color3.fromRGB(65, 145, 255)
	pillStroke.Thickness = 1

	local pillTxt = Instance.new("TextLabel", keyPill)
	pillTxt.Size = UDim2.new(1, 0, 1, 0)
	pillTxt.BackgroundTransparency = 1
	pillTxt.Text = "RShift"
	pillTxt.TextColor3 = Color3.fromRGB(170, 205, 255)
	pillTxt.Font = Enum.Font.GothamBold
	pillTxt.TextSize = 11

	-- Keep Logo & Title Crisp When Minimized
	RunService.RenderStepped:Connect(function()
		title.Visible = false
		keyPill.Visible = isOpen
		brandTitle.Text = isOpen and "AD Panel" or "AD"
	end)
end
