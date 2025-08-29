-- AllInOne Executor Version + Main Menu
-- Fly: F | Up/Down: E/Q | WASD move | Boost: LeftShift
-- Noclip: R
-- Teleport GUI: T
-- Grab Tool GUI: Y
-- Fly Settings GUI: P
-- Main Menu: M

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

print("✅ Loaded Executor Version with Main Menu")

--------------------------
-- Fly System
--------------------------
local flying = false
local moveInput = Vector2.new()
local ascend = 0
local boost = false
local down = {}
BASE_SPEED, BOOST_MULT, VERTICAL_SPEED = 45, 2, 100

local function getCharParts()
	local char = player.Character or player.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart")
	local hum = char:WaitForChild("Humanoid")
	return char, hrp, hum
end

local function getDesiredVelocity(cam, hrp)
	local right = cam.CFrame.RightVector
	local forward = cam.CFrame.LookVector
	forward = Vector3.new(forward.X,0,forward.Z).Unit
	if forward.Magnitude ~= forward.Magnitude then
		forward = Vector3.new(0,0,-1)
	end
	right = Vector3.new(right.X,0,right.Z).Unit

	local horizDir = (right * moveInput.X + forward * moveInput.Y)
	if horizDir.Magnitude > 1 then horizDir = horizDir.Unit end
	local speed = BASE_SPEED * (boost and BOOST_MULT or 1)
	local vy = ascend * VERTICAL_SPEED
	return Vector3.new(horizDir.X*speed, vy, horizDir.Z*speed)
end

local flyConn
local function startFly()
	if flying then return end
	local _, hrp, hum = getCharParts()
	flying = true
	hum:ChangeState(Enum.HumanoidStateType.Freefall)
	flyConn = RunService.RenderStepped:Connect(function()
		if not flying then flyConn:Disconnect() return end
		local desired = getDesiredVelocity(camera, hrp)
		local flat = Vector3.new(desired.X,0,desired.Z)
		if flat.Magnitude > 1 then
			local look = CFrame.lookAt(hrp.Position, hrp.Position + flat)
			hrp.CFrame = CFrame.new(hrp.Position, look.LookVector+hrp.Position)
		end
		hrp.AssemblyLinearVelocity = desired
		hum:ChangeState(Enum.HumanoidStateType.Freefall)
	end)
end

local function stopFly()
	if not flying then return end
	local _, hrp, hum = getCharParts()
	flying = false
	hrp.AssemblyLinearVelocity = Vector3.zero
	hum:ChangeState(Enum.HumanoidStateType.Running)
end

--------------------------
-- Noclip
--------------------------
local noclip = false
local noclipConn
local function setNoclip(state)
	local char = player.Character
	if not char then return end
	noclip = state
	if noclip then
		noclipConn = RunService.Heartbeat:Connect(function()
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end)
	else
		if noclipConn then noclipConn:Disconnect() end
	end
end

--------------------------
-- Teleport GUI
--------------------------
local tpGui = Instance.new("ScreenGui")
tpGui.Name = "TPMenu"
tpGui.Parent = game:GetService("CoreGui")
tpGui.Enabled = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 350)
frame.Position = UDim2.new(0, 20, 0.5, -175)
frame.BackgroundColor3 = Color3.fromRGB(40,40,40)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = tpGui

local corner = Instance.new("UICorner", frame)
corner.CornerRadius = UDim.new(0, 12)

local titleBar = Instance.new("TextLabel")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(25,25,25)
titleBar.Text = "📌 Teleport To Players"
titleBar.Font = Enum.Font.GothamBold
titleBar.TextSize = 16
titleBar.TextColor3 = Color3.new(1,1,1)
titleBar.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -10, 1, -45)
scroll.Position = UDim2.new(0, 5, 0, 40)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 6
scroll.BackgroundTransparency = 1
scroll.Parent = frame

local listLayout = Instance.new("UIListLayout", scroll)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0,5)

local function teleportTo(plr)
	if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and 
	   plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
		player.Character.HumanoidRootPart.CFrame = 
			plr.Character.HumanoidRootPart.CFrame + Vector3.new(3,0,0)
	end
end

local function refreshList()
	for _, c in ipairs(scroll:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -5, 0, 35)
			btn.Text = "⏩ " .. plr.Name
			btn.Font = Enum.Font.Gotham
			btn.TextSize = 14
			btn.BackgroundColor3 = Color3.fromRGB(60,60,60)
			btn.TextColor3 = Color3.new(1,1,1)
			btn.Parent = scroll
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

			btn.MouseButton1Click:Connect(function()
				teleportTo(plr)
				tpGui.Enabled = false
			end)
		end
	end
	scroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
end
Players.PlayerAdded:Connect(refreshList)
Players.PlayerRemoving:Connect(refreshList)
refreshList()

--------------------------
-- Grab Tool GUI
--------------------------
local grabGui = Instance.new("ScreenGui")
grabGui.Name = "GrabToolMenu"
grabGui.Parent = game:GetService("CoreGui")
grabGui.Enabled = false

