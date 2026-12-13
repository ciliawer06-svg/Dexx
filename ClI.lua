-- Cloud UI — Delta Executor
-- Все игровые функции намеренно оставлены заглушками: скрипт меняет только Config.
-- Никаких игровых хуков, чтения объектов мира, Drawing ESP, телепортов или изменения физики.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local LOGO = "rbxassetid://103534451144540"
local GUI_NAME = "CloudUI"
local ACCENT = Color3.fromRGB(235, 235, 235)
local BG = Color3.fromRGB(12, 12, 14)
local PANEL = Color3.fromRGB(20, 20, 23)
local PANEL_2 = Color3.fromRGB(28, 28, 32)
local MUTED = Color3.fromRGB(145, 145, 153)
local WHITE = Color3.fromRGB(245, 245, 248)
local BLACK = Color3.fromRGB(8, 8, 9)
local FONT = Enum.Font.Gotham
local CORNER = UDim.new(0, 10)

local Config = {
    Combat = {
        Aimbot = false, FOV = 120, Target = "Head", TeamCheck = false,
        WallCheck = false, ShowFOV = true, FOVColor = "White",
        FOVTransparency = 0.25, FOVThickness = 2,
        BotAimbot = false, BotMaxDist = 500, BotFOV = 120,
        BotShowFOV = false, BotWallCheck = false,
    },
    Visuals = {
        ESP2D = false, Box = true, Name = true, HP = true, Distance = true,
        Outline = true, Fill = false, ESPColor = "White", LineThickness = 1.5,
        Corner = false, OutlineThickness = 2, FillTransparency = 0.7, MaxDist = 1500,
        SkeletonESP = false, SkeletonColor = "White", SkeletonThickness = 1.5,
        SkeletonOutline = true, SkeletonOutlineThickness = 2, SkeletonMaxDist = 1500,
        SkeletonR15 = true, SkeletonR6 = true,
        Chams = false, ChamsFill = "Cyan", ChamsOutline = "White",
        ChamsTransparency = 0.35, ChamsMaxDist = 1500,
        ESPLines = false, LinesColor = "White", LinesThickness = 1.5, LinesMaxDist = 1500,
        DeathChams = false, DeathLines = false, DeathFill = "Purple",
        DeathOutline = "White", DeathTransparency = 0.35, DeathLineColor = "White",
        DeathLineThickness = 1.5, DeathMaxDist = 100,
        OreESP = false, OreSulfur = true, OreMetal = true, OreStone = true,
        OreHemp = true, OreLines = false, OreLineColor = "White",
        OreLineThickness = 1.5, OreIconSize = 24, OreMaxDist = 1500,
        BotESP = false, BotLines = false, BotMaxDist = 1000, BotColor = "Red",
        BotThickness = 1.5, BotOutline = true, BotFill = false,
        BotCorner = false, BotTransparency = 0.5,
    },
    Camera = { Noclip = false, FreeCam = false, FreeCamSpeed = 30, FreeCamSensitivity = 25 },
    Misc = {
        NoGrassShadows = false, AntiFog = false, Fullbright = false,
        HideMyBody = false, StretchScreen = false, StretchRatio = 1,
        FastBullets = false, BulletSpeed = 500,
        BushOptimization = false,
    },
}

local alive = true
local connections = {}
local tweens = {}
local function trackConnection(connection)
    table.insert(connections, connection)
    return connection
end
local function tween(object, duration, properties, style, direction)
    if not alive or not object then return end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out)
    local t = TweenService:Create(object, info, properties)
    table.insert(tweens, t)
    t:Play()
    return t
end
local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = radius or CORNER
    c.Parent = parent
    return c
end
local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(55, 55, 62)
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = parent
    return s
end
local function padding(parent, amount)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, amount)
    p.PaddingRight = UDim.new(0, amount)
    p.PaddingTop = UDim.new(0, amount)
    p.PaddingBottom = UDim.new(0, amount)
    p.Parent = parent
    return p
