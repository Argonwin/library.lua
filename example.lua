local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Argonwin/library.lua/main/library.lua"))()

local UI = Library:Init({
	Folder = "LockinSenseSettings",
	Name = "LockinSenseUI",
	Title = "Winhvh",
	Tag = "LockinSense [CONSOLE]",
	Subtitle = "Winhvh universal console",
	Credit = "created by hxdwp",
	Theme = "agent",
	Keybind = Enum.KeyCode.RightControl,
})

local Credits = { "LockinSense", "created by hxdwp" }

local function printSettings(api)
	api:LogRows({
		{ "theme",         "current: " .. api.CurrentTheme, true },
		{ ">theme <name>", "- switch active theme" },
		{ ">savetheme",    "- save current default theme" },
		{ ">save <cfg>",   "- save config file" },
		{ ">load <cfg>",   "- load config file" },
		{ ">del <cfg>",    "- delete config file" },
		{ ">list cfg",     "- list saved configs" },
		{ ">mascot",       "- toggle / mode / alpha / reset mascot" },
		{ ">credits",      "- " .. table.concat(Credits, " | ") },
	}, 0.04)
end

UI:OnSettingsDock(printSettings)

UI:SetHelpRows({
	{ ">help",         "- Show this command list", true },
	{ ">clear",        "- Clear console output", true },
	{ ">settings",     "- Show console settings & cfg", true },
	{ ">themes",       "- List all 12 themes", true },
	{ ">theme <name>", "- Switch active theme", true },
	{ ">savetheme",    "- Save default theme", true },
	{ ">players",      "- List all players in server", true },
	{ ">list cfg",     "- List saved configs", true },
	{ ">save <cfg>",   "- Save config", true },
	{ ">load <cfg>",   "- Load config", true },
	{ ">del <cfg>",    "- Delete config", true },
	{ ">mascot",       "- background / attached / corner / alpha", true },
	{ ">unload",       "- Unload console & cleanup", true },
})

UI:RegisterCommand("help", "Show command list", function(_, api)
	local rows = {}
	for _, r in ipairs(api:GetHelpRows()) do table.insert(rows, r) end
	local custom = {}
	for name in pairs(api.Commands) do
		if name ~= "list cfg" then table.insert(custom, name) end
	end
	table.sort(custom)
	for _, name in ipairs(custom) do
		local desc = api.CommandDescriptions[name]
		if desc then
			table.insert(rows, { ">" .. name, "- " .. desc, true })
		end
	end
	api:LogRows(rows, 0.04)
end)

UI:RegisterCommand("clear", "Clear console output", function(_, api)
	api:ClearOutput()
	api:Log("Log cleared.", "TextMain")
end)

UI:RegisterCommand("settings", "Show console settings & cfg", function(_, api)
	printSettings(api)
end)

UI:RegisterCommand("credits", "Show credits", function(_, api)
	api:Log(table.concat(Credits, " | "), "TextMain")
end)

UI:RegisterCommand("themes", "List all 12 themes", function(_, api)
	local names = {}
	for k in pairs(Library.Themes) do table.insert(names, k) end
	table.sort(names)
	local rows = {}
	for _, tName in ipairs(names) do
		local active = tName == api.CurrentTheme
		table.insert(rows, { tName, active and "- active" or "- theme", active })
	end
	api:LogRows(rows, 0.035)
end)

UI:RegisterCommand("theme", "Switch active theme", function(parts, api)
	if not parts[2] then return end
	api:Log(api:SetTheme(parts[2], false) and ("Theme -> " .. parts[2]) or ("Unknown theme: " .. parts[2]), "Accent")
end)

UI:RegisterCommand("savetheme", "Save default theme", function(parts, api)
	local target = parts[2] or api.CurrentTheme
	api:Log(api:SetTheme(target, true) and ("Saved default theme: " .. api.CurrentTheme) or ("Unknown theme: " .. target), "Accent")
end)

UI:RegisterCommand("players", "List all players in server", function(_, api)
	local rows = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		local isSelf = plr == Players.LocalPlayer
		table.insert(rows, { plr.Name, plr.DisplayName .. (isSelf and " - you" or " - player"), isSelf })
	end
	api:LogRows(rows, 0.04)
end)

UI:RegisterCommand("list cfg", "List saved configs", function(_, api)
	local cfgs = api:ListConfigs()
	if #cfgs == 0 then
		api:Log("No saved configs.", "TextDim")
	else
		local rows = {}
		for _, c in ipairs(cfgs) do table.insert(rows, { c, "- config", false }) end
		api:LogRows(rows, 0.04)
	end
end)

UI:RegisterCommand("save", "Save config", function(_, api, trimmed)
	local name = trimmed:match("^%S+%s+(.+)$")
	local ok, err = api:SaveConfig(name)
	api:Log(ok and "Config saved." or ("Save failed: " .. tostring(err)), ok and "TextMain" or "Accent")
end)

UI:RegisterCommand("load", "Load config", function(_, api, trimmed)
	local name = trimmed:match("^%S+%s+(.+)$")
	local ok, err = api:LoadConfig(name)
	api:Log(ok and "Config loaded." or ("Load failed: " .. tostring(err)), ok and "TextMain" or "Accent")
end)

UI:RegisterCommand("del", "Delete config", function(_, api, trimmed)
	local name = trimmed:match("^%S+%s+(.+)$")
	local ok, err = api:DeleteConfig(name)
	api:Log(ok and "Config deleted." or ("Delete failed: " .. tostring(err)), ok and "TextMain" or "Accent")
end)

UI:RegisterCommand("mascot", "background / attached / corner / alpha", function(parts, api)
	local sub = parts[2]
	local st = api:GetMascotState()
	if sub == "off" then
		api:Log(api:SetMascotEnabled(false) and "Mascot hidden." or "Owner locked.", "Accent")
	elseif sub == "on" then
		api:Log(api:SetMascotEnabled(true) and "Mascot shown." or "Owner locked.", "Accent")
	elseif sub == "mode" and (parts[3] == "background" or parts[3] == "attached" or parts[3] == "corner") then
		api:Log(api:SetMascotMode(parts[3]) and ("Mascot mode -> " .. parts[3]) or "Owner locked.", "Accent")
	elseif sub == "alpha" and parts[3] then
		api:Log(api:SetMascotAlpha(parts[3]) and ("Mascot alpha -> " .. tostring(parts[3])) or "Owner locked.", "Accent")
	elseif sub == "reset" then
		api:Log(api:ResetMascot() and "Mascot position reset." or "Owner locked.", "TextMain")
	else
		api:Log(api:SetMascotEnabled(not st.enabled) and ("Mascot -> " .. tostring(not st.enabled)) or "Owner locked.", "Accent")
	end
end)

UI:RegisterCommand("unload", "Unload console & cleanup", function(_, api)
	api:UnloadAll()
end)

UI:RegisterCommand("ping", "Test console response", function(_, api)
	api:Log("pong", "TextMain")
end)

pcall(function()
	local chatWindow = TextChatService:FindFirstChild("ChatWindowConfiguration") or TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	if chatWindow then chatWindow.Enabled = true end
	local conn = TextChatService.MessageReceived:Connect(function(msg)
		if UI.Unloaded then return end
		local src = msg.TextSource and msg.TextSource.Name or "System"
		UI:Log(string.format("[Chat] %s: %s", src, tostring(msg.Text)), "Accent")
	end)
	UI:RegisterConnection(conn)
end)
