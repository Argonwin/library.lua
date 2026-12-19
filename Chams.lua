local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local lp = Players.LocalPlayer

local rgb = Color3.fromRGB
local white = Color3.new(1, 1, 1)
local KEY_COLOR = rgb(255, 0, 255)

local PATTERNS = { Flow = 0, Galaxy = 1, Plasma = 2, Aurora = 3, Lava = 4, Matrix = 5, Grid = 6, Vapor = 7 }

local VERTEX = [[
struct VSOut { float4 pos : SV_POSITION; float2 uv : TEXCOORD0; };
VSOut main(uint id : SV_VertexID)
{
    VSOut o;
    o.uv = float2((id << 1) & 2, id & 2);
    o.pos = float4(o.uv * float2(2, -2) + float2(-1, 1), 0, 1);
    return o;
}]]

local PIXEL = [[
Texture2D Scene : register(t0);
SamplerState Linear : register(s0);
cbuffer Params : register(b0) { float time; float2 resolution; float2 mouse; };
cbuffer User : register(b1) {
    float3 colorA; float themeId; float3 colorB; float speed;
    float3 colorC; float scale; float3 keyColor; float tolerance;
    float fillAlpha; float intensity; float4 uiRect;
};

float hash21(float2 p) { p = frac(p * float2(123.34, 456.21)); p += dot(p, p + 45.32); return frac(p.x * p.y); }
float vnoise(float2 p) {
    float2 i = floor(p); float2 f = frac(p); f = f * f * (3.0 - 2.0 * f);
    return lerp(lerp(hash21(i), hash21(i + float2(1, 0)), f.x), lerp(hash21(i + float2(0, 1)), hash21(i + float2(1, 1)), f.x), f.y);
}
float fbm(float2 p) {
    float v = 0.0; float a = 0.5;
    [unroll] for (int i = 0; i < 4; i++) { v += a * vnoise(p); p = p * 2.03 + float2(1.7, 9.2); a *= 0.5; }
    return v;
}

float3 flowFx(float2 p, float t) {
    float2 q = float2(fbm(p + t * 0.3), fbm(p + float2(5.2, 1.3) - t * 0.2));
    float v = fbm(p + q * 3.0);
    return lerp(lerp(colorA, colorB, smoothstep(0.2, 0.8, v)), colorC, smoothstep(0.55, 0.9, q.x) * 0.5);
}
float3 galaxyFx(float2 p, float t) {
    float neb = fbm(p * 1.5 + t * 0.1);
    float3 col = lerp(colorA * 0.25, colorB, smoothstep(0.35, 0.8, neb));
    float2 g = p * 14.0 + float2(t * 0.4, 0);
    float h = hash21(floor(g));
    float star = step(0.93, h) * smoothstep(0.35, 0.0, length(frac(g) - 0.5));
    return col + colorC * star * (0.6 + 0.4 * sin(t * 4.0 + h * 40.0));
}
float3 plasmaFx(float2 p, float t) {
    float v = sin(p.x * 3.0 + t) + sin(p.y * 3.0 - t * 1.3) + sin((p.x + p.y) * 2.0 + t * 0.7);
    return lerp(colorA, colorB, smoothstep(0.1, 0.9, v * 0.25 + 0.5));
}
float3 auroraFx(float2 p, float t) {
    float w = fbm(float2(p.x * 1.5 + t * 0.2, t * 0.15));
    float band = pow(abs(sin(p.y * 2.0 + w * 6.0 - t * 0.5)), 3.0);
    float3 col = lerp(colorA, colorB, saturate(fbm(p + t * 0.1) * 1.6 - 0.3));
    return col * (0.35 + 0.9 * band) + colorC * pow(band, 6.0) * 0.3;
}
float3 lavaFx(float2 p, float t) {
    float v = fbm(p * 2.0 + float2(0, t * 0.6) + fbm(p * 3.0 - t * 0.2));
    float3 col = lerp(colorA * 0.3, colorA, smoothstep(0.25, 0.55, v));
    col = lerp(col, colorB, smoothstep(0.55, 0.75, v));
    return lerp(col, colorC, smoothstep(0.8, 0.95, v));
}
float3 matrixFx(float2 p, float t) {
    float2 g = p * float2(14.0, 10.0);
    float column = floor(g.x);
    float fall = frac(g.y / 18.0 - t * (0.3 + hash21(float2(column, 1.0)) * 0.5) + hash21(float2(column, 7.0)));
    float glyph = step(0.45, hash21(floor(g) + floor(t * 6.0)));
    float trail = pow(fall, 3.0);
    return colorA * 0.25 + colorB * trail * (0.4 + glyph) + colorC * step(0.96, fall) * glyph;
}
float3 gridFx(float2 p, float t) {
    float2 g = abs(frac(p * 4.0 + float2(0, t * 0.5)) - 0.5);
    float edge = smoothstep(0.42, 0.5, max(g.x, g.y));
    float sweep = pow(saturate(sin(p.y * 2.0 - t * 2.0)), 8.0);
    return lerp(colorA * 0.3, colorB, edge) + colorC * sweep * 0.6;
}
float3 vaporFx(float2 p, float t) {
    float v = 0.5 + 0.5 * sin(p.y * 1.8 + p.x * 0.6 + t * 0.8);
    float3 col = lerp(colorA, colorB, v);
    float scan = 0.8 + 0.2 * step(0.5, frac(p.y * 12.0 - t));
    return col * scan + colorC * pow(saturate(sin(p.x * 2.0 + p.y * 2.0 - t * 1.5)), 12.0) * 0.5;
}

float4 main(float4 pos : SV_POSITION, float2 uv : TEXCOORD0) : SV_TARGET {
    float3 scene = Scene.SampleLevel(Linear, uv, 0).rgb;
    float2 fp = uv * resolution;
    float inUI = step(uiRect.x, fp.x) * step(fp.x, uiRect.x + uiRect.z) * step(uiRect.y, fp.y) * step(fp.y, uiRect.y + uiRect.w);
    float m = (1.0 - smoothstep(tolerance * 0.5, tolerance, distance(scene, keyColor))) * (1.0 - inUI);
    if (m > 0.001) {
        float t = time * speed;
        float2 p = fp / (120.0 * scale);
        int id = (int)(themeId + 0.5);
        float3 fill;
        if (id == 0) fill = flowFx(p, t);
        else if (id == 1) fill = galaxyFx(p, t);
        else if (id == 2) fill = plasmaFx(p, t);
        else if (id == 3) fill = auroraFx(p, t);
        else if (id == 4) fill = lavaFx(p, t);
        else if (id == 5) fill = matrixFx(p, t);
        else if (id == 6) fill = gridFx(p, t);
        else fill = vaporFx(p, t);
        float3 behind = scene * (1.0 - m) + float3(0.04, 0.04, 0.06) * m;
        scene = lerp(behind, fill * intensity, m * fillAlpha);
    }
    return float4(saturate(scene), 1.0);
}]]