local grabFrame = Instance.new("Frame")
grabFrame.Size = UDim2.new(0, 300, 0, 200)
grabFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
grabFrame.BackgroundColor3 = Color3.fromRGB(40,40,40)
grabFrame.BorderSizePixel = 0
grabFrame.Active = true
grabFrame.Draggable = true
grabFrame.Parent = grabGui
Instance.new("UICorner", grabFrame).CornerRadius = UDim.new(0, 12)

local gtitle = Instance.new("TextLabel", grabFrame)
gtitle.Size = UDim2.new(1, 0, 0, 35)
gtitle.BackgroundColor3 = Color3.fromRGB(25,25,25)
gtitle.Text = "🔧 Grab Tool (ReplicatedStorage Only!!"
gtitle.Font = Enum.Font.GothamBold
gtitle.TextSize = 16
gtitle.TextColor3 = Color3.new(1,1,1)

local folderBox = Instance.new("TextBox", grabFrame)
folderBox.Size = UDim2.new(1, -20, 0, 35)
folderBox.Position = UDim2.new(0, 10, 0, 50)
folderBox.PlaceholderText = "Nhập tên Folder"
folderBox.Font = Enum.Font.Gotham
folderBox.TextSize = 14
folderBox.TextColor3 = Color3.new(1,1,1)
folderBox.BackgroundColor3 = Color3.fromRGB(60,60,60)

local toolBox = Instance.new("TextBox", grabFrame)
toolBox.Size = UDim2.new(1, -20, 0, 35)
toolBox.Position = UDim2.new(0, 10, 0, 95)
toolBox.PlaceholderText = "Nhập tên Tool"
toolBox.Font = Enum.Font.Gotham
toolBox.TextSize = 14
toolBox.TextColor3 = Color3.new(1,1,1)
toolBox.BackgroundColor3 = Color3.fromRGB(60,60,60)

local okBtn = Instance.new("TextButton", grabFrame)
okBtn.Size = UDim2.new(0.5, -15, 0, 40)
okBtn.Position = UDim2.new(0.25, 0, 0, 145)
okBtn.Text = "✅ OK"
okBtn.Font = Enum.Font.GothamBold
okBtn.TextSize = 16
okBtn.TextColor3 = Color3.new(1,1,1)
okBtn.BackgroundColor3 = Color3.fromRGB(50,150,80)

okBtn.MouseButton1Click:Connect(function()
	local folderName = folderBox.Text
	local toolName = toolBox.Text
	if folderName ~= "" and toolName ~= "" then
		local folder = game.ReplicatedStorage:FindFirstChild(folderName)
		if folder and folder:FindFirstChild(toolName) then
			local tool = folder[toolName]:Clone()
			tool.Parent = player.Backpack
		else
			warn("❌ Không tìm thấy Tool hoặc Folder")
		end
	end
end)

--------------------------
-- Fly Settings GUI
--------------------------
local flyGui = Instance.new("ScreenGui")
flyGui.Name = "FlySettings"
flyGui.Parent = game:GetService("CoreGui")
flyGui.Enabled = false

local flyFrame = Instance.new("Frame")
flyFrame.Size = UDim2.new(0, 300, 0, 200)
flyFrame.Position = UDim2.new(0.5, -150, 0.5, -100)
flyFrame.BackgroundColor3 = Color3.fromRGB(40,40,40)
flyFrame.BorderSizePixel = 0
flyFrame.Active = true
flyFrame.Draggable = true
flyFrame.Parent = flyGui
Instance.new("UICorner", flyFrame).CornerRadius = UDim.new(0, 12)

local ftitle = Instance.new("TextLabel", flyFrame)
ftitle.Size = UDim2.new(1, 0, 0, 35)
ftitle.BackgroundColor3 = Color3.fromRGB(25,25,25)
ftitle.Text = "✈️ Fly Settings"
ftitle.Font = Enum.Font.GothamBold
ftitle.TextSize = 16
ftitle.TextColor3 = Color3.new(1,1,1)

local runBox = Instance.new("TextBox", flyFrame)
runBox.Size = UDim2.new(1, -20, 0, 35)
runBox.Position = UDim2.new(0, 10, 0, 50)
runBox.PlaceholderText = "Speed Base"
runBox.Text = tostring(BASE_SPEED)
runBox.Font = Enum.Font.Gotham
runBox.TextSize = 14
runBox.TextColor3 = Color3.new(1,1,1)
runBox.BackgroundColor3 = Color3.fromRGB(60,60,60)

local vertBox = Instance.new("TextBox", flyFrame)
vertBox.Size = UDim2.new(1, -20, 0, 35)
vertBox.Position = UDim2.new(0, 10, 0, 95)
vertBox.PlaceholderText = "Speed Fly Up/Down"
vertBox.Text = tostring(VERTICAL_SPEED)
vertBox.Font = Enum.Font.Gotham
vertBox.TextSize = 14
vertBox.TextColor3 = Color3.new(1,1,1)
vertBox.BackgroundColor3 = Color3.fromRGB(60,60,60)

