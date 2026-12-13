-- ═══════════════════════════════════════════════════════════════════════════
-- CLOUD UI — Delta Executor (Roblox) — ЧАСТЬ 1/5
-- Сервисы, палитра, хелперы, корневой GUI, состояние (заглушки)
-- ═══════════════════════════════════════════════════════════════════════════
local Players       = game:GetService("Players")
local UIS           = game:GetService("UserInputService")
local RunService    = game:GetService("RunService")
local Lighting      = game:GetService("Lighting")
local Workspace     = game:GetService("Workspace")
local TweenService  = game:GetService("TweenService")
local LP            = Players.LocalPlayer
local Camera        = Workspace.CurrentCamera

local parentGui = (gethui and gethui()) or game:GetService("CoreGui")

-- ═══════════════ ПАЛИТРА ═══════════════
local C = {
    bg      = Color3.fromRGB(8, 8, 8),
    panel   = Color3.fromRGB(14, 14, 14),
    elem    = Color3.fromRGB(22, 22, 22),
    hover   = Color3.fromRGB(34, 34, 34),
    accent  = Color3.fromRGB(255, 255, 255),
    text    = Color3.fromRGB(240, 240, 240),
    dim     = Color3.fromRGB(110, 110, 110),
    stroke  = Color3.fromRGB(38, 38, 38),
}

local LOGO = "rbxassetid://103534451144540"

-- ═══════════════ ХЕЛПЕРЫ ═══════════════
local function new(class, props, parent)
    local o = Instance.new(class)
    if parent then o.Parent = parent end
    if props then for k, v in next, props do o[k] = v end end
    return o
end
local function corner(parent, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, parent) end
local function stroke(parent, c, t) return new("UIStroke", { Color = c or C.stroke, Thickness = t or 1 }, parent) end
local function tween(obj, props, time, style, dir)
    local t = TweenService:Create(obj,
        TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props)
    t:Play()
    return t
end

-- ═══════════════ КОРНЕВОЙ GUI ═══════════════
local Gui = new("ScreenGui", {
    Name = "CloudUI", ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = parentGui,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end

-- ═══════════════ СОСТОЯНИЕ (заглушки) ═══════════════
local State = {
    Aimbot = { enabled=false, fov=120, part="Head", team=true, wall=false, showFov=true,
               color=Color3.fromRGB(255,255,255), alpha=0.6, thick=1 },
    BotAim = { enabled=false, maxDist=1000, fov=120, showFov=true, wall=false },
    E2 = { enabled=false, box=true, name=true, hp=true, dist=true, outline=true, fill=false,
           mode="White", custom=Color3.fromRGB(255,255,255), thick=1, corner=0.25,
           outlineThick=2, fillAlpha=0.5, maxDist=2500 },
    Skeleton = { enabled=false, mode="White", custom=Color3.fromRGB(255,255,255),
                 thick=1.5, outline=true, outlineThick=3, maxDist=2500 },
    Chams = { enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.fromRGB(255,255,255),
              fillA=0.5, outlineA=0, maxDist=2500 },
    Lines = { enabled=false, color=Color3.fromRGB(255,255,255), thick=1, maxDist=2500 },
    Corpse = { chams=false, lines=false, fill=Color3.fromRGB(255,170,70),
               outline=Color3.fromRGB(255,255,255), fillA=0.45,
               lineColor=Color3.fromRGB(255,170,70), lineThick=1.5, maxDist=150 },
    Ore = { enabled=false, sulfur=true, metal=true, stone=true, hemp=true, lines=true,
            lineColor=Color3.fromRGB(0,0,0), lineThick=1, iconSize=24, maxDist=2500 },
    BotESP = { enabled=false, lines=false, maxDist=1000, mode="White",
               custom=Color3.fromRGB(255,255,255), thick=1, outline=true, outlineThick=2,
               fill=false, corner=0.25, fillAlpha=0.5 },
    Noclip = { enabled=false },
    FreeCam = { enabled=false, speed=42, sens=22 },
    Misc = { noGrass=false, antiFog=false, fullbright=false, hideBody=false,
             stretch=false, stretchRatio=0.65, fastBullets=false, bulletSpeed=3000 },
}
-- ═══════════════════════════════════════════════════════════════════════════
-- CLOUD UI — ЧАСТЬ 2/5
-- Главное окно, топбар, вкладки, UI-элементы
-- ═══════════════════════════════════════════════════════════════════════════
local W, H = 640, 440
local Main = new("Frame", {
    Parent = Gui, Size = UDim2.fromOffset(W, H),
    Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true,
})
corner(Main, 14); stroke(Main, C.stroke, 1)

local mainOpenTween
local function setMainVisible(v)
    if v then
        Main.Visible = true
        Main.Size = UDim2.fromOffset(W - 20, H - 20)
        mainOpenTween = tween(Main, { Size = UDim2.fromOffset(W, H) }, 0.22, Enum.EasingStyle.Back)
    else
        mainOpenTween = tween(Main, { Size = UDim2.fromOffset(W - 20, H - 20) }, 0.15)
        task.delay(0.15, function() if not Main.Visible then return end; Main.Visible = false end)
    end
end

-- Топбар
local TopBar = new("Frame", {
    Parent = Main, Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.bg, BorderSizePixel = 0,
})
corner(TopBar, 14)
local logoTop = new("ImageLabel", {
    Parent = TopBar, Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(0, 14, 0.5, -13),
    BackgroundTransparency = 1, Image = LOGO, ScaleType = Enum.ScaleType.Fit,
})
corner(logoTop, 13)
new("TextLabel", {
    Parent = TopBar, BackgroundTransparency = 1,
    Position = UDim2.new(0, 48, 0, 0), Size = UDim2.new(0, 200, 1, 0),
    Font = Enum.Font.GothamBold, Text = "CLOUD", TextColor3 = C.text,
    TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
})
local CloseBtn = new("TextButton", {
    Parent = TopBar, Size = UDim2.fromOffset(44, 44),
    Position = UDim2.new(1, -44, 0, 0), BackgroundColor3 = C.bg,
    Text = "×", TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 22,
    BorderSizePixel = 0, AutoButtonColor = false,
})
CloseBtn.MouseEnter:Connect(function() tween(CloseBtn, { TextColor3 = C.accent }, 0.15) end)
CloseBtn.MouseLeave:Connect(function() tween(CloseBtn, { TextColor3 = C.dim }, 0.15) end)

-- Тело
local sidebarW = 150
local Body = new("Frame", {
    Parent = Main, Size = UDim2.new(1, 0, 1, -44),
    Position = UDim2.new(0, 0, 0, 44), BackgroundTransparency = 1,
})
local Sidebar = new("Frame", {
    Parent = Body, Size = UDim2.new(0, sidebarW, 1, 0),
    BackgroundColor3 = C.panel, BorderSizePixel = 0,
})
corner(Sidebar, 12)
new("UIPadding", {
    PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
}, Sidebar)
local SideList = new("Frame", { Parent = Sidebar, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 })
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, SideList)
local Right = new("Frame", {
    Parent = Body, Size = UDim2.new(1, -(sidebarW + 18), 1, -16),
    Position = UDim2.new(0, sidebarW + 10, 0, 8), BackgroundTransparency = 1,
})
local PageHost = new("Frame", { Parent = Right, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 })

-- Вкладки
local tabs = {}
local activeTab = nil
local function makeTab(name)
    local btn = new("TextButton", {
        Parent = SideList, Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.panel, Text = name, Font = Enum.Font.Gotham,
        TextSize = 13, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0, AutoButtonColor = false,
    })
    corner(btn, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, btn)
    local page = new("Frame", {
        Parent = PageHost, Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1, Visible = false,
    })
    local scroll = new("ScrollingFrame", {
        Parent = page, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = C.stroke,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    })
    new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12),
    }, scroll)
    btn.MouseEnter:Connect(function()
        if activeTab ~= name then tween(btn, { BackgroundColor3 = C.hover, TextColor3 = C.text }, 0.15) end
    end)
    btn.MouseLeave:Connect(function()
        if activeTab ~= name then tween(btn, { BackgroundColor3 = C.panel, TextColor3 = C.dim }, 0.15) end
    end)
    local function activate()
        if activeTab == name then return end
        if activeTab and tabs[activeTab] then
            local old = tabs[activeTab]
            tween(old.btn, { BackgroundColor3 = C.panel, TextColor3 = C.dim }, 0.15)
            old.page.Visible = false -- Мгновенно скрываем старую страницу
        end
        activeTab = name
        tween(btn, { BackgroundColor3 = C.hover, TextColor3 = C.accent }, 0.15)
        page.Visible = true
        page.BackgroundTransparency = 1
    end
    btn.MouseButton1Click:Connect(activate)
    tabs[name] = { name=name, btn=btn, page=page, scroll=scroll, activate=activate }
