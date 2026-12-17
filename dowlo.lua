local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local LOGO = "rbxassetid://103534451144540"

local conns = {}
local function keep(c) conns[#conns+1] = c return c end
local function new(cls, props, parent)
    local o = Instance.new(cls)
    if parent then o.Parent = parent end
    if props then for k,v in pairs(props) do o[k] = v end end
    return o
end
local function rgb(r,g,b) return Color3.fromRGB(r,g,b) end
local function tw(obj, t, props, style)
    local ti = TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local t2 = TweenService:Create(obj, ti, props); t2:Play(); return t2
end

local C = {
    bg=rgb(8,8,10), panel=rgb(14,14,17), elem=rgb(20,20,24),
    hover=rgb(30,30,36), accent=rgb(255,255,255), text=rgb(245,245,247),
    dim=rgb(130,130,140), stroke=rgb(34,34,42), ok=rgb(80,220,140),
    bad=rgb(255,80,90), info=rgb(90,170,255),
}

local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local Gui = new("ScreenGui", {Name="CloudUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, IgnoreGuiInset=true, Parent=parentGui})
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end

local vp = Camera.ViewportSize
local isMobile = UIS.TouchEnabled
local isSmall = isMobile or vp.X < 760
local W = isSmall and math.min(640, vp.X-16) or 820
local H = isSmall and math.min(520, vp.Y-16) or 500

local Main = new("Frame", {Parent=Gui, Size=UDim2.fromOffset(W,H), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=C.bg, BorderSizePixel=0, ClipsDescendants=true})
new("UICorner", {CornerRadius=UDim.new(0,14)}, Main)
new("UIStroke", {Color=C.stroke, Thickness=1}, Main)
new("UIGradient", {Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0, rgb(14,14,18)),
    ColorSequenceKeypoint.new(1, rgb(6,6,8)),
})}, Main)

local TopBar = new("Frame", {Parent=Main, Size=UDim2.new(1,0,0,44), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,14)}, TopBar)
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,14), Position=UDim2.new(0,0,1,-14), BackgroundColor3=C.panel, BorderSizePixel=0})

new("ImageLabel", {Parent=TopBar, Size=UDim2.fromOffset(26,26), Position=UDim2.new(0,14,0.5,-13), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("TextLabel", {Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0,48,0,0), Size=UDim2.new(0,160,1,0), Font=Enum.Font.GothamBlack, Text="CLOUD", TextColor3=C.text, TextSize=15, TextXAlignment=Enum.TextXAlignment.Left})

local activeTabLbl = new("TextLabel", {Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0.5,-80,0,0), Size=UDim2.new(0,160,1,0), Font=Enum.Font.Gotham, Text="• home", TextColor3=C.dim, TextSize=12})
local activeDot = new("Frame", {Parent=TopBar, Size=UDim2.fromOffset(6,6), Position=UDim2.new(1,-64,0.5,-3), BackgroundColor3=C.ok, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(1,0)}, activeDot)

local CloseBtn = new("TextButton", {Parent=TopBar, Size=UDim2.fromOffset(40,40), Position=UDim2.new(1,-40,0,2), BackgroundColor3=C.panel, Text="×", TextColor3=C.dim, Font=Enum.Font.Gotham, TextSize=22, BorderSizePixel=0, AutoButtonColor=false})
CloseBtn.MouseEnter:Connect(function() tw(CloseBtn, 0.12, {TextColor3=C.accent}) end)
CloseBtn.MouseLeave:Connect(function() tw(CloseBtn, 0.12, {TextColor3=C.dim}) end)

local Body = new("Frame", {Parent=Main, Size=UDim2.new(1,0,1,-44), Position=UDim2.new(0,0,0,44), BackgroundTransparency=1})
local sidebarW = isSmall and 128 or 168
local Sidebar = new("Frame", {Parent=Body, Size=UDim2.new(0,sidebarW,1,0), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,12)}, Sidebar)
new("UIGradient", {Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0, rgb(16,16,20)),
    ColorSequenceKeypoint.new(1, rgb(10,10,13)),
})}, Sidebar)
new("UIPadding", {PaddingTop=UDim.new(0,12), PaddingBottom=UDim.new(0,12), PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10)}, Sidebar)

local sideLogoBox = new("Frame", {Parent=Sidebar, Size=UDim2.new(1,0,0,72), BackgroundTransparency=1})
new("ImageLabel", {Parent=sideLogoBox, Size=UDim2.fromOffset(52,52), Position=UDim2.new(0.5,0,0,4), AnchorPoint=Vector2.new(0.5,0), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("TextLabel", {Parent=sideLogoBox, Size=UDim2.new(1,0,0,14), Position=UDim2.new(0,0,1,-14), BackgroundTransparency=1, Text="CLOUD", Font=Enum.Font.GothamBlack, TextSize=11, TextColor3=C.text})

local SideList = new("Frame", {Parent=Sidebar, Size=UDim2.new(1,0,1,-82), Position=UDim2.new(0,0,0,82), BackgroundTransparency=1})
new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, SideList)

local Right = new("Frame", {Parent=Body, Size=UDim2.new(1,-(sidebarW+14),1,-14), Position=UDim2.new(0,sidebarW+7,0,7), BackgroundTransparency=1})
local SubBar = new("Frame", {Parent=Right, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.panel, BorderSizePixel=0, Visible=false})
new("UICorner", {CornerRadius=UDim.new(0,8)}, SubBar)
new("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, SubBar)
new("UIPadding", {PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6)}, SubBar)
local PageHost = new("Frame", {Parent=Right, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1})

local tabs, activeTab, activeSub = {}, nil, nil
local function setSubVisible(tabName, subName)
    local t = tabs[tabName]; if not t then return end
    for n, p in pairs(t.pages) do p.Visible = (n == subName) end
    for n, b in pairs(t.subBtns) do
        local on = (n == subName)
        tw(b, 0.14, {BackgroundColor3 = on and C.hover or C.panel, TextColor3 = on and C.accent or C.dim})
    end
    activeSub = subName
    activeTabLbl.Text = "• "..tabName.." / "..subName
end

local function selectTab(name)
    activeTab = name
    activeTabLbl.Text = "• "..name
    for n, t in pairs(tabs) do
        local on = (n == name)
        tw(t.btn, 0.16, {BackgroundColor3 = on and C.hover or C.panel, TextColor3 = on and C.accent or C.dim})
        tw(t.indicator, 0.16, {BackgroundTransparency = on and 0 or 1})
        t.page.Visible = on
        if t.subHolder then t.subHolder.Visible = on and #t.subList > 0 end
    end
    local t = tabs[name]
    if t and #t.subList > 0 then
        SubBar.Visible = true
        PageHost.Position = UDim2.new(0,0,0,42)
        PageHost.Size = UDim2.new(1,0,1,-42)
        setSubVisible(name, t.subList[1])
    else
        SubBar.Visible = false
        PageHost.Position = UDim2.new(0,0,0,0)
        PageHost.Size = UDim2.new(1,0,1,0)
    end
end

local function makeTab(name, subs)
    local btn = new("TextButton", {Parent=SideList, Size=UDim2.new(1,0,0,32), BackgroundColor3=C.panel, Text="  "..name, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,7)}, btn)
    local ind = new("Frame", {Parent=btn, Size=UDim2.fromOffset(3,18), Position=UDim2.new(0,0,0.5,-9), BackgroundColor3=C.accent, BorderSizePixel=0, BackgroundTransparency=1})
    new("UICorner", {CornerRadius=UDim.new(1,0)}, ind)
    local page = new("Frame", {Parent=PageHost, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
    local tab = {btn=btn, page=page, pages={}, subBtns={}, subList={}, subHolder=nil, indicator=ind}
    if subs and #subs > 0 then
        local holder = new("Frame", {Parent=SubBar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
        new("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, holder)
        tab.subHolder = holder
        for _, sn in ipairs(subs) do
            local sb = new("TextButton", {Parent=holder, Size=UDim2.new(0,84,0,26), BackgroundColor3=C.panel, Text=sn, Font=Enum.Font.GothamBold, TextSize=11, TextColor3=C.dim, BorderSizePixel=0, AutoButtonColor=false})
            new("UICorner", {CornerRadius=UDim.new(0,6)}, sb)
            local p = new("ScrollingFrame", {Parent=page, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=C.stroke, CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollingDirection=Enum.ScrollingDirection.Y})
            new("UIListLayout", {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder}, p)
            new("UIPadding", {PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,10)}, p)
            p.Visible = false
            tab.pages[sn] = p; tab.subBtns[sn] = sb; tab.subList[#tab.subList+1] = sn
            sb.MouseButton1Click:Connect(function() setSubVisible(name, sn) end)
        end
    end
    tabs[name] = tab
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    btn.MouseEnter:Connect(function() if activeTab ~= name then tw(btn, 0.12, {BackgroundColor3=C.hover}) end end)
    btn.MouseLeave:Connect(function() if activeTab ~= name then tw(btn, 0.12, {BackgroundColor3=C.panel}) end end)
    return tab
end

local function getPage()
    local t = tabs[activeTab]; if not t then return nil end
    if #t.subList > 0 then return t.pages[activeSub] end
    return t.page
end

local function makeSection(title, pp)
    local h = new("Frame", {Parent=pp or getPage(), Size=UDim2.new(1,0,0,0), BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y})
    new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, h)
    local row = new("Frame", {Parent=h, Size=UDim2.new(1,0,0,20), BackgroundTransparency=1})
    new("Frame", {Parent=row, Size=UDim2.fromOffset(3,14), Position=UDim2.new(0,0,0.5,-7), BackgroundColor3=C.accent, BorderSizePixel=0})
    new("TextLabel", {Parent=row, Position=UDim2.new(0,12,0,0), Size=UDim2.new(1,-12,1,0), BackgroundTransparency=1, Text=title, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=C.accent, TextXAlignment=Enum.TextXAlignment.Left})
    return h
end

local function makeToggle(parent, text, default, cb)
    local state = default or false
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,7)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-50,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local sw = new("Frame", {Parent=f, Size=UDim2.fromOffset(36,18), Position=UDim2.new(1,-36,0.5,-9), BackgroundColor3=state and C.accent or C.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0)}, sw)
    local knob = new("Frame", {Parent=sw, Size=UDim2.fromOffset(14,14), Position=state and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7), BackgroundColor3=state and C.bg or C.dim, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0)}, knob)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local function apply(v)
        state = v
        tw(sw, 0.15, {BackgroundColor3 = v and C.accent or C.hover})
        tw(knob, 0.15, {Position = v and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7), BackgroundColor3 = v and C.bg or C.dim})
    end
    btn.MouseButton1Click:Connect(function() apply(not state); if cb then pcall(cb, state) end end)
    return {set=apply}
