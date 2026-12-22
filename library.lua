local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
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
	},
	MascotUrl = "https://raw.githubusercontent.com/Argonwin/library.lua/main/assets/mascot.png",
	MascotFile = "mascot.png",
	MascotMode = "background",
	MascotSize = UDim2.new(1, 0, 1, 0),
	MascotOffset = Vector2.new(0, 0),
	CornerAnchor = Vector2.new(0, 1),
	CornerPosition = UDim2.new(0, 18, 1, -18),
	CornerSize = UDim2.fromOffset(260, 340),
	AttachedSize = UDim2.fromOffset(132, 176),
	MascotTransparency = 0.52,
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

local function ensureAsset(folder, fileName, url)
	if not (makefolder and isfolder and writefile and isfile and getcustomasset) then
		return ""
	end
	local base = tostring(folder or "LockinSenseSettings")
	local assetsDir = base .. "/assets"
	local filePath = assetsDir .. "/" .. fileName
	if not isfolder(base) then pcall(makefolder, base) end
	if not isfolder(assetsDir) then pcall(makefolder, assetsDir) end
	if not isfile(filePath) then
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if ok and type(body) == "string" and #body > 0 then
			pcall(writefile, filePath, body)
		end
	end
	if isfile(filePath) then
		local ok, asset = pcall(getcustomasset, filePath)
		if ok and type(asset) == "string" then
			return asset
		end
	end
	return ""
end