end

-- Элементы UI
local function getCurrentScroll()
    local t = tabs[activeTab]; if not t then return nil end
    return t.scroll
end
local function makeSection(title, scrollHost)
    local host = scrollHost or getCurrentScroll()
    if not host then return nil end
    local h = new("Frame", {
        Parent = host, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
    })
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, h)
    new("TextLabel", {
        Parent = h, Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1,
        Text = title, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    return h
end
local function makeToggle(parent, text, default, cb)
    local state = default or false
    local f = new("Frame", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.elem, BorderSizePixel = 0,
    })
    corner(f, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
    new("TextLabel", {
        Parent = f, Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1,
        Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local sw = new("Frame", {
        Parent = f, Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -36, 0.5, -9),
        BackgroundColor3 = state and C.accent or C.hover, BorderSizePixel = 0,
    })
    corner(sw, 9)
    local knob = new("Frame", {
        Parent = sw, Size = UDim2.fromOffset(14, 14),
        Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
        BackgroundColor3 = state and C.bg or C.dim, BorderSizePixel = 0,
    })
    corner(knob, 7)
    local btn = new("TextButton", { Parent = f, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" })
    local function apply(v, animate)
        state = v
        local bg = v and C.accent or C.hover
        local knobPos = v and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
        local knobCol = v and C.bg or C.dim
        if animate then
            tween(sw, { BackgroundColor3 = bg }, 0.15)
            tween(knob, { Position = knobPos, BackgroundColor3 = knobCol }, 0.18)
        else
            sw.BackgroundColor3 = bg; knob.Position = knobPos; knob.BackgroundColor3 = knobCol
        end
    end
    btn.MouseButton1Click:Connect(function()
        apply(not state, true)
        if cb then pcall(cb, state) end
    end)
    return { set = function(v) apply(v, true) end, get = function() return state end }
end
local function makeSlider(parent, text, mn, mx, default, cb)
    local range = mx - mn
    local val = default or mn
    local f = new("Frame", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = C.elem, BorderSizePixel = 0,
    })
    corner(f, 8)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
    }, f)
    new("TextLabel", {
        Parent = f, Size = UDim2.new(1, -60, 0, 16), BackgroundTransparency = 1,
        Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local vL = new("TextLabel", {
        Parent = f, Size = UDim2.new(0, 60, 0, 16), Position = UDim2.new(1, -60, 0, 0),
        BackgroundTransparency = 1, Text = tostring(val), Font = Enum.Font.Gotham,
        TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right,
    })
    local bar = new("Frame", {
        Parent = f, Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0, 30),
        BackgroundColor3 = C.hover, BorderSizePixel = 0,
    })
    corner(bar, 2)
    local fill = new("Frame", {
        Parent = bar, Size = UDim2.new((val - mn) / range, 0, 1, 0),
        BackgroundColor3 = C.accent, BorderSizePixel = 0,
    })
    corner(fill, 2)
    local btn = new("TextButton", { Parent = f, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" })
    local drag = false
    local function set(v, animate)
        val = v
        if animate then tween(fill, { Size = UDim2.new((v - mn) / range, 0, 1, 0) }, 0.1)
        else fill.Size = UDim2.new((v - mn) / range, 0, 1, 0) end
        vL.Text = tostring(v)
    end
    local function upd(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local nv = math.floor((mn + range * rel) * 100 + 0.5) / 100
        if nv ~= val then set(nv, true); if cb then pcall(cb, val) end end
    end
    btn.InputBegan:Connect(function(i)
        local t = i.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then drag = true; upd(i.Position.X) end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
    end)
    UIS.InputEnded:Connect(function(i)
        local t = i.UserInputType
        if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
    end)
    return { set = function(v) set(v, true) end }
end
local function makeDropdown(parent, text, opts, default, cb)
    local cur = default or opts[1]; local expanded = false
    local f = new("Frame", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.elem,
        BorderSizePixel = 0, ClipsDescendants = true,
    })
    corner(f, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
    new("TextLabel", {
        Parent = f, Size = UDim2.new(1, -100, 0, 34), BackgroundTransparency = 1,
        Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local vL = new("TextLabel", {
        Parent = f, Size = UDim2.new(0, 100, 0, 34), Position = UDim2.new(1, -100, 0, 0),
        BackgroundTransparency = 1, Text = tostring(cur), Font = Enum.Font.Gotham,
        TextSize = 12, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right,
    })
    local lst = new("Frame", {
        Parent = f, Size = UDim2.new(1, 0, 0, #opts * 26), Position = UDim2.new(0, 0, 0, 34),
        BackgroundColor3 = C.elem, BorderSizePixel = 0, Visible = false,
    })
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, lst)
    local btn = new("TextButton", { Parent = f, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "" })
    btn.MouseButton1Click:Connect(function()
        expanded = not expanded
        if expanded then
            lst.Visible = true
            tween(f, { Size = UDim2.new(1, 0, 0, 34 + #opts * 26) }, 0.18)
        else
            tween(f, { Size = UDim2.new(1, 0, 0, 34) }, 0.15)
            task.delay(0.15, function() if not expanded then lst.Visible = false end end)
        end
    end)
    for _, opt in ipairs(opts) do
        local ob = new("TextButton", {
            Parent = lst, Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.elem,
            Text = tostring(opt), Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text,
            BorderSizePixel = 0, AutoButtonColor = false,
        })
        new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, ob)
        ob.MouseEnter:Connect(function() tween(ob, { BackgroundColor3 = C.hover }, 0.1) end)
        ob.MouseLeave:Connect(function() tween(ob, { BackgroundColor3 = C.elem }, 0.1) end)
        ob.MouseButton1Click:Connect(function()
            cur = opt; vL.Text = tostring(opt)
            expanded = false
            tween(f, { Size = UDim2.new(1, 0, 0, 34) }, 0.15)
            task.delay(0.15, function() if not expanded then lst.Visible = false end end)
            if cb then pcall(cb, opt) end
        end)
    end
    return { set = function(v) cur = v; vL.Text = tostring(v) end }
end
local function makeColor(parent, text, default, cb)
    local col = default or Color3.new(1, 1, 1)
    local f = new("Frame", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.elem, BorderSizePixel = 0,
    })
    corner(f, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
    new("TextLabel", {
        Parent = f, Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1,
        Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local box = new("Frame", {
        Parent = f, Size = UDim2.fromOffset(18, 18), Position = UDim2.new(1, -18, 0.5, -9),
        BackgroundColor3 = col, BorderSizePixel = 0,
    })
    corner(box, 4)
    local btn = new("TextButton", { Parent = f, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "" })
    local picking = false
    btn.MouseButton1Click:Connect(function()
        if picking then return end
        picking = true
        local g = new("ScreenGui", { Parent = parentGui, ResetOnSpawn = false })
        local fr = new("Frame", {
            Parent = g, Size = UDim2.fromOffset(200, 150), Position = UDim2.new(0.5, -100, 0.5, -75),
            BackgroundColor3 = C.panel, BorderSizePixel = 0,
        })
        corner(fr, 10); stroke(fr, C.stroke)
        new("TextLabel", {
            Parent = fr, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
            Text = "RGB", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
        })
        local v = { r = col.R, g = col.G, b = col.B }
        for i, ch in ipairs({ "r", "g", "b" }) do
            local tf = new("Frame", {
                Parent = fr, Size = UDim2.new(1, -20, 0, 26),
                Position = UDim2.new(0, 10, 0, 26 + i * 26), BackgroundColor3 = C.elem, BorderSizePixel = 0,
            })
            corner(tf, 6)
            new("TextLabel", {
                Parent = tf, Size = UDim2.new(0, 20, 1, 0), BackgroundTransparency = 1,
                Text = ch:upper(), TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
            })
            local tb = new("TextBox", {
                Parent = tf, Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 24, 0, 0),
                BackgroundTransparency = 1, Text = tostring(math.floor(v[ch] * 255)),
                TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false,
            })
            tb.FocusLost:Connect(function()
                local n = tonumber(tb.Text) or 0
                v[ch] = math.clamp(n, 0, 255) / 255
                box.BackgroundColor3 = Color3.new(v.r, v.g, v.b)
                if cb then pcall(cb, box.BackgroundColor3) end
            end)
        end
        local ob = new("TextButton", {
            Parent = fr, Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 1, -32),
            BackgroundColor3 = C.accent, Text = "OK", TextColor3 = C.bg,
            Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0, AutoButtonColor = false,
        })
        corner(ob, 6)
        ob.MouseButton1Click:Connect(function() g:Destroy(); picking = false end)
    end)
    return { set = function(v) box.BackgroundColor3 = v end }
end
local function makeButton(parent, text, cb)
    local b = new("TextButton", {
        Parent = parent, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.elem,
        Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text,
        BorderSizePixel = 0, AutoButtonColor = false,
    })
    corner(b, 8)
    b.MouseEnter:Connect(function() tween(b, { BackgroundColor3 = C.hover }, 0.15) end)
    b.MouseLeave:Connect(function() tween(b, { BackgroundColor3 = C.elem }, 0.15) end)
    b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return b
end
-- ═══════════════════════════════════════════════════════════════════════════
-- CLOUD UI — ЧАСТЬ 3/5
-- Окно предпросмотра ESP (справа от меню, всегда видн-- ═══════════════ ОКНО ПРЕДПРОСМОТРА ESP (3D-модель + 2D-оверлей) ═══════════════
local Preview = new("Frame", {
    Parent = Gui, Size = UDim2.fromOffset(260, 360),
    Position = UDim2.new(0.5, W / 2 + 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Visible = false, ClipsDescendants = true,
})
corner(Preview, 14); stroke(Preview, C.stroke, 1)

local pvTop = new("Frame", { Parent = Preview, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.bg, BorderSizePixel = 0 })
corner(pvTop, 14)
new("TextLabel", {
    Parent = pvTop, Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1, Text = "ESP PREVIEW", Font = Enum.Font.GothamBold,
    TextSize = 12, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left,
})

local pvCanvas = new("Frame", {
    Parent = Preview, Size = UDim2.new(1, -20, 1, -56), Position = UDim2.new(0, 10, 0, 46),
    BackgroundColor3 = C.panel, BorderSizePixel = 0, ClipsDescendants = true,
})
corner(pvCanvas, 10); stroke(pvCanvas, C.stroke, 1)

-- ViewportFrame для 3D-модели персонажа
local vp = new("ViewportFrame", {
    Parent = pvCanvas, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
    Ambient = Color3.fromRGB(150, 150, 150), LightColor = Color3.new(1, 1, 1),
})
vp.LightDirection = Vector3.new(-1, -1, -1)

-- Фейковая мишень (невидимая, задает границы для ESP)
local target = new("Frame", {
    Parent = pvCanvas, Size = UDim2.fromOffset(60, 140), AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 1,
})

-- Элементы оверлея
local boxLines = {}
for i = 1, 4 do
    boxLines[i] = new("Frame", {
        Parent = pvCanvas, BackgroundColor3 = C.accent, BorderSizePixel = 0,
        Size = UDim2.new(0, 60, 0, 2), Position = UDim2.new(0, 0, 0, 0), Visible = false,
    })
end
local fillBox = new("Frame", {
    Parent = pvCanvas, Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.accent,
    BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = -1, Visible = false,
})
local tagName = new("TextLabel", {
    Parent = pvCanvas, Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0.5, 0, 0, -22),
    AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Text = "PreviewPlayer",
    Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.accent, Visible = false,
})
local tagInfo = new("TextLabel", {
    Parent = pvCanvas, Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0.5, 0, 0, -36),
    AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 1, Text = "HP: 100 | 42m",
    Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.dim, Visible = false,
})

-- Кости скелета
local bones = {}
local boneDefs = {
    {name="Head", x=0.5, y=0.15},
    {name="Torso", x=0.5, y=0.45},
    {name="LArm", x=0.25, y=0.45},
    {name="RArm", x=0.75, y=0.45},
    {name="LLeg", x=0.35, y=0.75},
    {name="RLeg", x=0.65, y=0.75},
}
for _, def in ipairs(boneDefs) do
    bones[def.name] = new("Frame", {
        Parent = pvCanvas, BackgroundColor3 = C.accent, BorderSizePixel = 0,
        Size = UDim2.fromOffset(4, 4), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(def.x, def.y), ZIndex = 2, Visible = false,
    })
    corner(bones[def.name], 2)
end

local skelLinks = {
    {"Head", "Torso"}, {"Torso", "LArm"}, {"Torso", "RArm"},
    {"Torso", "LLeg"}, {"Torso", "RLeg"}
}
local skelLines = {}
for i = 1, #skelLinks do
    skelLines[i] = new("Frame", {
        Parent = pvCanvas, BackgroundColor3 = C.accent, BorderSizePixel = 0,
        Size = UDim2.fromOffset(1, 1), ZIndex = 1, Visible = false,
    })
end

local tracer = new("Frame", {
    Parent = pvCanvas, BackgroundColor3 = C.accent, BorderSizePixel = 0,
    Size = UDim2.new(0, 1, 0, 1), ZIndex = 3, Visible = false,
})

-- Загрузка модели персонажа
local modelLoaded = false
task.spawn(function()
    local ok, cloned = pcall(function()
        local humDesc = Players:GetHumanoidDescriptionFromUserId(LP.UserId)
        local model = Players:CreateHumanoidModelFromDescription(humDesc, Enum.HumanoidRigType.R15)
        return model
    end)
    if ok and cloned then
        for _, d in ipairs(cloned:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored = true
                d.CanCollide = false
            elseif d:IsA("Script") or d:IsA("LocalScript") then
                d:Destroy()
            end
        end
        cloned.Parent = vp
        
        -- Позиционируем камеру
        local cam = Instance.new("Camera")
        cam.Parent = vp
        vp.CurrentCamera = cam
        
        local _, size = cloned:GetBoundingBox()
        local maxDim = math.max(size.X, size.Y, size.Z)
        cam.CFrame = CFrame.new(Vector3.new(0, 0, -maxDim * 1.5), Vector3.new(0, 0, 0))
        
        modelLoaded = true
    end
end)

-- Обновление превью
local CM = {White=Color3.fromRGB(255,255,255), Red=Color3.fromRGB(255,50,50), Green=Color3.fromRGB(50,255,50), Cyan=Color3.fromRGB(0,255,255), Purple=Color3.fromRGB(180,0,255), Custom=Color3.fromRGB(255,255,255)}

local function updatePreview()
    if not Preview.Visible or not modelLoaded then return end
    
    local targetAbsPos = target.AbsolutePosition
    local targetSize = target.AbsoluteSize
    
    local e2 = State.E2
    local color = (e2.mode == "Custom" and e2.custom) or CM[e2.mode] or Color3.new(1,1,1)
    
    -- Бокс
    local showBox = e2.enabled and e2.box
    boxLines[1].Visible = showBox; boxLines[2].Visible = showBox
    boxLines[3].Visible = showBox; boxLines[4].Visible = showBox
    if showBox then
        local w, h = targetSize.X, targetSize.Y
        boxLines[1].Size = UDim2.new(0, w, 0, 2); boxLines[1].Position = UDim2.new(0, 0, 0, 0)
        boxLines[2].Size = UDim2.new(0, w, 0, 2); boxLines[2].Position = UDim2.new(0, 0, 1, -2)
        boxLines[3].Size = UDim2.new(0, 2, 0, h); boxLines[3].Position = UDim2.new(0, 0, 0, 0)
        boxLines[4].Size = UDim2.new(0, 2, 0, h); boxLines[4].Position = UDim2.new(1, -2, 0, 0)
        for i=1,4 do boxLines[i].BackgroundColor3 = color end
    end
    
    -- Fill
    if e2.enabled and e2.fill and showBox then
        fillBox.Visible = true
        fillBox.Size = UDim2.new(targetSize.X, 0, targetSize.Y, 0)
        fillBox.Position = UDim2.new(targetAbsPos.X, 0, targetAbsPos.Y, 0)
        fillBox.BackgroundColor3 = color
        fillBox.BackgroundTransparency = e2.fillAlpha
    else
        fillBox.Visible = false
    end
    
    -- Текст
    local tagParts = {}
    if e2.enabled and e2.name then table.insert(tagParts, "PreviewPlayer") end
    if e2.enabled and e2.hp then table.insert(tagParts, "HP: 100") end
    if e2.enabled and e2.dist then table.insert(tagParts, "42m") end
    
    if #tagParts > 0 then
        tagName.Visible = true
        tagName.Text = table.concat(tagParts, " | ")
        tagName.Position = UDim2.new(targetAbsPos.X + targetSize.X/2, 0, targetAbsPos.Y - 20, 0)
        tagName.TextColor3 = color
    else
        tagName.Visible = false
    end
    tagInfo.Visible = false
    
    -- Скелет
    local showSkeleton = State.Skeleton.enabled
    for _, b in pairs(bones) do b.Visible = showSkeleton end
    for _, l in ipairs(skelLines) do l.Visible = showSkeleton end
    
    if showSkeleton then
        local skelColor = (State.Skeleton.mode == "Custom" and State.Skeleton.custom) or CM[State.Skeleton.mode] or Color3.new(1,1,1)
        for i, link in ipairs(skelLinks) do
            local l = skelLines[i]
            local b1, b2 = bones[link[1]], bones[link[2]]
            local p1 = b1.AbsolutePosition - pvCanvas.AbsolutePosition
            local p2 = b2.AbsolutePosition - pvCanvas.AbsolutePosition
            local s1, s2 = b1.AbsoluteSize, b2.AbsoluteSize
            local x1, y1 = p1.X + s1.X/2, p1.Y + s1.Y/2
            local x2, y2 = p2.X + s2.X/2, p2.Y + s2.Y/2
            local dx, dy = x2 - x1, y2 - y1
            local len = math.sqrt(dx * dx + dy * dy)
            local ang = math.deg(math.atan2(dy, dx))
            l.Size = UDim2.fromOffset(len, State.Skeleton.thick)
            l.Position = UDim2.fromOffset(x1, y1)
            l.Rotation = ang
            l.BackgroundColor3 = skelColor
        end
    end
    
    -- Трассер
    local showTracer = State.Lines.enabled
    tracer.Visible = showTracer
    if showTracer then
        local lColor = State.Lines.color
        local tp = target.AbsolutePosition - pvCanvas.AbsolutePosition
        local tw, th = target.AbsoluteSize.X, target.AbsoluteSize.Y
        local fromX, fromY = pvCanvas.AbsoluteSize.X / 2, pvCanvas.AbsoluteSize.Y
        local toX, toY = tp.X + tw / 2, tp.Y + th / 2
        local dx, dy = toX - fromX, toY - fromY
        local len = math.sqrt(dx * dx + dy * dy)
        local ang = math.deg(math.atan2(dy, dx))
        tracer.Size = UDim2.fromOffset(len, State.Lines.thick)
        tracer.Position = UDim2.fromOffset(fromX, fromY)
        tracer.Rotation = ang
        tracer.BackgroundColor3 = lColor
    end
end

local t0 = tick()
RunService.RenderStepped:Connect(function()
    if not Preview.Visible or not modelLoaded then return end
    local t = tick() - t0
    local amp = math.min(pvCanvas.AbsoluteSize.X, pvCanvas.AbsoluteSize.Y) * 0.15
    target.Position = UDim2.new(0.5, math.sin(t * 1.2) * amp, 0.5, math.cos(t * 0.9) * amp * 0.5)
    updatePreview()
end)

local function setPreviewVisible(v)
    if v then
        Preview.Visible = true
        Preview.Position = UDim2.new(0.5, W / 2 + 4, 0.5, 0)
        Preview.BackgroundTransparency = 1
        tween(Preview, { Position = UDim2.new(0.5, W / 2 + 14, 0.5, 0), BackgroundTransparency = 0 }, 0.25)
        task.defer(updatePreview)
        task.delay(0.05, updatePreview)
        task.delay(0.3, updatePreview)
    else
        tween(Preview, { Position = UDim2.new(0.5, W / 2 + 4, 0.5, 0), BackgroundTransparency = 1 }, 0.15)
        task.delay(0.15, function() Preview.Visible = false end)
    end
end

═════════════════════════════

-- ═══════════════ ПЛАВАЮЩАЯ ИКОНКА ═══════════════
local Float = new("TextButton", {
    Parent = Gui, Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 20, 0, 20),
    BackgroundColor3 = C.bg, Text = "", BorderSizePixel = 0, AutoButtonColor = false,
    Visible = false, AnchorPoint = Vector2.new(0, 0),
})
corner(Float, 26); stroke(Float, C.stroke, 1)
new("ImageLabel", {
    Parent = Float, Size = UDim2.new(0.7, 0, 0.7, 0),
    Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1, Image = LOGO, ScaleType = Enum.ScaleType.Fit,
})
local function showFloatIcon(v)
    if v then
        Float.Visible = true
        Float.Size = UDim2.fromOffset(40, 40)
        tween(Float, { Size = UDim2.fromOffset(52, 52) }, 0.22, Enum.EasingStyle.Back)
    else
        tween(Float, { Size = UDim2.fromOffset(40, 40) }, 0.15)
        task.delay(0.15, function() Float.Visible = false end)
    end
end

local fDrag, fStart, fPos
Float.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        fDrag = true; fStart = i.Position; fPos = Float.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if fDrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - fStart
        Float.Position = UDim2.new(fPos.X.Scale, fPos.X.Offset + d.X, fPos.Y.Scale, fPos.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if fDrag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
        fDrag = false
    end
end)
Float.MouseButton1Click:Connect(function()
    setMainVisible(true)
    setPreviewVisible(true)
    showFloatIcon(false)
end)

-- ═══════════════ WATERMARK (по центру сверху) ═══════════════
local WM = new("Frame", {
    Parent = Gui, Size = UDim2.fromOffset(260, 36),
    Position = UDim2.new(0.5, -130, 0, 6),
    AnchorPoint = Vector2.new(0, 0),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, BackgroundTransparency = 1,
})
corner(WM, 10); stroke(WM, C.stroke, 1)
new("ImageLabel", {
    Parent = WM, Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, 10, 0.5, -10),
    BackgroundTransparency = 1, Image = LOGO, ScaleType = Enum.ScaleType.Fit,
})
new("TextLabel", {
    Parent = WM, Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 36, 0, 0),
    BackgroundTransparency = 1, Text = "CLOUD", Font = Enum.Font.GothamBold,
    TextSize = 12, TextColor3 = C.accent, TextXAlignment = Enum.TextXAlignment.Left,
})
local wmInfo = new("TextLabel", {
    Parent = WM, Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 36, 0, 0),
    BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham,
    TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right,
})

-- Счётчик игроков — чуть ниже watermark, по центру
local PlayerCount = new("Frame", {
    Parent = Gui, Size = UDim2.fromOffset(160, 26),
    Position = UDim2.new(0.5, -80, 0, 46),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, BackgroundTransparency = 1,
})
corner(PlayerCount, 8); stroke(PlayerCount, C.stroke, 1)
local pcLabel = new("TextLabel", {
    Parent = PlayerCount, Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1, Text = "Players: 0",
    Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Center,
})

local fpsAcc, fpsCount, lastFpsT = 0, 0, tick()
RunService.RenderStepped:Connect(function(dt)
    fpsAcc = fpsAcc + dt; fpsCount = fpsCount + 1
    if tick() - lastFpsT >= 1 then
        local fps = math.floor(fpsCount / (tick() - lastFpsT))
        local ping = math.floor(LP:GetNetworkPing() * 1000)
        local tm = os.date("%H:%M:%S")
        wmInfo.Text = string.format("%s | %d FPS | %dms", tm, fps, ping)
        local total = #Players:GetPlayers()
        pcLabel.Text = "Players: " .. tostring(total)
        fpsAcc, fpsCount, lastFpsT = 0, 0, tick()
    end
end)
tween(WM, { BackgroundTransparency = 0 }, 0.5)
tween(PlayerCount, { BackgroundTransparency = 0 }, 0.5)

-- ═══════════════ ЗАКРЫТИЕ / ОТКРЫТИЕ ═══════════════
CloseBtn.MouseButton1Click:Connect(function()
    setMainVisible(false)
    setPreviewVisible(false)
    showFloatIcon(true)
end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        local willOpen = not Main.Visible
        setMainVisible(willOpen)
        setPreviewVisible(willOpen)
        if willOpen then showFloatIcon(false) else showFloatIcon(true) end
    end
end)

-- Перетаскивание окна
local drag, dS, sP
TopBar.InputBegan:Connect(function(i)
    local t = i.UserInputType
    if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
        drag = true; dS = i.Position; sP = Main.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dS
        Main.Position = UDim2.new(sP.X.Scale, sP.X.Offset + d.X, sP.Y.Scale, sP.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    local t = i.UserInputType
    if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
end)
-- ═══════════════════════════════════════════════════════════════════════════
-- CLOUD UI — ЧАСТЬ 5/5
-- Вкладки с функциями (заглушки) и запуск
-- ═══════════════════════════════════════════════════════════════════════════

-- Combat
makeTab("Combat")
local scCombat = tabs["Combat"].scroll
local scCombat = tabs["Combat"].scroll
local tAim = makeSection("Aimbot", scCombat)
makeToggle(tAim, "Enabled", false, function(v) State.Aimbot.enabled = v end)
makeSlider(tAim, "FOV", 10, 800, 120, function(v) State.Aimbot.fov = v end)
makeDropdown(tAim, "Target Part", {"Head", "HRP", "UpperTorso"}, "Head", function(v) State.Aimbot.part = v end)
makeToggle(tAim, "Team Check", true, function(v) State.Aimbot.team = v end)
makeToggle(tAim, "Wall Check", false, function(v) State.Aimbot.wall = v end)
makeToggle(tAim, "Show FOV", true, function(v) State.Aimbot.showFov = v end)
makeColor(tAim, "FOV Color", Color3.fromRGB(255, 255, 255), function(v) State.Aimbot.color = v end)
makeSlider(tAim, "FOV Transparency", 0, 1, 0.6, function(v) State.Aimbot.alpha = v end)
makeSlider(tAim, "FOV Thickness", 1, 6, 1, function(v) State.Aimbot.thick = v end)

local tBotAim = makeSection("Bot Aimbot (Scientist)", scCombat)
makeToggle(tBotAim, "Enabled", false, function(v) State.BotAim.enabled = v end)
makeSlider(tBotAim, "Max Distance", 200, 1000, 1000, function(v) State.BotAim.maxDist = v end)
makeSlider(tBotAim, "FOV", 10, 800, 120, function(v) State.BotAim.fov = v end)
makeToggle(tBotAim, "Show FOV", true, function(v) State.BotAim.showFov = v end)
makeToggle(tBotAim, "Wall Check", false, function(v) State.BotAim.wall = v end)

-- Visuals
makeTab("Visuals")
local scVisuals = tabs["Visuals"].scroll
local scVisuals = tabs["Visuals"].scroll
local tE2 = makeSection("2D ESP", scVisuals)
makeToggle(tE2, "Enabled", false, function(v) State.E2.enabled = v end)
makeToggle(tE2, "Box", true, function(v) State.E2.box = v end)
makeToggle(tE2, "Name", true, function(v) State.E2.name = v end)
makeToggle(tE2, "HP", true, function(v) State.E2.hp = v end)
makeToggle(tE2, "Distance", true, function(v) State.E2.dist = v end)
makeToggle(tE2, "Outline", true, function(v) State.E2.outline = v end)
makeToggle(tE2, "Fill", false, function(v) State.E2.fill = v end)
makeDropdown(tE2, "Color Mode", {"White", "Red", "Green", "Cyan", "Purple", "Custom"}, "White", function(v) State.E2.mode = v end)
makeColor(tE2, "Custom Color", Color3.fromRGB(255, 255, 255), function(v) State.E2.custom = v end)
makeSlider(tE2, "Line Thickness", 1, 6, 1, function(v) State.E2.thick = v end)
makeSlider(tE2, "Corner", 0, 1, 0.25, function(v) State.E2.corner = v end)
makeSlider(tE2, "Outline Thickness", 1, 8, 2, function(v) State.E2.outlineThick = v end)
makeSlider(tE2, "Fill Transparency", 0, 1, 0.5, function(v) State.E2.fillAlpha = v end)
makeSlider(tE2, "Max Distance", 200, 2500, 2500, function(v) State.E2.maxDist = v end)

local tSk = makeSection("Skeleton ESP", scVisuals)
makeToggle(tSk, "Enabled", false, function(v) State.Skeleton.enabled = v end)
makeDropdown(tSk, "Color Mode", {"White", "Red", "Green", "Cyan", "Purple", "Custom"}, "White", function(v) State.Skeleton.mode = v end)
makeColor(tSk, "Custom Color", Color3.fromRGB(255, 255, 255), function(v) State.Skeleton.custom = v end)
makeSlider(tSk, "Line Thickness", 1, 6, 1.5, function(v) State.Skeleton.thick = v end)
makeToggle(tSk, "Outline", true, function(v) State.Skeleton.outline = v end)
makeSlider(tSk, "Outline Thickness", 1, 8, 3, function(v) State.Skeleton.outlineThick = v end)
makeSlider(tSk, "Max Distance", 200, 2500, 2500, function(v) State.Skeleton.maxDist = v end)

local tCh = makeSection("Chams (BillboardGui)", scVisuals)
makeToggle(tCh, "Enabled", false, function(v) State.Chams.enabled = v end)
makeColor(tCh, "Fill Color", Color3.fromRGB(30, 30, 30), function(v) State.Chams.fill = v end)
makeColor(tCh, "Outline Color", Color3.fromRGB(255, 255, 255), function(v) State.Chams.outline = v end)
makeSlider(tCh, "Fill Transparency", 0, 1, 0.5, function(v) State.Chams.fillA = v end)
makeSlider(tCh, "Outline Transparency", 0, 1, 0, function(v) State.Chams.outlineA = v end)
makeSlider(tCh, "Max Distance", 200, 2500, 2500, function(v) State.Chams.maxDist = v end)

local tLn = makeSection("ESP Lines", scVisuals)
makeToggle(tLn, "Enabled", false, function(v) State.Lines.enabled = v end)
makeColor(tLn, "Color", Color3.fromRGB(255, 255, 255), function(v) State.Lines.color = v end)
makeSlider(tLn, "Thickness", 1, 6, 1, function(v) State.Lines.thick = v end)
makeSlider(tLn, "Max Distance", 200, 2500, 2500, function(v) State.Lines.maxDist = v end)

local tCorpse = makeSection("DeathBackpack ESP", scVisuals)
makeToggle(tCorpse, "Chams", false, function(v) State.Corpse.chams = v end)
makeToggle(tCorpse, "Lines", false, function(v) State.Corpse.lines = v end)
makeColor(tCorpse, "Fill Color", Color3.fromRGB(255, 170, 70), function(v) State.Corpse.fill = v end)
makeColor(tCorpse, "Outline Color", Color3.fromRGB(255, 255, 255), function(v) State.Corpse.outline = v end)
makeSlider(tCorpse, "Fill Transparency", 0, 1, 0.45, function(v) State.Corpse.fillA = v end)
makeColor(tCorpse, "Line Color", Color3.fromRGB(255, 170, 70), function(v) State.Corpse.lineColor = v end)
makeSlider(tCorpse, "Line Thickness", 1, 6, 1.5, function(v) State.Corpse.lineThick = v end)
makeSlider(tCorpse, "Max Distance", 25, 150, 150, function(v) State.Corpse.maxDist = v end)

local tOre = makeSection("Ore ESP", scVisuals)
makeToggle(tOre, "Enabled", false, function(v) State.Ore.enabled = v end)
makeToggle(tOre, "Sulfur", true, function(v) State.Ore.sulfur = v end)
makeToggle(tOre, "Metal", true, function(v) State.Ore.metal = v end)
makeToggle(tOre, "Stone", true, function(v) State.Ore.stone = v end)
makeToggle(tOre, "Hemp", true, function(v) State.Ore.hemp = v end)
makeToggle(tOre, "Lines", true, function(v) State.Ore.lines = v end)
makeColor(tOre, "Line Color", Color3.fromRGB(0, 0, 0), function(v) State.Ore.lineColor = v end)
makeSlider(tOre, "Line Thickness", 1, 6, 1, function(v) State.Ore.lineThick = v end)
makeSlider(tOre, "Icon Size", 8, 64, 24, function(v) State.Ore.iconSize = v end)
makeSlider(tOre, "Max Distance", 200, 2500, 2500, function(v) State.Ore.maxDist = v end)
makeButton(tOre, "Refresh Now", function() end)

local tBotESP = makeSection("Bot ESP (Scientist)", scVisuals)
makeToggle(tBotESP, "Enabled", false, function(v) State.BotESP.enabled = v end)
makeToggle(tBotESP, "Lines", false, function(v) State.BotESP.lines = v end)
makeSlider(tBotESP, "Max Distance", 200, 1000, 1000, function(v) State.BotESP.maxDist = v end)
makeDropdown(tBotESP, "Color Mode", {"White", "Red", "Green", "Cyan", "Purple", "Custom"}, "White", function(v) State.BotESP.mode = v end)
makeColor(tBotESP, "Custom Color", Color3.fromRGB(255, 255, 255), function(v) State.BotESP.custom = v end)
makeSlider(tBotESP, "Line Thickness", 1, 6, 1, function(v) State.BotESP.thick = v end)
makeToggle(tBotESP, "Outline", true, function(v) State.BotESP.outline = v end)
makeSlider(tBotESP, "Outline Thickness", 1, 8, 2, function(v) State.BotESP.outlineThick = v end)
makeToggle(tBotESP, "Fill", false, function(v) State.BotESP.fill = v end)
makeSlider(tBotESP, "Corner", 0, 1, 0.25, function(v) State.BotESP.corner = v end)
makeSlider(tBotESP, "Fill Transparency", 0, 1, 0.5, function(v) State.BotESP.fillAlpha = v end)

-- Camera
makeTab("Camera")
local scCamera = tabs["Camera"].scroll
local scCamera = tabs["Camera"].scroll
local tCam = makeSection("Camera", scCamera)
makeToggle(tCam, "Noclip", false, function(v) State.Noclip.enabled = v end)
makeToggle(tCam, "FreeCam", false, function(v) State.FreeCam.enabled = v end)
makeSlider(tCam, "FreeCam Speed", 5, 120, 42, function(v) State.FreeCam.speed = v end)
makeSlider(tCam, "Sensitivity", 5, 60, 22, function(v) State.FreeCam.sens = v end)

-- Misc
makeTab("Misc")
local scMisc = tabs["Misc"].scroll
local scMisc = tabs["Misc"].scroll
local tMisc = makeSection("Misc", scMisc)
makeToggle(tMisc, "No Grass & Shadows", false, function(v) State.Misc.noGrass = v end)
makeToggle(tMisc, "Anti Fog", false, function(v) State.Misc.antiFog = v end)
makeToggle(tMisc, "Fullbright", false, function(v) State.Misc.fullbright = v end)
makeToggle(tMisc, "Hide My Body", false, function(v) State.Misc.hideBody = v end)
makeToggle(tMisc, "Stretch Screen", false, function(v) State.Misc.stretch = v end)
makeSlider(tMisc, "Stretch Ratio", 0.2, 2.0, 0.65, function(v) State.Misc.stretchRatio = v end)
makeToggle(tMisc, "Fast Bullets", false, function(v) State.Misc.fastBullets = v end)
makeDropdown(tMisc, "Bullet Speed", {"500", "1000", "3000", "5000", "10000"}, "3000", function(v) State.Misc.bulletSpeed = tonumber(v) or 3000 end)

-- Settings
makeTab("Settings")
local scSettings = tabs["Settings"].scroll
local scSettings = tabs["Settings"].scroll
local tSet = makeSection("Menu", scSettings)
makeButton(tSet, "Unload", function() Gui:Destroy() end)

-- ═══════════════ СТАРТ ═══════════════
Main.Visible = true
Preview.Visible = false
Float.Visible = false
WM.Visible = true

tabs["Visuals"].activate()
setPreviewVisible(true)