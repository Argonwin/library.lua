-- lockinsense unified library (Console +++ + Pill Toggle + LinoriaLib bridge)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local DefaultUser = LocalPlayer and LocalPlayer.Name or "worldwarrior10"

local function getParentGui()
	local ok, ui = pcall(function()
		return (gethui and gethui()) or CoreGui
	end)
	if ok and ui then return ui end
	return LocalPlayer:WaitForChild("PlayerGui")
end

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

local LockinSense = {
	Version = "3.0",
	Repo = "https://raw.githubusercontent.com/Argonwin/library.lua/main/",
	Presets = {
		agent      = { Bg = "100a0a", Main = "140c0c", Accent = "b93737", Outline = "3a2222", Font = "e8e4e4", GradA = "0e0a0a", GradB = "301010" },
		obsidian   = { Bg = "101013", Main = "141418", Accent = "788ee1", Outline = "303038", Font = "e6e6ea", GradA = "0e0e11", GradB = "1e2230" },
		linoria    = { Bg = "111112", Main = "151517", Accent = "4494dc", Outline = "2e2e32", Font = "e8e8eb", GradA = "0f0f10", GradB = "1a2430" },
		emerald    = { Bg = "0c110f", Main = "0f1512", Accent = "3ab678", Outline = "263a30", Font = "e2eae6", GradA = "0b0f0d", GradB = "142a20" },
		amethyst   = { Bg = "100d15", Main = "14101a", Accent = "9e68e2", Outline = "362a44", Font = "e8e2ee", GradA = "0e0c13", GradB = "241834" },
		amber      = { Bg = "130f0b", Main = "17120d", Accent = "d89836", Outline = "3c3022", Font = "ece6dc", GradA = "100d0a", GradB = "2c2012" },
		nord       = { Bg = "13171d", Main = "171c23", Accent = "80b4c4", Outline = "343e4c", Font = "e4e8ee", GradA = "11141a", GradB = "222c38" },
		rose       = { Bg = "130d10", Main = "181014", Accent = "d66288", Outline = "3e2833", Font = "ece2e7", GradA = "110c0e", GradB = "2e1622" },
		cyber      = { Bg = "0c1014", Main = "0f1419", Accent = "34c6d2", Outline = "263a44", Font = "e2ecee", GradA = "0b0e12", GradB = "122830" },
		monochrome = { Bg = "101010", Main = "141414", Accent = "cdcdcd", Outline = "363636", Font = "eaeaea", GradA = "0e0e0e", GradB = "222222" },
		matcha     = { Bg = "11130e", Main = "151711", Accent = "90b868", Outline = "343c2c", Font = "e6eae0", GradA = "0f110d", GradB = "222a1b" },
		bloodmoon  = { Bg = "0e090a", Main = "120b0c", Accent = "d42e42", Outline = "441e24", Font = "ece0e2", GradA = "0c0809", GradB = "340e14" },
	},
}

