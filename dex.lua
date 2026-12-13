-- [TWKS] Cloud UI Script
-- Инициализация сервисов
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

-- Фолбэк для инжекторов (Delta, Synapse, Fluxus)
local ProtectGui = syn and syn.protect_gui or function() end
local GetHUI = gethui or function() return game:GetService("CoreGui") end

-- Конфигурация и состояние (все функции — заглушки)
local Config = {
    Combat = {
        Aimbot = { Enabled = false, FOV = 100, Target = "Head", TeamCheck = false, WallCheck = false, ShowFOV = false, FOVColor = "White", FOVTransparency = 0.5, FOVThickness = 1 },
        BotAimbot = { Enabled = false, MaxDist = 500, FOV = 100, ShowFOV = false, WallCheck = false }
    },
    Visuals = {
        ESP2D = { Enabled = false, Box = true, Name = true, HP = true, Distance = true, Outline = true, Fill = false, Color = "White", Thickness = 1, Corner = false, OutlineThickness = 1, FillTransparency = 0.5, MaxDist = 1000 },
        Skeleton = { Enabled = false, Color = "White", Thickness = 1, Outline = false, OutlineThickness = 1, MaxDist = 1000, RigType = "R15" },
        Chams = { Enabled = false, FillColor = "White", OutlineColor = "Black", Transparency = 0.5, MaxDist = 1000 },
        Lines = { Enabled = false, Color = "White", Thickness = 1, MaxDist = 1000 },
        DeathBackpack = { Chams = false, Lines = false, FillColor = "White", OutlineColor = "Black", Transparency = 0.5, LineColor = "White", LineThickness = 1, MaxDist = 100 },
        OreESP = { Enabled = false, Sulfur = true, Metal = true, Stone = true, Hemp = true, Lines = false, LineColor = "White", LineThickness = 1, IconSize = 32, MaxDist = 1000 },
        BotESP = { Enabled = false, Lines = false, MaxDist = 1000, Color = "White", Thickness = 1, Outline = false, Fill = false, Corner = false, Transparency = 0.5 }
    },
    Camera = {
        Noclip = false,
        FreeCam = { Enabled = false, Speed = 50, Sensitivity = 30 }
    },
    Misc = {
        NoGrassShadows = false,
        AntiFog = false,
        Fullbright = false,
        HideBody = false,
        Stretch = { Enabled = false, Ratio = 1.0 },
        FastBullets = { Enabled = false, Speed = 1000 }
    }
}

-- Состояние UI
local UIOpen = false
local ActiveTab = "Combat"
local UIElements = { Tabs = {} }

-- Утилиты
local function Tween(obj, time, props, style, dir)
    style = style or Enum.EasingStyle.Quint
    dir = dir or Enum.EasingDirection.Out
    return TweenService:Create(obj, TweenInfo.new(time, style, dir), props)
end

local Theme = {
    BG = Color3.fromRGB(15, 15, 15),
    BG2 = Color3.fromRGB(22, 22, 22),
    BG3 = Color3.fromRGB(30, 30, 30),
    Accent = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(200, 200, 200),
    TextDim = Color3.fromRGB(120, 120, 120),
    Border = Color3.fromRGB(35, 35, 35)
}

local function New(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Parent" then inst.Parent = v else inst[k] = v end
    end
    if parent then inst.Parent = parent end
    return inst
end

local function Corner(radius, parent)
    return New("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function Stroke(color, thickness, parent)
    return New("UIStroke", {Color = color or Theme.Border, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, parent)
end

-- Базовый ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CloudUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ProtectGui(ScreenGui)
ScreenGui.Parent = GetHUI()

-- Главное окно
local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 600, 0, 450),
    Position = UDim2.new(0.5, -300, 0.5, -225),
    BackgroundColor3 = Theme.BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false
}, ScreenGui)
Corner(12, Main)
Stroke(Theme.Border, 1, Main)

-- Топбар
local Topbar = New("Frame", {
    Name = "Topbar",
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = Theme.BG2,
    BorderSizePixel = 0
}, Main)
Corner(12, Topbar)
New("Frame", {Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12), BackgroundColor3 = Theme.BG2, BorderSizePixel = 0}, Topbar)

