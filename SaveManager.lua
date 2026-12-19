local HttpService = game:GetService('HttpService')

local SaveManager = {
	Folder = 'LockinSenseSettings',
	Ignore = {},
	Library = nil,
	LastConfig = nil,
}

function SaveManager:SetLibrary(lib) self.Library = lib end
function SaveManager:SetIgnoreIndexes(list) for _, k in ipairs(list or {}) do self.Ignore[k] = true end end
function SaveManager:IgnoreThemeSettings()
	self:SetIgnoreIndexes({ 'BackgroundColor', 'MainColor', 'AccentColor', 'OutlineColor', 'FontColor', 'ThemeManager_ThemeList' })
end

function SaveManager:BuildFolderTree()
	if not makefolder or not isfolder then return end
	for _, p in ipairs({ self.Folder, self.Folder .. '/configs' }) do
		if not isfolder(p) then pcall(makefolder, p) end
	end
end

function SaveManager:SetFolder(folder)
	self.Folder = folder
	self:BuildFolderTree()
end

function SaveManager:RefreshConfigList()
	local out = {}
	if not isfolder or not listfiles then return out end
	local ok, files = pcall(listfiles, self.Folder .. '/configs')
	if not ok or type(files) ~= 'table' then return out end
	for _, f in ipairs(files) do
		local name = f:match('([^/\\]+)%.json$')
		if name then table.insert(out, name) end
	end
	return out
end

function SaveManager:Save(name)
	if not name or name:gsub('%s+', '') == '' then return false, 'empty config name' end
	if not writefile then return false, 'executor missing writefile' end
	self:BuildFolderTree()

	local data = { toggles = {}, options = {} }
	for idx, t in pairs(Toggles or {}) do
		if not self.Ignore[idx] then data.toggles[idx] = t.Value end
	end
	for idx, o in pairs(Options or {}) do
		if not self.Ignore[idx] and o.Type ~= 'ColorPicker' then
			data.options[idx] = o.Value
		end
	end

	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
	if not ok then return false, 'encode error' end
	writefile(self.Folder .. '/configs/' .. name .. '.json', encoded)
	self.LastConfig = name
	return true
end

function SaveManager:Load(name)
	if not name or name:gsub('%s+', '') == '' then return false, 'empty config name' end
	if not isfile or not readfile then return false, 'executor missing file APIs' end
	local path = self.Folder .. '/configs/' .. name .. '.json'
	if not isfile(path) then return false, 'config not found' end

	local ok, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	if not ok or type(decoded) ~= 'table' then return false, 'decode error' end

	for idx, val in pairs(decoded.toggles or {}) do
		if Toggles[idx] and Toggles[idx].SetValue then pcall(Toggles[idx].SetValue, Toggles[idx], val) end
	end
	for idx, val in pairs(decoded.options or {}) do
		if Options[idx] and Options[idx].SetValue then pcall(Options[idx].SetValue, Options[idx], val) end
	end
	self.LastConfig = name
	return true
end

function SaveManager:Delete(name)
	if not name or name:gsub('%s+', '') == '' then return false, 'empty config name' end
	if not isfile or not delfile then return false, 'executor missing delfile' end
	local path = self.Folder .. '/configs/' .. name .. '.json'
	if not isfile(path) then return false, 'config not found' end
	local ok, err = pcall(delfile, path)
	if not ok then return false, tostring(err) end
	if self.LastConfig == name then self.LastConfig = nil end
	return true
end

function SaveManager:BuildConfigSection(tab)
	assert(self.Library, 'Must set SaveManager.Library')
	local gb = tab:AddRightGroupbox('Configuration')
	gb:AddInput('SaveManager_ConfigName', { Text = 'Config name', Placeholder = 'default' })
	gb:AddDropdown('SaveManager_ConfigList', { Text = 'Config list', Values = self:RefreshConfigList(), AllowNull = true })
	gb:AddButton('Save config', function()
		local name = Options.SaveManager_ConfigName and Options.SaveManager_ConfigName.Value or 'default'
		local ok, err = self:Save(name)
		self.Library:Notify(ok and ('Saved ' .. name) or ('Save failed: ' .. tostring(err)), 2)
		if Options.SaveManager_ConfigList then Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList()) end
	end)
	gb:AddButton('Load config', function()
		local name = Options.SaveManager_ConfigList and Options.SaveManager_ConfigList.Value
		local ok, err = self:Load(name)
		self.Library:Notify(ok and ('Loaded ' .. tostring(name)) or ('Load failed: ' .. tostring(err)), 2)
	end)
	gb:AddButton('Delete config', function()
		local name = Options.SaveManager_ConfigList and Options.SaveManager_ConfigList.Value
		local ok, err = self:Delete(name)
		self.Library:Notify(ok and ('Deleted ' .. tostring(name)) or ('Delete failed: ' .. tostring(err)), 2)
		if Options.SaveManager_ConfigList then Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList()) end
	end)
end

SaveManager:BuildFolderTree()
return SaveManager
