--[[
    LockinSense UI Library (loadstring-ready)
    Modes: "console" | "linoria" | "both"
    Runtime switch: ui:SetMode("console" | "linoria" | "both")
    Roblox native instances, no ImGui.
]]

local LockinSense = {}
LockinSense.__index = LockinSense

local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

-- ============================================================
-- THEMES (12)
-- ============================================================

local Themes = {
	agent = {
		Bg = Color3.fromRGB(18, 6, 10),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(24, 8, 12),
		FooterBg = Color3.fromRGB(26, 9, 13),
		Text = Color3.fromRGB(215, 205, 208),
		TextDim = Color3.fromRGB(140, 125, 130),
		Red = Color3.fromRGB(220, 45, 65),
		RedBright = Color3.fromRGB(255, 70, 90),
		White = Color3.fromRGB(245, 245, 248),
		PanelBg = Color3.fromRGB(28, 8, 12),
		PanelBtn = Color3.fromRGB(45, 14, 20),
		Border = Color3.fromRGB(48, 16, 22),
		GradA = Color3.fromRGB(14, 6, 9),
		GradB = Color3.fromRGB(52, 14, 22),
	},
	obsidian = {
		Bg = Color3.fromRGB(17, 17, 20),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(22, 22, 26),
		FooterBg = Color3.fromRGB(24, 24, 28),
		Text = Color3.fromRGB(222, 222, 228),
		TextDim = Color3.fromRGB(145, 145, 158),
		Red = Color3.fromRGB(125, 148, 238),
		RedBright = Color3.fromRGB(165, 185, 255),
		White = Color3.fromRGB(245, 245, 250),
		PanelBg = Color3.fromRGB(24, 24, 29),
		PanelBtn = Color3.fromRGB(38, 40, 52),
		Border = Color3.fromRGB(52, 52, 62),
		GradA = Color3.fromRGB(15, 15, 18),
		GradB = Color3.fromRGB(32, 36, 54),
	},
	linoria = {
		Bg = Color3.fromRGB(19, 19, 19),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(24, 24, 24),
		FooterBg = Color3.fromRGB(26, 26, 26),
		Text = Color3.fromRGB(224, 224, 224),
		TextDim = Color3.fromRGB(150, 150, 150),
		Red = Color3.fromRGB(0, 145, 255),
		RedBright = Color3.fromRGB(64, 175, 255),
		White = Color3.fromRGB(245, 245, 245),
		PanelBg = Color3.fromRGB(26, 26, 26),
		PanelBtn = Color3.fromRGB(40, 40, 40),
		Border = Color3.fromRGB(52, 52, 52),
		GradA = Color3.fromRGB(16, 16, 16),
		GradB = Color3.fromRGB(28, 36, 48),
	},
	emerald = {
		Bg = Color3.fromRGB(12, 18, 15),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(16, 24, 20),
		FooterBg = Color3.fromRGB(18, 26, 22),
		Text = Color3.fromRGB(214, 228, 220),
		TextDim = Color3.fromRGB(128, 152, 138),
		Red = Color3.fromRGB(52, 196, 126),
		RedBright = Color3.fromRGB(96, 232, 164),
		White = Color3.fromRGB(240, 248, 244),
		PanelBg = Color3.fromRGB(16, 26, 21),
		PanelBtn = Color3.fromRGB(26, 44, 35),
		Border = Color3.fromRGB(38, 62, 50),
		GradA = Color3.fromRGB(10, 15, 13),
		GradB = Color3.fromRGB(20, 44, 33),
	},
	amethyst = {
		Bg = Color3.fromRGB(17, 13, 22),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(23, 18, 30),
		FooterBg = Color3.fromRGB(25, 20, 33),
		Text = Color3.fromRGB(224, 218, 234),
		TextDim = Color3.fromRGB(148, 136, 164),
		Red = Color3.fromRGB(168, 102, 242),
		RedBright = Color3.fromRGB(202, 148, 255),
		White = Color3.fromRGB(246, 242, 252),
		PanelBg = Color3.fromRGB(25, 19, 33),
		PanelBtn = Color3.fromRGB(42, 30, 56),
		Border = Color3.fromRGB(58, 44, 74),
		GradA = Color3.fromRGB(14, 11, 19),
		GradB = Color3.fromRGB(40, 24, 58),
	},
	amber = {
		Bg = Color3.fromRGB(20, 16, 11),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(26, 21, 14),
		FooterBg = Color3.fromRGB(28, 23, 16),
		Text = Color3.fromRGB(232, 224, 210),
		TextDim = Color3.fromRGB(158, 144, 124),
		Red = Color3.fromRGB(228, 158, 48),
		RedBright = Color3.fromRGB(255, 192, 92),
		White = Color3.fromRGB(250, 246, 238),
		PanelBg = Color3.fromRGB(28, 22, 15),
		PanelBtn = Color3.fromRGB(48, 37, 24),
		Border = Color3.fromRGB(64, 50, 34),
		GradA = Color3.fromRGB(16, 13, 9),
		GradB = Color3.fromRGB(46, 33, 16),
	},
	nord = {
		Bg = Color3.fromRGB(21, 25, 32),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(27, 32, 41),
		FooterBg = Color3.fromRGB(29, 35, 45),
		Text = Color3.fromRGB(222, 228, 236),
		TextDim = Color3.fromRGB(152, 164, 182),
		Red = Color3.fromRGB(136, 192, 208),
		RedBright = Color3.fromRGB(174, 220, 234),
		White = Color3.fromRGB(242, 246, 250),
		PanelBg = Color3.fromRGB(28, 34, 44),
		PanelBtn = Color3.fromRGB(42, 52, 68),
		Border = Color3.fromRGB(58, 70, 88),
		GradA = Color3.fromRGB(18, 22, 28),
		GradB = Color3.fromRGB(36, 48, 62),
	},
	rose = {
		Bg = Color3.fromRGB(21, 13, 17),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(28, 17, 22),
		FooterBg = Color3.fromRGB(30, 19, 25),
		Text = Color3.fromRGB(232, 220, 226),
		TextDim = Color3.fromRGB(158, 134, 146),
		Red = Color3.fromRGB(228, 96, 142),
		RedBright = Color3.fromRGB(255, 140, 180),
		White = Color3.fromRGB(250, 242, 246),
		PanelBg = Color3.fromRGB(30, 18, 24),
		PanelBtn = Color3.fromRGB(50, 28, 39),
		Border = Color3.fromRGB(68, 42, 56),
		GradA = Color3.fromRGB(17, 11, 14),
		GradB = Color3.fromRGB(50, 22, 36),
	},
	cyber = {
		Bg = Color3.fromRGB(12, 17, 22),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(16, 23, 30),
		FooterBg = Color3.fromRGB(18, 25, 32),
		Text = Color3.fromRGB(216, 232, 238),
		TextDim = Color3.fromRGB(128, 152, 162),
		Red = Color3.fromRGB(44, 214, 226),
		RedBright = Color3.fromRGB(102, 238, 248),
		White = Color3.fromRGB(242, 250, 252),
		PanelBg = Color3.fromRGB(16, 25, 33),
		PanelBtn = Color3.fromRGB(24, 42, 54),
		Border = Color3.fromRGB(38, 62, 76),
		GradA = Color3.fromRGB(10, 14, 19),
		GradB = Color3.fromRGB(16, 44, 52),
	},
	monochrome = {
		Bg = Color3.fromRGB(17, 17, 17),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(23, 23, 23),
		FooterBg = Color3.fromRGB(25, 25, 25),
		Text = Color3.fromRGB(224, 224, 224),
		TextDim = Color3.fromRGB(148, 148, 148),
		Red = Color3.fromRGB(214, 214, 214),
		RedBright = Color3.fromRGB(250, 250, 250),
		White = Color3.fromRGB(248, 248, 248),
		PanelBg = Color3.fromRGB(25, 25, 25),
		PanelBtn = Color3.fromRGB(42, 42, 42),
		Border = Color3.fromRGB(60, 60, 60),
		GradA = Color3.fromRGB(14, 14, 14),
		GradB = Color3.fromRGB(36, 36, 36),
	},
	matcha = {
		Bg = Color3.fromRGB(18, 20, 15),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(23, 26, 19),
		FooterBg = Color3.fromRGB(25, 28, 21),
		Text = Color3.fromRGB(226, 232, 218),
		TextDim = Color3.fromRGB(146, 156, 134),
		Red = Color3.fromRGB(148, 194, 104),
		RedBright = Color3.fromRGB(186, 226, 144),
		White = Color3.fromRGB(246, 250, 242),
		PanelBg = Color3.fromRGB(25, 29, 21),
		PanelBtn = Color3.fromRGB(40, 48, 33),
		Border = Color3.fromRGB(56, 66, 46),
		GradA = Color3.fromRGB(15, 17, 13),
		GradB = Color3.fromRGB(36, 44, 27),
	},
	bloodmoon = {
		Bg = Color3.fromRGB(15, 8, 10),
		BgTrans = 0.04,
		TitleBg = Color3.fromRGB(22, 10, 13),
		FooterBg = Color3.fromRGB(24, 11, 14),
		Text = Color3.fromRGB(228, 212, 215),
		TextDim = Color3.fromRGB(152, 124, 129),
		Red = Color3.fromRGB(218, 38, 62),
		RedBright = Color3.fromRGB(255, 76, 100),
		White = Color3.fromRGB(248, 240, 242),
		PanelBg = Color3.fromRGB(26, 11, 15),
		PanelBtn = Color3.fromRGB(48, 17, 24),
		Border = Color3.fromRGB(70, 28, 36),
		GradA = Color3.fromRGB(12, 6, 8),
		GradB = Color3.fromRGB(56, 12, 20),
	},
}