local Chams = {}
Chams.__index = Chams

local function theme(pattern, a, b, c)
    return { Pattern = pattern, A = a, B = b, C = c }
end

Chams.Themes = {
    Flow = theme("Flow", rgb(40, 90, 255), rgb(150, 220, 255), white),
    Galaxy = theme("Galaxy", rgb(80, 40, 190), rgb(220, 90, 230), white),
    Plasma = theme("Plasma", rgb(120, 180, 255), rgb(200, 230, 255), white),
    Aurora = theme("Aurora", rgb(40, 255, 170), rgb(120, 90, 255), white),
    Lava = theme("Lava", rgb(200, 30, 0), rgb(255, 140, 20), rgb(255, 235, 150)),
    Matrix = theme("Matrix", rgb(0, 70, 25), rgb(40, 255, 90), rgb(200, 255, 210)),
    Grid = theme("Grid", rgb(60, 80, 160), rgb(90, 230, 255), white),
    Vapor = theme("Vapor", rgb(255, 110, 200), rgb(80, 230, 255), white),
}

local DEFAULTS = {
    Theme = "Plasma",
    Speed = nil,
    Scale = nil,
    Opacity = nil,
    Brightness = nil,
    Outline = true,
    ThroughWalls = true,
    TeamCheck = false,
    Filter = nil,
    MaxDistance = math.huge,
    SelfChams = false,
    SelfMode = "Shader",
    Parent = nil,
    ArmorESP = true,
}

