-- example_console.lua
local LIB_URL = "https://raw.githubusercontent.com/Argonwin/library.lua/refs/heads/main/console.lua"
local WinConsole = loadstring(game:HttpGet(LIB_URL))()

local console = WinConsole:New({
    Title = "Winvhv · " .. game.Players.LocalPlayer.Name,
    Version = "2we [MACRO]",
    Size = UDim2.fromOffset(540, 280),
})

console:Log("> Loaded saved theme: agent", console.Theme.TextDim)
console:Log("> Winvhv loaded", console.Theme.TextDim)
console:Log("> Welcome " .. game.Players.LocalPlayer.Name, console.Theme.TextDim)
console:Log("> Type >help for commands", console.Theme.TextDim)

console:RegisterCommand("hello", "Say hello", function(args)
    console:Success("Hello, " .. (args[1] or game.Players.LocalPlayer.Name))
end)

console:RegisterCommand("speed", "Set walk speed: >speed 50", function(args)
    local n = tonumber(args[1])
    if not n then return console:Error("Invalid number") end
    local char = game.Players.LocalPlayer.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        char:FindFirstChildOfClass("Humanoid").WalkSpeed = n
        console:Success("WalkSpeed = " .. n)
    end
end)

console:RegisterCommand("notify", "Send Roblox notification: >notify hi", function(args)
    local msg = table.concat(args, " ")
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Winvhv",
        Text = msg ~= "" and msg or "Hello",
    })
    console:Success("Notification sent")
end)

console:RegisterCommand("clear", "Clear the console", function()
    for _, l in ipairs(console.Logs) do l:Destroy() end
    console.Logs = {}
end)
