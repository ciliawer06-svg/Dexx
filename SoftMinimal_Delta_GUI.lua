--[[
    SOFT MINIMAL — visual-only menu scaffold
    Target: Roblox Lua / Delta Executor (Android)
    This file creates only a GUI. It does NOT implement ESP, Aimbot,
    Noclip, FreeCam, Chams, Skeleton, Lines, or any game manipulation.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove an earlier copy if the script is re-executed.
local old = playerGui:FindFirstChild("SoftMinimalMenu")
if old then old:Destroy() end

local LOGO = "rbxassetid://103534451144540"
local VERSION = "1.0"
local ACCENT = Color3.fromRGB(245, 245, 245)
local BG = Color3.fromRGB(13, 13, 15)
local PANEL = Color3.fromRGB(20, 20, 23)
local CARD = Color3.fromRGB(28, 28, 32)
local MUTED = Color3.fromRGB(145, 145, 153)
local LINE = Color3.fromRGB(43, 43, 48)

local gui = Instance.new("ScreenGui")
gui.Name = "SoftMinimalMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = object
    return c
end

local function stroke(object, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or LINE
    s.Transparency = transparency or 0
    s.Thickness = 1
    s.Parent = object
    return s
end

local function tween(object, info, props)
    local t = TweenService:Create(object, info, props)
    t:Play()
    return t
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

-- Floating open button
local openButton = make("ImageButton", {
    Name = "OpenButton",
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.new(0, 16, 0.5, -24),
    BackgroundColor3 = PANEL,
    AutoButtonColor = false,
    Image = LOGO,
    ScaleType = Enum.ScaleType.Fit,
}, gui)
corner(openButton, 14)
stroke(openButton, LINE, 0.15)

-- Main panel
local main = make("Frame", {
    Name = "Main",
    Size = UDim2.new(0.78, 0, 0.74, 0),
    Position = UDim2.new(0.5, 0, 0.5, 12),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = BG,
    Visible = false,
    ClipsDescendants = true,
}, gui)
corner(main, 18)
stroke(main, LINE, 0.05)
make("UISizeConstraint", {
    MinSize = Vector2.new(300, 330),
    MaxSize = Vector2.new(650, 620),
}, main)

-- Header
local header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
}, main)
local logo = make("ImageLabel", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(0, 15, 0.5, -15),
    BackgroundTransparency = 1,
    Image = LOGO,
    ScaleType = Enum.ScaleType.Fit,
}, header)
local title = make("TextLabel", {
    Position = UDim2.new(0, 54, 0, 8),
    Size = UDim2.new(1, -110, 0, 23),
    BackgroundTransparency = 1,
    Text = "SOFT MINIMAL",
    TextColor3 = ACCENT,
    Font = Enum.Font.GothamSemibold,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)
local subtitle = make("TextLabel", {
    Position = UDim2.new(0, 54, 0, 30),
    Size = UDim2.new(1, -110, 0, 16),
    BackgroundTransparency = 1,
    Text = "Visual interface  •  v" .. VERSION,
    TextColor3 = MUTED,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)
local close = make("TextButton", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -46, 0.5, -17),
    BackgroundColor3 = CARD,
    Text = "×",
    TextColor3 = ACCENT,
    Font = Enum.Font.Gotham,
    TextSize = 23,
    AutoButtonColor = false,
}, header)
corner(close, 10)

-- Body / sidebar / content
local body = make("Frame", {
    Position = UDim2.new(0, 0, 0, 58),
    Size = UDim2.new(1, 0, 1, -58),
    BackgroundTransparency = 1,
}, main)

local sidebar = make("Frame", {
    Size = UDim2.new(0.27, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(17, 17, 20),
    BorderSizePixel = 0,
}, body)
local sidePadding = make("UIPadding", {
    PaddingTop = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 9),
}, sidebar)
local sideLayout = make("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebar)

local content = make("Frame", {
    Position = UDim2.new(0.27, 0, 0, 0),
    Size = UDim2.new(0.73, 0, 1, 0),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
}, body)
local contentPadding = make("UIPadding", {
    PaddingTop = UDim.new(0, 14),
    PaddingBottom = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 13),
    PaddingRight = UDim.new(0, 13),
}, content)

local pages = {}
local navButtons = {}
local selectedTab = nil