local ARMOR_KEYWORDS = { "armor", "vest", "kevlar", "plate", "helmet", "rig", "shield", "chestplate" }

local function isArmorInstance(inst)
    local name = string.lower(inst.Name)
    for _, kw in ipairs(ARMOR_KEYWORDS) do
        if string.find(name, kw, 1, true) then
            return true
        end
    end
    return false
end

local function detectArmor(player, char)
    local foundParts = {}
    local armorPct = nil

    -- Check DataFolder / BodyEffects / stats common in Da Hood & remakes
    for _, folderName in ipairs({ "DataFolder", "BodyEffects", "Stats", "Values" }) do
        local container = player:FindFirstChild(folderName) or char:FindFirstChild(folderName)
        if container then
            for _, d in ipairs(container:GetDescendants()) do
                if d:IsA("NumberValue") or d:IsA("IntValue") then
                    local ln = string.lower(d.Name)
                    if string.find(ln, "armor", 1, true) or string.find(ln, "defense", 1, true) or string.find(ln, "vest", 1, true) then
                        local v = tonumber(d.Value) or 0
                        if v > 0 then
                            armorPct = math.clamp(v > 100 and (v / 10) or v, 0, 100)
                        end
                    end
                end
            end
        end
    end

    -- Check character accessories / models / parts for armor gear
    for _, d in ipairs(char:GetDescendants()) do
        if isArmorInstance(d) then
            if d:IsA("BasePart") then
                table.insert(foundParts, d)
            elseif d:IsA("Model") or d:IsA("Accessory") then
                for _, p in ipairs(d:GetDescendants()) do
                    if p:IsA("BasePart") then
                        table.insert(foundParts, p)
                    end
                end
            end
        end
    end

    if armorPct == nil and #foundParts > 0 then
        armorPct = 100
    end

    return armorPct, foundParts
end

local function resolveTheme(value)
    local t = value
    if type(value) == "string" then
        t = Chams.Themes[value]
        assert(t, "unknown theme: " .. value)
    end
    assert(type(t) == "table" and t.A, "theme needs at least an A colour")
    local pattern = t.Pattern or "Plasma"
    assert(PATTERNS[pattern], "unknown pattern: " .. tostring(pattern))
    return {
        Pattern = pattern, A = t.A, B = t.B or t.A, C = t.C or white,
        Speed = t.Speed or 1, Scale = t.Scale or 1,
        Opacity = t.Opacity or 0.92, Brightness = t.Brightness or 1,
    }
end

function Chams.AddTheme(name, definition)
    resolveTheme(definition)
    Chams.Themes[name] = definition
end

function Chams.new(options)
    local self = setmetatable({}, Chams)
    self.Options = {}
    for k, v in pairs(DEFAULTS) do self.Options[k] = v end
    for k, v in pairs(options or {}) do self.Options[k] = v end
    self._theme = resolveTheme(self.Options.Theme)
    self._highlights = {}
    self._armorEsp = {}
    self._ffOriginal = {}
    self._uniforms = {}
    self._mask = { 0, 0, 0, 0 }
    self._enabled = false
    self._shaderReady = false
    self._clock = 0
    return self
end

function Chams:IsShaderActive()
    return self._shaderReady
end

function Chams:_value(key)
    return self.Options[key] or self._theme[key]
end

function Chams:_setUniform(name, value)
    if self._uniforms[name] == value then return end
    if pcall(function() self._shader:Set(name, value) end) then
        self._uniforms[name] = value
    end
end

function Chams:_push()
    if not self._shaderReady then return end
    local t = self._theme
    self:_setUniform("themeId", PATTERNS[t.Pattern])
    self:_setUniform("colorA", t.A)
    self:_setUniform("colorB", t.B)
    self:_setUniform("colorC", t.C)
    self:_setUniform("speed", self:_value("Speed"))
    self:_setUniform("scale", self:_value("Scale"))
    self:_setUniform("fillAlpha", self:_value("Opacity"))
    self:_setUniform("intensity", self:_value("Brightness"))
    self:_setUniform("keyColor", KEY_COLOR)
    self:_setUniform("tolerance", 0.2)
    self:_setUniform("uiRect", self._mask)