local function getParentGui()
	local ok, g = pcall(function() return (gethui and gethui()) or CoreGui end)
	if ok and g then return g end
	return LocalPlayer:WaitForChild("PlayerGui")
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
	agent      = { BgDark = Color3.fromRGB(16, 10, 10), Header = Color3.fromRGB(20, 12, 12), Border = Color3.fromRGB(58, 34, 34), Accent = Color3.fromRGB(185, 55, 55),  TextMain = Color3.fromRGB(232, 228, 228), TextDim = Color3.fromRGB(155, 142, 142), TextMuted = Color3.fromRGB(105, 95, 95), GradA = Color3.fromRGB(14, 10, 10), GradB = Color3.fromRGB(48, 16, 16) },
	obsidian   = { BgDark = Color3.fromRGB(16, 16, 19), Header = Color3.fromRGB(20, 20, 24), Border = Color3.fromRGB(48, 48, 56), Accent = Color3.fromRGB(120, 142, 225), TextMain = Color3.fromRGB(230, 230, 234), TextDim = Color3.fromRGB(150, 150, 160), TextMuted = Color3.fromRGB(102, 102, 112), GradA = Color3.fromRGB(14, 14, 17), GradB = Color3.fromRGB(30, 34, 48) },
	emerald    = { BgDark = Color3.fromRGB(12, 17, 15), Header = Color3.fromRGB(15, 21, 18), Border = Color3.fromRGB(38, 58, 48), Accent = Color3.fromRGB(58, 182, 120),  TextMain = Color3.fromRGB(226, 234, 230), TextDim = Color3.fromRGB(142, 158, 148), TextMuted = Color3.fromRGB(92, 108, 100),  GradA = Color3.fromRGB(11, 15, 13), GradB = Color3.fromRGB(20, 42, 32) },
	amethyst   = { BgDark = Color3.fromRGB(16, 13, 21), Header = Color3.fromRGB(20, 16, 26), Border = Color3.fromRGB(54, 42, 68), Accent = Color3.fromRGB(158, 104, 226), TextMain = Color3.fromRGB(232, 226, 238), TextDim = Color3.fromRGB(154, 144, 168), TextMuted = Color3.fromRGB(106, 96, 118), GradA = Color3.fromRGB(14, 12, 19), GradB = Color3.fromRGB(36, 24, 52) },
	amber      = { BgDark = Color3.fromRGB(19, 15, 11), Header = Color3.fromRGB(23, 18, 13), Border = Color3.fromRGB(60, 48, 34), Accent = Color3.fromRGB(216, 152, 54),  TextMain = Color3.fromRGB(236, 230, 220), TextDim = Color3.fromRGB(164, 152, 134), TextMuted = Color3.fromRGB(112, 102, 88),  GradA = Color3.fromRGB(16, 13, 10), GradB = Color3.fromRGB(44, 32, 18) },
	nord       = { BgDark = Color3.fromRGB(19, 23, 29), Header = Color3.fromRGB(23, 28, 35), Border = Color3.fromRGB(52, 62, 76), Accent = Color3.fromRGB(128, 180, 196), TextMain = Color3.fromRGB(228, 232, 238), TextDim = Color3.fromRGB(156, 166, 182), TextMuted = Color3.fromRGB(108, 118, 134), GradA = Color3.fromRGB(17, 20, 26), GradB = Color3.fromRGB(34, 44, 56) },
	rose       = { BgDark = Color3.fromRGB(19, 13, 16), Header = Color3.fromRGB(24, 16, 20), Border = Color3.fromRGB(62, 40, 51), Accent = Color3.fromRGB(214, 98, 136),  TextMain = Color3.fromRGB(236, 226, 231), TextDim = Color3.fromRGB(164, 142, 152), TextMuted = Color3.fromRGB(112, 94, 104),  GradA = Color3.fromRGB(17, 12, 14), GradB = Color3.fromRGB(46, 22, 34) },
	cyber      = { BgDark = Color3.fromRGB(12, 16, 20), Header = Color3.fromRGB(15, 20, 25), Border = Color3.fromRGB(38, 58, 68), Accent = Color3.fromRGB(52, 198, 210),  TextMain = Color3.fromRGB(226, 236, 238), TextDim = Color3.fromRGB(140, 158, 164), TextMuted = Color3.fromRGB(90, 108, 114),  GradA = Color3.fromRGB(11, 14, 18), GradB = Color3.fromRGB(18, 40, 48) },
	monochrome = { BgDark = Color3.fromRGB(16, 16, 16), Header = Color3.fromRGB(20, 20, 20), Border = Color3.fromRGB(54, 54, 54), Accent = Color3.fromRGB(205, 205, 205), TextMain = Color3.fromRGB(234, 234, 234), TextDim = Color3.fromRGB(156, 156, 156), TextMuted = Color3.fromRGB(104, 104, 104), GradA = Color3.fromRGB(14, 14, 14), GradB = Color3.fromRGB(34, 34, 34) },
	matcha     = { BgDark = Color3.fromRGB(17, 19, 14), Header = Color3.fromRGB(21, 23, 17), Border = Color3.fromRGB(52, 60, 44), Accent = Color3.fromRGB(144, 184, 104), TextMain = Color3.fromRGB(230, 234, 224), TextDim = Color3.fromRGB(154, 164, 142), TextMuted = Color3.fromRGB(104, 112, 96),  GradA = Color3.fromRGB(15, 17, 13), GradB = Color3.fromRGB(34, 42, 27) },
	bloodmoon  = { BgDark = Color3.fromRGB(14, 9, 10),  Header = Color3.fromRGB(18, 11, 12), Border = Color3.fromRGB(68, 30, 36), Accent = Color3.fromRGB(212, 46, 66),  TextMain = Color3.fromRGB(236, 224, 226), TextDim = Color3.fromRGB(160, 134, 138), TextMuted = Color3.fromRGB(108, 86, 90),   GradA = Color3.fromRGB(12, 8, 9),  GradB = Color3.fromRGB(52, 14, 20) },
	graphite   = { BgDark = Color3.fromRGB(16, 16, 16), Header = Color3.fromRGB(20, 20, 20), Border = Color3.fromRGB(54, 54, 54), Accent = Color3.fromRGB(205, 205, 205), TextMain = Color3.fromRGB(234, 234, 234), TextDim = Color3.fromRGB(156, 156, 156), TextMuted = Color3.fromRGB(104, 104, 104), GradA = Color3.fromRGB(14, 14, 14), GradB = Color3.fromRGB(34, 34, 34) },
}