LockinSense.Themes = Themes
LockinSense.Theme = Themes.agent
LockinSense.CurrentTheme = "agent"

local bindings = {}

local function new(class, props)
	local i = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then i[k] = v end
	end
	if props and props.Parent then i.Parent = props.Parent end
	return i
end

local function bind(inst, prop, key)
	table.insert(bindings, { inst = inst, prop = prop, key = key })
	inst[prop] = LockinSense.Theme[key]
	return inst
end

local function getGui()
	local ok, g = pcall(function() return gethui and gethui() or CoreGui end)
	return ok and g or CoreGui
end

local Screen = new("ScreenGui", {
	Name = "LockinSenseUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = getGui(),
})
LockinSense.Screen = Screen

function LockinSense:GetThemes()
	local list = {}
	for k in pairs(Themes) do table.insert(list, k) end
	table.sort(list)
	return list
end

function LockinSense:RegisterTheme(name, tbl)
	Themes[string.lower(tostring(name))] = tbl
end

function LockinSense:SetTheme(name)
	local key = string.lower(tostring(name))
	local t = Themes[key]
	if not t then return false end
	self.Theme = t
	self.CurrentTheme = key
	for _, entry in ipairs(bindings) do
		local inst = entry.inst
		if inst and inst.Parent then
			if entry.prop == "GradSequence" and inst:IsA("UIGradient") then
				inst.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, t.GradA),
					ColorSequenceKeypoint.new(1, t.GradB),
				})
			else
				TweenService:Create(inst, TweenInfo.new(0.18), { [entry.prop] = t[entry.key] }):Play()
			end
		end
	end
	return true
