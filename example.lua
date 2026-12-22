local TextChatService = game:GetService("TextChatService")

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/Argonwin/library.lua/main/library.lua"))()

local UI = Library:Init({
	Folder = "LockinSenseSettings",
	Name = "LockinSense",
	Title = "LockinSense",
	Tag = "[CONSOLE]",
	Subtitle = "console based of winhvh",
	Credit = "created by hxdwp",
	Theme = "agent",
	Keybind = Enum.KeyCode.RightControl,
})

task.defer(function()
	pcall(function()
		local chatWindow = TextChatService:FindFirstChild("ChatWindowConfiguration") or TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
		if chatWindow then chatWindow.Enabled = true end
	end)
	pcall(function()
		local conn = TextChatService.MessageReceived:Connect(function(msg)
			if UI.Unloaded then return end
			local src = msg.TextSource and msg.TextSource.Name or "System"
			UI:Log(string.format("[Chat] %s: %s", src, tostring(msg.Text)), "Glow")
		end)
		UI:RegisterConnection(conn)
	end)
end)

UI:RegisterCommand("ping", "Test console response", function(_, api)
	api:Log("pong", "Glow")
end)
