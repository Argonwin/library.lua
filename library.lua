local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local DefaultUser = LocalPlayer and LocalPlayer.Name or "worldwarrior10"

local lockinsense = {
	Version = "3.0-console",
	CurrentTheme = "agent",
	Themes = {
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
			ButtonHover = Color3.fromRGB(45, 28, 28),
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
			ButtonHover = Color3.fromRGB(38, 38, 46),
			GradA       = Color3.fromRGB(14, 14, 17),
			GradB       = Color3.fromRGB(30, 34, 48),
		},
		linoria = {
			BgDark      = Color3.fromRGB(17, 17, 18),
			BgMid       = Color3.fromRGB(25, 25, 27),
			Header      = Color3.fromRGB(21, 21, 23),
			Border      = Color3.fromRGB(46, 46, 50),
			Accent      = Color3.fromRGB(68, 148, 220),
			TextMain    = Color3.fromRGB(232, 232, 235),
			TextDim     = Color3.fromRGB(146, 146, 152),
			TextMuted   = Color3.fromRGB(104, 104, 110),
			ButtonBg    = Color3.fromRGB(28, 28, 31),
			ButtonHover = Color3.fromRGB(40, 40, 45),
			GradA       = Color3.fromRGB(15, 15, 16),
			GradB       = Color3.fromRGB(26, 36, 48),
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
			ButtonHover = Color3.fromRGB(32, 46, 39),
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
			ButtonHover = Color3.fromRGB(40, 32, 52),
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
			ButtonHover = Color3.fromRGB(44, 35, 26),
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
			ButtonHover = Color3.fromRGB(41, 49, 62),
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
			ButtonHover = Color3.fromRGB(45, 31, 38),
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
			ButtonHover = Color3.fromRGB(30, 40, 49),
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
			ButtonHover = Color3.fromRGB(40, 40, 40),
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
			ButtonHover = Color3.fromRGB(40, 46, 35),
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
			ButtonHover = Color3.fromRGB(40, 23, 27),
			GradA       = Color3.fromRGB(12, 8, 9),
			GradB       = Color3.fromRGB(52, 14, 20),
		},
	},
}

local function makeDraggable(frame, dragHandle)
	dragHandle = dragHandle or frame
	local dragging, dragInput, dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

function lockinsense:GetThemes()
	local names = {}
	for k in pairs(self.Themes) do
		table.insert(names, k)
	end
	table.sort(names)
	return names
end

