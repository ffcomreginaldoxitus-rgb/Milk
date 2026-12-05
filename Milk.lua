local cloneref = cloneref or function(x) return x end
local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local UIS = cloneref(game:GetService("UserInputService"))
local Workspace = cloneref(game:GetService("Workspace"))

local lp = Players.LocalPlayer
local cam = Workspace.CurrentCamera

if getgenv().MilkCleanup then pcall(getgenv().MilkCleanup) end

local cfg = {
	esp = true, aim = false, fov = 150, smooth = 0.3,
	part = "Head", teamCheck = false, tpOffset = 4,
}
local connections, espObjs, alive = {}, {}, true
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
frame.Size = UDim2.fromOffset(150, 190)
frame.Position = UDim2.fromOffset(20, 80)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 28)
title.BackgroundTransparency = 1
title.Text = "milk"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local function makeBtn(text, y, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 32)
	b.Position = UDim2.fromOffset(8, y)
	b.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.Gotham
	b.TextSize = 13
	b.Text = text
	b.AutoButtonColor = true
	b.Parent = frame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function() cb(b) end)
	return b
end

local function paint(b, on, name)
	b.Text = name .. ": " .. (on and "on" or "off")
	b.BackgroundColor3 = on and Color3.fromRGB(50, 120, 70) or Color3.fromRGB(40, 40, 46)
end

-- drag
local dragging, dragStart, startPos
track(title.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.