local Logo = New("ImageLabel", {
    Size = UDim2.new(0, 24, 0, 24),
    Position = UDim2.new(0, 12, 0.5, -12),
    BackgroundTransparency = 1,
    Image = "rbxassetid://103534451144540",
    ScaleType = Enum.ScaleType.Fit
}, Topbar)

New("TextLabel", {
    Size = UDim2.new(0, 100, 1, 0),
    Position = UDim2.new(0, 42, 0, 0),
    BackgroundTransparency = 1,
    Text = "Cloud",
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left
}, Topbar)

local CloseBtn = New("TextButton", {
    Size = UDim2.new(0, 40, 0, 40),
    Position = UDim2.new(1, -40, 0, 0),
    BackgroundTransparency = 1,
    Text = "✕",
    TextColor3 = Theme.TextDim,
    Font = Enum.Font.GothamBold,
    TextSize = 16
}, Topbar)

-- Контейнеры
local TabsContainer = New("Frame", {
    Size = UDim2.new(0, 140, 1, -40),
    Position = UDim2.new(0, 0, 0, 40),
    BackgroundColor3 = Theme.BG2,
    BorderSizePixel = 0
}, Main)
New("Frame", {Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(1, -12, 0, 0), BackgroundColor3 = Theme.BG, BorderSizePixel = 0}, TabsContainer)

