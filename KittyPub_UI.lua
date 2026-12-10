local Library = {}

local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local ConfigFileName = "NIER_Config.json"
local EnableSave = true

local Flags = {}
local ThemeSettings = {}

local WHITE = Color3.new(1, 1, 1)

local function getExecutorFunction(name)
    local ok, value = pcall(function()
        return _G and _G[name] or nil
    end)
    if ok and type(value) == "function" then
        return value
    end

    ok, value = pcall(function()
        return getfenv and getfenv(0)[name] or nil
    end)
    if ok and type(value) == "function" then
        return value
    end
    return nil
end

local function fileApiReady()
    return getExecutorFunction("writefile") ~= nil
    and getExecutorFunction("readfile") ~= nil
    and getExecutorFunction("isfile") ~= nil
end

local function SaveConfig(frame)
    if not EnableSave or not frame or not fileApiReady() then
        return
    end
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
    local pos = frame.AbsolutePosition
    local baseSize = frame.Size
    local absoluteSize = frame.AbsoluteSize

    local data = {
        Width = baseSize.X.Scale == 0 and baseSize.X.Offset or absoluteSize.X,
        Height = baseSize.Y.Scale == 0 and baseSize.Y.Offset or absoluteSize.Y,
    }
if pos.X < 0 or pos.Y < 0 or pos.X + absoluteSize.X > viewport.X or pos.Y + absoluteSize.Y > viewport.Y then
    data.PosScaleX, data.PosScaleY = 0.5, 0.5
    data.PosX = -(baseSize.X.Offset / 2)
    data.PosY = -(baseSize.Y.Offset / 2)
else

    data.PosScaleX, data.PosScaleY = frame.Position.X.Scale, frame.Position.Y.Scale
    data.PosX, data.PosY = frame.Position.X.Offset, frame.Position.Y.Offset
end

data.Flags = {}
for name, flag in pairs(Flags) do
    data.Flags[name] = flag.Value
end
data.Theme = ThemeSettings

local ok, json = pcall(function()
    return HttpService:JSONEncode(data)
end)
if ok then
    local write = getExecutorFunction("writefile")
    if write then
        pcall(write, ConfigFileName, json)
    end
end
end

local function LoadConfig()
    if not EnableSave or not fileApiReady() then
        return
    end
    local isFile = getExecutorFunction("isfile")
    local read = getExecutorFunction("readfile")
    if not isFile or not read then
        return
    end
    local existsOk, exists = pcall(isFile, ConfigFileName)
    if not existsOk or not exists then
        return
    end
    local ok, content = pcall(read, ConfigFileName)
    if not ok or not content then
        return
    end
    local ok2, data = pcall(function()
        return HttpService:JSONDecode(content)
    end)
    if ok2 and type(data) == "table" and data.Width and data.Height then
        local size = UDim2.fromOffset(data.Width, data.Height)
        local pos
        if data.PosX ~= nil and data.PosY ~= nil then
            pos = UDim2.new(
            tonumber(data.PosScaleX) or 0,
            tonumber(data.PosX) or 0,
            tonumber(data.PosScaleY) or 0,
            tonumber(data.PosY) or 0
            )
        end
        return size, pos, data.Flags, data.Theme
    end
end

local Icons = {}
local NIER_ICON_URL = "https://github.com/PMLOLHUB/assets-library-/raw/refs/heads/main/Icon"

do
    local okSource, source = pcall(function()
        return game:HttpGet(NIER_ICON_URL)
    end)

    if okSource and type(source) == "string" and source ~= "" then
        local compiler = getExecutorFunction("loadstring")
        if not compiler then
            local ok, value = pcall(function() return loadstring end)
            if ok and type(value) == "function" then
                compiler = value
            end
        end

        if compiler then
            local okChunk, chunk = pcall(compiler, source)
            if okChunk and type(chunk) == "function" then
                local okIcons, remoteIcons = pcall(chunk)
                if okIcons and type(remoteIcons) == "table" then
                    Icons = remoteIcons
                end
            end
        end
    end
end

Library.Icons = Icons

local function resolveIcon(name)
    if type(name) ~= "string" or name == "" then
        return nil
    end
    if string.find(name, "rbxassetid://", 1, true) then
        return name
    end
    return Icons[name]
end

local Translations = {
    en = {
        PresetHeader = "Preset Themes",
        PresetLabel = "Choose a Preset Theme",
        TransparencyLabel = "Transparency (%)",
        OverallScaleLabel = "Overall UI Scale (%)",
        ToggleButtonScaleLabel = "Toggle Button Size (%)",
        ToggleKeyLabel = "Toggle Key",
        PressKey = "Press a key... (Esc = cancel)",
        MobileStyleLabel = "ui Button",
        SoundVolumeLabel = "Sound Volume (%)",
        PageAnimationLabel = "Page Transition",
        OpenCloseAnimationLabel = "Window",
    },
th = {
    PresetHeader = "ธีมสำเร็จรูป",
    PresetLabel = "เลือกธีมสำเร็จรูป",
    TransparencyLabel = "ความโปร่งแสง (%)",
    OverallScaleLabel = "ขนาด UI โดยรวม (%)",
    ToggleButtonScaleLabel = "ขนาดปุ่มเปิด/ปิด (%)",
    ToggleKeyLabel = "ปุ่มเปิด/ปิด",
    PressKey = "กดปุ่มบนคีย์บอร์ด... (Esc = ยกเลิก)",
    MobileStyleLabel = "รูปแบบปุ่มเปิด/ปิด (มือถือ)",
    SoundVolumeLabel = "ระดับเสียง (%)",
    PageAnimationLabel = "สไตล์แอนิเมชันเปลี่ยนหน้า",
    OpenCloseAnimationLabel = "สไตล์แอนิเมชันเปิด / ปิด UI",
},
}

