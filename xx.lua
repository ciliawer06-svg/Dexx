--[[
    SOFT MINIMAL — visual-only menu scaffold
    Target: Roblox Lua / Delta Executor (Android)
    Adapted for mobile touch, Delta-safe, split into 150-line chunks.
    This file creates only a GUI. It does NOT implement ESP, Aimbot,
    Noclip, FreeCam, Chams, Skeleton, Lines, or any game manipulation.
]]

-- ===== CHUNK 1 / lines 1-150 =====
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

-- Delta / mobile safe: tap-based UI, no hover, no right-click
local gui = Instance.new("ScreenGui")
gui.Name = "SoftMinimalMenu"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 10000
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

-- Floating open button (mobile-friendly: 56x56 minimum touch target)
local openButton = make("ImageButton", {
    Name = "OpenButton",
    Size = UDim2.fromOffset(56, 56),
    Position = UDim2.new(0, 14, 0.5, -28),
    BackgroundColor3 = PANEL,
    AutoButtonColor = false,
    Image = LOGO,
    ScaleType = Enum.ScaleType.Fit,
    Active = true,
}, gui)
corner(openButton, 16)
stroke(openButton, LINE, 0.15)
openButton.Active = true
openButton.ZIndex = 100
openButton.Draggable = false
openButton.Active = true
openButton.ZIndex = 50

-- Main panel (mobile: wider scale, smaller min, fits phones)
local main = make("Frame", {
    Name = "Main",
    Size = UDim2.new(0.92, 0, 0.78, 0),
    Position = UDim2.new(0.5, 0, 0.5, 12),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = BG,
    Visible = false,
    ClipsDescendants = true,
    Active = true,
}, gui)
corner(main, 18)
stroke(main, LINE, 0.05)
make("UISizeConstraint", {
    MinSize = Vector2.new(280, 320),
    MaxSize = Vector2.new(560, 720),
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
    Size = UDim2.fromOffset(44, 44),
    Position = UDim2.new(1, -56, 0.5, -22),
    BackgroundColor3 = CARD,
    Text = "×",
    TextColor3 = ACCENT,
    Font = Enum.Font.Gotham,
    TextSize = 23,
    AutoButtonColor = false,
    Active = true,
}, header)
corner(close, 12)
-- ===== CHUNK 2 / lines 151-300 =====
-- Body / sidebar / content
local body = make("Frame", {
    Position = UDim2.new(0, 0, 0, 58),
    Size = UDim2.new(1, 0, 1, -58),
    BackgroundTransparency = 1,
}, main)

-- Mobile: sidebar wider (34%) to keep tap targets usable
local sidebar = make("Frame", {
    Size = UDim2.new(0.34, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(17, 17, 20),
    BorderSizePixel = 0,
}, body)
make("UIPadding", {
    PaddingTop = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
}, sidebar)
make("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebar)

local content = make("Frame", {
    Position = UDim2.new(0.34, 0, 0, 0),
    Size = UDim2.new(0.66, 0, 1, 0),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
}, body)
make("UIPadding", {
    PaddingTop = UDim.new(0, 14),
    PaddingBottom = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 12),
    PaddingRight = UDim.new(0, 12),
}, content)

local pages = {}
local navButtons = {}
local selectedTab = nil

local function notify(message)
    local toast = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 14),
        Size = UDim2.new(0.8, 0, 0, 38),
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
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = MUTED,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
        Active = true,
    }, content)
    make("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    pages[name] = page
    return page
end

local function addSection(page, text)
    return make("TextLabel", {
        Size = UDim2.new(1, -2, 0, 22),
        BackgroundTransparency = 1,
        Text = string.upper(text),
        TextColor3 = MUTED,
        Font = Enum.Font.GothamSemibold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, page)
end

local function addToggle(page, labelText, defaultValue)
    -- Mobile: taller row (54px) for comfortable tapping
    local row = make("Frame", {
        Size = UDim2.new(1, -2, 0, 54),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
    }, page)
    corner(row, 10)
    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -78, 1, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = ACCENT,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local track = make("TextButton", {
        Size = UDim2.fromOffset(46, 26),
        Position = UDim2.new(1, -58, 0.5, -13),
        BackgroundColor3 = defaultValue and Color3.fromRGB(225,225,225) or Color3.fromRGB(65,65,72),
        Text = "",
        AutoButtonColor = false,
        Active = true,
    }, row)
    corner(track, 20)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = defaultValue and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 4, 0.5, -9),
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
            Position = value and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 4, 0.5, -9),
            BackgroundColor3 = value and BG or ACCENT
        })
    end)
    return row
