--[[
    Winvhv Console UI — sharp dark terminal + top control panel
    Roblox native instances, no ImGui. Original code.
]]

local Winvhv = {}
Winvhv.__index = Winvhv

local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local Theme = {
    Bg          = Color3.fromRGB(18, 6, 10),
    BgTrans     = 0.04,
    TitleBg     = Color3.fromRGB(24, 8, 12),
    FooterBg    = Color3.fromRGB(26, 9, 13),
    Text        = Color3.fromRGB(215, 205, 208),
    TextDim     = Color3.fromRGB(140, 125, 130),
    Red         = Color3.fromRGB(220, 45, 65),
    RedBright   = Color3.fromRGB(255, 70, 90),
    White       = Color3.fromRGB(245, 245, 248),
    PanelBg     = Color3.fromRGB(28, 8, 12),
    PanelBtn    = Color3.fromRGB(45, 14, 20),
    Border      = Color3.fromRGB(48, 16, 22),
}
Winvhv.Theme = Theme

local function new(class, props)
    local i = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then i[k] = v end
    end
    if props and props.Parent then i.Parent = props.Parent end
    return i
end

local function getGui()
    local ok, g = pcall(function() return gethui and gethui() or CoreGui end)
    return ok and g or CoreGui
end

local Screen = new("ScreenGui", {
    Name = "WinvhvUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
Screen.Parent = getGui()
Winvhv.Screen = Screen

-- ============================================================
-- CONSOLE
-- ============================================================

function Winvhv:New(opts)
    opts = opts or {}
    local self = setmetatable({}, Winvhv)
    self.Logs = {}
    self.Commands = {}
    self.History = {}
    self.HistoryIndex = 0
    self.MaxLogs = 200

    local player = Players.LocalPlayer
    local username = opts.User or (player and player.Name) or "user"
    local titleText = "Winvhv · " .. username
    local versionText = opts.Version or "2we [MACRO]"

    -- Top control panel (Close / compile / select) — like screenshot 2
    local topPanel = new("Frame", {
        Name = "TopPanel",
        BackgroundColor3 = Theme.PanelBg,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(150, 54),
        Position = UDim2.new(0.5, 0, 0, 8),
        AnchorPoint = Vector2.new(0.5, 0),
        Parent = Screen,
        Visible = opts.ShowTopPanel ~= false,
    })
    new("UIStroke", { Color = Theme.Border, Thickness = 1, Parent = topPanel })

    local closeTop = new("TextButton", {
        Text = "Close",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Theme.White,
        BackgroundColor3 = Theme.PanelBtn,
        BackgroundTransparency = 0.1,
        Size = UDim2.new(1, -8, 0, 16),
        Position = UDim2.new(0, 4, 0, 3),
        AutoButtonColor = false,
        Parent = topPanel,
    })

    local compileBtn = new("TextButton", {
        Text = "compile",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = Theme.Text,
        BackgroundTransparency = 1,
        Size = UDim2.new(0.5, -4, 0, 22),
        Position = UDim2.new(0, 4, 0, 24),
        AutoButtonColor = false,
        Parent = topPanel,
    })
    local selectBtn = new("TextButton", {
        Text = "select",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = Theme.Text,
        BackgroundTransparency = 1,
        Size = UDim2.new(0.5, -4, 0, 22),
        Position = UDim2.new(0.5, 0, 0, 24),
        AutoButtonColor = false,
        Parent = topPanel,
    })

    -- Main console window
    local root = new("Frame", {
        Name = "ConsoleRoot",
        BackgroundColor3 = Theme.Bg,
        BackgroundTransparency = Theme.BgTrans,
        BorderSizePixel = 0,
        Size = opts.Size or UDim2.fromOffset(540, 240),
        Position = opts.Position or UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Parent = Screen,
        ClipsDescendants = true,
    })
    new("UIStroke", { Color = Theme.Border, Thickness = 1, Parent = root })
    self.Root = root
    self.TopPanel = topPanel

    -- Title bar
    local titleBar = new("Frame", {
        Name = "TitleBar",
        BackgroundColor3 = Theme.TitleBg,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 22),
        Parent = root,
    })

    new("TextLabel", {
        Text = titleText,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = Theme.White,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 8, 0, 0),
        Size = UDim2.new(0.6, 0, 1, 0),
        Parent = titleBar,
    })

    new("TextLabel", {
        Text = versionText,
        Font = Enum.Font.Code,
        TextSize = 10,
        TextColor3 = Theme.Red,
        TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1,
        Position = UDim2.new(0.55, 0, 0, 0),
        Size = UDim2.new(0.45, -44, 1, 0),
        Parent = titleBar,
    })

    local minBtn = new("TextButton", {
        Text = "−",
        Font = Enum.Font.Code,
        TextSize = 13,
        TextColor3 = Theme.White,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(18, 22),
        Position = UDim2.new(1, -40, 0, 0),
        AutoButtonColor = false,
        Parent = titleBar,
    })
    local plusBtn = new("TextButton", {
        Text = "+",
        Font = Enum.Font.Code,
        TextSize = 13,
        TextColor3 = Theme.White,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(18, 22),
        Position = UDim2.new(1, -18, 0, 0),
        AutoButtonColor = false,
        Parent = titleBar,
    })

    local minimized = false
    local function toggleMin()
        minimized = not minimized
        logFrame.Visible = not minimized
        inputBar.Visible = not minimized
        root.Size = minimized and UDim2.fromOffset(root.AbsoluteSize.X, 22) or (opts.Size or UDim2.fromOffset(540, 240))
    end
    minBtn.MouseButton1Click:Connect(toggleMin)

    local function hideAll()
        root.Visible = false
        topPanel.Visible = false
    end
    plusBtn.MouseButton1Click:Connect(hideAll)
    closeTop.MouseButton1Click:Connect(hideAll)

    -- Log area
    local logFrame = new("ScrollingFrame", {
        Name = "Logs",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, -46),
        Position = UDim2.new(0, 0, 0, 22),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Color3.fromRGB(70, 22, 28),
        Parent = root,
    })
    new("UIPadding", {
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 8),
        Parent = logFrame,
    })
    new("UIListLayout", {
        Padding = UDim.new(0, 1),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = logFrame,
    })
    self.LogFrame = logFrame

    -- Footer / input bar
    local inputBar = new("Frame", {
        Name = "InputBar",
        BackgroundColor3 = Theme.FooterBg,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 1, -24),
        Parent = root,
    })
    new("UIStroke", { Color = Theme.Border, Thickness = 1, Parent = inputBar })

    local input = new("TextBox", {
        Name = "Input",
        PlaceholderText = "type a command... (>help)",
        PlaceholderColor3 = Theme.TextDim,
        Text = "",
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = Theme.Text,
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        Parent = inputBar,
    })
    self.Input = input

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
    UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    -- Execute on Enter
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

    -- History / toggle key
    UIS.InputBegan:Connect(function(i, gp)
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
            topPanel.Visible = root.Visible and opts.ShowTopPanel ~= false
        end
    end)

    self:RegisterCommand("help", "List all commands", function(_, c)
        local names = {}
        for name, cmd in pairs(c.Commands) do
            table.insert(names, name .. " - " .. cmd.Description)
        end
        table.sort(names)
        for _, line in ipairs(names) do
            c:Log(line, c.Theme.TextDim)
        end
    end)

    return self
end

-- ============================================================
-- API
-- ============================================================

function Winvhv:Log(text, color)
    local lbl = new("TextLabel", {
        Text = text,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = color or Theme.Text,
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

function Winvhv:Echo(text)
    return self:Log(text, Theme.Red)
end

function Winvhv:Success(text)
    return self:Log("> " .. text, Theme.TextDim)
end

function Winvhv:Error(text)
    return self:Log("! " .. text, Theme.Red)
end

function Winvhv:RegisterCommand(name, description, callback)
    self.Commands[name:lower()] = { Description = description, Callback = callback }
end

function Winvhv:Execute(text)
    local args = {}
    for word in text:gmatch("%S+") do
        table.insert(args, word)
    end
    if #args == 0 then return end
    local cmdName = args[1]:lower():gsub("^>", "")
    table.remove(args, 1)
    local cmd = self.Commands[cmdName]
    if cmd then
        local ok, err = pcall(cmd.Callback, args, self)
        if not ok then
            self:Error("Command error: " .. tostring(err))
        end
    else
        self:Error("Unknown command: " .. cmdName)
    end
end

return Winvhv
