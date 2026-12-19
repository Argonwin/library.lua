--[[
    NovaUI — standalone Roblox GUI library
    Author: built for you, original code
    Usage:
        local Nova = loadstring(readfile("NovaUI.lua"))()
        local Win = Nova:Window({ Title = "Nova", Size = UDim2.fromOffset(620, 440) })
        local Tab = Win:Tab("Main")
        local Sec = Tab:Section("Combat")
        Sec:Toggle({ Text = "Aimbot", Flag = "aim", Default = false, Callback = function(v) end })
]]

local Nova = {}
Nova.__index = Nova

local Services = {
    TweenService = game:GetService("TweenService"),
    UserInputService = game:GetService("UserInputService"),
    RunService = game:GetService("RunService"),
    CoreGui = game:GetService("CoreGui"),
    Players = game:GetService("Players"),
    HttpService = game:GetService("HttpService"),
}

local Theme = {
    Background      = Color3.fromRGB(18, 18, 22),
    Panel           = Color3.fromRGB(24, 24, 30),
    Section         = Color3.fromRGB(30, 30, 38),
    Element         = Color3.fromRGB(38, 38, 48),
    ElementHover    = Color3.fromRGB(46, 46, 58),
    ElementActive   = Color3.fromRGB(52, 52, 66),
    Accent          = Color3.fromRGB(120, 90, 255),
    AccentDim       = Color3.fromRGB(90, 68, 190),
    Text            = Color3.fromRGB(235, 235, 245),
    TextDim         = Color3.fromRGB(150, 150, 168),
    TextMuted       = Color3.fromRGB(100, 100, 118),
    Stroke          = Color3.fromRGB(46, 46, 58),
    StrokeLight     = Color3.fromRGB(64, 64, 80),
    Success         = Color3.fromRGB(90, 200, 130),
    Warning         = Color3.fromRGB(230, 180, 80),
    Danger          = Color3.fromRGB(230, 90, 100),
}
Nova.Theme = Theme

local Flags = {}
local ConfigFile = "NovaUI_Config.json"
local Connections = {}

local function conn(signal, fn)
    local c = signal:Connect(fn)
    table.insert(Connections, c)
    return c
end

local function tween(obj, props, time, style, dir)
    local info = TweenInfo.new(time or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    local t = Services.TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function new(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then inst[k] = v end
    end
    for _, c in ipairs(children or {}) do c.Parent = inst end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end

local function stroke(parent, color, thickness, transparency)
    return new("UIStroke", {
        Color = color or Theme.Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function corner(parent, radius)
    return new("UICorner", { CornerRadius = UDim.new(0, radius or 6), Parent = parent })
end

local function padding(parent, all)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, all),
        PaddingBottom = UDim.new(0, all),
        PaddingLeft = UDim.new(0, all),
        PaddingRight = UDim.new(0, all),
        Parent = parent,
    })
end

local function getGui()
    local ok, g = pcall(function() return gethui and gethui() or Services.CoreGui end)
    if ok and g then return g end
    return Services.CoreGui
end

-- ============================================================
-- SCREEN
-- ============================================================

local Screen = new("ScreenGui", {
    Name = "NovaUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
})
Screen.Parent = getGui()
Nova.Screen = Screen

-- ============================================================
-- NOTIFICATIONS
-- ============================================================

local NotifHolder = new("Frame", {
    Name = "Notifications",
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 300, 1, 0),
    Position = UDim2.new(1, -16, 0, 0),
    AnchorPoint = Vector2.new(0, 0),
    Parent = Screen,
})
new("UIListLayout", {
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = NotifHolder,
})