end

local function makeSlider(parent, text, mn, mx, default, cb)
    local range = mx - mn
    local val = default or mn
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,46), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,7)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-60,0,16), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,60,0,16), Position=UDim2.new(1,-60,0,0), BackgroundTransparency=1, Text=tostring(val), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
    local bar = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,4), Position=UDim2.new(0,0,0,28), BackgroundColor3=C.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,2)}, bar)
    local fill = new("Frame", {Parent=bar, Size=UDim2.new((val-mn)/range,0,1,0), BackgroundColor3=C.accent, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,2)}, fill)
    local knob = new("Frame", {Parent=bar, Size=UDim2.fromOffset(12,12), Position=UDim2.new((val-mn)/range,-6,0.5,-6), BackgroundColor3=C.accent, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0)}, knob)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local drag = false
    local function set(v)
        val = v
        local a = (v-mn)/range
        fill.Size = UDim2.new(a,0,1,0); knob.Position = UDim2.new(a,-6,0.5,-6)
        vL.Text = tostring(math.floor(v*100+0.5)/100)
    end
    local function upd(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        local nv = math.floor((mn + range*rel)*100 + 0.5)/100
        if nv ~= val then set(nv); if cb then pcall(cb, val) end end
    end
    btn.InputBegan:Connect(function(i)
        local t = i.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then drag = true; upd(i.Position.X) end
    end)
    keep(UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
    end))
    keep(UIS.InputEnded:Connect(function(i)
        local t = i.UserInputType
        if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
    end))
    return {set=set}
end

local function makeButton(parent, text, cb)
    local b = new("TextButton", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,7)}, b)
    b.MouseEnter:Connect(function() tw(b, 0.12, {BackgroundColor3=C.hover}) end)
    b.MouseLeave:Connect(function() tw(b, 0.12, {BackgroundColor3=C.elem}) end)
    b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return b
end

local function makeDropdown(parent, text, opts, default, cb)
    local cur = default or opts[1]; local expanded = false
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, ClipsDescendants=true})
    new("UICorner", {CornerRadius=UDim.new(0,7)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-110,0,34), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,110,0,34), Position=UDim2.new(1,-110,0,0), BackgroundTransparency=1, Text=tostring(cur), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
    local lst = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,#opts*26), Position=UDim2.new(0,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, Visible=false})
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder}, lst)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,0,34), BackgroundTransparency=1, Text=""})
    btn.MouseButton1Click:Connect(function()
        expanded = not expanded; lst.Visible = expanded
        f.Size = UDim2.new(1,0,0, expanded and (34 + #opts*26) or 34)
    end)
    for _, opt in ipairs(opts) do
        local ob = new("TextButton", {Parent=lst, Size=UDim2.new(1,0,0,26), BackgroundColor3=C.elem, Text=tostring(opt), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false})
        new("UIPadding", {PaddingLeft=UDim.new(0,12)}, ob)
        ob.MouseEnter:Connect(function() ob.BackgroundColor3 = C.hover end)
        ob.MouseLeave:Connect(function() ob.BackgroundColor3 = C.elem end)
        ob.MouseButton1Click:Connect(function()
            cur = opt; vL.Text = tostring(opt)
            expanded = false; lst.Visible = false; f.Size = UDim2.new(1,0,0,34)
            if cb then pcall(cb, opt) end
        end)
    end
    return {set=function(v) cur = v; vL.Text = tostring(v) end}
end

local function makeColor(parent, text, default, cb)
    local col = default or Color3.new(1,1,1)
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,7)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-34,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
    local box = new("Frame", {Parent=f, Size=UDim2.fromOffset(18,18), Position=UDim2.new(1,-18,0.5,-9), BackgroundColor3=col, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,4)}, box)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local picking = false
    btn.MouseButton1Click:Connect(function()
        if picking then return end
        picking = true
        local g = new("ScreenGui", {Parent=parentGui, ResetOnSpawn=false})
        local fr = new("Frame", {Parent=g, Size=UDim2.fromOffset(220,160), Position=UDim2.new(0.5,-110,0.5,-80), BackgroundColor3=C.panel, BorderSizePixel=0})
        new("UICorner", {CornerRadius=UDim.new(0,10)}, fr)
        new("UIStroke", {Color=C.stroke}, fr)
        new("TextLabel", {Parent=fr, Size=UDim2.new(1,0,0,24), BackgroundTransparency=1, Text="RGB", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12})
        local v = {r=col.R, g=col.G, b=col.B}
        for i, ch in ipairs({"r","g","b"}) do
            local tf = new("Frame", {Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,0,26+i*28), BackgroundColor3=C.elem, BorderSizePixel=0})
            new("UICorner", {CornerRadius=UDim.new(0,6)}, tf)
            new("TextLabel", {Parent=tf, Size=UDim2.new(0,20,1,0), BackgroundTransparency=1, Text=ch:upper(), TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12})
            local tb = new("TextBox", {Parent=tf, Size=UDim2.new(1,-24,1,0), Position=UDim2.new(0,24,0,0), BackgroundTransparency=1, Text=tostring(math.floor(v[ch]*255)), TextColor3=C.text, Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=false})
            tb.FocusLost:Connect(function()
                local n = tonumber(tb.Text) or 0
                v[ch] = math.clamp(n,0,255)/255
                box.BackgroundColor3 = Color3.new(v.r,v.g,v.b)
                if cb then pcall(cb, box.BackgroundColor3) end
            end)
        end
        local ob = new("TextButton", {Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,1,-32), BackgroundColor3=C.accent, Text="OK", TextColor3=C.bg, Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, AutoButtonColor=false})
        new("UICorner", {CornerRadius=UDim.new(0,6)}, ob)
        ob.MouseButton1Click:Connect(function() g:Destroy(); picking = false end)
    end)
    return {set=function(v) box.BackgroundColor3 = v end}