end

function Chams:_createShader()
    local ok, shader = pcall(function() return Drawing.new("Shader") end)
    if not ok or not shader then
        warn("[Chams] Drawing.Shader unavailable, using flat colours")
        return
    end
    self._shader = shader
    self._uniforms = {}
    task.spawn(function()
        local created, err = pcall(function()
            shader.Vertex = VERTEX
            shader.Pixel = PIXEL
            task.wait(0.3)
            if self._shader ~= shader then return end
            shader:Create()
        end)
        if self._shader ~= shader then return end
        if not created then
            warn("[Chams] shader failed: " .. tostring(err))
            self:_removeShader()
            return
        end
        self._shaderReady = true
        self:_push()
        self:Refresh()
    end)
end

function Chams:_removeShader()
    local shader = self._shader
    self._shader = nil
    self._shaderReady = false
    if shader and not pcall(function() shader:Remove() end) then
        pcall(function() shader:Destroy() end)
    end
end

function Chams:_shouldShow(player, char)
    local o = self.Options
    if player == lp then
        return o.SelfChams and o.SelfMode ~= "ForceField"
    end
    if o.TeamCheck and player.Team ~= nil and player.Team == lp.Team then return false end
    if o.Filter and not o.Filter(player) then return false end
    if o.MaxDistance < math.huge then
        local camera = Workspace.CurrentCamera
        local root = char:FindFirstChild("HumanoidRootPart")
        if not (camera and root) then return false end
        if (root.Position - camera.CFrame.Position).Magnitude > o.MaxDistance then return false end
    end
    return true
end

function Chams:_removeArmorEsp(player)
    local entry = self._armorEsp[player]
    if not entry then return end
    if entry.Billboard and entry.Billboard.Parent then pcall(function() entry.Billboard:Destroy() end) end
    if entry.Highlight and entry.Highlight.Parent then pcall(function() entry.Highlight:Destroy() end) end
    self._armorEsp[player] = nil
end

function Chams:_updateArmorEsp(player, char, show)
    if not self.Options.ArmorESP or not show or player == lp then
        self:_removeArmorEsp(player)
        return
    end
    local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    if not head then
        self:_removeArmorEsp(player)
        return
    end

    local armorPct, parts = detectArmor(player, char)
    if armorPct == nil and #parts == 0 then
        self:_removeArmorEsp(player)
        return
    end

    local entry = self._armorEsp[player]
    if not entry then
        local bb = Instance.new("BillboardGui")
        bb.Name = "Chams_ArmorESP"
        bb.Adornee = head
        bb.Size = UDim2.fromOffset(110, 18)
        bb.StudsOffset = Vector3.new(0, 3.1, 0)
        bb.AlwaysOnTop = true
        bb.Parent = self._folder

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.Code
        lbl.TextSize = 12
        lbl.TextStrokeTransparency = 0.25
        lbl.TextColor3 = rgb(120, 210, 255)
        lbl.Parent = bb

        entry = { Billboard = bb, Label = lbl, Highlight = nil }
        self._armorEsp[player] = entry
    end

    entry.Billboard.Adornee = head
    local pctText = armorPct and (tostring(math.floor(armorPct + 0.5)) .. "%") or "GEAR"
    entry.Label.Text = "ARMOR " .. pctText
    if armorPct then
        if armorPct >= 60 then
            entry.Label.TextColor3 = rgb(90, 220, 255)
        elseif armorPct >= 25 then
            entry.Label.TextColor3 = rgb(255, 200, 70)
        else
            entry.Label.TextColor3 = rgb(255, 95, 95)
        end
    else
        entry.Label.TextColor3 = rgb(180, 140, 255)
    end

    if #parts > 0 then
        if not entry.Highlight or not entry.Highlight.Parent then
            local hl = Instance.new("Highlight")
            hl.Name = "Chams_ArmorHL"
            hl.FillColor = rgb(60, 185, 255)
            hl.OutlineColor = rgb(210, 245, 255)
            hl.FillTransparency = 0.45
            hl.OutlineTransparency = 0.1
            hl.DepthMode = self.Options.ThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
            hl.Parent = self._folder
            entry.Highlight = hl
        end
        entry.Highlight.Adornee = parts[1].Parent and parts[1].Parent:IsA("Model") and parts[1].Parent or char
    elseif entry.Highlight then
        entry.Highlight:Destroy()
        entry.Highlight = nil
    end
