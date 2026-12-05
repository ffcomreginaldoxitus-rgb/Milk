local cloneref = cloneref or function(x) return x end
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UIS = cloneref(game:GetService("UserInputService"))
local Workspace = cloneref(game:GetService("Workspace"))

local lp = Players.LocalPlayer
local cam = Workspace.CurrentCamera

if getgenv().MilkCleanup then pcall(getgenv().MilkCleanup) end

local cfg = {
	esp = true, aim = false, lock = false, fov = 150, smooth = 0.3,
	part = "Head", teamCheck = false, tpOffset = 4,
}
local connections, espObjs, alive = {}, {}, true
local lockTarget = nil
local function track(c) table.insert(connections, c) return c end

-- gui
local gui = Instance.new("ScreenGui")
gui.Name = "MilkGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
local okParent = pcall(function() gui.Parent = gethui() end)
if not okParent or not gui.Parent then
	local ok2 = pcall(function() gui.Parent = cloneref(game:GetService("CoreGui")) end)
	if not ok2 then gui.Parent = lp:WaitForChild("PlayerGui") end
end

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(cfg.fov * 2, cfg.fov * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = gui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
local st = Instance.new("UIStroke", fovCircle)
st.Color = Color3.new(1, 1, 1)
st.Thickness = 1

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(170, 304)
frame.Position = UDim2.fromOffset(20, 80)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -34, 0, 28)
title.BackgroundTransparency = 1
title.Text = "milk"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.fromOffset(40, 40)
openBtn.Position = frame.Position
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

local function makeBtn(text, y, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 30)
	b.Position = UDim2.fromOffset(8, y)
	b.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.Gotham
	b.TextSize = 13
	b.Text = text
	b.Parent = frame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function() cb(b) end)
	return b
end

local function paint(b, on, name)
	b.Text = name .. ": " .. (on and "on" or "off")
	b.BackgroundColor3 = on and Color3.fromRGB(50, 120, 70) or Color3.fromRGB(40, 40, 46)
end

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -16, 0, 16)
status.Position = UDim2.fromOffset(8, 282)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(170, 170, 170)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Text = ""
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame
local function setStatus(t) status.Text = t end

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
track(UIS.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		dragTarget.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end))

-- targets
local function isTarget(model)
	if model == lp.Character then return false end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	if not model:FindFirstChild("HumanoidRootPart") then return false end
	if cfg.teamCheck then
		local p = Players:GetPlayerFromCharacter(model)
		if p and p.Team == lp.Team then return false end
	end
	return true
end

local function removeEsp(model)
	local o = espObjs[model]
	if o then
		pcall(function() o.hl:Destroy() end)
		pcall(function() o.bb:Destroy() end)
		espObjs[model] = nil
	end
end

