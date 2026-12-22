local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local ContentProvider = game:GetService("ContentProvider")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local DefaultUser = LocalPlayer and LocalPlayer.Name or "worldwarrior10"

local OwnerLock = {
	UserIds = {
		[LocalPlayer and LocalPlayer.UserId or 0] = true,
	},
	Usernames = {
		[string.lower(DefaultUser)] = true,
		["gosnwza"] = true,
		["ue8tx"] = true,
	},
	MascotAssetId = "rbxassetid://128871492096706",
	CornerAnchor = Vector2.new(0, 1),
	CornerPosition = UDim2.new(0, 18, 1, -18),
	CornerSize = UDim2.fromOffset(260, 340),
	MascotTransparency = 0.04,
	MascotEnabled = true,
}

local function isOwner()
	if LocalPlayer then
		if OwnerLock.UserIds[LocalPlayer.UserId] then
			return true
		end
		if LocalPlayer.Name and OwnerLock.Usernames[string.lower(LocalPlayer.Name)] then
			return true
		end
	end
	return false
end

local function getParentGui()
	local ok, g = pcall(function() return (gethui and gethui()) or CoreGui end)
	if ok and g then return g end
	if LocalPlayer then
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pg then return pg end
	end
	return CoreGui
end

local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging, dragInput, dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true; dragStart = input.Position; startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local d = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local Themes = {
	agent      = { BgDark = Color3.fromRGB(14, 9, 10),   Header = Color3.fromRGB(20, 12, 13), Border = Color3.fromRGB(76, 36, 40), Accent = Color3.fromRGB(215, 58, 66),  Glow = Color3.fromRGB(255, 86, 98),  TextMain = Color3.fromRGB(240, 236, 236), TextDim = Color3.fromRGB(165, 148, 150), TextMuted = Color3.fromRGB(110, 96, 98),   GradA = Color3.fromRGB(12, 8, 9),   GradB = Color3.fromRGB(68, 16, 22) },
	obsidian   = { BgDark = Color3.fromRGB(13, 14, 19),  Header = Color3.fromRGB(19, 21, 28), Border = Color3.fromRGB(58, 66, 92), Accent = Color3.fromRGB(126, 152, 240), Glow = Color3.fromRGB(166, 192, 255), TextMain = Color3.fromRGB(238, 240, 246), TextDim = Color3.fromRGB(154, 160, 178), TextMuted = Color3.fromRGB(102, 108, 126), GradA = Color3.fromRGB(11, 12, 16),  GradB = Color3.fromRGB(36, 44, 74) },
	emerald    = { BgDark = Color3.fromRGB(10, 16, 13),  Header = Color3.fromRGB(15, 23, 19), Border = Color3.fromRGB(44, 78, 60), Accent = Color3.fromRGB(58, 208, 132),  Glow = Color3.fromRGB(106, 242, 170), TextMain = Color3.fromRGB(234, 242, 238), TextDim = Color3.fromRGB(146, 168, 156), TextMuted = Color3.fromRGB(92, 114, 104),  GradA = Color3.fromRGB(9, 14, 11),   GradB = Color3.fromRGB(20, 58, 42) },
	amethyst   = { BgDark = Color3.fromRGB(14, 11, 21),  Header = Color3.fromRGB(20, 16, 29), Border = Color3.fromRGB(70, 50, 96), Accent = Color3.fromRGB(172, 114, 242), Glow = Color3.fromRGB(210, 162, 255), TextMain = Color3.fromRGB(240, 234, 248), TextDim = Color3.fromRGB(158, 148, 178), TextMuted = Color3.fromRGB(106, 98, 126), GradA = Color3.fromRGB(12, 10, 18),  GradB = Color3.fromRGB(48, 28, 76) },
	amber      = { BgDark = Color3.fromRGB(18, 13, 9),   Header = Color3.fromRGB(25, 19, 13), Border = Color3.fromRGB(82, 58, 36), Accent = Color3.fromRGB(236, 162, 54),  Glow = Color3.fromRGB(255, 198, 98),  TextMain = Color3.fromRGB(244, 238, 228), TextDim = Color3.fromRGB(172, 158, 138), TextMuted = Color3.fromRGB(116, 104, 88),  GradA = Color3.fromRGB(14, 11, 8),   GradB = Color3.fromRGB(64, 42, 18) },
	nord       = { BgDark = Color3.fromRGB(16, 21, 28),  Header = Color3.fromRGB(22, 28, 37), Border = Color3.fromRGB(62, 78, 100), Accent = Color3.fromRGB(136, 196, 214), Glow = Color3.fromRGB(178, 232, 248), TextMain = Color3.fromRGB(236, 240, 246), TextDim = Color3.fromRGB(158, 172, 190), TextMuted = Color3.fromRGB(106, 120, 140), GradA = Color3.fromRGB(14, 18, 24),  GradB = Color3.fromRGB(38, 56, 76) },
	rose       = { BgDark = Color3.fromRGB(18, 11, 15),  Header = Color3.fromRGB(25, 16, 21), Border = Color3.fromRGB(84, 48, 64), Accent = Color3.fromRGB(236, 104, 146), Glow = Color3.fromRGB(255, 152, 188), TextMain = Color3.fromRGB(244, 234, 238), TextDim = Color3.fromRGB(170, 146, 158), TextMuted = Color3.fromRGB(116, 96, 108),  GradA = Color3.fromRGB(15, 10, 13),  GradB = Color3.fromRGB(66, 26, 44) },
	cyber      = { BgDark = Color3.fromRGB(10, 15, 20),  Header = Color3.fromRGB(15, 21, 27), Border = Color3.fromRGB(46, 78, 94), Accent = Color3.fromRGB(52, 216, 232),  Glow = Color3.fromRGB(112, 246, 255), TextMain = Color3.fromRGB(234, 244, 246), TextDim = Color3.fromRGB(144, 166, 174), TextMuted = Color3.fromRGB(90, 112, 122),  GradA = Color3.fromRGB(9, 13, 17),   GradB = Color3.fromRGB(18, 54, 68) },
	monochrome = { BgDark = Color3.fromRGB(14, 14, 15),  Header = Color3.fromRGB(20, 20, 22), Border = Color3.fromRGB(68, 68, 74), Accent = Color3.fromRGB(224, 224, 230), Glow = Color3.fromRGB(255, 255, 255), TextMain = Color3.fromRGB(242, 242, 246), TextDim = Color3.fromRGB(162, 162, 170), TextMuted = Color3.fromRGB(106, 106, 114), GradA = Color3.fromRGB(12, 12, 13),  GradB = Color3.fromRGB(46, 46, 52) },
	matcha     = { BgDark = Color3.fromRGB(15, 18, 12),  Header = Color3.fromRGB(21, 25, 17), Border = Color3.fromRGB(64, 78, 54), Accent = Color3.fromRGB(156, 204, 110), Glow = Color3.fromRGB(198, 240, 152), TextMain = Color3.fromRGB(238, 242, 232), TextDim = Color3.fromRGB(158, 170, 146), TextMuted = Color3.fromRGB(106, 118, 98),  GradA = Color3.fromRGB(13, 15, 11),  GradB = Color3.fromRGB(42, 56, 34) },
	bloodmoon  = { BgDark = Color3.fromRGB(12, 8, 9),    Header = Color3.fromRGB(19, 11, 13), Border = Color3.fromRGB(92, 34, 44), Accent = Color3.fromRGB(234, 48, 72),  Glow = Color3.fromRGB(255, 92, 114),  TextMain = Color3.fromRGB(244, 232, 234), TextDim = Color3.fromRGB(168, 138, 144), TextMuted = Color3.fromRGB(112, 88, 94),   GradA = Color3.fromRGB(10, 7, 8),    GradB = Color3.fromRGB(74, 14, 24) },
	graphite   = { BgDark = Color3.fromRGB(14, 14, 15),  Header = Color3.fromRGB(20, 20, 22), Border = Color3.fromRGB(68, 68, 74), Accent = Color3.fromRGB(224, 224, 230), Glow = Color3.fromRGB(255, 255, 255), TextMain = Color3.fromRGB(242, 242, 246), TextDim = Color3.fromRGB(162, 162, 170), TextMuted = Color3.fromRGB(106, 106, 114), GradA = Color3.fromRGB(12, 12, 13),  GradB = Color3.fromRGB(46, 46, 52) },
}