local AtlasIcons = {
	console  = { id = "rbxassetid://3926305904", offset = Vector2.new(964, 324), size = Vector2.new(36, 36) },
	settings = { id = "rbxassetid://3926305904", offset = Vector2.new(116, 124), size = Vector2.new(36, 36) },
	unload   = { id = "rbxassetid://3926305904", offset = Vector2.new(924, 724), size = Vector2.new(36, 36) },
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
	mascot = "- background / attached / corner / alpha",
	unload = "- Unload console & cleanup",
	custom_cmd = "- Custom script command",
	theme_current = "current: ",
	theme_switch = "- switch active theme",
	savetheme_desc = "- save current default theme",
	save_cfg = "- save config file",
	load_cfg = "- load config file",
	del_cfg = "- delete config file",
	list_cfg_desc = "- list saved configs",
	mascot_desc = "- toggle / mode / reset mascot",
	credits_desc = "- ",
	theme_active = "- active",
	theme_item = "- theme",
	player_you = "- you",
	player_other = "- player",
	config_item = "- config",
	cleared_log = "Log cleared.",
}

local lockinsense = { Version = "v11-console", Themes = Themes }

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
	if parent:FindFirstChild(guiName) then parent[guiName]:Destroy() end

	local Descriptions = {}
	for k, v in pairs(DefaultDescriptions) do Descriptions[k] = v end
	if type(opts.Descriptions) == "table" then
		for k, v in pairs(opts.Descriptions) do Descriptions[k] = tostring(v) end
	end

	local function ensureFolders()
		if not makefolder or not isfolder then return end
		for _, p in ipairs({ folder, folder .. "/configs", folder .. "/themes", folder .. "/assets" }) do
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
		inst[prop] = Colors[key]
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
	ConsolePill.Size = UDim2.fromOffset(74, 18)
	ConsolePill.Position = UDim2.new(0.5, 0, 0, -24)
	ConsolePill.AnchorPoint = Vector2.new(0.5, 0)
	ConsolePill.BackgroundTransparency = 1
	ConsolePill.TextTransparency = 1
	ConsolePill.BorderSizePixel = 0
	ConsolePill.Text = "Console"
	ConsolePill.Font = Enum.Font.Gotham
	ConsolePill.TextSize = 10
	ConsolePill.Visible = false
	ConsolePill.ZIndex = 25
	ConsolePill.Parent = ScreenGui
	bind(ConsolePill, "BackgroundColor3", "BgDark")
	bind(ConsolePill, "TextColor3", "TextMain")
	local PillStroke = Instance.new("UIStroke"); PillStroke.Thickness = 1; PillStroke.Transparency = 1; PillStroke.Parent = ConsolePill
	bind(PillStroke, "Color", "Border")
	Instance.new("UICorner", ConsolePill).CornerRadius = UDim.new(0, 3)

	local LoaderFrame = Instance.new("Frame")
	LoaderFrame.Size = UDim2.fromOffset(310, 175)
	LoaderFrame.Position = UDim2.fromScale(0.5, 0.5)
	LoaderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	LoaderFrame.BorderSizePixel = 0
	LoaderFrame.Parent = ScreenGui
	bind(LoaderFrame, "BackgroundColor3", "BgDark")
	local LoaderStroke = Instance.new("UIStroke"); LoaderStroke.Thickness = 1; LoaderStroke.Parent = LoaderFrame
	bind(LoaderStroke, "Color", "Border")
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
	local BarBg = Instance.new("Frame"); BarBg.Size = UDim2.new(1, -44, 0, 3); BarBg.Position = UDim2.fromOffset(22, 128); BarBg.BackgroundColor3 = Color3.fromRGB(45, 28, 28); BarBg.BorderSizePixel = 0; BarBg.Parent = LoaderFrame
	local BarFill = Instance.new("Frame"); BarFill.Size = UDim2.new(0, 0, 1, 0); BarFill.BorderSizePixel = 0; BarFill.Parent = BarBg
	bind(BarFill, "BackgroundColor3", "Accent")
	local CreditLbl = Instance.new("TextLabel"); CreditLbl.Size = UDim2.new(1, -24, 0, 14); CreditLbl.Position = UDim2.new(0, 12, 1, -18); CreditLbl.BackgroundTransparency = 1; CreditLbl.Text = opts.Credit or "created by hxdwp"; CreditLbl.Font = Enum.Font.Gotham; CreditLbl.TextSize = 9; CreditLbl.TextXAlignment = Enum.TextXAlignment.Right; CreditLbl.Parent = LoaderFrame
	bind(CreditLbl, "TextColor3", "TextMuted")

	local TopDock = Instance.new("Frame")
	TopDock.Name = "TopDock"
	TopDock.Size = UDim2.fromOffset(186, 52)
	TopDock.Position = UDim2.new(0.5, 0, 0, 28)
	TopDock.AnchorPoint = Vector2.new(0.5, 0)
	TopDock.BackgroundTransparency = 0.08
	TopDock.BorderSizePixel = 0
	TopDock.Visible = false
	TopDock.ZIndex = 22
	TopDock.Parent = ScreenGui
	bind(TopDock, "BackgroundColor3", "BgDark")
	local DockStroke = Instance.new("UIStroke"); DockStroke.Thickness = 1; DockStroke.Parent = TopDock
	bind(DockStroke, "Color", "Border")
	Instance.new("UICorner", TopDock).CornerRadius = UDim.new(0, 4)

	local function makeDockBtn(key, label, x, colorKey)
		local spec = AtlasIcons[key]
		local b = Instance.new("TextButton"); b.Size = UDim2.fromOffset(54, 42); b.Position = UDim2.fromOffset(x, 5); b.BackgroundTransparency = 1; b.Text = ""; b.ZIndex = 23; b.Parent = TopDock
		local ic = Instance.new("ImageLabel"); ic.Size = UDim2.fromOffset(20, 20); ic.Position = UDim2.new(0.5, 0, 0, 2); ic.AnchorPoint = Vector2.new(0.5, 0); ic.BackgroundTransparency = 1; ic.Image = spec.id; ic.ImageRectOffset = spec.offset; ic.ImageRectSize = spec.size; ic.ZIndex = 23; ic.Parent = b
		bind(ic, "ImageColor3", colorKey or "TextMain")
		local tx = Instance.new("TextLabel"); tx.Size = UDim2.new(1, 0, 0, 14); tx.Position = UDim2.fromOffset(0, 24); tx.BackgroundTransparency = 1; tx.Text = label; tx.Font = Enum.Font.Gotham; tx.TextSize = 9; tx.ZIndex = 23; tx.Parent = b
		bind(tx, "TextColor3", colorKey or "TextDim")
		return b
	end
	local ConsoleDockBtn  = makeDockBtn("console",  "console",  6)
	local SettingsDockBtn = makeDockBtn("settings", "settings", 66)
	local UnloadDockBtn   = makeDockBtn("unload",   "unload",   126, "Accent")

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.Size = UDim2.fromOffset(540, 325)
	MainFrame.Position = UDim2.fromScale(0.5, 0.5)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BorderSizePixel = 0
	MainFrame.Visible = false
	MainFrame.ClipsDescendants = true
	MainFrame.ZIndex = 6
	MainFrame.Parent = ScreenGui
	bind(MainFrame, "BackgroundColor3", "BgDark")
	local MainStroke = Instance.new("UIStroke"); MainStroke.Thickness = 1; MainStroke.Parent = MainFrame
	bind(MainStroke, "Color", "Border")

	local Header = Instance.new("Frame"); Header.Size = UDim2.new(1, 0, 0, 34); Header.BorderSizePixel = 0; Header.ZIndex = 8; Header.Parent = MainFrame
	bind(Header, "BackgroundColor3", "Header")
	makeDraggable(MainFrame, Header)
	local HeaderLine = Instance.new("Frame"); HeaderLine.Size = UDim2.new(1, 0, 0, 1); HeaderLine.Position = UDim2.new(0, 0, 1, -1); HeaderLine.BorderSizePixel = 0; HeaderLine.ZIndex = 9; HeaderLine.Parent = Header
	bind(HeaderLine, "BackgroundColor3", "Border")

	local TitleLabel = Instance.new("TextLabel"); TitleLabel.Size = UDim2.new(0.62, 0, 1, 0); TitleLabel.Position = UDim2.fromOffset(12, 0); TitleLabel.BackgroundTransparency = 1; TitleLabel.RichText = true; TitleLabel.ZIndex = 9
	TitleLabel.Text = string.format('<b>%s</b> : %s', opts.Title or "Winhvh", username)
	TitleLabel.Font = Enum.Font.Gotham; TitleLabel.TextSize = 12; TitleLabel.TextXAlignment = Enum.TextXAlignment.Left; TitleLabel.Parent = Header
	bind(TitleLabel, "TextColor3", "TextMain")

	local TagLabel = Instance.new("TextLabel"); TagLabel.Size = UDim2.fromOffset(120, 34); TagLabel.Position = UDim2.new(1, -186, 0, 0); TagLabel.BackgroundTransparency = 1; TagLabel.ZIndex = 9
	TagLabel.Text = opts.Tag or "LockinSense [CONSOLE]"; TagLabel.Font = Enum.Font.GothamBold; TagLabel.TextSize = 10; TagLabel.TextXAlignment = Enum.TextXAlignment.Right; TagLabel.Parent = Header
	bind(TagLabel, "TextColor3", "Accent")

	local MinBtn = Instance.new("TextButton"); MinBtn.Size = UDim2.fromOffset(22, 34); MinBtn.Position = UDim2.new(1, -44, 0, 0); MinBtn.BackgroundTransparency = 1; MinBtn.Text = "–"; MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextSize = 14; MinBtn.ZIndex = 9; MinBtn.Parent = Header; bind(MinBtn, "TextColor3", "TextDim")
	local MaxBtn = Instance.new("TextButton"); MaxBtn.Size = UDim2.fromOffset(22, 34); MaxBtn.Position = UDim2.new(1, -22, 0, 0); MaxBtn.BackgroundTransparency = 1; MaxBtn.Text = "+"; MaxBtn.Font = Enum.Font.GothamBold; MaxBtn.TextSize = 14; MaxBtn.ZIndex = 9; MaxBtn.Parent = Header; bind(MaxBtn, "TextColor3", "TextDim")

	local ContentClip = Instance.new("Frame")
	ContentClip.Name = "ContentClip"
	ContentClip.Size = UDim2.new(1, 0, 1, -64)
	ContentClip.Position = UDim2.fromOffset(0, 34)
	ContentClip.BackgroundTransparency = 1
	ContentClip.ClipsDescendants = true
	ContentClip.ZIndex = 7
	ContentClip.Parent = MainFrame

	local OutputScroll = Instance.new("ScrollingFrame")
	OutputScroll.Size = UDim2.new(1, -16, 1, -12); OutputScroll.Position = UDim2.fromOffset(10, 6)
	OutputScroll.BackgroundTransparency = 1; OutputScroll.BorderSizePixel = 0; OutputScroll.ScrollBarThickness = 5; OutputScroll.ZIndex = 8
	OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; OutputScroll.CanvasSize = UDim2.new(0, 0, 0, 0); OutputScroll.Parent = ContentClip
	local OutputLayout = Instance.new("UIListLayout"); OutputLayout.SortOrder = Enum.SortOrder.LayoutOrder; OutputLayout.Padding = UDim.new(0, 3); OutputLayout.Parent = OutputScroll

	local InputFrame = Instance.new("Frame"); InputFrame.Size = UDim2.new(1, 0, 0, 30); InputFrame.Position = UDim2.new(0, 0, 1, -30); InputFrame.BorderSizePixel = 0; InputFrame.ZIndex = 8; InputFrame.Parent = MainFrame
	bind(InputFrame, "BackgroundColor3", "Header")
	local InputLine = Instance.new("Frame"); InputLine.Size = UDim2.new(1, 0, 0, 1); InputLine.BorderSizePixel = 0; InputLine.ZIndex = 9; InputLine.Parent = InputFrame
	bind(InputLine, "BackgroundColor3", "Border")

	local CommandBox = Instance.new("TextBox")
	CommandBox.Size = UDim2.new(1, -24, 1, 0); CommandBox.Position = UDim2.fromOffset(12, 0); CommandBox.BackgroundTransparency = 1; CommandBox.ZIndex = 9
	CommandBox.PlaceholderText = "type a command... (>help)"
	CommandBox.Text = ""; CommandBox.Font = Enum.Font.Code; CommandBox.TextSize = 11; CommandBox.TextXAlignment = Enum.TextXAlignment.Left; CommandBox.ClearTextOnFocus = false; CommandBox.Parent = InputFrame
	bind(CommandBox, "TextColor3", "TextMain"); bind(CommandBox, "PlaceholderColor3", "TextMuted")

	local downloadedAsset = ensureAsset(folder, OwnerLock.MascotFile, OwnerLock.MascotUrl)
	local ownerAsset = (type(opts.MascotAsset) == "string" and opts.MascotAsset ~= "" and opts.MascotAsset) or downloadedAsset
	local mascotAllowed = isOwner() and ownerAsset ~= ""
	local mascotEnabled = mascotAllowed and OwnerLock.MascotEnabled
	local mascotMode = string.lower(tostring(OwnerLock.MascotMode or "background"))
	if mascotMode ~= "background" and mascotMode ~= "corner" and mascotMode ~= "attached" then
		mascotMode = "background"
	end
	local mascotAlpha = math.clamp(tonumber(OwnerLock.MascotTransparency) or 0.52, 0, 1)

	local MascotFrame = Instance.new("ImageLabel")
	MascotFrame.Name = "OwnerMascot"
	MascotFrame.Active = false
	MascotFrame.BackgroundTransparency = 1
	MascotFrame.ScaleType = Enum.ScaleType.Fit
	MascotFrame.Image = mascotAllowed and ownerAsset or ""
	MascotFrame.ImageColor3 = Color3.new(1, 1, 1)
	MascotFrame.ImageTransparency = mascotAlpha
	MascotFrame.Visible = false

	local MascotShade = Instance.new("UIGradient")
	MascotShade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.75, 0.25),
		NumberSequenceKeypoint.new(1, 0.55),
	})
	MascotShade.Rotation = 90
	MascotShade.Parent = MascotFrame

	local function syncMascot()
		if not mascotAllowed then
			MascotFrame.Visible = false
			return
		end
		MascotFrame.Active = false
		if mascotMode == "background" then
			MascotFrame.Parent = ContentClip
			MascotFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			MascotFrame.Position = UDim2.fromScale(0.5, 0.5)
			MascotFrame.Size = UDim2.new(0.72, 0, 0.88, 0)
			MascotFrame.ScaleType = Enum.ScaleType.Fit
			MascotFrame.ImageTransparency = mascotAlpha
			MascotFrame.ZIndex = 6
			MascotShade.Enabled = true
			MascotFrame.Visible = MainFrame.Visible and mascotEnabled
		elseif mascotMode == "corner" then
			MascotFrame.Parent = ScreenGui
			MascotFrame.AnchorPoint = OwnerLock.CornerAnchor
			MascotFrame.Position = OwnerLock.CornerPosition
			MascotFrame.Size = OwnerLock.CornerSize
			MascotFrame.ScaleType = Enum.ScaleType.Fit
			MascotFrame.ImageTransparency = 0.04
			MascotFrame.ZIndex = 16
			MascotShade.Enabled = false
			MascotFrame.Visible = MainFrame.Visible and mascotEnabled
		else
			MascotFrame.Parent = ContentClip
			MascotFrame.AnchorPoint = Vector2.new(1, 1)
			MascotFrame.Position = UDim2.new(1, -8, 1, -6)
			MascotFrame.Size = OwnerLock.AttachedSize
			MascotFrame.ScaleType = Enum.ScaleType.Fit
			MascotFrame.ImageTransparency = 0.08
			MascotFrame.ZIndex = 6
			MascotShade.Enabled = false
			MascotFrame.Visible = MainFrame.Visible and mascotEnabled
		end
	end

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

	api:RegisterConnection(MainFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(syncMascot))
	api:RegisterConnection(MainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncMascot))
	api:RegisterConnection(MainFrame:GetPropertyChangedSignal("Visible"):Connect(syncMascot))

	function api:SetMascotEnabled(state)
		if not mascotAllowed then return false end
		mascotEnabled = not not state
		syncMascot()
		return true
	end

	function api:SetMascotMode(mode)
		if not mascotAllowed then return false end
		local m = string.lower(tostring(mode or ""))
		if m ~= "background" and m ~= "attached" and m ~= "corner" then return false end
		mascotMode = m
		syncMascot()
		return true
	end

	function api:SetMascotAlpha(alpha)
		if not mascotAllowed then return false end
		local n = tonumber(alpha)
		if not n then return false end
		mascotAlpha = math.clamp(n, 0, 1)
		syncMascot()
		return true
	end

	function api:ResetMascot()
		if not mascotAllowed then return false end
		syncMascot()
		return true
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
		left.TextColor3 = accentCmd and Colors.Accent or Colors.TextMain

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
			if entry.inst and entry.inst.Parent then entry.inst[entry.prop] = Colors[entry.key] end
		end
		for _, rb in ipairs(rowBindings) do
			if rb.left and rb.left.Parent then
				rb.left.TextColor3 = rb.accent and Colors.Accent or Colors.TextMain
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
	local normalSize = UDim2.fromOffset(540, 325)
	local expandedSize = UDim2.fromOffset(680, 420)
	local miniSize = UDim2.fromOffset(540, 34)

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
			if sub == "off" then
				api:Log(api:SetMascotEnabled(false) and "Mascot hidden." or "Owner locked.", "Accent")
			elseif sub == "on" then
				api:Log(api:SetMascotEnabled(true) and "Mascot shown." or "Owner locked.", "Accent")
			elseif sub == "mode" and (parts[3] == "background" or parts[3] == "attached" or parts[3] == "corner") then
				api:Log(api:SetMascotMode(parts[3]) and ("Mascot mode -> " .. parts[3]) or "Owner locked.", "Accent")
			elseif sub == "alpha" and parts[3] then
				api:Log(api:SetMascotAlpha(parts[3]) and ("Mascot alpha -> " .. tostring(mascotAlpha)) or "Owner locked.", "Accent")
			elseif sub == "reset" then
				api:Log(api:ResetMascot() and "Mascot position reset." or "Owner locked.", "TextMain")
			else
				api:Log(api:SetMascotEnabled(not mascotEnabled) and ("Mascot -> " .. tostring(mascotEnabled)) or "Owner locked.", "Accent")
			end
		elseif cmd == "unload" then
			api:UnloadAll()
		elseif api.Commands[cmd] then
			api.Commands[cmd](parts, api)
		else
			api:Log("Unknown command: " .. raw, "Accent")
		end
	end)

	task.spawn(function()
		local steps = {
			{ "Building Explorer", 0.35, 0.40 },
			{ "Loading saved theme: " .. themeName, 0.72, 0.40 },
			{ "Initializing console...", 1.00, 0.30 },
		}
		for _, s in ipairs(steps) do
			if not LoaderFrame.Parent then return end
			StatusLabel.Text = s[1]
			TweenService:Create(BarFill, TweenInfo.new(s[3], Enum.EasingStyle.Quad), { Size = UDim2.new(s[2], 0, 1, 0) }):Play()
			task.wait(s[3] + 0.06)
		end
		LoaderFrame.Visible = false
		TopDock.Visible = false
		MainFrame.Visible = false

		ConsolePill.Visible = true
		ConsolePill.Text = "Console"
		local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(ConsolePill, ti, { Position = UDim2.new(0.5, 0, 0, 6), BackgroundTransparency = 0.08, TextTransparency = 0 }):Play()
		TweenService:Create(PillStroke, ti, { Transparency = 0 }):Play()
	end)

	return api
end

return lockinsense