function lockinsense:Init(opts)
	opts = opts or {}
	local Username = opts.Username or DefaultUser
	local GUI_NAME = opts.Name or "LockinSenseUI"
	local okParent, ParentGui = pcall(function()
		return (gethui and gethui()) or CoreGui
	end)
	if not okParent or not ParentGui then
		ParentGui = LocalPlayer and LocalPlayer:WaitForChild("PlayerGui")
	end

	local existing = ParentGui:FindFirstChild(GUI_NAME)
	if existing then
		existing:Destroy()
	end

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = GUI_NAME
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = ParentGui

	local themeName = string.lower(tostring(opts.Theme or "agent"))
	local Colors = self.Themes[themeName] or self.Themes.agent
	themeName = self.Themes[themeName] and themeName or "agent"

	local bindings = {}
	local function bind(inst, prop, key)
		table.insert(bindings, { inst = inst, prop = prop, key = key })
		inst[prop] = Colors[key]
		return inst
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
	ConsolePill.ZIndex = 20
	ConsolePill.Parent = ScreenGui
	bind(ConsolePill, "BackgroundColor3", "BgDark")
	bind(ConsolePill, "TextColor3", "TextMain")

	local PillStroke = Instance.new("UIStroke")
	PillStroke.Thickness = 1
	PillStroke.Transparency = 1
	PillStroke.Parent = ConsolePill
	bind(PillStroke, "Color", "Border")

	local PillCorner = Instance.new("UICorner")
	PillCorner.CornerRadius = UDim.new(0, 3)
	PillCorner.Parent = ConsolePill

	local function popConsolePill()
		ConsolePill.Visible = true
		ConsolePill.Position = UDim2.new(0.5, 0, 0, -24)
		ConsolePill.BackgroundTransparency = 1
		ConsolePill.TextTransparency = 1
		PillStroke.Transparency = 1

		local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(ConsolePill, tweenInfo, {
			Position = UDim2.new(0.5, 0, 0, 6),
			BackgroundTransparency = 0.08,
			TextTransparency = 0,
		}):Play()
		TweenService:Create(PillStroke, tweenInfo, { Transparency = 0 }):Play()
	end

	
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

	local LoaderGradient = Instance.new("UIGradient")
	LoaderGradient.Rotation = 35
	LoaderGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Colors.GradA),
		ColorSequenceKeypoint.new(1, Colors.GradB),
	})
	LoaderGradient.Parent = LoaderFrame

	local LoaderTitle = Instance.new("TextLabel")
	LoaderTitle.Size = UDim2.new(1, -36, 0, 28)
	LoaderTitle.Position = UDim2.fromOffset(22, 26)
	LoaderTitle.BackgroundTransparency = 1
	LoaderTitle.Text = "Console +++"
	LoaderTitle.Font = Enum.Font.GothamBold
	LoaderTitle.TextSize = 18
	LoaderTitle.TextXAlignment = Enum.TextXAlignment.Left
	LoaderTitle.Parent = LoaderFrame
	bind(LoaderTitle, "TextColor3", "TextMain")

	local LoaderSubtitle = Instance.new("TextLabel")
	LoaderSubtitle.Size = UDim2.new(1, -36, 0, 16)
	LoaderSubtitle.Position = UDim2.fromOffset(22, 52)
	LoaderSubtitle.BackgroundTransparency = 1
	LoaderSubtitle.Text = opts.Subtitle or "LockinSense console"
	LoaderSubtitle.Font = Enum.Font.Gotham
	LoaderSubtitle.TextSize = 10
	LoaderSubtitle.TextXAlignment = Enum.TextXAlignment.Left
	LoaderSubtitle.Parent = LoaderFrame
	bind(LoaderSubtitle, "TextColor3", "TextDim")

	local StatusLabel = Instance.new("TextLabel")
	StatusLabel.Size = UDim2.new(1, -44, 0, 16)
	StatusLabel.Position = UDim2.fromOffset(22, 108)
	StatusLabel.BackgroundTransparency = 1
	StatusLabel.Text = "Building Explorer"
	StatusLabel.Font = Enum.Font.Gotham
	StatusLabel.TextSize = 10
	StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	StatusLabel.Parent = LoaderFrame
	bind(StatusLabel, "TextColor3", "TextDim")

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

	local VersionLabel = Instance.new("TextLabel")
	VersionLabel.Size = UDim2.new(1, -24, 0, 14)
	VersionLabel.Position = UDim2.new(0, 12, 1, -30)
	VersionLabel.BackgroundTransparency = 1
	VersionLabel.Text = self.Version
	VersionLabel.Font = Enum.Font.Gotham
	VersionLabel.TextSize = 9
	VersionLabel.TextXAlignment = Enum.TextXAlignment.Right
	VersionLabel.Parent = LoaderFrame
	bind(VersionLabel, "TextColor3", "TextMuted")

	local CreditLabel = Instance.new("TextLabel")
	CreditLabel.Size = UDim2.new(1, -24, 0, 14)
	CreditLabel.Position = UDim2.new(0, 12, 1, -18)
	CreditLabel.BackgroundTransparency = 1
	CreditLabel.Text = opts.Credit or "created by @chromemyheart"
	CreditLabel.Font = Enum.Font.Gotham
	CreditLabel.TextSize = 9
	CreditLabel.TextXAlignment = Enum.TextXAlignment.Right
	CreditLabel.Parent = LoaderFrame
	bind(CreditLabel, "TextColor3", "TextMuted")

	
	local TopDock = Instance.new("Frame")
	TopDock.Name = "TopDock"
	TopDock.Size = UDim2.fromOffset(122, 58)
	TopDock.Position = UDim2.new(0.5, 0, 0, 30)
	TopDock.AnchorPoint = Vector2.new(0.5, 0)
	TopDock.BackgroundTransparency = 0.08
	TopDock.BorderSizePixel = 0
	TopDock.Visible = false
	TopDock.Parent = ScreenGui
	bind(TopDock, "BackgroundColor3", "BgDark")

	local DockStroke = Instance.new("UIStroke")
	DockStroke.Thickness = 1
	DockStroke.Parent = TopDock
	bind(DockStroke, "Color", "Border")

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(1, 0, 0, 18)
	CloseBtn.BorderSizePixel = 0
	CloseBtn.Text = "Close"
	CloseBtn.Font = Enum.Font.Gotham
	CloseBtn.TextSize = 10
	CloseBtn.Parent = TopDock
	bind(CloseBtn, "BackgroundColor3", "Header")
	bind(CloseBtn, "TextColor3", "TextMain")

	local function createDockItem(name, text, iconText, xOffset, colorKey)
		local btn = Instance.new("TextButton")
		btn.Name = name
		btn.Size = UDim2.fromOffset(52, 34)
		btn.Position = UDim2.fromOffset(xOffset, 21)
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.Parent = TopDock

		local icon = Instance.new("TextLabel")
		icon.Size = UDim2.new(1, 0, 0, 20)
		icon.BackgroundTransparency = 1
		icon.Text = iconText
		icon.Font = Enum.Font.GothamBold
		icon.TextSize = 14
		icon.Parent = btn
		bind(icon, "TextColor3", colorKey or "TextMain")

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 12)
		lbl.Position = UDim2.fromOffset(0, 20)
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.Font = Enum.Font.Gotham
		lbl.TextSize = 9
		lbl.Parent = btn
		bind(lbl, "TextColor3", colorKey or "TextDim")

		return btn
	end

	local ConsoleDockBtn = createDockItem("ConsoleBtn", "console", "📄", 6)
	local UnloadDockBtn  = createDockItem("UnloadBtn", "unload", "✕", 64, "Accent")

	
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
	Header.Name = "Header"
	Header.Size = UDim2.new(1, 0, 0, 34)
	Header.BorderSizePixel = 0
	Header.Parent = MainFrame
	bind(Header, "BackgroundColor3", "Header")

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
	TitleLabel.Text = string.format('<b>%s</b> <font color="#9a8b8b">: %s</font>', opts.Title or "LockinSense", Username)
	TitleLabel.Font = Enum.Font.Gotham
	TitleLabel.TextSize = 12
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Parent = Header
	bind(TitleLabel, "TextColor3", "TextMain")

	local MacroLabel = Instance.new("TextLabel")
	MacroLabel.Size = UDim2.fromOffset(90, 34)
	MacroLabel.Position = UDim2.new(1, -206, 0, 0)
	MacroLabel.BackgroundTransparency = 1
	MacroLabel.Text = opts.Tag or "LockinSense [CONSOLE]"
	MacroLabel.Font = Enum.Font.GothamBold
	MacroLabel.TextSize = 10
	MacroLabel.TextXAlignment = Enum.TextXAlignment.Right
	MacroLabel.Parent = Header
	bind(MacroLabel, "TextColor3", "Accent")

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
	OutputScroll.Name = "OutputScroll"
	OutputScroll.Size = UDim2.new(1, -12, 1, -76)
	OutputScroll.Position = UDim2.fromOffset(8, 40)
	OutputScroll.BackgroundTransparency = 1
	OutputScroll.BorderSizePixel = 0
	OutputScroll.ScrollBarThickness = 5
	OutputScroll.ScrollBarImageColor3 = Color3.fromRGB(70, 48, 48)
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

	
	local Drawer = Instance.new("ScrollingFrame")
	Drawer.Name = "SettingsDrawer"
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

	local drawerLayout = Instance.new("UIListLayout")
	drawerLayout.SortOrder = Enum.SortOrder.LayoutOrder
	drawerLayout.Padding = UDim.new(0, 4)
	drawerLayout.Parent = Drawer
	local drawerPad = Instance.new("UIPadding")
	drawerPad.PaddingTop = UDim.new(0, 6)
	drawerPad.PaddingLeft = UDim.new(0, 6)
	drawerPad.PaddingRight = UDim.new(0, 6)
	drawerPad.PaddingBottom = UDim.new(0, 6)
	drawerPad.Parent = Drawer

	makeDraggable(MainFrame, Header)

	
	local api = {
		ScreenGui = ScreenGui,
		Commands = {},
		Cleanups = {},
		Connections = {},
		Threads = {},
		Themes = self.Themes,
		CurrentTheme = themeName,
		Credits = opts.Credits or {
			opts.Title or "LockinSense",
			opts.Credit or "created by @chromemyheart",
		},
		Unloaded = false,
	}
	self.CurrentTheme = themeName

	local dOrder = 0
	local function addDrawerHeader(text)
		dOrder += 1
		local l = Instance.new("TextLabel")
		l.LayoutOrder = dOrder
		l.Size = UDim2.new(1, 0, 0, 14)
		l.BackgroundTransparency = 1
		l.Text = text
		l.Font = Enum.Font.Code
		l.TextSize = 10
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.ZIndex = 13
		l.Parent = Drawer
		bind(l, "TextColor3", "Accent")
	end

	local function addDrawerBtn(text, fn, colorKey)
		dOrder += 1
		local b = Instance.new("TextButton")
		b.LayoutOrder = dOrder
		b.Size = UDim2.new(1, 0, 0, 20)
		b.BorderSizePixel = 0
		b.Text = text
		b.Font = Enum.Font.Code
		b.TextSize = 10
		b.ZIndex = 13
		b.Parent = Drawer
		bind(b, "BackgroundColor3", "ButtonBg")
		bind(b, "TextColor3", colorKey or "TextMain")
		local s = Instance.new("UIStroke")
		s.Thickness = 1
		s.Parent = b
		bind(s, "Color", "Border")
		b.MouseButton1Click:Connect(fn)
	end

	addDrawerHeader("THEMES")
	for _, tName in ipairs(self:GetThemes()) do
		addDrawerBtn(tName, function()
			api:SetTheme(tName)
			api:Log("Theme switched to: " .. tName, Colors.Accent)
		end)
	end

	addDrawerHeader("CREDITS")
	dOrder += 1
	local CreditsLbl = Instance.new("TextLabel")
	CreditsLbl.LayoutOrder = dOrder
	CreditsLbl.Size = UDim2.new(1, 0, 0, 0)
	CreditsLbl.AutomaticSize = Enum.AutomaticSize.Y
	CreditsLbl.BackgroundTransparency = 1
	CreditsLbl.Text = table.concat(api.Credits, "\n")
	CreditsLbl.Font = Enum.Font.Code
	CreditsLbl.TextSize = 10
	CreditsLbl.TextXAlignment = Enum.TextXAlignment.Left
	CreditsLbl.TextWrapped = true
	CreditsLbl.ZIndex = 13
	CreditsLbl.Parent = Drawer
	bind(CreditsLbl, "TextColor3", "TextDim")

	addDrawerHeader("SYSTEM")
	addDrawerBtn("Unload", function()
		api:UnloadAll()
	end, "Accent")

	local lineOrder = 0
	function api:Log(text, color)
		if self.Unloaded or not OutputScroll.Parent then return end
		lineOrder += 1
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = lineOrder
		lbl.Size = UDim2.new(1, -8, 0, 0)
		lbl.AutomaticSize = Enum.AutomaticSize.Y
		lbl.BackgroundTransparency = 1
		lbl.Text = "> " .. tostring(text)
		lbl.TextColor3 = color or Colors.TextDim
		lbl.Font = Enum.Font.Code
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextWrapped = true
		lbl.Parent = OutputScroll
		task.defer(function()
			if OutputScroll.Parent then
				OutputScroll.CanvasPosition = Vector2.new(0, OutputScroll.AbsoluteCanvasSize.Y)
			end
		end)
	end

	function api:RegisterCommand(name, fn)
		self.Commands[string.lower(tostring(name))] = fn
	end

	function api:RegisterCleanup(fn)
		if type(fn) == "function" then table.insert(self.Cleanups, fn) end
	end

	function api:RegisterConnection(conn)
		if conn and typeof(conn) == "RBXScriptConnection" then table.insert(self.Connections, conn) end
	end

	function api:RegisterThread(thread)
		if thread then table.insert(self.Threads, thread) end
	end

	function api:SetTheme(name)
		local key = string.lower(tostring(name))
		local t = self.Themes[key]
		if not t then return false end
		Colors = t
		self.CurrentTheme = key
		lockinsense.CurrentTheme = key
		for _, entry in ipairs(bindings) do
			if entry.inst and entry.inst.Parent then
				entry.inst[entry.prop] = Colors[entry.key]
			end
		end
		LoaderGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Colors.GradA),
			ColorSequenceKeypoint.new(1, Colors.GradB),
		})
		return true
	end

	api.GetThemes = function() return lockinsense:GetThemes() end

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

	-- Window controls
	local minimized = false
	local normalSize = UDim2.fromOffset(510, 310)
	local expanded = false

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

	SettingsBtn.MouseButton1Click:Connect(function()
		setDrawerOpen(not Drawer.Visible)
	end)

	CloseBtn.MouseButton1Click:Connect(function()
		TopDock.Visible = false
	end)

	-- Clicking the persistent "Console" pill toggles TopDock + console window
	ConsolePill.MouseButton1Click:Connect(function()
		if not TopDock.Visible then
			TopDock.Visible = true
			MainFrame.Visible = true
		else
			MainFrame.Visible = not MainFrame.Visible
			if not MainFrame.Visible then
				setDrawerOpen(false)
			end
		end
	end)

	ConsoleDockBtn.MouseButton1Click:Connect(function()
		MainFrame.Visible = not MainFrame.Visible
		if not MainFrame.Visible then
			setDrawerOpen(false)
		end
	end)

	UnloadDockBtn.MouseButton1Click:Connect(function()
		api:Log("Unloading LockinSense...", Colors.Accent)
		api:UnloadAll()
	end)

	local keybind = opts.Keybind or Enum.KeyCode.RightControl
	local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if api.Unloaded or gameProcessed then return end
		if input.KeyCode == keybind then
			MainFrame.Visible = not MainFrame.Visible
			if not MainFrame.Visible then
				setDrawerOpen(false)
				TopDock.Visible = false
			end
		end
	end)
	api:RegisterConnection(keyConn)

	CommandBox.FocusLost:Connect(function(enterPressed)
		if not enterPressed then return end
		local raw = CommandBox.Text
		CommandBox.Text = ""
		if raw == "" then return end

		local trimmed = raw:gsub("^%s+", ""):gsub("%s+$", "")
		local lower = string.lower(trimmed)
		local parts = lower:gsub("^>", ""):split(" ")
		local cmd = parts[1]

		if cmd == "help" then
			api:Log("Commands: >help, >clear, >info, >credits, >close, >themes, >theme <name>, >unload", Colors.TextMain)
		elseif cmd == "clear" then
			for _, child in ipairs(OutputScroll:GetChildren()) do
				if child:IsA("TextLabel") then child:Destroy() end
			end
			lineOrder = 0
			api:Log("Console cleared", Colors.TextDim)
		elseif cmd == "info" then
			api:Log("LockinSense " .. lockinsense.Version .. " | User: " .. Username .. " | Theme: " .. tostring(api.CurrentTheme), Colors.Accent)
		elseif cmd == "credits" then
			for _, line in ipairs(api.Credits) do
				api:Log(line, Colors.TextMain)
			end
		elseif cmd == "close" then
			MainFrame.Visible = false
			setDrawerOpen(false)
		elseif cmd == "themes" then
			api:Log("Themes: " .. table.concat(api:GetThemes(), ", "), Colors.TextMain)
		elseif cmd == "theme" and parts[2] then
			if api:SetTheme(parts[2]) then
				api:Log("Theme switched to: " .. parts[2], Colors.Accent)
			else
				api:Log("Unknown theme: " .. parts[2], Colors.Accent)
			end
		elseif cmd == "unload" then
			api:UnloadAll()
		elseif api.Commands[cmd] then
			api.Commands[cmd](parts, api)
		else
			api:Log("Unknown command: " .. raw .. " (try >help)", Colors.Accent)
		end
	end)

	-- Loading sequence -> hide LoaderFrame, pop ConsolePill, show dock + console
	task.spawn(function()
		local currentThemeLabel = tostring(api.CurrentTheme or themeName or "agent")
		local ok, err = pcall(function()
			local steps = {
				{ text = "Building Explorer", pct = 0.35, wait = 0.45 },
				{ text = "Loading saved theme: " .. currentThemeLabel, pct = 0.72, wait = 0.45 },
				{ text = "Initializing console...", pct = 1.00, wait = 0.35 },
			}

			for _, step in ipairs(steps) do
				if not LoaderFrame or not LoaderFrame.Parent then return end
				StatusLabel.Text = step.text
				TweenService:Create(BarFill, TweenInfo.new(step.wait, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.new(step.pct, 0, 1, 0)
				}):Play()
				task.wait(step.wait + 0.08)
			end
		end)

		if LoaderFrame and LoaderFrame.Parent then
			LoaderFrame.Visible = false
		end
		popConsolePill()
		TopDock.Visible = true
		MainFrame.Visible = true

		if not ok then
			api:Log("Loader warning: " .. tostring(err), Colors.Accent)
		end
		api:Log("Loaded saved theme: " .. currentThemeLabel, Colors.TextMain)
		api:Log("LockinSense loaded", Colors.TextDim)
		api:Log("Welcome " .. Username, Colors.TextDim)
		api:Log("Type >help for commands", Colors.TextDim)
	end)

	return api
end

return lockinsense