end
local charCache, charCacheRetryAt = {}, {}
local RETRY = 1.0
local function rebuildChar(p)
    charCacheRetryAt[p] = os.clock() + RETRY
    local c = p.Character
    if not c then charCache[p] = nil; return end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    local hum = c:FindFirstChildOfClass("Humanoid")
    local head = c:FindFirstChild("Head")
    local part = head or hrp
    local body = {}
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("BasePart") then body[d.Name] = d end
    end
    charCache[p] = {ch=c, hrp=hrp, hum=hum, head=head, part=part, body=body}
end
local function onChar(p) rebuildChar(p) end
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP then
        keep(p.CharacterAdded:Connect(function() task.wait(0.25); onChar(p) end))
        if p.Character then onChar(p) end
    end
end
keep(Players.PlayerAdded:Connect(function(p)
    keep(p.CharacterAdded:Connect(function() task.wait(0.25); onChar(p) end))
end))
keep(Players.PlayerRemoving:Connect(function(p) charCache[p] = nil; charCacheRetryAt[p] = nil end))

local CM = {White=rgb(255,255,255), Red=rgb(255,60,60), Green=rgb(60,255,60), Cyan=rgb(0,255,255), Purple=rgb(180,0,255), Custom=rgb(255,255,255)}
local F2 = {enabled=false, showBox=true, boxType="Normal", boxFill="Solid", visibleCheck=true, thick=2, rounding=false, outline=true, outlineThick=1, showDist=false, distPos="Top", showHP=false, hpPos="Left", showName=false, namePos="Bottom", showFlags=false, showHead=false, headThick=1, showGlow=false, glowThick=1, mode="White", custom=rgb(255,255,255), maxDist=2500}

