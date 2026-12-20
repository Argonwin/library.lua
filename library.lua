local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local DefaultUser = LocalPlayer and LocalPlayer.Name or "worldwarrior10"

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
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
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
	agent = {
		BgDark      = Color3.fromRGB(16, 10, 10),
		BgMid       = Color3.fromRGB(26, 14, 14),
		Header      = Color3.fromRGB(20, 12, 12),
		Border      = Color3.fromRGB(58, 34, 34),
		Accent      = Color3.fromRGB(185, 55, 55),
		TextMain    = Color3.fromRGB(232, 228, 228),
		TextDim     = Color3.fromRGB(145, 132, 132),
		TextMuted   = Color3.fromRGB(105, 95, 95),
		ButtonBg    = Color3.fromRGB(28, 18, 18),
		GradA       = Color3.fromRGB(14, 10, 10),
		GradB       = Color3.fromRGB(48, 16, 16),
	},
	obsidian = {
		BgDark      = Color3.fromRGB(16, 16, 19),
		BgMid       = Color3.fromRGB(24, 24, 28),
		Header      = Color3.fromRGB(20, 20, 24),
		Border      = Color3.fromRGB(48, 48, 56),
		Accent      = Color3.fromRGB(120, 142, 225),
		TextMain    = Color3.fromRGB(230, 230, 234),
		TextDim     = Color3.fromRGB(144, 144, 154),
		TextMuted   = Color3.fromRGB(102, 102, 112),
		ButtonBg    = Color3.fromRGB(26, 26, 31),
		GradA       = Color3.fromRGB(14, 14, 17),
		GradB       = Color3.fromRGB(30, 34, 48),
	},
	emerald = {
		BgDark      = Color3.fromRGB(12, 17, 15),
		BgMid       = Color3.fromRGB(19, 26, 22),
		Header      = Color3.fromRGB(15, 21, 18),
		Border      = Color3.fromRGB(38, 58, 48),
		Accent      = Color3.fromRGB(58, 182, 120),
		TextMain    = Color3.fromRGB(226, 234, 230),
		TextDim     = Color3.fromRGB(134, 152, 142),
		TextMuted   = Color3.fromRGB(92, 108, 100),
		ButtonBg    = Color3.fromRGB(21, 30, 26),
		GradA       = Color3.fromRGB(11, 15, 13),
		GradB       = Color3.fromRGB(20, 42, 32),
	},
	amethyst = {
		BgDark      = Color3.fromRGB(16, 13, 21),
		BgMid       = Color3.fromRGB(24, 19, 30),
		Header      = Color3.fromRGB(20, 16, 26),
		Border      = Color3.fromRGB(54, 42, 68),
		Accent      = Color3.fromRGB(158, 104, 226),
		TextMain    = Color3.fromRGB(232, 226, 238),
		TextDim     = Color3.fromRGB(148, 138, 162),
		TextMuted   = Color3.fromRGB(106, 96, 118),
		ButtonBg    = Color3.fromRGB(27, 22, 35),
		GradA       = Color3.fromRGB(14, 12, 19),
		GradB       = Color3.fromRGB(36, 24, 52),
	},
	amber = {
		BgDark      = Color3.fromRGB(19, 15, 11),
		BgMid       = Color3.fromRGB(28, 22, 16),
		Header      = Color3.fromRGB(23, 18, 13),
		Border      = Color3.fromRGB(60, 48, 34),
		Accent      = Color3.fromRGB(216, 152, 54),
		TextMain    = Color3.fromRGB(236, 230, 220),
		TextDim     = Color3.fromRGB(158, 146, 128),
		TextMuted   = Color3.fromRGB(112, 102, 88),
		ButtonBg    = Color3.fromRGB(30, 24, 18),
		GradA       = Color3.fromRGB(16, 13, 10),
		GradB       = Color3.fromRGB(44, 32, 18),
	},
	nord = {
		BgDark      = Color3.fromRGB(19, 23, 29),
		BgMid       = Color3.fromRGB(27, 32, 40),
		Header      = Color3.fromRGB(23, 28, 35),
		Border      = Color3.fromRGB(52, 62, 76),
		Accent      = Color3.fromRGB(128, 180, 196),
		TextMain    = Color3.fromRGB(228, 232, 238),
		TextDim     = Color3.fromRGB(152, 162, 178),
		TextMuted   = Color3.fromRGB(108, 118, 134),
		ButtonBg    = Color3.fromRGB(29, 35, 44),
		GradA       = Color3.fromRGB(17, 20, 26),
		GradB       = Color3.fromRGB(34, 44, 56),
	},
	rose = {
		BgDark      = Color3.fromRGB(19, 13, 16),
		BgMid       = Color3.fromRGB(28, 19, 24),
		Header      = Color3.fromRGB(24, 16, 20),
		Border      = Color3.fromRGB(62, 40, 51),
		Accent      = Color3.fromRGB(214, 98, 136),
		TextMain    = Color3.fromRGB(236, 226, 231),
		TextDim     = Color3.fromRGB(158, 136, 146),
		TextMuted   = Color3.fromRGB(112, 94, 104),
		ButtonBg    = Color3.fromRGB(31, 21, 26),
		GradA       = Color3.fromRGB(17, 12, 14),
		GradB       = Color3.fromRGB(46, 22, 34),
	},
	cyber = {
		BgDark      = Color3.fromRGB(12, 16, 20),
		BgMid       = Color3.fromRGB(18, 24, 30),
		Header      = Color3.fromRGB(15, 20, 25),
		Border      = Color3.fromRGB(38, 58, 68),
		Accent      = Color3.fromRGB(52, 198, 210),
		TextMain    = Color3.fromRGB(226, 236, 238),
		TextDim     = Color3.fromRGB(132, 152, 158),
		TextMuted   = Color3.fromRGB(90, 108, 114),
		ButtonBg    = Color3.fromRGB(20, 27, 34),
		GradA       = Color3.fromRGB(11, 14, 18),
		GradB       = Color3.fromRGB(18, 40, 48),
	},
	monochrome = {
		BgDark      = Color3.fromRGB(16, 16, 16),
		BgMid       = Color3.fromRGB(24, 24, 24),
		Header      = Color3.fromRGB(20, 20, 20),
		Border      = Color3.fromRGB(54, 54, 54),
		Accent      = Color3.fromRGB(205, 205, 205),
		TextMain    = Color3.fromRGB(234, 234, 234),
		TextDim     = Color3.fromRGB(150, 150, 150),
		TextMuted   = Color3.fromRGB(104, 104, 104),
		ButtonBg    = Color3.fromRGB(27, 27, 27),
		GradA       = Color3.fromRGB(14, 14, 14),
		GradB       = Color3.fromRGB(34, 34, 34),
	},
	matcha = {
		BgDark      = Color3.fromRGB(17, 19, 14),
		BgMid       = Color3.fromRGB(25, 28, 21),
		Header      = Color3.fromRGB(21, 23, 17),
		Border      = Color3.fromRGB(52, 60, 44),
		Accent      = Color3.fromRGB(144, 184, 104),
		TextMain    = Color3.fromRGB(230, 234, 224),
		TextDim     = Color3.fromRGB(148, 158, 136),
		TextMuted   = Color3.fromRGB(104, 112, 96),
		ButtonBg    = Color3.fromRGB(28, 32, 24),
		GradA       = Color3.fromRGB(15, 17, 13),
		GradB       = Color3.fromRGB(34, 42, 27),
	},
	bloodmoon = {
		BgDark      = Color3.fromRGB(14, 9, 10),
		BgMid       = Color3.fromRGB(23, 13, 15),
		Header      = Color3.fromRGB(18, 11, 12),
		Border      = Color3.fromRGB(68, 30, 36),
		Accent      = Color3.fromRGB(212, 46, 66),
		TextMain    = Color3.fromRGB(236, 224, 226),
		TextDim     = Color3.fromRGB(154, 128, 132),
		TextMuted   = Color3.fromRGB(108, 86, 90),
		ButtonBg    = Color3.fromRGB(26, 15, 18),
		GradA       = Color3.fromRGB(12, 8, 9),
		GradB       = Color3.fromRGB(52, 14, 20),
	},
	graphite = {
		BgDark      = Color3.fromRGB(16, 16, 16),
		BgMid       = Color3.fromRGB(24, 24, 24),
		Header      = Color3.fromRGB(20, 20, 20),
		Border      = Color3.fromRGB(54, 54, 54),
		Accent      = Color3.fromRGB(205, 205, 205),
		TextMain    = Color3.fromRGB(234, 234, 234),
		TextDim     = Color3.fromRGB(150, 150, 150),
		TextMuted   = Color3.fromRGB(104, 104, 104),
		ButtonBg    = Color3.fromRGB(27, 27, 27),
		GradA       = Color3.fromRGB(14, 14, 14),
		GradB       = Color3.fromRGB(34, 34, 34),
	},
}