local Presets = {
    Paper = { Paper = { 204, 198, 174 }, Row = { 172, 166, 149 }, Input = { 226, 220, 198 }, Accent = { 54, 50, 44 }, Ink = { 72, 66, 52 }, Cream = { 252, 248, 220 }, Line = { 158, 152, 129 }, Team = { 120, 110, 80 } },
    Dusk = { Paper = { 196, 184, 170 }, Row = { 172, 158, 144 }, Input = { 228, 216, 204 }, Accent = { 70, 52, 58 }, Ink = { 70, 54, 56 }, Cream = { 244, 232, 222 }, Line = { 150, 134, 124 }, Team = { 150, 90, 100 } },
    Moss = { Paper = { 198, 202, 176 }, Row = { 172, 178, 148 }, Input = { 224, 230, 200 }, Accent = { 46, 60, 44 }, Ink = { 52, 64, 48 }, Cream = { 236, 242, 218 }, Line = { 146, 154, 124 }, Team = { 90, 130, 80 } },
    Gold = { Paper = { 222, 205, 158 }, Row = { 204, 181, 123 }, Input = { 244, 232, 194 }, Accent = { 132, 91, 20 }, Ink = { 86, 62, 24 }, Cream = { 255, 247, 215 }, Line = { 184, 151, 79 }, Team = { 218, 165, 32 } },
    Sakura = { Paper = { 236, 208, 212 }, Row = { 214, 184, 190 }, Input = { 248, 230, 232 }, Accent = { 92, 52, 62 }, Ink = { 96, 56, 66 }, Cream = { 255, 244, 244 }, Line = { 190, 150, 158 }, Team = { 200, 100, 120 } },
    Lavender = { Paper = { 212, 204, 230 }, Row = { 184, 174, 210 }, Input = { 234, 228, 246 }, Accent = { 58, 46, 90 }, Ink = { 66, 54, 98 }, Cream = { 248, 244, 255 }, Line = { 164, 152, 194 }, Team = { 130, 100, 190 } },
    Graphite = { Paper = { 36, 38, 42 }, Row = { 52, 55, 60 }, Input = { 24, 25, 28 }, Accent = { 206, 116, 40 }, Ink = { 236, 238, 242 }, Cream = { 250, 250, 252 }, Line = { 76, 80, 88 }, Team = { 240, 150, 60 } },
    Forest = { Paper = { 16, 32, 22 }, Row = { 26, 52, 36 }, Input = { 10, 21, 14 }, Accent = { 46, 140, 78 }, Ink = { 226, 246, 230 }, Cream = { 242, 255, 244 }, Line = { 50, 92, 64 }, Team = { 120, 220, 130 } },
    Matrix = { Paper = { 6, 14, 8 }, Row = { 12, 30, 16 }, Input = { 3, 8, 4 }, Accent = { 0, 150, 52 }, Ink = { 150, 255, 170 }, Cream = { 214, 255, 224 }, Line = { 20, 84, 36 }, Team = { 0, 255, 90 } },
    Twilight = { Paper = { 30, 16, 36 }, Row = { 50, 28, 60 }, Input = { 19, 10, 23 }, Accent = { 190, 84, 146 }, Ink = { 250, 230, 246 }, Cream = { 255, 242, 252 }, Line = { 104, 56, 112 }, Team = { 255, 150, 200 } },
    Cyberpunk = { Paper = { 16, 12, 28 }, Row = { 32, 20, 52 }, Input = { 9, 7, 18 }, Accent = { 210, 30, 140 }, Ink = { 236, 226, 255 }, Cream = { 250, 240, 255 }, Line = { 84, 40, 116 }, Team = { 255, 222, 40 } },
    Sunset = { Paper = { 34, 18, 32 }, Row = { 58, 30, 48 }, Input = { 22, 11, 20 }, Accent = { 220, 92, 78 }, Ink = { 255, 230, 220 }, Cream = { 255, 240, 230 }, Line = { 110, 56, 84 }, Team = { 255, 170, 90 } },
    Ember = { Paper = { 26, 18, 16 }, Row = { 48, 30, 26 }, Input = { 16, 10, 9 }, Accent = { 206, 84, 32 }, Ink = { 252, 232, 220 }, Cream = { 255, 244, 234 }, Line = { 96, 56, 46 }, Team = { 255, 140, 60 } },
    Obsidian = { Paper = { 18, 18, 20 }, Row = { 32, 32, 36 }, Input = { 10, 10, 12 }, Accent = { 150, 150, 162 }, Ink = { 235, 235, 240 }, Cream = { 250, 250, 252 }, Line = { 62, 62, 70 }, Team = { 230, 230, 236 } },
    Noir = { Paper = { 12, 12, 12 }, Row = { 26, 24, 22 }, Input = { 6, 6, 6 }, Accent = { 176, 138, 54 }, Ink = { 240, 232, 214 }, Cream = { 252, 246, 232 }, Line = { 70, 62, 48 }, Team = { 222, 184, 80 } },
    Olive = { Paper = { 24, 26, 14 }, Row = { 42, 46, 24 }, Input = { 15, 17, 8 }, Accent = { 112, 126, 36 }, Ink = { 240, 244, 220 }, Cream = { 252, 255, 236 }, Line = { 80, 88, 44 }, Team = { 186, 204, 70 } },
    Wine = { Paper = { 32, 12, 24 }, Row = { 56, 22, 42 }, Input = { 20, 7, 15 }, Accent = { 150, 32, 80 }, Ink = { 250, 226, 236 }, Cream = { 255, 240, 246 }, Line = { 100, 42, 72 }, Team = { 230, 90, 140 } },
    Crimson = { Paper = { 28, 14, 18 }, Row = { 50, 24, 30 }, Input = { 18, 8, 11 }, Accent = { 190, 36, 60 }, Ink = { 250, 228, 230 }, Cream = { 255, 242, 242 }, Line = { 104, 44, 54 }, Team = { 255, 90, 110 } },
    Amethyst = { Paper = { 26, 18, 40 }, Row = { 44, 32, 68 }, Input = { 16, 11, 26 }, Accent = { 140, 90, 220 }, Ink = { 240, 230, 255 }, Cream = { 248, 242, 255 }, Line = { 88, 66, 128 }, Team = { 190, 140, 255 } },
    Mocha = { Paper = { 30, 22, 18 }, Row = { 52, 38, 30 }, Input = { 19, 13, 10 }, Accent = { 168, 118, 72 }, Ink = { 250, 236, 220 }, Cream = { 255, 246, 232 }, Line = { 96, 72, 54 }, Team = { 222, 170, 110 } },
    Christmas = { Paper = { 24, 52, 38 }, Row = { 36, 72, 54 }, Input = { 15, 36, 27 }, Accent = { 214, 40, 48 }, Ink = { 244, 248, 238 }, Cream = { 255, 250, 238 }, Line = { 74, 118, 92 }, Team = { 255, 214, 92 } },
    Halloween = { Paper = { 28, 20, 32 }, Row = { 48, 30, 48 }, Input = { 18, 13, 23 }, Accent = { 255, 112, 28 }, Ink = { 245, 221, 255 }, Cream = { 255, 239, 214 }, Line = { 112, 62, 102 }, Team = { 173, 255, 66 } },
}
-- Ordered by tone: light themes, then dark themes grouped by hue, special themes last.
local PresetOrder = { "Paper", "Gold", "Dusk", "Sakura", "Lavender", "Moss", "Obsidian", "Graphite", "Noir", "Forest", "Olive", "Matrix", "Twilight", "Amethyst", "Cyberpunk", "Wine", "Crimson", "Sunset", "Ember", "Mocha", "Halloween", "Christmas" }
Library.Presets = Presets

local FontPresets = {}
for _, fontEnum in ipairs(Enum.Font:GetEnumItems()) do
    local name = fontEnum.Name
    local okBold, boldEnum = pcall(function()
        return Enum.Font[name .. "Bold"]
    end)
    FontPresets[name] = { Regular = fontEnum, Bold = (okBold and boldEnum) or fontEnum }
end

