local LIB_URL = "https://raw.githubusercontent.com/Argonwin/library.lua/main/console.lua"
local Winvhv = loadstring(game:HttpGet(LIB_URL))()

local console = Winvhv:New({
    Title = "Winvhv",
    Version = "2we [MACRO]",
    Size = UDim2.fromOffset(540, 240),
})

console:Log("> Loaded saved theme: agent", console.Theme.TextDim)
console:Log("> Winvhv loaded", console.Theme.TextDim)
console:Log("> Welcome " .. game.Players.LocalPlayer.Name, console.Theme.TextDim)
console:Log("> Type >help for commands", console.Theme.TextDim)

console:RegisterCommand("hello", "Say hello", function(args, c)
    c:Success("Hello, " .. (args[1] or game.Players.LocalPlayer.Name))
end)

console:RegisterCommand("speed", "Set walk speed: >speed 50", function(args, c)
    local n = tonumber(args[1])
    if not n then return c:Error("Invalid number") end
    local char = game.Players.LocalPlayer.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        char:FindFirstChildOfClass("Humanoid").WalkSpeed = n
        c:Success("WalkSpeed = " .. n)
    end
end)

console:RegisterCommand("notify", "Send Roblox notification: >notify hi", function(args, c)
    local msg = table.concat(args, " ")
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Winvhv",
        Text = msg ~= "" and msg or "Hello",
    })
    c:Success("Notification sent")
end)

console:RegisterCommand("clear", "Clear the console", function(_, c)
    for _, l in ipairs(c.Logs) do l:Destroy() end
    c.Logs = {}
end)
