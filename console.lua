--[[
    WinConsole — Roblox executor console UI library
    Style: dark translucent terminal, command input, log output
    Original code.
]]

local WinConsole = {}
WinConsole.__index = WinConsole

local Services = {
    TweenService = game:GetService("TweenService"),
    UserInputService = game:GetService("UserInputService"),
    CoreGui = game:GetService("CoreGui"),
    Players = game:GetService("Players"),
    HttpService = game:GetService("HttpService"),
}

local Theme = {
    Bg          = Color3.fromRGB(20, 14, 16),
    BgTrans     = 0.12,
    Panel       = Color3.fromRGB(28, 20, 24),
    Title       = Color3.fromRGB(240, 235, 238),
    Text        = Color3.fromRGB(210, 205, 210),
    TextDim     = Color3.fromRGB(140, 130, 138),
    Accent      = Color3.fromRGB(230, 70, 90),
    Green       = Color3.fromRGB(90, 220, 120),
    Border      = Color3.fromRGB(50, 38, 44),
    InputBg     = Color3.fromRGB(16, 11, 13),
    Scroll      = Color3.fromRGB(70, 55, 62),
}
WinConsole.Theme = Theme

local function new(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then inst[k] = v end
    end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end

local function corner(parent, r)
    return new("UICorner", { CornerRadius = UDim.new(0, r or 4), Parent = parent })
end

local function stroke(parent, color, t)
    return new("UIStroke", { Color = color or Theme.Border, Thickness = t or 1, Parent = parent })
end

local function getGui()
    local ok, g = pcall(function() return gethui and gethui() or Services.CoreGui end)
    if ok and g then return g end
    return Services.CoreGui
end

local Screen = new("ScreenGui", {
    Name = "WinConsole",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
Screen.Parent = getGui()
WinConsole.Screen = Screen

-- ============================================================
-- CONSOLE
-- ============================================================

function WinConsole:New(opts)
    opts = opts or {}
    local self = setmetatable({}, WinConsole)
    self.Logs = {}
    self.Commands = {}
    self.History = {}
    self.HistoryIndex = 0
    self.MaxLogs = opts.MaxLogs or 200

    local username = Services.Players.LocalPlayer.Name
    local title = opts.Title or ("Winvhv · " .. username)
    local version = opts.Version or "2we [MACRO]"

    -- Root
    local root = new("Frame", {
        Name = "ConsoleRoot",
        BackgroundColor3 = Theme.Bg,
        BackgroundTransparency = Theme.BgTrans,
        Size = opts.Size or UDim2.fromOffset(520, 260),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Parent = Screen,
        ClipsDescendants = true,
    })
    corner(root, 2)
    stroke(root, Theme.Border, 1)
    self.Root = root

    -- Title bar
    local titleBar = new("Frame", {
        Name = "TitleBar",
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 0.15,
        Size = UDim2.new(1, 0, 0, 24),
        Parent = root,
    })
    corner(titleBar, 2)

    new("TextLabel", {
        Text = title,
        Font = Enum.Font.Code,
        TextSize = 12,
        TextColor3 = Theme.Title,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 8, 0, 0),
        Size = UDim2.new(0.6, 0, 1, 0),
        Parent = titleBar,
    })

    new("TextLabel", {
        Text = version,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1,
        Position = UDim2.new(0.6, 0, 0, 0),
        Size = UDim2.new(0.4, -56, 1, 0),
        Parent = titleBar,
    })

    local minBtn = new("TextButton", {
        Text = "−",
        Font = Enum.Font.Code,
        TextSize = 14,
        TextColor3 = Theme.TextDim,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(20, 24),
        Position = UDim2.new(1, -44, 0, 0),
        Parent = titleBar,
        AutoButtonColor = false,
    })
    local closeBtn = new("TextButton", {
        Text = "+",
        Font = Enum.Font.Code,
        TextSize = 14,
        TextColor3 = Theme.TextDim,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(20, 24),
        Position = UDim2.new(1, -22, 0, 0),
        Parent = titleBar,
        AutoButtonColor = false,
    })
    closeBtn.MouseButton1Click:Connect(function() root.Visible = false end)

    -- Dragging
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = i.Position
            startPos = root.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    Services.UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    -- Log area
    local logFrame = new("ScrollingFrame", {
        Name = "Logs",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, -54),
        Position = UDim2.new(0, 0, 0, 24),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.Scroll,
        BorderSizePixel = 0,
        Parent = root,
    })
    new("UIPadding", {
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        Parent = logFrame,
    })
    local layout = new("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = logFrame,
    })
    self.LogFrame = logFrame
    self.LogLayout = layout

    -- Input bar
    local inputBar = new("Frame", {
        Name = "InputBar",
        BackgroundColor3 = Theme.InputBg,
        BackgroundTransparency = 0.05,
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 1, -30),
        Parent = root,
    })
    stroke(inputBar, Theme.Border, 1)

    local input = new("TextBox", {
        Name = "Input",
        PlaceholderText = "type a command... (>help)",
        PlaceholderColor3 = Theme.TextDim,
        Text = "",
        Font = Enum.Font.Code,
        TextSize = 12,
        TextColor3 = Theme.Text,
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        Parent = inputBar,
    })
    self.Input = input

    -- Command execution
    input.FocusLost:Connect(function(enter)
        if not enter then return end
        local text = input.Text
        input.Text = ""
        if text == "" then return end
        table.insert(self.History, text)
        self.HistoryIndex = #self.History
        self:Log("> " .. text, Theme.Accent)
        self:Execute(text)
    end)

    Services.UserInputService.InputBegan:Connect(function(i, gp)
        if gp then return end
        if i.KeyCode == Enum.KeyCode.Up then
            if #self.History == 0 then return end
            self.HistoryIndex = math.max(1, self.HistoryIndex - 1)
            input.Text = self.History[self.HistoryIndex] or ""
        elseif i.KeyCode == Enum.KeyCode.Down then
            if #self.History == 0 then return end
            self.HistoryIndex = math.min(#self.History, self.HistoryIndex + 1)
            input.Text = self.History[self.HistoryIndex] or ""
        elseif i.KeyCode == Enum.KeyCode.Backquote then
            root.Visible = not root.Visible
        end
    end)

    self:RegisterCommand("help", "List all commands", function()
        local names = {}
        for name, cmd in pairs(self.Commands) do
            table.insert(names, name .. " - " .. cmd.Description)
        end
        table.sort(names)
        for _, line in ipairs(names) do
            self:Log(line, Theme.TextDim)
        end
    end)

    return self
end

-- ============================================================
-- API
-- ============================================================

function WinConsole:Log(text, color)
    local entry = new("TextLabel", {
        Text = text,
        Font = Enum.Font.Code,
        TextSize = 12,
        TextColor3 = color or Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = self.LogFrame,
    })
    table.insert(self.Logs, entry)
    if #self.Logs > self.MaxLogs then
        local old = table.remove(self.Logs, 1)
        if old then old:Destroy() end
    end
    task.defer(function()
        self.LogFrame.CanvasPosition = Vector2.new(0, self.LogFrame.AbsoluteCanvasSize.Y)
    end)
    return entry
end

function WinConsole:Success(text)
    return self:Log("> " .. text, Theme.Green)
end

function WinConsole:Error(text)
    return self:Log("! " .. text, Theme.Accent)
end

function WinConsole:RegisterCommand(name, description, callback)
    self.Commands[name:lower()] = { Description = description, Callback = callback }
end

function WinConsole:Execute(text)
    local args = {}
    for word in text:gmatch("%S+") do
        table.insert(args, word)
    end
    if #args == 0 then return end
    local cmdName = args[1]:lower():gsub("^>", "")
    table.remove(args, 1)
    local cmd = self.Commands[cmdName]
    if cmd then
        local ok, err = pcall(cmd.Callback, table.unpack(args), self)
        if not ok then
            self:Error("Command error: " .. tostring(err))
        end
    else
        self:Error("Unknown command: " .. cmdName)
    end
end

return WinConsole