local drawPool2D = {}
local list2D = {}
local function add2D(p)
    if p == LP or drawPool2D[p] then return end
    local d = {Fill=Drawing.new("Square"), Line={}, Outline={}, Name=Drawing.new("Text"), Dist=Drawing.new("Text"), HP=Drawing.new("Square"), HPBg=Drawing.new("Square"), Head=Drawing.new("Circle"), Glow=Drawing.new("Square")}
    d.Fill.Filled = true; d.Fill.Visible = false; d.Fill.Transparency = 0.5
    d.Name.Center=true; d.Name.Outline=true; d.Name.Size=12; d.Name.Visible=false
    d.Dist.Center=true; d.Dist.Outline=true; d.Dist.Size=12; d.Dist.Visible=false
    d.HP.Filled=true; d.HP.Visible=false
    d.HPBg.Filled=true; d.HPBg.Visible=false; d.HPBg.Color=rgb(0,0,0)
    d.Head.Visible=false; d.Head.Filled=false
    d.Glow.Filled=false; d.Glow.Visible=false
    for i=1,8 do
        local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
        local o = Drawing.new("Line"); o.Visible=false; o.Transparency=1; o.Color=rgb(0,0,0)
        d.Line[i]=l; d.Outline[i]=o
    end
    drawPool2D[p]=d
    list2D[#list2D+1]=d
end
local function remove2D(p)
    local d = drawPool2D[p]; if not d then return end
    d.Fill:Remove(); d.Name:Remove(); d.Dist:Remove(); d.HP:Remove(); d.HPBg:Remove(); d.Head:Remove(); d.Glow:Remove()
    for i=1,8 do d.Line[i]:Remove(); d.Outline[i]:Remove() end
    drawPool2D[p]=nil
    for i=#list2D,1,-1 do if list2D[i]==d then table.remove(list2D,i); break end end
end
local function hide2D(d)
    d.Fill.Visible=false; d.Name.Visible=false; d.Dist.Visible=false; d.HP.Visible=false; d.HPBg.Visible=false; d.Head.Visible=false; d.Glow.Visible=false
    for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
end

local aimRay = RaycastParams.new()
aimRay.FilterType = Enum.RaycastFilterType.Exclude
local function visibleTo(part, camPos, filterList)
    aimRay.FilterDescendantsInstances = filterList or {Camera}
    local r = Workspace:Raycast(camPos, part.Position - camPos, aimRay)
    return not r or r.Instance == part or r.Instance:IsDescendantOf(part.Parent)
end

local function render2D(camPos)
    local color = (F2.mode=="Custom" and F2.custom) or CM[F2.mode] or rgb(255,255,255)
    local viewport = Camera.ViewportSize
    local camFilter = {Camera}
    local lc = LP.Character
    if lc then table.insert(camFilter, lc) end
    for i = 1, #list2D do
        local d = list2D[i]
        local pl = d.Player
        local cache = charCache[pl]
        if not cache and os.clock() >= (charCacheRetryAt[pl] or 0) then rebuildChar(pl); cache = charCache[pl] end
        local valid = cache and cache.ch == pl.Character and cache.hrp and cache.hrp.Parent and cache.hum and cache.hum.Parent and cache.head and cache.head.Parent and cache.hum.Health > 0
        local dist = math.huge
        if valid then
            dist = (cache.hrp.Position - camPos).Magnitude
            if dist > F2.maxDist then valid = false end
            if F2.visibleCheck and valid and not visibleTo(cache.hrp, camPos, camFilter) then valid = false end
        end
        if valid then
            local hp = Camera:WorldToViewportPoint(cache.head.Position + Vector3.new(0,0.5,0))
            local rp = Camera:WorldToViewportPoint(cache.hrp.Position - Vector3.new(0,2.5,0))
            if hp.Z > 0 and rp.Z > 0 then
                local h = math.abs(rp.Y - hp.Y)
                local w = h * 0.55
                local x = (hp.X + rp.X)*0.5 - w*0.5
                local y = math.min(hp.Y, rp.Y)
                if F2.showBox then
                    if F2.boxFill == "Solid" then
                        d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(x,y)
                        d.Fill.Color = color; d.Fill.Transparency = 0.75; d.Fill.Visible = true
                    else
                        d.Fill.Visible = false
                    end
                    if F2.boxType == "Normal" then
                        local cX, cY = w, h
                        local segs = {{x,y,x+w,y},{x+w,y,x+w,y+h},{x+w,y+h,x,y+h},{x,y+h,x,y}}
                        for j=1,4 do
                            local s = segs[j]
                            local l, o = d.Line[j], d.Outline[j]
                            l.From = Vector2.new(s[1],s[2]); l.To = Vector2.new(s[3],s[4])
                            l.Color = color; l.Thickness = F2.thick; l.Visible = true
                            if F2.outline then o.From=l.From; o.To=l.To; o.Thickness=F2.outlineThick; o.Visible=true else o.Visible=false end
                        end
                        for j=5,8 do d.Line[j].Visible=false; d.Outline[j].Visible=false end
                    else
                        local cX, cY = math.max(2, w*0.25), math.max(2, h*0.25)
                        local segs = {
                            {x,y,x+cX,y},{x,y,x,y+cY},{x+w,y,x+w-cX,y},{x+w,y,x+w,y+cY},
                            {x,y+h,x+cX,y+h},{x,y+h,x,y+h-cY},{x+w,y+h,x+w-cX,y+h},{x+w,y+h,x+w,y+h-cY},
                        }
                        for j=1,8 do
                            local s = segs[j]
                            local l, o = d.Line[j], d.Outline[j]
                            l.From = Vector2.new(s[1],s[2]); l.To = Vector2.new(s[3],s[4])
                            l.Color = color; l.Thickness = F2.thick; l.Visible = true
                            if F2.outline then o.From=l.From; o.To=l.To; o.Thickness=F2.outlineThick; o.Visible=true else o.Visible=false end
                        end
                    end
                else
                    d.Fill.Visible = false
                    for j=1,8 do d.Line[j].Visible=false; d.Outline[j].Visible=false end
                end
                if F2.showHP then
                    local hpf = math.clamp(cache.hum.Health / cache.hum.MaxHealth, 0, 1)
                    local hx = (F2.hpPos == "Left") and (x - 5) or (x + w + 3)
                    d.HPBg.Size = Vector2.new(3,h); d.HPBg.Position = Vector2.new(hx,y); d.HPBg.Color = rgb(0,0,0); d.HPBg.Visible = true
                    d.HP.Size = Vector2.new(3, h*hpf); d.HP.Position = Vector2.new(hx, y + h*(1-hpf)); d.HP.Color = rgb(80,220,140); d.HP.Visible = true
                else d.HP.Visible = false; d.HPBg.Visible = false end
                if F2.showName then
                    d.Name.Text = pl.DisplayName or pl.Name
                    d.Name.Color = color
                    if F2.namePos == "Bottom" then d.Name.Position = Vector2.new(x + w/2, y + h + 4)
                    else d.Name.Position = Vector2.new(x + w/2, y - 16) end
                    d.Name.Visible = true
                else d.Name.Visible = false end
                if F2.showDist then
                    d.Dist.Text = tostring(math.floor(dist)).."m"
                    d.Dist.Color = color
                    if F2.distPos == "Top" then d.Dist.Position = Vector2.new(x + w/2, y - 16)
                    else d.Dist.Position = Vector2.new(x + w/2, y + h + 4) end
                    d.Dist.Visible = true
                else d.Dist.Visible = false end
                if F2.showHead then
                    d.Head.Position = Vector2.new(hp.X, hp.Y + 8)
                    d.Head.Radius = math.max(6, w*0.35)
                    d.Head.Color = color; d.Head.Thickness = F2.headThick; d.Head.Visible = true
                else d.Head.Visible = false end
                if F2.showGlow then
                    d.Glow.Size = Vector2.new(w+4,h+4); d.Glow.Position = Vector2.new(x-2,y-2)
                    d.Glow.Color = color; d.Glow.Thickness = F2.glowThick; d.Glow.Transparency = 0.5; d.Glow.Visible = true
                else d.Glow.Visible = false end
            else
                hide2D(d)
            end
        else
            hide2D(d)
        end
    end
end
local F3 = {enabled=false, boxType="Full", visibleCheck=true, thick=1, outline=true, outlineThick=1, showDist=false, showHP=false, showName=false, showFlags=false, mode="White", custom=rgb(255,255,255), maxDist=2500}
local drawPool3D, list3D = {}, {}
local function add3D(p)
    if p == LP or drawPool3D[p] then return end
    local d = {Line={}, Outline={}, Dist=Drawing.new("Text"), Name=Drawing.new("Text")}
    for i=1,12 do
        local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
        local o = Drawing.new("Line"); o.Visible=false; o.Transparency=1; o.Color=rgb(0,0,0)
        d.Line[i]=l; d.Outline[i]=o
    end
    d.Dist.Center=true; d.Dist.Outline=true; d.Dist.Size=12; d.Dist.Visible=false
    d.Name.Center=true; d.Name.Outline=true; d.Name.Size=12; d.Name.Visible=false
    drawPool3D[p]=d; list3D[#list3D+1]=d
end
local function remove3D(p)
    local d = drawPool3D[p]; if not d then return end
    d.Dist:Remove(); d.Name:Remove()
    for i=1,12 do d.Line[i]:Remove(); d.Outline[i]:Remove() end
    drawPool3D[p]=nil
    for i=#list3D,1,-1 do if list3D[i]==d then table.remove(list3D,i); break end end
end
local function hide3D(d)
    d.Dist.Visible=false; d.Name.Visible=false
    for i=1,12 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
end
local CUBE_EDGES = {
    {1,2},{2,3},{3,4},{4,1}, {5,6},{6,7},{7,8},{8,5},
    {1,5},{2,6},{3,7},{4,8},
}
local function render3D(camPos)
    local color = (F3.mode=="Custom" and F3.custom) or CM[F3.mode] or rgb(255,255,255)
    local camFilter = {Camera}
    local lc = LP.Character; if lc then table.insert(camFilter, lc) end
    for _, d in ipairs(list3D) do
        local pl = d.Player
        local cache = charCache[pl]
        if not cache and os.clock() >= (charCacheRetryAt[pl] or 0) then rebuildChar(pl); cache = charCache[pl] end
        local valid = cache and cache.ch == pl.Character and cache.hrp and cache.hrp.Parent and cache.hum and cache.hum.Parent and cache.hum.Health > 0
        local dist = math.huge
        if valid then
            dist = (cache.hrp.Position - camPos).Magnitude
            if dist > F3.maxDist then valid = false end
            if F3.visibleCheck and valid and not visibleTo(cache.hrp, camPos, camFilter) then valid = false end
        end
        if valid then
            local cf, size = nil, nil
            local ok = pcall(function() cf, size = cache.ch:GetBoundingBox() end)
            if not ok or not cf then
                local hrp = cache.hrp
                cf, size = CFrame.new(hrp.Position), Vector3.new(4, 6, 4)
            end
            local projected = {}
            local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
            local pcount = 0
            for i = 1, 8 do
                local sx = (i == 1 or i == 4 or i == 5 or i == 8) and -1 or 1
                local sy = (i <= 4) and 1 or -1
                local sz = (i == 1 or i == 2 or i == 5 or i == 6) and -1 or 1
                local wp = cf:PointToWorldSpace(Vector3.new(size.X*0.5*sx, size.Y*0.5*sy, size.Z*0.5*sz))
                local sp = Camera:WorldToViewportPoint(wp)
                projected[i] = sp
                if sp.Z > 0 then
                    pcount = pcount + 1
                    if sp.X < minX then minX = sp.X end
                    if sp.Y < minY then minY = sp.Y end
                    if sp.X > maxX then maxX = sp.X end
                    if sp.Y > maxY then maxY = sp.Y end
                end
            end
            if pcount >= 4 then
                if F3.boxType == "Full" then
                    for j, e in ipairs(CUBE_EDGES) do
                        local a, b = projected[e[1]], projected[e[2]]
                        if a and b and a.Z > 0 and b.Z > 0 then
                            local l, o = d.Line[j], d.Outline[j]
                            l.From = Vector2.new(a.X, a.Y); l.To = Vector2.new(b.X, b.Y)
                            l.Color = color; l.Thickness = F3.thick; l.Visible = true
                            if F3.outline then o.From=l.From; o.To=l.To; o.Thickness=F3.outlineThick; o.Visible=true else o.Visible=false end
                        else d.Line[j].Visible=false; d.Outline[j].Visible=false end
                    end
                else
                    for j=1,12 do d.Line[j].Visible=false; d.Outline[j].Visible=false end
                    local segs = {{minX,minY,maxX,minY},{maxX,minY,maxX,maxY},{maxX,maxY,minX,maxY},{minX,maxY,minX,minY}}
                    for j, s in ipairs(segs) do
                        local l, o = d.Line[j], d.Outline[j]
                        l.From = Vector2.new(s[1], s[2]); l.To = Vector2.new(s[3], s[4])
                        l.Color = color; l.Thickness = F3.thick; l.Visible = true
                        if F3.outline then o.From=l.From; o.To=l.To; o.Thickness=F3.outlineThick; o.Visible=true else o.Visible=false end
                    end
                end
                if F3.showDist then
                    d.Dist.Text = tostring(math.floor(dist)).."m"
                    d.Dist.Position = Vector2.new((minX+maxX)/2, minY - 16)
                    d.Dist.Color = color; d.Dist.Visible = true
                else d.Dist.Visible=false end
                if F3.showName then
                    d.Name.Text = pl.DisplayName or pl.Name
                    d.Name.Position = Vector2.new((minX+maxX)/2, maxY + 4)
                    d.Name.Color = color; d.Name.Visible = true
                else d.Name.Visible=false end
            else hide3D(d) end
        else hide3D(d) end
    end
end

local SKEL_PAIRS = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
    {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"},
}
local Skel = {enabled=false, joints=true, thick=1, visibleCheck=true, outline=true, outlineThick=1, showDist=false, showHP=false, showName=false, mode="White", custom=rgb(255,255,255), maxDist=2500}
local skeletonDraw = {}
local function addSkel(p)
    if p == LP or skeletonDraw[p] then return end
    local entry = {inner={}, outer={}}
    for i=1,#SKEL_PAIRS do
        local a = Drawing.new("Line"); a.Visible=false; a.Transparency=1
        local b = Drawing.new("Line"); b.Visible=false; b.Transparency=1; b.Color=rgb(0,0,0)
        entry.inner[i]=a; entry.outer[i]=b
    end
    skeletonDraw[p]=entry
end
local function hideSkel(entry)
    for i=1,#SKEL_PAIRS do entry.inner[i].Visible=false; entry.outer[i].Visible=false end
end
local function removeSkel(p)
    local entry = skeletonDraw[p]; if not entry then return end
    for i=1,#SKEL_PAIRS do pcall(function() entry.inner[i]:Remove(); entry.outer[i]:Remove() end) end
    skeletonDraw[p]=nil
end
local function renderSkeleton(camPos)
    local color = (Skel.mode=="Custom" and Skel.custom) or CM[Skel.mode] or rgb(255,255,255)
    local camFilter = {Camera}
    local lc = LP.Character; if lc then table.insert(camFilter, lc) end
    for pl, entry in pairs(skeletonDraw) do
        local cache = charCache[pl]
        if not cache and os.clock() >= (charCacheRetryAt[pl] or 0) then rebuildChar(pl); cache = charCache[pl] end
        local valid = cache and cache.ch == pl.Character and cache.body and cache.hrp and cache.hrp.Parent and cache.hum and cache.hum.Health > 0
        if valid and (cache.hrp.Position - camPos).Magnitude <= Skel.maxDist
            and (not Skel.visibleCheck or visibleTo(cache.hrp, camPos, camFilter)) then
            local body = cache.body
            for j, pair in ipairs(SKEL_PAIRS) do
                local a, b = body[pair[1]], body[pair[2]]
                local inner, outer = entry.inner[j], entry.outer[j]
                if a and b and a.Parent and b.Parent then
                    local sa = Camera:WorldToViewportPoint(a.Position)
                    local sb = Camera:WorldToViewportPoint(b.Position)
                    if sa.Z > 0 and sb.Z > 0 then
                        inner.From = Vector2.new(sa.X, sa.Y); inner.To = Vector2.new(sb.X, sb.Y)
                        inner.Color = color; inner.Thickness = Skel.thick; inner.Visible = true
                        if Skel.outline then outer.From=inner.From; outer.To=inner.To; outer.Thickness=Skel.outlineThick; outer.Visible=true else outer.Visible=false end
                    else inner.Visible=false; outer.Visible=false end
                else inner.Visible=false; outer.Visible=false end
            end
        else hideSkel(entry) end
    end
end
local Chams = {enabled=false, team=false, material="Solid", throughWalls=true, overlay=false, overlayType="Solid", fill=rgb(255,60,60), outline=rgb(255,255,255), fillA=0.45, outlineA=0, maxDist=2500}
local Lines = {enabled=false, origin="Bottom", thick=1, visibleCheck=true, outline=true, outlineThick=1, showDist=false, showHP=false, showName=false, showFlags=false, mode="White", custom=rgb(255,255,255), maxDist=2500}

local chHl, chLn = {}, {}
local function addChams(p)
    if p == LP or chHl[p] then return end
    local hl = new("Highlight", {Name="CloudChams", DepthMode=Enum.HighlightDepthMode.AlwaysOnTop, FillColor=Chams.fill, OutlineColor=Chams.outline, FillTransparency=Chams.fillA, OutlineTransparency=Chams.outlineA, Enabled=false, Parent=parentGui})
    local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
    chHl[p]=hl; chLn[p]=l
    keep(p.CharacterAdded:Connect(function(c) if hl.Parent then hl.Adornee = c end end))
end
local function removeChams(p)
    local hl = chHl[p]; if hl then hl:Destroy(); chHl[p]=nil end
    local l = chLn[p]; if l then l:Remove(); chLn[p]=nil end
end

local function renderChams(camPos)
    local viewport = Camera.ViewportSize
    local ox, oy
    if Lines.origin == "Top" then ox, oy = viewport.X*0.5, 0
    elseif Lines.origin == "Center" then ox, oy = viewport.X*0.5, viewport.Y*0.5
    else ox, oy = viewport.X*0.5, viewport.Y end
    local camFilter = {Camera}
    local lc = LP.Character; if lc then table.insert(camFilter, lc) end
    for pl, hl in pairs(chHl) do
        local cache = charCache[pl]
        if not cache and os.clock() >= (charCacheRetryAt[pl] or 0) then rebuildChar(pl); cache = charCache[pl] end
        local valid = cache and cache.ch and cache.hrp and cache.hum and cache.hum.Health > 0
        local dist = valid and (cache.hrp.Position - camPos).Magnitude or math.huge
        local isTeam = (pl.Team and LP.Team and pl.Team == LP.Team)
        local chamsAllowed = Chams.enabled and valid and dist <= Chams.maxDist and (not isTeam or Chams.team)
        if chamsAllowed then
            if hl.Adornee ~= cache.ch then hl.Adornee = cache.ch end
            hl.FillColor = isTeam and rgb(80,140,255) or Chams.fill
            hl.OutlineColor = Chams.outline
            hl.FillTransparency = Chams.fillA
            hl.OutlineTransparency = Chams.outlineA
            hl.DepthMode = Chams.throughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
            hl.Enabled = true
        else hl.Enabled = false end
        local l = chLn[pl]
        if l and Lines.enabled and valid and dist <= Lines.maxDist then
            local ok = not Lines.visibleCheck or visibleTo(cache.hrp, camPos, camFilter)
            if ok then
                local sp, on = Camera:WorldToViewportPoint(cache.hrp.Position)
                if on then
                    l.From = Vector2.new(ox, oy); l.To = Vector2.new(sp.X, sp.Y)
                    l.Color = (Lines.mode=="Custom" and Lines.custom) or CM[Lines.mode] or rgb(255,255,255)
                    l.Thickness = Lines.thick; l.Visible = true
                else l.Visible=false end
            else l.Visible=false end
        elseif l then l.Visible=false end
    end
end
local Aim = {enabled=false, smooth=0, snap=0, prediction=0, showFov=false, fov=120, fovThick=1, fovColor=rgb(255,255,255), fovAlpha=0.6, part="Head", team=true, wall=false}

local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1; fovCircle.Filled = false; fovCircle.Visible = false; fovCircle.NumSides = 64
fovCircle.Color = Aim.fovColor; fovCircle.Transparency = Aim.fovAlpha

local function aimTarget(camPos)
    local vp2 = Camera.ViewportSize
    local cX, cY = vp2.X*0.5, vp2.Y*0.5
    local best, bd = nil, Aim.fov
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        if Aim.team and p.Team and p.Team == LP.Team then continue end
        local cache = charCache[p]
        local hum = cache and cache.hum
        local part = cache and (cache.ch:FindFirstChild(Aim.part) or cache.hrp)
        if not hum or hum.Health <= 0 or not part then continue end
        if Aim.wall then
            local filter = {Camera}
            local lc = LP.Character; if lc then table.insert(filter, lc) end
            if not visibleTo(part, camPos, filter) then continue end
        end
        local sp, on = Camera:WorldToViewportPoint(part.Position)
        if not on then continue end
        local dx, dy = sp.X - cX, sp.Y - cY
        local d2 = dx*dx + dy*dy
        if d2 < bd*bd then bd = math.sqrt(d2); best = part end
    end
    return best
end

local function applyAim(dt)
    if not Aim.enabled or UIS:GetFocusedTextBox() then return end
    local camPos = Camera.CFrame.Position
    local target = aimTarget(camPos)
    if not target then return end
    local tPos = target.Position
    if Aim.prediction > 0 then
        local c = charCache[Players:FindFirstChild(target.Parent.Name, true) or nil]
        local hum = target.Parent and target.Parent:FindFirstChildOfClass("Humanoid")
        local hrp = target.Parent and target.Parent:FindFirstChild("HumanoidRootPart")
        if hum and hrp then
            tPos = tPos + hrp.AssemblyLinearVelocity * Aim.prediction
        end
    end
    local current = Camera.CFrame.LookVector
    local desired = (tPos - camPos).Unit
    local alpha = 1
    if Aim.smooth > 0 then alpha = math.clamp(1 - Aim.smooth/100, 0.02, 1) end
    local blended = current:Lerp(desired, alpha)
    if Aim.snap > 0 then
        local ang = math.acos(math.clamp(current:Dot(desired), -1, 1))
        if math.deg(ang) <= Aim.snap then blended = desired end
    end
    Camera.CFrame = CFrame.new(camPos, camPos + blended)
end
local Misc = {
    fullbright=false, antifog=false,
    speedEnabled=false, speedVal=1,
    jumpEnabled=false, jumpVal=1,
    noclip=false,
    fly=false, flySpeed=50,
    wallbang=false,
    murderDetect=false, sheriffDetect=false,
    knifeSkin=false,
}
local KNIFE_SKIN_ID = 119600409670511

local function applyFullbright()
    Lighting.Brightness = 3
    Lighting.ClockTime = 14
    Lighting.Ambient = rgb(190,190,190)
    Lighting.OutdoorAmbient = rgb(220,220,220)
    Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 1
    Lighting.EnvironmentSpecularScale = 1
end
local function applyAntiFog()
    Lighting.FogStart = 0
    Lighting.FogEnd = 1000000
    for _, e in ipairs(Lighting:GetDescendants()) do
        if e:IsA("Atmosphere") then
            e.Density = 0; e.Haze = 0; e.Glare = 0
        end
    end
end
local function enforceLighting()
    if Misc.fullbright then applyFullbright() end
    if Misc.antifog then applyAntiFog() end
end
for _, prop in ipairs({"FogStart","FogEnd","Brightness","ClockTime","Ambient","OutdoorAmbient","GlobalShadows","EnvironmentDiffuseScale","EnvironmentSpecularScale"}) do
    keep(Lighting:GetPropertyChangedSignal(prop):Connect(enforceLighting))
end
keep(Lighting.DescendantAdded:Connect(function(o) if o:IsA("Atmosphere") then task.defer(enforceLighting) end end))

local function applySpeed()
    local ch = LP.Character
    if not ch then return end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = 16 * (Misc.speedEnabled and Misc.speedVal or 1) end
end
local function applyJump()
    local ch = LP.Character
    if not ch then return end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = 50 * (Misc.jumpEnabled and Misc.jumpVal or 1) end
end
keep(LP.CharacterAdded:Connect(function()
    task.wait(0.2)
    applySpeed(); applyJump()
end))

local noclipConn
local function setNoclip(on)
    Misc.noclip = on
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    if on then
        noclipConn = RunService.Stepped:Connect(function()
            local ch = LP.Character; if not ch then return end
            for _, part in ipairs(ch:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
            end
        end)
    else
        local ch = LP.Character
        if ch then
            for _, part in ipairs(ch:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end
end

local flyConn
local function setFly(on)
    Misc.fly = on
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if on then
        local bv = nil
        flyConn = RunService.RenderStepped:Connect(function(dt)
            local ch = LP.Character; if not ch then return end
            local hrp = ch:FindFirstChild("HumanoidRootPart"); if not hrp then return end
            local hum = ch:FindFirstChildOfClass("Humanoid"); if hum then hum.PlatformStand = true end
            if not bv or bv.Parent ~= hrp then
                local old = hrp:FindFirstChild("CloudFlyVelocity")
                if old then old:Destroy() end
                bv = new("BodyVelocity", {Name="CloudFlyVelocity", MaxForce=Vector3.new(1e6,1e6,1e6), P=1e6, Velocity=Vector3.new(0,0,0)}, hrp)
            end
            local move = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
            bv.Velocity = move.Magnitude > 0 and move.Unit * Misc.flySpeed or Vector3.zero
        end)
    else
        local ch = LP.Character
        if ch then
            local hrp = ch:FindFirstChild("HumanoidRootPart")
            if hrp then
                local bv = hrp:FindFirstChild("CloudFlyVelocity"); if bv then bv:Destroy() end
            end
            local hum = ch:FindFirstChildOfClass("Humanoid"); if hum then hum.PlatformStand = false end
        end
    end
end

local MURDER_NAMES = {Knife=true, KnifeServer=true}
local SHERIFF_NAMES = {Gun=true, Revolver=true, Pistol=true}
local hlKnife, hlSheriff = {}, {}

local function findTool(player)
    if not player or not player.Character then return nil end
    return player.Character:FindFirstChildOfClass("Tool")
end
local function tagPlayer(role, player)
    if not player or player == LP then return end
    local store = (role == "murder") and hlKnife or hlSheriff
    if store[player] then return end
    local ch = player.Character; if not ch then return end
    local hl = new("Highlight", {Name="Cloud_"..role, DepthMode=Enum.HighlightDepthMode.AlwaysOnTop, FillColor=(role=="murder" and rgb(255,40,40) or rgb(60,130,255)), OutlineColor=rgb(255,255,255), FillTransparency=0.55, OutlineTransparency=0.3, Adornee=ch, Enabled=true, Parent=parentGui})
    store[player] = hl
    keep(player.CharacterAdded:Connect(function(newCh)
        if hl.Parent then hl.Adornee = newCh end
    end))
end

local function scanTools()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local tool = findTool(p)
            if tool then
                if Misc.murderDetect and MURDER_NAMES[tool.Name] then tagPlayer("murder", p) end
                if Misc.sheriffDetect and SHERIFF_NAMES[tool.Name] then tagPlayer("sheriff", p) end
            end
        end
    end
end
keep(Workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("Tool") then task.defer(scanTools) end
end))

local function applyKnifeSkin()
    if not Misc.knifeSkin then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local tool = findTool(p)
            if tool and MURDER_NAMES[tool.Name] then
                local handle = tool:FindFirstChild("Handle")
                if handle and not handle:FindFirstChild("CloudKnifeMesh") then
                    for _, c in ipairs(handle:GetChildren()) do
                        if c:IsA("MeshPart") or c:IsA("SpecialMesh") then c:Destroy() end
                    end
                    local mp = new("MeshPart", {Name="CloudKnifeMesh", Size=Vector3.new(0.4,1.2,0.2), MeshId="rbxassetid://"..KNIFE_SKIN_ID, TextureID="", Parent=handle})
                    local weld = new("WeldConstraint", {Part0=handle, Part1=mp})
                end
            end
        end
    end
end
local wallbangConn
local function setWallbang(on)
    Misc.wallbang = on
    if wallbangConn then wallbangConn:Disconnect(); wallbangConn = nil end
    if not on then return end
    local oldRay = RaycastParams.new()
    oldRay.FilterType = Enum.RaycastFilterType.Exclude
    wallbangConn = RunService.Heartbeat:Connect(function()
        local ch = LP.Character; if not ch then return end
        local hrp = ch:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local camPos = Camera.CFrame.Position
        oldRay.FilterDescendantsInstances = {ch, Camera}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                local head = p.Character:FindFirstChild("Head")
                if hum and head and hum.Health > 0 then
                    local dir = (head.Position - camPos)
                    local hit = Workspace:Raycast(camPos, dir, oldRay)
                    if hit and hit.Instance then
                        local targetChar = hit.Instance:FindFirstAncestorOfClass("Model")
                        if targetChar and targetChar == p.Character then
                            hit.Instance.CanCollide = false
                        end
                    end
                end
            end
        end
    end)
end

local renderConn = RunService.RenderStepped:Connect(function(dt)
    Camera = Workspace.CurrentCamera or Camera
    if not Camera then return end
    local camPos = Camera.CFrame.Position
    fovCircle.Visible = Aim.showFov
    if Aim.showFov then
        local v = Camera.ViewportSize
        fovCircle.Position = Vector2.new(v.X*0.5, v.Y*0.5)
        fovCircle.Radius = Aim.fov
        fovCircle.Color = Aim.fovColor
        fovCircle.Transparency = Aim.fovAlpha
        fovCircle.Thickness = Aim.fovThick
    end
    applyAim(dt)
    if F2.enabled then render2D(camPos)
    else for i=1,#list2D do hide2D(list2D[i]) end end
    if F3.enabled then render3D(camPos)
    else for _, d in ipairs(list3D) do hide3D(d) end end
    if Skel.enabled then renderSkeleton(camPos)
    else for _, e in pairs(skeletonDraw) do hideSkel(e) end end
    renderChams(camPos)
    if Misc.murderDetect or Misc.sheriffDetect then task.spawn(scanTools) end
    if Misc.knifeSkin then task.spawn(applyKnifeSkin) end
end)

local function initPlayer(p)
    add2D(p); add3D(p); addSkel(p); addChams(p)
    if p.Character then rebuildChar(p) end
end
for _, p in ipairs(Players:GetPlayers()) do initPlayer(p) end
keep(Players.PlayerAdded:Connect(initPlayer))
keep(Players.PlayerRemoving:Connect(function(p)
    remove2D(p); remove3D(p); removeSkel(p); removeChams(p)
    charCache[p]=nil; charCacheRetryAt[p]=nil
    if hlKnife[p] then hlKnife[p]:Destroy(); hlKnife[p]=nil end
    if hlSheriff[p] then hlSheriff[p]:Destroy(); hlSheriff[p]=nil end
end))
makeTab("home")
makeTab("visuals", {"2d","3d","skeleton","chams","lines"})
makeTab("aim", {"aimbot"})
makeTab("misc", {"sex"})
makeTab("settings")

local homeS = makeSection("Welcome", tabs["home"].page)
new("TextLabel", {Parent=homeS, Size=UDim2.new(1,0,0,44), BackgroundTransparency=1, Text="cloud — private", Font=Enum.Font.GothamBlack, TextSize=16, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
new("TextLabel", {Parent=homeS, Size=UDim2.new(1,0,0,60), BackgroundTransparency=1, Text="Нажми RightShift чтобы открыть/закрыть меню.\nНа мобильных — иконка слева сверху.", Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left, TextWrapped=true})

local v2 = makeSection("2D Box", tabs["visuals"].pages["2d"])
makeToggle(v2, "Enabled", false, function(v) F2.enabled = v end)
makeDropdown(v2, "Box Type", {"Box 2D"}, "Box 2D")
makeDropdown(v2, "2D Box Type", {"Normal","Corners"}, "Normal", function(v) F2.boxType = v end)
makeDropdown(v2, "Box Filling", {"Solid","Gradient"}, "Solid", function(v) F2.boxFill = v end)
makeToggle(v2, "Visible Check", true, function(v) F2.visibleCheck = v end)
makeSlider(v2, "Thickness", 1, 6, 2, function(v) F2.thick = v end)
makeToggle(v2, "Rounding", false, function(v) F2.rounding = v end)
makeToggle(v2, "Outline", true, function(v) F2.outline = v end)
makeSlider(v2, "Outline Thickness", 1, 6, 1, function(v) F2.outlineThick = v end)
makeToggle(v2, "Distance", false, function(v) F2.showDist = v end)
makeDropdown(v2, "Distance Position", {"Top","Bottom"}, "Top", function(v) F2.distPos = v end)
makeToggle(v2, "Health Bar", false, function(v) F2.showHP = v end)
makeDropdown(v2, "Health Position", {"Left","Right"}, "Left", function(v) F2.hpPos = v end)
makeToggle(v2, "Name", false, function(v) F2.showName = v end)
makeDropdown(v2, "Name Position", {"Top","Bottom"}, "Bottom", function(v) F2.namePos = v end)
makeToggle(v2, "Flags", false, function(v) F2.showFlags = v end)
makeToggle(v2, "Head Circle", false, function(v) F2.showHead = v end)
makeSlider(v2, "Head Circle Thickness", 1, 6, 1, function(v) F2.headThick = v end)
makeToggle(v2, "Glow", false, function(v) F2.showGlow = v end)
makeSlider(v2, "Glow Thickness", 1, 6, 1, function(v) F2.glowThick = v end)
makeDropdown(v2, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) F2.mode = v end)
makeColor(v2, "Custom Color", rgb(255,255,255), function(v) F2.custom = v end)
makeSlider(v2, "Max Distance", 200, 2500, 2500, function(v) F2.maxDist = v end)

local v3 = makeSection("3D Box", tabs["visuals"].pages["3d"])
makeToggle(v3, "Enabled", false, function(v) F3.enabled = v end)
makeDropdown(v3, "Box Type", {"Box 3D"}, "Box 3D")
makeDropdown(v3, "3D Box Type", {"Full","Edges"}, "Full", function(v) F3.boxType = v end)
makeToggle(v3, "Visible Check", true, function(v) F3.visibleCheck = v end)
makeSlider(v3, "Thickness", 1, 6, 1, function(v) F3.thick = v end)
makeToggle(v3, "Outline", true, function(v) F3.outline = v end)
makeSlider(v3, "Outline Thickness", 1, 6, 1, function(v) F3.outlineThick = v end)
makeToggle(v3, "Distance", false, function(v) F3.showDist = v end)
makeToggle(v3, "Health Bar", false, function(v) F3.showHP = v end)
makeToggle(v3, "Name", false, function(v) F3.showName = v end)
makeToggle(v3, "Flags", false, function(v) F3.showFlags = v end)
makeDropdown(v3, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) F3.mode = v end)
makeColor(v3, "Custom Color", rgb(255,255,255), function(v) F3.custom = v end)
makeSlider(v3, "Max Distance", 200, 2500, 2500, function(v) F3.maxDist = v end)

local vs = makeSection("Skeleton", tabs["visuals"].pages["skeleton"])
makeToggle(vs, "Skeleton", false, function(v) Skel.enabled = v end)
makeToggle(vs, "Joints", true, function(v) Skel.joints = v end)
makeSlider(vs, "Thickness", 1, 6, 1, function(v) Skel.thick = v end)
makeToggle(vs, "Visible Check", true, function(v) Skel.visibleCheck = v end)
makeToggle(vs, "Outline", true, function(v) Skel.outline = v end)
makeSlider(vs, "Outline Thickness", 1, 6, 1, function(v) Skel.outlineThick = v end)
makeToggle(vs, "Distance", false, function(v) Skel.showDist = v end)
makeToggle(vs, "Health Bar", false, function(v) Skel.showHP = v end)
makeToggle(vs, "Name", false, function(v) Skel.showName = v end)
makeDropdown(vs, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) Skel.mode = v end)
makeColor(vs, "Custom Color", rgb(255,255,255), function(v) Skel.custom = v end)
makeSlider(vs, "Max Distance", 200, 2500, 2500, function(v) Skel.maxDist = v end)

local vc = makeSection("Chams", tabs["visuals"].pages["chams"])
makeToggle(vc, "Enemy Chams", false, function(v) Chams.enabled = v end)
makeToggle(vc, "Teammate Chams", false, function(v) Chams.team = v end)
makeDropdown(vc, "Material", {"Solid","Shaded","Glow","Glow Outline","Iridescent","Water Flow","Glossy"}, "Solid", function(v) Chams.material = v end)
makeToggle(vc, "Through-walls pass", true, function(v) Chams.throughWalls = v end)
makeDropdown(vc, "Through-walls Material", {"Solid","Shaded","Glow","Glow Outline"}, "Solid")
makeToggle(vc, "Overlay material", false, function(v) Chams.overlay = v end)
makeDropdown(vc, "Overlay Material Type", {"Solid","Shaded","Glow"}, "Solid", function(v) Chams.overlayType = v end)
makeColor(vc, "Fill Color", rgb(255,60,60), function(v) Chams.fill = v end)
makeColor(vc, "Outline Color", rgb(255,255,255), function(v) Chams.outline = v end)
makeSlider(vc, "Fill Transparency", 0, 1, 0.45, function(v) Chams.fillA = v end)
makeSlider(vc, "Outline Transparency", 0, 1, 0, function(v) Chams.outlineA = v end)
makeSlider(vc, "Max Distance", 200, 2500, 2500, function(v) Chams.maxDist = v end)

local vl = makeSection("Lines", tabs["visuals"].pages["lines"])
makeToggle(vl, "Snap Lines", false, function(v) Lines.enabled = v end)
makeDropdown(vl, "Origin", {"Bottom","Center","Top"}, "Bottom", function(v) Lines.origin = v end)
makeSlider(vl, "Thickness", 1, 6, 1, function(v) Lines.thick = v end)
makeToggle(vl, "Visible Check", true, function(v) Lines.visibleCheck = v end)
makeToggle(vl, "Outline", true, function(v) Lines.outline = v end)
makeSlider(vl, "Outline Thickness", 1, 6, 1, function(v) Lines.outlineThick = v end)
makeToggle(vl, "Distance", false, function(v) Lines.showDist = v end)
makeToggle(vl, "Health Bar", false, function(v) Lines.showHP = v end)
makeToggle(vl, "Name", false, function(v) Lines.showName = v end)
makeToggle(vl, "Flags", false, function(v) Lines.showFlags = v end)
makeDropdown(vl, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) Lines.mode = v end)
makeColor(vl, "Custom Color", rgb(255,255,255), function(v) Lines.custom = v end)
makeSlider(vl, "Max Distance", 200, 2500, 2500, function(v) Lines.maxDist = v end)

local aimS = makeSection("Aimbot", tabs["aim"].pages["aimbot"])
makeToggle(aimS, "Enabled", false, function(v) Aim.enabled = v end)
makeSlider(aimS, "Smoothness", 0, 80, 0, function(v) Aim.smooth = v end)
makeSlider(aimS, "Snap", 0, 30, 0, function(v) Aim.snap = v end)
makeSlider(aimS, "Prediction", 0, 1.5, 0, function(v) Aim.prediction = v end)
makeToggle(aimS, "Show FOV", false, function(v) Aim.showFov = v end)
makeSlider(aimS, "FOV", 10, 180, 120, function(v) Aim.fov = v end)
makeSlider(aimS, "FOV Thickness", 1, 5, 1, function(v) Aim.fovThick = v end)
makeDropdown(aimS, "Target Part", {"Head","HumanoidRootPart","UpperTorso"}, "Head", function(v) Aim.part = v end)
makeToggle(aimS, "Team Check", true, function(v) Aim.team = v end)
makeToggle(aimS, "Wall Check", false, function(v) Aim.wall = v end)

local ms = makeSection("Misc", tabs["misc"].pages["sex"])
makeToggle(ms, "Fullbright", false, function(v) Misc.fullbright = v; if v then applyFullbright() end end)
makeToggle(ms, "AntiFog", false, function(v) Misc.antifog = v; if v then applyAntiFog() end end)
makeToggle(ms, "Speedhack", false, function(v) Misc.speedEnabled = v; applySpeed() end)
makeSlider(ms, "Speed Multiplier", 1, 100, 1, function(v) Misc.speedVal = v; applySpeed() end)
makeToggle(ms, "Jumphack", false, function(v) Misc.jumpEnabled = v; applyJump() end)
makeSlider(ms, "Jump Multiplier", 1, 100, 1, function(v) Misc.jumpVal = v; applyJump() end)
makeToggle(ms, "Noclip", false, function(v) setNoclip(v) end)
makeToggle(ms, "Floating Noclip Button", false, function(v)
    if v then
        if not _G.__cloudNoclipBtn then
            local btn = new("TextButton", {Name="CloudNoclipBtn", Parent=Gui, Size=UDim2.fromOffset(60,60), Position=UDim2.new(0,14,1,-74), BackgroundColor3=C.elem, Text="NC", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=14, BorderSizePixel=0, AutoButtonColor=false})
            new("UICorner", {CornerRadius=UDim.new(0,12)}, btn)
            new("UIStroke", {Color=C.stroke}, btn)
            _G.__cloudNoclipBtn = btn
            local drag=false; local ds, sp
            btn.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=true; ds=i.Position; sp=btn.Position end end)
            keep(UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-ds; btn.Position=UDim2.new(sp.X.Scale, sp.X.Offset+d.X, sp.Y.Scale, sp.Y.Offset+d.Y) end end))
            keep(UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end end))
            btn.MouseButton1Click:Connect(function()
                setNoclip(not Misc.noclip)
                btn.BackgroundColor3 = Misc.noclip and C.ok or C.elem
            end)
        end
        _G.__cloudNoclipBtn.Visible = true
    else
        if _G.__cloudNoclipBtn then _G.__cloudNoclipBtn.Visible = false end
    end
