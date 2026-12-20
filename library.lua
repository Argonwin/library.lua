local Players = game:GetService('Players')
local HttpService = game:GetService('HttpService')
local TweenService = game:GetService('TweenService')
local UserInputService = game:GetService('UserInputService')
local CoreGui = game:GetService('CoreGui')

local LocalPlayer = Players.LocalPlayer
local DefaultUser = LocalPlayer and LocalPlayer.Name or 'worldwarrior10'

local function getParentGui()
	local ok, g = pcall(function() return (gethui and gethui()) or CoreGui end)
	if ok and g then return g end
	return LocalPlayer:WaitForChild('PlayerGui')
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
	crimson  = { FontColor = 'e8e4e4', MainColor = '140c0c', AccentColor = 'b93737', BackgroundColor = '100a0a', OutlineColor = '3a2222' },
	cobalt   = { FontColor = 'e6e6ea', MainColor = '141418', AccentColor = '788ee1', BackgroundColor = '101013', OutlineColor = '303038' },
	pine     = { FontColor = 'e2eae6', MainColor = '0f1512', AccentColor = '3ab678', BackgroundColor = '0c110f', OutlineColor = '263a30' },
	violet   = { FontColor = 'e8e2ee', MainColor = '14101a', AccentColor = '9e68e2', BackgroundColor = '100d15', OutlineColor = '362a44' },
	graphite = { FontColor = 'eaeaea', MainColor = '141414', AccentColor = 'cdcdcd', BackgroundColor = '101010', OutlineColor = '363636' },
}

local function resolveTheme(name)
	local key = string.lower(tostring(name or 'crimson')):gsub('^%s+', ''):gsub('%s+$', '')
	return Themes[key] and key or nil, Themes[key]
end

local LockinSense = {
	Version = 'v11-console',
}