end

local function makeDraggable(frame, handle)
	handle = handle or frame
	local dragging, dragStart, startPos
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = i.Position
			startPos = frame.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = i.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- ============================================================
-- CONSTRUCTOR
-- ============================================================

function LockinSense:New(opts)
	opts = opts or {}
	local self = setmetatable({}, LockinSense)
	self.Mode = string.lower(opts.Mode or "console") -- "console" | "linoria" | "both"
	self.Logs = {}
	self.Commands = {}
	self.History = {}
	self.HistoryIndex = 0
	self.MaxLogs = opts.MaxLogs or 200
	self.Tabs = {}
	self.Flags = {}

	if opts.Theme and Themes[string.lower(opts.Theme)] then
		self.CurrentTheme = string.lower(opts.Theme)
		self.Theme = Themes[self.CurrentTheme]
	end

	local player = Players.LocalPlayer
	local username = opts.User or (player and player.Name) or "user"
	local titleText = (opts.Title or "LockinSense") .. " · " .. username
	local versionText = opts.Version or "2we [MACRO]"

	-- Persistent top "Console" pill (slides down + fades in after splash, never hides)
	local pill = new("TextButton", {
		Name = "ConsolePill",
		Text = "Console",
		Font = Enum.Font.Gotham,
		TextSize = 10,
		BackgroundTransparency = 1,
		TextTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(76, 18),
		Position = UDim2.new(0.5, 0, 0, -24),
		AnchorPoint = Vector2.new(0.5, 0),
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 20,
		Parent = Screen,
	})
	bind(pill, "BackgroundColor3", "PanelBg")
	bind(pill, "TextColor3", "White")
	local pillStroke = bind(new("UIStroke", { Thickness = 1, Transparency = 1, Parent = pill }), "Color", "Border")
	new("UICorner", { CornerRadius = UDim.new(0, 3), Parent = pill })
	self.Pill = pill

	local function revealPill()
		pill.Visible = true
		pill.Position = UDim2.new(0.5, 0, 0, -24)
		pill.BackgroundTransparency = 1
		pill.TextTransparency = 1
		pillStroke.Transparency = 1

		local info = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(pill, info, {
			Position = UDim2.new(0.5, 0, 0, 6),
			BackgroundTransparency = 0.05,
			TextTransparency = 0,
		}):Play()
		TweenService:Create(pillStroke, info, { Transparency = 0 }):Play()
	end

	-- Top control panel (Close / compile / select)
	local topPanel = new("Frame", {
		Name = "TopPanel",
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(150, 54),
		Position = UDim2.new(0.5, 0, 0, 28),
		AnchorPoint = Vector2.new(0.5, 0),
		Parent = Screen,
		Visible = false,
	})
	bind(topPanel, "BackgroundColor3", "PanelBg")
	bind(new("UIStroke", { Thickness = 1, Parent = topPanel }), "Color", "Border")
	self.TopPanel = topPanel

	local closeTop = new("TextButton", {
		Text = "Close",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -8, 0, 16),
		Position = UDim2.new(0, 4, 0, 3),
		AutoButtonColor = false,
		Parent = topPanel,
	})
	bind(closeTop, "BackgroundColor3", "PanelBtn")
	bind(closeTop, "TextColor3", "White")

	local compileBtn = new("TextButton", {
		Text = "compile",
		Font = Enum.Font.Gotham,
		TextSize = 10,
		BackgroundTransparency = 1,
		Size = UDim2.new(0.5, -4, 0, 22),
		Position = UDim2.new(0, 4, 0, 24),
		AutoButtonColor = false,
		Parent = topPanel,
	})
	bind(compileBtn, "TextColor3", "Text")

	local selectBtn = new("TextButton", {
		Text = "select",
		Font = Enum.Font.Gotham,
		TextSize = 10,
		BackgroundTransparency = 1,
		Size = UDim2.new(0.5, -4, 0, 22),
		Position = UDim2.new(0.5, 0, 0, 24),
		AutoButtonColor = false,
		Parent = topPanel,
	})
	bind(selectBtn, "TextColor3", "Text")

	-- ========================================================
	-- CONSOLE WINDOW
	-- ========================================================
	local consoleRoot = new("Frame", {
		Name = "ConsoleRoot",
		BackgroundTransparency = self.Theme.BgTrans,
		BorderSizePixel = 0,
		Size = opts.Size or UDim2.fromOffset(540, 240),
		Position = opts.Position or UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = Screen,
		Visible = false,
		ClipsDescendants = true,
	})
	bind(consoleRoot, "BackgroundColor3", "Bg")
	bind(new("UIStroke", { Thickness = 1, Parent = consoleRoot }), "Color", "Border")
	self.Root = consoleRoot

	local titleBar = new("Frame", {
		Name = "TitleBar",
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 22),
		Parent = consoleRoot,
	})
	bind(titleBar, "BackgroundColor3", "TitleBg")

	bind(new("TextLabel", {
		Text = titleText,
		Font = Enum.Font.Code,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 8, 0, 0),
		Size = UDim2.new(0.6, 0, 1, 0),
		Parent = titleBar,
	}), "TextColor3", "White")

	bind(new("TextLabel", {
		Text = versionText,
		Font = Enum.Font.Code,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Right,
		BackgroundTransparency = 1,
		Position = UDim2.new(0.55, 0, 0, 0),
		Size = UDim2.new(0.45, -44, 1, 0),
		Parent = titleBar,
	}), "TextColor3", "Red")

	local minBtn = new("TextButton", {
		Text = "−",
		Font = Enum.Font.Code,
		TextSize = 13,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(18, 22),
		Position = UDim2.new(1, -40, 0, 0),
		AutoButtonColor = false,
		Parent = titleBar,
	})
	bind(minBtn, "TextColor3", "White")

	local plusBtn = new("TextButton", {
		Text = "+",
		Font = Enum.Font.Code,
		TextSize = 13,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(18, 22),
		Position = UDim2.new(1, -18, 0, 0),
		AutoButtonColor = false,
		Parent = titleBar,
	})
	bind(plusBtn, "TextColor3", "White")

	local logFrame = new("ScrollingFrame", {
		Name = "Logs",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, -46),
		Position = UDim2.new(0, 0, 0, 22),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		Parent = consoleRoot,
	})
	bind(logFrame, "ScrollBarImageColor3", "Border")
	new("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8), Parent = logFrame })
	new("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder, Parent = logFrame })
	self.LogFrame = logFrame

	local inputBar = new("Frame", {
		Name = "InputBar",
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 24),
		Position = UDim2.new(0, 0, 1, -24),
		Parent = consoleRoot,
	})
	bind(inputBar, "BackgroundColor3", "FooterBg")
	bind(new("UIStroke", { Thickness = 1, Parent = inputBar }), "Color", "Border")

	local input = new("TextBox", {
		Name = "Input",
		PlaceholderText = "type a command... (>help, >mode linoria, >theme <name>)",
		Text = "",
		Font = Enum.Font.Code,
		TextSize = 11,
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		Parent = inputBar,
	})
	bind(input, "TextColor3", "Text")
	bind(input, "PlaceholderColor3", "TextDim")
	self.Input = input

	local minimized = false
	minBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		logFrame.Visible = not minimized
		inputBar.Visible = not minimized
		consoleRoot.Size = minimized and UDim2.fromOffset(consoleRoot.AbsoluteSize.X, 22) or (opts.Size or UDim2.fromOffset(540, 240))
	end)
	plusBtn.MouseButton1Click:Connect(function()
		consoleRoot.Visible = false
	end)
	makeDraggable(consoleRoot, titleBar)

	input.FocusLost:Connect(function(enter)
		if not enter then return end
		local text = input.Text
		input.Text = ""
		if text == "" then return end
		table.insert(self.History, text)
		self.HistoryIndex = #self.History
		self:Echo("> " .. text)
		self:Execute(text)
	end)

	-- ========================================================
	-- LINORIA WINDOW (Tabbed Groupboxes)
	-- ========================================================
	local linoriaRoot = new("Frame", {
		Name = "LinoriaRoot",
		BackgroundTransparency = self.Theme.BgTrans,
		BorderSizePixel = 0,
		Size = opts.LinoriaSize or UDim2.fromOffset(560, 390),
		Position = opts.LinoriaPosition or UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Parent = Screen,
		Visible = false,
	})
	bind(linoriaRoot, "BackgroundColor3", "Bg")
	bind(new("UIStroke", { Thickness = 1, Parent = linoriaRoot }), "Color", "Border")
	bind(new("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2), Parent = linoriaRoot }), "BackgroundColor3", "Red")
	self.LinoriaRoot = linoriaRoot

	local lTitle = new("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 26),
		Position = UDim2.fromOffset(0, 2),
		Parent = linoriaRoot,
	})
	bind(lTitle, "BackgroundColor3", "TitleBg")
	bind(new("TextLabel", {
		Text = titleText .. "  |  " .. versionText,
		Font = Enum.Font.Code,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -68, 1, 0),
		Parent = lTitle,
	}), "TextColor3", "White")

	local switchBtn = new("TextButton", {
		Text = "Console",
		Font = Enum.Font.Code,
		TextSize = 10,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(52, 18),
		Position = UDim2.new(1, -60, 0, 4),
		AutoButtonColor = false,
		Parent = lTitle,
	})
	bind(switchBtn, "BackgroundColor3", "PanelBtn")
	bind(switchBtn, "TextColor3", "White")
	switchBtn.MouseButton1Click:Connect(function() self:SetMode("console") end)

	local tabBar = new("Frame", {
		BorderSizePixel = 0,
		Size = UDim2.new(1, -16, 0, 24),
		Position = UDim2.fromOffset(8, 34),
		Parent = linoriaRoot,
	})
	bind(tabBar, "BackgroundColor3", "PanelBg")
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tabBar })

	local pages = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -16, 1, -72),
		Position = UDim2.fromOffset(8, 64),
		Parent = linoriaRoot,
	})
	makeDraggable(linoriaRoot, lTitle)

	function self:AddTab(name)
		local isFirst = (#self.Tabs == 0)
		local btn = new("TextButton", {
			Text = name,
			Font = Enum.Font.Code,
			TextSize = 11,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(96, 24),
			AutoButtonColor = false,
			Parent = tabBar,
		})
		bind(btn, "BackgroundColor3", isFirst and "Bg" or "PanelBg")
		bind(btn, "TextColor3", isFirst and "White" or "TextDim")

		local page = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = isFirst, Parent = pages })

		local function col(xScale, xOff)
			local sf = new("ScrollingFrame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0.5, -5, 1, 0),
				Position = UDim2.new(xScale, xOff, 0, 0),
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 2,
				Parent = page,
			})
			bind(sf, "ScrollBarImageColor3", "Border")
			new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = sf })
			return sf
		end

		local leftCol = col(0, 0)
		local rightCol = col(0.5, 5)
		local tabObj = { Btn = btn, Page = page }
		table.insert(self.Tabs, tabObj)

		btn.MouseButton1Click:Connect(function()
			for _, t in ipairs(self.Tabs) do
				t.Page.Visible = false
				t.Btn.BackgroundColor3 = self.Theme.PanelBg
				t.Btn.TextColor3 = self.Theme.TextDim
			end
			page.Visible = true
			btn.BackgroundColor3 = self.Theme.Bg
			btn.TextColor3 = self.Theme.White
		end)

		local function groupbox(parentCol, boxTitle)
			local box = new("Frame", {
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 28),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = parentCol,
			})
			bind(box, "BackgroundColor3", "PanelBg")
			bind(new("UIStroke", { Thickness = 1, Parent = box }), "Color", "Border")
			bind(new("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2), Parent = box }), "BackgroundColor3", "Red")

			bind(new("TextLabel", {
				Text = boxTitle,
				Font = Enum.Font.Code,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 4),
				Size = UDim2.new(1, -16, 0, 18),
				Parent = box,
			}), "TextColor3", "White")

			local holder = new("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(8, 26),
				Size = UDim2.new(1, -16, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = box,
			})
			new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
			new("UIPadding", { PaddingBottom = UDim.new(0, 8), Parent = holder })

			local g = {}
			function g:AddToggle(label, default, cb)
				local state = default or false
				local row = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 16), Parent = holder })
				local chk = bind(new("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(0, 2), Parent = row }), "BackgroundColor3", state and "Red" or "Bg")
				bind(new("UIStroke", { Thickness = 1, Parent = chk }), "Color", "Border")
				bind(new("TextLabel", { Text = label, Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -18, 1, 0), Parent = row }), "TextColor3", "Text")
				row.MouseButton1Click:Connect(function()
					state = not state
					chk.BackgroundColor3 = state and LockinSense.Theme.Red or LockinSense.Theme.Bg
					if cb then cb(state) end
				end)
			end
			function g:AddButton(label, cb)
				local b = new("TextButton", { Text = label, Font = Enum.Font.Code, TextSize = 11, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 20), AutoButtonColor = false, Parent = holder })
				bind(b, "BackgroundColor3", "PanelBtn")
				bind(b, "TextColor3", "White")
				bind(new("UIStroke", { Thickness = 1, Parent = b }), "Color", "Border")
				b.MouseButton1Click:Connect(function() if cb then cb() end end)
			end
			function g:AddSlider(label, min, max, default, suffix, cb)
				suffix = suffix or ""
				local val = math.clamp(default or min, min, max)
				local wrap = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), Parent = holder })
				local lbl = bind(new("TextLabel", { Text = string.format("%s: %s%s/%s%s", label, val, suffix, max, suffix), Font = Enum.Font.Code, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), Parent = wrap }), "TextColor3", "TextDim")
				local bar = bind(new("TextButton", { Text = "", BorderSizePixel = 0, Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 10), Parent = wrap }), "BackgroundColor3", "Bg")
				local fill = bind(new("Frame", { BorderSizePixel = 0, Size = UDim2.new((val - min) / (max - min), 0, 1, 0), Parent = bar }), "BackgroundColor3", "Red")
				local sliding = false
				local function upd(inp)
					local pct = math.clamp((inp.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
					val = math.floor(min + (max - min) * pct)
					fill.Size = UDim2.new(pct, 0, 1, 0)
					lbl.Text = string.format("%s: %s%s/%s%s", label, val, suffix, max, suffix)
					if cb then cb(val) end
				end
				bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true; upd(i) end end)
				UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end end)
				UIS.InputChanged:Connect(function(i) if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then upd(i) end end)
			end
			function g:AddDropdown(label, optsList, default, cb)
				local idx = 1
				for i, v in ipairs(optsList) do if v == default then idx = i end end
				local b = new("TextButton", { Text = label .. ": " .. (optsList[idx] or ""), Font = Enum.Font.Code, TextSize = 10, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 20), AutoButtonColor = false, Parent = holder })
				bind(b, "BackgroundColor3", "PanelBtn")
				bind(b, "TextColor3", "White")
				bind(new("UIStroke", { Thickness = 1, Parent = b }), "Color", "Border")
				b.MouseButton1Click:Connect(function()
					idx = (idx % #optsList) + 1
					b.Text = label .. ": " .. optsList[idx]
					if cb then cb(optsList[idx]) end
				end)
			end
			return g
		end

		function tabObj:AddLeftGroupbox(t) return groupbox(leftCol, t) end
		function tabObj:AddRightGroupbox(t) return groupbox(rightCol, t) end
		return tabObj
	end

	-- Runtime mode switcher ("console" | "linoria" | "both")
	function self:SetMode(mode)
		mode = string.lower(tostring(mode))
		self.Mode = mode
		if mode == "console" then
			consoleRoot.Visible = true
			topPanel.Visible = (opts.ShowTopPanel ~= false)
			linoriaRoot.Visible = false
		elseif mode == "linoria" then
			consoleRoot.Visible = false
			topPanel.Visible = false
			linoriaRoot.Visible = true
		elseif mode == "both" then
			consoleRoot.Visible = true
			topPanel.Visible = (opts.ShowTopPanel ~= false)
			linoriaRoot.Visible = true
		end
	end

	-- TopPanel & ConsolePill wiring
	closeTop.MouseButton1Click:Connect(function() topPanel.Visible = false end)
	compileBtn.MouseButton1Click:Connect(function()
		if opts.OnCompile then opts.OnCompile(self) else self:Success("compile triggered") end
	end)
	selectBtn.MouseButton1Click:Connect(function()
		if opts.OnSelect then opts.OnSelect(self) else self:SetMode("linoria") end
	end)
	pill.MouseButton1Click:Connect(function()
		if self.Mode == "linoria" then
			linoriaRoot.Visible = not linoriaRoot.Visible
		else
			if not topPanel.Visible then
				topPanel.Visible = true
				consoleRoot.Visible = true
			else
				consoleRoot.Visible = not consoleRoot.Visible
			end
		end
	end)

	-- History / toggle key
	UIS.InputBegan:Connect(function(i, gp)
		if gp then return end
		if i.KeyCode == Enum.KeyCode.Up and #self.History > 0 then
			self.HistoryIndex = math.max(1, self.HistoryIndex - 1)
			input.Text = self.History[self.HistoryIndex] or ""
		elseif i.KeyCode == Enum.KeyCode.Down and #self.History > 0 then
			self.HistoryIndex = math.min(#self.History, self.HistoryIndex + 1)
			input.Text = self.History[self.HistoryIndex] or ""
		elseif i.KeyCode == Enum.KeyCode.Backquote then
			if self.Mode == "linoria" then
				linoriaRoot.Visible = not linoriaRoot.Visible
			else
				consoleRoot.Visible = not consoleRoot.Visible
			end
		end
	end)

	-- Built-in commands
	self:RegisterCommand("help", "List all commands", function(_, c)
		local names = {}
		for name, cmd in pairs(c.Commands) do table.insert(names, name .. " - " .. cmd.Description) end
		table.sort(names)
		for _, line in ipairs(names) do c:Log(line, c.Theme.TextDim) end
	end)
	self:RegisterCommand("mode", "Switch UI: mode <console|linoria|both>", function(args, c)
		if args[1] then c:SetMode(args[1]); c:Success("Mode -> " .. args[1]:lower()) end
	end)
	self:RegisterCommand("themes", "List all 12 themes", function(_, c)
		c:Log(table.concat(LockinSense:GetThemes(), ", "), c.Theme.RedBright)
	end)
	self:RegisterCommand("theme", "Switch theme: theme <name>", function(args, c)
		if args[1] and LockinSense:SetTheme(args[1]) then c:Success("Theme -> " .. args[1]:lower()) else c:Error("Unknown theme") end
	end)
	self:RegisterCommand("clear", "Clear console logs", function(_, c)
		for _, lbl in ipairs(c.Logs) do if lbl then lbl:Destroy() end end
		table.clear(c.Logs)
	end)

	-- Splash -> persistent Console pill
	if opts.Splash ~= false then
		local loader = new("Frame", {
			Name = "Loader",
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(310, 175),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Parent = Screen,
		})
		bind(loader, "BackgroundColor3", "Bg")
		bind(new("UIStroke", { Thickness = 1, Parent = loader }), "Color", "Border")
		local grad = new("UIGradient", { Rotation = 35, Parent = loader })
		table.insert(bindings, { inst = grad, prop = "GradSequence", key = "GradA" })
		grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, self.Theme.GradA), ColorSequenceKeypoint.new(1, self.Theme.GradB) })

		bind(new("TextLabel", { Text = "Console +++", Font = Enum.Font.GothamBold, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 26), Size = UDim2.new(1, -36, 0, 28), Parent = loader }), "TextColor3", "White")
		bind(new("TextLabel", { Text = (opts.Title or "LockinSense") .. " universal console", Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 52), Size = UDim2.new(1, -36, 0, 16), Parent = loader }), "TextColor3", "TextDim")
		local status = bind(new("TextLabel", { Text = "Building Explorer", Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(22, 108), Size = UDim2.new(1, -44, 0, 16), Parent = loader }), "TextColor3", "TextDim")
		local barBg = bind(new("Frame", { BorderSizePixel = 0, Position = UDim2.fromOffset(22, 128), Size = UDim2.new(1, -44, 0, 3), Parent = loader }), "BackgroundColor3", "Border")
		local barFill = bind(new("Frame", { BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0), Parent = barBg }), "BackgroundColor3", "Red")

		task.spawn(function()
			local steps = {
				{ "Building Explorer", 0.35, 0.35 },
				{ "Loading theme: " .. self.CurrentTheme, 0.72, 0.35 },
				{ "Initializing console...", 1.0, 0.30 },
			}
			for _, s in ipairs(steps) do
				status.Text = s[1]
				TweenService:Create(barFill, TweenInfo.new(s[3], Enum.EasingStyle.Quad), { Size = UDim2.new(s[2], 0, 1, 0) }):Play()
				task.wait(s[3] + 0.05)
			end
			loader:Destroy()
			revealPill()
			self:SetMode(self.Mode)
			self:Success("Loaded theme: " .. self.CurrentTheme)
		end)
	else
		revealPill()
		self:SetMode(self.Mode)
	end

	return self