local function new(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then
        inst.Parent = parent
    end

    if Library._onNew then
        Library._onNew(inst, class, props)
    end
    return inst
end

local function tw(inst, dur, props)
    if not dur or dur <= 0 then
        for k, v in pairs(props) do
            inst[k] = v
        end
        return
    end
    TweenService:Create(inst, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function c3(t)
    return Color3.fromRGB(t[1], t[2], t[3])
end

local function arr(c)
    return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end

local function isPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function joinList(list)
    local t = {}
    for i, v in ipairs(list) do
        t[i] = tostring(v)
    end
    return table.concat(t, ", ")
end

local function toHex(c)
    local function b(n)
        return string.format("%02X", math.clamp(math.floor(n * 255 + 0.5), 0, 255))
    end
    return "#" .. b(c.R) .. b(c.G) .. b(c.B)
end

function Library:CreateWindow(WindowName, Config)
    Config = Config or {}

    local ToggleConfig = Config.ToggleConfig or {}
    -- Kitty Pub: immagine del pulsante flottante
    ToggleConfig.Image = "rbxassetid://8721983844"
    local isFirstTab = true

    local connections = {}
    local function connect(signal, fn)
        local c = signal:Connect(fn)
        table.insert(connections, c)
        return c
    end

    local Theme = {}
    local function loadPreset(p)
        for token, v in pairs(p) do
            Theme[token] = c3(v)
        end
    end
    loadPreset(Presets.Paper)
    if type(Config.Theme) == "string" and Presets[Config.Theme] then
        loadPreset(Presets[Config.Theme])
    end
    local function cfgColor(key, token)
        if typeof(Config[key]) == "Color3" then
            Theme[token] = Config[key]
        end
    end
    cfgColor("BackgroundColor", "Paper")
    cfgColor("ElementColor", "Row")
    cfgColor("ButtonColor", "Row")
    cfgColor("InputColor", "Input")
    cfgColor("ThemeColor", "Accent")
    cfgColor("CategoryColor", "Accent")
    cfgColor("TextColor", "Ink")
    cfgColor("TeamColor", "Team")

    local GTrans = math.clamp(Config.ElementTransparency or 0.08, 0, 0.9)
    local FontScale = Config.FontScale or 1
    local OverallScalePercent = math.clamp(tonumber(Config.OverallScale) or 100, 70, 130)
    local ToggleButtonScalePercent = math.clamp(tonumber(Config.ToggleButtonScale) or 100, 50, 180)
    local mainUIScale, stripUIScale, toggleUIScale
    local FontFamily = (Config.FontFamily and FontPresets[Config.FontFamily]) and Config.FontFamily or "Gotham"
    local Language = "en"
    local cfgLang = Config.Language and string.lower(tostring(Config.Language))
    if cfgLang == "th" or cfgLang == "thai" then
        Language = "th"
    end
    local StripAnim = Config.StripAnimation ~= false

    local PageAnimationOrder = { "Pop", "Cascade", "Glitch", "Slide Left" }
    local OpenCloseAnimationOrder = { "Classic", "Shutter", "Pinstripe", "Crosscut" }

    local function containsOption(options, value)
        for _, option in ipairs(options) do
            if option == value then return true end
        end
        return false
    end
    local PageAnimation = "Pop"
    local OpenCloseAnimation = "Classic"
    StripAnim = true
    local CurrentPreset = (type(Config.Theme) == "string" and Presets[Config.Theme]) and Config.Theme or "Paper"
    local BorderEnabled = Config.BorderEnabled ~= false
    local BgImage = Config.BackgroundImage or ""
    local BgImageTransparency = Config.BackgroundImageTransparency or 0.5
    local BgImageEnabled = BgImage ~= ""
    if Config.BackgroundImageEnabled ~= nil then
        BgImageEnabled = Config.BackgroundImageEnabled
    end

    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local MobileStyleOrder = { "Classic", "Circle", "Diamond", "Pill", "Bracket" }
    local function validStyle(name)
        for _, n in ipairs(MobileStyleOrder) do
            if n == name then return true end
        end
        return false
    end
    local MobileStyle = validStyle(Config.MobileButtonStyle) and Config.MobileButtonStyle or "Classic"

    local toggleKey = Config.ToggleKey
    if toggleKey == nil then
        toggleKey = Enum.KeyCode.RightShift
    end
    local listeningKey = false

    local savedSize, savedPos, savedFlags, savedTheme = LoadConfig()
    if type(savedTheme) == "table" then
        if validStyle(savedTheme.MobileStyle) then MobileStyle = savedTheme.MobileStyle end
        if type(savedTheme.PresetName) == "string" and Presets[savedTheme.PresetName] then CurrentPreset = savedTheme.PresetName end
        if containsOption(PageAnimationOrder, savedTheme.PageAnimation) then PageAnimation = savedTheme.PageAnimation end
        if containsOption(OpenCloseAnimationOrder, savedTheme.OpenCloseAnimation) then OpenCloseAnimation = savedTheme.OpenCloseAnimation end
        StripAnim = true
        if toggleKey ~= false and type(savedTheme.ToggleKey) == "string" then
            local okK, keyEnum = pcall(function()
                return Enum.KeyCode[savedTheme.ToggleKey]
            end)
            if okK and keyEnum then toggleKey = keyEnum end
        end
        if type(savedTheme.Colors) == "table" then
            for token, v in pairs(savedTheme.Colors) do
                if Theme[token] and type(v) == "table" and v[3] then
                    Theme[token] = c3(v)
                end
            end
        end
        if savedTheme.Transparency ~= nil then GTrans = savedTheme.Transparency end
        if savedTheme.FontScale ~= nil then FontScale = savedTheme.FontScale end
        if savedTheme.OverallScalePercent ~= nil then
            OverallScalePercent = math.clamp(tonumber(savedTheme.OverallScalePercent) or 100, 70, 130)
        end
        if savedTheme.ToggleButtonScalePercent ~= nil then
            ToggleButtonScalePercent = math.clamp(tonumber(savedTheme.ToggleButtonScalePercent) or 100, 50, 180)
        end
        if savedTheme.FontFamily and FontPresets[savedTheme.FontFamily] then FontFamily = savedTheme.FontFamily end
        if savedTheme.Language == "th" or savedTheme.Language == "en" then Language = savedTheme.Language end
        if savedTheme.BorderEnabled ~= nil then BorderEnabled = savedTheme.BorderEnabled end
        if savedTheme.BackgroundImage ~= nil then BgImage = savedTheme.BackgroundImage end
        if savedTheme.BackgroundImageTransparency ~= nil then BgImageTransparency = savedTheme.BackgroundImageTransparency end
        if savedTheme.BackgroundImageEnabled ~= nil then BgImageEnabled = savedTheme.BackgroundImageEnabled end
        if savedTheme.SoundVolume ~= nil then
            Library.SoundVolume = math.clamp(tonumber(savedTheme.SoundVolume) or 1, 0, 1)
        end
    end
    local SavedFlags = savedFlags or {}

    local themed, lookers, glass = {}, {}, {}

    local function resolve(spec)
        if type(spec) == "function" then
            return spec(Theme)
        end
        return Theme[spec]
    end
    local function bind(inst, prop, spec)
        inst[prop] = resolve(spec)
        table.insert(themed, { inst, prop, spec })
        return inst
    end
    local function refreshTheme()
        for i = #themed, 1, -1 do
            local e = themed[i]
            if e[1].Parent == nil then
                table.remove(themed, i)
            else
                e[1][e[2]] = resolve(e[3])
            end
        end
        for i = #lookers, 1, -1 do
            local l = lookers[i]
            if l.row.Parent == nil then
                table.remove(lookers, i)
            else
                l.fn(false)
            end
        end
    end

    local function applyFont(inst, size, bold)
        local preset = FontPresets[FontFamily] or FontPresets.Gotham
        inst.Font = bold and preset.Bold or preset.Regular
        inst.TextSize = math.floor(size * FontScale + 0.5)
    end
    local function bindFont(inst, size, bold)
        applyFont(inst, size, bold)
    end

    local function bindGlass(inst)
        inst.BackgroundTransparency = GTrans
        table.insert(glass, inst)
    end
    local function setGlass(t)
        GTrans = math.clamp(t, 0, 0.9)
        for i = #glass, 1, -1 do
            if glass[i].Parent == nil then
                table.remove(glass, i)
            else
                glass[i].BackgroundTransparency = GTrans
            end
        end
    end

    local function inputColor(t)
        return t.Input
    end
    local function listColor(t)
        return t.Row:Lerp(t.Paper, 0.5)
    end
    local function dimInk(t)
        return t.Ink:Lerp(t.Paper, 0.45)
    end

    local gui = new("ScreenGui", {
        Name = "NIER_UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = Config.DisplayOrder or 999,
    })

do
    local placed = false
    local getHiddenUI = getExecutorFunction("gethui")
    if getHiddenUI then
        local ok, hiddenUI = pcall(getHiddenUI)
        if ok and hiddenUI then
            placed = pcall(function()
                gui.Parent = hiddenUI
            end) and gui.Parent ~= nil
        end
    end

    if not placed then
        local ok, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)
        if ok and coreGui then
            placed = pcall(function()
                gui.Parent = coreGui
            end) and gui.Parent ~= nil
        end
    end

    if not placed then
        local ok, playerGui = pcall(function()
            return LocalPlayer and (LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10))
        end)
        if ok and playerGui then
            placed = pcall(function()
                gui.Parent = playerGui
            end) and gui.Parent ~= nil
        end
    end

    if not placed then
        error("[NierLibrary] Unable to parent ScreenGui. This executor may restrict GUI access.")
    end
end

local camera = workspace.CurrentCamera
local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
local startSize = savedSize or UDim2.fromOffset(math.min(580, math.floor(vp.X * 0.94)), math.min(330, math.floor(vp.Y * 0.8)))
local startPos = savedPos or UDim2.new(0.5, -startSize.X.Offset / 2, 0.5, -startSize.Y.Offset / 2)

local main = new("Frame", {
    Name = "MainFrame",
    Size = startSize,
    Position = startPos,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
}, gui)
mainUIScale = new("UIScale", { Scale = OverallScalePercent / 100 }, main)
bind(main, "BackgroundColor3", "Paper")
bindGlass(main)
local mainStroke = new("UIStroke", { Thickness = 1, Enabled = BorderEnabled }, main)
bind(mainStroke, "Color", "Line")

local bgImageLabel = new("ImageLabel", {
    Name = "CustomBackgroundImage",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 0,
    Image = BgImage,
    ImageTransparency = BgImageTransparency,
    ScaleType = Enum.ScaleType.Crop,
    Visible = BgImageEnabled and BgImage ~= "",
}, main)
local function UpdateBackgroundImage(id)
    BgImage = id or ""
    bgImageLabel.Image = BgImage
    bgImageLabel.Visible = BgImageEnabled and BgImage ~= ""
end
local function UpdateBackgroundImageTransparency(t)
    BgImageTransparency = t
    bgImageLabel.ImageTransparency = t
end
local function UpdateBackgroundImageEnabled(state)
    BgImageEnabled = state
    bgImageLabel.Visible = BgImageEnabled and BgImage ~= ""
end

local function persistTheme()
    local colors = {}
    for token, col in pairs(Theme) do
        colors[token] = arr(col)
    end
    ThemeSettings.Colors = colors
    ThemeSettings.PresetName = CurrentPreset
    ThemeSettings.PageAnimation = PageAnimation
    ThemeSettings.OpenCloseAnimation = OpenCloseAnimation
    ThemeSettings.Transparency = GTrans
    ThemeSettings.FontFamily = FontFamily
    ThemeSettings.FontScale = FontScale
    ThemeSettings.Language = Language
    ThemeSettings.StripAnimation = StripAnim
    ThemeSettings.BorderEnabled = BorderEnabled
    ThemeSettings.BackgroundImage = BgImage
    ThemeSettings.BackgroundImageTransparency = BgImageTransparency
    ThemeSettings.BackgroundImageEnabled = BgImageEnabled
    ThemeSettings.MobileStyle = MobileStyle
    ThemeSettings.ToggleKey = toggleKey and toggleKey.Name or nil
    ThemeSettings.OverallScalePercent = OverallScalePercent
    ThemeSettings.ToggleButtonScalePercent = ToggleButtonScalePercent
    ThemeSettings.SoundVolume = Library.SoundVolume
