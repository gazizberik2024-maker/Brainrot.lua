-- Brainrot Script | Delta Executor
-- Features: Speed / Jump, ESP Blue, AntiRagdoll, Save Settings, Exit Game

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

-- FILE
local FILE = "BrainrotSettings.json"

local Settings = {
	Speed = 16,
	Jump = 50,
	ESP = false,
	AntiRagdoll = false
}

if isfile and isfile(FILE) then
	pcall(function()
		Settings = HttpService:JSONDecode(readfile(FILE))
	end)
end

local function Save()
	if writefile then
		writefile(FILE, HttpService:JSONEncode(Settings))
	end
end

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "BrainrotGUI"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromScale(0.26,0.55)
frame.Position = UDim2.fromScale(0.02,0.22)
frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
frame.Active = true
frame.Draggable = true

local layout = Instance.new("UIListLayout", frame)
layout.Padding = UDim.new(0,6)

local function Label(t)
	local l = Instance.new("TextLabel", frame)
	l.Size = UDim2.new(1,-10,0,28)
	l.BackgroundTransparency = 1
	l.Text = t
	l.TextColor3 = Color3.new(1,1,1)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 14
	return l
end

local function Button(t)
	local b = Instance.new("TextButton", frame)
	b.Size = UDim2.new(1,-10,0,34)
	b.Text = t
	b.BackgroundColor3 = Color3.fromRGB(45,45,45)
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	return b
end

local function Box(ph, txt)
	local b = Instance.new("TextBox", frame)
	b.Size = UDim2.new(1,-10,0,30)
	b.PlaceholderText = ph
	b.Text = txt or ""
	b.BackgroundColor3 = Color3.fromRGB(40,40,40)
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.Gotham
	b.TextSize = 14
	return b
end

-- SPEED / JUMP
Label("Speed / Jump")
local speedBox = Box("Speed", Settings.Speed)
local jumpBox = Box("Jump", Settings.Jump)

Button("Apply").MouseButton1Click:Connect(function()
	local hum = LP.Character and LP.Character:FindFirstChild("Humanoid")
	if hum then
		Settings.Speed = tonumber(speedBox.Text) or Settings.Speed
		Settings.Jump = tonumber(jumpBox.Text) or Settings.Jump
		hum.WalkSpeed = Settings.Speed
		hum.JumpPower = Settings.Jump
		Save()
	end
end)

-- ANTI RAGDOLL
Label("Protection")
local antiBtn = Button("Anti-Ragdoll: OFF")
antiBtn.MouseButton1Click:Connect(function()
	Settings.AntiRagdoll = not Settings.AntiRagdoll
	antiBtn.Text = "Anti-Ragdoll: "..(Settings.AntiRagdoll and "ON" or "OFF")
	Save()
end)

RunService.Stepped:Connect(function()
	if Settings.AntiRagdoll and LP.Character then
		local hum = LP.Character:FindFirstChild("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Running)
		end
	end
end)

-- ESP PLAYERS (BLUE)
Label("ESP Players")
local espBtn = Button("ESP: OFF")
local highlights = {}

local function ClearESP()
	for _,h in pairs(highlights) do
		h:Destroy()
	end
	highlights = {}
end

local function ApplyESP()
	ClearESP()
	if Settings.ESP then
		for _,p in pairs(Players:GetPlayers()) do
			if p ~= LP and p.Character then
				local hl = Instance.new("Highlight")
				hl.FillColor = Color3.fromRGB(0,170,255)
				hl.OutlineTransparency = 1
				hl.Adornee = p.Character
				hl.Parent = p.Character
				table.insert(highlights, hl)
			end
		end
	end
end

espBtn.MouseButton1Click:Connect(function()
	Settings.ESP = not Settings.ESP
	espBtn.Text = "ESP: "..(Settings.ESP and "ON" or "OFF")
	ApplyESP()
	Save()
end)

-- AUTO APPLY
LP.CharacterAdded:Connect(function(char)
	task.wait(1)
	local hum = char:WaitForChild("Humanoid")
	hum.WalkSpeed = Settings.Speed
	hum.JumpPower = Settings.Jump
	ApplyESP()
end)

-- SYSTEM
Label("System")
Button("EXIT GAME").MouseButton1Click:Connect(function()
	Save()
	game:Shutdown()
end)

Button("CLOSE GUI").MouseButton1Click:Connect(function()
	Save()
	gui:Destroy()
end)

antiBtn.Text = "Anti-Ragdoll: "..(Settings.AntiRagdoll and "ON" or "OFF")
espBtn.Text = "ESP: "..(Settings.ESP and "ON" or "OFF")
ApplyESP()