local lockinsense = {
	Version = "3.0-console",
	Themes = Themes,
}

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

	-- 0. Top Pill (starts "Console", changes to "Close" when dock is open)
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

	local PillStroke = Instance.new("UIStroke")
	PillStroke.Thickness = 1
	PillStroke.Transparency = 1
	PillStroke.Parent = ConsolePill
	bind(PillStroke, "Color", "Border")
	Instance.new("UICorner", ConsolePill).CornerRadius = UDim.new(0, 3)

	-- 1. Splash ("Console +++")
	local LoaderFrame = Instance.new("Frame")
	LoaderFrame.Name = "LoaderFrame"
	LoaderFrame.Size = UDim2.fromOffset(310, 175)
	LoaderFrame.Position = UDim2.fromScale(0.5, 0.5)
	LoaderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	LoaderFrame.BorderSizePixel = 0
	LoaderFrame.Parent = ScreenGui
	bind(LoaderFrame, "BackgroundColor3", "BgDark")
	local LoaderStroke = Instance.new("UIStroke")
	LoaderStroke.Thickness = 1
	LoaderStroke.Parent = LoaderFrame
	bind(LoaderStroke, "Color", "Border")
	local LoaderGrad = Instance.new("UIGradient")
	LoaderGrad.Rotation = 35
	LoaderGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Colors.GradA),
		ColorSequenceKeypoint.new(1, Colors.GradB),
	})
	LoaderGrad.Parent = LoaderFrame

	local function lLbl(txt, y, sz, bold, key, xAlign)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -36, 0, sz + 8)
		l.Position = UDim2.fromOffset(22, y)
		l.BackgroundTransparency = 1
		l.Text = txt
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
		l.TextSize = sz
		l.TextXAlignment = xAlign or Enum.TextXAlignment.Left
		l.Parent = LoaderFrame
		bind(l, "TextColor3", key)
		return l
	end
	lLbl("Console +++", 26, 18, true, "TextMain")
	lLbl(opts.Subtitle or "Winhvh universal console", 52, 10, false, "TextDim")
	local StatusLabel = lLbl("Building Explorer", 108, 10, false, "TextDim")

	local BarBg = Instance.new("Frame")
	BarBg.Size = UDim2.new(1, -44, 0, 3)
	BarBg.Position = UDim2.fromOffset(22, 128)
	BarBg.BackgroundColor3 = Color3.fromRGB(45, 28, 28)
	BarBg.BorderSizePixel = 0
	BarBg.Parent = LoaderFrame

	local BarFill = Instance.new("Frame")
	BarFill.Size = UDim2.new(0, 0, 1, 0)
	BarFill.BorderSizePixel = 0
	BarFill.Parent = BarBg
	bind(BarFill, "BackgroundColor3", "Accent")

	local CreditLbl = Instance.new("TextLabel")
	CreditLbl.Size = UDim2.new(1, -24, 0, 14)
	CreditLbl.Position = UDim2.new(0, 12, 1, -18)
	CreditLbl.BackgroundTransparency = 1
	CreditLbl.Text = opts.Credit or "created by @chromemyheart"
	CreditLbl.Font = Enum.Font.Gotham
	CreditLbl.TextSize = 9
	CreditLbl.TextXAlignment = Enum.TextXAlignment.Right
	CreditLbl.Parent = LoaderFrame
	bind(CreditLbl, "TextColor3", "TextMuted")

	-- 2. Dropdown Dock directly under the pill (hidden until pill is clicked)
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
	local DockStroke = Instance.new("UIStroke")
	DockStroke.Thickness = 1
	DockStroke.Parent = TopDock
	bind(DockStroke, "Color", "Border")
	Instance.new("UICorner", TopDock).CornerRadius = UDim.new(0, 4)

	local function makeDockBtn(text, iconText, x, colorKey)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(54, 40)
		b.Position = UDim2.fromOffset(x, 6)
		b.BackgroundTransparency = 1
		b.Text = ""
		b.ZIndex = 23
		b.Parent = TopDock

		local ic = Instance.new("TextLabel")
		ic.Size = UDim2.new(1, 0, 0, 20)
		ic.BackgroundTransparency = 1
		ic.Text = iconText
		ic.Font = Enum.Font.GothamBold
		ic.TextSize = 14
		ic.ZIndex = 23
		ic.Parent = b
		bind(ic, "TextColor3", colorKey or "TextMain")

		local tx = Instance.new("TextLabel")
		tx.Size = UDim2.new(1, 0, 0, 14)
		tx.Position = UDim2.fromOffset(0, 22)
		tx.BackgroundTransparency = 1
		tx.Text = text
		tx.Font = Enum.Font.Gotham
		tx.TextSize = 9
		tx.ZIndex = 23
		tx.Parent = b
		bind(tx, "TextColor3", colorKey or "TextDim")
		return b
	end

	local ConsoleDockBtn  = makeDockBtn("console",  "📄", 6)
	local SettingsDockBtn = makeDockBtn("settings", "⚙",  66)
	local UnloadDockBtn   = makeDockBtn("unload",   "✕",  126, "Accent")

	-- 3. Console Window
	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.Size = UDim2.fromOffset(510, 310)
	MainFrame.Position = UDim2.fromScale(0.5, 0.5)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BorderSizePixel = 0
	MainFrame.Visible = false
	MainFrame.ClipsDescendants = true
	MainFrame.Parent = ScreenGui
	bind(MainFrame, "BackgroundColor3", "BgDark")
	local MainStroke = Instance.new("UIStroke")
	MainStroke.Thickness = 1
	MainStroke.Parent = MainFrame
	bind(MainStroke, "Color", "Border")

	local Header = Instance.new("Frame")
	Header.Size = UDim2.new(1, 0, 0, 34)
	Header.BorderSizePixel = 0
	Header.Parent = MainFrame
	bind(Header, "BackgroundColor3", "Header")
	makeDraggable(MainFrame, Header)

	local HeaderLine = Instance.new("Frame")
	HeaderLine.Size = UDim2.new(1, 0, 0, 1)
	HeaderLine.Position = UDim2.new(0, 0, 1, -1)
	HeaderLine.BorderSizePixel = 0
	HeaderLine.Parent = Header
	bind(HeaderLine, "BackgroundColor3", "Border")

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(0.55, 0, 1, 0)
	TitleLabel.Position = UDim2.fromOffset(12, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.RichText = true
	TitleLabel.Text = string.format('<b>%s</b> <font color="#9a8b8b">: %s</font>', opts.Title or "Winhvh", username)
	TitleLabel.Font = Enum.Font.Gotham
	TitleLabel.TextSize = 12
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Parent = Header
	bind(TitleLabel, "TextColor3", "TextMain")

	local TagLabel = Instance.new("TextLabel")
	TagLabel.Size = UDim2.fromOffset(96, 34)
	TagLabel.Position = UDim2.new(1, -212, 0, 0)
	TagLabel.BackgroundTransparency = 1
	TagLabel.Text = opts.Tag or "LockinSense [CONSOLE]"
	TagLabel.Font = Enum.Font.GothamBold
	TagLabel.TextSize = 10
	TagLabel.TextXAlignment = Enum.TextXAlignment.Right
	TagLabel.Parent = Header
	bind(TagLabel, "TextColor3", "Accent")

	local SettingsBtn = Instance.new("TextButton")
	SettingsBtn.Size = UDim2.fromOffset(62, 20)
	SettingsBtn.Position = UDim2.new(1, -110, 0.5, -10)
	SettingsBtn.BorderSizePixel = 0
	SettingsBtn.Text = "Settings"
	SettingsBtn.Font = Enum.Font.Code
	SettingsBtn.TextSize = 10
	SettingsBtn.Parent = Header
	bind(SettingsBtn, "BackgroundColor3", "ButtonBg")
	bind(SettingsBtn, "TextColor3", "TextMain")
	local SettingsStroke = Instance.new("UIStroke")
	SettingsStroke.Thickness = 1
	SettingsStroke.Parent = SettingsBtn
	bind(SettingsStroke, "Color", "Border")

	local MinBtn = Instance.new("TextButton")
	MinBtn.Size = UDim2.fromOffset(22, 34)
	MinBtn.Position = UDim2.new(1, -44, 0, 0)
	MinBtn.BackgroundTransparency = 1
	MinBtn.Text = "–"
	MinBtn.Font = Enum.Font.GothamBold
	MinBtn.TextSize = 14
	MinBtn.Parent = Header
	bind(MinBtn, "TextColor3", "TextDim")

	local MaxBtn = Instance.new("TextButton")
	MaxBtn.Size = UDim2.fromOffset(22, 34)
	MaxBtn.Position = UDim2.new(1, -22, 0, 0)
	MaxBtn.BackgroundTransparency = 1
	MaxBtn.Text = "+"
	MaxBtn.Font = Enum.Font.GothamBold
	MaxBtn.TextSize = 14
	MaxBtn.Parent = Header
	bind(MaxBtn, "TextColor3", "TextDim")

	local OutputScroll = Instance.new("ScrollingFrame")
	OutputScroll.Size = UDim2.new(1, -12, 1, -76)
	OutputScroll.Position = UDim2.fromOffset(8, 40)
	OutputScroll.BackgroundTransparency = 1
	OutputScroll.BorderSizePixel = 0
	OutputScroll.ScrollBarThickness = 5
	OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	OutputScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	OutputScroll.Parent = MainFrame

	local OutputLayout = Instance.new("UIListLayout")
	OutputLayout.SortOrder = Enum.SortOrder.LayoutOrder
	OutputLayout.Padding = UDim.new(0, 4)
	OutputLayout.Parent = OutputScroll

	local InputFrame = Instance.new("Frame")
	InputFrame.Size = UDim2.new(1, 0, 0, 30)
	InputFrame.Position = UDim2.new(0, 0, 1, -30)
	InputFrame.BorderSizePixel = 0
	InputFrame.Parent = MainFrame
	bind(InputFrame, "BackgroundColor3", "Header")

	local InputLine = Instance.new("Frame")
	InputLine.Size = UDim2.new(1, 0, 0, 1)
	InputLine.BorderSizePixel = 0
	InputLine.Parent = InputFrame
	bind(InputLine, "BackgroundColor3", "Border")

	local CommandBox = Instance.new("TextBox")
	CommandBox.Size = UDim2.new(1, -24, 1, 0)
	CommandBox.Position = UDim2.fromOffset(12, 0)
	CommandBox.BackgroundTransparency = 1
	CommandBox.PlaceholderText = "type a command... (>help, >themes, >theme <name>)"
	CommandBox.Text = ""
	CommandBox.Font = Enum.Font.Code
	CommandBox.TextSize = 11
	CommandBox.TextXAlignment = Enum.TextXAlignment.Left
	CommandBox.ClearTextOnFocus = false
	CommandBox.Parent = InputFrame
	bind(CommandBox, "TextColor3", "TextMain")
	bind(CommandBox, "PlaceholderColor3", "TextMuted")

	-- Settings Drawer (Themes + Config + Credits)
	local Drawer = Instance.new("ScrollingFrame")
	Drawer.Size = UDim2.new(0, 184, 1, -74)
	Drawer.Position = UDim2.new(1, -190, 0, 38)
	Drawer.BorderSizePixel = 0
	Drawer.ScrollBarThickness = 3
	Drawer.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Drawer.CanvasSize = UDim2.new(0, 0, 0, 0)
	Drawer.Visible = false
	Drawer.ZIndex = 12
	Drawer.Parent = MainFrame
	bind(Drawer, "BackgroundColor3", "Header")
	local DrawerStroke = Instance.new("UIStroke")
	DrawerStroke.Thickness = 1
	DrawerStroke.Parent = Drawer
	bind(DrawerStroke, "Color", "Border")

	local dLay = Instance.new("UIListLayout")
	dLay.SortOrder = Enum.SortOrder.LayoutOrder
	dLay.Padding = UDim.new(0, 4)
	dLay.Parent = Drawer
	local dPad = Instance.new("UIPadding")
	dPad.PaddingTop = UDim.new(0, 6); dPad.PaddingLeft = UDim.new(0, 6); dPad.PaddingRight = UDim.new(0, 6); dPad.PaddingBottom = UDim.new(0, 6)
	dPad.Parent = Drawer

	local api = {
		ScreenGui = ScreenGui,
		Commands = {},
		Cleanups = {},
		Connections = {},
		Threads = {},
		Themes = Themes,
		CurrentTheme = themeName,
		Credits = opts.Credits or { opts.Title or "LockinSense", opts.Credit or "created by @chromemyheart" },
		Unloaded = false,
	}

	local dOrder = 0
	local function addDrawerLabel(text)
		dOrder += 1
		local l = Instance.new("TextLabel")
		l.LayoutOrder = dOrder; l.Size = UDim2.new(1, 0, 0, 14); l.BackgroundTransparency = 1
		l.Text = text; l.Font = Enum.Font.Code; l.TextSize = 10; l.TextXAlignment = Enum.TextXAlignment.Left; l.ZIndex = 13; l.Parent = Drawer
		bind(l, "TextColor3", "Accent")
	end
	local function addDrawerBtn(text, fn, colorKey)
		dOrder += 1
		local b = Instance.new("TextButton")
		b.LayoutOrder = dOrder; b.Size = UDim2.new(1, 0, 0, 20); b.BorderSizePixel = 0
		b.Text = text; b.Font = Enum.Font.Code; b.TextSize = 10; b.ZIndex = 13; b.Parent = Drawer
		bind(b, "BackgroundColor3", "ButtonBg"); bind(b, "TextColor3", colorKey or "TextMain")
		local s = Instance.new("UIStroke"); s.Thickness = 1; s.Parent = b; bind(s, "Color", "Border")
		b.MouseButton1Click:Connect(fn)
	end

	dOrder += 1
	local CfgBox = Instance.new("TextBox")
	CfgBox.LayoutOrder = dOrder; CfgBox.Size = UDim2.new(1, 0, 0, 20); CfgBox.BorderSizePixel = 0
	CfgBox.Text = "default"; CfgBox.Font = Enum.Font.Code; CfgBox.TextSize = 10; CfgBox.ClearTextOnFocus = false; CfgBox.ZIndex = 13; CfgBox.Parent = Drawer
	bind(CfgBox, "BackgroundColor3", "ButtonBg"); bind(CfgBox, "TextColor3", "TextMain")
	local cs = Instance.new("UIStroke"); cs.Thickness = 1; cs.Parent = CfgBox; bind(cs, "Color", "Border")

	local lineOrder = 0
	function api:Log(text, color)
		if self.Unloaded or not OutputScroll.Parent then return end
		lineOrder += 1
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = lineOrder; lbl.Size = UDim2.new(1, -8, 0, 0); lbl.AutomaticSize = Enum.AutomaticSize.Y
		lbl.BackgroundTransparency = 1; lbl.Text = "> " .. tostring(text); lbl.TextColor3 = color or Colors.TextDim
		lbl.Font = Enum.Font.Code; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextWrapped = true; lbl.Parent = OutputScroll
		task.defer(function()
			if OutputScroll.Parent then OutputScroll.CanvasPosition = Vector2.new(0, OutputScroll.AbsoluteCanvasSize.Y) end
		end)
	end

	function api:SetTheme(name, saveDefault)
		local key = string.lower(tostring(name or ""))
		local t = Themes[key]
		if not t then return false end
		Colors = t
		self.CurrentTheme = key
		lockinsense.CurrentTheme = key
		for _, entry in ipairs(bindings) do
			if entry.inst and entry.inst.Parent then entry.inst[entry.prop] = Colors[entry.key] end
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

	addDrawerLabel("CONFIG")
	addDrawerBtn("Save", function() local ok, e = api:SaveConfig(CfgBox.Text); api:Log(ok and ("Saved: " .. CfgBox.Text) or tostring(e), ok and Colors.TextMain or Colors.Accent) end)
	addDrawerBtn("Load", function() local ok, e = api:LoadConfig(CfgBox.Text); api:Log(ok and ("Loaded: " .. CfgBox.Text) or tostring(e), ok and Colors.TextMain or Colors.Accent) end)
	addDrawerBtn("Delete", function() local ok, e = api:DeleteConfig(CfgBox.Text); api:Log(ok and ("Deleted: " .. CfgBox.Text) or tostring(e), ok and Colors.TextMain or Colors.Accent) end)
	addDrawerLabel("THEMES")
	for _, tName in ipairs(self:GetThemes()) do
		addDrawerBtn(tName, function() api:SetTheme(tName, false); api:Log("Theme -> " .. tName, Colors.Accent) end)
	end
	addDrawerBtn("Save Default", function() api:SetTheme(api.CurrentTheme, true); api:Log("Saved default theme: " .. api.CurrentTheme, Colors.Accent) end)
	addDrawerLabel("CREDITS")
	dOrder += 1
	local CreditsLbl = Instance.new("TextLabel")
	CreditsLbl.LayoutOrder = dOrder; CreditsLbl.Size = UDim2.new(1, 0, 0, 0); CreditsLbl.AutomaticSize = Enum.AutomaticSize.Y; CreditsLbl.BackgroundTransparency = 1
	CreditsLbl.Text = table.concat(api.Credits, "\n"); CreditsLbl.Font = Enum.Font.Code; CreditsLbl.TextSize = 10; CreditsLbl.TextXAlignment = Enum.TextXAlignment.Left; CreditsLbl.TextWrapped = true; CreditsLbl.ZIndex = 13; CreditsLbl.Parent = Drawer
	bind(CreditsLbl, "TextColor3", "TextDim")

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

	local function setDrawerOpen(open)
		Drawer.Visible = not not open
		OutputScroll.Size = Drawer.Visible and UDim2.new(1, -208, 1, -76) or UDim2.new(1, -12, 1, -76)
		SettingsBtn.Text = Drawer.Visible and "Close" or "Settings"
	end

	local function setDockOpen(open)
		if api.Unloaded then return end
		TopDock.Visible = not not open
		ConsolePill.Text = TopDock.Visible and "Close" or "Console"
	end

	ConsolePill.MouseButton1Click:Connect(function()
		setDockOpen(not TopDock.Visible)
	end)

	ConsoleDockBtn.MouseButton1Click:Connect(function()
		MainFrame.Visible = not MainFrame.Visible
		if not MainFrame.Visible then setDrawerOpen(false) end
		setDockOpen(false)
	end)

	SettingsDockBtn.MouseButton1Click:Connect(function()
		MainFrame.Visible = true
		setDrawerOpen(not Drawer.Visible)
		setDockOpen(false)
	end)

	UnloadDockBtn.MouseButton1Click:Connect(function()
		setDockOpen(false)
		api:Log("Unloading LockinSense...", Colors.Accent)
		api:UnloadAll()
	end)

	SettingsBtn.MouseButton1Click:Connect(function()
		setDrawerOpen(not Drawer.Visible)
	end)

	local minimized, expanded = false, false
	local normalSize = UDim2.fromOffset(510, 310)
	MinBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		local target = minimized and UDim2.fromOffset(MainFrame.Size.X.Offset, 34) or (expanded and UDim2.fromOffset(680, 420) or normalSize)
		TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = target }):Play()
	end)
	MaxBtn.MouseButton1Click:Connect(function()
		if minimized then minimized = false end
		expanded = not expanded
		local target = expanded and UDim2.fromOffset(680, 420) or normalSize
		TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = target }):Play()
	end)

	local keybind = opts.Keybind or Enum.KeyCode.RightControl
	local keyConn = UserInputService.InputBegan:Connect(function(input, gp)
		if api.Unloaded or gp then return end
		if input.KeyCode == keybind then
			if TopDock.Visible then
				setDockOpen(false)
			else
				MainFrame.Visible = not MainFrame.Visible
				if not MainFrame.Visible then setDrawerOpen(false) end
			end
		end
	end)
	api:RegisterConnection(keyConn)

	CommandBox.FocusLost:Connect(function(enter)
		if not enter then return end
		local raw = CommandBox.Text; CommandBox.Text = ""
		if raw == "" then return end
		local parts = string.lower(raw:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^>", "")):split(" ")
		local cmd = parts[1]
		if cmd == "help" then
			api:Log("Commands: >help, >clear, >info, >credits, >close, >themes, >theme <name>, >unload", Colors.TextMain)
		elseif cmd == "clear" then
			for _, c in ipairs(OutputScroll:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
			lineOrder = 0; api:Log("Console cleared", Colors.TextDim)
		elseif cmd == "info" then
			api:Log("LockinSense " .. lockinsense.Version .. " | User: " .. username .. " | Theme: " .. tostring(api.CurrentTheme), Colors.Accent)
		elseif cmd == "credits" then
			for _, line in ipairs(api.Credits) do api:Log(line, Colors.TextMain) end
		elseif cmd == "close" then
			MainFrame.Visible = false; setDrawerOpen(false)
		elseif cmd == "themes" then
			api:Log("Themes: " .. table.concat(lockinsense:GetThemes(), ", "), Colors.TextMain)
		elseif cmd == "theme" and parts[2] then
			api:Log(api:SetTheme(parts[2], false) and ("Theme -> " .. parts[2]) or ("Unknown theme: " .. parts[2]), Colors.Accent)
		elseif cmd == "unload" then
			api:UnloadAll()
		elseif api.Commands[cmd] then
			api.Commands[cmd](parts, api)
		else
			api:Log("Unknown command: " .. raw, Colors.Accent)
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
		setDrawerOpen(false)

		ConsolePill.Visible = true
		ConsolePill.Text = "Console"
		local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(ConsolePill, ti, { Position = UDim2.new(0.5, 0, 0, 6), BackgroundTransparency = 0.08, TextTransparency = 0 }):Play()
		TweenService:Create(PillStroke, ti, { Transparency = 0 }):Play()

		api:Log("Loaded theme: " .. themeName, Colors.TextMain)
		api:Log("Welcome " .. username .. ". Type >help for commands.", Colors.TextDim)
	end)

	return api
end

return lockinsense
