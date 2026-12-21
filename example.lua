local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local lockinsense = loadstring(game:HttpGet("https://raw.githubusercontent.com/Argonwin/library.lua/main/library.lua"))()

local ui = lockinsense:Init({
	Title = "LockinSense",
	Subtitle = "Based of winhvh",
	Tag = "[CONSOLE]",
	Folder = "LockinSenseSettings",
	Theme = "agent",
	Keybind = Enum.KeyCode.RightControl,
})

local function getHumanoid()
	local char = LocalPlayer and LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function findPlayer(query)
	query = string.lower(tostring(query or ""))
	if query == "" then return nil end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and (string.lower(plr.Name) == query or string.lower(plr.DisplayName) == query) then
			return plr
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and (string.find(string.lower(plr.Name), query, 1, true) or string.find(string.lower(plr.DisplayName), query, 1, true)) then
			return plr
		end
	end
end

ui.Commands.speed = function(args, api)
	local hum = getHumanoid()
	if not hum then return api:Log("No humanoid found.", Color3.fromRGB(185, 55, 55)) end
	local v = tonumber(args[2]) or 16
	hum.WalkSpeed = v
	api:Log("WalkSpeed -> " .. v)
end

ui.Commands.jump = function(args, api)
	local hum = getHumanoid()
	if not hum then return api:Log("No humanoid found.", Color3.fromRGB(185, 55, 55)) end
	local v = tonumber(args[2]) or 50
	hum.UseJumpPower = true
	hum.JumpPower = v
	api:Log("JumpPower -> " .. v)
end

ui.Commands.tp = function(args, api)
	local q = args[2]
	if not q then return api:Log("Usage: >tp <player>", Color3.fromRGB(185, 55, 55)) end
	local target = findPlayer(q)
	if not target then return api:Log("Player not found: " .. q, Color3.fromRGB(185, 55, 55)) end
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local tRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot or not tRoot then return api:Log("Missing HumanoidRootPart.", Color3.fromRGB(185, 55, 55)) end
	myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
	api:Log("Teleported to " .. target.Name)
end

ui:RegisterCleanup(function()
	local hum = getHumanoid()
	if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
end)