local function addEsp(model)
	if espObjs[model] then return end
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local hl = Instance.new("Highlight")
	hl.FillTransparency = 0.6
	hl.FillColor = Color3.fromRGB(255, 60, 60)
	hl.OutlineColor = Color3.new(1, 1, 1)
	hl.Adornee = model
	hl.Parent = model
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(120, 30)
	bb.StudsOffset = Vector3.new(0, 3.5, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = hrp
	bb.Parent = model
	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.fromScale(1, 1)
	tl.BackgroundTransparency = 1
	tl.TextColor3 = Color3.new(1, 1, 1)
	tl.TextStrokeTransparency = 0
	tl.TextSize = 13
	tl.Font = Enum.Font.GothamBold
	tl.Parent = bb
	espObjs[model] = { hl = hl, bb = bb, tl = tl, hrp = hrp }
end

local function scan()
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") and isTarget(d.Parent) then
			addEsp(d.Parent)
		end
	end
end

local function closestToCenter()
	local c = cam.ViewportSize / 2
	local best, bestD = nil, cfg.fov
	for model in pairs(espObjs) do
		if model.Parent and isTarget(model) then
			local part = model:FindFirstChild(cfg.part) or model:FindFirstChild("HumanoidRootPart")
			local sp, vis = cam:WorldToViewportPoint(part.Position)
			if vis then
				local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
				if d < bestD then best, bestD = part, d end
			end
		end
	end
	return best
end

local function tpTo(hrp)
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if root and hrp then
		root.CFrame = hrp.CFrame * CFrame.new(0, 0, cfg.tpOffset)
		return true
	end
	return false
end

local function tpNearest()
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local best, bestD = nil, math.huge
	for model, o in pairs(espObjs) do
		if model.Parent and isTarget(model) then
			local d = (o.hrp.Position - root.Position).Magnitude
			if d < bestD then best, bestD = o.hrp, d end
		end
	end
	if best and tpTo(best) then setStatus("tp: mais perto") else setStatus("nenhum alvo") end
end

local function findPlayer(q)
	q = q:lower()
	if q == "" then return nil end
	local best
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp then
			local n, d = p.Name:lower(), p.DisplayName:lower()
			if n == q or d == q then return p end
			if not best and (n:find(q, 1, true) or d:find(q, 1, true)) then best = p end
		end
	end
	return best
end

-- buttons
local espBtn = makeBtn("", 34, function(b) cfg.esp = not cfg.esp paint(b, cfg.esp, "esp") end)
paint(espBtn, cfg.esp, "esp")

local function updateCircle() fovCircle.Visible = cfg.aim or cfg.lock end

local aimBtn = makeBtn("", 68, function(b)
	cfg.aim = not cfg.aim
	updateCircle()
	paint(b, cfg.aim, "aim")
end)
paint(aimBtn, cfg.aim, "aim")

local lockBtn = makeBtn("", 102, function(b)
	cfg.lock = not cfg.lock
	lockTarget = nil
	updateCircle()
	paint(b, cfg.lock, "lock")
end)
paint(lockBtn, cfg.lock, "lock")

makeBtn("tp mais perto", 136, function() tpNearest() end)

local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.new(1, -16, 0, 28)
nameBox.Position = UDim2.fromOffset(8, 172)
nameBox.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
nameBox.TextColor3 = Color3.new(1, 1, 1)
nameBox.PlaceholderText = "nome do jogador"
nameBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
nameBox.Font = Enum.Font.Gotham
nameBox.TextSize = 13
nameBox.Text = ""
nameBox.ClearTextOnFocus = false
nameBox.Parent = frame
Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 6)

makeBtn("tp jogador", 204, function()
	local p = findPlayer(nameBox.Text)
	if not p then setStatus("jogador nao achado") return end
	local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if hrp and tpTo(hrp) then
		setStatus("tp: " .. p.Name)
	else
		setStatus("sem personagem")
	end
end)

local function cleanup()
	alive = false
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	for m in pairs(espObjs) do removeEsp(m) end
	pcall(function() gui:Destroy() end)
	getgenv().MilkCleanup = nil
end
getgenv().MilkCleanup = cleanup
makeBtn("descarregar", 240, function() cleanup() end)

-- loops
task.spawn(function()
	while alive do
		pcall(scan)
		task.wait(2)
	end
end)

track(RunService.RenderStepped:Connect(function()
	cam = Workspace.CurrentCamera
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")

	for model, o in pairs(espObjs) do
		if not model.Parent or not isTarget(model) then
			removeEsp(model)
		else
			o.hl.Enabled = cfg.esp
			o.bb.Enabled = cfg.esp
			if cfg.esp and root then
				o.tl.Text = string.format("%s [%dm]", model.Name, (o.hrp.Position - root.Position).Magnitude)
			end
		end
	end

	if cfg.lock then
		if not lockTarget or not lockTarget.Parent or not isTarget(lockTarget.Parent) then
			lockTarget = closestToCenter()
		end
		if lockTarget then
			cam.CFrame = CFrame.new(cam.CFrame.Position, lockTarget.Position)
		end
	elseif cfg.aim then
		local t = closestToCenter()
		if t then
			cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, t.Position), cfg.smooth)
		end
	end
end))