end
local function new(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end
local function label(parent, text, size, color, font)
    return new("TextLabel", {
        BackgroundTransparency = 1, Text = text or "", TextColor3 = color or WHITE,
        TextSize = size or 13, Font = font or FONT, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, BorderSizePixel = 0,
    }, parent)
end
local function button(parent, text, size)
    local b = new("TextButton", {
        Text = text or "", TextSize = 12, Font = FONT, TextColor3 = WHITE,
        BackgroundColor3 = PANEL_2, AutoButtonColor = false, Size = size or UDim2.new(1, 0, 0, 32),
        BorderSizePixel = 0,
    }, parent)
    corner(b, UDim.new(0, 8))
    trackConnection(b.MouseEnter:Connect(function() tween(b, 0.15, {BackgroundColor3 = Color3.fromRGB(42, 42, 48)}) end))
    trackConnection(b.MouseLeave:Connect(function() tween(b, 0.15, {BackgroundColor3 = PANEL_2}) end))
    return b
end

local function getPing()
    -- Ping — декоративное значение, не запрашивает сетевую статистику игры.
    return "-- ms"
end

local guiParent = CoreGui
pcall(function()
    if typeof(gethui) == "function" then guiParent = gethui() end
end)
local screen = new("ScreenGui", {
    Name = GUI_NAME, ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 9999,
}, guiParent)
pcall(function()
    if syn and typeof(syn.protect_gui) == "function" then syn.protect_gui(screen) end
end)

-- Основное окно
local main = new("Frame", {
    Name = "Main", Size = UDim2.fromOffset(690, 455), Position = UDim2.new(0.5, -345, 0.5, -227),
    BackgroundColor3 = BG, BorderSizePixel = 0, Visible = true,
}, screen)
corner(main, UDim.new(0, 14))
stroke(main, Color3.fromRGB(55, 55, 62), 1, 0.2)
local mainScale = new("UIScale", {Scale = 1}, main)

local topbar = new("Frame", {
    Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = Color3.fromRGB(16, 16, 18),
    BorderSizePixel = 0,
}, main)
corner(topbar, UDim.new(0, 14))
local topFix = new("Frame", {Position = UDim2.new(0, 0, 1, -14), Size = UDim2.new(1, 0, 0, 14),
    BackgroundColor3 = Color3.fromRGB(16, 16, 18), BorderSizePixel = 0}, topbar)
local logo = new("ImageLabel", {BackgroundTransparency = 1, Image = LOGO, Size = UDim2.fromOffset(30, 30),
    Position = UDim2.fromOffset(17, 13)}, topbar)
local title = label(topbar, "Cloud", 17, WHITE, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(57, 0)
title.Size = UDim2.fromOffset(120, 56)
local subtitle = label(topbar, "PRIVATE INTERFACE", 9, MUTED)
subtitle.Position = UDim2.fromOffset(122, 2)
subtitle.Size = UDim2.fromOffset(140, 56)
local close = button(topbar, "×", UDim2.fromOffset(34, 30))
close.Position = UDim2.new(1, -48, 0, 13)
close.TextSize = 22
close.BackgroundColor3 = Color3.fromRGB(35, 25, 27)

-- Левая навигация
local sidebar = new("Frame", {Position = UDim2.fromOffset(14, 70), Size = UDim2.fromOffset(145, 370),
    BackgroundColor3 = PANEL, BorderSizePixel = 0}, main)
corner(sidebar, 10)
padding(sidebar, 9)
local navLayout = new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)
local content = new("CanvasGroup", {
    Position = UDim2.fromOffset(171, 70), Size = UDim2.fromOffset(505, 370),
    BackgroundColor3 = PANEL, BorderSizePixel = 0, GroupTransparency = 0,
}, main)
corner(content, 10)
local contentScroll = new("ScrollingFrame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(100, 100, 108),
    CanvasSize = UDim2.new(),
}, content)
padding(contentScroll, 14)
local contentLayout = new("UIListLayout", {Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder}, contentScroll)
trackConnection(contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    contentScroll.CanvasSize = UDim2.fromOffset(0, contentLayout.AbsoluteContentSize.Y + 25)
end))

-- Watermark
local watermark = new("Frame", {Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(245, 42),
    BackgroundColor3 = BG, BackgroundTransparency = 0.08, BorderSizePixel = 0}, screen)
corner(watermark, 10)
stroke(watermark, Color3.fromRGB(65, 65, 72), 1, 0.25)
new("ImageLabel", {BackgroundTransparency = 1, Image = LOGO, Position = UDim2.fromOffset(8, 7),
    Size = UDim2.fromOffset(28, 28)}, watermark)
local watermarkText = label(watermark, "Cloud  |  ...  |  FPS --  |  -- ms  |  --:--", 10, WHITE)
watermarkText.Position = UDim2.fromOffset(43, 0)
watermarkText.Size = UDim2.new(1, -49, 1, 0)