local function notify(message)
    local toast = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 14),
        Size = UDim2.new(0.7, 0, 0, 34),
        BackgroundColor3 = CARD,
        Text = message,
        TextColor3 = ACCENT,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextWrapped = true,
        ZIndex = 20,
    }, gui)
    corner(toast, 10)
    stroke(toast, LINE, 0.1)
    task.delay(4, function()
        if toast and toast.Parent then
            tween(toast, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextTransparency = 1})
            task.wait(0.22)
            toast:Destroy()
        end
    end)
end

local function createPage(name)
    local page = make("ScrollingFrame", {
        Name = name .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = MUTED,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    make("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    pages[name] = page
    return page
end

local function addSection(page, text)
    local label = make("TextLabel", {
        Size = UDim2.new(1, -2, 0, 22),
        BackgroundTransparency = 1,
        Text = string.upper(text),
        TextColor3 = MUTED,
        Font = Enum.Font.GothamSemibold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, page)
    return label
end

local function addToggle(page, labelText, defaultValue)
    local row = make("Frame", {
        Size = UDim2.new(1, -2, 0, 48),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
    }, page)
    corner(row, 10)
    local label = make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -66, 1, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = ACCENT,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local track = make("TextButton", {
        Size = UDim2.fromOffset(38, 21),
        Position = UDim2.new(1, -49, 0.5, -10),
        BackgroundColor3 = defaultValue and Color3.fromRGB(225,225,225) or Color3.fromRGB(65,65,72),
        Text = "",
        AutoButtonColor = false,
    }, row)
    corner(track, 20)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(15, 15),
        Position = defaultValue and UDim2.new(1, -18, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = defaultValue and BG or ACCENT,
    }, track)
    corner(knob, 20)
    local value = defaultValue or false
    track.MouseButton1Click:Connect(function()
        value = not value
        tween(track, TweenInfo.new(0.16), {
            BackgroundColor3 = value and Color3.fromRGB(225,225,225) or Color3.fromRGB(65,65,72)
        })
        tween(knob, TweenInfo.new(0.16), {
            Position = value and UDim2.new(1, -18, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
            BackgroundColor3 = value and BG or ACCENT
        })
        -- Visual-only state. No game function is called.
    end)
    return row
end

local function addSlider(page, labelText, minValue, maxValue, initial)
    local row = make("Frame", {
        Size = UDim2.new(1, -2, 0, 65),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
    }, page)
    corner(row, 10)
    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 7),
        Size = UDim2.new(0.7, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = ACCENT,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local valueLabel = make("TextLabel", {
        Position = UDim2.new(1, -52, 0, 7),
        Size = UDim2.fromOffset(40, 18),
        BackgroundTransparency = 1,
        Text = tostring(initial),
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local bar = make("Frame", {
        Position = UDim2.new(0, 12, 0, 39),
        Size = UDim2.new(1, -24, 0, 5),
        BackgroundColor3 = Color3.fromRGB(61,61,67),
        BorderSizePixel = 0,
    }, row)
    corner(bar, 5)
    local ratio = math.clamp((initial-minValue)/(maxValue-minValue), 0, 1)
    local fill = make("Frame", {
        Size = UDim2.new(ratio, 0, 1, 0),
        BackgroundColor3 = ACCENT,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 5)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.new(ratio, -6, 0.5, -6),
        BackgroundColor3 = ACCENT,
    }, bar)
    corner(knob, 10)
    local dragging = false
    local function update(x)
        local r = math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(minValue + (maxValue-minValue)*r + 0.5)
        valueLabel.Text = tostring(val)
        fill.Size = UDim2.new(r, 0, 1, 0)
        knob.Position = UDim2.new(r, -6, 0.5, -6)
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return row
end

local function addDropdown(page, labelText, options)
    local holder = make("Frame", {
        Size = UDim2.new(1, -2, 0, 48),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, page)
    corner(holder, 10)
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, holder)
    local label = make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(0.58, 0, 0, 48),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = ACCENT,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)
    local selected = make("TextLabel", {
        Position = UDim2.new(0.55, 0, 0, 0),
        Size = UDim2.new(0.36, -8, 0, 48),
        BackgroundTransparency = 1,
        Text = options[1],
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, button)
    local arrow = make("TextLabel", {
        Position = UDim2.new(1, -25, 0, 0),
        Size = UDim2.fromOffset(18, 48),
        BackgroundTransparency = 1,
        Text = "⌄",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 16,
    }, button)
    local optionButtons = {}
    for i, option in ipairs(options) do
        local opt = make("TextButton", {
            Position = UDim2.new(0, 8, 0, 48 + (i-1)*34),
            Size = UDim2.new(1, -16, 0, 30),
            BackgroundColor3 = PANEL,
            Text = option,
            TextColor3 = ACCENT,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            AutoButtonColor = false,
        }, holder)
        corner(opt, 7)
        opt.MouseButton1Click:Connect(function()
            selected.Text = option
            holder:TweenSize(UDim2.new(1, -2, 0, 48), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.16, true)
        end)
        table.insert(optionButtons, opt)
    end
    button.MouseButton1Click:Connect(function()
        local expanded = holder.Size.Y.Offset > 48
        holder:TweenSize(UDim2.new(1, -2, 0, expanded and 48 or 48 + #options*34), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.16, true)
    end)
    return holder
end

local function addColorRow(page, labelText, hex)
    local row = make("Frame", {
        Size = UDim2.new(1, -2, 0, 48),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
    }, page)
    corner(row, 10)
    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -90, 1, 0),
        BackgroundTransparency = 1,
        Text = labelText .. "  (visual preset)",
        TextColor3 = ACCENT,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local swatch = make("Frame", {
        Position = UDim2.new(1, -67, 0.5, -11),
        Size = UDim2.fromOffset(42, 22),
        BackgroundColor3 = Color3.fromHex(hex),
    }, row)
    corner(swatch, 7)
    stroke(swatch, Color3.fromRGB(100,100,105), 0.2)
    return row
end

local function addNav(name, icon, order)
    local button = make("TextButton", {
        Name = name .. "Button",
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundColor3 = PANEL,
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = order,
    }, sidebar)
    corner(button, 9)
    local iconLabel = make("TextLabel", {
        Position = UDim2.new(0, 8, 0, 0),
        Size = UDim2.fromOffset(23, 39),
        BackgroundTransparency = 1,
        Text = icon,
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 14,
    }, button)
    local textLabel = make("TextLabel", {
        Position = UDim2.new(0, 33, 0, 0),
        Size = UDim2.new(1, -38, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)
    navButtons[name] = {button=button, icon=iconLabel, text=textLabel}
    button.MouseButton1Click:Connect(function()
        if selectedTab == name then return end
        if selectedTab and pages[selectedTab] then pages[selectedTab].Visible = false end
        selectedTab = name
        pages[name].Visible = true
        for tab, parts in pairs(navButtons) do
            local active = tab == name
            tween(parts.button, TweenInfo.new(0.16), {
                BackgroundTransparency = active and 0 or 1,
                BackgroundColor3 = active and CARD or PANEL,
            })
            parts.text.TextColor3 = active and ACCENT or MUTED
            parts.icon.TextColor3 = active and ACCENT or MUTED
        end
        pages[name].ScrollPosition = Vector2.new(0,0)
    end)
end

local tabs = {
    {"Home", "⌂"},
    {"ESP", "◎"},
    {"Combat", "◈"},
    {"Player", "◇"},
    {"World", "☼"},
    {"Misc", "⋯"},
    {"Configs", "▤"},
    {"Settings", "⚙"},
}
for i, tab in ipairs(tabs) do
    createPage(tab[1])
    addNav(tab[1], tab[2], i)
end

-- Home
do
    local p = pages.Home
    local hero = make("Frame", {
        Size = UDim2.new(1, -2, 0, 122),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
    }, p)
    corner(hero, 12)
    make("ImageLabel", {
        Position = UDim2.new(0, 14, 0, 14),
        Size = UDim2.fromOffset(42, 42),
        BackgroundTransparency = 1,
        Image = LOGO,
        ScaleType = Enum.ScaleType.Fit,
    }, hero)
    make("TextLabel", {
        Position = UDim2.new(0, 14, 0, 66),
        Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1,
        Text = "SOFT MINIMAL",
        TextColor3 = ACCENT,
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, hero)
    make("TextLabel", {
        Position = UDim2.new(0, 14, 0, 88),
        Size = UDim2.new(1, -28, 0, 24),
        BackgroundTransparency = 1,
        Text = "Mobile interface • Visual controls only",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, hero)
    addSection(p, "Information")
    addToggle(p, "Show interface hints", true)
    addToggle(p, "Compact spacing", false)
end

-- ESP tab: visual mock controls only
do
    local p = pages.ESP
    addSection(p, "ESP • visual controls only")
    addToggle(p, "ESP master (UI state)", false)
    addToggle(p, "Players filter", true)
    addToggle(p, "Mobs filter", true)
    addToggle(p, "Monsters filter", true)
    addToggle(p, "2D Box option", false)
    addToggle(p, "Skeleton option", false)
    addToggle(p, "Chams option", false)
    addToggle(p, "Lines option", false)
    addDropdown(p, "Box style", {"Corner", "Full", "3D"})
    addSlider(p, "Line thickness", 1, 5, 2)
    addSlider(p, "Max distance", 50, 1000, 250)
    addColorRow(p, "ESP color", "FFFFFF")
    addColorRow(p, "Enemy color", "D6D6D6")
end

-- Combat tab: no targeting logic
do
    local p = pages.Combat
    addSection(p, "Combat • interface placeholders")
    addToggle(p, "Aimbot option (visual only)", false)
    addToggle(p, "Bot Aim option (visual only)", false)
    addSlider(p, "FOV display size", 20, 300, 90)
    addSlider(p, "Smoothness display", 1, 20, 5)
    addDropdown(p, "Target label", {"Players", "Bots", "All"})
end

-- Player tab: no movement manipulation
do
    local p = pages.Player
    addSection(p, "Player • interface placeholders")
    addToggle(p, "FreeCam option (visual only)", false)
    addToggle(p, "Noclip option (visual only)", false)
    addSlider(p, "Camera speed display", 1, 100, 25)
    addSlider(p, "Movement value display", 1, 100, 16)
end

-- World
do
    local p = pages.World
    addSection(p, "World • visual presets")
    addToggle(p, "Lighting preset enabled", false)
    addDropdown(p, "Lighting preset", {"Default", "Bright", "Soft", "Dark"})
    addSlider(p, "Brightness value", 0, 10, 2)
    addSlider(p, "Time value", 0, 24, 14)
    addColorRow(p, "Ambient preset", "B8B8B8")
end

-- Misc
do
    local p = pages.Misc
    addSection(p, "Miscellaneous")
    addToggle(p, "Show notifications", true)
    addToggle(p, "UI animations", true)
    addToggle(p, "Remember open tab", false)
    addDropdown(p, "UI scale", {"Small", "Default", "Large"})
end

-- Configs: local in-memory visual presets only
do
    local p = pages.Configs
    addSection(p, "Interface presets")
    addToggle(p, "Auto-load visual settings", false)
    addDropdown(p, "Preset", {"Default", "Minimal", "High contrast"})
    local save = make("TextButton", {
        Size = UDim2.new(1, -2, 0, 42),
        BackgroundColor3 = CARD,
        Text = "Save interface preset",
        TextColor3 = ACCENT,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        AutoButtonColor = false,
    }, p)
    corner(save, 10)
    save.MouseButton1Click:Connect(function()
        notify("Visual preset saved for this session.")
    end)
    local load = make("TextButton", {
        Size = UDim2.new(1, -2, 0, 42),
        BackgroundColor3 = CARD,
        Text = "Load interface preset",
        TextColor3 = ACCENT,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        AutoButtonColor = false,
    }, p)
    corner(load, 10)
    load.MouseButton1Click:Connect(function()
        notify("Visual preset loaded for this session.")
    end)
    addSection(p, "Note")
    local note = make("TextLabel", {
        Size = UDim2.new(1, -2, 0, 52),
        BackgroundTransparency = 1,
        Text = "This demo stores no game settings and does not save to disk.",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, p)
end

-- Settings
do
    local p = pages.Settings
    addSection(p, "Menu settings")
    addToggle(p, "Open button visible", true)
    addToggle(p, "Soft transitions", true)
    addDropdown(p, "Theme", {"Soft Minimal", "Pure Black", "Graphite"})
    addSlider(p, "Menu opacity", 70, 100, 100)
    addSection(p, "About")
    local about = make("TextLabel", {
        Size = UDim2.new(1, -2, 0, 50),
        BackgroundTransparency = 1,
        Text = "Soft Minimal • v" .. VERSION .. "\nStandalone visual GUI scaffold.",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, p)
end

-- Default tab
navButtons.Home.button:Activate()

local isOpen = false
local function setOpen(state)
    isOpen = state
    if state then
        main.Visible = true
        main.BackgroundTransparency = 1
        main.Position = UDim2.new(0.5, 0, 0.5, 12)
        tween(main, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0,
            Position = UDim2.new(0.5, 0, 0.5, 0),
        })
    else
        local t = tween(main, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, 0, 0.5, 10),
        })
        t.Completed:Connect(function()
            if not isOpen then main.Visible = false end
        end)
    end
end

openButton.MouseButton1Click:Connect(function() setOpen(not isOpen) end)
close.MouseButton1Click:Connect(function() setOpen(false) end)

-- Optional drag support is intentionally omitted: menu stays fixed as requested.
notify("Soft Minimal loaded • visual-only interface")