local LucideIcons = {
	console  = { id = "rbxassetid://88042709413462",  fallbackId = "rbxassetid://3926305904", offset = Vector2.new(964, 324), size = Vector2.new(36, 36) },
	settings = { id = "rbxassetid://121124625180976", fallbackId = "rbxassetid://3926305904", offset = Vector2.new(116, 124), size = Vector2.new(36, 36) },
	unload   = { id = "rbxassetid://139209471788179", fallbackId = "rbxassetid://3926305904", offset = Vector2.new(924, 724), size = Vector2.new(36, 36) },
}

local DefaultDescriptions = {
	help = "- Show this command list",
	clear = "- Clear console output",
	settings = "- Show console settings & cfg",
	themes = "- List all 12 themes",
	theme = "- Switch active theme",
	savetheme = "- Save default theme",
	players = "- List all players in server",
	list_cfg = "- List saved configs",
	save = "- Save config",
	load = "- Load config",
	del = "- Delete config",
	mascot = "- Toggle corner mascot",
	debugimg = "- Check icon & mascot load state",
	unload = "- Unload console & cleanup",
	custom_cmd = "- Custom script command",
	theme_current = "current: ",
	theme_switch = "- switch active theme",
	savetheme_desc = "- save current default theme",
	save_cfg = "- save config file",
	load_cfg = "- load config file",
	del_cfg = "- delete config file",
	list_cfg_desc = "- list saved configs",
	mascot_desc = "- toggle corner mascot",
	credits_desc = "- ",
	theme_active = "- active",
	theme_item = "- theme",
	player_you = "- you",
	player_other = "- player",
	config_item = "- cfg",
	cleared_log = "Log cleared.",
}

local lockinsense = { Version = "v11-console", Themes = Themes, LucideIcons = LucideIcons }

function lockinsense:GetThemes()
	local names = {}
	for k in pairs(self.Themes) do table.insert(names, k) end
	table.sort(names)
	return names
end