-- Плавающая кнопка
local floatButton = new("ImageButton", {Name = "CloudFloatingButton", Image = LOGO,
    BackgroundColor3 = PANEL, Size = UDim2.fromOffset(52, 52), Position = UDim2.new(1, -75, 0.55, 0),
    AutoButtonColor = false, Visible = false}, screen)
corner(floatButton, UDim.new(1, 0))
stroke(floatButton, Color3.fromRGB(95, 95, 105), 1, 0.15)
local floatScale = new("UIScale", {Scale = 0.7}, floatButton)

-- ESP preview: только визуальная демонстрация, не связана с игровыми объектами.
local preview = new("Frame", {Name = "Preview", Size = UDim2.fromOffset(205, 260),
    Position = UDim2.new(0.5, 365, 0.5, -130), BackgroundColor3 = BG,
    BackgroundTransparency = 0.05, BorderSizePixel = 0, Visible = true}, screen)
corner(preview, 12)
stroke(preview, Color3.fromRGB(60, 60, 68), 1, 0.2)
local previewTitle = label(preview, "ESP PREVIEW", 10, MUTED, Enum.Font.GothamBold)
previewTitle.Position = UDim2.fromOffset(12, 8)
previewTitle.Size = UDim2.new(1, -24, 0, 22)
local previewArea = new("Frame", {Position = UDim2.fromOffset(10, 36), Size = UDim2.new(1, -20, 1, -48),
    BackgroundColor3 = Color3.fromRGB(17, 17, 20), BorderSizePixel = 0, ClipsDescendants = true}, preview)
corner(previewArea, 8)
local demoBox = new("Frame", {Size = UDim2.fromOffset(56, 116), Position = UDim2.fromOffset(66, 47),
    BackgroundColor3 = Color3.fromRGB(30, 30, 34), BackgroundTransparency = 0.8, BorderSizePixel = 0}, previewArea)
stroke(demoBox, Color3.fromRGB(235, 235, 235), 1.5)
local demoName = label(previewArea, "Cloud_Target", 9, WHITE, Enum.Font.GothamBold)
demoName.Size = UDim2.fromOffset(100, 16)
demoName.Position = UDim2.fromOffset(44, 28)
local demoHPBack = new("Frame", {Position = UDim2.fromOffset(58, 49), Size = UDim2.fromOffset(4, 112),
    BackgroundColor3 = Color3.fromRGB(55, 55, 60), BorderSizePixel = 0}, previewArea)
corner(demoHPBack, UDim.new(1, 0))
local demoHP = new("Frame", {Size = UDim2.new(1, 0, 0.78, 0), Position = UDim2.new(0, 0, 0.22, 0),
    BackgroundColor3 = Color3.fromRGB(235, 235, 235), BorderSizePixel = 0}, demoHPBack)
corner(demoHP, UDim.new(1, 0))
local demoDistance = label(previewArea, "24m", 9, MUTED)
demoDistance.Position = UDim2.fromOffset(75, 166)
demoDistance.Size = UDim2.fromOffset(50, 16)
local demoLine = new("Frame", {Position = UDim2.fromOffset(94, 212), Size = UDim2.fromOffset(1, 34),
    BackgroundColor3 = WHITE, BorderSizePixel = 0}, previewArea)

-- Контролы
local function makeSection(text)
    local frame = new("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1}, contentScroll)
    local t = label(frame, string.upper(text), 11, MUTED, Enum.Font.GothamBold)
    t.Size = UDim2.new(1, 0, 1, 0)
    return frame
end

local function row(text)
    local frame = new("Frame", {Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = PANEL_2,
        BorderSizePixel = 0}, contentScroll)
    corner(frame, 8)
    local caption = label(frame, text, 12, WHITE)
    caption.Position = UDim2.fromOffset(11, 0)
    caption.Size = UDim2.new(0.52, -10, 1, 0)
    return frame
end

local function makeToggle(text, key)
    local frame = row(text)
    local track = new("TextButton", {Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -50, 0.5, -10),
        BackgroundColor3 = Config[key[1]][key[2]] and Color3.fromRGB(225, 225, 230) or Color3.fromRGB(65, 65, 72),
        Text = "", AutoButtonColor = false, BorderSizePixel = 0}, frame)
    corner(track, UDim.new(1, 0))
    local knob = new("Frame", {Size = UDim2.fromOffset(14, 14),
        Position = Config[key[1]][key[2]] and UDim2.new(1, -17, 0.5, -7) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = Config[key[1]][key[2]] and BLACK or WHITE, BorderSizePixel = 0}, track)
    corner(knob, UDim.new(1, 0))
    trackConnection(track.MouseButton1Click:Connect(function()
        local value = not Config[key[1]][key[2]]
        Config[key[1]][key[2]] = value
        tween(track, 0.18, {BackgroundColor3 = value and Color3.fromRGB(225, 225, 230) or Color3.fromRGB(65, 65, 72)})
        tween(knob, 0.18, {Position = value and UDim2.new(1, -17, 0.5, -7) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = value and BLACK or WHITE})
    end))
    return frame
