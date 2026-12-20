local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local UserInputService = game:GetService('UserInputService')
local Workspace = game:GetService('Workspace')

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local LockinSense = loadstring(game:HttpGet('https://raw.githubusercontent.com/Argonwin/library.lua/main/library.lua'))()

local ui = LockinSense:Init({
	Mode = 'both',
	Theme = 'crimson',
	Title = 'Winhvh',
})

-- Shared feature state (all registered for full cleanup on Unload)
local State = {
	EspEnabled = false,
	AimbotEnabled = false,
	FlyEnabled = false,
	FlySpeed = 60,
	Smoothness = 25,
	Unloaded = false,
}

-- =========================================================
-- 1. ACTUAL ESP (BillboardGui + Highlight, auto-cleaned)
-- =========================================================
local EspObjects = {}

local function clearPlayerEsp(plr)
	local entry = EspObjects[plr]
	if not entry then return end
	if entry.Highlight and entry.Highlight.Parent then pcall(function() entry.Highlight:Destroy() end) end
	if entry.Billboard and entry.Billboard.Parent then pcall(function() entry.Billboard:Destroy() end) end
	EspObjects[plr] = nil
end

local function applyPlayerEsp(plr)
	if plr == LocalPlayer or not State.EspEnabled or State.Unloaded then return end
	local char = plr.Character
	local root = char and char:FindFirstChild('HumanoidRootPart')
	local head = char and char:FindFirstChild('Head')
	if not char or not root or not head then return end

	clearPlayerEsp(plr)

	local hl = Instance.new('Highlight')
	hl.Name = 'LockinSense_ESP_HL'
	hl.Adornee = char
	hl.FillColor = Color3.fromRGB(185, 55, 55)
	hl.OutlineColor = Color3.fromRGB(255, 255, 255)
	hl.FillTransparency = 0.65
	hl.OutlineTransparency = 0.1
	hl.Parent = char

	local bb = Instance.new('BillboardGui')
	bb.Name = 'LockinSense_ESP_Tag'
	bb.Adornee = head
	bb.Size = UDim2.fromOffset(140, 22)
	bb.StudsOffset = Vector3.new(0, 2.2, 0)
	bb.AlwaysOnTop = true
	bb.Parent = head

	local lbl = Instance.new('TextLabel')
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = plr.Name
	lbl.TextColor3 = Color3.fromRGB(255, 235, 235)
	lbl.TextStrokeTransparency = 0.2
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 13
	lbl.Parent = bb

	EspObjects[plr] = { Highlight = hl, Billboard = bb, Label = lbl }
end

local function refreshAllEsp()
	for plr in pairs(EspObjects) do
		if not State.EspEnabled or State.Unloaded then
			clearPlayerEsp(plr)
		end
	end
	if not State.EspEnabled or State.Unloaded then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		applyPlayerEsp(plr)
	end
end

ui:RegisterConnection(Players.PlayerAdded:Connect(function(plr)
	ui:RegisterConnection(plr.CharacterAdded:Connect(function()
		task.wait(0.25)
		applyPlayerEsp(plr)
	end))
end))

ui:RegisterConnection(Players.PlayerRemoving:Connect(function(plr)
	clearPlayerEsp(plr)
end))

-- =========================================================
-- 2. EXAMPLE AIMBOT (Camera lerp to closest head near cursor)
-- =========================================================
local function getClosestTarget()
	if not Camera then return nil end
	local mousePos = UserInputService:GetMouseLocation()
	local bestPart, bestDist = nil, 220

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass('Humanoid')
			local head = plr.Character:FindFirstChild('Head')
			if hum and hum.Health > 0 and head then
				local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
				if onScreen and screenPos.Z > 0 then
					local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
					if dist < bestDist then
						bestDist = dist
						bestPart = head
					end
				end
			end
		end
	end
	return bestPart
end

-- =========================================================
-- 3. EXAMPLE FLY (BodyVelocity / LinearVelocity test)
-- =========================================================
local FlyBodyVel = nil
local function stopFly()
	if FlyBodyVel then
		pcall(function() FlyBodyVel:Destroy() end)
		FlyBodyVel = nil
	end
end

-- Single throttled heartbeat loop for ESP distance updates + Aimbot + Fly
local lastEspUpdate = 0
ui:RegisterConnection(RunService.Heartbeat:Connect(function(dt)
	if State.Unloaded then return end

	if State.EspEnabled and (os.clock() - lastEspUpdate) >= 0.25 then
		lastEspUpdate = os.clock()
		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local entry = EspObjects[plr]
				if not entry or not entry.Highlight or not entry.Highlight.Parent then
					applyPlayerEsp(plr)
					entry = EspObjects[plr]
				end
				if entry and entry.Label and myRoot and plr.Character then
					local root = plr.Character:FindFirstChild('HumanoidRootPart')
					local hum = plr.Character:FindFirstChildOfClass('Humanoid')
					if root and hum then
						local dist = math.floor((root.Position - myRoot.Position).Magnitude)
						entry.Label.Text = string.format('%s [%dm] %dHP', plr.Name, dist, math.floor(hum.Health))
					end
				end
			end
		end
	end

	if State.AimbotEnabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) and Camera then
		local target = getClosestTarget()
		if target then
			local alpha = math.clamp(1 - (State.Smoothness / 110), 0.05, 0.85)
			local goal = CFrame.lookAt(Camera.CFrame.Position, target.Position)
			Camera.CFrame = Camera.CFrame:Lerp(goal, alpha)
		end
	end

	if State.FlyEnabled then
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild('HumanoidRootPart')
		if root and Camera then
			if not FlyBodyVel or not FlyBodyVel.Parent then
				FlyBodyVel = Instance.new('BodyVelocity')
				FlyBodyVel.Name = 'LockinSense_FlyVel'
				FlyBodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				FlyBodyVel.Parent = root
			end
			local dir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
			FlyBodyVel.Velocity = dir.Magnitude > 0 and (dir.Unit * State.FlySpeed) or Vector3.zero
		end
	else
		stopFly()
	end
end))