function Nova:Notify(opts)
    opts = opts or {}
    local title = opts.Title or "Nova"
    local text = opts.Text or ""
    local duration = opts.Duration or 4
    local kind = opts.Type or "info"
    local accent = kind == "success" and Theme.Success
        or kind == "warning" and Theme.Warning
        or kind == "error" and Theme.Danger
        or Theme.Accent

    local card = new("Frame", {
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.08,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = NotifHolder,
    })
    corner(card, 8)
    stroke(card, Theme.Stroke, 1)
    padding(card, 12)

    local bar = new("Frame", {
        BackgroundColor3 = accent,
        Size = UDim2.new(0, 3, 1, 0),
        Position = UDim2.new(0, -12, 0, 0),
        Parent = card,
    })
    corner(bar, 2)

    new("TextLabel", {
        Text = title,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 18),
        Parent = card,
    })
    if text ~= "" then
        new("TextLabel", {
            Text = text,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = Theme.TextDim,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = card,
        })
    end

    card.BackgroundTransparency = 1
    bar.BackgroundTransparency = 1
    tween(card, { BackgroundTransparency = 0.08 }, 0.2)
    tween(bar, { BackgroundTransparency = 0 }, 0.2)

    task.delay(duration, function()
        if not card.Parent then return end
        tween(card, { BackgroundTransparency = 1 }, 0.2)
        tween(bar, { BackgroundTransparency = 1 }, 0.2)
        task.wait(0.2)
        card:Destroy()
    end)
end

-- ============================================================
-- WINDOW
-- ============================================================

local Window = {}
Window.__index = Window