local setBtn = Instance.new("TextButton", flyFrame)
setBtn.Size = UDim2.new(0.5, -15, 0, 40)
setBtn.Position = UDim2.new(0.25, 0, 0, 145)
setBtn.Text = "✅ OK"
setBtn.Font = Enum.Font.GothamBold
setBtn.TextSize = 16
setBtn.TextColor3 = Color3.new(1,1,1)
setBtn.BackgroundColor3 = Color3.fromRGB(50,150,80)

setBtn.MouseButton1Click:Connect(function()
	local runSpeed = tonumber(runBox.Text)
	local vertSpeed = tonumber(vertBox.Text)
	if runSpeed and runSpeed > 0 then BASE_SPEED = runSpeed end
	if vertSpeed and vertSpeed > 0 then VERTICAL_SPEED = vertSpeed end
end)

--------------------------
-- Main Menu GUI
--------------------------
local mainGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
mainGui.Name = "MainMenu"
mainGui.Enabled = false

local mframe = Instance.new("Frame", mainGui)
mframe.Size = UDim2.new(0, 220, 0, 220)
mframe.Position = UDim2.new(0.5, -110, 0.5, -110)
mframe.BackgroundColor3 = Color3.fromRGB(35,35,35)
mframe.BorderSizePixel = 0
mframe.Active = true
mframe.Draggable = true
Instance.new("UICorner", mframe).CornerRadius = UDim.new(0, 12)

local mtitle = Instance.new("TextLabel", mframe)
mtitle.Size = UDim2.new(1,0,0,40)
mtitle.BackgroundColor3 = Color3.fromRGB(25,25,25)
mtitle.Text = "DungDev Hub"
mtitle.Font = Enum.Font.GothamBold
mtitle.TextSize = 16
mtitle.TextColor3 = Color3.new(1,1,1)

local function makeBtn(txt, y, callback)
	local btn = Instance.new("TextButton", mframe)
	btn.Size = UDim2.new(1, -20, 0, 40)
	btn.Position = UDim2.new(0, 10, 0, y)
	btn.Text = txt
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.BackgroundColor3 = Color3.fromRGB(55,55,55)
	btn.TextColor3 = Color3.new(1,1,1)
	btn.AutoButtonColor = true
	btn.Active = true
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0,8)
	btn.MouseButton1Click:Connect(callback)
end

makeBtn("📌 Teleport GUI", 50, function()
	tpGui.Enabled = not tpGui.Enabled
	refreshList()
end)

makeBtn("🔧 Grab Tool GUI", 100, function()
	grabGui.Enabled = not grabGui.Enabled
end)

makeBtn("✈️ Fly Settings GUI", 150, function()
	flyGui.Enabled = not flyGui.Enabled
end)

--------------------------
-- Input
--------------------------
UIS.InputBegan:Connect(function(input,gp)
	if gp then return end
	down[input.KeyCode] = true

	if input.KeyCode == Enum.KeyCode.F then
		if flying then stopFly() else startFly() end
	elseif input.KeyCode == Enum.KeyCode.R then
		setNoclip(not noclip)
	elseif input.KeyCode == Enum.KeyCode.T then
		tpGui.Enabled = not tpGui.Enabled
		refreshList()
	elseif input.KeyCode == Enum.KeyCode.Y then
		grabGui.Enabled = not grabGui.Enabled
	elseif input.KeyCode == Enum.KeyCode.P then
		flyGui.Enabled = not flyGui.Enabled
	elseif input.KeyCode == Enum.KeyCode.M then
		mainGui.Enabled = not mainGui.Enabled
	elseif input.KeyCode == Enum.KeyCode.W then
		moveInput = Vector2.new(moveInput.X,1)
	elseif input.KeyCode == Enum.KeyCode.S then
		moveInput = Vector2.new(moveInput.X,-1)
	elseif input.KeyCode == Enum.KeyCode.A then
		moveInput = Vector2.new(-1, moveInput.Y)
	elseif input.KeyCode == Enum.KeyCode.D then
		moveInput = Vector2.new(1, moveInput.Y)
	elseif input.KeyCode == Enum.KeyCode.E then
		ascend = 1
	elseif input.KeyCode == Enum.KeyCode.Q then
		ascend = -1
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		boost = true
	end
end)

UIS.InputEnded:Connect(function(input,gp)
	if gp then return end
	down[input.KeyCode] = nil
	if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.S then
		local y = (down[Enum.KeyCode.W] and 1) or (down[Enum.KeyCode.S] and -1) or 0
		moveInput = Vector2.new(moveInput.X,y)
	elseif input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.D then
		local x = (down[Enum.KeyCode.D] and 1) or (down[Enum.KeyCode.A] and -1) or 0
		moveInput = Vector2.new(x, moveInput.Y)
		elseif input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.Q then
		local a = (down[Enum.KeyCode.E] and 1) or (down[Enum.KeyCode.Q] and -1) or 0
		ascend = a
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		boost = false
	end
end)