end)
makeToggle(ms, "Fly", false, function(v) setFly(v) end)
makeSlider(ms, "Fly Speed", 1, 100, 50, function(v) Misc.flySpeed = v end)
makeToggle(ms, "Wallbang", false, function(v) setWallbang(v) end)
makeToggle(ms, "Detect Murder", false, function(v) Misc.murderDetect = v end)
makeToggle(ms, "Detect Sheriff", false, function(v) Misc.sheriffDetect = v end)
makeToggle(ms, "Knife Skin", false, function(v) Misc.knifeSkin = v end)
local settingsPage = tabs["settings"].page
local infoCard = new("Frame", {Parent=settingsPage, Size=UDim2.new(1,0,0,110), BackgroundColor3=C.elem, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,10)}, infoCard)
new("UIStroke", {Color=C.stroke}, infoCard)
new("ImageLabel", {Parent=infoCard, Size=UDim2.fromOffset(64,64), Position=UDim2.new(0,14,0.5,-32), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("TextLabel", {Parent=infoCard, BackgroundTransparency=1, Position=UDim2.new(0,88,0,10), Size=UDim2.new(1,-100,0,26), Text="CLOUD", Font=Enum.Font.GothamBlack, TextSize=18, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
new("TextLabel", {Parent=infoCard, BackgroundTransparency=1, Position=UDim2.new(0,88,0,34), Size=UDim2.new(1,-100,0,14), Text="private edition", Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left})

local statsCard = new("Frame", {Parent=settingsPage, Size=UDim2.new(1,0,0,190), BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y})
new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, statsCard)

local function mkRow(parent, label, value)
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,32), BackgroundColor3=C.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,7)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(0.55,0,1,0), BackgroundTransparency=1, Text=label, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left})
    local v = new("TextLabel", {Parent=f, Size=UDim2.new(0.45,0,1,0), Position=UDim2.new(0.55,0,0,0), BackgroundTransparency=1, Text=value, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Right})
    return v