end

local function makeSlider(text, key, minValue, maxValue, suffix, decimals)
    local frame = row(text)
    local valueLabel = label(frame, tostring(Config[key[1]][key[2]]) .. (suffix or ""), 10, MUTED)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Position = UDim2.new(0.53, 0, 0, 0)
    valueLabel.Size = UDim2.new(0.47, -12, 1, 0)
    local bar = new("TextButton", {Position = UDim2.new(0, 12, 1, -7), Size = UDim2.new(1, -24, 0, 3),
        BackgroundColor3 = Color3.fromRGB(65, 65, 72), Text = "", AutoButtonColor = false}, frame)
    corner(bar, UDim.new(1, 0))
    local fill = new("Frame", {Size = UDim2.new((Config[key[1]][key[2]] - minValue) / (maxValue - minValue), 0, 1, 0),
        BackgroundColor3 = WHITE, BorderSizePixel = 0}, bar)
    corner(fill, UDim.new(1, 0))
    local dragging = false
    local function setFromX(x)
        local alpha = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        local value = minValue + (maxValue - minValue) * alpha
        if decimals == 0 then value = math.floor(value + 0.5)
        elseif decimals then value = math.floor(value * (10 ^ decimals) + 0.5) / (10 ^ decimals) end
        Config[key[1]][key[2]] = value
        valueLabel.Text = tostring(value) .. (suffix or "")
        tween(fill, 0.08, {Size = UDim2.new(alpha, 0, 1, 0)})
    end
    trackConnection(bar.MouseButton1Down:Connect(function(x) dragging = true; setFromX(x) end))
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then setFromX(input.Position.X) end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))
    return frame
end

