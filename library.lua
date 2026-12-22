local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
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
	CornerAnchor = Vector2.new(0, 1),
	CornerPosition = UDim2.new(0, 18, 1, -18),
	CornerSize = UDim2.fromOffset(260, 340),
	MascotTransparency = 0.04,
	MascotEnabled = true,
}

local DefaultAssetUrls = {
	terminal = "https://raw.githubusercontent.com/Argonwin/library.lua/main/assets/terminal_white.png",
	settings = "https://raw.githubusercontent.com/Argonwin/library.lua/main/assets/settings_white.png",
	power    = "https://raw.githubusercontent.com/Argonwin/library.lua/main/assets/power_white.png",
	mascot   = "https://raw.githubusercontent.com/Argonwin/library.lua/main/assets/mascot.png",
}

local DefaultGlyphs = {
	terminal = ">_",
	settings = "≡",
	power    = "⏻",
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

local function isValidPng(data)
	return type(data) == "string" and #data >= 8 and data:sub(1, 8) == "\137PNG\r\n\26\n"
end

local function ensureGitAsset(folder, fileBase, url, forceRefresh)
	if not (makefolder and isfolder and writefile and isfile and readfile and getcustomasset) then
		return ""
	end
	if type(url) ~= "string" or url == "" then
		return ""
	end
	local base = tostring(folder or "LockinSenseSettings")
	local assetsDir = base .. "/assets"
	local filePath = assetsDir .. "/" .. fileBase .. ".png"
	if not isfolder(base) then pcall(makefolder, base) end
	if not isfolder(assetsDir) then pcall(makefolder, assetsDir) end

	local needsDownload = forceRefresh or (not isfile(filePath))
	if not needsDownload then
		local ok, existing = pcall(readfile, filePath)
		if not ok or not isValidPng(existing) then
			needsDownload = true
		end
	end

	if needsDownload then
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if ok and isValidPng(body) then
			pcall(writefile, filePath, body)
		elseif not isfile(filePath) then
			return ""
		end
	end

	local ok, asset = pcall(getcustomasset, filePath)
	if ok and type(asset) == "string" then
		return asset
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
	agent      = { BgDark = Color3.fromRGB(16, 11, 11), Header = Color3.fromRGB(20, 14, 14), Border = Color3.fromRGB(52, 36, 36), Accent = Color3.fromRGB(195, 58, 58),  TextMain = Color3.fromRGB(235, 235, 238), TextDim = Color3.fromRGB(165, 162, 162), TextMuted = Color3.fromRGB(110, 106, 106), GradA = Color3.fromRGB(14, 10, 10), GradB = Color3.fromRGB(40, 16, 16) },
	obsidian   = { BgDark = Color3.fromRGB(15, 16, 19), Header = Color3.fromRGB(19, 20, 24), Border = Color3.fromRGB(46, 48, 56), Accent = Color3.fromRGB(122, 146, 232), TextMain = Color3.fromRGB(235, 235, 238), TextDim = Color3.fromRGB(160, 162, 170), TextMuted = Color3.fromRGB(108, 110, 118), GradA = Color3.fromRGB(13, 14, 17), GradB = Color3.fromRGB(28, 32, 46) },
	emerald    = { BgDark = Color3.fromRGB(13, 17, 15), Header = Color3.fromRGB(16, 21, 18), Border = Color3.fromRGB(40, 54, 47), Accent = Color3.fromRGB(64, 192, 128),  TextMain = Color3.fromRGB(235, 238, 236), TextDim = Color3.fromRGB(158, 166, 162), TextMuted = Color3.fromRGB(106, 112, 109), GradA = Color3.fromRGB(11, 15, 13), GradB = Color3.fromRGB(20, 40, 31) },
	amethyst   = { BgDark = Color3.fromRGB(16, 14, 20), Header = Color3.fromRGB(20, 17, 25), Border = Color3.fromRGB(52, 44, 64), Accent = Color3.fromRGB(166, 114, 234), TextMain = Color3.fromRGB(235, 235, 238), TextDim = Color3.fromRGB(162, 158, 170), TextMuted = Color3.fromRGB(108, 106, 118), GradA = Color3.fromRGB(14, 12, 18), GradB = Color3.fromRGB(34, 24, 50) },
	amber      = { BgDark = Color3.fromRGB(18, 15, 12), Header = Color3.fromRGB(23, 19, 15), Border = Color3.fromRGB(58, 49, 38), Accent = Color3.fromRGB(224, 160, 62),  TextMain = Color3.fromRGB(238, 236, 232), TextDim = Color3.fromRGB(166, 162, 156), TextMuted = Color3.fromRGB(114, 110, 105), GradA = Color3.fromRGB(16, 13, 10), GradB = Color3.fromRGB(42, 32, 19) },
	nord       = { BgDark = Color3.fromRGB(18, 21, 26), Header = Color3.fromRGB(22, 26, 32), Border = Color3.fromRGB(50, 58, 70), Accent = Color3.fromRGB(132, 186, 204), TextMain = Color3.fromRGB(235, 238, 242), TextDim = Color3.fromRGB(158, 164, 172), TextMuted = Color3.fromRGB(106, 112, 120), GradA = Color3.fromRGB(16, 19, 24), GradB = Color3.fromRGB(32, 40, 52) },
	rose       = { BgDark = Color3.fromRGB(19, 14, 16), Header = Color3.fromRGB(24, 18, 21), Border = Color3.fromRGB(58, 42, 49), Accent = Color3.fromRGB(222, 106, 144), TextMain = Color3.fromRGB(238, 235, 236), TextDim = Color3.fromRGB(166, 160, 163), TextMuted = Color3.fromRGB(114, 108, 111), GradA = Color3.fromRGB(16, 12, 14), GradB = Color3.fromRGB(44, 22, 32) },
	cyber      = { BgDark = Color3.fromRGB(13, 16, 19), Header = Color3.fromRGB(16, 20, 24), Border = Color3.fromRGB(40, 54, 62), Accent = Color3.fromRGB(60, 206, 218),  TextMain = Color3.fromRGB(235, 238, 240), TextDim = Color3.fromRGB(158, 166, 168), TextMuted = Color3.fromRGB(106, 112, 115), GradA = Color3.fromRGB(11, 14, 17), GradB = Color3.fromRGB(18, 38, 46) },
	monochrome = { BgDark = Color3.fromRGB(16, 16, 17), Header = Color3.fromRGB(21, 21, 22), Border = Color3.fromRGB(52, 52, 54), Accent = Color3.fromRGB(210, 210, 214), TextMain = Color3.fromRGB(235, 235, 238), TextDim = Color3.fromRGB(160, 160, 164), TextMuted = Color3.fromRGB(108, 108, 112), GradA = Color3.fromRGB(14, 14, 15), GradB = Color3.fromRGB(32, 32, 34) },
	matcha     = { BgDark = Color3.fromRGB(16, 18, 14), Header = Color3.fromRGB(20, 22, 17), Border = Color3.fromRGB(50, 56, 44), Accent = Color3.fromRGB(152, 192, 112), TextMain = Color3.fromRGB(236, 238, 234), TextDim = Color3.fromRGB(160, 164, 156), TextMuted = Color3.fromRGB(108, 112, 104), GradA = Color3.fromRGB(14, 16, 12), GradB = Color3.fromRGB(32, 40, 26) },
	bloodmoon  = { BgDark = Color3.fromRGB(15, 11, 12), Header = Color3.fromRGB(19, 14, 15), Border = Color3.fromRGB(62, 34, 39), Accent = Color3.fromRGB(220, 58, 76),  TextMain = Color3.fromRGB(238, 234, 235), TextDim = Color3.fromRGB(164, 158, 159), TextMuted = Color3.fromRGB(112, 106, 107), GradA = Color3.fromRGB(13, 9, 10),  GradB = Color3.fromRGB(48, 15, 20) },
	graphite   = { BgDark = Color3.fromRGB(16, 16, 17), Header = Color3.fromRGB(21, 21, 22), Border = Color3.fromRGB(52, 52, 54), Accent = Color3.fromRGB(210, 210, 214), TextMain = Color3.fromRGB(235, 235, 238), TextDim = Color3.fromRGB(160, 160, 164), TextMuted = Color3.fromRGB(108, 108, 112), GradA = Color3.fromRGB(14, 14, 15), GradB = Color3.fromRGB(32, 32, 34) },
}