end

local rowMsk = mkRow(statsCard, "Moscow time", "00:00:00")
local rowUp  = mkRow(statsCard, "Session", "00:00:00")
local rowFps = mkRow(statsCard, "FPS", "0")
local rowPing = mkRow(statsCard, "Ping", "0 ms")
local rowPlayers = mkRow(statsCard, "Players online", "0")

local startTime = os.time()
local function mskTime()
    local utc = os.date("!*t")
    local h = (utc.hour + 3) % 24
    return string.format("%02d:%02d:%02d", h, utc.min, utc.sec)
end
local function fmtDur(s)
    return string.format("%02d:%02d:%02d", math.floor(s/3600), math.floor((s%3600)/60), s%60)
end
local fpsCounter, fpsLast = 0, os.clock()
local statConn = RunService.RenderStepped:Connect(function()
    fpsCounter = fpsCounter + 1
end)
keep(statConn)
task.spawn(function()
    while Gui.Parent do
        task.wait(0.5)
        rowMsk.Text = mskTime()
        rowUp.Text = fmtDur(os.time() - startTime)
        local now = os.clock()
        local fps = fpsCounter / (now - fpsLast)
        fpsCounter = 0; fpsLast = now
        rowFps.Text = tostring(math.floor(fps + 0.5))
        local stat = Stats.Network.ServerStatsItem["Data Ping"]
        local ping = 0
        if stat then pcall(function() ping = stat:GetValue() end) end
        rowPing.Text = string.format("%d ms", math.floor(ping))
        rowPlayers.Text = tostring(#Players:GetPlayers())
    end
end)

local setS = makeSection("Menu", settingsPage)
makeButton(setS, "Unload", function()
    if renderConn then renderConn:Disconnect() end
    for i = #conns, 1, -1 do pcall(function() conns[i]:Disconnect() end); conns[i]=nil end
    if noclipConn then noclipConn:Disconnect() end
    if flyConn then flyConn:Disconnect() end
    if wallbangConn then wallbangConn:Disconnect() end
    for pl in pairs(chHl) do removeChams(pl) end
    for pl in pairs(drawPool2D) do remove2D(pl) end
    for pl in pairs(drawPool3D) do remove3D(pl) end
    for pl in pairs(skeletonDraw) do removeSkel(pl) end
    for _, hl in pairs(hlKnife) do hl:Destroy() end
    for _, hl in pairs(hlSheriff) do hl:Destroy() end
    fovCircle:Remove()
    Gui:Destroy()
end)
makeButton(setS, "Destroy watermark button", function()
    if _G.__cloudNoclipBtn then _G.__cloudNoclipBtn:Destroy(); _G.__cloudNoclipBtn=nil end
end)

selectTab("home")

local drag, dS, sP
TopBar.InputBegan:Connect(function(i)
    local t = i.UserInputType
    if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then drag = true; dS = i.Position; sP = Main.Position end
end)
keep(UIS.InputChanged:Connect(function(i)
    if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dS
        Main.Position = UDim2.new(sP.X.Scale, sP.X.Offset + d.X, sP.Y.Scale, sP.Y.Offset + d.Y)
    end
end))
keep(UIS.InputEnded:Connect(function(i)
    local t = i.UserInputType
    if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
end))
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local OpenBtn = new("TextButton", {Parent=Gui, Size=UDim2.fromOffset(48,48), Position=UDim2.new(0,10,0,10), BackgroundColor3=C.bg, Text="", BorderSizePixel=0, AutoButtonColor=false, Visible=false})
new("UICorner", {CornerRadius=UDim.new(1,0)}, OpenBtn)
new("UIStroke", {Color=C.stroke}, OpenBtn)
new("ImageLabel", {Parent=OpenBtn, Size=UDim2.new(0.7,0,0.7,0), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)
if isMobile then OpenBtn.Visible = true end
keep(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end))