function lockinsense:Init(opts)
	opts = opts or {}
	local folder = opts.Folder or "LockinSenseSettings"
	local username = opts.Username or DefaultUser
	local guiName = opts.Name or "LockinSenseUI"
	local parent = getParentGui()
	if parent:FindFirstChild(guiName) then pcall(function() parent[guiName]:Destroy() end) end

	local Descriptions = {}
	for k, v in pairs(DefaultDescriptions) do Descriptions[k] = v end
	if type(opts.Descriptions) == "table" then
		for k, v in pairs(opts.Descriptions) do Descriptions[k] = tostring(v) end
	end

	local function ensureFolders()
		if not makefolder or not isfolder then return end
		for _, p in ipairs({ folder, folder .. "/configs", folder .. "/themes" }) do
			if not isfolder(p) then pcall(makefolder, p) end
		end
	end
	ensureFolders()

	local themeName = string.lower(tostring(opts.Theme or "agent"))
	if isfile and readfile then
		local ok, saved = pcall(readfile, folder .. "/themes/default.txt")
		if ok and saved then
			saved = string.lower(saved:gsub("^%s+", ""):gsub("%s+$", ""))
			if Themes[saved] then themeName = saved end
		end
	end
	local Colors = Themes[themeName] or Themes.agent
	themeName = Themes[themeName] and themeName or "agent"

	local bindings = {}
	local rowBindings = {}
	local logBindings = {}
	local function bind(inst, prop, key)
		table.insert(bindings, { inst = inst, prop = prop, key = key })
		pcall(function() inst[prop] = Colors[key] end)
		return inst
	end

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = guiName
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = parent

	local UIScale = Instance.new("UIScale")
	UIScale.Name = "LockinSense_Scale"
	UIScale.Parent = ScreenGui
	local function updateScale()
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local minDim = math.min(vp.X, vp.Y)
		UIScale.Scale = (vp.X < 650 or minDim < 460) and math.clamp(math.min(vp.X / 580, vp.Y / 430), 0.62, 1) or 1
	end
	updateScale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end

	local ConsolePill = Instance.new("TextButton")
	ConsolePill.Name = "ConsolePill"
	ConsolePill.Size = UDim2.fromOffset(82, 22)
	ConsolePill.Position = UDim2.new(0.5, 0, 0, -24)
	ConsolePill.AnchorPoint = Vector2.new(0.5, 0)
	ConsolePill.BackgroundTransparency = 1
	ConsolePill.TextTransparency = 1
	ConsolePill.BorderSizePixel = 0
	ConsolePill.Text = "Console"
	ConsolePill.Font = Enum.Font.GothamMedium
	ConsolePill.TextSize = 10
	ConsolePill.Visible = false
	ConsolePill.ZIndex = 25
	ConsolePill.Parent = ScreenGui
	bind(ConsolePill, "BackgroundColor3", "Header")
	bind(ConsolePill, "TextColor3", "TextMain")
	local PillStroke = Instance.new("UIStroke"); PillStroke.Thickness = 1.3; PillStroke.Transparency = 1; PillStroke.Parent = ConsolePill
	bind(PillStroke, "Color", "Glow")
	Instance.new("UICorner", ConsolePill).CornerRadius = UDim.new(0, 6)

	local LoaderFrame = Instance.new("Frame")
	LoaderFrame.Size = UDim2.fromOffset(320, 182)
	LoaderFrame.Position = UDim2.fromScale(0.5, 0.5)
	LoaderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	LoaderFrame.BorderSizePixel = 0
	LoaderFrame.Parent = ScreenGui
	bind(LoaderFrame, "BackgroundColor3", "BgDark")
	Instance.new("UICorner", LoaderFrame).CornerRadius = UDim.new(0, 9)
	local LoaderStroke = Instance.new("UIStroke"); LoaderStroke.Thickness = 1.4; LoaderStroke.Transparency = 0.15; LoaderStroke.Parent = LoaderFrame
	bind(LoaderStroke, "Color", "Glow")
	local LoaderGrad = Instance.new("UIGradient"); LoaderGrad.Rotation = 35
	LoaderGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Colors.GradA), ColorSequenceKeypoint.new(1, Colors.GradB) })
	LoaderGrad.Parent = LoaderFrame

	local function lLbl(txt, y, sz, bold, key, xAlign)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -36, 0, sz + 8); l.Position = UDim2.fromOffset(22, y)
		l.BackgroundTransparency = 1; l.Text = txt; l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
		l.TextSize = sz; l.TextXAlignment = xAlign or Enum.TextXAlignment.Left; l.Parent = LoaderFrame
		bind(l, "TextColor3", key)
		return l
	end
	lLbl("Console +++", 26, 18, true, "TextMain")
	lLbl(opts.Subtitle or "Winhvh universal console", 52, 10, false, "TextDim")
	local StatusLabel = lLbl("Building Explorer", 108, 10, false, "TextDim")
	local BarBg = Instance.new("Frame"); BarBg.Size = UDim2.new(1, -44, 0, 4); BarBg.Position = UDim2.fromOffset(22, 128); BarBg.BackgroundColor3 = Color3.fromRGB(32, 24, 26); BarBg.BorderSizePixel = 0; BarBg.Parent = LoaderFrame
	Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)
	local BarFill = Instance.new("Frame"); BarFill.Size = UDim2.new(0, 0, 1, 0); BarFill.BorderSizePixel = 0; BarFill.Parent = BarBg
	Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)
	bind(BarFill, "BackgroundColor3", "Glow")
	local CreditLbl = Instance.new("TextLabel"); CreditLbl.Size = UDim2.new(1, -24, 0, 14); CreditLbl.Position = UDim2.new(0, 12, 1, -18); CreditLbl.BackgroundTransparency = 1; CreditLbl.Text = opts.Credit or "created by hxdwp"; CreditLbl.Font = Enum.Font.Gotham; CreditLbl.TextSize = 9; CreditLbl.TextXAlignment = Enum.TextXAlignment.Right; CreditLbl.Parent = LoaderFrame
	bind(CreditLbl, "TextColor3", "TextMuted")

	local TopDock = Instance.new("Frame")
	TopDock.Name = "TopDock"
	TopDock.Size = UDim2.fromOffset(192, 54)
	TopDock.Position = UDim2.new(0.5, 0, 0, 34)
	TopDock.AnchorPoint = Vector2.new(0.5, 0)
	TopDock.BackgroundTransparency = 0.04
	TopDock.BorderSizePixel = 0
	TopDock.Visible = false
	TopDock.ZIndex = 22
	TopDock.Parent = ScreenGui
	bind(TopDock, "BackgroundColor3", "Header")
	local DockStroke = Instance.new("UIStroke"); DockStroke.Thickness = 1.3; DockStroke.Transparency = 0.2; DockStroke.Parent = TopDock
	bind(DockStroke, "Color", "Glow")
	Instance.new("UICorner", TopDock).CornerRadius = UDim.new(0, 8)

	local dockIcons = {}
	local useFallbackIcons = opts.UseFallbackIcons == true

	local function applyIconSpec(ic, spec, forceFallback)
		if not spec then return end
		if forceFallback or useFallbackIcons then
			ic.Image = spec.fallbackId or "rbxassetid://3926305904"
			ic.ImageRectOffset = spec.offset or Vector2.zero
			ic.ImageRectSize = spec.size or Vector2.new(36, 36)
		else
			ic.Image = spec.id or spec.fallbackId or "rbxassetid://3926305904"
			ic.ImageRectOffset = Vector2.zero
			ic.ImageRectSize = Vector2.zero
		end
	end

	local function makeDockBtn(key, label, x, colorKey)
		local spec = LucideIcons[key]
		local b = Instance.new("TextButton"); b.Size = UDim2.fromOffset(56, 44); b.Position = UDim2.fromOffset(x, 5); b.BackgroundTransparency = 1; b.Text = ""; b.ZIndex = 23; b.Parent = TopDock
		local ic = Instance.new("ImageLabel"); ic.Size = UDim2.fromOffset(20, 20); ic.Position = UDim2.new(0.5, 0, 0, 3); ic.AnchorPoint = Vector2.new(0.5, 0); ic.BackgroundTransparency = 1; ic.ZIndex = 23; ic.Parent = b
		applyIconSpec(ic, spec, false)
		bind(ic, "ImageColor3", colorKey or "TextMain")
		local tx = Instance.new("TextLabel"); tx.Size = UDim2.new(1, 0, 0, 14); tx.Position = UDim2.fromOffset(0, 26); tx.BackgroundTransparency = 1; tx.Text = label; tx.Font = Enum.Font.GothamMedium; tx.TextSize = 9; tx.ZIndex = 23; tx.Parent = b
		bind(tx, "TextColor3", colorKey or "TextDim")
		dockIcons[key] = { button = b, image = ic, spec = spec }
		return b
	end
	local ConsoleDockBtn  = makeDockBtn("console",  "console",  6)
	local SettingsDockBtn = makeDockBtn("settings", "settings", 68)
	local UnloadDockBtn   = makeDockBtn("unload",   "unload",   130, "Glow")

	task.spawn(function()
		if useFallbackIcons then return end
		local targets = {}
		for _, item in pairs(dockIcons) do
			if item.spec and item.spec.id then
				table.insert(targets, item.image)
			end
		end
		if #targets > 0 then
			pcall(function() ContentProvider:PreloadAsync(targets) end)
		end
		task.wait(0.8)
		for _, item in pairs(dockIcons) do
			if item.image and item.image.Parent and not item.image.IsLoaded then
				applyIconSpec(item.image, item.spec, true)
			end
		end
	end)

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.Size = UDim2.fromOffset(556, 340)
	MainFrame.Position = UDim2.fromScale(0.5, 0.5)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BorderSizePixel = 0
	MainFrame.Visible = false
	MainFrame.ClipsDescendants = true
	MainFrame.ZIndex = 6
	MainFrame.Parent = ScreenGui
	bind(MainFrame, "BackgroundColor3", "BgDark")
	Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 9)
	local MainStroke = Instance.new("UIStroke"); MainStroke.Thickness = 1.4; MainStroke.Transparency = 0.18; MainStroke.Parent = MainFrame
	bind(MainStroke, "Color", "Glow")
	local MainGrad = Instance.new("UIGradient"); MainGrad.Rotation = 145
	MainGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Colors.GradA), ColorSequenceKeypoint.new(1, Colors.GradB) })
	MainGrad.Parent = MainFrame

	local Header = Instance.new("Frame"); Header.Size = UDim2.new(1, 0, 0, 36); Header.BorderSizePixel = 0; Header.ZIndex = 8; Header.Parent = MainFrame
	bind(Header, "BackgroundColor3", "Header")
	makeDraggable(MainFrame, Header)
	local HeaderLine = Instance.new("Frame"); HeaderLine.Size = UDim2.new(1, 0, 0, 1); HeaderLine.Position = UDim2.new(0, 0, 1, -1); HeaderLine.BorderSizePixel = 0; HeaderLine.ZIndex = 9; HeaderLine.Parent = Header
	bind(HeaderLine, "BackgroundColor3", "Border")

	local TitleLabel = Instance.new("TextLabel"); TitleLabel.Size = UDim2.new(0.62, 0, 1, 0); TitleLabel.Position = UDim2.fromOffset(14, 0); TitleLabel.BackgroundTransparency = 1; TitleLabel.RichText = true; TitleLabel.ZIndex = 9
	TitleLabel.Text = string.format('<b>%s</b> : %s', opts.Title or "Winhvh", username)
	TitleLabel.Font = Enum.Font.Gotham; TitleLabel.TextSize = 12; TitleLabel.TextXAlignment = Enum.TextXAlignment.Left; TitleLabel.Parent = Header
	bind(TitleLabel, "TextColor3", "TextMain")

	local TagLabel = Instance.new("TextLabel"); TagLabel.Size = UDim2.fromOffset(136, 36); TagLabel.Position = UDim2.new(1, -202, 0, 0); TagLabel.BackgroundTransparency = 1; TagLabel.ZIndex = 9
	TagLabel.Text = opts.Tag or "LockinSense [CONSOLE]"; TagLabel.Font = Enum.Font.GothamBold; TagLabel.TextSize = 10; TagLabel.TextXAlignment = Enum.TextXAlignment.Right; TagLabel.Parent = Header
	bind(TagLabel, "TextColor3", "Glow")

	local MinBtn = Instance.new("TextButton"); MinBtn.Size = UDim2.fromOffset(24, 36); MinBtn.Position = UDim2.new(1, -48, 0, 0); MinBtn.BackgroundTransparency = 1; MinBtn.Text = "–"; MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextSize = 14; MinBtn.ZIndex = 9; MinBtn.Parent = Header; bind(MinBtn, "TextColor3", "TextDim")
	local MaxBtn = Instance.new("TextButton"); MaxBtn.Size = UDim2.fromOffset(24, 36); MaxBtn.Position = UDim2.new(1, -24, 0, 0); MaxBtn.BackgroundTransparency = 1; MaxBtn.Text = "+"; MaxBtn.Font = Enum.Font.GothamBold; MaxBtn.TextSize = 14; MaxBtn.ZIndex = 9; MaxBtn.Parent = Header; bind(MaxBtn, "TextColor3", "TextDim")

	local ContentClip = Instance.new("Frame")
	ContentClip.Name = "ContentClip"
	ContentClip.Size = UDim2.new(1, 0, 1, -68)
	ContentClip.Position = UDim2.fromOffset(0, 36)
	ContentClip.BackgroundTransparency = 1
	ContentClip.ClipsDescendants = true
	ContentClip.ZIndex = 7
	ContentClip.Parent = MainFrame

	local OutputScroll = Instance.new("ScrollingFrame")
	OutputScroll.Size = UDim2.new(1, -18, 1, -12); OutputScroll.Position = UDim2.fromOffset(12, 6)
	OutputScroll.BackgroundTransparency = 1; OutputScroll.BorderSizePixel = 0; OutputScroll.ScrollBarThickness = 4; OutputScroll.ZIndex = 8
	OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; OutputScroll.CanvasSize = UDim2.new(0, 0, 0, 0); OutputScroll.Parent = ContentClip
	bind(OutputScroll, "ScrollBarImageColor3", "Glow")
	local OutputLayout = Instance.new("UIListLayout"); OutputLayout.SortOrder = Enum.SortOrder.LayoutOrder; OutputLayout.Padding = UDim.new(0, 3); OutputLayout.Parent = OutputScroll

	local InputFrame = Instance.new("Frame"); InputFrame.Size = UDim2.new(1, 0, 0, 32); InputFrame.Position = UDim2.new(0, 0, 1, -32); InputFrame.BorderSizePixel = 0; InputFrame.ZIndex = 8; InputFrame.Parent = MainFrame
	bind(InputFrame, "BackgroundColor3", "Header")
	local InputLine = Instance.new("Frame"); InputLine.Size = UDim2.new(1, 0, 0, 1); InputLine.BorderSizePixel = 0; InputLine.ZIndex = 9; InputLine.Parent = InputFrame
	bind(InputLine, "BackgroundColor3", "Border")

	local CommandBox = Instance.new("TextBox")
	CommandBox.Size = UDim2.new(1, -24, 1, 0); CommandBox.Position = UDim2.fromOffset(12, 0); CommandBox.BackgroundTransparency = 1; CommandBox.ZIndex = 9
	CommandBox.PlaceholderText = "type a command... (>help)"
	CommandBox.Text = ""; CommandBox.Font = Enum.Font.Code; CommandBox.TextSize = 11; CommandBox.TextXAlignment = Enum.TextXAlignment.Left; CommandBox.ClearTextOnFocus = false; CommandBox.Parent = InputFrame
	bind(CommandBox, "TextColor3", "TextMain"); bind(CommandBox, "PlaceholderColor3", "TextMuted")

	local mascotAsset = (type(opts.MascotAsset) == "string" and opts.MascotAsset ~= "" and opts.MascotAsset) or OwnerLock.MascotAssetId
	local mascotAllowed = isOwner() and mascotAsset ~= ""
	local mascotVisible = mascotAllowed and OwnerLock.MascotEnabled

	local MascotFrame = Instance.new("ImageLabel")
	MascotFrame.Name = "OwnerMascot"
	MascotFrame.Active = false
	MascotFrame.AnchorPoint = OwnerLock.CornerAnchor
	MascotFrame.Position = OwnerLock.CornerPosition
	MascotFrame.Size = OwnerLock.CornerSize
	MascotFrame.BackgroundTransparency = 1
	MascotFrame.ScaleType = Enum.ScaleType.Fit
	MascotFrame.Image = mascotAllowed and mascotAsset or ""
	MascotFrame.ImageColor3 = Color3.new(1, 1, 1)
	MascotFrame.ImageTransparency = OwnerLock.MascotTransparency
	MascotFrame.Visible = mascotVisible
	MascotFrame.ZIndex = 16
	MascotFrame.Parent = ScreenGui

	local api = {
		ScreenGui = ScreenGui,
		Commands = {},
		CommandDescriptions = {},
		Descriptions = Descriptions,
		Cleanups = {},
		Connections = {},
		Threads = {},
		Themes = Themes,
		CurrentTheme = themeName,
		Credits = opts.Credits or { opts.Title or "LockinSense", opts.Credit or "created by hxdwp" },
		Unloaded = false,
	}

	function api:RegisterCommand(name, desc, fn)
		local key = string.lower(tostring(name or ""))
		if key == "" or type(fn) ~= "function" then return false end
		self.Commands[key] = fn
		if desc ~= nil then
			self.CommandDescriptions[key] = tostring(desc)
		end
		return true
	end

	function api:RegisterCleanup(fn) if type(fn) == "function" then table.insert(self.Cleanups, fn) end end
	function api:RegisterConnection(c) if c and typeof(c) == "RBXScriptConnection" then table.insert(self.Connections, c) end end
	function api:RegisterThread(t) if t then table.insert(self.Threads, t) end end

	function api:SetMascotVisible(state)
		if not mascotAllowed then return false end
		mascotVisible = not not state
		MascotFrame.Visible = mascotVisible
		return true
	end

	function api:UnloadAll()
		if self.Unloaded then return end
		self.Unloaded = true
		for i = #self.Cleanups, 1, -1 do pcall(self.Cleanups[i]) end
		table.clear(self.Cleanups)
		for _, c in ipairs(self.Connections) do pcall(function() c:Disconnect() end) end
		table.clear(self.Connections)
		for _, t in ipairs(self.Threads) do pcall(task.cancel, t) end
		table.clear(self.Threads)
		pcall(function() if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end end)
	end

	local lineOrder = 0
	local function addRow(cmdText, descText, accentCmd)
		if api.Unloaded or not OutputScroll.Parent then return end
		lineOrder += 1
		local row = Instance.new("Frame")
		row.LayoutOrder = lineOrder; row.Size = UDim2.new(1, -10, 0, 16); row.BackgroundTransparency = 1; row.ZIndex = 8; row.Parent = OutputScroll

		local left = Instance.new("TextLabel")
		left.Size = UDim2.new(0, 156, 1, 0); left.BackgroundTransparency = 1; left.Text = cmdText; left.ZIndex = 9
		left.Font = Enum.Font.Code; left.TextSize = 11; left.TextXAlignment = Enum.TextXAlignment.Left; left.Parent = row
		left.TextColor3 = accentCmd and Colors.Glow or Colors.TextMain

		local right = Instance.new("TextLabel")
		right.Size = UDim2.new(1, -160, 1, 0); right.Position = UDim2.fromOffset(160, 0); right.BackgroundTransparency = 1; right.Text = descText; right.ZIndex = 9
		right.Font = Enum.Font.Code; right.TextSize = 11; right.TextXAlignment = Enum.TextXAlignment.Left; right.TextTruncate = Enum.TextTruncate.AtEnd; right.Parent = row
		right.TextColor3 = Colors.TextDim

		table.insert(rowBindings, { left = left, right = right, accent = accentCmd })
	end

	function api:Log(text, colorKeyOrColor)
		if self.Unloaded or not OutputScroll.Parent then return end
		lineOrder += 1
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = lineOrder; lbl.Size = UDim2.new(1, -10, 0, 0); lbl.AutomaticSize = Enum.AutomaticSize.Y; lbl.ZIndex = 9
		lbl.BackgroundTransparency = 1; lbl.Text = "> " .. tostring(text)
		lbl.Font = Enum.Font.Code; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextWrapped = true; lbl.Parent = OutputScroll

		local colorKey = type(colorKeyOrColor) == "string" and colorKeyOrColor or nil
		local fallbackColor = type(colorKeyOrColor) == "Color3" and colorKeyOrColor or Colors.TextDim
		lbl.TextColor3 = colorKey and (Colors[colorKey] or Colors.TextDim) or fallbackColor
		table.insert(logBindings, { lbl = lbl, key = colorKey })

		task.defer(function()
			if OutputScroll.Parent then OutputScroll.CanvasPosition = Vector2.new(0, OutputScroll.AbsoluteCanvasSize.Y) end
		end)
	end

	function api:LogRows(entries, delaySec)
		if type(entries) ~= "table" then return end
		local step = delaySec or 0.045
		local th = task.spawn(function()
			for _, entry in ipairs(entries) do
				if self.Unloaded or not OutputScroll.Parent then return end
				addRow(entry[1], entry[2], entry[3])
				task.defer(function()
					if OutputScroll.Parent then OutputScroll.CanvasPosition = Vector2.new(0, OutputScroll.AbsoluteCanvasSize.Y) end
				end)
				if step > 0 then task.wait(step) end
			end
		end)
		self:RegisterThread(th)
	end

	function api:SetTheme(name, saveDefault)
		local key = string.lower(tostring(name or ""))
		local t = Themes[key]
		if not t then return false end
		Colors = t; self.CurrentTheme = key; lockinsense.CurrentTheme = key
		for _, entry in ipairs(bindings) do
			if entry.inst and entry.inst.Parent then pcall(function() entry.inst[entry.prop] = Colors[entry.key] end) end
		end
		for _, rb in ipairs(rowBindings) do
			if rb.left and rb.left.Parent then
				rb.left.TextColor3 = rb.accent and Colors.Glow or Colors.TextMain
			end
			if rb.right and rb.right.Parent then
				rb.right.TextColor3 = Colors.TextDim
			end
		end
		for _, lb in ipairs(logBindings) do
			if lb.lbl and lb.lbl.Parent and lb.key then
				lb.lbl.TextColor3 = Colors[lb.key] or Colors.TextDim
			end
		end
		LoaderGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Colors.GradA), ColorSequenceKeypoint.new(1, Colors.GradB) })
		MainGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Colors.GradA), ColorSequenceKeypoint.new(1, Colors.GradB) })
		if saveDefault and writefile then ensureFolders(); pcall(writefile, folder .. "/themes/default.txt", key) end
		return true
	end

	function api:SaveConfig(name)
		name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" or not writefile then return false, "invalid/missing writefile" end
		ensureFolders()
		local ok, enc = pcall(HttpService.JSONEncode, HttpService, { theme = self.CurrentTheme })
		if not ok then return false, "encode error" end
		writefile(folder .. "/configs/" .. name .. ".json", enc)
		return true
	end

	function api:LoadConfig(name)
		name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" or not isfile or not readfile then return false, "invalid/missing file API" end
		local path = folder .. "/configs/" .. name .. ".json"
		if not isfile(path) then return false, "not found" end
		local ok, dec = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
		if ok and type(dec) == "table" and dec.theme then self:SetTheme(dec.theme, false) end
		return ok
	end

	function api:DeleteConfig(name)
		name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if name == "" or not isfile or not delfile then return false, "invalid/missing delfile" end
		local path = folder .. "/configs/" .. name .. ".json"
		if not isfile(path) then return false, "not found" end
		return pcall(delfile, path)
	end

	function api:ListConfigs()
		local out = {}
		if isfolder and listfiles then
			local ok, files = pcall(listfiles, folder .. "/configs")
			if ok and type(files) == "table" then
				for _, f in ipairs(files) do local n = f:match("([^/\\]+)%.json$"); if n then table.insert(out, n) end end
			end
		end
		table.sort(out)
		return out
	end

	function api:PrintSettings()
		self:LogRows({
			{ "theme",         Descriptions.theme_current .. self.CurrentTheme, true },
			{ ">theme <name>", Descriptions.theme_switch },
			{ ">savetheme",    Descriptions.savetheme_desc },
			{ ">save <cfg>",   Descriptions.save_cfg },
			{ ">load <cfg>",   Descriptions.load_cfg },
			{ ">del <cfg>",    Descriptions.del_cfg },
			{ ">list cfg",     Descriptions.list_cfg_desc },
			{ ">mascot",       Descriptions.mascot_desc },
			{ ">debugimg",     "check icon & mascot load state" },
			{ ">credits",      Descriptions.credits_desc .. table.concat(self.Credits, " | ") },
		}, 0.04)
	end

	local function setDockOpen(open)
		if api.Unloaded then return end
		TopDock.Visible = not not open
		ConsolePill.Text = TopDock.Visible and "Close" or "Console"
	end

	ConsolePill.MouseButton1Click:Connect(function() setDockOpen(not TopDock.Visible) end)
	ConsoleDockBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible; setDockOpen(false) end)
	SettingsDockBtn.MouseButton1Click:Connect(function() MainFrame.Visible = true; setDockOpen(false); api:PrintSettings() end)
	UnloadDockBtn.MouseButton1Click:Connect(function() setDockOpen(false); api:UnloadAll() end)

	local minimized, expanded = false, false
	local normalSize = UDim2.fromOffset(556, 340)
	local expandedSize = UDim2.fromOffset(690, 430)
	local miniSize = UDim2.fromOffset(556, 36)

	local function applyWindowState()
		local targetSize = minimized and miniSize or (expanded and expandedSize or normalSize)
		ContentClip.Visible = not minimized
		InputFrame.Visible = not minimized
		MainFrame.ClipsDescendants = true
		TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { Size = targetSize }):Play()
	end

	MinBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		applyWindowState()
	end)
	MaxBtn.MouseButton1Click:Connect(function()
		minimized = false
		expanded = not expanded
		applyWindowState()
	end)

	local keybind = opts.Keybind or Enum.KeyCode.RightControl
	api:RegisterConnection(UserInputService.InputBegan:Connect(function(input, gp)
		if api.Unloaded or gp then return end
		if input.KeyCode == keybind then
			if TopDock.Visible then setDockOpen(false) else MainFrame.Visible = not MainFrame.Visible end
		end
	end))

	CommandBox.FocusLost:Connect(function(enter)
		if not enter then return end
		local raw = CommandBox.Text; CommandBox.Text = ""
		if raw == "" then return end
		local trimmed = raw:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^>", "")
		local lower = string.lower(trimmed)
		local parts = lower:split(" ")
		local cmd = parts[1]

		if cmd == "help" then
			local rows = {
				{ ">help",          Descriptions.help, true },
				{ ">clear",         Descriptions.clear, true },
				{ ">settings",      Descriptions.settings, true },
				{ ">themes",        Descriptions.themes, true },
				{ ">theme <name>",  Descriptions.theme, true },
				{ ">savetheme",     Descriptions.savetheme, true },
				{ ">players",       Descriptions.players, true },
				{ ">list cfg",      Descriptions.list_cfg, true },
				{ ">save <cfg>",    Descriptions.save, true },
				{ ">load <cfg>",    Descriptions.load, true },
				{ ">del <cfg>",     Descriptions.del, true },
				{ ">mascot",        Descriptions.mascot, true },
				{ ">debugimg",      Descriptions.debugimg, true },
				{ ">unload",        Descriptions.unload, true },
			}
			local customNames = {}
			for name in pairs(api.Commands) do table.insert(customNames, name) end
			table.sort(customNames)
			for _, name in ipairs(customNames) do
				local desc = api.CommandDescriptions[name] or Descriptions.custom_cmd
				table.insert(rows, { ">" .. name, desc, true })
			end
			api:LogRows(rows, 0.04)
		elseif cmd == "clear" then
			for _, c in ipairs(OutputScroll:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
			table.clear(rowBindings)
			table.clear(logBindings)
			lineOrder = 0
			api:Log(Descriptions.cleared_log, "TextMain")
		elseif cmd == "settings" then
			api:PrintSettings()
		elseif cmd == "credits" then
			api:Log(table.concat(api.Credits, " | "), "TextMain")
		elseif cmd == "themes" then
			local list = lockinsense:GetThemes()
			local rows = {}
			for _, tName in ipairs(list) do
				local active = tName == api.CurrentTheme
				table.insert(rows, { tName, active and Descriptions.theme_active or Descriptions.theme_item, active })
			end
			api:LogRows(rows, 0.035)
		elseif cmd == "theme" and parts[2] then
			api:Log(api:SetTheme(parts[2], false) and ("Theme -> " .. parts[2]) or ("Unknown theme: " .. parts[2]), "Accent")
		elseif cmd == "savetheme" then
			local target = parts[2] or api.CurrentTheme
			api:Log(api:SetTheme(target, true) and ("Saved default theme: " .. api.CurrentTheme) or ("Unknown theme: " .. target), "Accent")
		elseif cmd == "players" then
			local rows = {}
			for _, plr in ipairs(Players:GetPlayers()) do
				local isSelf = plr == LocalPlayer
				local tag = isSelf and Descriptions.player_you or Descriptions.player_other
				table.insert(rows, { plr.Name, plr.DisplayName .. " " .. tag, isSelf })
			end
			api:LogRows(rows, 0.04)
		elseif lower == "list cfg" then
			local cfgs = api:ListConfigs()
			if #cfgs == 0 then api:Log("No saved configs.", "TextDim")
			else
				local rows = {}
				for _, c in ipairs(cfgs) do table.insert(rows, { c, Descriptions.config_item, false }) end
				api:LogRows(rows, 0.04)
			end
		elseif cmd == "save" and parts[2] then
			local ok, err = api:SaveConfig(trimmed:match("^%S+%s+(.+)$"))
			api:Log(ok and "Config saved." or ("Save failed: " .. tostring(err)), ok and "TextMain" or "Accent")
		elseif cmd == "load" and parts[2] then
			local ok, err = api:LoadConfig(trimmed:match("^%S+%s+(.+)$"))
			api:Log(ok and "Config loaded." or ("Load failed: " .. tostring(err)), ok and "TextMain" or "Accent")
		elseif cmd == "del" and parts[2] then
			local ok, err = api:DeleteConfig(trimmed:match("^%S+%s+(.+)$"))
			api:Log(ok and "Config deleted." or ("Delete failed: " .. tostring(err)), ok and "TextMain" or "Accent")
		elseif cmd == "mascot" then
			local sub = parts[2]
			if sub == "off" or sub == "hide" then
				api:Log(api:SetMascotVisible(false) and "Mascot hidden." or "Owner locked.", "Accent")
			elseif sub == "on" or sub == "show" then
				api:Log(api:SetMascotVisible(true) and "Mascot shown." or "Owner locked.", "Accent")
			else
				api:Log(api:SetMascotVisible(not mascotVisible) and ("Mascot -> " .. tostring(mascotVisible)) or "Owner locked.", "Accent")
			end
		elseif cmd == "debugimg" then
			api:Log(string.format("Mascot allowed=%s visible=%s loaded=%s id=%s", tostring(mascotAllowed), tostring(MascotFrame.Visible), tostring(MascotFrame.IsLoaded), MascotFrame.Image), "Glow")
			for key, item in pairs(dockIcons) do
				api:Log(string.format("Icon %s loaded=%s id=%s", key, tostring(item.image.IsLoaded), item.image.Image), "TextDim")
			end
		elseif cmd == "unload" then
			api:UnloadAll()
		elseif api.Commands[cmd] then
			api.Commands[cmd](parts, api)
		else
			api:Log("Unknown command: " .. raw, "Accent")
		end
	end)

	task.defer(function()
		pcall(function()
			local chatWindow = TextChatService:FindFirstChild("ChatWindowConfiguration") or TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
			if chatWindow then chatWindow.Enabled = true end
		end)
		pcall(function()
			local conn = TextChatService.MessageReceived:Connect(function(msg)
				if api.Unloaded then return end
				local src = msg.TextSource and msg.TextSource.Name or "System"
				api:Log(string.format("[Chat] %s: %s", src, tostring(msg.Text)), "Glow")
			end)
			api:RegisterConnection(conn)
		end)
	end)

	local loaderDone = false
	local function finishLoader()
		if loaderDone or api.Unloaded then return end
		loaderDone = true
		pcall(function() LoaderFrame.Visible = false end)
		pcall(function() TopDock.Visible = false end)
		pcall(function() MainFrame.Visible = false end)
		pcall(function()
			ConsolePill.Visible = true
			ConsolePill.Text = "Console"
			local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			TweenService:Create(ConsolePill, ti, { Position = UDim2.new(0.5, 0, 0, 6), BackgroundTransparency = 0.06, TextTransparency = 0 }):Play()
			TweenService:Create(PillStroke, ti, { Transparency = 0.1 }):Play()
		end)
	end

	local loaderThread = task.spawn(function()
		local steps = {
			{ "Building Explorer", 0.35, 0.35 },
			{ "Loading saved theme: " .. themeName, 0.72, 0.35 },
			{ "Initializing console...", 1.00, 0.25 },
		}
		for _, s in ipairs(steps) do
			if api.Unloaded or not LoaderFrame.Parent then return end
			pcall(function()
				StatusLabel.Text = s[1]
				TweenService:Create(BarFill, TweenInfo.new(s[3], Enum.EasingStyle.Quad), { Size = UDim2.new(s[2], 0, 1, 0) }):Play()
			end)
			task.wait(s[3] + 0.05)
		end
		finishLoader()
	end)
	api:RegisterThread(loaderThread)

	task.delay(2.2, finishLoader)

	return api
end

return lockinsense