function Nova:Window(opts)
    opts = opts or {}
    local self = setmetatable({}, Window)
    self.Tabs = {}
    self.Flags = Flags
    self.ActiveTab = nil

    local win = new("Frame", {
        Name = "Window",
        BackgroundColor3 = Theme.Background,
        Size = opts.Size or UDim2.fromOffset(620, 440),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Parent = Screen,
        ClipsDescendants = true,
    })
    corner(win, 10)
    stroke(win, Theme.Stroke, 1)
    self.Frame = win

    -- Title bar
    local titleBar = new("Frame", {
        Name = "TitleBar",
        BackgroundColor3 = Theme.Panel,
        Size = UDim2.new(1, 0, 0, 40),
        Parent = win,
    })
    corner(titleBar, 10)
    local titleBarBottom = new("Frame", {
        BackgroundColor3 = Theme.Panel,
        Size = UDim2.new(1, 0, 0, 12),
        Position = UDim2.new(0, 0, 1, -12),
        Parent = titleBar,
    })

    new("TextLabel", {
        Text = opts.Title or "Nova",
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 0),
        Size = UDim2.new(0.5, 0, 1, 0),
        Parent = titleBar,
    })

    local accentDot = new("Frame", {
        BackgroundColor3 = Theme.Accent,
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.new(0, 8, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        Parent = titleBar,
    })
    corner(accentDot, 4)

    local closeBtn = new("TextButton", {
        Text = "✕",
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Theme.TextDim,
        BackgroundColor3 = Theme.Element,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -36, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        Parent = titleBar,
        AutoButtonColor = false,
    })
    corner(closeBtn, 6)
    closeBtn.MouseEnter:Connect(function() tween(closeBtn, { BackgroundTransparency = 0, BackgroundColor3 = Theme.Danger }, 0.1) end)
    closeBtn.MouseLeave:Connect(function() tween(closeBtn, { BackgroundTransparency = 1 }, 0.1) end)
    closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)

    -- Tab bar
    local tabBar = new("Frame", {
        Name = "TabBar",
        BackgroundColor3 = Theme.Panel,
        Size = UDim2.new(1, 0, 0, 36),
        Position = UDim2.new(0, 0, 0, 40),
        Parent = win,
    })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 4),
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tabBar,
    })
    padding(tabBar, 6)

    local tabIndicator = new("Frame", {
        BackgroundColor3 = Theme.Accent,
        Size = UDim2.new(0, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        Parent = tabBar,
    })

    -- Content area
    local content = new("Frame", {
        Name = "Content",
        BackgroundColor3 = Theme.Background,
        Size = UDim2.new(1, 0, 1, -76),
        Position = UDim2.new(0, 0, 0, 76),
        Parent = win,
        ClipsDescendants = true,
    })
    self.Content = content
    self.TabBar = tabBar
    self.TabIndicator = tabIndicator

    -- Dragging
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = win.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Toggle key (RightShift)
    Services.UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            win.Visible = not win.Visible
        end
    end)

    function self:Tab(name)
        local tabBtn = new("TextButton", {
            Text = name,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextColor3 = Theme.TextDim,
            BackgroundColor3 = Theme.Element,
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1, -4),
            AutomaticSize = Enum.AutomaticSize.X,
            Parent = tabBar,
            AutoButtonColor = false,
        })
        corner(tabBtn, 6)
        padding(tabBtn, 0)
        new("UIPadding", {
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            Parent = tabBtn,
        })

        local page = new("ScrollingFrame", {
            Name = name,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.StrokeLight,
            BorderSizePixel = 0,
            Visible = false,
            Parent = content,
        })
        padding(page, 12)
        new("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = page,
        })

        local tabObj = { Name = name, Button = tabBtn, Page = page, Sections = {} }
        table.insert(self.Tabs, tabObj)

        local function select()
            for _, t in ipairs(self.Tabs) do
                t.Page.Visible = false
                tween(t.Button, { TextColor3 = Theme.TextDim, BackgroundTransparency = 1 }, 0.12)
            end
            page.Visible = true
            tween(tabBtn, { TextColor3 = Theme.Text, BackgroundTransparency = 0 }, 0.12)
            local abs = tabBtn.AbsolutePosition.X - tabBar.AbsolutePosition.X
            tween(tabIndicator, { Position = UDim2.new(0, abs, 1, -2), Size = UDim2.new(0, tabBtn.AbsoluteSize.X, 0, 2) }, 0.18)
            self.ActiveTab = tabObj
        end

        tabBtn.MouseEnter:Connect(function()
            if self.ActiveTab ~= tabObj then tween(tabBtn, { TextColor3 = Theme.Text }, 0.1) end
        end)
        tabBtn.MouseLeave:Connect(function()
            if self.ActiveTab ~= tabObj then tween(tabBtn, { TextColor3 = Theme.TextDim }, 0.1) end
        end)
        tabBtn.MouseButton1Click:Connect(select)

        if #self.Tabs == 1 then
            task.defer(select)
        end

        -- Section constructor bound to tab
        function tabObj:Section(sectionName)
            local sec = new("Frame", {
                BackgroundColor3 = Theme.Section,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Parent = page,
            })
            corner(sec, 8)
            stroke(sec, Theme.Stroke, 1)
            padding(sec, 10)

            new("TextLabel", {
                Text = sectionName,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = Theme.TextDim,
                TextXAlignment = Enum.TextXAlignment.Left,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Parent = sec,
            })

            local secHolder = new("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Position = UDim2.new(0, 0, 0, 22),
                Parent = sec,
            })
            new("UIListLayout", {
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = secHolder,
            })

            local secObj = { Frame = sec, Holder = secHolder }
            table.insert(self.Tabs[#self.Tabs].Sections, secObj)
            return secObj
        end

        return tabObj
    end

    return self
end

-- ============================================================
-- ELEMENT BASE ROW
-- ============================================================

local function makeRow(parent, height, flag)
    local row = new("Frame", {
        BackgroundColor3 = Theme.Element,
        Size = UDim2.new(1, 0, 0, height or 36),
        Parent = parent,
    })
    corner(row, 6)
    stroke(row, Theme.Stroke, 1)
    return row
end

local function registerFlag(flag, default, value)
    if flag then
        Flags[flag] = value
    end
end

-- ============================================================
-- ELEMENT: TOGGLE
-- ============================================================

function Window.ElementSection.prototype -- placeholder
end

local ElementMethods = {}

function ElementMethods:Toggle(opts)
    local flag = opts.Flag
    local state = opts.Default or false
    local row = makeRow(self.Holder, 36, flag)

    new("TextLabel", {
        Text = opts.Text or "Toggle",
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -70, 1, 0),
        Parent = row,
    })

    local track = new("Frame", {
        BackgroundColor3 = Theme.ElementActive,
        Size = UDim2.fromOffset(38, 20),
        Position = UDim2.new(1, -50, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        Parent = row,
    })
    corner(track, 10)
    local knob = new("Frame", {
        BackgroundColor3 = Theme.Text,
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(0, 3, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        Parent = track,
    })
    corner(knob, 7)

    local function set(v, silent)
        state = v
        registerFlag(flag, opts.Default, state)
        if state then
            tween(track, { BackgroundColor3 = Theme.Accent }, 0.12)
            tween(knob, { Position = UDim2.new(0, 21, 0.5, 0), BackgroundColor3 = Theme.Text }, 0.12)
        else
            tween(track, { BackgroundColor3 = Theme.ElementActive }, 0.12)
            tween(knob, { Position = UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = Theme.Text }, 0.12)
        end
        if not silent and opts.Callback then pcall(opts.Callback, state) end
    end
    set(state, true)

    local btn = new("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = row,
        Text = "",
    })
    btn.MouseButton1Click:Connect(function() set(not state) end)
    btn.MouseEnter:Connect(function() tween(row, { BackgroundColor3 = Theme.ElementHover }, 0.1) end)
    btn.MouseLeave:Connect(function() tween(row, { BackgroundColor3 = Theme.Element }, 0.1) end)

    return { Set = function(_, v) set(v, true) end, Get = function() return state end }
end

-- ============================================================
-- ELEMENT: SLIDER
-- ============================================================

function ElementMethods:Slider(opts)
    local flag = opts.Flag
    local min = opts.Min or 0
    local max = opts.Max or 100
    local value = opts.Default or min
    local row = makeRow(self.Holder, 44, flag)

    local label = new("TextLabel", {
        Text = opts.Text or "Slider",
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 6),
        Size = UDim2.new(1, -70, 0, 16),
        Parent = row,
    })
    local valLabel = new("TextLabel", {
        Text = tostring(value),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -60, 0, 6),
        Size = UDim2.new(0, 48, 0, 16),
        Parent = row,
    })

    local track = new("Frame", {
        BackgroundColor3 = Theme.ElementActive,
        Size = UDim2.new(1, -24, 0, 4),
        Position = UDim2.new(0, 12, 0, 30),
        Parent = row,
    })
    corner(track, 2)
    local fill = new("Frame", {
        BackgroundColor3 = Theme.Accent,
        Size = UDim2.new(0, 0, 1, 0),
        Parent = track,
    })
    corner(fill, 2)
    local knob = new("Frame", {
        BackgroundColor3 = Theme.Text,
        Size = UDim2.fromOffset(12, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Parent = track,
    })
    corner(knob, 6)

    local function set(v, silent)
        v = math.clamp(v, min, max)
        value = v
        local alpha = (v - min) / (max - min)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valLabel.Text = tostring(math.floor(v * 100) / 100)
        registerFlag(flag, opts.Default, v)
        if not silent and opts.Callback then pcall(opts.Callback, v) end
    end
    set(value, true)

    local dragging = false
    local function update(input)
        local rel = (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
        set(min + (max - min) * math.clamp(rel, 0, 1))
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end)
    Services.UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end
    end)
    Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    return { Set = function(_, v) set(v, true) end, Get = function() return value end }
