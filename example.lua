local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local lockinsense = loadstring(game:HttpGet("https://raw.githubusercontent.com/Argonwin/library.lua/main/library.lua"))()

local ui = lockinsense:Init({
	Title = "LockinSense",
	Subtitle = "Based of winhvh",
	Tag = "[CONSOLE]",
	Folder = "LockinSenseSettings",
	Theme = "agent",
	Credit = "created by hxdwp",
	Keybind = Enum.KeyCode.RightControl,
	Descriptions = {
		help = "- all cmds",
		clear = "- wipe console",
		settings = "- cfg & shit",
		themes = "- themes",
		theme = "- change theme",
		savetheme = "- ur theme",
		players = "- lobby list",
		list_cfg = "- saved cfgs",
		save = "- save cfg",
		load = "- load cfg",
		del = "- delete cfg",
		mascot = "- bg / attached / corner / alpha",
		unload = "- kill ui",
		custom_cmd = "- script cmd",
		theme_current = "on: ",
		theme_switch = "- swap theme",
		savetheme_desc = "- save default",
		save_cfg = "- write cfg",
		load_cfg = "- read cfg",
		del_cfg = "- delete cfg",
		list_cfg_desc = "- list cfgs",
		mascot_desc = "- toggle / mode / reset",
		credits_desc = "- ",
		theme_active = "- current",
		theme_item = "- theme",
		player_you = "- u",
		player_other = "- guy",
		config_item = "- cfg",
		cleared_log = "Log cleared.",
	},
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

ui:RegisterCommand("speed", "- go fast", function(args, api)
	local hum = getHumanoid()
	if not hum then return api:Log("No humanoid found.", "Accent") end
	local v = tonumber(args[2]) or 16
	hum.WalkSpeed = v
	api:Log("WalkSpeed -> " .. v, "TextMain")
end)

ui:RegisterCommand("jump", "- hop higher", function(args, api)
	local hum = getHumanoid()
	if not hum then return api:Log("No humanoid found.", "Accent") end
	local v = tonumber(args[2]) or 50
	hum.UseJumpPower = true
	hum.JumpPower = v
	api:Log("JumpPower -> " .. v, "TextMain")
end)

ui:RegisterCommand("tp", "- slide to player", function(args, api)
	local q = args[2]
	if not q then return api:Log("Usage: >tp <player>", "Accent") end
	local target = findPlayer(q)
	if not target then return api:Log("Player not found: " .. q, "Accent") end
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local tRoot = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot or not tRoot then return api:Log("Missing HumanoidRootPart.", "Accent") end
	myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
	api:Log("Teleported to " .. target.Name, "TextMain")
end)

ui:RegisterCleanup(function()
	local hum = getHumanoid()
	if hum then hum.WalkSpeed = 16; hum.JumpPower = 50 end
end)