end
-- ===== CHUNK 3 / lines 301-450 =====
local function addSlider(page, labelText, minValue, maxValue, initial)
    -- Mobile: slider bar taller + bigger knob for touch accuracy
    local row = make("Frame", {
        Size = UDim2.new(1, -2, 0, 74),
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
        Position = UDim2.new(1, -56, 0, 7),
        Size = UDim2.fromOffset(44, 18),
        BackgroundTransparency = 1,
        Text = tostring(initial),
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)

    -- Touch hitbox frame (invisible, tall) wraps visual bar
    local hitbox = make("TextButton", {
        Position = UDim2.new(0, 12, 0, 34),
        Size = UDim2.new(1, -24, 0, 32),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Active = true,
    }, row)

    local bar = make("Frame", {
        Position = UDim2.new(0, 0, 0.5, -3),
        Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = Color3.fromRGB(61,61,67),
        BorderSizePixel = 0,
    }, hitbox)
    corner(bar, 6)
    local ratio = math.clamp((initial-minValue)/(maxValue-minValue), 0, 1)
    local fill = make("Frame", {
        Size = UDim2.new(ratio, 0, 1, 0),
        BackgroundColor3 = ACCENT,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 6)
    local knob = make("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(ratio, -8, 0.5, -8),
        BackgroundColor3 = ACCENT,
    }, bar)
    corner(knob, 12)

    local dragging = false
    local function update(x)
        local r = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(minValue + (maxValue-minValue)*r + 0.5)
        valueLabel.Text = tostring(val)
        fill.Size = UDim2.new(r, 0, 1, 0)
        knob.Position = UDim2.new(r, -8, 0.5, -8)
    end
    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return row
end

local function addDropdown(page, labelText, options)
    local holder = make("Frame", {
        Size = UDim2.new(1, -2, 0, 54),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, page)
    corner(holder, 10)
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Active = true,
    }, holder)
-- ===== CHUNK 4 / lines 451-600 =====
    local label = make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(0.58, 0, 0, 54),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = ACCENT,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, button)
    local selected = make("TextLabel", {
        Position = UDim2.new(0.55, 0, 0, 0),
        Size = UDim2.new(0.36, -8, 0, 54),
        BackgroundTransparency = 1,
        Text = options[1],
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, button)
    make("TextLabel", {
        Position = UDim2.new(1, -25, 0, 0),
        Size = UDim2.fromOffset(18, 54),
        BackgroundTransparency = 1,
        Text = "⌄",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 16,
    }, button)

    for i, option in ipairs(options) do
        local opt = make("TextButton", {
            Position = UDim2.new(0, 8, 0, 54 + (i-1)*40),
            Size = UDim2.new(1, -16, 0, 36),
            BackgroundColor3 = PANEL,
            Text = option,
            TextColor3 = ACCENT,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            AutoButtonColor = false,
            Active = true,
        }, holder)
        corner(opt, 7)
        opt.MouseButton1Click:Connect(function()
            selected.Text = option
            holder:TweenSize(UDim2.new(1, -2, 0, 54),
                Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.16, true)
        end)
    end
    button.MouseButton1Click:Connect(function()
        local expanded = holder.Size.Y.Offset > 54
        holder:TweenSize(UDim2.new(1, -2, 0, expanded and 54 or 54 + #options*40),
            Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.16, true)
    end)
    return holder
end

local function addColorRow(page, labelText, hex)
    local row = make("Frame", {
        Size = UDim2.new(1, -2, 0, 54),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
    }, page)
    corner(row, 10)
    make("TextLabel", {
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -96, 1, 0),
        BackgroundTransparency = 1,
        Text = labelText .. "  (visual preset)",
        TextColor3 = ACCENT,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
    }, row)
    local swatch = make("Frame", {
        Position = UDim2.new(1, -73, 0.5, -13),
        Size = UDim2.fromOffset(48, 26),
        BackgroundColor3 = Color3.fromHex(hex),
    }, row)
    corner(swatch, 7)
    stroke(swatch, Color3.fromRGB(100,100,105), 0.2)
    return row
end

local function addNav(name, icon, order)
    -- Mobile: 44px row height, comfortable tap
    local button = make("TextButton", {
        Name = name .. "Button",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = PANEL,
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = order,
        Active = true,
    }, sidebar)
-- ===== CHUNK 5 / lines 601-750 =====
    corner(button, 9)
    local iconLabel = make("TextLabel", {
        Position = UDim2.new(0, 6, 0, 0),
        Size = UDim2.fromOffset(24, 44),
        BackgroundTransparency = 1,
        Text = icon,
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 14,
    }, button)
    local textLabel = make("TextLabel", {
        Position = UDim2.new(0, 32, 0, 0),
        Size = UDim2.new(1, -36, 1, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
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
        Size = UDim2.new(1, -2, 0, 130),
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
        Position = UDim2.new(0, 14, 0, 70),
        Size = UDim2.new(1, -28, 0, 20),
        BackgroundTransparency = 1,
        Text = "SOFT MINIMAL",
        TextColor3 = ACCENT,
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, hero)
    make("TextLabel", {
        Position = UDim2.new(0, 14, 0, 92),
        Size = UDim2.new(1, -28, 0, 26),
        BackgroundTransparency = 1,
        Text = "Mobile interface • Visual controls only",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
    }, hero)
    addSection(p, "Information")
    addToggle(p, "Show interface hints", true)
    addToggle(p, "Compact spacing", false)
end
-- ===== CHUNK 6 / lines 751-900 =====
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
        Size = UDim2.new(1, -2, 0, 48),
        BackgroundColor3 = CARD,
        Text = "Save interface preset",
        TextColor3 = ACCENT,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        AutoButtonColor = false,
        Active = true,
    }, p)
    corner(save, 10)
    save.MouseButton1Click:Connect(function()
        notify("Visual preset saved for this session.")
    end)
    local load = make("TextButton", {
        Size = UDim2.new(1, -2, 0, 48),
        BackgroundColor3 = CARD,
        Text = "Load interface preset",
        TextColor3 = ACCENT,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        AutoButtonColor = false,
        Active = true,
    }, p)
    corner(load, 10)
    load.MouseButton1Click:Connect(function()
        notify("Visual preset loaded for this session.")
    end)
    addSection(p, "Note")
    make("TextLabel", {
        Size = UDim2.new(1, -2, 0, 56),
        BackgroundTransparency = 1,
        Text = "This demo stores no game settings and does not save to disk.",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, p)
end
-- ===== CHUNK 7 / lines 901-1050 =====
-- Settings
do
    local p = pages.Settings
    addSection(p, "Menu settings")
    addToggle(p, "Open button visible", true)
    addToggle(p, "Soft transitions", true)
    addDropdown(p, "Theme", {"Soft Minimal", "Pure Black", "Graphite"})
    addSlider(p, "Menu opacity", 70, 100, 100)
    addSection(p, "About")
    make("TextLabel", {
        Size = UDim2.new(1, -2, 0, 54),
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

-- ===== FIX: open/close via InputBegan (Delta/Android safe) =====
local function onTap(obj, callback)
    local pressed = false
    obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            pressed = true
        end
    end)
    obj.InputEnded:Connect(function(input)
        if not pressed then return end
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            pressed = false
            callback()
        end
    end)
end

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
        main.ZIndex = 10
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

onTap(openButton, function() setOpen(not isOpen) end)
onTap(close, function() setOpen(false) end)

-- Mobile drag support: drag header to move panel
local dragStart, startPos, dragging = nil, nil, false
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

notify("Soft Minimal loaded • visual-only interface")

-- ============================================================
-- [FIX v2] Принудительно: меню открыто при запуске,
-- иконка draggable, тап по иконке открывает/закрывает меню.
-- ============================================================

-- 1) Убедимся, что ScreenGui поверх всего
pcall(function() gui.DisplayOrder = 10000 end)

-- 2) Принудительно открыть меню при запуске (минуя анимацию)
pcall(function()
    main.Visible = true
    main.BackgroundTransparency = 0
    main.Position = UDim2.new(0.5, 0, 0.5, 0)
    main.ZIndex = 10
    main.ClipsDescendants = false
end)

-- 3) Дёргаем первую вкладку, чтобы контент был виден
pcall(function()
    if navButtons and navButtons.Home and navButtons.Home.button then
        navButtons.Home.button:Activate()
    end
end)

