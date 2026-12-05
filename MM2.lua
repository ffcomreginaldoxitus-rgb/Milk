local cloneref = cloneref or function(x) return x end
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UIS = cloneref(game:GetService("UserInputService"))
local Workspace = cloneref(game:GetService("Workspace"))

local lp = Players.LocalPlayer
local cam = Workspace.CurrentCamera

if getgenv().MilkMM2Cleanup then pcall(getgenv().MilkMM2Cleanup) end

local RED = Color3.fromRGB(255, 50, 50)
local BLUE = Color3.fromRGB(60, 140, 255)
local YELLOW = Color3.fromRGB(255, 220, 40)

local aimOn, alive = false, true
local conns, espObjs, roles = {}, {}, {}
local function track(c) table.insert(conns, c) return c end

-- roles
local function hasTool(p, name)
	local c = p.Character
	local b = p:FindFirstChildOfClass("Backpack")
	return (c and c:FindFirstChild(name) ~= nil) or (b and b:FindFirstChild(name) ~= nil) or false
end

local function roleOf(p)
	if hasTool(p, "Knife") then return "murderer" end
	if hasTool(p, "Gun") then return "sheriff" end
	return nil
end

-- esp
local function destroyEsp(key)
	local o = espObjs[key]
	if o then
		pcall(function() o.hl:Destroy() end)
		pcall(function() o.bb:Destroy() end)
		espObjs[key] = nil
	end
end

local function ensure(key, adornee, color, label)
	local o = espObjs[key]
	if o and o.adornee ~= adornee then
		destroyEsp(key)
		o = nil
	end
	if not o then
		local hl = Instance.new("Highlight")
		hl.FillTransparency = 0.5
		hl.OutlineColor = Color3.new(1, 1, 1)
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Adornee = adornee
		hl.Parent = adornee

		local part = adornee:IsA("BasePart") and adornee
			or adornee:FindFirstChild("HumanoidRootPart")
			or adornee:FindFirstChildWhichIsA("BasePart")
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(140, 24)
		bb.StudsOffset = Vector3.new(0, 3, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = part
		bb.Parent = adornee
		local tl = Instance.new("TextLabel")
		tl.Size = UDim2.fromScale(1, 1)
		tl.BackgroundTransparency = 1
		tl.TextStrokeTransparency = 0
		tl.Font = Enum.Font.GothamBold
		tl.TextSize = 13
		tl.Parent = bb

		o = { hl = hl, bb = bb, tl = tl, adornee = adornee }
		espObjs[key] = o
	end
	o.hl.FillColor = color
	o.tl.TextColor3 = color
	o.tl.Text = label
end

local function refresh()
	local seen = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local r = roleOf(p)
		roles[p] = r
		local ch = p.Character
		if r and p ~= lp and ch and ch:FindFirstChild("HumanoidRootPart") then
			seen[p] = true
			if r == "murderer" then
				ensure(p, ch, RED, "assassino: " .. p.Name)
			else
				ensure(p, ch, BLUE, "xerife: " .. p.Name)
			end
		end
	end
	local drop = Workspace:FindFirstChild("GunDrop", true)
	if drop then
		seen.gun = true
		ensure("gun", drop, YELLOW, "arma")
	end
	for key in pairs(espObjs) do
		if not seen[key] then destroyEsp(key) end
	end
end

task.spawn(function()
	while alive do
		pcall(refresh)
		task.wait(0.4)
	end
end)

-- aimbot
local function aliveRoot(p)
	local ch = p.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if hum and hum.Health > 0 and root then return root end
	return nil
end

local function getTarget()
	if roles[lp] ~= "murderer" then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp and roles[p] == "murderer" then
				return aliveRoot(p)
			end
		end
		return nil
	end
	local c = cam.ViewportSize / 2
	local best, bestD = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp then
			local root = aliveRoot(p)
			if root then
				local sp, vis = cam:WorldToViewportPoint(root.Position)
				if vis then
					local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
					if d < bestD then best, bestD = root, d end
				end
			end
		end
	end
	return best
end

track(RunService.RenderStepped:Connect(function()
	cam = Workspace.CurrentCamera
	if not aimOn then return end
	local t = getTarget()
	if t then
		local pos = t.Position + t.AssemblyLinearVelocity * 0.08
		cam.CFrame = CFrame.new(cam.CFrame.Position, pos)
	end
end))

-- gui
local gui = Instance.new("ScreenGui")
gui.Name = "MilkMM2"
gui.ResetOnSpawn = false
if not pcall(function() gui.Parent = gethui() end) or not gui.Parent then
	if not pcall(function() gui.Parent = cloneref(game:GetService("CoreGui")) end) then
		gui.Parent = lp:WaitForChild("PlayerGui")
	end
end

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(150, 86)
frame.Position = UDim2.fromOffset(20, 80)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -34, 0, 28)
title.BackgroundTransparency = 1
title.Text = "milk mm2"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.fromOffset(40, 40)
openBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
openBtn.TextColor3 = Color3.new(1, 1, 1)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 16
openBtn.Text = "m"
openBtn.Visible = false
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 2)
closeBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Text = "X"
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

closeBtn.MouseButton1Click:Connect(function()
	openBtn.Position = frame.Position
	frame.Visible = false
	openBtn.Visible = true
end)
openBtn.MouseButton1Click:Connect(function()
	frame.Position = openBtn.Position
	openBtn.Visible = false
	frame.Visible = true
end)

local aimBtn = Instance.new("TextButton")
aimBtn.Size = UDim2.new(1, -16, 0, 40)
aimBtn.Position = UDim2.fromOffset(8, 36)
aimBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
aimBtn.TextColor3 = Color3.new(1, 1, 1)
aimBtn.Font = Enum.Font.GothamBold
aimBtn.TextSize = 14
aimBtn.Text = "aimbot: off"
aimBtn.Parent = frame
Instance.new("UICorner", aimBtn).CornerRadius = UDim.new(0, 6)
aimBtn.MouseButton1Click:Connect(function()
	aimOn = not aimOn
	aimBtn.Text = "aimbot: " .. (aimOn and "on" or "off")
	aimBtn.BackgroundColor3 = aimOn and Color3.fromRGB(50, 120, 70) or Color3.fromRGB(40, 40, 46)
end)

-- drag
local dragging, dragStart, startPos, dragTarget
local function drag(handle, target)
	track(handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos, dragTarget = true, i.Position, target.Position, target
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end))
end
drag(title, frame)
drag(openBtn, openBtn)
track(UIS.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		dragTarget.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end))

-- cleanup
getgenv().MilkMM2Cleanup = function()
	alive = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	for k in pairs(espObjs) do destroyEsp(k) end
	pcall(function() gui:Destroy() end)
	getgenv().MilkMM2Cleanup = nil
end