end

function Chams:_remove(player)
    local h = self._highlights[player]
    if h then
        h:Destroy()
        self._highlights[player] = nil
    end
    self:_removeArmorEsp(player)
end

function Chams:_restoreForceField()
    for part, o in pairs(self._ffOriginal) do
        if part.Parent then
            part.Material, part.Color = o[1], o[2]
        end
        self._ffOriginal[part] = nil
    end
end

function Chams:_updateForceField()
    local o = self.Options
    local char = lp.Character
    if not (o.SelfChams and o.SelfMode == "ForceField" and char) then
        self:_restoreForceField()
        return
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
            if not self._ffOriginal[d] then
                self._ffOriginal[d] = { d.Material, d.Color }
            end
            d.Material = Enum.Material.ForceField
            d.Color = self._theme.A
        end
    end
end

function Chams:Refresh()
    if not self._enabled then return end
    local o, t = self.Options, self._theme
    local wave = (math.sin(self._clock * self:_value("Speed") * 2) + 1) / 2
    local flat = t.A:Lerp(t.B, wave)
    local depth = o.ThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded

    for _, player in ipairs(Players:GetPlayers()) do
        local char = player.Character
        local show = char and char.Parent and self:_shouldShow(player, char)
        if show then
            local h = self._highlights[player]
            if not h or not h.Parent then
                if h then h:Destroy() end
                h = Instance.new("Highlight")
                h.Parent = self._folder
                self._highlights[player] = h
            end
            local shaded = self._shaderReady and (player ~= lp or o.SelfMode == "Shader")
            h.Adornee = char
            h.DepthMode = depth
            h.FillColor = shaded and KEY_COLOR or flat
            h.FillTransparency = shaded and 0 or 1 - self:_value("Opacity") * 0.75
            h.OutlineColor = t.C
            h.OutlineTransparency = o.Outline and 0.3 or 1
            self:_updateArmorEsp(player, char, true)
        else
            self:_remove(player)
        end
    end

    self:_updateForceField()
end

function Chams:Enable()
    if self._enabled then return self end
    self._enabled = true

    self._folder = Instance.new("Folder")
    self._folder.Name = "Chams"
    self._folder.Parent = self.Options.Parent or Workspace

    local accumulated = 0
    self._heartbeat = RunService.Heartbeat:Connect(function(dt)
        self._clock = self._clock + dt
        accumulated = accumulated + dt
        if accumulated >= 1 / 30 then
            accumulated = 0
            self:Refresh()
        end
    end)
    self._removing = Players.PlayerRemoving:Connect(function(player)
        self:_remove(player)
    end)

    self:_createShader()
    self:Refresh()
    return self
end

function Chams:Disable()
    if not self._enabled then return self end
    self._enabled = false
    if self._heartbeat then self._heartbeat:Disconnect() end
    if self._removing then self._removing:Disconnect() end
    for player in pairs(self._highlights) do self:_remove(player) end
    for player in pairs(self._armorEsp) do self:_removeArmorEsp(player) end
    self:_restoreForceField()
    self:_removeShader()
    if self._folder and self._folder.Parent then self._folder:Destroy() end
    return self
end

function Chams:Toggle()
    if self._enabled then return self:Disable() end
    return self:Enable()
end

function Chams:SetTheme(value)
    self._theme = resolveTheme(value)
    self.Options.Theme = value
    self:_push()
    self:Refresh()
    return self
end

function Chams:Set(key, value)
    if key == "Theme" then return self:SetTheme(value) end
    self.Options[key] = value
    self:_push()
    self:Refresh()
    return self
end

function Chams:SetMask(x, y, width, height)
    self._mask = { x or 0, y or 0, width or 0, height or 0 }
    self:_push()
    return self
end

return Chams