-- 4) Принудительно ставим иконку поверх и активной
pcall(function()
    openButton.Visible = true
    openButton.Active = true
    openButton.ZIndex = 100
    openButton.Draggable = false
end)

-- 5) Универсальный тап-детектор
local function onTap(obj, callback)
    local pressed = false
    local startPos = nil
    obj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            pressed = true
            startPos = input.Position
        end
    end)
    obj.InputEnded:Connect(function(input)
        if not pressed then return end
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            pressed = false
            -- тап = сдвиг меньше 10px (чтобы не мешать перетаскиванию)
            local moved = startPos and (input.Position - startPos).Magnitude or 0
            if moved < 10 then
                callback()
            end
        end
    end)
end

-- 6) Перетаскивание иконки пальцем/мышью
pcall(function()
    local dragging = false
    local dragStart = nil
    local iconStartPos = nil

    openButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            iconStartPos = openButton.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            openButton.Position = UDim2.new(
                iconStartPos.X.Scale, iconStartPos.X.Offset + delta.X,
                iconStartPos.Y.Scale, iconStartPos.Y.Offset + delta.Y
            )
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end)

-- 7) Тап по иконке = toggle меню
pcall(function()
    local menuOpen = true
    onTap(openButton, function()
        menuOpen = not menuOpen
        main.Visible = menuOpen
        if menuOpen then
            main.BackgroundTransparency = 0
            main.Position = UDim2.new(0.5, 0, 0.5, 0)
            main.ZIndex = 10
        end
    end)
end)

-- 8) Кнопка × закрывает меню
pcall(function()
    onTap(close, function()
        main.Visible = false
    end)
end)

print("[SoftMinimal] fix v2 applied: menu open by default, icon draggable+toggle")