end

-- ============================================================
-- ELEMENT: DROPDOWN
-- ============================================================

function ElementMethods:Dropdown(opts)
    local flag = opts.Flag
    local options = opts.Options or {}
    local value = opts.Default or (options[1] or "")
    local row = makeRow(self.Holder, 36, flag)

    new("TextLabel", {
        Text = opts.Text or "Dropdown",
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(0.5, 0, 1, 0),
        Parent = row,
    })

    local display = new("TextLabel", {
        Text = value,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.new(0.5, -30, 1, 0),
        Parent = row,
    })

    local arrow = new("TextLabel", {
        Text = "▾",
        Font = Enum.Font.Gotham,
        TextSize = 14,
        TextColor3 = Theme.TextDim,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -22, 0, 0),
        Size = UDim2.new(0, 16, 1, 0),
        Parent = row,
    })

    local function set(v, silent)
        value = v
        display.Text = v
        registerFlag(flag, opts.Default, v)
        if not silent and opts.Callback then pcall(opts.Callback, v) end
    end
    set(value, true)

    local btn = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", Parent = row })
    local popup = new("Frame", {
        BackgroundColor3 = Theme.Panel,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 10,
        Parent = row,
    })
    corner(popup, 6)
    stroke(popup, Theme.StrokeLight, 1)
    padding(popup, 4)
    local list = new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = popup })
    popup.AutomaticSize = Enum.AutomaticSize.Y
    popup.Size = UDim2.new(1, 0, 0, 0)

    local function rebuild()
        for _, c in ipairs(popup:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for _, opt in ipairs(options) do
            local item = new("TextButton", {
                Text = opt,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = opt == value and Theme.Accent or Theme.Text,
                BackgroundColor3 = Theme.Element,
                BackgroundTransparency = 0.2,
                Size = UDim2.new(1, 0, 0, 26),
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = popup,
                AutoButtonColor = false,
            })
            corner(item, 4)
            new("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = item })
            item.MouseEnter:Connect(function() tween(item, { BackgroundTransparency = 0 }, 0.08) end)
            item.MouseLeave:Connect(function() tween(item, { BackgroundTransparency = 0.2 }, 0.08) end)
            item.MouseButton1Click:Connect(function()
                set(opt)
                rebuild()
                popup.Visible = false
            end)
        end
    end
    rebuild()

    btn.MouseButton1Click:Connect(function()
        popup.Visible = not popup.Visible
        arrow.Text = popup.Visible and "▴" or "▾"
        if popup.Visible then
            popup.Position = UDim2.new(0, 0, 1, 4)
            popup.ZIndex = 10
        end
    end)

    return { Set = function(_, v) set(v, true) end, Get = function() return value end }
end

-- ============================================================
-- ELEMENT: TEXTBOX
-- ============================================================

function ElementMethods:Textbox(opts)
    local flag = opts.Flag
    local value = opts.Default or ""
    local row = makeRow(self.Holder, 36, flag)

    new("TextLabel", {
        Text = opts.Text or "Textbox",
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(0.5, 0, 1, 0),
        Parent = row,
    })

    local box = new("TextBox", {
        Text = value,
        PlaceholderText = opts.Placeholder or "...",
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = Theme.Text,
        PlaceholderColor3 = Theme.TextMuted,
        BackgroundColor3 = Theme.Panel,
        Size = UDim2.new(0.5, -16, 0, 24),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        ClearTextOnFocus = false,
        Parent = row,
    })
    corner(box, 5)
    stroke(box, Theme.Stroke, 1)
    new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = box })

    local function set(v, silent)
        value = v
        box.Text = v
        registerFlag(flag, opts.Default, v)
        if not silent and opts.Callback then pcall(opts.Callback, v) end
    end
    box.FocusLost:Connect(function() set(box.Text) end)

    return { Set = function(_, v) set(v, true) end, Get = function() return value end }