function LockinSense:Init(opts)
	opts = opts or {}
	local folder = opts.Folder or 'LockinSenseSettings'
	local username = opts.Username or DefaultUser
	local parent = getParentGui()
	local guiName = opts.Name or 'LockinSenseUI'
	if parent:FindFirstChild(guiName) then parent[guiName]:Destroy() end

	local function ensureFolders()
		if not makefolder or not isfolder then return end
		for _, p in ipairs({ folder, folder .. '/configs', folder .. '/themes' }) do
			if not isfolder(p) then pcall(makefolder, p) end
		end
	end
	ensureFolders()

	local Colors = {
		BgDark    = Color3.fromRGB(16, 10, 10),
		Header    = Color3.fromRGB(20, 12, 12),
		Border    = Color3.fromRGB(58, 34, 34),
		Accent    = Color3.fromRGB(185, 55, 55),
		TextMain  = Color3.fromRGB(232, 228, 228),
		TextDim   = Color3.fromRGB(145, 132, 132),
		TextMuted = Color3.fromRGB(105, 95, 95),
	}

	local ScreenGui = Instance.new('ScreenGui')
	ScreenGui.Name = guiName
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = parent

	local UIScale = Instance.new('UIScale')
	UIScale.Name = 'LockinSense_Scale'
	UIScale.Parent = ScreenGui
	local function updateScale()
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local minDim = math.min(vp.X, vp.Y)
		UIScale.Scale = (vp.X < 650 or minDim < 460) and math.clamp(math.min(vp.X / 580, vp.Y / 430), 0.62, 1) or 1
	end
	updateScale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(updateScale)
	end

	-- Top Pill
	local Pill = Instance.new('TextButton')
	Pill.Name = 'ConsolePill'
	Pill.Size = UDim2.fromOffset(82, 18)
	Pill.Position = UDim2.new(0.5, 0, 0, -24)
	Pill.AnchorPoint = Vector2.new(0.5, 0)
	Pill.BackgroundColor3 = Colors.BgDark
	Pill.BackgroundTransparency = 1
	Pill.TextTransparency = 1
	Pill.BorderSizePixel = 0
	Pill.Text = 'Console'
	Pill.TextColor3 = Colors.TextMain
	Pill.Font = Enum.Font.Gotham
	Pill.TextSize = 10
	Pill.Visible = false
	Pill.ZIndex = 30
	Pill.Parent = ScreenGui
	local PillStroke = Instance.new('UIStroke', Pill)
	PillStroke.Color = Colors.Border; PillStroke.Thickness = 1; PillStroke.Transparency = 1
	Instance.new('UICorner', Pill).CornerRadius = UDim.new(0, 3)

	-- Dropdown Dock directly under the Pill
	local DockFrame = Instance.new('Frame')
	DockFrame.Name = 'ConsoleDock'
	DockFrame.Size = UDim2.fromOffset(204, 48)
	DockFrame.Position = UDim2.new(0.5, 0, 0, 28)
	DockFrame.AnchorPoint = Vector2.new(0.5, 0)
	DockFrame.BackgroundColor3 = Colors.BgDark
	DockFrame.BackgroundTransparency = 0.08
	DockFrame.BorderSizePixel = 0
	DockFrame.Visible = false
	DockFrame.ZIndex = 25
	DockFrame.Parent = ScreenGui
	local DockStroke = Instance.new('UIStroke', DockFrame)
	DockStroke.Color = Colors.Border
	Instance.new('UICorner', DockFrame).CornerRadius = UDim.new(0, 4)

	local dockButtons = {}
	local function makeDockBtn(text, x, color)
		local b = Instance.new('TextButton')
		b.Size = UDim2.fromOffset(60, 36)
		b.Position = UDim2.fromOffset(x, 6)
		b.BackgroundColor3 = Colors.Header
		b.BorderSizePixel = 0
		b.Text = text
		b.TextColor3 = color or Colors.TextMain
		b.Font = Enum.Font.Code
		b.TextSize = 10
		b.ZIndex = 26
		b.Parent = DockFrame
		local st = Instance.new('UIStroke', b)
		st.Color = Colors.Border
		Instance.new('UICorner', b).CornerRadius = UDim.new(0, 3)
		table.insert(dockButtons, { btn = b, stroke = st, isAccent = color ~= nil })
		return b
	end

	local DockConsoleBtn  = makeDockBtn('console',  6)
	local DockSettingsBtn = makeDockBtn('settings', 72)
	local DockUnloadBtn   = makeDockBtn('unload',   138, Colors.Accent)

	-- Splash (Console +++)
	local LoaderFrame = Instance.new('Frame')
	LoaderFrame.Size = UDim2.fromOffset(310, 175)
	LoaderFrame.Position = UDim2.fromScale(0.5, 0.5)
	LoaderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	LoaderFrame.BackgroundColor3 = Colors.BgDark
	LoaderFrame.BorderSizePixel = 0
	LoaderFrame.Parent = ScreenGui
	local LoaderStroke = Instance.new('UIStroke', LoaderFrame); LoaderStroke.Color = Colors.Border
	local LoaderGrad = Instance.new('UIGradient', LoaderFrame)
	LoaderGrad.Rotation = 35
	LoaderGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 10, 10)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 16, 16)),
	})

	local function lLbl(txt, y, sz, bold, col)
		local l = Instance.new('TextLabel')
		l.Size = UDim2.new(1, -36, 0, sz + 8); l.Position = UDim2.fromOffset(22, y)
		l.BackgroundTransparency = 1; l.Text = txt; l.TextColor3 = col
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham; l.TextSize = sz
		l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = LoaderFrame
		return l
	end
	lLbl('Console +++', 26, 18, true, Colors.TextMain)
	lLbl(opts.Subtitle or 'LockinSense console', 52, 10, false, Colors.TextDim)
	local StatusLabel = lLbl('Building Explorer', 108, 10, false, Colors.TextDim)
	local BarBg = Instance.new('Frame'); BarBg.Size = UDim2.new(1, -44, 0, 3); BarBg.Position = UDim2.fromOffset(22, 128); BarBg.BackgroundColor3 = Color3.fromRGB(45, 28, 28); BarBg.BorderSizePixel = 0; BarBg.Parent = LoaderFrame
	local BarFill = Instance.new('Frame'); BarFill.Size = UDim2.new(0, 0, 1, 0); BarFill.BackgroundColor3 = Colors.Accent; BarFill.BorderSizePixel = 0; BarFill.Parent = BarBg

	-- Console Window
	local MainFrame = Instance.new('Frame')
	MainFrame.Size = UDim2.fromOffset(510, 310)
	MainFrame.Position = UDim2.fromScale(0.5, 0.5)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BackgroundColor3 = Colors.BgDark
	MainFrame.BorderSizePixel = 0
	MainFrame.Visible = false
	MainFrame.ClipsDescendants = true
	MainFrame.Parent = ScreenGui
	local MainStroke = Instance.new('UIStroke', MainFrame); MainStroke.Color = Colors.Border

	local Header = Instance.new('Frame'); Header.Size = UDim2.new(1, 0, 0, 34); Header.BackgroundColor3 = Colors.Header; Header.BorderSizePixel = 0; Header.Parent = MainFrame
	makeDraggable(MainFrame, Header)

	local TitleLabel = Instance.new('TextLabel')
	TitleLabel.Size = UDim2.new(1, -104, 1, 0); TitleLabel.Position = UDim2.fromOffset(12, 0)
	TitleLabel.BackgroundTransparency = 1; TitleLabel.RichText = true
	TitleLabel.Text = string.format('<b>%s</b> <font color="#9a8b8b">: %s</font>', opts.Title or 'LockinSense', username)
	TitleLabel.TextColor3 = Colors.TextMain; TitleLabel.Font = Enum.Font.Gotham; TitleLabel.TextSize = 12
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left; TitleLabel.Parent = Header

	local SettingsBtn = Instance.new('TextButton')
	SettingsBtn.Size = UDim2.fromOffset(70, 22); SettingsBtn.Position = UDim2.new(1, -80, 0.5, 0); SettingsBtn.AnchorPoint = Vector2.new(0, 0.5)
	SettingsBtn.BackgroundColor3 = Colors.BgDark; SettingsBtn.Text = 'Settings'; SettingsBtn.TextColor3 = Colors.TextMain
	SettingsBtn.Font = Enum.Font.Code; SettingsBtn.TextSize = 10; SettingsBtn.BorderSizePixel = 0; SettingsBtn.Parent = Header
	local SettingsStroke = Instance.new('UIStroke', SettingsBtn); SettingsStroke.Color = Colors.Border
	Instance.new('UICorner', SettingsBtn).CornerRadius = UDim.new(0, 3)

	local OutputScroll = Instance.new('ScrollingFrame')
	OutputScroll.Size = UDim2.new(1, -16, 1, -76); OutputScroll.Position = UDim2.fromOffset(8, 40)
	OutputScroll.BackgroundTransparency = 1; OutputScroll.BorderSizePixel = 0; OutputScroll.ScrollBarThickness = 5
	OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; OutputScroll.CanvasSize = UDim2.new(0, 0, 0, 0); OutputScroll.Parent = MainFrame
	local outLayout = Instance.new('UIListLayout', OutputScroll); outLayout.Padding = UDim.new(0, 4)

	local InputFrame = Instance.new('Frame'); InputFrame.Size = UDim2.new(1, 0, 0, 30); InputFrame.Position = UDim2.new(0, 0, 1, -30); InputFrame.BackgroundColor3 = Colors.Header; InputFrame.BorderSizePixel = 0; InputFrame.Parent = MainFrame
	local CommandBox = Instance.new('TextBox')
	CommandBox.Size = UDim2.new(1, -24, 1, 0); CommandBox.Position = UDim2.fromOffset(12, 0); CommandBox.BackgroundTransparency = 1
	CommandBox.PlaceholderText = 'type a command... (>help)'
	CommandBox.PlaceholderColor3 = Colors.TextMuted; CommandBox.Text = ''; CommandBox.TextColor3 = Colors.TextMain
	CommandBox.Font = Enum.Font.Code; CommandBox.TextSize = 11; CommandBox.TextXAlignment = Enum.TextXAlignment.Left
	CommandBox.ClearTextOnFocus = false; CommandBox.Parent = InputFrame

	-- Settings Drawer (Config + Theme + Credits)
	local Panel = Instance.new('ScrollingFrame')
	Panel.Size = UDim2.new(0, 185, 1, -72); Panel.Position = UDim2.new(1, -191, 0, 38)
	Panel.BackgroundColor3 = Colors.Header; Panel.BorderSizePixel = 0; Panel.ScrollBarThickness = 3
	Panel.AutomaticCanvasSize = Enum.AutomaticSize.Y; Panel.CanvasSize = UDim2.new(0, 0, 0, 0)
	Panel.Visible = false; Panel.ZIndex = 10; Panel.Parent = MainFrame
	local PanelStroke = Instance.new('UIStroke', Panel); PanelStroke.Color = Colors.Border
	Instance.new('UICorner', Panel).CornerRadius = UDim.new(0, 4)
	local pLayout = Instance.new('UIListLayout', Panel); pLayout.Padding = UDim.new(0, 5)
	local pPad = Instance.new('UIPadding', Panel)
	pPad.PaddingTop = UDim.new(0, 8); pPad.PaddingLeft = UDim.new(0, 8); pPad.PaddingRight = UDim.new(0, 8); pPad.PaddingBottom = UDim.new(0, 8)

	local api = {
		ScreenGui = ScreenGui,
		Commands = {},
		Cleanups = {},
		Connections = {},
		Threads = {},
		Credits = opts.Credits or { 'LockinSense', 'by ' .. username },
		CurrentTheme = 'crimson',
		Unloaded = false,
	}

	local pOrder = 0
	local panelLabels, panelButtons = {}, {}
	local function addLabel(text)
		pOrder += 1
		local l = Instance.new('TextLabel'); l.LayoutOrder = pOrder; l.Size = UDim2.new(1, 0, 0, 14); l.BackgroundTransparency = 1
		l.Text = text; l.TextColor3 = Colors.Accent; l.Font = Enum.Font.Code; l.TextSize = 10; l.TextXAlignment = Enum.TextXAlignment.Left; l.ZIndex = 11; l.Parent = Panel
		table.insert(panelLabels, l)
		return l
	end
	local function addBtn(text, fn)
		pOrder += 1
		local b = Instance.new('TextButton'); b.LayoutOrder = pOrder; b.Size = UDim2.new(1, 0, 0, 22); b.BackgroundColor3 = Colors.BgDark
		b.Text = text; b.TextColor3 = Colors.TextMain; b.Font = Enum.Font.Code; b.TextSize = 10; b.BorderSizePixel = 0; b.ZIndex = 11; b.Parent = Panel
		local st = Instance.new('UIStroke', b); st.Color = Colors.Border; Instance.new('UICorner', b).CornerRadius = UDim.new(0, 3)
		b.MouseButton1Click:Connect(fn)
		table.insert(panelButtons, { btn = b, stroke = st })
		return b
	end

	addLabel('CONFIG')
	pOrder += 1
	local CfgBox = Instance.new('TextBox'); CfgBox.LayoutOrder = pOrder; CfgBox.Size = UDim2.new(1, 0, 0, 22); CfgBox.BackgroundColor3 = Colors.BgDark
	CfgBox.PlaceholderText = 'config name...'; CfgBox.Text = 'default'; CfgBox.TextColor3 = Colors.TextMain; CfgBox.Font = Enum.Font.Code; CfgBox.TextSize = 10; CfgBox.ClearTextOnFocus = false; CfgBox.ZIndex = 11; CfgBox.Parent = Panel
	local CfgStroke = Instance.new('UIStroke', CfgBox); CfgStroke.Color = Colors.Border; Instance.new('UICorner', CfgBox).CornerRadius = UDim.new(0, 3)

	local order = 0
	function api:Log(text, color)
		order += 1
		local lbl = Instance.new('TextLabel'); lbl.LayoutOrder = order; lbl.Size = UDim2.new(1, -8, 0, 0); lbl.AutomaticSize = Enum.AutomaticSize.Y
		lbl.BackgroundTransparency = 1; lbl.Text = '> ' .. tostring(text); lbl.TextColor3 = color or Colors.TextDim
		lbl.Font = Enum.Font.Code; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextWrapped = true; lbl.Parent = OutputScroll
		task.defer(function() if OutputScroll.Parent then OutputScroll.CanvasPosition = Vector2.new(0, OutputScroll.AbsoluteCanvasSize.Y) end end)
	end

	function api:LogLines(lines, color, delaySec)
		if type(lines) ~= 'table' then return end
		local step = delaySec or 0.025
		task.spawn(function()
			for _, line in ipairs(lines) do
				if self.Unloaded or not OutputScroll.Parent then return end
				self:Log(line, color)
				if step > 0 then task.wait(step) end
			end
		end)
	end

	function api:SetTheme(name, saveDefault)
		local key, scheme = resolveTheme(name)
		if not scheme then return false end
		Colors.BgDark = Color3.fromHex(scheme.BackgroundColor); Colors.Header = Color3.fromHex(scheme.MainColor)
		Colors.Border = Color3.fromHex(scheme.OutlineColor); Colors.Accent = Color3.fromHex(scheme.AccentColor); Colors.TextMain = Color3.fromHex(scheme.FontColor)
		Pill.BackgroundColor3 = Colors.BgDark; Pill.TextColor3 = Colors.TextMain; PillStroke.Color = Colors.Border
		DockFrame.BackgroundColor3 = Colors.BgDark; DockStroke.Color = Colors.Border
		for _, item in ipairs(dockButtons) do
			item.btn.BackgroundColor3 = Colors.Header
			item.btn.TextColor3 = item.isAccent and Colors.Accent or Colors.TextMain
			item.stroke.Color = Colors.Border
		end
		LoaderFrame.BackgroundColor3 = Colors.BgDark; LoaderStroke.Color = Colors.Border; BarFill.BackgroundColor3 = Colors.Accent
		MainFrame.BackgroundColor3 = Colors.BgDark; MainStroke.Color = Colors.Border; Header.BackgroundColor3 = Colors.Header; InputFrame.BackgroundColor3 = Colors.Header
		CommandBox.TextColor3 = Colors.TextMain; SettingsBtn.BackgroundColor3 = Colors.BgDark; SettingsBtn.TextColor3 = Colors.TextMain; SettingsStroke.Color = Colors.Border
		Panel.BackgroundColor3 = Colors.Header; PanelStroke.Color = Colors.Border; CfgBox.BackgroundColor3 = Colors.BgDark; CfgBox.TextColor3 = Colors.TextMain; CfgStroke.Color = Colors.Border
		for _, item in ipairs(panelButtons) do
			item.btn.BackgroundColor3 = Colors.BgDark; item.btn.TextColor3 = Colors.TextMain; item.stroke.Color = Colors.Border
		end
		for _, lbl in ipairs(panelLabels) do lbl.TextColor3 = Colors.Accent end
		self.CurrentTheme = key
		if saveDefault and writefile then ensureFolders(); pcall(writefile, folder .. '/themes/default.txt', key) end
		return true
	end

	function api:SaveConfig(name)
		name = tostring(name or ''):gsub('^%s+', ''):gsub('%s+$', '')
		if name == '' or not writefile then return false, 'invalid/missing writefile' end
		ensureFolders()
		local ok, enc = pcall(HttpService.JSONEncode, HttpService, { theme = self.CurrentTheme })
		if not ok then return false, 'encode error' end
		writefile(folder .. '/configs/' .. name .. '.json', enc)
		return true
	end

	function api:LoadConfig(name)
		name = tostring(name or ''):gsub('^%s+', ''):gsub('%s+$', '')
		if name == '' or not isfile or not readfile then return false, 'invalid/missing file API' end
		local path = folder .. '/configs/' .. name .. '.json'
		if not isfile(path) then return false, 'not found' end
		local ok, dec = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
		if ok and type(dec) == 'table' and dec.theme then self:SetTheme(dec.theme, false) end
		return ok
	end

	function api:DeleteConfig(name)
		name = tostring(name or ''):gsub('^%s+', ''):gsub('%s+$', '')
		if name == '' or not isfile or not delfile then return false, 'invalid/missing delfile' end
		local path = folder .. '/configs/' .. name .. '.json'
		if not isfile(path) then return false, 'not found' end
		return pcall(delfile, path)
	end

	function api:ListConfigs()
		local out = {}
		if isfolder and listfiles then
			local ok, files = pcall(listfiles, folder .. '/configs')
			if ok and type(files) == 'table' then
				for _, f in ipairs(files) do local n = f:match('([^/\\]+)%.json$'); if n then table.insert(out, n) end end
			end
		end
		table.sort(out)
		return out
	end

	addBtn('Save Config', function() local ok, e = api:SaveConfig(CfgBox.Text); api:Log(ok and ('Saved cfg: ' .. CfgBox.Text) or tostring(e), ok and Colors.TextMain or Colors.Accent) end)
	addBtn('Load Config', function() local ok, e = api:LoadConfig(CfgBox.Text); api:Log(ok and ('Loaded cfg: ' .. CfgBox.Text) or tostring(e), ok and Colors.TextMain or Colors.Accent) end)
	addBtn('Delete Config', function() local ok, e = api:DeleteConfig(CfgBox.Text); api:Log(ok and ('Deleted cfg: ' .. CfgBox.Text) or tostring(e), ok and Colors.TextMain or Colors.Accent) end)
	addLabel('THEME')
	for _, tName in ipairs({ 'crimson', 'cobalt', 'pine', 'violet', 'graphite' }) do
		addBtn(tName, function() api:SetTheme(tName, false); api:Log('Theme -> ' .. tName, Colors.Accent) end)
	end
	addBtn('Save Default Theme', function() api:SetTheme(api.CurrentTheme, true); api:Log('Saved default theme: ' .. api.CurrentTheme, Colors.Accent) end)
	addLabel('CREDITS')
	pOrder += 1
	local CreditsLbl = Instance.new('TextLabel'); CreditsLbl.LayoutOrder = pOrder; CreditsLbl.Size = UDim2.new(1, 0, 0, 0); CreditsLbl.AutomaticSize = Enum.AutomaticSize.Y
	CreditsLbl.BackgroundTransparency = 1; CreditsLbl.Text = table.concat(api.Credits, '\n'); CreditsLbl.TextColor3 = Colors.TextDim; CreditsLbl.Font = Enum.Font.Code; CreditsLbl.TextSize = 10; CreditsLbl.TextXAlignment = Enum.TextXAlignment.Left; CreditsLbl.TextWrapped = true; CreditsLbl.ZIndex = 11; CreditsLbl.Parent = Panel

	function api:RegisterCleanup(fn) if type(fn) == 'function' then table.insert(self.Cleanups, fn) end end
	function api:RegisterConnection(c) if c and typeof(c) == 'RBXScriptConnection' then table.insert(self.Connections, c) end end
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

	local dockOpen = false
	local function setDockOpen(open)
		dockOpen = not not open
		DockFrame.Visible = dockOpen
		Pill.Text = dockOpen and 'Close' or 'Console'
	end

	local function setPanelOpen(open)
		Panel.Visible = not not open
		OutputScroll.Size = Panel.Visible and UDim2.new(1, -212, 1, -76) or UDim2.new(1, -16, 1, -76)
		SettingsBtn.Text = Panel.Visible and 'Close' or 'Settings'
	end

	local function setConsoleVisible(visible)
		if api.Unloaded then return end
		MainFrame.Visible = not not visible
		if not MainFrame.Visible then
			setPanelOpen(false)
			setDockOpen(false)
		end
	end

	Pill.MouseButton1Click:Connect(function()
		setDockOpen(not dockOpen)
	end)

	DockConsoleBtn.MouseButton1Click:Connect(function()
		setConsoleVisible(not MainFrame.Visible)
		setDockOpen(false)
	end)

	DockSettingsBtn.MouseButton1Click:Connect(function()
		setConsoleVisible(true)
		setPanelOpen(not Panel.Visible)
		setDockOpen(false)
	end)

	DockUnloadBtn.MouseButton1Click:Connect(function()
		setDockOpen(false)
		api:Log('Unloading LockinSense...', Colors.Accent)
		api:UnloadAll()
	end)

	SettingsBtn.MouseButton1Click:Connect(function()
		setPanelOpen(not Panel.Visible)
	end)

	local keybind = opts.Keybind or Enum.KeyCode.RightControl
	local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if api.Unloaded or gameProcessed then return end
		if input.KeyCode == keybind then
			setConsoleVisible(not MainFrame.Visible)
		end
	end)
	api:RegisterConnection(keyConn)

	function api:SetKeybind(newKey)
		if typeof(newKey) == 'EnumItem' and newKey.EnumType == Enum.KeyCode then
			keybind = newKey
			return true
		elseif type(newKey) == 'string' and Enum.KeyCode[newKey] then
			keybind = Enum.KeyCode[newKey]
			return true
		end
		return false
	end

	CommandBox.FocusLost:Connect(function(enter)
		if not enter then return end
		local raw = CommandBox.Text; CommandBox.Text = ''
		if raw == '' then return end
		local trimmed = raw:gsub('^%s+', ''):gsub('%s+$', ''):gsub('^>', '')
		local lower = string.lower(trimmed)
		api:Log('cmd: ' .. raw, Colors.TextDim)

		if lower == 'help' then
			api:LogLines({ 'Commands:', '  >help', '  >clear', '  >credits', '  >themes', '  >theme <name>', '  >savetheme <name>', '  >list cfg', '  >save cfg <name>', '  >load cfg <name>', '  >delete cfg <name>', '  >unload' }, Colors.TextMain)
		elseif lower == 'clear' or lower == 'clear log' then
			for _, c in ipairs(OutputScroll:GetChildren()) do if c:IsA('TextLabel') then c:Destroy() end end; order = 0
		elseif lower == 'credits' then
			api:LogLines(api.Credits, Colors.TextMain)
		elseif lower == 'themes' then
			api:Log('Themes: crimson, cobalt, pine, violet, graphite', Colors.TextMain)
		elseif lower:match('^savetheme%s+') then
			local t = trimmed:match('^[Ss][Aa][Vv][Ee][Tt][Hh][Ee][Mm][Ee]%s+(.+)$')
			api:Log(api:SetTheme(t, true) and ('Saved default theme: ' .. api.CurrentTheme) or ('Unknown theme: ' .. tostring(t)), Colors.Accent)
		elseif lower:match('^theme%s+') then
			local t = trimmed:match('^[Tt][Hh][Ee][Mm][Ee]%s+(.+)$')
			api:Log(api:SetTheme(t, false) and ('Theme -> ' .. api.CurrentTheme) or ('Unknown theme: ' .. tostring(t)), Colors.Accent)
		elseif lower == 'list cfg' then
			local list = api:ListConfigs()
			api:Log(#list > 0 and ('Configs: ' .. table.concat(list, ', ')) or 'Configs: (none)', Colors.TextMain)
		elseif lower:match('^save%s+cfg%s+') then
			local cfg = trimmed:match('^[Ss][Aa][Vv][Ee]%s+[Cc][Ff][Gg]%s+(.+)$')
			local ok, err = api:SaveConfig(cfg)
			api:Log(ok and ('Saved cfg: ' .. cfg) or ('Save cfg failed: ' .. tostring(err)), ok and Colors.TextMain or Colors.Accent)
		elseif lower:match('^load%s+cfg%s+') then
			local cfg = trimmed:match('^[Ll][Oo][Aa][Dd]%s+[Cc][Ff][Gg]%s+(.+)$')
			local ok, err = api:LoadConfig(cfg)
			api:Log(ok and ('Loaded cfg: ' .. cfg) or ('Load cfg failed: ' .. tostring(err)), ok and Colors.TextMain or Colors.Accent)
		elseif lower:match('^delete%s+cfg%s+') then
			local cfg = trimmed:match('^[Dd][Ee][Ll][Ee][Tt][Ee]%s+[Cc][Ff][Gg]%s+(.+)$')
			local ok, err = api:DeleteConfig(cfg)
			api:Log(ok and ('Deleted cfg: ' .. cfg) or ('Delete cfg failed: ' .. tostring(err)), ok and Colors.TextMain or Colors.Accent)
		elseif lower == 'unload' then
			api:Log('Unloading LockinSense...', Colors.Accent); api:UnloadAll()
		else
			local args = lower:split(' ')
			if api.Commands[args[1]] then api.Commands[args[1]](args, api) else api:Log('Unknown command: ' .. raw, Colors.Accent) end
		end
	end)

	task.spawn(function()
		local initialTheme = tostring(opts.Theme or 'crimson')
		if isfile and readfile then
			local ok, saved = pcall(readfile, folder .. '/themes/default.txt')
			if ok and saved and resolveTheme(saved) then initialTheme = saved end
		end
		local steps = {
			{ 'Building Explorer', 0.35, 0.12 },
			{ 'Loading saved theme: ' .. initialTheme, 0.72, 0.12 },
			{ 'Initializing console...', 1.00, 0.10 },
		}
		for _, s in ipairs(steps) do
			if not LoaderFrame.Parent then return end
			StatusLabel.Text = s[1]
			TweenService:Create(BarFill, TweenInfo.new(s[3], Enum.EasingStyle.Quad), { Size = UDim2.new(s[2], 0, 1, 0) }):Play()
			task.wait(s[3] + 0.06)
		end
		LoaderFrame.Visible = false
		api:SetTheme(initialTheme, false)
		Pill.Visible = true
		local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(Pill, ti, { Position = UDim2.new(0.5, 0, 0, 6), BackgroundTransparency = 0.08, TextTransparency = 0 }):Play()
		TweenService:Create(PillStroke, ti, { Transparency = 0 }):Play()
		DockFrame.Visible = false
		setPanelOpen(false)
		MainFrame.Visible = false
		api:Log('Ready. Click Console pill at top.', Colors.TextMain)
	end)

	return api
end

return LockinSense