-- Register full teardown hook so Unload removes ESP, Fly, and flags
ui:RegisterCleanup(function()
	State.Unloaded = true
	State.EspEnabled = false
	State.AimbotEnabled = false
	State.FlyEnabled = false
	stopFly()
	for plr in pairs(EspObjects) do
		clearPlayerEsp(plr)
	end
	print('[LockinSense] Unloaded ESP, Aimbot, Fly, connections, and UI.')
end)

-- =========================================================
-- 4. LINORIA UI + CONSOLE COMMANDS
-- =========================================================
local Tabs = {
	Main = ui.Window:AddTab('Main'),
	Settings = ui.Window:AddTab('Settings'),
}

local Left = Tabs.Main:AddLeftGroupbox('Combat & Visuals')
Left:AddToggle('EspToggle', {
	Text = 'Player ESP',
	Default = false,
	Callback = function(v)
		State.EspEnabled = v
		refreshAllEsp()
		ui:Log('ESP -> ' .. tostring(v))
	end,
})
Left:AddToggle('AimbotToggle', {
	Text = 'Aimbot (RMB)',
	Default = false,
	Callback = function(v)
		State.AimbotEnabled = v
		ui:Log('Aimbot -> ' .. tostring(v))
	end,
})
Left:AddSlider('SmoothSlider', {
	Text = 'Smoothing',
	Default = 25,
	Min = 0,
	Max = 100,
	Rounding = 0,
	Callback = function(v) State.Smoothness = v end,
})

local Right = Tabs.Main:AddRightGroupbox('Movement')
Right:AddToggle('FlyToggle', {
	Text = 'Fly (WASD/Space/Ctrl)',
	Default = false,
	Callback = function(v)
		State.FlyEnabled = v
		if not v then stopFly() end
		ui:Log('Fly -> ' .. tostring(v))
	end,
})
Right:AddSlider('FlySpeedSlider', {
	Text = 'Fly Speed',
	Default = 60,
	Min = 16,
	Max = 200,
	Rounding = 0,
	Callback = function(v) State.FlySpeed = v end,
})

ui.ThemeManager:ApplyToTab(Tabs.Settings)
ui.SaveManager:BuildConfigSection(Tabs.Settings)

local MenuGb = Tabs.Settings:AddLeftGroupbox('Menu Keybind')
MenuGb:AddLabel('Menu Keybind'):AddKeyPicker('MenuKeybind', {
	Default = 'RightControl',
	NoUI = true,
	Text = 'Menu keybind',
	ChangedCallback = function(newKey)
		if typeof(newKey) == 'EnumItem' and newKey.EnumType == Enum.KeyCode then
			ui:SetMenuKeybind(newKey)
			ui:Log('Menu keybind -> ' .. newKey.Name)
		end
	end,
})
MenuGb:AddDropdown('MenuKeybindTarget', {
	Text = 'Keybind Mode',
	Values = { 'active', 'console', 'linoria', 'both' },
	Default = 'active',
	Callback = function(v)
		ui:SetMenuKeybindTarget(v)
		ui:Log('Keybind target -> ' .. tostring(v))
	end,
})
MenuGb:AddSlider('MobileUIScale', {
	Text = 'UI Scale %',
	Default = 0,
	Min = 0,
	Max = 100,
	Rounding = 0,
	Suffix = '% (0=auto)',
	Callback = function(v)
		if v <= 0 then
			ui:SetUIScale('auto')
		else
			ui:SetUIScale(v / 100)
		end
	end,
})

-- Optional console shortcuts to test toggles quickly
ui.Commands.esp = function(_, api)
	if Toggles.EspToggle then Toggles.EspToggle:SetValue(not Toggles.EspToggle.Value) end
	api:Log('Toggled ESP -> ' .. tostring(State.EspEnabled))
end
ui.Commands.aim = function(_, api)
	if Toggles.AimbotToggle then Toggles.AimbotToggle:SetValue(not Toggles.AimbotToggle.Value) end
	api:Log('Toggled Aimbot -> ' .. tostring(State.AimbotEnabled))
end
ui.Commands.fly = function(_, api)
	if Toggles.FlyToggle then Toggles.FlyToggle:SetValue(not Toggles.FlyToggle.Value) end
	api:Log('Toggled Fly -> ' .. tostring(State.FlyEnabled))
end