end

-- ============================================================
-- ELEMENT: BUTTON
-- ============================================================

function ElementMethods:Button(opts)
    local row = makeRow(self.Holder, 34)
    local btn = new("TextButton", {
        Text = opts.Text or "Button",
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.Text,
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = row,
        AutoButtonColor = false,
    })
    corner(btn, 6)
    btn.MouseEnter:Connect(function() tween(btn, { BackgroundColor3 = Theme.AccentDim }, 0.1) end)
    btn.MouseLeave:Connect(function() tween(btn, { BackgroundColor3 = Theme.Accent }, 0.1) end)
    btn.MouseButton1Click:Connect(function()
        if opts.Callback then pcall(opts.Callback) end
    end)
    return {}
end

-- ============================================================
-- ELEMENT: LABEL
-- ============================================================

function ElementMethods:Label(opts)
    local row = makeRow(self.Holder, 28)
    new("TextLabel", {
        Text = opts.Text or "Label",
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = Theme.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = row,
    })
    new("UIPadding", { PaddingLeft = UDim.new(0, 12), Parent = row })
    return {}
end

-- ============================================================
-- ELEMENT: KEYBIND
-- ============================================================

function ElementMethods:Keybind(opts)
    local flag = opts.Flag
    local key = opts.Default or Enum.KeyCode.E
    local row = makeRow(self.Holder, 36, flag)

    new("TextLabel", {
        Text = opts.Text or "Keybind",
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(0.5, 0, 1, 0),
        Parent = row,
    })
    local keyLabel = new("TextLabel", {
        Text = key.Name,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.Accent,
        BackgroundColor3 = Theme.Panel,
        Size = UDim2.fromOffset(80, 24),
        Position = UDim2.new(1, -92, 0.5, 0),
        Parent = row,
    })
    corner(keyLabel, 5)
    stroke(keyLabel, Theme.Stroke, 1)

    local listening = false
    local btn = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", Parent = row })
    btn.MouseButton1Click:Connect(function()
        listening = not listening
        keyLabel.Text = listening and "..." or key.Name
    end)

    Services.UserInputService.InputBegan:Connect(function(input, gp)
        if gp or not listening then return end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            key = input.KeyCode
            keyLabel.Text = key.Name
            listening = false
            registerFlag(flag, opts.Default, key)
            if opts.Callback then pcall(opts.Callback, key) end
        end
    end)

    registerFlag(flag, opts.Default, key)
    return { Get = function() return key end }