local lockinsense = { Version = "v15-winhvh-mobile", Themes = Themes }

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

	local assetUrls = {}
	for k, v in pairs(DefaultAssetUrls) do assetUrls[k] = v end
	if type(opts.AssetUrls) == "table" then
		for k, v in pairs(opts.AssetUrls) do assetUrls[k] = v end
	end

	local forceRefresh = opts.RefreshAssets == true
	local assets = {
		terminal = ensureGitAsset(folder, "terminal_white", assetUrls.terminal, forceRefresh),
		settings = ensureGitAsset(folder, "settings_white", assetUrls.settings, forceRefresh),
		power    = ensureGitAsset(folder, "power_white",    assetUrls.power,    forceRefresh),
		mascot   = ensureGitAsset(folder, "mascot",         assetUrls.mascot,   forceRefresh),
	}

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
	ConsolePill.Size = UDim2.fromOffset(68, 17)
	ConsolePill.Position = UDim2.new(0.5, 0, 0, -24)
	ConsolePill.AnchorPoint = Vector2.new(0.5, 0)
	ConsolePill.BackgroundColor3 = Color3.fromRGB(18, 17, 17)
	ConsolePill.TextColor3 = Color3.fromRGB(235, 235, 238)
	ConsolePill.BackgroundTransparency = 1
	ConsolePill.TextTransparency = 1
	ConsolePill.BorderSizePixel = 0
	ConsolePill.Text = "Console"
	ConsolePill.Font = Enum.Font.Gotham
	ConsolePill.TextSize = 10
	ConsolePill.Visible = false
	ConsolePill.ZIndex = 25
	ConsolePill.Parent = ScreenGui
	local PillStroke = Instance.new("UIStroke")
	PillStroke.Color = Color3.fromRGB(54, 52, 52)
	PillStroke.Thickness = 1
	PillStroke.Transparency = 1
	PillStroke.Parent = ConsolePill
	Instance.new("UICorner", ConsolePill).CornerRadius = UDim.new(0, 2)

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
	TopDock.Size = UDim2.fromOffset(162, 50)
	TopDock.Position = UDim2.new(0.5, 0, 0, 26)
	TopDock.AnchorPoint = Vector2.new(0.5, 0)
	TopDock.BackgroundColor3 = Color3.fromRGB(18, 17, 17)
	TopDock.BackgroundTransparency = 0.05
	TopDock.BorderSizePixel = 0
	TopDock.Visible = false
	TopDock.ZIndex = 22
	TopDock.Parent = ScreenGui
	local DockStroke = Instance.new("UIStroke")
	DockStroke.Color = Color3.fromRGB(58, 56, 56)
	DockStroke.Thickness = 1
	DockStroke.Parent = TopDock
	Instance.new("UICorner", TopDock).CornerRadius = UDim.new(0, 2)

	local function makeDockBtn(key, x)
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(44, 28)
		b.Position = UDim2.fromOffset(x, 6)
		b.BackgroundColor3 = Color3.fromRGB(32, 31, 31)
		b.BackgroundTransparency = 0.25
		b.BorderSizePixel = 0
		b.Text = ""
		b.ZIndex = 23
		b.Parent = TopDock
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 2)

		local assetUri = assets[key]
		if assetUri and assetUri ~= "" then
			local ic = Instance.new("ImageLabel")
			ic.Size = UDim2.fromOffset(16, 16)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.BackgroundTransparency = 1
			ic.Image = assetUri
			ic.ImageColor3 = Color3.new(1, 1, 1)
			ic.ZIndex = 24
			ic.Parent = b
		else
			local gl = Instance.new("TextLabel")
			gl.Size = UDim2.fromScale(1, 1)
			gl.BackgroundTransparency = 1
			gl.Text = DefaultGlyphs[key] or "•"
			gl.Font = Enum.Font.Code
			gl.TextSize = 13
			gl.TextColor3 = Color3.fromRGB(238, 238, 240)
			gl.ZIndex = 24
			gl.Parent = b
		end
		return b
	end
	local ConsoleDockBtn  = makeDockBtn("terminal", 7)
	local SettingsDockBtn = makeDockBtn("settings", 59)
	local UnloadDockBtn   = makeDockBtn("power",    111)

	local DockHint = Instance.new("TextLabel")
	DockHint.Size = UDim2.new(1, -14, 0, 11)
	DockHint.Position = UDim2.fromOffset(7, 36)
	DockHint.BackgroundTransparency = 1
	DockHint.Text = "console select"
	DockHint.Font = Enum.Font.Gotham
	DockHint.TextSize = 9
	DockHint.TextXAlignment = Enum.TextXAlignment.Left
	DockHint.TextColor3 = Color3.fromRGB(165, 165, 170)
	DockHint.ZIndex = 23
	DockHint.Parent = TopDock

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.Size = UDim2.fromOffset(540, 295)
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

	local Header = Instance.new("Frame"); Header.Size = UDim2.new(1, 0, 0, 28); Header.BorderSizePixel = 0; Header.ZIndex = 8; Header.Parent = MainFrame
	bind(Header, "BackgroundColor3", "Header")
	makeDraggable(MainFrame, Header)
	local HeaderLine = Instance.new("Frame"); HeaderLine.Size = UDim2.new(1, 0, 0, 1); HeaderLine.Position = UDim2.new(0, 0, 1, -1); HeaderLine.BorderSizePixel = 0; HeaderLine.ZIndex = 9; HeaderLine.Parent = Header
	bind(HeaderLine, "BackgroundColor3", "Border")

	local TitleLabel = Instance.new("TextLabel"); TitleLabel.Size = UDim2.new(0.56, 0, 1, 0); TitleLabel.Position = UDim2.fromOffset(10, 0); TitleLabel.BackgroundTransparency = 1; TitleLabel.RichText = true; TitleLabel.ZIndex = 9
	TitleLabel.Text = string.format('<b>%s</b> : %s', opts.Title or "Winhvh", username)
	TitleLabel.Font = Enum.Font.Gotham; TitleLabel.TextSize = 11; TitleLabel.TextXAlignment = Enum.TextXAlignment.Left; TitleLabel.Parent = Header
	bind(TitleLabel, "TextColor3", "TextMain")

	local TagLabel = Instance.new("TextLabel"); TagLabel.Size = UDim2.new(0.32, 0, 1, 0); TagLabel.Position = UDim2.new(0.56, 0, 0, 0); TagLabel.BackgroundTransparency = 1; TagLabel.ZIndex = 9
	TagLabel.Text = opts.Tag or "CONSOLE"; TagLabel.Font = Enum.Font.GothamBold; TagLabel.TextSize = 9; TagLabel.TextXAlignment = Enum.TextXAlignment.Right; TagLabel.TextTruncate = Enum.TextTruncate.AtEnd; TagLabel.Parent = Header
	bind(TagLabel, "TextColor3", "Accent")

	local MinBtn = Instance.new("TextButton"); MinBtn.Size = UDim2.fromOffset(22, 28); MinBtn.Position = UDim2.new(1, -44, 0, 0); MinBtn.BackgroundTransparency = 1; MinBtn.Text = "–"; MinBtn.Font = Enum.Font.GothamBold; MinBtn.TextSize = 13; MinBtn.ZIndex = 9; MinBtn.Parent = Header; bind(MinBtn, "TextColor3", "TextDim")
	local MaxBtn = Instance.new("TextButton"); MaxBtn.Size = UDim2.fromOffset(22, 28); MaxBtn.Position = UDim2.new(1, -22, 0, 0); MaxBtn.BackgroundTransparency = 1; MaxBtn.Text = "+"; MaxBtn.Font = Enum.Font.GothamBold; MaxBtn.TextSize = 13; MaxBtn.ZIndex = 9; MaxBtn.Parent = Header; bind(MaxBtn, "TextColor3", "TextDim")

	local ContentClip = Instance.new("Frame")
	ContentClip.Name = "ContentClip"
	ContentClip.Size = UDim2.new(1, 0, 1, -54)
	ContentClip.Position = UDim2.fromOffset(0, 28)
	ContentClip.BackgroundTransparency = 1
	ContentClip.ClipsDescendants = true
	ContentClip.ZIndex = 7
	ContentClip.Parent = MainFrame

	local OutputScroll = Instance.new("ScrollingFrame")
	OutputScroll.Size = UDim2.new(1, -18, 1, -8)
	OutputScroll.Position = UDim2.fromOffset(8, 4)
	OutputScroll.BackgroundTransparency = 1
	OutputScroll.BorderSizePixel = 0
	OutputScroll.ScrollBarThickness = 0
	OutputScroll.ScrollBarImageTransparency = 1
	OutputScroll.ElasticBehavior = Enum.ElasticBehavior.Never
	OutputScroll.ZIndex = 8
	OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	OutputScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	OutputScroll.Parent = ContentClip
	local OutputLayout = Instance.new("UIListLayout"); OutputLayout.SortOrder = Enum.SortOrder.LayoutOrder; OutputLayout.Padding = UDim.new(0, 2); OutputLayout.Parent = OutputScroll

	local ScrollHitbox = Instance.new("TextButton")
	ScrollHitbox.Name = "CustomScrollHitbox"
	ScrollHitbox.Size = UDim2.new(0, 24, 1, 0)
	ScrollHitbox.Position = UDim2.new(1, -24, 0, 0)
	ScrollHitbox.BackgroundTransparency = 1
	ScrollHitbox.BorderSizePixel = 0
	ScrollHitbox.Text = ""
	ScrollHitbox.AutoButtonColor = false
	ScrollHitbox.Visible = false
	ScrollHitbox.ZIndex = 11
	ScrollHitbox.Parent = ContentClip

	local ScrollTrack = Instance.new("Frame")
	ScrollTrack.Name = "CustomScrollTrack"
	ScrollTrack.Size = UDim2.new(0, 3, 1, -8)
	ScrollTrack.Position = UDim2.new(1, -5, 0, 4)
	ScrollTrack.BackgroundColor3 = Color3.fromRGB(32, 30, 30)
	ScrollTrack.BackgroundTransparency = 0.4
	ScrollTrack.BorderSizePixel = 0
	ScrollTrack.Visible = false
	ScrollTrack.ZIndex = 10
	ScrollTrack.Parent = ContentClip

	local ScrollThumb = Instance.new("Frame")
	ScrollThumb.Name = "CustomScrollThumb"
	ScrollThumb.Size = UDim2.new(1, 0, 0, 24)
	ScrollThumb.Position = UDim2.new(0, 0, 0, 0)
	ScrollThumb.BorderSizePixel = 0
	ScrollThumb.ZIndex = 11
	ScrollThumb.Parent = ScrollTrack
	bind(ScrollThumb, "BackgroundColor3", "Accent")

	local draggingThumb = false
	local thumbDragStartY = 0
	local thumbStartCanvasY = 0

	local function syncScrollbar()
		if not OutputScroll.Parent then return end
		local viewH = OutputScroll.AbsoluteWindowSize.Y
		local canvasH = OutputScroll.AbsoluteCanvasSize.Y
		local trackH = ScrollTrack.AbsoluteSize.Y
		if viewH <= 0 or canvasH <= viewH + 1 or trackH <= 0 then
			ScrollTrack.Visible = false
			ScrollHitbox.Visible = false
			return
		end
		ScrollTrack.Visible = true
		ScrollHitbox.Visible = true
		local ratio = math.clamp(viewH / canvasH, 0.14, 1)
		local thumbH = math.max(20, math.floor(trackH * ratio))
		local maxCanvas = math.max(1, canvasH - viewH)
		local maxThumbTravel = math.max(1, trackH - thumbH)
		local pct = math.clamp(OutputScroll.CanvasPosition.Y / maxCanvas, 0, 1)
		ScrollThumb.Size = UDim2.new(1, 0, 0, thumbH)
		ScrollThumb.Position = UDim2.new(0, 0, 0, math.floor(maxThumbTravel * pct))
	end

	local function beginThumbDrag(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingThumb = true
			thumbDragStartY = input.Position.Y
			thumbStartCanvasY = OutputScroll.CanvasPosition.Y
		end
	end

	ScrollHitbox.InputBegan:Connect(beginThumbDrag)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingThumb = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if not draggingThumb then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local viewH = OutputScroll.AbsoluteWindowSize.Y
			local canvasH = OutputScroll.AbsoluteCanvasSize.Y
			local trackH = ScrollTrack.AbsoluteSize.Y
			local thumbH = ScrollThumb.AbsoluteSize.Y
			local maxCanvas = math.max(0, canvasH - viewH)
			local maxThumbTravel = math.max(1, trackH - thumbH)
			local deltaCanvas = ((input.Position.Y - thumbDragStartY) / maxThumbTravel) * maxCanvas
			OutputScroll.CanvasPosition = Vector2.new(0, math.clamp(thumbStartCanvasY + deltaCanvas, 0, maxCanvas))
			syncScrollbar()
		end
	end)

	OutputScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(syncScrollbar)
	OutputScroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(syncScrollbar)
	OutputScroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(syncScrollbar)

	local InputFrame = Instance.new("Frame"); InputFrame.Size = UDim2.new(1, 0, 0, 26); InputFrame.Position = UDim2.new(0, 0, 1, -26); InputFrame.BorderSizePixel = 0; InputFrame.ZIndex = 8; InputFrame.Parent = MainFrame
	bind(InputFrame, "BackgroundColor3", "Header")
	local InputLine = Instance.new("Frame"); InputLine.Size = UDim2.new(1, 0, 0, 1); InputLine.BorderSizePixel = 0; InputLine.ZIndex = 9; InputLine.Parent = InputFrame
	bind(InputLine, "BackgroundColor3", "Border")

	local CommandBox = Instance.new("TextBox")
	CommandBox.Size = UDim2.new(1, -20, 1, 0); CommandBox.Position = UDim2.fromOffset(10, 0); CommandBox.BackgroundTransparency = 1; CommandBox.ZIndex = 9
	CommandBox.PlaceholderText = "type a command... (>help)"
	CommandBox.Text = ""; CommandBox.Font = Enum.Font.Code; CommandBox.TextSize = 11; CommandBox.TextXAlignment = Enum.TextXAlignment.Left; CommandBox.ClearTextOnFocus = false; CommandBox.Parent = InputFrame
	bind(CommandBox, "TextColor3", "TextMain"); bind(CommandBox, "PlaceholderColor3", "TextMuted")


	local savedFramePos = nil
	local savedFrameAnchor = nil
	local function shiftForKeyboard(active)
		if not UserInputService.TouchEnabled then return end
		if active then
			if not savedFramePos then
				savedFramePos = MainFrame.Position
				savedFrameAnchor = MainFrame.AnchorPoint
			end
			TweenService:Create(MainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 34),
			}):Play()
		elseif savedFramePos then
			local pos, anc = savedFramePos, savedFrameAnchor
			savedFramePos = nil
			savedFrameAnchor = nil
			TweenService:Create(MainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad), {
				AnchorPoint = anc,
				Position = pos,
			}):Play()
		end
	end

	CommandBox.Focused:Connect(function() shiftForKeyboard(true) end)

	local mascotAllowed = isOwner() and assets.mascot ~= ""
	local mascotEnabled = mascotAllowed and OwnerLock.MascotEnabled

	local MascotFrame = Instance.new("ImageLabel")
	MascotFrame.Name = "OwnerMascot"
	MascotFrame.Parent = ScreenGui
	MascotFrame.Active = false
	MascotFrame.AnchorPoint = OwnerLock.CornerAnchor
	MascotFrame.Position = OwnerLock.CornerPosition
	MascotFrame.Size = OwnerLock.CornerSize
	MascotFrame.BackgroundTransparency = 1
	MascotFrame.ScaleType = Enum.ScaleType.Fit
	MascotFrame.Image = mascotAllowed and assets.mascot or ""
	MascotFrame.ImageColor3 = Color3.new(1, 1, 1)
	MascotFrame.ImageTransparency = OwnerLock.MascotTransparency
	MascotFrame.ZIndex = 16
	MascotFrame.Visible = false

	local function syncMascot()
		MascotFrame.Visible = mascotAllowed and MainFrame.Visible and mascotEnabled
	end

	local api = {
		Folder = folder,
		ScreenGui = ScreenGui,
		Commands = {},
		CommandDescriptions = {},
		HelpRows = {},
		Cleanups = {},
		Connections = {},
		Threads = {},
		Themes = Themes,
		CurrentTheme = themeName,
		Credits = opts.Credits or { opts.Title or "LockinSense", opts.Credit or "created by hxdwp" },
		Unloaded = false,
	}

	function api:SetTag(newTag)
		TagLabel.Text = tostring(newTag or "")
	end

	function api:RegisterCommand(name, desc, fn)
		local key = string.lower(tostring(name or ""))
		if key == "" or type(fn) ~= "function" then return false end
		self.Commands[key] = fn
		if desc ~= nil then
			self.CommandDescriptions[key] = tostring(desc)
		end
		return true
	end

	function api:SetHelpRows(rows)
		self.HelpRows = type(rows) == "table" and rows or {}
	end

	function api:GetHelpRows()
		return self.HelpRows
	end

	function api:OnSettingsDock(fn)
		self._onSettingsDock = fn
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

	api:RegisterConnection(MainFrame:GetPropertyChangedSignal("Visible"):Connect(syncMascot))

	function api:GetMascotEnabled()
		return mascotAllowed and mascotEnabled
	end

	function api:SetMascotEnabled(state)
		if not mascotAllowed then return false end
		mascotEnabled = not not state
		syncMascot()
		return true
	end

	local lineOrder = 0
	local scrollQueued = false
	local function queueScroll()
		if scrollQueued then return end
		scrollQueued = true
		task.defer(function()
			scrollQueued = false
			if OutputScroll.Parent then
				OutputScroll.CanvasPosition = Vector2.new(0, OutputScroll.AbsoluteCanvasSize.Y)
				syncScrollbar()
			end
		end)
	end

	local function resolveRowColorKey(accentOrKey)
		if type(accentOrKey) == "string" and Colors[accentOrKey] then
			return accentOrKey
		end
		return "TextMain"
	end

	local function addRow(cmdText, descText, accentOrKey)
		if api.Unloaded or not OutputScroll.Parent then return end
		lineOrder += 1
		local isSpacer = cmdText == "" and descText == ""
		local row = Instance.new("Frame")
		row.LayoutOrder = lineOrder
		row.Size = UDim2.new(1, -10, 0, isSpacer and 7 or 15)
		row.BackgroundTransparency = 1
		row.ZIndex = 8
		row.Parent = OutputScroll
		if isSpacer then return end

		local colorKey = resolveRowColorKey(accentOrKey)

		local left = Instance.new("TextLabel")
		left.Size = UDim2.new(0, 152, 1, 0); left.BackgroundTransparency = 1; left.Text = cmdText; left.ZIndex = 9
		left.Font = Enum.Font.Code; left.TextSize = 11; left.TextXAlignment = Enum.TextXAlignment.Left; left.Parent = row
		left.TextColor3 = Colors[colorKey]

		local right = Instance.new("TextLabel")
		right.Size = UDim2.new(1, -156, 1, 0); right.Position = UDim2.fromOffset(156, 0); right.BackgroundTransparency = 1; right.Text = descText; right.ZIndex = 9
		right.Font = Enum.Font.Code; right.TextSize = 11; right.TextXAlignment = Enum.TextXAlignment.Left; right.TextTruncate = Enum.TextTruncate.AtEnd; right.Parent = row
		right.TextColor3 = Colors.TextMain

		table.insert(rowBindings, { left = left, right = right, colorKey = colorKey })
	end

	function api:ClearOutput()
		for _, c in ipairs(OutputScroll:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
		table.clear(rowBindings)
		table.clear(logBindings)
		lineOrder = 0
		syncScrollbar()
	end

	function api:Log(text, colorKeyOrColor)
		if self.Unloaded or not OutputScroll.Parent then return end
		lineOrder += 1
		local lbl = Instance.new("TextLabel")
		lbl.LayoutOrder = lineOrder; lbl.Size = UDim2.new(1, -10, 0, 0); lbl.AutomaticSize = Enum.AutomaticSize.Y; lbl.ZIndex = 9
		lbl.BackgroundTransparency = 1; lbl.Text = "> " .. tostring(text)
		lbl.Font = Enum.Font.Code; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextWrapped = true; lbl.Parent = OutputScroll

		local colorKey = type(colorKeyOrColor) == "string" and colorKeyOrColor or "TextMain"
		local fallbackColor = type(colorKeyOrColor) == "Color3" and colorKeyOrColor or (Colors[colorKey] or Colors.TextMain)
		lbl.TextColor3 = Colors[colorKey] or fallbackColor
		table.insert(logBindings, { lbl = lbl, key = colorKey })
		queueScroll()
	end

	function api:LogRows(entries, optsOrDelay)
		if type(entries) ~= "table" or self.Unloaded or not OutputScroll.Parent then return end
		local batchSize = 16
		local stepDelay = 0
		if type(optsOrDelay) == "table" then
			batchSize = math.max(1, tonumber(optsOrDelay.batchSize) or 16)
			stepDelay = math.max(0, tonumber(optsOrDelay.delay) or 0)
		elseif type(optsOrDelay) == "number" then
			stepDelay = math.max(0, optsOrDelay)
		end

		local th = task.spawn(function()
			for i, entry in ipairs(entries) do
				if self.Unloaded or not OutputScroll.Parent then return end
				addRow(entry[1], entry[2], entry[3])
				if i % batchSize == 0 then
					if stepDelay > 0 then
						task.wait(stepDelay)
					else
						RunService.Heartbeat:Wait()
					end
				end
			end
			queueScroll()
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
			if rb.left and rb.left.Parent then rb.left.TextColor3 = Colors[rb.colorKey] or Colors.TextMain end
			if rb.right and rb.right.Parent then rb.right.TextColor3 = Colors.TextMain end
		end
		for _, lb in ipairs(logBindings) do
			if lb.lbl and lb.lbl.Parent and lb.key then
				lb.lbl.TextColor3 = Colors[lb.key] or Colors.TextMain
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

	local function setDockOpen(open)
		if api.Unloaded then return end
		TopDock.Visible = not not open
		ConsolePill.Text = TopDock.Visible and "Close" or "Console"
	end

	ConsolePill.MouseButton1Click:Connect(function() setDockOpen(not TopDock.Visible) end)
	ConsoleDockBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible; setDockOpen(false); task.defer(syncScrollbar) end)
	SettingsDockBtn.MouseButton1Click:Connect(function()
		MainFrame.Visible = true
		setDockOpen(false)
		if type(api._onSettingsDock) == "function" then
			api._onSettingsDock(api)
		elseif api.Commands.settings then
			api.Commands.settings({ "settings" }, api, "settings")
		end
	end)
	UnloadDockBtn.MouseButton1Click:Connect(function() setDockOpen(false); api:UnloadAll() end)

	local minimized, expanded = false, false
	local normalSize = UDim2.fromOffset(540, 295)
	local expandedSize = UDim2.fromOffset(680, 405)
	local miniSize = UDim2.fromOffset(540, 28)

	local function applyWindowState()
		local targetSize = minimized and miniSize or (expanded and expandedSize or normalSize)
		ContentClip.Visible = not minimized
		InputFrame.Visible = not minimized
		MainFrame.ClipsDescendants = true
		local tw = TweenService:Create(MainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Size = targetSize })
		tw.Completed:Connect(syncScrollbar)
		tw:Play()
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
			if TopDock.Visible then setDockOpen(false) else MainFrame.Visible = not MainFrame.Visible; task.defer(syncScrollbar) end
		end
	end))

	CommandBox.FocusLost:Connect(function(enter)
		shiftForKeyboard(false)
		if not enter then return end
		local raw = CommandBox.Text; CommandBox.Text = ""
		if raw == "" then return end
		local trimmed = raw:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^>", "")
		local lower = string.lower(trimmed)
		local parts = lower:split(" ")
		local cmd = parts[1]

		api:Log(raw, "Accent")

		if api.Commands[lower] then
			api.Commands[lower](parts, api, trimmed)
		elseif api.Commands[cmd] then
			api.Commands[cmd](parts, api, trimmed)
		else
			api:Log("Unknown command: " .. raw, "Accent")
		end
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
			TweenService:Create(ConsolePill, ti, { Position = UDim2.new(0.5, 0, 0, 6), BackgroundTransparency = 0.08, TextTransparency = 0 }):Play()
			TweenService:Create(PillStroke, ti, { Transparency = 0 }):Play()
		end)
	end

	local loaderThread = task.spawn(function()
		local steps = {
			{ "Building Explorer", 0.35, 0.40 },
			{ "Loading saved theme: " .. themeName, 0.72, 0.40 },
			{ "Initializing console...", 1.00, 0.30 },
		}
		for _, s in ipairs(steps) do
			if api.Unloaded or not LoaderFrame.Parent then return end
			StatusLabel.Text = s[1]
			TweenService:Create(BarFill, TweenInfo.new(s[3], Enum.EasingStyle.Quad), { Size = UDim2.new(s[2], 0, 1, 0) }):Play()
			task.wait(s[3] + 0.06)
		end
		finishLoader()
	end)
	api:RegisterThread(loaderThread)

	task.delay(2.5, finishLoader)

	return api
end

return lockinsense
