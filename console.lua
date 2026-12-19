-- lockinsense UI Library (fixed full version)
-- Preserves the Winhvh / Console +++ layout + persistent sliding "Console" pill,
-- with 12 themes and switchable "console" / "linoria" UI modes.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local DefaultUser = LocalPlayer and LocalPlayer.Name or "worldwarrior10"

local lockinsense = {
	Version = "3.0",
	CurrentMode = "console",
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

	-- =========================================================
	-- 0. PERSISTENT TOP "Console" PILL (pops out after loader)
	-- =========================================================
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

	-- =========================================================
	-- 1. LOADING SPLASH ("Console +++")
	-- =========================================================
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
	LoaderSubtitle.Text = opts.Subtitle or "Winhvh universal console"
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

	-- =========================================================
	-- 2. TOP FLOATING DOCK ("Close" + console / linoria)
	-- =========================================================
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

	local function createDockItem(name, text, iconText, xOffset)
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
		bind(icon, "TextColor3", "TextMain")

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 12)
		lbl.Position = UDim2.fromOffset(0, 20)
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.Font = Enum.Font.Gotham
		lbl.TextSize = 9
		lbl.Parent = btn
		bind(lbl, "TextColor3", "TextDim")

		return btn
	end

	local ConsoleDockBtn = createDockItem("ConsoleBtn", "console", "📄", 6)
	local SelectDockBtn  = createDockItem("SelectBtn", "linoria", "📦", 64)

	-- =========================================================
	-- 3. MAIN CONSOLE WINDOW ("Winhvh")
	-- =========================================================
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
	TitleLabel.Size = UDim2.new(0.6, 0, 1, 0)
	TitleLabel.Position = UDim2.fromOffset(12, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.RichText = true
	TitleLabel.Text = string.format('<b>%s</b> <font color="#9a8b8b">: %s</font>', opts.Title or "Winhvh", Username)
	TitleLabel.Font = Enum.Font.Gotham
	TitleLabel.TextSize = 12
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Parent = Header
	bind(TitleLabel, "TextColor3", "TextMain")

	local MacroLabel = Instance.new("TextLabel")
	MacroLabel.Size = UDim2.fromOffset(90, 34)
	MacroLabel.Position = UDim2.new(1, -138, 0, 0)
	MacroLabel.BackgroundTransparency = 1
	MacroLabel.Text = opts.Tag or "Zee [MACRO!]"
	MacroLabel.Font = Enum.Font.GothamBold
	MacroLabel.TextSize = 10
	MacroLabel.TextXAlignment = Enum.TextXAlignment.Right
	MacroLabel.Parent = Header
	bind(MacroLabel, "TextColor3", "Accent")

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
	CommandBox.PlaceholderText = "type a command... (>help, >mode linoria, >theme <name>)"
	CommandBox.Text = ""
	CommandBox.Font = Enum.Font.Code
	CommandBox.TextSize = 11
	CommandBox.TextXAlignment = Enum.TextXAlignment.Left
	CommandBox.ClearTextOnFocus = false
	CommandBox.Parent = InputFrame
	bind(CommandBox, "TextColor3", "TextMain")
	bind(CommandBox, "PlaceholderColor3", "TextMuted")

	-- =========================================================
	-- 4. CLEAN LINORIA-STYLE PANEL (same 1px border & palette)
	-- =========================================================
	local LinoriaFrame = Instance.new("Frame")
	LinoriaFrame.Name = "LinoriaFrame"
	LinoriaFrame.Size = UDim2.fromOffset(510, 310)
	LinoriaFrame.Position = UDim2.fromScale(0.5, 0.5)
	LinoriaFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	LinoriaFrame.BorderSizePixel = 0
	LinoriaFrame.Visible = false
	LinoriaFrame.ClipsDescendants = true
	LinoriaFrame.Parent = ScreenGui
	bind(LinoriaFrame, "BackgroundColor3", "BgDark")

	local LinStroke = Instance.new("UIStroke")
	LinStroke.Thickness = 1
	LinStroke.Parent = LinoriaFrame
	bind(LinStroke, "Color", "Border")

	local LinHeader = Instance.new("Frame")
	LinHeader.Size = UDim2.new(1, 0, 0, 34)
	LinHeader.BorderSizePixel = 0
	LinHeader.Parent = LinoriaFrame
	bind(LinHeader, "BackgroundColor3", "Header")

	local LinHeaderLine = Instance.new("Frame")
	LinHeaderLine.Size = UDim2.new(1, 0, 0, 1)
	LinHeaderLine.Position = UDim2.new(0, 0, 1, -1)
	LinHeaderLine.BorderSizePixel = 0
	LinHeaderLine.Parent = LinHeader
	bind(LinHeaderLine, "BackgroundColor3", "Border")

	local LinTitle = Instance.new("TextLabel")
	LinTitle.Size = UDim2.new(0.7, 0, 1, 0)
	LinTitle.Position = UDim2.fromOffset(12, 0)
	LinTitle.BackgroundTransparency = 1
	LinTitle.Text = (opts.Title or "lockinsense") .. " | linoria"
	LinTitle.Font = Enum.Font.GothamBold
	LinTitle.TextSize = 12
	LinTitle.TextXAlignment = Enum.TextXAlignment.Left
	LinTitle.Parent = LinHeader
	bind(LinTitle, "TextColor3", "TextMain")

	local LinSwitch = Instance.new("TextButton")
	LinSwitch.Size = UDim2.fromOffset(64, 20)
	LinSwitch.Position = UDim2.new(1, -74, 0.5, -10)
	LinSwitch.BorderSizePixel = 0
	LinSwitch.Text = "console"
	LinSwitch.Font = Enum.Font.Gotham
	LinSwitch.TextSize = 10
	LinSwitch.Parent = LinHeader
	bind(LinSwitch, "BackgroundColor3", "ButtonBg")
	bind(LinSwitch, "TextColor3", "TextMain")

	local LinTabBar = Instance.new("Frame")
	LinTabBar.Size = UDim2.new(1, -16, 0, 24)
	LinTabBar.Position = UDim2.fromOffset(8, 42)
	LinTabBar.BackgroundTransparency = 1
	LinTabBar.Parent = LinoriaFrame

	local LinTabLayout = Instance.new("UIListLayout")
	LinTabLayout.FillDirection = Enum.FillDirection.Horizontal
	LinTabLayout.Padding = UDim.new(0, 6)
	LinTabLayout.Parent = LinTabBar

	local LinBody = Instance.new("Frame")
	LinBody.Size = UDim2.new(1, -16, 1, -74)
	LinBody.Position = UDim2.fromOffset(8, 70)
	LinBody.BackgroundTransparency = 1
	LinBody.Parent = LinoriaFrame

	makeDraggable(MainFrame, Header)
	makeDraggable(LinoriaFrame, LinHeader)

	-- API Object
	local api = {
		ScreenGui = ScreenGui,
		Commands = {},
		Tabs = {},
		Themes = self.Themes,
		CurrentTheme = themeName,
		CurrentMode = string.lower(tostring(opts.Mode or "console")),
	}
	self.CurrentTheme = themeName
	self.CurrentMode = api.CurrentMode

	local lineOrder = 0
	function api:Log(text, color)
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
			OutputScroll.CanvasPosition = Vector2.new(0, OutputScroll.AbsoluteCanvasSize.Y)
		end)
	end

	function api:RegisterCommand(name, fn)
		self.Commands[string.lower(tostring(name))] = fn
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

	function api:SetMode(mode)
		mode = string.lower(tostring(mode))
		self.CurrentMode = mode
		lockinsense.CurrentMode = mode
		if mode == "linoria" then
			MainFrame.Visible = false
			LinoriaFrame.Visible = true
		else
			LinoriaFrame.Visible = false
			MainFrame.Visible = true
		end
	end

	function api:AddTab(tabName)
		local isFirst = (#self.Tabs == 0)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(88, 24)
		btn.BorderSizePixel = 0
		btn.Text = tabName
		btn.Font = Enum.Font.Gotham
		btn.TextSize = 10
		btn.Parent = LinTabBar
		bind(btn, "BackgroundColor3", isFirst and "ButtonHover" or "ButtonBg")
		bind(btn, "TextColor3", isFirst and "TextMain" or "TextDim")
		local bs = Instance.new("UIStroke")
		bs.Thickness = 1
		bs.Parent = btn
		bind(bs, "Color", "Border")

		local page = Instance.new("Frame")
		page.Size = UDim2.fromScale(1, 1)
		page.BackgroundTransparency = 1
		page.Visible = isFirst
		page.Parent = LinBody

		local left = Instance.new("ScrollingFrame")
		left.Size = UDim2.new(0.5, -4, 1, 0)
		left.BackgroundTransparency = 1
		left.BorderSizePixel = 0
		left.ScrollBarThickness = 3
		left.AutomaticCanvasSize = Enum.AutomaticSize.Y
		left.CanvasSize = UDim2.new(0, 0, 0, 0)
		left.Parent = page
		local lLay = Instance.new("UIListLayout")
		lLay.Padding = UDim.new(0, 6)
		lLay.Parent = left

		local right = Instance.new("ScrollingFrame")
		right.Size = UDim2.new(0.5, -4, 1, 0)
		right.Position = UDim2.new(0.5, 4, 0, 0)
		right.BackgroundTransparency = 1
		right.BorderSizePixel = 0
		right.ScrollBarThickness = 3
		right.AutomaticCanvasSize = Enum.AutomaticSize.Y
		right.CanvasSize = UDim2.new(0, 0, 0, 0)
		right.Parent = page
		local rLay = Instance.new("UIListLayout")
		rLay.Padding = UDim.new(0, 6)
		rLay.Parent = right

		local tab = { Btn = btn, Page = page }
		table.insert(self.Tabs, tab)

		btn.MouseButton1Click:Connect(function()
			for _, t in ipairs(self.Tabs) do
				t.Page.Visible = false
				t.Btn.BackgroundColor3 = Colors.ButtonBg
				t.Btn.TextColor3 = Colors.TextDim
			end
			page.Visible = true
			btn.BackgroundColor3 = Colors.ButtonHover
			btn.TextColor3 = Colors.TextMain
		end)

		local function makeBox(parent, titleText)
			local box = Instance.new("Frame")
			box.Size = UDim2.new(1, 0, 0, 26)
			box.AutomaticSize = Enum.AutomaticSize.Y
			box.BorderSizePixel = 0
			box.Parent = parent
			bind(box, "BackgroundColor3", "BgMid")
			local s = Instance.new("UIStroke")
			s.Thickness = 1
			s.Parent = box
			bind(s, "Color", "Border")

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -10, 0, 20)
			lbl.Position = UDim2.fromOffset(6, 2)
			lbl.BackgroundTransparency = 1
			lbl.Text = titleText
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 10
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = box
			bind(lbl, "TextColor3", "TextMain")

			local holder = Instance.new("Frame")
			holder.Size = UDim2.new(1, -10, 0, 0)
			holder.Position = UDim2.fromOffset(6, 24)
			holder.AutomaticSize = Enum.AutomaticSize.Y
			holder.BackgroundTransparency = 1
			holder.Parent = box
			local lay = Instance.new("UIListLayout")
			lay.Padding = UDim.new(0, 4)
			lay.Parent = holder
			local pad = Instance.new("UIPadding")
			pad.PaddingBottom = UDim.new(0, 6)
			pad.Parent = holder

			local g = {}
			function g:AddToggle(text, default, cb)
				local state = default or false
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 18)
				b.BorderSizePixel = 0
				b.Text = (state and "[x] " or "[ ] ") .. text
				b.Font = Enum.Font.Code
				b.TextSize = 10
				b.TextXAlignment = Enum.TextXAlignment.Left
				b.Parent = holder
				bind(b, "BackgroundColor3", "ButtonBg")
				bind(b, "TextColor3", state and "Accent" or "TextDim")
				b.MouseButton1Click:Connect(function()
					state = not state
					b.Text = (state and "[x] " or "[ ] ") .. text
					b.TextColor3 = state and Colors.Accent or Colors.TextDim
					if cb then cb(state) end
				end)
			end
			function g:AddButton(text, cb)
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 20)
				b.BorderSizePixel = 0
				b.Text = text
				b.Font = Enum.Font.Gotham
				b.TextSize = 10
				b.Parent = holder
				bind(b, "BackgroundColor3", "ButtonBg")
				bind(b, "TextColor3", "TextMain")
				b.MouseButton1Click:Connect(function() if cb then cb() end end)
			end
			function g:AddDropdown(text, list, default, cb)
				local idx = 1
				for i, v in ipairs(list) do if v == default then idx = i end end
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1, 0, 0, 20)
				b.BorderSizePixel = 0
				b.Text = text .. ": " .. (list[idx] or "")
				b.Font = Enum.Font.Code
				b.TextSize = 10
				b.Parent = holder
				bind(b, "BackgroundColor3", "ButtonBg")
				bind(b, "TextColor3", "TextMain")
				b.MouseButton1Click:Connect(function()
					idx = (idx % #list) + 1
					b.Text = text .. ": " .. list[idx]
					if cb then cb(list[idx]) end
				end)
			end
			return g
		end

		function tab:AddLeftGroupbox(t) return makeBox(left, t) end
		function tab:AddRightGroupbox(t) return makeBox(right, t) end
		return tab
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

	CloseBtn.MouseButton1Click:Connect(function()
		TopDock.Visible = false
	end)

	-- Clicking the persistent "Console" pill toggles TopDock + active UI
	ConsolePill.MouseButton1Click:Connect(function()
		if not TopDock.Visible then
			TopDock.Visible = true
			api:SetMode(api.CurrentMode)
		else
			if api.CurrentMode == "linoria" then
				LinoriaFrame.Visible = not LinoriaFrame.Visible
			else
				MainFrame.Visible = not MainFrame.Visible
			end
		end
	end)

	ConsoleDockBtn.MouseButton1Click:Connect(function()
		api:SetMode("console")
	end)

	SelectDockBtn.MouseButton1Click:Connect(function()
		api:SetMode("linoria")
	end)

	LinSwitch.MouseButton1Click:Connect(function()
		api:SetMode("console")
	end)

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
			api:Log("Commands: >help, >clear, >info, >close, >mode <console|linoria>, >themes, >theme <name>", Colors.TextMain)
		elseif cmd == "clear" then
			for _, child in ipairs(OutputScroll:GetChildren()) do
				if child:IsA("TextLabel") then child:Destroy() end
			end
			api:Log("Console cleared", Colors.TextDim)
		elseif cmd == "info" then
			api:Log("Winhvh v3.0 | User: " .. Username .. " | Theme: " .. tostring(api.CurrentTheme), Colors.Accent)
		elseif cmd == "close" then
			MainFrame.Visible = false
		elseif cmd == "themes" then
			api:Log("Themes: " .. table.concat(api:GetThemes(), ", "), Colors.TextMain)
		elseif cmd == "theme" and parts[2] then
			if api:SetTheme(parts[2]) then
				api:Log("Theme switched to: " .. parts[2], Colors.Accent)
			else
				api:Log("Unknown theme: " .. parts[2], Colors.Accent)
			end
		elseif cmd == "mode" and parts[2] then
			api:SetMode(parts[2])
			api:Log("Mode switched to: " .. parts[2], Colors.Accent)
		elseif api.Commands[cmd] then
			api.Commands[cmd](parts, api)
		else
			api:Log("Unknown command: " .. raw .. " (try >help)", Colors.Accent)
		end
	end)

	-- Loading sequence -> hide LoaderFrame, pop ConsolePill, show dock + active UI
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
		api:SetMode(api.CurrentMode or "console")

		if not ok then
			api:Log("Loader warning: " .. tostring(err), Colors.Accent)
		end
		api:Log("Loaded saved theme: " .. currentThemeLabel, Colors.TextMain)
		api:Log("Winhvh loaded", Colors.TextDim)
		api:Log("Welcome " .. Username, Colors.TextDim)
		api:Log("Type >help for commands", Colors.TextDim)
	end)

	return api
end

return lockinsense