end

-- ============================================================
-- ELEMENT: COLORPICKER
-- ============================================================

function ElementMethods:Colorpicker(opts)
    local flag = opts.Flag
    local color = opts.Default or Theme.Accent
    local row = makeRow(self.Holder, 36, flag)

    new("TextLabel", {
        Text = opts.Text or "Color",
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(0.5, 0, 1, 0),
        Parent = row,
    })
    local swatch = new("Frame", {
        BackgroundColor3 = color,
        Size = UDim2.fromOffset(28, 20),
        Position = UDim2.new(1, -40, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        Parent = row,
    })
    corner(swatch, 5)
    stroke(swatch, Theme.StrokeLight, 1)

    local function set(c, silent)
        color = c
        swatch.BackgroundColor3 = c
        registerFlag(flag, opts.Default, c)
        if not silent and opts.Callback then pcall(opts.Callback, c) end
    end
    registerFlag(flag, opts.Default, color)

    local btn = new("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Text = "", Parent = row })
    local popup = new("Frame", {
        BackgroundColor3 = Theme.Panel,
        Size = UDim2.fromOffset(200, 220),
        Visible = false,
        ZIndex = 10,
        Parent = row,
    })
    corner(popup, 8)
    stroke(popup, Theme.StrokeLight, 1)
    padding(popup, 10)

    local r, g, b = color.R * 255, color.G * 255, color.B * 255
    local function makeSlider(y, text, val, cb)
        new("TextLabel", { Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Theme.TextDim, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(0, 20, 0, 16), Parent = popup })
        local tr = new("Frame", { BackgroundColor3 = Theme.ElementActive, Size = UDim2.new(1, -28, 0, 4), Position = UDim2.new(0, 28, 0, y + 6), Parent = popup })
        corner(tr, 2)
        local fl = new("Frame", { BackgroundColor3 = Theme.Accent, Size = UDim2.new(val / 255, 0, 1, 0), Parent = tr })
        corner(fl, 2)
        local dr = false
        tr.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dr = true end end)
        Services.UserInputService.InputChanged:Connect(function(i)
            if dr and i.UserInputType == Enum.UserInputType.MouseMovement then
                local a = math.clamp((i.Position.X - tr.AbsolutePosition.X) / tr.AbsoluteSize.X, 0, 1)
                fl.Size = UDim2.new(a, 0, 1, 0)
                cb(a * 255)
            end
        end)
        Services.UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dr = false end end)
    end
    makeSlider(8, "R", r, function(v) r = v; set(Color3.fromRGB(r, g, b)) end)
    makeSlider(40, "G", g, function(v) g = v; set(Color3.fromRGB(r, g, b)) end)
    makeSlider(72, "B", b, function(v) b = v; set(Color3.fromRGB(r, g, b)) end)

    local hexBox = new("TextBox", {
        Text = "#" .. color:ToHex(),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = Theme.Text,
        BackgroundColor3 = Theme.Element,
        Position = UDim2.new(0, 0, 1, -28),
        Size = UDim2.new(1, 0, 0, 24),
        ClearTextOnFocus = false,
        Parent = popup,
    })
    corner(hexBox, 5)
    hexBox.FocusLost:Connect(function()
        local ok, c = pcall(Color3.fromHex, hexBox.Text)
        if ok then set(c) end
    end)

    btn.MouseButton1Click:Connect(function()
        popup.Visible = not popup.Visible
        if popup.Visible then
            local abs = row.AbsolutePosition
            popup.Position = UDim2.fromOffset(0, 0)
            popup.ZIndex = 10
        end
    end)

    return { Set = function(_, c) set(c, true) end, Get = function() return color end }