local function makeDropdown(text, key, options)
    local frame = row(text)
    frame.ClipsDescendants = true
    local selected = button(frame, tostring(Config[key[1]][key[2]]) .. "  ▾", UDim2.fromOffset(130, 27))
    selected.Position = UDim2.new(1, -141, 0, 5)
    selected.TextSize = 10
    local open = false
    local optionHolder = new("Frame", {Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, #options * 29),
        BackgroundColor3 = PANEL_2, BorderSizePixel = 0, Visible = false}, frame)
    local layout = new("UIListLayout", {Padding = UDim.new(0, 2)}, optionHolder)
    for _, option in ipairs(options) do
        local opt = button(optionHolder, option, UDim2.new(1, 0, 0, 27))
        opt.TextXAlignment = Enum.TextXAlignment.Center
        trackConnection(opt.MouseButton1Click:Connect(function()
            Config[key[1]][key[2]] = option
            selected.Text = option .. "  ▾"
            open = false
            optionHolder.Visible = false
            tween(frame, 0.18, {Size = UDim2.new(1, 0, 0, 38)})
        end))
    end
    trackConnection(selected.MouseButton1Click:Connect(function()
        open = not open
        optionHolder.Visible = true
        tween(frame, 0.18, {Size = UDim2.new(1, 0, 0, open and (42 + #options * 29) or 38)})
        if not open then task.delay(0.19, function() if frame.Parent then optionHolder.Visible = false end end) end
    end))
    return frame
end

local colors = {"White", "Red", "Green", "Cyan", "Purple", "Custom"}
local function makeColor(text, key)
    return makeDropdown(text, key, colors)
end
local function makeButton(text, callback)
    local b = button(contentScroll, text, UDim2.new(1, 0, 0, 34))
    trackConnection(b.MouseButton1Click:Connect(callback))
    return b
end

local function clearContent()
    for _, child in ipairs(contentScroll:GetChildren()) do
        if child ~= contentLayout and child:IsA("GuiObject") then child:Destroy() end
    end
end

local function addToggle(name, section, field) makeToggle(name, {section, field}) end
local function addSlider(name, section, field, minV, maxV, suffix, decimals)
    makeSlider(name, {section, field}, minV, maxV, suffix, decimals)
end
local function addDrop(name, section, field, options) makeDropdown(name, {section, field}, options) end
local function addColor(name, section, field) makeColor(name, {section, field}) end

local pages = {}
pages.Combat = function()
    makeSection("Aimbot")
    addToggle("Aimbot", "Combat", "Aimbot")
    addSlider("FOV", "Combat", "FOV", 10, 800, " px", 0)
    addDrop("Target", "Combat", "Target", {"Head", "HRP", "UpperTorso"})
    addToggle("Team Check", "Combat", "TeamCheck")
    addToggle("Wall Check", "Combat", "WallCheck")
    addToggle("Show FOV", "Combat", "ShowFOV")
    addColor("FOV Color", "Combat", "FOVColor")
    addSlider("FOV Transparency", "Combat", "FOVTransparency", 0, 1, "", 2)
    addSlider("FOV Thickness", "Combat", "FOVThickness", 1, 8, " px", 0)
    makeSection("Bot Aimbot · Scientist")
    addToggle("Bot Aimbot", "Combat", "BotAimbot")
    addSlider("MaxDist", "Combat", "BotMaxDist", 200, 1000, " m", 0)
    addSlider("FOV", "Combat", "BotFOV", 10, 800, " px", 0)
    addToggle("Show FOV", "Combat", "BotShowFOV")
    addToggle("Wall Check", "Combat", "BotWallCheck")
end
pages.Visuals = function()
    makeSection("2D ESP")
    for _, v in ipairs({{"ESP2D","Enabled"},{"Box","Box"},{"Name","Name"},{"HP","HP"},{"Distance","Distance"},{"Outline","Outline"},{"Fill","Fill"},{"Corner","Corner"}}) do
        local caption = v[1] == "ESP2D" and "2D ESP" or v[1]
        local field = v[1] == "ESP2D" and "ESP2D" or v[2]
        addToggle(caption, "Visuals", field)
    end
    addColor("Color", "Visuals", "ESPColor")
    addSlider("Line Thickness", "Visuals", "LineThickness", 1, 6, " px", 1)
    addSlider("Outline Thickness", "Visuals", "OutlineThickness", 1, 6, " px", 1)
    addSlider("Fill Transparency", "Visuals", "FillTransparency", 0, 1, "", 2)
    addSlider("MaxDist", "Visuals", "MaxDist", 200, 2500, " m", 0)
    makeSection("Skeleton ESP")
    addToggle("Skeleton ESP", "Visuals", "SkeletonESP")
    addColor("Color", "Visuals", "SkeletonColor")
    addSlider("Thickness", "Visuals", "SkeletonThickness", 1, 6, " px", 1)
    addToggle("Outline", "Visuals", "SkeletonOutline")
    addSlider("Outline Thickness", "Visuals", "SkeletonOutlineThickness", 1, 6, " px", 1)
    addSlider("MaxDist", "Visuals", "SkeletonMaxDist", 200, 2500, " m", 0)
    addToggle("R15 Bone Pairs", "Visuals", "SkeletonR15")
    addToggle("R6 Bone Pairs", "Visuals", "SkeletonR6")
    makeSection("Chams · BillboardGui")
    addToggle("Chams", "Visuals", "Chams")
    addColor("Fill Color", "Visuals", "ChamsFill")
    addColor("Outline Color", "Visuals", "ChamsOutline")
    addSlider("Transparency", "Visuals", "ChamsTransparency", 0, 1, "", 2)
    addSlider("MaxDist", "Visuals", "ChamsMaxDist", 200, 2500, " m", 0)
    makeSection("ESP Lines")
    addToggle("ESP Lines", "Visuals", "ESPLines")
    addColor("Color", "Visuals", "LinesColor")
    addSlider("Thickness", "Visuals", "LinesThickness", 1, 6, " px", 1)
    addSlider("MaxDist", "Visuals", "LinesMaxDist", 200, 2500, " m", 0)
    makeSection("DeathBackpack ESP")
    addToggle("Chams", "Visuals", "DeathChams")
    addToggle("Lines", "Visuals", "DeathLines")
    addColor("Fill Color", "Visuals", "DeathFill")
    addColor("Outline Color", "Visuals", "DeathOutline")
    addSlider("Transparency", "Visuals", "DeathTransparency", 0, 1, "", 2)
    addColor("Line Color", "Visuals", "DeathLineColor")
    addSlider("Line Thickness", "Visuals", "DeathLineThickness", 1, 6, " px", 1)
    addSlider("MaxDist", "Visuals", "DeathMaxDist", 25, 150, " m", 0)
    makeSection("Ore ESP · Sulfur / Metal / Stone / Hemp")
    addToggle("Ore ESP", "Visuals", "OreESP")
    addToggle("Sulfur", "Visuals", "OreSulfur")
    addToggle("Metal", "Visuals", "OreMetal")
    addToggle("Stone", "Visuals", "OreStone")
    addToggle("Hemp", "Visuals", "OreHemp")
    addToggle("Lines", "Visuals", "OreLines")
    addColor("Line Color", "Visuals", "OreLineColor")
    addSlider("Line Thickness", "Visuals", "OreLineThickness", 1, 6, " px", 1)
    addSlider("Icon Size", "Visuals", "OreIconSize", 8, 64, " px", 0)
    addSlider("MaxDist", "Visuals", "OreMaxDist", 200, 2500, " m", 0)
    makeButton("Refresh Now  ·  mock action", function() end)
    makeSection("Bot ESP · Scientist")
    addToggle("Bot ESP", "Visuals", "BotESP")
    addToggle("Lines", "Visuals", "BotLines")
    addSlider("MaxDist", "Visuals", "BotMaxDist", 200, 2500, " m", 0)
    addColor("Color", "Visuals", "BotColor")
    addSlider("Thickness", "Visuals", "BotThickness", 1, 6, " px", 1)
    addToggle("Outline", "Visuals", "BotOutline")
    addToggle("Fill", "Visuals", "BotFill")
    addToggle("Corner", "Visuals", "BotCorner")
    addSlider("Transparency", "Visuals", "BotTransparency", 0, 1, "", 2)
end
pages.Camera = function()
    makeSection("Camera")
    addToggle("Noclip", "Camera", "Noclip")
    addToggle("FreeCam", "Camera", "FreeCam")
    addSlider("Speed", "Camera", "FreeCamSpeed", 5, 120, "", 0)
    addSlider("Sensitivity", "Camera", "FreeCamSensitivity", 5, 60, "", 0)
    makeSection("Touch Pad · UI only")
    for _, key in ipairs({"▲","▼","◀","▶","+","−"}) do
        makeButton(key, function() end)
    end
end
pages.Misc = function()
    makeSection("Misc")
    addToggle("No Grass & Shadows", "Misc", "NoGrassShadows")
    addToggle("Anti Fog", "Misc", "AntiFog")
    addToggle("Fullbright", "Misc", "Fullbright")
    addToggle("Hide My Body", "Misc", "HideMyBody")
    addToggle("Stretch Screen", "Misc", "StretchScreen")
    addSlider("Stretch Ratio", "Misc", "StretchRatio", 0.2, 2, "", 2)
    addToggle("Fast Bullets", "Misc", "FastBullets")
    addDrop("Bullet Speed", "Misc", "BulletSpeed", {"500", "1000", "3000", "5000", "10000"})
    makeSection("System · mock states")
    addToggle("Bush Optimization", "Misc", "BushOptimization")
end
pages.Settings = function()
    makeSection("Settings")
    makeButton("Unload Cloud", function()
        if not alive then return end
        alive = false
        for _, connection in ipairs(connections) do pcall(function() connection:Disconnect() end) end
        for _, activeTween in ipairs(tweens) do pcall(function() activeTween:Cancel() end) end
        pcall(function() screen:Destroy() end)
    end)
    makeButton("Reset UI State", function()
        -- Сбрасывается только конфигурация интерфейса до стартовых значений.
        for group, values in pairs(Config) do
            for key, value in pairs(values) do
                if typeof(value) == "boolean" then values[key] = false end
            end
        end
    end)
end

local currentPage = nil
local navButtons = {}
local function selectPage(name)
    if currentPage == name then return end
    currentPage = name
    clearContent()
    for pageName, nav in pairs(navButtons) do
        tween(nav, 0.16, {BackgroundColor3 = pageName == name and Color3.fromRGB(55, 55, 62) or PANEL})
        nav.TextColor3 = pageName == name and WHITE or MUTED
    end
    pages[name]()
    contentScroll.CanvasPosition = Vector2.zero
    content.GroupTransparency = 1
    tween(content, 0.22, {GroupTransparency = 0})
end

for index, name in ipairs({"Combat", "Visuals", "Camera", "Misc", "Settings"}) do
    local nav = button(sidebar, name, UDim2.new(1, 0, 0, 34))
    nav.LayoutOrder = index
    nav.TextXAlignment = Enum.TextXAlignment.Left
    nav.TextSize = 12
    nav.TextColor3 = MUTED
    navButtons[name] = nav
    trackConnection(nav.MouseButton1Click:Connect(function() selectPage(name) end))
end
selectPage("Combat")

-- Drag главного окна и плавающей кнопки.
local function makeDraggable(handle, target)
    local dragging, dragStart, startPos = false, nil, nil
    trackConnection(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
        end
    end))
    trackConnection(handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end))
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
end
makeDraggable(topbar, main)
makeDraggable(floatButton, floatButton)

local isOpen = true
local function setOpen(state)
    if not alive or isOpen == state then return end
    isOpen = state
    if state then
        main.Visible = true
        mainScale.Scale = 0.94
        main.BackgroundTransparency = 1
        tween(mainScale, 0.24, {Scale = 1})
        tween(main, 0.24, {BackgroundTransparency = 0})
        preview.Visible = true
        preview.Position = UDim2.new(0.5, 380, 0.5, -130)
        tween(preview, 0.24, {Position = UDim2.new(0.5, 365, 0.5, -130), BackgroundTransparency = 0.05})
        floatButton.Visible = false
        watermark.Visible = true
        tween(watermark, 0.2, {BackgroundTransparency = 0.08})
    else
        tween(mainScale, 0.2, {Scale = 0.94})
        tween(main, 0.2, {BackgroundTransparency = 1})
        tween(preview, 0.2, {Position = UDim2.new(0.5, 380, 0.5, -130), BackgroundTransparency = 1})
        tween(watermark, 0.2, {BackgroundTransparency = 1})
        task.delay(0.21, function()
            if alive and not isOpen then
                main.Visible = false
                preview.Visible = false
                watermark.Visible = false
                floatButton.Visible = true
                floatScale.Scale = 0.7
                tween(floatScale, 0.2, {Scale = 1})
            end
        end)
    end
end
trackConnection(close.MouseButton1Click:Connect(function() setOpen(false) end))
trackConnection(floatButton.MouseButton1Click:Connect(function() setOpen(true) end))
trackConnection(UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then setOpen(not isOpen) end
end))

-- Watermark и демонстрационный preview обновляются без доступа к игровому миру.
local frameCount, fps, lastFpsUpdate = 0, 60, os.clock()
trackConnection(RunService.RenderStepped:Connect(function(dt)
    if not alive then return end
    frameCount += 1
    if os.clock() - lastFpsUpdate >= 1 then
        fps = frameCount
        frameCount = 0
        lastFpsUpdate = os.clock()
        local clockText = os.date("%H:%M:%S")
        local username = LocalPlayer and LocalPlayer.Name or "Player"
        watermarkText.Text = string.format("Cloud  |  %s  |  FPS %d  |  %s  |  %s", username, fps, getPing(), clockText)
    end
    local t = os.clock()
    demoBox.Position = UDim2.fromOffset(66 + math.sin(t * 1.2) * 13, 47 + math.cos(t * 0.8) * 7)
    demoName.Position = UDim2.fromOffset(44 + math.sin(t * 1.2) * 13, 28 + math.cos(t * 0.8) * 7)
    demoHPBack.Position = UDim2.fromOffset(58 + math.sin(t * 1.2) * 13, 49 + math.cos(t * 0.8) * 7)
    demoDistance.Position = UDim2.fromOffset(75 + math.sin(t * 1.2) * 13, 166 + math.cos(t * 0.8) * 7)
    demoLine.Position = UDim2.fromOffset(94 + math.sin(t * 1.2) * 13, 212)
    demoHP.Size = UDim2.new(1, 0, 0.65 + (math.sin(t * 2) + 1) * 0.12, 0)
end))

-- Удаление при уничтожении GUI.
trackConnection(screen.Destroying:Connect(function()
    alive = false
    for _, connection in ipairs(connections) do pcall(function() connection:Disconnect() end) end
end))