end
persistTheme()
local function save()
    persistTheme()
    SaveConfig(main)
end

local function makeDraggable(handle, target, onEnd, scaleProvider)
    target = target or handle
    local dragging, dragStart, startP, moved = false, nil, nil, false
    connect(handle.InputBegan, function(input)
        if isPointer(input) then
            dragging, moved = true, false
            dragStart, startP = input.Position, target.Position
            local c
            c = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    c:Disconnect()
                    if onEnd and moved then
                        onEnd()
                    end
                end
            end)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and isMove(input) then
            local d = input.Position - dragStart
            if d.Magnitude > 4 then
                moved = true
            end
            local scaleFactor = scaleProvider and scaleProvider() or 1
            scaleFactor = math.max(tonumber(scaleFactor) or 1, 0.01)
            local dx, dy = d.X / scaleFactor, d.Y / scaleFactor
            target.Position = UDim2.new(startP.X.Scale, startP.X.Offset + dx, startP.Y.Scale, startP.Y.Offset + dy)
        end
    end)
    return function()
        return moved
    end
end

local function makeDrag(obj, update, onEnd)
    local dragging = false
    connect(obj.InputBegan, function(input)
        if isPointer(input) then
            dragging = true
            update(input)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and isMove(input) then
            update(input)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if dragging and isPointer(input) then
            dragging = false
            if onEnd then
                onEnd()
            end
        end
    end)
end

local TITLE_H = 22
local STRIP_H = 9
local SIDE_W = 0.29
local BODY_TOP = TITLE_H + STRIP_H

local top = new("Frame", { Name = "TopBar", Size = UDim2.new(1, 0, 0, TITLE_H), BorderSizePixel = 0, ZIndex = 3 }, main)
bind(top, "BackgroundColor3", function(t)
    return t.Accent:Lerp(t.Cream, 0.07)
end)

local titleX = 24
if Config.Logo and Config.Logo ~= "" then
    new("ImageLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 6, 0.5, -7),
        Size = UDim2.fromOffset(14, 14),
        Image = Config.Logo,
        ZIndex = 4,
    }, top)
titleX = 26
else
    local dia = new("Frame", {
        Position = UDim2.new(0, 8, 0.5, -4),
        Size = UDim2.fromOffset(8, 8),
        Rotation = 45,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, top)
bind(dia, "BackgroundColor3", "Cream")
end

local titleLabel = new("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, titleX, 0, 0),
    Size = UDim2.new(1, -titleX - 30, 1, 0),
    Text = "Kitty Pub",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 4,
}, top)
bindFont(titleLabel, 12, true)
bind(titleLabel, "TextColor3", "Cream")

local gearBtn = new("ImageButton", {
    Name = "SettingsGearBtn",
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -21, 0.5, -7),
    Size = UDim2.fromOffset(14, 14),
    Image = Icons["lucide-settings"] or "",
    ImageTransparency = 0.45,
    ZIndex = 5,
}, top)
bind(gearBtn, "ImageColor3", "Cream")
gearBtn.MouseEnter:Connect(function()
    tw(gearBtn, 0.12, { ImageTransparency = 0 })
end)
gearBtn.MouseLeave:Connect(function()
    tw(gearBtn, 0.12, { ImageTransparency = 0.45 })
end)

local function hline(parent, pos, size)
    local f = new("Frame", { Position = pos, Size = size, BorderSizePixel = 0, ZIndex = 2 }, parent)
    bind(f, "BackgroundColor3", "Line")
    return f
end

local function dotStrip(yPos)
    local strip = new("Frame", {
        Name = "DotStrip",
        BackgroundTransparency = 1,
        Position = yPos,
        Size = UDim2.new(1, 0, 0, STRIP_H),
        ClipsDescendants = true,
        ZIndex = 2,
    }, main)
local ln = new("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundTransparency = 0.35 }, strip)
bind(ln, "BackgroundColor3", "Line")
local CELL = 22
for i = 0, math.ceil(900 / CELL) do
    local cx = i * CELL + 11
    for _, d in ipairs({ { -3, 3 }, { 3, 3 }, { 0, 6 } }) do
        local dot = new("Frame", {
            Position = UDim2.fromOffset(cx + d[1], d[2]),
            Size = UDim2.fromOffset(1, 1),
            BorderSizePixel = 0,
            BackgroundTransparency = 0.45,
        }, strip)
    bind(dot, "BackgroundColor3", "Ink")
end
end
return strip
end
dotStrip(UDim2.fromOffset(0, TITLE_H))
dotStrip(UDim2.new(0, 0, 1, -STRIP_H))

local decor = new("Frame", {
    Name = "Decor",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ClipsDescendants = true,
    ZIndex = 0,
}, main)
local function decoLine(pos, length, rot)
    local f = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = pos,
        Size = UDim2.fromOffset(length, 1),
        Rotation = rot,
        BorderSizePixel = 0,
        BackgroundTransparency = 0.8,
        ZIndex = 0,
    }, decor)
bind(f, "BackgroundColor3", "Line")
end
local function decoArc(pos, diameter)
    local c = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = pos,
        Size = UDim2.fromOffset(diameter, diameter),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, decor)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, c)
local s = new("UIStroke", { Thickness = 1, Transparency = 0.7 }, c)
bind(s, "Color", "Line")
end
decoLine(UDim2.new(0.26, 0, 0.43, 0), 320, 60)
decoLine(UDim2.new(0.26, 14, 0.43, 0), 320, 60)
decoLine(UDim2.new(0.73, 0, 0.64, 0), 270, 42)
decoLine(UDim2.new(0.8, 20, 0.7, 0), 200, 40)
decoArc(UDim2.new(1, 0, 1, -4), 200)
decoArc(UDim2.new(1, 0, 1, -4), 218)

local body = new("Frame", {
    Name = "Body",
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(0, BODY_TOP),
    Size = UDim2.new(1, 0, 1, -(BODY_TOP + STRIP_H)),
}, main)

local Sidebar = new("ScrollingFrame", {
    Name = "Sidebar",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.new(SIDE_W, 0, 1, 0),
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, body)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 13) }, Sidebar)
new("UIPadding", { PaddingTop = UDim.new(0, 20), PaddingBottom = UDim.new(0, 10) }, Sidebar)

local divider = new("Frame", {
    Name = "Divider",
    Position = UDim2.new(SIDE_W, 0, 0, 0),
    Size = UDim2.new(0, 9, 1, 0),
    BorderSizePixel = 0,
    BackgroundTransparency = 0.55,
    ZIndex = 2,
}, body)
bind(divider, "BackgroundColor3", "Line")
hline(divider, UDim2.fromOffset(0, 0), UDim2.new(0, 1, 1, 0))
hline(divider, UDim2.fromOffset(8, 0), UDim2.new(0, 1, 1, 0))

local ContentContainer = new("Frame", {
    Name = "ContentContainer",
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Position = UDim2.new(SIDE_W, 9, 0, 0),
    Size = UDim2.new(1 - SIDE_W, -9, 1, 0),
}, body)

local rail = new("Frame", {
    Name = "Rail",
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -15, 0, 14),
    Size = UDim2.new(0, 9, 1, -22),
    ZIndex = 5,
}, ContentContainer)
local railStroke = new("UIStroke", { Thickness = 1 }, rail)
bind(railStroke, "Color", "Line")

makeDraggable(top, main, function()
    save()
end, function()
return OverallScalePercent / 100
end)

local resizeBtn = new("TextButton", {
    Name = "ResizeBtn",
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -15, 1, -15),
    Size = UDim2.fromOffset(15, 15),
    Text = "◢",
    TextTransparency = 0.55,
    ZIndex = 10,
}, main)
bindFont(resizeBtn, 11, true)
bind(resizeBtn, "TextColor3", "Accent")
do
    local resizing, resizeStart, startAbs = false, nil, nil
    connect(resizeBtn.InputBegan, function(input)
        if isPointer(input) then
            resizing = true
            resizeStart = input.Position
            startAbs = Vector2.new(main.Size.X.Offset, main.Size.Y.Offset)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if resizing and isMove(input) then
            local d = input.Position - resizeStart
            local scaleFactor = math.max(OverallScalePercent / 100, 0.01)
            main.Size = UDim2.fromOffset(
            math.clamp(startAbs.X + d.X / scaleFactor, 360, 900),
            math.clamp(startAbs.Y + d.Y / scaleFactor, 240, 650)
            )
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if resizing and isPointer(input) then
            resizing = false
            save()
        end
    end)