end

-- ============================================================
-- CONFIG SAVE / LOAD
-- ============================================================

function Nova:SaveConfig()
    local ok, json = pcall(function() return Services.HttpService:JSONEncode(Flags) end)
    if ok and writefile then pcall(writefile, ConfigFile, json) end
end

function Nova:LoadConfig()
    if not isfile or not isfile(ConfigFile) then return end
    local data = readfile(ConfigFile)
    local ok, tbl = pcall(function() return Services.HttpService:JSONDecode(data) end)
    if ok and type(tbl) == "table" then
        for k, v in pairs(tbl) do Flags[k] = v end
    end
end

-- attach element methods to section objects
local function attachElements(sec)
    for name, fn in pairs(ElementMethods) do
        sec[name] = fn
    end
    return sec
end

-- patch Window:Tab to attach element methods on Section
local origTabFn = Window.Tab
function Window:Tab(name)
    local tab = origTabFn(self, name)
    local origSection = tab.Section
    tab.Section = function(t, sectionName)
        local sec = origSection(t, sectionName)
        return attachElements(sec)
    end
    return tab
end

-- ============================================================
-- SEARCH (hook into window tabs)
-- ============================================================

function Nova:InitSearch(win)
    local bar = new("Frame", {
        BackgroundColor3 = Theme.Element,
        Size = UDim2.fromOffset(160, 26),
        Position = UDim2.new(1, -204, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        Parent = win.Frame:FindFirstChild("TitleBar"),
    })
    corner(bar, 6)
    stroke(bar, Theme.Stroke, 1)
    local box = new("TextBox", {
        PlaceholderText = "Search...",
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = Theme.Text,
        PlaceholderColor3 = Theme.TextMuted,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 6, 0, 0),
        ClearTextOnFocus = false,
        Parent = bar,
    })
    box.FocusLost:Connect(function()
        local q = box.Text:lower()
        for _, tab in ipairs(win.Tabs) do
            for _, sec in ipairs(tab.Sections) do
                for _, child in ipairs(sec.Holder:GetChildren()) do
                    if child:IsA("Frame") then
                        local lbl = child:FindFirstChildOfClass("TextLabel")
                        if lbl then
                            child.Visible = (q == "") or lbl.Text:lower():find(q, 1, true) ~= nil
                        end
                    end
                end
            end
        end
    end)
    return bar
end

return Nova