local TabList = New("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -20),
    Position = UDim2.new(0, 0, 0, 10),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0
}, TabsContainer)
New("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, TabList)
New("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, TabList)

local ContentContainer = New("Frame", {
    Size = UDim2.new(1, -140, 1, -40),
    Position = UDim2.new(0, 140, 0, 40),
    BackgroundColor3 = Theme.BG,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Main)

-- Функции создания UI элементов
local function SelectTab(name)
    ActiveTab = name
    for _, tab in ipairs(UIElements.Tabs) do
        local isActive = tab.Name == name
        Tween(tab.Btn, 0.2, {BackgroundColor3 = isActive and Theme.BG3 or Theme.BG2, TextColor3 = isActive and Theme.Accent or Theme.TextDim}):Play()
        tab.Content.Visible = isActive
    end
end

local function CreateTab(name)
    local TabBtn = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Theme.BG2,
        Text = name,
        TextColor3 = Theme.TextDim,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        LayoutOrder = #UIElements.Tabs + 1
    }, TabList)
    Corner(6, TabBtn)
    
    local Content = New("ScrollingFrame", {
        Size = UDim2.new(1, -10, 1, -10),
        Position = UDim2.new(0, 5, 0, 5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.BG3,
        Visible = false,
        CanvasSize = UDim2.new(0, 0, 0, 0)
    }, ContentContainer)
    
    local Layout = New("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, Content)
    Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Content.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y + 10)
    end)
    New("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, Content)
    
    table.insert(UIElements.Tabs, {Btn = TabBtn, Content = Content, Name = name})
    TabBtn.MouseButton1Click:Connect(function() SelectTab(name) end)
    return Content
end

local function AddSection(parent, title)
    local Section = New("Frame", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1}, parent)
    New("TextLabel", {Size = UDim2.new(0, 100, 1, 0), BackgroundTransparency = 1, Text = title, TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, Section)
    New("Frame", {Size = UDim2.new(1, -105, 0, 1), Position = UDim2.new(0, 110, 0.5, 0), BackgroundColor3 = Theme.Border, BorderSizePixel = 0}, Section)
end

local function AddToggle(parent, text, stateRef, key)
    local Frame = New("Frame", {Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = Theme.BG2}, parent)
    Corner(6, Frame)
    New("TextLabel", {Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1, Text = text, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, Frame)
    
    local Indicator = New("Frame", {Size = UDim2.new(0, 28, 0, 14), Position = UDim2.new(1, -36, 0.5, -7), BackgroundColor3 = Theme.BG3}, Frame)
    Corner(7, Indicator)
    local Circle = New("Frame", {Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, 2, 0.5, -5), BackgroundColor3 = Theme.TextDim}, Indicator)
    Corner(5, Circle)
    
    local function Update()
        local val = stateRef[key]
        Tween(Indicator, 0.2, {BackgroundColor3 = val and Theme.Accent or Theme.BG3}):Play()
        Tween(Circle, 0.2, {Position = val and UDim2.new(0, 16, 0.5, -5) or UDim2.new(0, 2, 0.5, -5), BackgroundColor3 = val and Theme.BG or Theme.TextDim}):Play()
    end
    Update()
    
    Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            stateRef[key] = not stateRef[key]
            Update()
        end
    end)
end

local function AddSlider(parent, text, stateRef, key, min, max, step)
    step = step or 1
    local Frame = New("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Theme.BG2}, parent)
    Corner(6, Frame)
    New("TextLabel", {Size = UDim2.new(1, -40, 0, 20), Position = UDim2.new(0, 8, 0, 4), BackgroundTransparency = 1, Text = text, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, Frame)
    
    local ValText = New("TextLabel", {Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -48, 0, 4), BackgroundTransparency = 1, Text = tostring(stateRef[key]), TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right}, Frame)
    
    local SliderBG = New("Frame", {Size = UDim2.new(1, -16, 0, 6), Position = UDim2.new(0, 8, 0, 26), BackgroundColor3 = Theme.BG3}, Frame)
    Corner(3, SliderBG)
    local SliderFill = New("Frame", {Size = UDim2.new((stateRef[key]-min)/(max-min), 0, 1, 0), BackgroundColor3 = Theme.Accent}, SliderBG)
    Corner(3, SliderFill)
    
    local dragging = false
    local function UpdateSlider(input)
        local rel = math.clamp((input.Position.X - SliderBG.AbsolutePosition.X) / SliderBG.AbsoluteSize.X, 0, 1)
        local val = math.floor((min + (max - min) * rel) / step) * step
        if step < 1 then val = math.floor(val * 100) / 100 end
        stateRef[key] = val
        ValText.Text = tostring(val)
        Tween(SliderFill, 0.1, {Size = UDim2.new(rel, 0, 1, 0)}):Play()
    end
    
    SliderBG.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            UpdateSlider(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then UpdateSlider(input) end
    end)
end

local function AddDropdown(parent, text, stateRef, key, options)
    local Frame = New("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Theme.BG2, ClipsDescendants = true}, parent)
    Corner(6, Frame)
    New("TextLabel", {Size = UDim2.new(1, -80, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1, Text = text, TextColor3 = Theme.Text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, Frame)
    
    local Btn = New("TextButton", {Size = UDim2.new(0, 70, 0, 20), Position = UDim2.new(1, -76, 0.5, -10), BackgroundColor3 = Theme.BG3, Text = stateRef[key], TextColor3 = Theme.Accent, Font = Enum.Font.GothamBold, TextSize = 11}, Frame)
    Corner(4, Btn)
    
    local List = New("Frame", {Size = UDim2.new(1, -16, 0, 0), Position = UDim2.new(0, 8, 1, 4), BackgroundColor3 = Theme.BG3, Visible = false, ClipsDescendants = true}, Frame)
    Corner(4, List)
    New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, List)
    
    local open = false
    for i, opt in ipairs(options) do
        local OptBtn = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = opt,
            TextColor3 = Theme.Text,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            LayoutOrder = i
        }, List)
        OptBtn.MouseButton1Click:Connect(function()
            stateRef[key] = opt
            Btn.Text = opt
            open = false
            Tween(List, 0.2, {Size = UDim2.new(1, -16, 0, 0)}):Play()
            Tween(Frame, 0.2, {Size = UDim2.new(1, 0, 0, 28)}):Play()
            task.delay(0.2, function() List.Visible = false end)
        end)
    end
    
    Btn.MouseButton1Click:Connect(function()
        open = not open
        if open then
            List.Visible = true
            Tween(List, 0.2, {Size = UDim2.new(1, -16, 0, #options * 20)}):Play()
            Tween(Frame, 0.2, {Size = UDim2.new(1, 0, 0, 28 + #options * 20 + 8)}):Play()
        else
            Tween(List, 0.2, {Size = UDim2.new(1, -16, 0, 0)}):Play()
            Tween(Frame, 0.2, {Size = UDim2.new(1, 0, 0, 28)}):Play()
            task.delay(0.2, function() List.Visible = false end)
        end
    end)
end

-- Построение вкладок
local CombatTab = CreateTab("Combat")
AddSection(CombatTab, "Aimbot")
AddToggle(CombatTab, "Enabled", Config.Combat.Aimbot, "Enabled")
AddSlider(CombatTab, "FOV", Config.Combat.Aimbot, "FOV", 10, 800)
AddDropdown(CombatTab, "Target", Config.Combat.Aimbot, "Target", {"Head", "HRP", "UpperTorso"})
AddToggle(CombatTab, "Team Check", Config.Combat.Aimbot, "TeamCheck")
AddToggle(CombatTab, "Wall Check", Config.Combat.Aimbot, "WallCheck")
AddToggle(CombatTab, "Show FOV", Config.Combat.Aimbot, "ShowFOV")
AddDropdown(CombatTab, "FOV Color", Config.Combat.Aimbot, "FOVColor", {"White", "Red", "Green", "Cyan", "Purple"})
AddSlider(CombatTab, "FOV Transparency", Config.Combat.Aimbot, "FOVTransparency", 0, 1, 0.1)
AddSlider(CombatTab, "FOV Thickness", Config.Combat.Aimbot, "FOVThickness", 1, 5)

AddSection(CombatTab, "Bot Aimbot (Scientist)")
AddToggle(CombatTab, "Enabled", Config.Combat.BotAimbot, "Enabled")
AddSlider(CombatTab, "MaxDist", Config.Combat.BotAimbot, "MaxDist", 200, 1000)
AddSlider(CombatTab, "FOV", Config.Combat.BotAimbot, "FOV", 10, 800)
AddToggle(CombatTab, "Show FOV", Config.Combat.BotAimbot, "ShowFOV")
AddToggle(CombatTab, "Wall Check", Config.Combat.BotAimbot, "WallCheck")

local VisualsTab = CreateTab("Visuals")
AddSection(VisualsTab, "2D ESP")
AddToggle(VisualsTab, "Enabled", Config.Visuals.ESP2D, "Enabled")
AddToggle(VisualsTab, "Box", Config.Visuals.ESP2D, "Box")
AddToggle(VisualsTab, "Name", Config.Visuals.ESP2D, "Name")
AddToggle(VisualsTab, "HP", Config.Visuals.ESP2D, "HP")
AddToggle(VisualsTab, "Distance", Config.Visuals.ESP2D, "Distance")
AddToggle(VisualsTab, "Outline", Config.Visuals.ESP2D, "Outline")
AddToggle(VisualsTab, "Fill", Config.Visuals.ESP2D, "Fill")
AddDropdown(VisualsTab, "Color", Config.Visuals.ESP2D, "Color", {"White", "Red", "Green", "Cyan", "Purple", "Custom"})
AddSlider(VisualsTab, "Thickness", Config.Visuals.ESP2D, "Thickness", 1, 5)
AddToggle(VisualsTab, "Corner", Config.Visuals.ESP2D, "Corner")
AddSlider(VisualsTab, "Outline Thickness", Config.Visuals.ESP2D, "OutlineThickness", 1, 5)
AddSlider(VisualsTab, "Fill Transparency", Config.Visuals.ESP2D, "FillTransparency", 0, 1, 0.1)
AddSlider(VisualsTab, "MaxDist", Config.Visuals.ESP2D, "MaxDist", 200, 2500)

AddSection(VisualsTab, "Skeleton ESP")
AddToggle(VisualsTab, "Enabled", Config.Visuals.Skeleton, "Enabled")
AddDropdown(VisualsTab, "Color", Config.Visuals.Skeleton, "Color", {"White", "Red", "Green", "Cyan", "Purple"})
AddSlider(VisualsTab, "Thickness", Config.Visuals.Skeleton, "Thickness", 1, 5)
AddToggle(VisualsTab, "Outline", Config.Visuals.Skeleton, "Outline")
AddSlider(VisualsTab, "Outline Thickness", Config.Visuals.Skeleton, "OutlineThickness", 1, 5)
AddSlider(VisualsTab, "MaxDist", Config.Visuals.Skeleton, "MaxDist", 200, 2500)
AddDropdown(VisualsTab, "Rig Type", Config.Visuals.Skeleton, "RigType", {"R15", "R6"})

AddSection(VisualsTab, "Chams")
AddToggle(VisualsTab, "Enabled", Config.Visuals.Chams, "Enabled")
AddDropdown(VisualsTab, "Fill Color", Config.Visuals.Chams, "FillColor", {"White", "Red", "Green", "Cyan", "Purple"})
AddDropdown(VisualsTab, "Outline Color", Config.Visuals.Chams, "OutlineColor", {"Black", "White", "Red"})
AddSlider(VisualsTab, "Transparency", Config.Visuals.Chams, "Transparency", 0, 1, 0.1)
AddSlider(VisualsTab, "MaxDist", Config.Visuals.Chams, "MaxDist", 200, 2500)

local CameraTab = CreateTab("Camera")
AddSection(CameraTab, "Movement")
AddToggle(CameraTab, "Noclip", Config.Camera, "Noclip")
AddToggle(CameraTab, "FreeCam", Config.Camera.FreeCam, "Enabled")
AddSlider(CameraTab, "Speed", Config.Camera.FreeCam, "Speed", 5, 120)
AddSlider(CameraTab, "Sensitivity", Config.Camera.FreeCam, "Sensitivity", 5, 60)

local MiscTab = CreateTab("Misc")
AddSection(MiscTab, "Environment")
AddToggle(MiscTab, "No Grass & Shadows", Config.Misc, "NoGrassShadows")
AddToggle(MiscTab, "Anti Fog", Config.Misc, "AntiFog")
AddToggle(MiscTab, "Fullbright", Config.Misc, "Fullbright")
AddToggle(MiscTab, "Hide My Body", Config.Misc, "HideBody")
AddToggle(MiscTab, "Stretch Screen", Config.Misc.Stretch, "Enabled")
AddSlider(MiscTab, "Stretch Ratio", Config.Misc.Stretch, "Ratio", 0.2, 2.0, 0.1)
AddToggle(MiscTab, "Fast Bullets", Config.Misc.FastBullets, "Enabled")
AddDropdown(MiscTab, "Bullet Speed", Config.Misc.FastBullets, "Speed", {"500", "1000", "3000", "5000", "10000"})

local SettingsTab = CreateTab("Settings")
AddSection(SettingsTab, "System")
local UnloadBtn = New("TextButton", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundColor3 = Theme.BG2,
    Text = "Unload Cloud",
    TextColor3 = Theme.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 13
}, SettingsTab)
Corner(6, UnloadBtn)

-- Окно предпросмотра ESP
local Preview = New("Frame", {
    Name = "Preview",
    Size = UDim2.new(0, 200, 0, 250),
    BackgroundColor3 = Theme.BG2,
    BorderSizePixel = 0,
    Visible = false
}, ScreenGui)
Corner(12, Preview)
Stroke(Theme.Border, 1, Preview)

local FakeBox = New("Frame", {Size = UDim2.new(0.6, 0, 0.8, 0), Position = UDim2.new(0.2, 0, 0.1, 0), BackgroundTransparency = 1}, Preview)
Stroke(Theme.Accent, 1, FakeBox)
local FakeSkel = New("Frame", {Size = UDim2.new(0, 2, 0.5, 0), Position = UDim2.new(0.5, -1, 0.2, 0), BackgroundColor3 = Theme.Accent}, Preview)
local FakeHead = New("Frame", {Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0.5, -5, 0.15, 0), BackgroundTransparency = 1}, Preview)
Stroke(Theme.Accent, 1, FakeHead)
Corner(5, FakeHead)

-- Watermark
local Watermark = New("Frame", {
    Name = "Watermark",
    Size = UDim2.new(0, 220, 0, 30),
    Position = UDim2.new(0, 10, 0, 10),
    BackgroundColor3 = Theme.BG2,
BorderSizePixel = 0,
    Visible = false
}, ScreenGui)
Corner(8, Watermark)
Stroke(Theme.Border, 1, Watermark)

local WMLogo = New("ImageLabel", {
    Size = UDim2.new(0, 20, 0, 20),
    Position = UDim2.new(0, 5, 0.5, -10),
    BackgroundTransparency = 1,
    Image = "rbxassetid://103534451144540"
}, Watermark)

local WMText = New("TextLabel", {
    Size = UDim2.new(1, -30, 1, 0),
    Position = UDim2.new(0, 30, 0, 0),
    BackgroundTransparency = 1,
    Text = "Cloud | user | 60 fps | 20 ms | 12:00:00",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, Watermark)

-- Плавающая иконка
local Icon = New("ImageButton", {
    Name = "Icon",
    Size = UDim2.new(0, 50, 0, 50),
    Position = UDim2.new(0, 20, 0.5, -25),
    BackgroundColor3 = Theme.BG2,
    Image = "rbxassetid://103534451144540",
    ScaleType = Enum.ScaleType.Fit
}, ScreenGui)
Corner(25, Icon)
Stroke(Theme.Border, 2, Icon)

-- Логика UI
local function ToggleMenu()
    UIOpen = not UIOpen
    if UIOpen then
        Main.Visible = true
        Preview.Visible = true
        Watermark.Visible = true
        Tween(Main, 0.3, {Size = UDim2.new(0, 600, 0, 450), Position = UDim2.new(0.5, -300, 0.5, -225)}):Play()
        Tween(Preview, 0.3, {Position = UDim2.new(0.5, 310, 0.5, -225)}):Play()
        Tween(Watermark, 0.3, {Position = UDim2.new(0, 10, 0, 10)}):Play()
        Tween(Icon, 0.2, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0, 45, 0.5, 0)}):Play()
    else
        Tween(Main, 0.3, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
        Tween(Preview, 0.3, {Position = UDim2.new(0.5, 300, 0.5, 0)}):Play()
        Tween(Watermark, 0.3, {Position = UDim2.new(0, -250, 0, 10)}):Play()
        Tween(Icon, 0.2, {Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 20, 0.5, -25)}):Play()
        task.delay(0.3, function()
            Main.Visible = false
            Preview.Visible = false
            Watermark.Visible = false
        end)
    end
end

CloseBtn.MouseButton1Click:Connect(ToggleMenu)
Icon.MouseButton1Click:Connect(ToggleMenu)

-- Перетаскивание главного окна
local dragging, dragInput, dragStart, startPos
Topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
Topbar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Tween(Main, 0.05, {Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)}, Enum.EasingStyle.Linear):Play()
        Tween(Preview, 0.05, {Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X + 610, startPos.Y.Scale, startPos.Y.Offset + delta.Y)}, Enum.EasingStyle.Linear):Play()
    end
end)

-- Перетаскивание иконки
local iconDrag, iconStart, iconPos
Icon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        iconDrag = true
        iconStart = input.Position
        iconPos = Icon.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then iconDrag = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if iconDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - iconStart
        Icon.Position = UDim2.new(iconPos.X.Scale, iconPos.X.Offset + delta.X, iconPos.Y.Scale, iconPos.Y.Offset + delta.Y)
    end
end)

-- Хоткей RightShift
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        ToggleMenu()
    end
end)

-- Рендер-цикл для watermark и анимации preview
RunService.RenderStepped:Connect(function()
    if UIOpen then
        local fps = math.floor(1 / RunService.RenderStepped:Wait())
        local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        local time = os.date("%H:%M:%S")
        local user = LocalPlayer.Name
        WMText.Text = string.format("Cloud | %s | %d fps | %d ms | %s", user, fps, ping, time)
        
        -- Анимация скелета в preview (имитация дыхания/движения)
        local offset = math.sin(tick() * 2) * 0.02
        FakeSkel.Position = UDim2.new(0.5, -1, 0.2 + offset, 0)
    end
end)

-- Unload логика
UnloadBtn.MouseButton1Click:Connect(function()
    Tween(Main, 0.3, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    Tween(Preview, 0.3, {Position = UDim2.new(0.5, 300, 0.5, 0)}):Play()
    Tween(Watermark, 0.3, {Position = UDim2.new(0, -250, 0, 10)}):Play()
    Tween(Icon, 0.2, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0, 45, 0.5, 0)}):Play()
    task.delay(0.3, function()
        ScreenGui:Destroy()
    end
end)

-- Инициализация первой вкладки
SelectTab("Combat")