end

local stripHost = new("Frame", {
    Name = "Strips",
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = 60,
}, gui)
stripUIScale = new("UIScale", { Scale = OverallScalePercent / 100 }, stripHost)
local rng = Random.new()
local animating = false
local pendingThemeAction = nil
local runThemeTransition

local StripVariants = {
    Classic = { n = 9, angle = -13, barW = 0.22 },
    Shutter = { n = 12, angle = 0, barW = 0.2, fixedR = 0.5, step = 0.018, dynamicPad = true },
    Slash = { n = 7, angle = 24, barW = 0.3, dynamicPad = true },
    Pinstripe = { n = 16, angle = 0, barW = 0.095, step = 0.012, dynamicPad = true },
    ["Reverse Slash"] = { n = 8, angle = -27, barW = 0.27, dynamicPad = true },
    Crosscut = { n = 22, angle = 35, alternateAngle = -35, barW = 1.08, step = 0.010, dynamicPad = true },
}

local function flushPendingThemeAction()
    local action = pendingThemeAction
    pendingThemeAction = nil
    if action then
        task.defer(function()
            if runThemeTransition then
                runThemeTransition(action)
            end
        end)
    end
end

local function buildStrips(W, H, collapsed, variant)
    variant = variant or StripVariants.Classic
    local n = variant.n

    for _, child in ipairs(stripHost:GetChildren()) do
        if child ~= stripUIScale then
            child:Destroy()
        end
    end

    local x0, x1
    if variant.dynamicPad then
        local maxAngle = math.max(math.abs(variant.angle or 0), math.abs(variant.alternateAngle or 0))
        local angleRad = math.rad(maxAngle)
        local pad = 0.9 * H * math.abs(math.sin(angleRad))
            + 0.5 * W * (variant.barW or 0) * math.abs(math.cos(angleRad))
            + 0.16 * W
        x0, x1 = -pad, W + pad
    else
        x0, x1 = -0.08 * W, 1.12 * W
    end

    local spacing = (x1 - x0) / math.max(n - 1, 1)
    local barWidth = W * variant.barW
    if not variant.alternateAngle then
        barWidth = math.max(barWidth, spacing * math.cos(math.rad(variant.angle or 0)) * 1.45)
    end
    local stepDelay = variant.step and math.min(variant.step, 0.22 / math.max(n - 1, 1)) or nil

    local list = {}
    for i = 1, n do
        local r
        if variant.fixedR then
            r = variant.fixedR
        elseif variant.rByIndex then
            r = 0.1 + 0.8 * ((i - 1) / math.max(n - 1, 1))
        else
            r = rng:NextNumber(0.1, 0.9)
        end
        local xc = x0 + (i - 1) * ((x1 - x0) / math.max(n - 1, 1))
        local stripAngle = variant.alternateAngle and (i % 2 == 0 and variant.alternateAngle or variant.angle) or variant.angle

        local band = new("Frame", {
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 60,
            Position = collapsed and UDim2.fromOffset(0, r * H) or UDim2.fromOffset(0, 0),
            Size = collapsed and UDim2.fromOffset(W, 0) or UDim2.fromOffset(W, H),
        }, stripHost)
    local bar = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BorderSizePixel = 0,
        ZIndex = 60,
        Position = UDim2.fromOffset(xc, H / 2 - (collapsed and r * H or 0)),
        Size = UDim2.fromOffset(barWidth, H * 1.8),
        Rotation = stripAngle,
        BackgroundColor3 = Theme.Paper,
        BackgroundTransparency = collapsed and 0 or 1,
    }, band)
local stroke = new("UIStroke", {
    Thickness = 1,
    Color = Theme.Line,
    Transparency = collapsed and 0.4 or 1,
}, bar)
local delay = stepDelay and ((i - 1) * stepDelay) or rng:NextNumber(0, 0.22)
list[i] = { band = band, bar = bar, stroke = stroke, r = r, xc = xc, delay = delay }
end
return list
end