end

-- ============================================================
-- CONSOLE API
-- ============================================================

function LockinSense:Log(text, color)
	local lbl = new("TextLabel", {
		Text = text,
		Font = Enum.Font.Code,
		TextSize = 11,
		TextColor3 = color or self.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = self.LogFrame,
	})
	table.insert(self.Logs, lbl)
	if #self.Logs > self.MaxLogs then
		local old = table.remove(self.Logs, 1)
		if old then old:Destroy() end
	end
	task.defer(function()
		if self.LogFrame then
			self.LogFrame.CanvasPosition = Vector2.new(0, self.LogFrame.AbsoluteCanvasSize.Y)
		end
	end)
	return lbl
end

function LockinSense:Echo(text) return self:Log(text, self.Theme.Red) end
function LockinSense:Success(text) return self:Log("> " .. text, self.Theme.TextDim) end
function LockinSense:Error(text) return self:Log("! " .. text, self.Theme.Red) end

function LockinSense:RegisterCommand(name, description, callback)
	self.Commands[name:lower()] = { Description = description, Callback = callback }
end

function LockinSense:Execute(text)
	local args = {}
	for word in text:gmatch("%S+") do table.insert(args, word) end
	if #args == 0 then return end
	local cmdName = args[1]:lower():gsub("^>", "")
	table.remove(args, 1)
	local cmd = self.Commands[cmdName]
	if cmd then
		local ok, err = pcall(cmd.Callback, args, self)
		if not ok then self:Error("Command error: " .. tostring(err)) end
	else
		self:Error("Unknown command: " .. cmdName)
	end
end

return LockinSense
