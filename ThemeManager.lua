local HttpService = game:GetService('HttpService')

local ThemeManager = {
	Folder = 'LockinSenseSettings',
	Library = nil,
	OnThemeApplied = nil,
	BuiltInThemes = {
		['Agent']      = { 1,  { FontColor = 'e8e4e4', MainColor = '140c0c', AccentColor = 'b93737', BackgroundColor = '100a0a', OutlineColor = '3a2222' } },
		['Obsidian']   = { 2,  { FontColor = 'e6e6ea', MainColor = '141418', AccentColor = '788ee1', BackgroundColor = '101013', OutlineColor = '303038' } },
		['Linoria']    = { 3,  { FontColor = 'ffffff', MainColor = '1c1c1c', AccentColor = '0055ff', BackgroundColor = '141414', OutlineColor = '323232' } },
		['Emerald']    = { 4,  { FontColor = 'e2eae6', MainColor = '0f1512', AccentColor = '3ab678', BackgroundColor = '0c110f', OutlineColor = '263a30' } },
		['Amethyst']   = { 5,  { FontColor = 'e8e2ee', MainColor = '14101a', AccentColor = '9e68e2', BackgroundColor = '100d15', OutlineColor = '362a44' } },
		['Amber']      = { 6,  { FontColor = 'ece6dc', MainColor = '17120d', AccentColor = 'd89836', BackgroundColor = '130f0b', OutlineColor = '3c3022' } },
		['Nord']       = { 7,  { FontColor = 'e4e8ee', MainColor = '171c23', AccentColor = '80b4c4', BackgroundColor = '13171d', OutlineColor = '343e4c' } },
		['Rose']       = { 8,  { FontColor = 'ece2e7', MainColor = '181014', AccentColor = 'd66288', BackgroundColor = '130d10', OutlineColor = '3e2833' } },
		['Cyber']      = { 9,  { FontColor = 'e2ecee', MainColor = '0f1419', AccentColor = '34c6d2', BackgroundColor = '0c1014', OutlineColor = '263a44' } },
		['Monochrome'] = { 10, { FontColor = 'eaeaea', MainColor = '141414', AccentColor = 'cdcdcd', BackgroundColor = '101010', OutlineColor = '363636' } },
		['Matcha']     = { 11, { FontColor = 'e6eae0', MainColor = '151711', AccentColor = '90b868', BackgroundColor = '11130e', OutlineColor = '343c2c' } },
		['Bloodmoon']  = { 12, { FontColor = 'ece0e2', MainColor = '120b0c', AccentColor = 'd42e42', BackgroundColor = '0e090a', OutlineColor = '441e24' } },
	},
}

local function resolveThemeKey(name)
	local target = string.lower(tostring(name or ''))
	for k in pairs(ThemeManager.BuiltInThemes) do
		if string.lower(k) == target then return k end
	end
	return nil
end

function ThemeManager:GetThemes()
	local out = {}
	for k in pairs(self.BuiltInThemes) do table.insert(out, string.lower(k)) end
	table.sort(out)
	return out
end

function ThemeManager:ApplyTheme(theme)
	local key = resolveThemeKey(theme) or theme
	local entry = self.BuiltInThemes[key]
	if not entry or not self.Library then return false end

	local scheme = entry[2]
	for idx, hex in pairs(scheme) do
		self.Library[idx] = Color3.fromHex(hex)
		if Options and Options[idx] and Options[idx].SetValueRGB then
			pcall(function() Options[idx]:SetValueRGB(Color3.fromHex(hex)) end)
		end
	end
	self.Library.AccentColorDark = self.Library:GetDarkerColor(self.Library.AccentColor)
	self.Library:UpdateColorsUsingRegistry()
	self.CurrentTheme = string.lower(key)

	if type(self.OnThemeApplied) == 'function' then
		pcall(self.OnThemeApplied, self.CurrentTheme, scheme)
	end
	return true
end

function ThemeManager:SaveDefault(theme)
	if not writefile then return end
	local key = resolveThemeKey(theme) or tostring(theme)
	pcall(writefile, self.Folder .. '/themes/default.txt', key)
end

function ThemeManager:LoadDefault()
	if isfile and readfile then
		local ok, content = pcall(readfile, self.Folder .. '/themes/default.txt')
		if ok and content and resolveThemeKey(content) then
			self:ApplyTheme(content)
			return
		end
	end
	self:ApplyTheme('Agent')
end

function ThemeManager:SetFolder(folder)
	self.Folder = folder
	self:BuildFolderTree()
end

function ThemeManager:BuildFolderTree()
	if not makefolder or not isfolder then return end
	for _, p in ipairs({ self.Folder, self.Folder .. '/themes', self.Folder .. '/settings' }) do
		if not isfolder(p) then pcall(makefolder, p) end
	end
end

function ThemeManager:SetLibrary(lib) self.Library = lib end

function ThemeManager:ApplyToTab(tab)
	assert(self.Library, 'Must set ThemeManager.Library first!')
	local gb = tab:AddLeftGroupbox('Themes')
	local names = {}
	for k in pairs(self.BuiltInThemes) do table.insert(names, k) end
	table.sort(names)

	gb:AddDropdown('ThemeManager_ThemeList', { Text = 'Theme list', Values = names, Default = 'Agent', Callback = function(v)
		self:ApplyTheme(v)
	end})
	gb:AddButton('Set as default', function()
		local v = Options.ThemeManager_ThemeList and Options.ThemeManager_ThemeList.Value or 'Agent'
		self:SaveDefault(v)
		self.Library:Notify('Saved default theme: ' .. tostring(v), 2)
	end)
end

ThemeManager:BuildFolderTree()
return ThemeManager