local function playStrips(opening, variant)
    local W, H = main.Size.X.Offset, main.Size.Y.Offset
    stripHost.Position = main.Position
    stripHost.Size = main.Size
    local list = buildStrips(W, H, opening, variant)
    stripHost.Visible = true

    local grow = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
    local fade = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local quick = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local maxDelay = 0
    for _, s in ipairs(list) do
        maxDelay = math.max(maxDelay, s.delay)
    end
    local fadeSpread = 0.315
    local coverSpread = 0.27
    local fadeStep = fadeSpread / math.max(#list, 1)
    local coverStep = coverSpread / math.max(#list, 1)

    local strokeT = mainStroke.Transparency

    local function finish()
        stripHost.Visible = false
        mainStroke.Transparency = strokeT
        for _, child in ipairs(stripHost:GetChildren()) do
            if child ~= stripUIScale then
                child:Destroy()
            end
        end
        animating = false
        flushPendingThemeAction()
    end

    if opening then
        mainStroke.Transparency = 1

        for _, s in ipairs(list) do
            task.delay(s.delay, function()
                TweenService:Create(s.band, grow, { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(W, H) }):Play()
                TweenService:Create(s.bar, grow, { Position = UDim2.fromOffset(s.xc, H / 2) }):Play()
            end)
        end

        task.delay(maxDelay + 0.33, function()
            main.Visible = true
            TweenService:Create(mainStroke, fade, { Transparency = strokeT }):Play()
            for i, s in ipairs(list) do
                task.delay((i - 1) * fadeStep, function()
                    TweenService:Create(s.bar, fade, { BackgroundTransparency = 1 }):Play()
                    TweenService:Create(s.stroke, fade, { Transparency = 1 }):Play()
                end)
            end
            task.delay(fadeSpread + 0.36, finish)
        end)
    else
        local backing = new("Frame", {
            Name = "CloseCover",
            Size = UDim2.fromOffset(W, H),
            BackgroundColor3 = Theme.Paper,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 59,
        }, stripHost)
        TweenService:Create(mainStroke, TweenInfo.new(coverSpread + 0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
        task.delay(coverSpread * 0.8, function()
            if backing.Parent then
                TweenService:Create(backing, quick, { BackgroundTransparency = 0 }):Play()
            end
        end)

        for i, s in ipairs(list) do
            task.delay((#list - i) * coverStep, function()
                TweenService:Create(s.bar, quick, { BackgroundTransparency = 0 }):Play()
                TweenService:Create(s.stroke, quick, { Transparency = 0.4 }):Play()
            end)
        end

        task.delay(coverSpread + 0.3, function()
            main.Visible = false
            mainStroke.Transparency = strokeT
            if backing.Parent then
                TweenService:Create(backing, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
            end
            for _, s in ipairs(list) do
                task.delay(s.delay, function()
                    TweenService:Create(s.band, grow, { Position = UDim2.fromOffset(0, s.r * H), Size = UDim2.fromOffset(W, 0) }):Play()
                    TweenService:Create(s.bar, grow, { Position = UDim2.fromOffset(s.xc, H / 2 - s.r * H) }):Play()
                end)
            end
            task.delay(maxDelay + 0.34, finish)
        end)
    end
end

local function offsetUDim2(position, dx, dy)
    return UDim2.new(position.X.Scale, position.X.Offset + dx, position.Y.Scale, position.Y.Offset + dy)
end

local function scaleUDim2(size, factor)
    return UDim2.new(size.X.Scale * factor, size.X.Offset * factor, size.Y.Scale * factor, size.Y.Offset * factor)
end

local function collectTransparencyTargets(root)
    local targets = {}
    local objects = { root }
    for _, descendant in ipairs(root:GetDescendants()) do
        table.insert(objects, descendant)
    end
    for _, object in ipairs(objects) do
        local props = {}
        if object:IsA("GuiObject") then
            props.BackgroundTransparency = object.BackgroundTransparency
        end
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            props.TextTransparency = object.TextTransparency
            props.TextStrokeTransparency = object.TextStrokeTransparency
        end
        if object:IsA("ImageLabel") or object:IsA("ImageButton") then
            props.ImageTransparency = object.ImageTransparency
        end
        if object:IsA("ScrollingFrame") then
            props.ScrollBarImageTransparency = object.ScrollBarImageTransparency
        end
        if object:IsA("UIStroke") then
            props.Transparency = object.Transparency
        end
        for property, value in pairs(props) do
            if type(value) == "number" and value < 0.999 then
                table.insert(targets, { instance = object, property = property, value = value })
            end
        end
    end
    table.sort(targets, function(a, b)
        local ay = a.instance:IsA("GuiObject") and a.instance.AbsolutePosition.Y or 0
        local by = b.instance:IsA("GuiObject") and b.instance.AbsolutePosition.Y or 0
        return ay < by
    end)
    return targets
end

local function restoreTransparencyTargets(targets)
    for _, target in ipairs(targets) do
        if target.instance and target.instance.Parent then
            pcall(function() target.instance[target.property] = target.value end)
        end
    end
end

local function playWindowStyle(shouldOpen, style)
    if style == "None" then
        main.Visible = shouldOpen
        return
    end

    animating = true
    local basePosition = main.Position
    local baseSize = main.Size
    local width = math.max(main.AbsoluteSize.X, baseSize.X.Offset, 1)
    local height = math.max(main.AbsoluteSize.Y, baseSize.Y.Offset, 1)
    local duration = (style == "Glitch" and 0.34) or (style == "Pop" and 0.38) or 0.30
    local motionPosition = basePosition
    local motionSize = baseSize

    if style == "Slide Left" then
        motionPosition = offsetUDim2(basePosition, -width * 0.88, 0)
    elseif style == "Slide Right" then
        motionPosition = offsetUDim2(basePosition, width * 0.88, 0)
    elseif style == "Slide Up" then
        motionPosition = offsetUDim2(basePosition, 0, -height * 0.88)
    elseif style == "Slide Down" then
        motionPosition = offsetUDim2(basePosition, 0, height * 0.88)
    elseif style == "Glitch" then
        motionPosition = offsetUDim2(basePosition, -18, 3)
    elseif style == "Zoom" or style == "Pop" then
        local factor = style == "Pop" and 0.78 or 0.88
        motionSize = scaleUDim2(baseSize, factor)
        motionPosition = offsetUDim2(basePosition, width * (1 - factor) / 2, height * (1 - factor) / 2)
    end

    local transparencyTargets = collectTransparencyTargets(main)
    if shouldOpen then
        main.Visible = true
        main.Position = (style == "Fade") and basePosition or motionPosition
        main.Size = (style == "Zoom" or style == "Pop") and motionSize or baseSize
        for _, target in ipairs(transparencyTargets) do
            if target.instance and target.instance.Parent then
                pcall(function() target.instance[target.property] = 1 end)
            end
        end

        local easingStyle = style == "Pop" and Enum.EasingStyle.Back or (style == "Zoom" and Enum.EasingStyle.Quint or Enum.EasingStyle.Quart)
        local info = TweenInfo.new(duration, easingStyle, Enum.EasingDirection.Out)
        local motion = TweenService:Create(main, info, { Position = basePosition, Size = baseSize })
        motion:Play()
        for index, target in ipairs(transparencyTargets) do
            if target.instance and target.instance.Parent then
                local fadeInfo = TweenInfo.new(style == "Glitch" and 0.18 or duration * 0.86, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                local tween = TweenService:Create(target.instance, fadeInfo, { [target.property] = target.value })
                if style == "Glitch" then
                    task.delay((index - 1) % 4 * 0.018, function()
                        if animating and target.instance and target.instance.Parent then tween:Play() end
                    end)
                else
                    tween:Play()
                end
            end
        end
        if style == "Glitch" then
            task.delay(0.05, function()
                if animating and main.Parent then
                    TweenService:Create(main, TweenInfo.new(0.07, Enum.EasingStyle.Linear), { Position = offsetUDim2(basePosition, 10, -2) }):Play()
                end
            end)
            task.delay(0.13, function()
                if animating and main.Parent then
                    TweenService:Create(main, TweenInfo.new(0.09, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = basePosition }):Play()
                end
            end)
        end
        task.delay(duration + 0.08, function()
            if main.Parent then
                main.Position = basePosition
                main.Size = baseSize
            end
            animating = false
            flushPendingThemeAction()
        end)
    else
        local outPosition = (style == "Fade") and basePosition or motionPosition
        local outSize = (style == "Zoom" or style == "Pop") and motionSize or baseSize
        local easingStyle = style == "Pop" and Enum.EasingStyle.Back or Enum.EasingStyle.Quad
        local info = TweenInfo.new(duration * 0.82, easingStyle, Enum.EasingDirection.In)
        local motion = TweenService:Create(main, info, { Position = outPosition, Size = outSize })
        motion:Play()
        for _, target in ipairs(transparencyTargets) do
            if target.instance and target.instance.Parent then
                TweenService:Create(target.instance, TweenInfo.new(duration * 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { [target.property] = 1 }):Play()
            end
        end
        if style == "Glitch" then
            task.delay(0.08, function()
                if animating and main.Parent then
                    TweenService:Create(main, TweenInfo.new(0.06, Enum.EasingStyle.Linear), { Position = offsetUDim2(basePosition, 12, -2) }):Play()
                end
            end)
        end
        task.delay(duration + 0.02, function()
            if main.Parent then
                main.Visible = false
                main.Position = basePosition
                main.Size = baseSize
                restoreTransparencyTargets(transparencyTargets)
            end
            animating = false
            flushPendingThemeAction()
        end)
    end
end

local function SetWindowOpen(shouldOpen)
    if animating or shouldOpen == main.Visible then
        return
    end

    if Library._reloadAllSfx then
        Library._reloadAllSfx()
    end
    if Library._sfx then
        Library._sfx(shouldOpen and "open" or "close")
    end

    local stripVariant = StripVariants[OpenCloseAnimation]
    if stripVariant then
        animating = true
        playStrips(shouldOpen, stripVariant)
        return
    end
    playWindowStyle(shouldOpen, OpenCloseAnimation)
end

runThemeTransition = function(applyChange)
    if type(applyChange) ~= "function" then
        return
    end
    if animating then
        pendingThemeAction = applyChange
        return
    end
    if not main.Visible then
        applyChange()
        return
    end

    animating = true
    local W, H = main.Size.X.Offset, main.Size.Y.Offset
    local oldPaper = Theme.Paper
    stripHost.Position = main.Position
    stripHost.Size = main.Size
    local list = buildStrips(W, H, false)
    local cover = new("Frame", {
        Name = "ThemeCover",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(W, H),
        BackgroundColor3 = oldPaper,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 59,
        Active = false,
    }, stripHost)
stripHost.Visible = true

local coverIn = TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
local colorTween = TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
local revealTween = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local stripeTween = TweenInfo.new(0.30, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local maxStripeDelay = (#list - 1) * 0.025

local function finish()
    stripHost.Visible = false
    for _, child in ipairs(stripHost:GetChildren()) do
        if child ~= stripUIScale then
            child:Destroy()
        end
    end
    animating = false
    flushPendingThemeAction()
end

TweenService:Create(cover, coverIn, { BackgroundTransparency = 0 }):Play()
for i, strip in ipairs(list) do
    task.delay((#list - i) * 0.025, function()
        if not strip.bar.Parent then return end
        TweenService:Create(strip.bar, coverIn, { BackgroundTransparency = 0 }):Play()
        TweenService:Create(strip.stroke, coverIn, { Transparency = 0.4 }):Play()
    end)
end

task.delay(maxStripeDelay + 0.29, function()
    local ok, err = pcall(applyChange)
    if not ok then
        warn("[NierLibrary] Theme transition failed: " .. tostring(err))
    end

    local newPaper, newLine = Theme.Paper, Theme.Line

    for _, strip in ipairs(list) do
        if strip.bar.Parent then
            TweenService:Create(strip.bar, colorTween, { BackgroundColor3 = newPaper }):Play()
            TweenService:Create(strip.stroke, colorTween, { Color = newLine }):Play()
        end
    end
    TweenService:Create(cover, colorTween, { BackgroundColor3 = newPaper }):Play()

    task.delay(0.25, function()

        TweenService:Create(cover, revealTween, { BackgroundTransparency = 1 }):Play()
        for i, strip in ipairs(list) do
            task.delay((i - 1) * 0.025, function()
                if not strip.bar.Parent then return end
                TweenService:Create(strip.bar, stripeTween, { BackgroundTransparency = 1 }):Play()
                TweenService:Create(strip.stroke, stripeTween, { Transparency = 1 }):Play()
            end)
        end
        task.delay(maxStripeDelay + 0.36, finish)
    end)
end)
end

local toggleBtn = new("ImageButton", {
    Name = "ToggleBtn",
    Position = UDim2.fromOffset(20, 20),
    Size = UDim2.fromOffset(44, 44),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Image = "",
}, gui)
toggleUIScale = new("UIScale", { Scale = ToggleButtonScalePercent / 100 }, toggleBtn)
local tbVisual = new("Frame", {
    Name = "Visual",
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
}, toggleBtn)

local CENTER = Vector2.new(0.5, 0.5)

local function buildToggleVisual(style)
    tbVisual:ClearAllChildren()
    local hasImg = ToggleConfig.Image and ToggleConfig.Image ~= ""

    local function glyph(parent, size, colorToken, imgScale)
        if hasImg then
            return new("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = CENTER,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(imgScale or 0.6, imgScale or 0.6),
                Image = ToggleConfig.Image,
                ZIndex = 3,
            }, parent)
    end
    local t = new("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = ToggleConfig.Text or "◆",
        ZIndex = 3,
    }, parent)
bindFont(t, size, true)
bind(t, "TextColor3", colorToken)
return t
end

if style == "Circle" then

    toggleBtn.Size = UDim2.fromOffset(46, 46)
    local disc = new("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, tbVisual)
    bind(disc, "BackgroundColor3", "Accent")
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, disc)
    local st = new("UIStroke", { Thickness = 2 }, disc)
    bind(st, "Color", "Line")
    local ring = new("Frame", {
        AnchorPoint = CENTER,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -10, 1, -10),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, disc)
new("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
local rs = new("UIStroke", { Thickness = 1, Transparency = 0.55 }, ring)
bind(rs, "Color", "Cream")
glyph(disc, 16, "Cream")

elseif style == "Diamond" then

    toggleBtn.Size = UDim2.fromOffset(56, 56)
    local outer = new("Frame", {
        AnchorPoint = CENTER,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(38, 38),
        Rotation = 45,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, tbVisual)
local os = new("UIStroke", { Thickness = 1 }, outer)
bind(os, "Color", "Accent")
local inner = new("Frame", {
    AnchorPoint = CENTER,
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(30, 30),
    Rotation = 45,
    BorderSizePixel = 0,
}, tbVisual)
bind(inner, "BackgroundColor3", "Accent")
local ist = new("UIStroke", { Thickness = 1 }, inner)
bind(ist, "Color", "Line")
glyph(tbVisual, 16, "Cream", 0.45)

elseif style == "Pill" then

    toggleBtn.Size = UDim2.fromOffset(80, 30)
    local pill = new("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, tbVisual)
    bind(pill, "BackgroundColor3", "Accent")
    new("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
    local st = new("UIStroke", { Thickness = 1 }, pill)
    bind(st, "Color", "Line")
    if hasImg then
        new("ImageLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 9, 0.5, -8),
            Size = UDim2.fromOffset(16, 16),
            Image = ToggleConfig.Image,
            ZIndex = 3,
        }, pill)
else
    local dia = new("Frame", {
        Position = UDim2.new(0, 13, 0.5, -4),
        Size = UDim2.fromOffset(8, 8),
        Rotation = 45,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, pill)
bind(dia, "BackgroundColor3", "Cream")
end
local lab = new("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(30, 0),
    Size = UDim2.new(1, -38, 1, 0),
    Text = ToggleConfig.Text or "MENU",
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 3,
}, pill)
bindFont(lab, 12, true)
bind(lab, "TextColor3", "Cream")

elseif style == "Bracket" then

    toggleBtn.Size = UDim2.fromOffset(46, 46)
    local panel = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BorderSizePixel = 0,
        BackgroundTransparency = 0.15,
    }, tbVisual)
bind(panel, "BackgroundColor3", "Paper")
for _, c in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
    local anchor = Vector2.new(c[1], c[2])
    local pos = UDim2.fromScale(c[1], c[2])
    local h = new("Frame", {
        AnchorPoint = anchor, Position = pos,
        Size = UDim2.fromOffset(12, 2), BorderSizePixel = 0, ZIndex = 2,
    }, panel)
bind(h, "BackgroundColor3", "Accent")
local v = new("Frame", {
    AnchorPoint = anchor, Position = pos,
    Size = UDim2.fromOffset(2, 12), BorderSizePixel = 0, ZIndex = 2,
}, panel)
bind(v, "BackgroundColor3", "Accent")
end
glyph(panel, 16, "Accent")

else

    toggleBtn.Size = UDim2.fromOffset(44, 44)
    local box = new("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, tbVisual)
    bind(box, "BackgroundColor3", "Accent")
    local st = new("UIStroke", { Thickness = 1 }, box)
    bind(st, "Color", "Line")
    glyph(box, 16, "Cream")
end
end
buildToggleVisual(MobileStyle)

local function SetMobileStyle(name)
    if not validStyle(name) then return end
    MobileStyle = name
    buildToggleVisual(MobileStyle)
    persistTheme()
end

local function SetOverallScale(percent)
    OverallScalePercent = math.clamp(math.floor((tonumber(percent) or 100) + 0.5), 70, 130)
    if mainUIScale then mainUIScale.Scale = OverallScalePercent / 100 end
    if stripUIScale then stripUIScale.Scale = OverallScalePercent / 100 end
    persistTheme()
end

local function SetToggleButtonScale(percent)
    ToggleButtonScalePercent = math.clamp(math.floor((tonumber(percent) or 100) + 0.5), 50, 180)
    if toggleUIScale then toggleUIScale.Scale = ToggleButtonScalePercent / 100 end
    persistTheme()
end

toggleBtn.Visible = isMobile
local tbMoved = makeDraggable(toggleBtn, nil, nil, function()
    return ToggleButtonScalePercent / 100
end)
toggleBtn.MouseButton1Click:Connect(function()
    if not tbMoved() then
        SetWindowOpen(not main.Visible)
    end
end)

local toastHolder = new("Frame", {
    Name = "Toasts",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 20, 1, -20),
    Size = UDim2.fromOffset(460, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, gui)
new("UIListLayout", {
    Padding = UDim.new(0, 6),
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, toastHolder)

local function Notify(text, duration)
    text = tostring(text)
    local lab = new("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 0),
        Text = text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 2,
    })
bindFont(lab, 14, false)
bind(lab, "TextColor3", "Ink")
local okW, sz = pcall(function()
    return TextService:GetTextSize(text, lab.TextSize, lab.Font, Vector2.new(600, 40))
end)
local w = math.clamp((okW and sz.X or 260) + 38, 200, 460)

local slot = new("Frame", {
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    Size = UDim2.fromOffset(w, 36),
}, toastHolder)
local card = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    Position = UDim2.fromScale(-1, 0),
    BorderSizePixel = 0,
}, slot)
bind(card, "BackgroundColor3", function(t)
    return t.Paper:Lerp(t.Cream, 0.12)
end)
local cardStroke = new("UIStroke", { Thickness = 1 }, card)
bind(cardStroke, "Color", "Line")
local bar =new("Frame", { Size = UDim2.new(0, 4, 1, 0), BorderSizePixel = 0, ZIndex = 2 }, card)
bind(bar, "BackgroundColor3", "Accent")
lab.Size = UDim2.new(1, -24, 1, 0)
lab.Parent = card

TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
    Position = UDim2.fromScale(0, 0),
}):Play()
task.delay(duration or 3, function()
    if slot.Parent then
        local out = TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.fromScale(-1, 0),
        })
    out:Play()
    out.Completed:Wait()
    slot:Destroy()
end
end)
end

local SettingsState = { open = false }
local ToggleSettingsVisibility = function() end
local OpenSettingsFn = function() end
local CloseSettingsFn = function() end
gearBtn.MouseButton1Click:Connect(function()
    ToggleSettingsVisibility()
end)

local pageAnimationStates = {}

local SCRAMBLE_GLYPHS = {
    "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
    "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
    "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "+", "-", "=", "/", "\\", "<", ">", "#", "$", "%", "*"
}

local function splitTextCharacters(value)
    local characters = {}
    local ok = pcall(function()
        if utf8 and utf8.graphemes then
            for first, last in utf8.graphemes(value) do
                table.insert(characters, string.sub(value, first, last))
            end
        else
            for _, codepoint in utf8.codes(value) do
                table.insert(characters, utf8.char(codepoint))
            end
        end
    end)
    if not ok or #characters == 0 then
        return { value }
    end
    return characters
end

local function scramblePageText(entry, state, page)
    local instance = entry.instance
    if not instance or not instance.Parent then return end

    entry.target = instance.Text
    local characters = splitTextCharacters(entry.target)
    if #characters == 0 or entry.target:match("^%s*$") then return end

    local duration = math.clamp(#characters * 0.022, 0.18, 0.42)
    local started = os.clock()
    while os.clock() - started < duration do
        if pageAnimationStates[page] ~= state or state.cancelled or not page.Visible or not instance.Parent then
            return
        end

        local currentText = instance.Text
        if entry.lastRendered == nil or currentText ~= entry.lastRendered then
            entry.target = currentText
            characters = splitTextCharacters(entry.target)
            duration = math.clamp(#characters * 0.022, 0.18, 0.42)
        end

        local progress = math.clamp((os.clock() - started) / duration, 0, 1)
        local lockedCount = math.floor(progress * #characters)
        local output = {}
        for index, character in ipairs(characters) do
            if index <= lockedCount or character:match("^%s+$") then
                output[index] = character
            else
                output[index] = SCRAMBLE_GLYPHS[math.random(1, #SCRAMBLE_GLYPHS)]
            end
        end

        local rendered = table.concat(output)
        entry.lastRendered = rendered
        instance.Text = rendered
        task.wait(0.035)
    end

    if instance.Parent and entry.lastRendered ~= nil and instance.Text == entry.lastRendered then
        instance.Text = entry.target
    end
    entry.lastRendered = nil
end

local function getFadeProperties(instance)
    local props = {}
    if instance:IsA("GuiObject") then
        props.BackgroundTransparency = instance.BackgroundTransparency
    end
    if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
        props.TextTransparency = instance.TextTransparency
        props.TextStrokeTransparency = instance.TextStrokeTransparency
    end
    if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
        props.ImageTransparency = instance.ImageTransparency
    end
    if instance:IsA("ScrollingFrame") then
        props.ScrollBarImageTransparency = instance.ScrollBarImageTransparency
    end
    if instance:IsA("UIStroke") then
        props.Transparency = instance.Transparency
    end
    return props
end

local function cancelPageAnimation(page)
    local state = pageAnimationStates[page]
    if not state then return end
    state.cancelled = true
    for _, tween in ipairs(state.tweens) do
        pcall(function() tween:Cancel() end)
    end
    for _, entry in ipairs(state.textEntries or {}) do
        if entry.instance and entry.instance.Parent and entry.lastRendered ~= nil and entry.instance.Text == entry.lastRendered then
            pcall(function()
                entry.instance.Text = entry.target
            end)
        end
        entry.lastRendered = nil
    end
    for _, original in ipairs(state.originals) do
        if original.instance and original.instance.Parent then
            pcall(function()
                original.instance[original.property] = original.value
            end)
        end
    end
    if state.basePosition and page.Parent then
        pcall(function() page.Position = state.basePosition end)
    end
    if state.scaleObject and state.scaleObject.Parent then
        state.scaleObject:Destroy()
    end
    pageAnimationStates[page] = nil
end

local PAGE_POP_SCALE = 0.86

local function AnimatePageIn(page)
    if not page then return end
    cancelPageAnimation(page)

    local basePos = page:GetAttribute("BasePosition")
    if not basePos then
        basePos = page.Position
        page:SetAttribute("BasePosition", basePos)
    end

    do
        local style = PageAnimation
        page.Position = basePos
        if style == "None" then
            return
        end

        local width = math.max(page.AbsoluteSize.X, 1)
        local height = math.max(page.AbsoluteSize.Y, 1)
        local startPosition = basePos
        if style == "Slide Left" then
            startPosition = offsetUDim2(basePos, width * 0.075, 0)
        elseif style == "Slide Right" then
            startPosition = offsetUDim2(basePos, -width * 0.075, 0)
        elseif style == "Slide Up" then
            startPosition = offsetUDim2(basePos, 0, height * 0.075)
        elseif style == "Slide Down" then
            startPosition = offsetUDim2(basePos, 0, -height * 0.075)
        elseif style == "Cascade" then
            startPosition = offsetUDim2(basePos, -width * 0.05, 0)
        elseif style == "Glitch" then
            startPosition = offsetUDim2(basePos, -14, 2)
        elseif style == "Pop" then
            local ui = (mainUIScale and mainUIScale.Scale) or 1
            startPosition = offsetUDim2(basePos, (width / ui) * (1 - PAGE_POP_SCALE) / 2, (height / ui) * (1 - PAGE_POP_SCALE) / 2)
        end

        local state = { tweens = {}, originals = {}, cancelled = false, basePosition = basePos, textEntries = {} }
        pageAnimationStates[page] = state
        local scaleTween
        if style == "Zoom" or style == "Pop" then
            local scaleObject = Instance.new("UIScale")
            scaleObject.Name = "NierPageTransitionScale"
            scaleObject.Scale = style == "Pop" and PAGE_POP_SCALE or 0.90
            scaleObject.Parent = page
            state.scaleObject = scaleObject
            scaleTween = TweenService:Create(scaleObject, TweenInfo.new(0.30, style == "Pop" and Enum.EasingStyle.Back or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })
            table.insert(state.tweens, scaleTween)
            scaleTween:Play()
        end

        page.Position = startPosition
        local moveTween = TweenService:Create(page, TweenInfo.new(style == "Glitch" and 0.24 or 0.28, style == "Pop" and Enum.EasingStyle.Back or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = basePos })
        table.insert(state.tweens, moveTween)
        moveTween:Play()
        if style == "Glitch" then
            task.delay(0.045, function()
                if pageAnimationStates[page] == state and not state.cancelled and page.Visible then
                    local jitter = TweenService:Create(page, TweenInfo.new(0.045, Enum.EasingStyle.Linear), { Position = offsetUDim2(basePos, 8, -1) })
                    table.insert(state.tweens, jitter)
                    jitter:Play()
                end
            end)
            task.delay(0.10, function()
                if pageAnimationStates[page] == state and not state.cancelled and page.Visible then
                    local settle = TweenService:Create(page, TweenInfo.new(0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = basePos })
                    table.insert(state.tweens, settle)
                    settle:Play()
                end
            end)
        end

        local items = {}
        for _, child in ipairs(page:GetChildren()) do
            if child:IsA("GuiObject") and child ~= state.scaleObject then
                table.insert(items, child)
            end
        end
        table.sort(items, function(a, b)
            if a.LayoutOrder == b.LayoutOrder then
                return a.AbsolutePosition.Y < b.AbsolutePosition.Y
            end
            return a.LayoutOrder < b.LayoutOrder
        end)

        local itemTargets = {}
        local itemTextTargets = {}
        for _, item in ipairs(items) do
            local targets = {}
            local textTargets = {}
            local objects = { item }
            for _, descendant in ipairs(item:GetDescendants()) do
                table.insert(objects, descendant)
            end
            for _, object in ipairs(objects) do
                local canFade = (object:IsA("GuiObject") and object.Visible) or (object:IsA("UIStroke") and object.Enabled)
                if canFade then
                    for property, originalValue in pairs(getFadeProperties(object)) do
                        if type(originalValue) == "number" and originalValue < 0.999 then
                            local target = { instance = object, property = property, value = originalValue }
                            table.insert(state.originals, target)
                            table.insert(targets, target)
                            pcall(function() object[property] = 1 end)
                        end
                    end
                end
                if style == "Glitch" and (object:IsA("TextLabel") or object:IsA("TextButton")) and object.Visible and object.Text ~= "" and not object.RichText then
                    local textEntry = { instance = object, target = object.Text, lastRendered = nil }
                    table.insert(textTargets, textEntry)
                    table.insert(state.textEntries, textEntry)
                end
            end
            table.insert(itemTargets, targets)
            table.insert(itemTextTargets, textTargets)
        end

        local stagger = style == "Cascade" and 0.045 or 0.018
        local fadeInfo = TweenInfo.new(style == "Glitch" and 0.18 or 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        for index, item in ipairs(items) do
            local targets = itemTargets[index]
            local textTargets = itemTextTargets[index]
            task.delay((style == "Fade" and 0 or (index - 1) * stagger), function()
                if pageAnimationStates[page] ~= state or state.cancelled or not page.Visible then
                    return
                end
                for _, target in ipairs(targets) do
                    if target.instance and target.instance.Parent then
                        local tween = TweenService:Create(target.instance, fadeInfo, { [target.property] = target.value })
                        table.insert(state.tweens, tween)
                        tween:Play()
                    end
                end
                for _, entry in ipairs(textTargets) do
                    task.spawn(scramblePageText, entry, state, page)
                end
            end)
        end

        task.delay(math.max(#items - 1, 0) * stagger + 0.65, function()
            if pageAnimationStates[page] == state then
                pageAnimationStates[page] = nil
                if state.scaleObject and state.scaleObject.Parent then state.scaleObject:Destroy() end
            end
        end)
        return
    end
end