function LockinSense:Init(opts)
	opts = opts or {}
	local repo = opts.Repo or self.Repo
	local Username = opts.Username or DefaultUser
	local themeKey = string.lower(tostring(opts.Theme or "agent"))
	local preset = self.Presets[themeKey] or self.Presets.agent
	themeKey = self.Presets[themeKey] and themeKey or "agent"

	local ParentGui = getParentGui()
	local GUI_NAME = opts.Name or "LockinSenseConsoleUI"
	if ParentGui:FindFirstChild(GUI_NAME) then
		ParentGui[GUI_NAME]:Destroy()
	end

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = GUI_NAME
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = ParentGui

	local Colors = {
		BgDark    = Color3.fromHex(preset.Bg),
		Header    = Color3.fromHex(preset.Main),
		Border    = Color3.fromHex(preset.Outline),
		Accent    = Color3.fromHex(preset.Accent),
		TextMain  = Color3.fromHex(preset.Font),
		TextDim   = Color3.fromRGB(145, 132, 132),
		TextMuted = Color3.fromRGB(105, 95, 95),
	}

	-- 0. Top Pill: starts as "Console", toggles to "Close" + TopDock below it
	local Pill = Instance.new("TextButton")
	Pill.Name = "ConsolePill"
	Pill.Size = UDim2.fromOffset(74, 18)
	Pill.Position = UDim2.new(0.5, 0, 0, -24)
	Pill.AnchorPoint = Vector2.new(0.5, 0)
	Pill.BackgroundColor3 = Colors.BgDark
	Pill.BackgroundTransparency = 1
	Pill.TextTransparency = 1
	Pill.BorderSizePixel = 0
	Pill.Text = "Console"
	Pill.TextColor3 = Colors.TextMain
	Pill.Font = Enum.Font.Gotham
	Pill.TextSize = 10
	Pill.Visible = false
	Pill.ZIndex = 30
	Pill.Parent = ScreenGui

	local PillStroke = Instance.new("UIStroke")
	PillStroke.Color = Colors.Border
	PillStroke.Thickness = 1
	PillStroke.Transparency = 1
	PillStroke.Parent = Pill
	Instance.new("UICorner", Pill).CornerRadius = UDim.new(0, 3)

	-- 1. Splash ("Console +++")
	local LoaderFrame = Instance.new("Frame")
	LoaderFrame.Size = UDim2.fromOffset(310, 175)
	LoaderFrame.Position = UDim2.fromScale(0.5, 0.5)
	LoaderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	LoaderFrame.BackgroundColor3 = Colors.BgDark
	LoaderFrame.BorderSizePixel = 0
	LoaderFrame.Parent = ScreenGui
	Instance.new("UIStroke", LoaderFrame).Color = Colors.Border

	local grad = Instance.new("UIGradient")
	grad.Rotation = 35
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex(preset.GradA)),
		ColorSequenceKeypoint.new(1, Color3.fromHex(preset.GradB)),
	})
	grad.Parent = LoaderFrame

	local function loaderLabel(text, y, size, bold, color)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -36, 0, size + 8)
		l.Position = UDim2.fromOffset(22, y)
		l.BackgroundTransparency = 1
		l.Text = text
		l.TextColor3 = color
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
		l.TextSize = size
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Parent = LoaderFrame
		return l
	end

	loaderLabel("Console +++", 26, 18, true, Colors.TextMain)
	loaderLabel(opts.Subtitle or "Winhvh universal console", 52, 10, false, Colors.TextDim)
	local StatusLabel = loaderLabel("Building Explorer", 108, 10, false, Colors.TextDim)

	local BarBg = Instance.new("Frame")
	BarBg.Size = UDim2.new(1, -44, 0, 3)
	BarBg.Position = UDim2.fromOffset(22, 128)
	BarBg.BackgroundColor3 = Color3.fromRGB(45, 28, 28)
	BarBg.BorderSizePixel = 0
	BarBg.Parent = LoaderFrame

	local BarFill = Instance.new("Frame")
	BarFill.Size = UDim2.new(0, 0, 1, 0)
	BarFill.BackgroundColor3 = Colors.Accent
	BarFill.BorderSizePixel = 0
	BarFill.Parent = BarBg

	-- 2. TopDock (hidden until Pill is clicked -> Pill becomes "Close")
	local TopDock = Instance.new("Frame")
	TopDock.Size = UDim2.fromOffset(122, 58)
	TopDock.Position = UDim2.new(0.5, 0, 0, 28)
	TopDock.AnchorPoint = Vector2.new(0.5, 0)
	TopDock.BackgroundColor3 = Colors.BgDark
	TopDock.BackgroundTransparency = 0.08
	TopDock.BorderSizePixel = 0
	TopDock.Visible = false
	TopDock.ZIndex = 25
	TopDock.Parent = ScreenGui
	Instance.new("UIStroke", TopDock).Color = Colors.Border

	local function makeDockBtn(label, iconText, x)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(52, 46)
		b.Position = UDim2.fromOffset(x, 6)
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Parent = TopDock

		local ic = Instance.new("TextLabel")
		ic.Size = UDim2.new(1, 0, 0, 24)
		ic.BackgroundTransparency = 1
		ic.Text = iconText
		ic.TextColor3 = Colors.TextMain
		ic.Font = Enum.Font.GothamBold
		ic.TextSize = 15
		ic.Parent = b

		local tx = Instance.new("TextLabel")
		tx.Size = UDim2.new(1, 0, 0, 14)
		tx.Position = UDim2.fromOffset(0, 26)
		tx.BackgroundTransparency = 1
		tx.Text = label
		tx.TextColor3 = Colors.TextDim
		tx.Font = Enum.Font.Gotham
		tx.TextSize = 10
		tx.Parent = b
		return b
	end

	local ConsoleDockBtn = makeDockBtn("console", "📄", 6)
	local LinoriaDockBtn = makeDockBtn("linoria", "📦", 64)

	-- 3. Winhvh Console Window
	local MainFrame = Instance.new("Frame")
	MainFrame.Size = UDim2.fromOffset(510, 310)
	MainFrame.Position = UDim2.fromScale(0.5, 0.5)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BackgroundColor3 = Colors.BgDark
	MainFrame.BorderSizePixel = 0
	MainFrame.Visible = false
	MainFrame.ClipsDescendants = true
	MainFrame.Parent = ScreenGui
	Instance.new("UIStroke", MainFrame).Color = Colors.Border

	local Header = Instance.new("Frame")
	Header.Size = UDim2.new(1, 0, 0, 34)
	Header.BackgroundColor3 = Colors.Header
	Header.BorderSizePixel = 0
	Header.Parent = MainFrame
	makeDraggable(MainFrame, Header)

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(0.7, 0, 1, 0)
	TitleLabel.Position = UDim2.fromOffset(12, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.RichText = true
	TitleLabel.Text = string.format('<b>%s</b> <font color="#9a8b8b">: %s</font>', opts.Title or "Winhvh", Username)
	TitleLabel.TextColor3 = Colors.TextMain
	TitleLabel.Font = Enum.Font.Gotham
	TitleLabel.TextSize = 12
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Parent = Header

	local OutputScroll = Instance.new("ScrollingFrame")
	OutputScroll.Size = UDim2.new(1, -12, 1, -76)
	OutputScroll.Position = UDim2.fromOffset(8, 40)
	OutputScroll.BackgroundTransparency = 1
	OutputScroll.BorderSizePixel = 0
	OutputScroll.ScrollBarThickness = 5
	OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	OutputScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	OutputScroll.Parent = MainFrame
	local layout = Instance.new("UIListLayout", OutputScroll)
	layout.Padding = UDim.new(0, 4)

	local InputFrame = Instance.new("Frame")
	InputFrame.Size = UDim2.new(1, 0, 0, 30)
	InputFrame.Position = UDim2.new(0, 0, 1, -30)
	InputFrame.BackgroundColor3 = Colors.Header
	InputFrame.BorderSizePixel = 0
	InputFrame.Parent = MainFrame

	local CommandBox = Instance.new("TextBox")
	CommandBox.Size = UDim2.new(1, -24, 1, 0)
	CommandBox.Position = UDim2.fromOffset(12, 0)
	CommandBox.BackgroundTransparency = 1
	CommandBox.PlaceholderText = "type a command... (>help, >mode linoria, >mode console)"
	CommandBox.PlaceholderColor3 = Colors.TextMuted
	CommandBox.Text = ""
	CommandBox.TextColor3 = Colors.TextMain
	CommandBox.Font = Enum.Font.Code
	CommandBox.TextSize = 11
	CommandBox.TextXAlignment = Enum.TextXAlignment.Left
	CommandBox.ClearTextOnFocus = false
	CommandBox.Parent = InputFrame

	-- 4. Load real LinoriaLib + ThemeManager + SaveManager
	local Linoria = loadstring(game:HttpGet(repo .. "Linoria.lua"))()
	local ThemeManager = loadstring(game:HttpGet(repo .. "ThemeManager.lua"))()
	local SaveManager = loadstring(game:HttpGet(repo .. "SaveManager.lua"))()

	-- Match Linoria palette to the active preset
	Linoria.BackgroundColor = Colors.BgDark
	Linoria.MainColor = Colors.Header
	Linoria.AccentColor = Colors.Accent
	Linoria.OutlineColor = Colors.Border
	Linoria.FontColor = Colors.TextMain
	Linoria.AccentColorDark = Linoria:GetDarkerColor(Linoria.AccentColor)
	Linoria:UpdateColorsUsingRegistry()

	local Window = Linoria:CreateWindow({
		Title = (opts.Title or "LockinSense") .. " | " .. Username,
		Center = true,
		AutoShow = false,
		TabPadding = 8,
		MenuFadeTime = 0.15,
	})

	ThemeManager:SetLibrary(Linoria)
	SaveManager:SetLibrary(Linoria)
	SaveManager:IgnoreThemeSettings()
	SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
	ThemeManager:SetFolder(opts.Folder or "LockinSense")
	SaveManager:SetFolder((opts.Folder or "LockinSense") .. "/configs")

	local api = {
		ScreenGui = ScreenGui,
		Linoria = Linoria,
		ThemeManager = ThemeManager,
		SaveManager = SaveManager,
		Window = Window,
		Mode = string.lower(tostring(opts.Mode or "console")),
		Theme = themeKey,
		Commands = {},
	}

	local order = 0
	function api:Log(text, color)
		order += 1
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = order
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

	function api:SetMode(mode)
		mode = string.lower(tostring(mode))
		self.Mode = mode
		if mode == "linoria" then
			MainFrame.Visible = false
			if Window.Holder then Window.Holder.Visible = true end
		else
			if Window.Holder then Window.Holder.Visible = false end
			MainFrame.Visible = true
		end
	end

	local dockOpen = false
	local function setDock(open)
		dockOpen = open
		TopDock.Visible = open
		Pill.Text = open and "Close" or "Console"
	end

	Pill.MouseButton1Click:Connect(function()
		setDock(not dockOpen)
	end)

	ConsoleDockBtn.MouseButton1Click:Connect(function()
		api:SetMode("console")
		setDock(false)
	end)

	LinoriaDockBtn.MouseButton1Click:Connect(function()
		api:SetMode("linoria")
		setDock(false)
	end)

	CommandBox.FocusLost:Connect(function(enter)
		if not enter then return end
		local raw = CommandBox.Text
		CommandBox.Text = ""
		if raw == "" then return end
		local args = raw:lower():gsub("^>", ""):split(" ")
		local cmd = args[1]
		if cmd == "help" then
			api:Log("Commands: >help, >clear, >mode <console|linoria>, >dock", Colors.TextMain)
		elseif cmd == "clear" then
			for _, c in ipairs(OutputScroll:GetChildren()) do
				if c:IsA("TextLabel") then c:Destroy() end
			end
		elseif cmd == "mode" and args[2] then
			api:SetMode(args[2])
			api:Log("Mode -> " .. args[2], Colors.Accent)
		elseif cmd == "dock" then
			setDock(not dockOpen)
		elseif api.Commands[cmd] then
			api.Commands[cmd](args, api)
		else
			api:Log("Unknown command: " .. raw, Colors.Accent)
		end
	end)

	-- Splash sequence: ONLY pops the "Console" pill at the top after hiding
	task.spawn(function()
		local ok, err = pcall(function()
			local steps = {
				{ "Building Explorer", 0.35, 0.40 },
				{ "Loading saved theme: " .. themeKey, 0.72, 0.40 },
				{ "Initializing console...", 1.00, 0.30 },
			}
			for _, s in ipairs(steps) do
				if not LoaderFrame.Parent then return end
				StatusLabel.Text = s[1]
				TweenService:Create(BarFill, TweenInfo.new(s[3], Enum.EasingStyle.Quad), { Size = UDim2.new(s[2], 0, 1, 0) }):Play()
				task.wait(s[3] + 0.06)
			end
		end)

		LoaderFrame.Visible = false
		Pill.Visible = true
		local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(Pill, ti, { Position = UDim2.new(0.5, 0, 0, 6), BackgroundTransparency = 0.08, TextTransparency = 0 }):Play()
		TweenService:Create(PillStroke, ti, { Transparency = 0 }):Play()

		api:SetMode(api.Mode)
		if not ok then api:Log("Loader note: " .. tostring(err), Colors.Accent) end
		api:Log("Click 'Console' at top to open dock (console / linoria)", Colors.TextMain)
	end)

	return api
end

return LockinSense
