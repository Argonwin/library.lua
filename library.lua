local Players = game:GetService('Players')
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
			dragging = true; dragStart = input.Position; startPos = frame.Position
			input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local d = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local function safeFetch(url)
	local ok, src = pcall(function() return game:HttpGet(url) end)
	if not ok or type(src) ~= 'string' or #src == 0 then return nil, tostring(src) end
	local fn, loadErr = loadstring(src)
	if not fn then return nil, tostring(loadErr) end
	local ran, mod = pcall(fn)
	if not ran then return nil, tostring(mod) end
	return mod, nil
end

local LockinSense = {
	Version = '3.0',
	Repo = 'https://raw.githubusercontent.com/Argonwin/library.lua/main/',
}

function LockinSense:Init(opts)
	opts = opts or {}
	local repo = opts.Repo or self.Repo
	local Username = opts.Username or DefaultUser
	local parent = getParentGui()
	local guiName = opts.Name or 'LockinSenseUI'
	if parent:FindFirstChild(guiName) then parent[guiName]:Destroy() end

	local ScreenGui = Instance.new('ScreenGui')
	ScreenGui.Name = guiName
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = parent

	-- Load Linoria, ThemeManager, SaveManager safely (with local fallback if offline)
	local Linoria = opts.Linoria or select(1, safeFetch(repo .. 'Linoria.lua'))
	local ThemeManager = opts.ThemeManager or select(1, safeFetch(repo .. 'ThemeManager.lua'))
	local SaveManager = opts.SaveManager or select(1, safeFetch(repo .. 'SaveManager.lua'))

	assert(Linoria, 'LockinSense: failed to load Linoria.lua')
	assert(ThemeManager, 'LockinSense: failed to load ThemeManager.lua')
	assert(SaveManager, 'LockinSense: failed to load SaveManager.lua')

	local Colors = {
		BgDark    = Color3.fromRGB(16, 10, 10),
		Header    = Color3.fromRGB(20, 12, 12),
		Border    = Color3.fromRGB(58, 34, 34),
		Accent    = Color3.fromRGB(185, 55, 55),
		TextMain  = Color3.fromRGB(232, 228, 228),
		TextDim   = Color3.fromRGB(145, 132, 132),
		TextMuted = Color3.fromRGB(105, 95, 95),
	}

	-- Top Pill (starts "Console", toggles to "Close" + TopDock below it)
	local Pill = Instance.new('TextButton')
	Pill.Name = 'ConsolePill'
	Pill.Size = UDim2.fromOffset(74, 18)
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

	-- Splash ("Console +++")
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
	LoaderGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 10, 10)), ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 16, 16)) })

	local function lLbl(txt, y, sz, bold, col)
		local l = Instance.new('TextLabel')
		l.Size = UDim2.new(1, -36, 0, sz + 8); l.Position = UDim2.fromOffset(22, y)
		l.BackgroundTransparency = 1; l.Text = txt; l.TextColor3 = col
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham; l.TextSize = sz
		l.TextXAlignment = Enum.TextXAlignment.Left; l.Parent = LoaderFrame
		return l
	end
	lLbl('Console +++', 26, 18, true, Colors.TextMain)
	lLbl(opts.Subtitle or 'Winhvh universal console', 52, 10, false, Colors.TextDim)
	local StatusLabel = lLbl('Building Explorer', 108, 10, false, Colors.TextDim)
	local BarBg = Instance.new('Frame'); BarBg.Size = UDim2.new(1, -44, 0, 3); BarBg.Position = UDim2.fromOffset(22, 128); BarBg.BackgroundColor3 = Color3.fromRGB(45, 28, 28); BarBg.BorderSizePixel = 0; BarBg.Parent = LoaderFrame
	local BarFill = Instance.new('Frame'); BarFill.Size = UDim2.new(0, 0, 1, 0); BarFill.BackgroundColor3 = Colors.Accent; BarFill.BorderSizePixel = 0; BarFill.Parent = BarBg

	-- Auto-scale helper for mobile / narrow screens (Console + Linoria)
	local UIScale = Instance.new('UIScale')
	UIScale.Name = 'LockinSense_Scale'
	UIScale.Parent = ScreenGui

	local winScale = nil
	local function computeMobileScale(vp, minRefW, minRefH, floorScale)
		local isTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		local isNarrow = (vp.X < 860) or (vp.Y < 500) or isTouch
		if not isNarrow then return 1 end
		local ratioW = vp.X / minRefW
		local ratioH = vp.Y / minRefH
		local target = math.min(ratioW, ratioH)
		if isTouch then
			target = math.min(target, 0.72)
		end
		return math.clamp(target, floorScale, 1)
	end

	local function updateScale()
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		UIScale.Scale = computeMobileScale(vp, 760, 480, 0.45)
		if winScale then
			winScale.Scale = computeMobileScale(vp, 860, 660, 0.42)
		end
	end
	updateScale()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(updateScale)
	end

	-- Asset-backed vector/UI icons (no emojis; uses Roblox UI icon atlas assets)
	local Icons = {
		console = opts.Icons and opts.Icons.console or 'rbxassetid://3926305904',
		linoria = opts.Icons and opts.Icons.linoria or 'rbxassetid://3926307971',
		both    = opts.Icons and opts.Icons.both    or 'rbxassetid://3926305904',
		unload  = opts.Icons and opts.Icons.unload  or 'rbxassetid://3926305904',
	}
	local IconRects = {
		console = { Vector2.new(964, 324), Vector2.new(36, 36) },
		linoria = { Vector2.new(4, 844),   Vector2.new(36, 36) },
		both    = { Vector2.new(404, 204), Vector2.new(36, 36) },
		unload  = { Vector2.new(924, 724), Vector2.new(36, 36) },
	}

	-- TopDock (hidden until Pill is clicked)
	local TopDock = Instance.new('Frame')
	TopDock.Size = UDim2.fromOffset(292, 58); TopDock.Position = UDim2.new(0.5, 0, 0, 28); TopDock.AnchorPoint = Vector2.new(0.5, 0)
	TopDock.BackgroundColor3 = Colors.BgDark; TopDock.BackgroundTransparency = 0.08; TopDock.BorderSizePixel = 0; TopDock.Visible = false; TopDock.ZIndex = 25; TopDock.Parent = ScreenGui
	local DockStroke = Instance.new('UIStroke', TopDock); DockStroke.Color = Colors.Border

	local function dockBtn(key, label, x, col)
		local b = Instance.new('TextButton'); b.Size = UDim2.fromOffset(54, 46); b.Position = UDim2.fromOffset(x, 6); b.BackgroundTransparency = 1; b.Text = ''; b.Parent = TopDock
		local ic = Instance.new('ImageLabel')
		ic.Size = UDim2.fromOffset(20, 20); ic.Position = UDim2.new(0.5, 0, 0, 3); ic.AnchorPoint = Vector2.new(0.5, 0)
		ic.BackgroundTransparency = 1; ic.Image = Icons[key]
		local rect = IconRects[key]
		if rect then ic.ImageRectOffset = rect[1]; ic.ImageRectSize = rect[2] end
		ic.ImageColor3 = col or Colors.TextMain; ic.Parent = b
		local tx = Instance.new('TextLabel'); tx.Size = UDim2.new(1, 0, 0, 14); tx.Position = UDim2.fromOffset(0, 26); tx.BackgroundTransparency = 1; tx.Text = label; tx.TextColor3 = col or Colors.TextDim; tx.Font = Enum.Font.Gotham; tx.TextSize = 10; tx.Parent = b
		return b
	end
	local ConsoleDockBtn = dockBtn('console', 'console', 6)
	local LinoriaDockBtn = dockBtn('linoria', 'linoria', 62)
	local BothDockBtn    = dockBtn('both',    'both',    118)
	local HideDockBtn    = dockBtn('unload',  'hide',    174, Colors.TextMain)
	local UnloadDockBtn  = dockBtn('unload',  'unload',  230, Colors.Accent)

	-- Winhvh Console Window
	local MainFrame = Instance.new('Frame')
	MainFrame.Size = UDim2.fromOffset(510, 310); MainFrame.Position = UDim2.fromScale(0.5, 0.5); MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BackgroundColor3 = Colors.BgDark; MainFrame.BorderSizePixel = 0; MainFrame.Visible = false; MainFrame.ClipsDescendants = true; MainFrame.Parent = ScreenGui
	local MainStroke = Instance.new('UIStroke', MainFrame); MainStroke.Color = Colors.Border

	local Header = Instance.new('Frame'); Header.Size = UDim2.new(1, 0, 0, 34); Header.BackgroundColor3 = Colors.Header; Header.BorderSizePixel = 0; Header.Parent = MainFrame
	makeDraggable(MainFrame, Header)
	local TitleLabel = Instance.new('TextLabel'); TitleLabel.Size = UDim2.new(0.7, 0, 1, 0); TitleLabel.Position = UDim2.fromOffset(12, 0); TitleLabel.BackgroundTransparency = 1; TitleLabel.RichText = true
	TitleLabel.Text = string.format('<b>%s</b> <font color="#9a8b8b">: %s</font>', opts.Title or 'Winhvh', Username)
	TitleLabel.TextColor3 = Colors.TextMain; TitleLabel.Font = Enum.Font.Gotham; TitleLabel.TextSize = 12; TitleLabel.TextXAlignment = Enum.TextXAlignment.Left; TitleLabel.Parent = Header

	local OutputScroll = Instance.new('ScrollingFrame'); OutputScroll.Size = UDim2.new(1, -12, 1, -76); OutputScroll.Position = UDim2.fromOffset(8, 40)
	OutputScroll.BackgroundTransparency = 1; OutputScroll.BorderSizePixel = 0; OutputScroll.ScrollBarThickness = 5; OutputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; OutputScroll.CanvasSize = UDim2.new(0, 0, 0, 0); OutputScroll.Parent = MainFrame
	local outLayout = Instance.new('UIListLayout', OutputScroll); outLayout.Padding = UDim.new(0, 4)

	local InputFrame = Instance.new('Frame'); InputFrame.Size = UDim2.new(1, 0, 0, 30); InputFrame.Position = UDim2.new(0, 0, 1, -30); InputFrame.BackgroundColor3 = Colors.Header; InputFrame.BorderSizePixel = 0; InputFrame.Parent = MainFrame
	local CommandBox = Instance.new('TextBox'); CommandBox.Size = UDim2.new(1, -24, 1, 0); CommandBox.Position = UDim2.fromOffset(12, 0); CommandBox.BackgroundTransparency = 1
	CommandBox.PlaceholderText = 'type a command... (>help)'
	CommandBox.PlaceholderColor3 = Colors.TextMuted; CommandBox.Text = ''; CommandBox.TextColor3 = Colors.TextMain; CommandBox.Font = Enum.Font.Code; CommandBox.TextSize = 11; CommandBox.TextXAlignment = Enum.TextXAlignment.Left; CommandBox.ClearTextOnFocus = false; CommandBox.Parent = InputFrame

	-- Linoria Window + Shared Managers
	local Window = Linoria:CreateWindow({
		Title = (opts.Title or 'LockinSense') .. ' | ' .. Username,
		Center = true, AutoShow = false, TabPadding = 8, MenuFadeTime = 0.15,
	})
	if Window.Holder then
		winScale = Instance.new('UIScale')
		winScale.Name = 'LockinSense_WinScale'
		winScale.Parent = Window.Holder
		updateScale()
	end

	ThemeManager:SetLibrary(Linoria)
	SaveManager:SetLibrary(Linoria)
	SaveManager:IgnoreThemeSettings()
	SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })
	ThemeManager:SetFolder(opts.Folder or 'LockinSenseSettings')
	SaveManager:SetFolder(opts.Folder or 'LockinSenseSettings')

	local ChamsMod = opts.Chams or select(1, safeFetch(repo .. 'Chams.lua'))
	local chamsInstance = nil
	if ChamsMod and ChamsMod.new then
		local chamsOpts = opts.ChamsOptions or {}
		chamsInstance = ChamsMod.new(chamsOpts)
		if opts.ChamsEnabled then
			pcall(function() chamsInstance:Enable() end)
		end
	end

	local api = {
		ScreenGui = ScreenGui,
		Linoria = Linoria,
		ThemeManager = ThemeManager,
		SaveManager = SaveManager,
		Chams = chamsInstance,
		Window = Window,
		Mode = string.lower(tostring(opts.Mode or 'console')),
		Commands = {},
		Cleanups = {},
		Connections = {},
		Threads = {},
		Unloaded = false,
	}

	function api:RegisterCleanup(fn)
		if type(fn) == 'function' then table.insert(self.Cleanups, fn) end
	end

	function api:RegisterConnection(conn)
		if conn and typeof(conn) == 'RBXScriptConnection' then table.insert(self.Connections, conn) end
	end

	function api:RegisterThread(thread)
		if thread then table.insert(self.Threads, thread) end
	end

	function api:UnloadAll()
		if self.Unloaded then return end
		self.Unloaded = true

		-- 1. Disable toggles safely first so feature callbacks can turn off loops/ESP
		pcall(function()
			if getgenv().Toggles then
				for _, t in pairs(getgenv().Toggles) do
					if t and t.Value and t.SetValue then
						pcall(t.SetValue, t, false)
					end
				end
			end
		end)

		-- 1b. Disable Chams & Armor ESP if active
		pcall(function()
			if self.Chams and self.Chams.Disable then
				self.Chams:Disable()
			end
		end)

		-- 2. Run user-registered cleanup callbacks (hooks, ESP drawings, highlights, render bindings)
		for i = #self.Cleanups, 1, -1 do
			pcall(self.Cleanups[i])
		end
		table.clear(self.Cleanups)

		-- 3. Disconnect tracked connections
		for _, conn in ipairs(self.Connections) do
			pcall(function() conn:Disconnect() end)
		end
		table.clear(self.Connections)

		-- 4. Cancel tracked threads
		for _, th in ipairs(self.Threads) do
			pcall(task.cancel, th)
		end
		table.clear(self.Threads)

		-- 5. Unload Linoria GUI & signals
		pcall(function()
			if Linoria and Linoria.Unload then Linoria:Unload() end
		end)

		-- 6. Destroy LockinSense ScreenGui
		pcall(function()
			if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
		end)
	end

	local order = 0
	function api:Log(text, color)
		order += 1
		local lbl = Instance.new('TextLabel')
		lbl.LayoutOrder = order; lbl.Size = UDim2.new(1, -8, 0, 0); lbl.AutomaticSize = Enum.AutomaticSize.Y
		lbl.BackgroundTransparency = 1; lbl.Text = '> ' .. tostring(text); lbl.TextColor3 = color or Colors.TextDim
		lbl.Font = Enum.Font.Code; lbl.TextSize = 11; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.TextWrapped = true; lbl.Parent = OutputScroll
		task.defer(function() OutputScroll.CanvasPosition = Vector2.new(0, OutputScroll.AbsoluteCanvasSize.Y) end)
	end

	function api:LogLines(lines, color)
		if type(lines) ~= 'table' then return end
		for _, line in ipairs(lines) do
			if self.Unloaded or not OutputScroll.Parent then return end
			self:Log(line, color)
		end
	end

	local function syncConsoleColors(scheme)
		Colors.BgDark = Color3.fromHex(scheme.BackgroundColor)
		Colors.Header = Color3.fromHex(scheme.MainColor)
		Colors.Border = Color3.fromHex(scheme.OutlineColor)
		Colors.Accent = Color3.fromHex(scheme.AccentColor)
		Colors.TextMain = Color3.fromHex(scheme.FontColor)

		Pill.BackgroundColor3 = Colors.BgDark; Pill.TextColor3 = Colors.TextMain; PillStroke.Color = Colors.Border
		LoaderFrame.BackgroundColor3 = Colors.BgDark; LoaderStroke.Color = Colors.Border; BarFill.BackgroundColor3 = Colors.Accent
		TopDock.BackgroundColor3 = Colors.BgDark; DockStroke.Color = Colors.Border
		MainFrame.BackgroundColor3 = Colors.BgDark; MainStroke.Color = Colors.Border; Header.BackgroundColor3 = Colors.Header; InputFrame.BackgroundColor3 = Colors.Header
	end

	ThemeManager.OnThemeApplied = function(_, scheme)
		syncConsoleColors(scheme)
	end

	function api:SetTheme(name)
		local ok = ThemeManager:ApplyTheme(name)
		if ok then self:Log('Theme -> ' .. tostring(ThemeManager.CurrentTheme), Colors.Accent) end
		return ok
	end

	local menusHidden = false
	local lastMode = string.lower(tostring(opts.Mode or 'console'))

	function api:SetMenusVisible(visible)
		if self.Unloaded then return end
		menusHidden = not visible
		if visible then
			self:SetMode(lastMode)
		else
			MainFrame.Visible = false
			if Window.Holder then Window.Holder.Visible = false end
		end
	end

	function api:ToggleMenus()
		if self.Unloaded then return end
		local anyOpen = MainFrame.Visible or (Window.Holder and Window.Holder.Visible)
		self:SetMenusVisible(not anyOpen)
	end

	function api:SetMode(mode)
		if self.Unloaded then return end
		mode = string.lower(tostring(mode))
		self.Mode = mode
		lastMode = mode
		menusHidden = false
		if mode == 'linoria' then
			MainFrame.Visible = false
			if Window.Holder then Window.Holder.Visible = true end
		elseif mode == 'both' then
			MainFrame.Visible = true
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
		Pill.Text = open and 'Close' or 'Console'
	end

	Pill.MouseButton1Click:Connect(function()
		setDock(not dockOpen)
		api:Log('Dock -> ' .. (dockOpen and 'open' or 'closed'), Colors.TextDim)
	end)
	ConsoleDockBtn.MouseButton1Click:Connect(function() api:Log('Dock: mode -> console'); api:SetMode('console'); setDock(false) end)
	LinoriaDockBtn.MouseButton1Click:Connect(function() api:Log('Dock: mode -> linoria'); api:SetMode('linoria'); setDock(false) end)
	BothDockBtn.MouseButton1Click:Connect(function() api:Log('Dock: mode -> both'); api:SetMode('both'); setDock(false) end)
	HideDockBtn.MouseButton1Click:Connect(function()
		api:ToggleMenus()
		setDock(false)
		api:Log('Dock: menus -> ' .. (menusHidden and 'hidden' or 'shown'), Colors.TextDim)
	end)
	UnloadDockBtn.MouseButton1Click:Connect(function() api:Log('Dock: unload requested', Colors.Accent); setDock(false); api:UnloadAll() end)

	api.MenuKeybind = Enum.KeyCode.RightControl
	api.MenuKeybindTarget = 'active' -- 'active' (follows current mode) | 'console' | 'linoria' | 'both'

	function api:SetMenuKeybind(key)
		if typeof(key) == 'EnumItem' and key.EnumType == Enum.KeyCode then
			self.MenuKeybind = key
		elseif type(key) == 'string' then
			local kc = Enum.KeyCode[key]
			if kc then self.MenuKeybind = kc end
		end
	end

	function api:SetMenuKeybindTarget(target)
		local t = string.lower(tostring(target or 'active'))
		if t == 'console' or t == 'linoria' or t == 'both' or t == 'active' then
			self.MenuKeybindTarget = t
		end
	end

	function api:SetUIScale(overrideScale)
		if overrideScale == nil or overrideScale == 'auto' then
			updateScale()
			return
		end
		local n = tonumber(overrideScale)
		if n then
			n = math.clamp(n, 0.35, 1.5)
			UIScale.Scale = n
			if winScale then winScale.Scale = n end
		end
	end

	local function toggleForTarget(target)
		if api.Unloaded then return end
		target = string.lower(tostring(target or 'active'))
		if target == 'active' then
			target = lastMode
		end

		if target == 'console' then
			MainFrame.Visible = not MainFrame.Visible
			menusHidden = not (MainFrame.Visible or (Window.Holder and Window.Holder.Visible))
		elseif target == 'linoria' then
			if Window.Holder then
				Window.Holder.Visible = not Window.Holder.Visible
			end
			menusHidden = not (MainFrame.Visible or (Window.Holder and Window.Holder.Visible))
		elseif target == 'both' then
			local anyOpen = MainFrame.Visible or (Window.Holder and Window.Holder.Visible)
			api:SetMenusVisible(not anyOpen)
		else
			api:ToggleMenus()
		end
	end

	local menuKeybindConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if api.Unloaded or gameProcessed then return end
		if input.KeyCode == api.MenuKeybind then
			setDock(false)
			toggleForTarget(api.MenuKeybindTarget)
		end
	end)
	api:RegisterConnection(menuKeybindConn)

	CommandBox.FocusLost:Connect(function(enter)
		if not enter then return end
		local raw = CommandBox.Text
		CommandBox.Text = ''
		if raw == '' then return end

		local trimmed = raw:gsub('^%s+', ''):gsub('%s+$', ''):gsub('^>', '')
		local lower = string.lower(trimmed)

		api:Log('cmd: ' .. raw, Colors.TextDim)
		if lower == 'help' then
			api:LogLines({
				'Commands:',
				'  >help',
				'  >clear log',
				'  >themes',
				'  >mode <console|linoria|both>',
				'  >theme <name>',
				'  >list cfg',
				'  >save cfg <name>',
				'  >load cfg <name>',
				'  >delete cfg <name>',
				'  >unload',
			}, Colors.TextMain)
		elseif lower == 'clear log' or lower == 'clear' then
			for _, c in ipairs(OutputScroll:GetChildren()) do if c:IsA('TextLabel') then c:Destroy() end end
			order = 0
			api:Log('Log cleared.', Colors.TextDim)
		elseif lower == 'themes' or lower == 'list themes' then
			local tlist = ThemeManager:GetThemes()
			local lines = { 'Themes (' .. tostring(#tlist) .. '):' }
			for _, tname in ipairs(tlist) do
				table.insert(lines, '  ' .. tname)
			end
			api:LogLines(lines, Colors.TextMain)
		elseif lower == 'unload' then
			api:Log('Unloading LockinSense...', Colors.Accent)
			api:UnloadAll()
			return
		elseif lower:match('^mode%s+') then
			local m = lower:match('^mode%s+(%S+)')
			api:SetMode(m); api:Log('Mode -> ' .. m, Colors.Accent)
		elseif lower:match('^theme%s+') then
			local t = trimmed:match('^[Tt][Hh][Ee][Mm][Ee]%s+(.+)$')
			if not api:SetTheme(t) then api:Log('Unknown theme: ' .. tostring(t), Colors.Accent) end
		elseif lower == 'list cfg' or lower == 'cfg list' then
			local list = SaveManager:RefreshConfigList()
			if #list == 0 then
				api:Log('Configs: (none)', Colors.TextDim)
			else
				local lines = { 'Configs (' .. tostring(#list) .. '):' }
				for _, cname in ipairs(list) do
					table.insert(lines, '  ' .. cname)
				end
				api:LogLines(lines, Colors.TextMain)
			end
		elseif lower:match('^load%s+cfg%s+') then
			local cfg = trimmed:match('^[Ll][Oo][Aa][Dd]%s+[Cc][Ff][Gg]%s+(.+)$')
			local ok, err = SaveManager:Load(cfg)
			api:Log(ok and ('Loaded cfg: ' .. cfg) or ('Load cfg failed: ' .. tostring(err)), ok and Colors.TextMain or Colors.Accent)
		elseif lower:match('^save%s+cfg%s+') then
			local cfg = trimmed:match('^[Ss][Aa][Vv][Ee]%s+[Cc][Ff][Gg]%s+(.+)$')
			local ok, err = SaveManager:Save(cfg)
			api:Log(ok and ('Saved cfg: ' .. cfg) or ('Save cfg failed: ' .. tostring(err)), ok and Colors.TextMain or Colors.Accent)
		elseif lower:match('^delete%s+cfg%s+') or lower:match('^del%s+cfg%s+') then
			local cfg = trimmed:match('^[Dd][Ee][Ll][Ee]?[Tt]?[Ee]?%s+[Cc][Ff][Gg]%s+(.+)$')
			local ok, err = SaveManager:Delete(cfg)
			api:Log(ok and ('Deleted cfg: ' .. cfg) or ('Delete cfg failed: ' .. tostring(err)), ok and Colors.TextMain or Colors.Accent)
		else
			local args = lower:split(' ')
			if api.Commands[args[1]] then
				api.Commands[args[1]](args, api)
			else
				api:Log('Unknown command: ' .. raw, Colors.Accent)
			end
		end
	end)

	-- Splash sequence -> ONLY pops "Console" pill at top
	task.spawn(function()
		local initialTheme = tostring(opts.Theme or 'Agent')
		local ok, err = pcall(function()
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
		end)
		LoaderFrame.Visible = false
		ThemeManager:ApplyTheme(initialTheme)
		Pill.Visible = true
		local ti = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		TweenService:Create(Pill, ti, { Position = UDim2.new(0.5, 0, 0, 6), BackgroundTransparency = 0.08, TextTransparency = 0 }):Play()
		TweenService:Create(PillStroke, ti, { Transparency = 0 }):Play()
		MainFrame.Visible = false
		if Window.Holder then Window.Holder.Visible = false end
		if not ok then api:Log('Loader note: ' .. tostring(err), Colors.Accent) end
		api:Log('Ready. Click Console pill at top to open dock.', Colors.TextMain)
	end)

	return api
end

return LockinSense
