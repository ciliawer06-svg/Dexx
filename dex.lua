-- TWKS build: cloud ESP v1.0.2 (delta fix)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer
if not LP then repeat task.wait(0.1) until Players.LocalPlayer; LP = Players.LocalPlayer end

-- ждём камеру, но не вечно
local Camera = Workspace.CurrentCamera
if not Camera then repeat task.wait(0.05) until Workspace.CurrentCamera; Camera = Workspace.CurrentCamera end
if not Camera then
	for _ = 1, 120 do
		Camera = Workspace.CurrentCamera
		if Camera then break end
		task.wait(0.05)
	end
end
Camera = Camera or Workspace.CurrentCamera

local lifetimeConnections = {}
local function keepConnection(c)
	lifetimeConnections[#lifetimeConnections + 1] = c
	return c
end

-- заглушка Drawing, если исполнитель его не дал
if not Drawing or type(Drawing.new) ~= "function" then
	local function stub()
		return setmetatable({}, {
			__index = function(t, k)
				local f = function() end
				rawset(t, k, f)
				return f
			end,
			__newindex = function(t, k, v) rawset(t, k, v) end,
		})
	end
	Drawing = {new = function() return stub() end}
end

-- ===== Bush optimize =====
local function hideBushPart(obj)
	if obj:IsA("BasePart") then obj.LocalTransparencyModifier = 1
	elseif obj:IsA("Decal") or obj:IsA("Texture") then obj.Transparency = 1
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") then obj.Enabled = false end
end
local function hideBushTree(root)
	if root:IsA("BasePart") or root:IsA("Decal") or root:IsA("Texture")
		or root:IsA("ParticleEmitter") or root:IsA("Beam") or root:IsA("Trail") then hideBushPart(root) end
	task.spawn(function()
		local descendants = root:GetDescendants()
		for i = 1, #descendants do
			hideBushPart(descendants[i])
			if i % 250 == 0 then task.wait() end
		end
	end)
end
task.spawn(function()
	local descendants = Workspace:GetDescendants()
	for i = 1, #descendants do
		if descendants[i].Name == "Bush" then hideBushTree(descendants[i]) end
		if i % 500 == 0 then task.wait() end
	end
end)
local bushAddedConn = Workspace.DescendantAdded:Connect(function(obj)
	if obj.Name == "Bush" then hideBushTree(obj) return end
	local ancestor = obj.Parent
	while ancestor and ancestor ~= Workspace do
		if ancestor.Name == "Bush" then hideBushPart(obj) return end
		ancestor = ancestor.Parent
	end
end)

local clampi, floor, abs, min, max = math.clamp, math.floor, math.abs, math.min, math.max
local sqrt = math.sqrt
local Insert, Remove, Clear = table.insert, table.remove, table.clear
local function new(class, props, parent)
	local o = Instance.new(class)
	if parent then o.Parent = parent end
	if props then for k, v in next, props do o[k] = v end end
	return o
end
local function safe(fn, ...) pcall(fn, ...) end

-- ===== HideBody =====
local HideBody = {enabled = false}
local bodyParts = {}
local function isBodyPart(v)
	local n = v.Name:lower()
	local pn = v.Parent and v.Parent.Name:lower() or ""
	return n:find("leg",1,true) or n:find("foot",1,true) or n:find("arm",1,true)
		or n:find("hand",1,true) or n:find("torso",1,true) or n:find("head",1,true)
		or n:find("huy72727282",1,true) or pn:find("legs",1,true) or pn:find("huy72727282",1,true)
end
local function cacheBodyParts()
	local list = {}
	local ch = LP.Character
	if not ch then bodyParts = list return end
	for _, v in ipairs(ch:GetDescendants()) do
		if (v:IsA("BasePart") or v:IsA("MeshPart")) and isBodyPart(v) and not (v.Parent and v.Parent:IsA("Tool")) then
			list[#list+1] = v
		end
	end
	bodyParts = list
end
local function setBodyTransparency(t)
	for i = 1, #bodyParts do
		local v = bodyParts[i]
		if v and v.Parent then v.LocalTransparencyModifier = t; v.Transparency = t end
	end
end
if LP.Character then cacheBodyParts() end
keepConnection(LP.CharacterAdded:Connect(function() task.wait(0.2); cacheBodyParts() end))

-- ===== Character cache =====
local charCache = {}
local charCacheRetryAt = {}
local CHAR_CACHE_RETRY_INTERVAL = 1.0
local function rebuildChar(p)
	charCacheRetryAt[p] = os.clock() + CHAR_CACHE_RETRY_INTERVAL
	local c = p.Character
	if not c then charCache[p] = nil; return end
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	local hd = c:FindFirstChild("Head")
	local part = c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
	local body = {}
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("BasePart") then body[d.Name] = d end
	end
	charCache[p] = {ch=c, hrp=hrp, hum=hum, head=hd, part=part, body=body}
end
local function onChar(p)
	rebuildChar(p)
	if p.Character then
		keepConnection(p.Character.AncestryChanged:Connect(function()
			if not p.Character then charCache[p] = nil end
		end))
	end
end
for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LP then
		keepConnection(p.CharacterAdded:Connect(function() task.wait(0.3); onChar(p) end))
		if p.Character then onChar(p) end
	end
end
keepConnection(Players.PlayerAdded:Connect(function(p)
	keepConnection(p.CharacterAdded:Connect(function() task.wait(0.3); onChar(p) end))
end))
keepConnection(Players.PlayerRemoving:Connect(function(p) charCache[p] = nil; charCacheRetryAt[p] = nil end))

-- ===== GUI =====
local function resolveParentGui()
	local ok, hui = pcall(function() return gethui and gethui() end)
	if ok and hui then return hui end
	local pg = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 5)
	if pg then return pg end
	return LP
end
local parentGui = resolveParentGui()

local isMobile = UIS.TouchEnabled
local LOGO = "rbxassetid://103534451144540"
local C = {
	bg=Color3.fromRGB(0,0,0), panel=Color3.fromRGB(10,10,10), elem=Color3.fromRGB(18,18,18),
	hover=Color3.fromRGB(28,28,28), accent=Color3.fromRGB(255,255,255),
	text=Color3.fromRGB(255,255,255), dim=Color3.fromRGB(120,120,120), stroke=Color3.fromRGB(30,30,30),
}

local Gui = Instance.new("ScreenGui")
Gui.Name = "CloudUI"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Enabled = true
Gui.DisplayOrder = 999
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parented = pcall(function() Gui.Parent = parentGui end)
if not parented or not Gui.Parent then
	Gui.Parent = LP:WaitForChild("PlayerGui", 10) or LP
end
if not Gui.Parent then
	local pg = LP:WaitForChild("PlayerGui", 10)
	if pg then Gui.Parent = pg end
end
task.wait(0.1)
if syn and syn.protect_gui then pcall(syn.protect_gui, Gui) end

local function getViewport()
	local cam = Workspace.CurrentCamera
	local v = cam and cam.ViewportSize
	if not v or v.X < 50 or v.Y < 50 then
		v = Vector2.new(1280, 720)
	end
	return v
end

local vp = getViewport()
local isSmall = isMobile or vp.X < 700
local W = isSmall and min(600, vp.X-16) or 600
local H = isSmall and min(440, vp.Y-16) or 400
local curScale = 1

local Main = new("Frame", {Parent=Gui, Size=UDim2.fromOffset(W,H), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=C.bg, BorderSizePixel=0, ClipsDescendants=true, Visible=true, ZIndex=2})
new("UICorner", {CornerRadius=UDim.new(0,12)}, Main)
new("UIStroke", {Color=C.stroke, Thickness=1}, Main)
local TopBar = new("Frame", {Parent=Main, Size=UDim2.new(1,0,0,40), BackgroundColor3=C.bg, BorderSizePixel=0, ZIndex=3})
new("UICorner", {CornerRadius=UDim.new(0,12)}, TopBar)
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,12), Position=UDim2.new(0,0,1,-12), BackgroundColor3=C.bg, BorderSizePixel=0})
local LogoTop = new("ImageLabel", {Parent=TopBar, Size=UDim2.fromOffset(28,28), Position=UDim2.new(0,12,0.5,-14), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("UICorner", {CornerRadius=UDim.new(1,0)}, LogoTop)
new("TextLabel", {Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0,48,0,0), Size=UDim2.new(0,200,1,0), Font=Enum.Font.GothamBold, Text="CLOUD", TextColor3=C.text, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left})
local CloseBtn = new("TextButton", {Parent=TopBar, Size=UDim2.fromOffset(40,40), Position=UDim2.new(1,-40,0,0), BackgroundColor3=C.bg, Text="×", TextColor3=C.dim, Font=Enum.Font.Gotham, TextSize=22, BorderSizePixel=0, AutoButtonColor=false, ZIndex=4})
CloseBtn.MouseEnter:Connect(function() CloseBtn.TextColor3 = C.accent end)
CloseBtn.MouseLeave:Connect(function() CloseBtn.TextColor3 = C.dim end)
local Body = new("Frame", {Parent=Main, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40), BackgroundTransparency=1, BorderSizePixel=0})
local sidebarW = isMobile and 110 or 150
local Sidebar = new("Frame", {Parent=Body, Size=UDim2.new(0,sidebarW,1,0), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,10)}, Sidebar)
new("UIPadding", {PaddingTop=UDim.new(0,12), PaddingBottom=UDim.new(0,12), PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, Sidebar)
local SideList = new("Frame", {Parent=Sidebar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1})
new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, SideList)
local Right = new("Frame", {Parent=Body, Size=UDim2.new(1,-(sidebarW+16),1,-16), Position=UDim2.new(0,sidebarW+8,0,8), BackgroundTransparency=1, BorderSizePixel=0})
local SubBar = new("Frame", {Parent=Right, Size=UDim2.new(1,0,0,32), BackgroundColor3=C.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,8)}, SubBar)
new("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, SubBar)
new("UIPadding", {PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,4), PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4)}, SubBar)
local PageHost = new("Frame", {Parent=Right, Size=UDim2.new(1,0,1,-40), Position=UDim2.new(0,0,0,40), BackgroundTransparency=1, BorderSizePixel=0})
local tabs = {}
local activeTab, activeSub

-- кнопка-иконка (для мобилы, когда меню закрыто)
local toggleBtn = new("TextButton", {Parent=Gui, Size=UDim2.fromOffset(46,46), Position=UDim2.new(0,14,0.5,-23), BackgroundColor3=C.panel, Text="☁", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=20, BorderSizePixel=0, AutoButtonColor=false, Visible=false, ZIndex=100})
new("UICorner", {CornerRadius=UDim.new(1,0)}, toggleBtn)
new("UIStroke", {Color=C.stroke, Thickness=1}, toggleBtn)

local function setSubVisible(tabName, subName)
	local t = tabs[tabName]; if not t then return end
	for n, p in pairs(t.pages) do p.Visible = (n == subName) end
	for n, b in pairs(t.subBtns) do
		local on = (n == subName); b.BackgroundColor3 = on and C.hover or C.panel; b.TextColor3 = on and C.accent or C.dim
	end
	activeSub = subName
end
local function selectTab(name)
	activeTab = name
	for n, t in pairs(tabs) do
		local on = (n == name)
		t.btn.BackgroundColor3 = on and C.hover or C.panel; t.btn.TextColor3 = on and C.accent or C.dim
		t.page.Visible = on
		if t.subHolder then t.subHolder.Visible = on and #t.subList > 0 end
	end
	local t = tabs[name]
	if t and #t.subList > 0 then
		SubBar.Visible = true; PageHost.Position = UDim2.new(0,0,0,40); PageHost.Size = UDim2.new(1,0,1,-40)
		setSubVisible(name, t.subList[1])
	else
		SubBar.Visible = false; PageHost.Position = UDim2.new(0,0,0,0); PageHost.Size = UDim2.new(1,0,1,0)
	end
end
local function makeTab(name, subs)
	local btn = new("TextButton", {Parent=SideList, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.panel, Text=name, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left, BorderSizePixel=0, AutoButtonColor=false})
	new("UICorner", {CornerRadius=UDim.new(0,6)}, btn)
	new("UIPadding", {PaddingLeft=UDim.new(0,12)}, btn)
	local page = new("Frame", {Parent=PageHost, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
	local tab = {btn=btn, page=page, pages={}, subBtns={}, subList={}, subHolder=nil}
	if subs and #subs > 0 then
		local holder = new("Frame", {Parent=SubBar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
		new("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4), VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, holder)
		tab.subHolder = holder
		for _, sn in ipairs(subs) do
			local sb = new("TextButton", {Parent=holder, Size=UDim2.new(0,80,1,0), BackgroundColor3=C.panel, Text=sn, Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, BorderSizePixel=0, AutoButtonColor=false})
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
	new("TextLabel", {Parent=h, Size=UDim2.new(1,0,0,18), BackgroundTransparency=1, Text=title, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=C.accent, TextXAlignment=Enum.TextXAlignment.Left})
	return h
end
local function makeToggle(parent, text, default, cb)
	local state = default or false
	local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
	new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
	new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
	new("TextLabel", {Parent=f, Size=UDim2.new(1,-50,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
	local sw = new("Frame", {Parent=f, Size=UDim2.fromOffset(36,18), Position=UDim2.new(1,-36,0.5,-9), BackgroundColor3=state and C.accent or C.hover, BorderSizePixel=0})
	new("UICorner", {CornerRadius=UDim.new(1,0)}, sw)
	local knob = new("Frame", {Parent=sw, Size=UDim2.fromOffset(14,14), Position=state and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7), BackgroundColor3=state and C.bg or C.dim, BorderSizePixel=0})
	new("UICorner", {CornerRadius=UDim.new(1,0)}, knob)
	local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
	local function apply(v)
		state = v
		sw.BackgroundColor3 = v and C.accent or C.hover
		knob.Position = v and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7)
		knob.BackgroundColor3 = v and C.bg or C.dim
	end
	btn.MouseButton1Click:Connect(function() apply(not state); if cb then pcall(cb, state) end end)
	return {set=apply}
end
local function makeSlider(parent, text, mn, mx, default, cb)
	local range = mx - mn
	local val = default or mn
	local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,44), BackgroundColor3=C.elem, BorderSizePixel=0})
	new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
	new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12), PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6)}, f)
	new("TextLabel", {Parent=f, Size=UDim2.new(1,-50,0,16), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
	local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,50,0,16), Position=UDim2.new(1,-50,0,0), BackgroundTransparency=1, Text=tostring(val), Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
	local bar = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,4), Position=UDim2.new(0,0,0,28), BackgroundColor3=C.hover, BorderSizePixel=0})
	new("UICorner", {CornerRadius=UDim.new(0,2)}, bar)
	local fill = new("Frame", {Parent=bar, Size=UDim2.new((val-mn)/range,0,1,0), BackgroundColor3=C.accent, BorderSizePixel=0})
	new("UICorner", {CornerRadius=UDim.new(0,2)}, fill)
	local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
	local drag = false
	local function set(v)
		val = v; fill.Size = UDim2.new((v-mn)/range,0,1,0); vL.Text = tostring(v)
	end
	local function upd(x)
		local rel = clampi((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
		local nv = floor((mn + range*rel)*100 + 0.5)/100
		if nv ~= val then set(nv); if cb then pcall(cb, val) end end
	end
	btn.InputBegan:Connect(function(i)
		local t = i.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then drag = true; upd(i.Position.X) end
	end)
	keepConnection(UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
	end))
	keepConnection(UIS.InputEnded:Connect(function(i)
		local t = i.UserInputType
		if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag = false end
	end))
	return {set=set}
end
local function makeButton(parent, text, cb)
	local b = new("TextButton", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, AutoButtonColor=false})
	new("UICorner", {CornerRadius=UDim.new(0,6)}, b)
	b.MouseEnter:Connect(function() b.BackgroundColor3 = C.hover end)
	b.MouseLeave:Connect(function() b.BackgroundColor3 = C.elem end)
	b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
	return b
end
local function makeDropdown(parent, text, opts, default, cb)
	local cur = default or opts[1]; local expanded = false
	local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,34), BackgroundColor3=C.elem, BorderSizePixel=0, ClipsDescendants=true})
	new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
	new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
	new("TextLabel", {Parent=f, Size=UDim2.new(1,-100,0,34), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
	local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,100,0,34), Position=UDim2.new(1,-100,0,0), BackgroundTransparency=1, Text=tostring(cur), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Right})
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
	new("UICorner", {CornerRadius=UDim.new(0,6)}, f)
	new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, f)
	new("TextLabel", {Parent=f, Size=UDim2.new(1,-34,1,0), BackgroundTransparency=1, Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
	local box = new("Frame", {Parent=f, Size=UDim2.fromOffset(18,18), Position=UDim2.new(1,-18,0.5,-9), BackgroundColor3=col, BorderSizePixel=0})
	new("UICorner", {CornerRadius=UDim.new(0,4)}, box)
	local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
	local picking = false
	btn.MouseButton1Click:Connect(function()
		if picking then return end
		picking = true
		local g = new("ScreenGui", {Parent=parentGui, ResetOnSpawn=false, DisplayOrder=1000, IgnoreGuiInset=true})
		local fr = new("Frame", {Parent=g, Size=UDim2.fromOffset(200,140), Position=UDim2.new(0.5,-100,0.5,-70), BackgroundColor3=C.panel, BorderSizePixel=0})
		new("UICorner", {CornerRadius=UDim.new(0,10)}, fr)
		new("UIStroke", {Color=C.stroke}, fr)
		new("TextLabel", {Parent=fr, Size=UDim2.new(1,0,0,24), BackgroundTransparency=1, Text="RGB", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12})
		local v = {r=col.R, g=col.G, b=col.B}
		for i, ch in ipairs({"r","g","b"}) do
			local tf = new("Frame", {Parent=fr, Size=UDim2.new(1,-20,0,26), Position=UDim2.new(0,10,0,26+i*28), BackgroundColor3=C.elem, BorderSizePixel=0})
			new("UICorner", {CornerRadius=UDim.new(0,6)}, tf)
			new("TextLabel", {Parent=tf, Size=UDim2.new(0,20,1,0), BackgroundTransparency=1, Text=ch:upper(), TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12})
			local tb = new("TextBox", {Parent=tf, Size=UDim2.new(1,-24,1,0), Position=UDim2.new(0,24,0,0), BackgroundTransparency=1, Text=tostring(floor(v[ch]*255)), TextColor3=C.text, Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=false})
			tb.FocusLost:Connect(function()
				local n = tonumber(tb.Text) or 0
				v[ch] = clampi(n,0,255)/255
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

-- ===== Misc state =====
local Misc = {noGrass=false, antiFog=false, fullbright=false, hideHUD=false, fpsBoost=false, crosshair=false, crossSize=6, crossColor=Color3.new(1,1,1), hitmarker=false, hitmarkerSound=false, showTime=false}
local Noclip = {enabled = false}
local noclipOriginal = {}
local function setNoclip(enabled)
	Noclip.enabled = enabled
	if not enabled then
		for part, original in pairs(noclipOriginal) do
			if part and part.Parent then pcall(function() part.CanCollide = original end) end
		end
		table.clear(noclipOriginal)
	end
end
local function applyNoclip()
	local character = LP.Character
	if not Noclip.enabled or not character then return end
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			if noclipOriginal[part] == nil then noclipOriginal[part] = part.CanCollide end
			if part.CanCollide then part.CanCollide = false end
		end
	end
end

-- ===== Crosshair / Hitmarker / Time =====
local crossGui, hitGui, timeLabel
local function rebuildCrosshair()
	if crossGui then crossGui:Destroy() crossGui=nil end
	if not Misc.crosshair then return end
	crossGui = new("ScreenGui", {Name="Crosshair", ResetOnSpawn=false, Parent=parentGui})
	local c = Misc.crossSize
	local function bar(sx, sy, px, py)
		local f = new("Frame", {Parent=crossGui, Size=UDim2.fromOffset(sx,sy), Position=UDim2.new(0.5,px,0.5,py), BackgroundColor3=Misc.crossColor, BorderSizePixel=0})
		new("UIStroke", {Color=Color3.new(0,0,0), Transparency=0.6}, f)
	end
	bar(c, 2, -c/2, -1)
	bar(2, c, -1, -c/2)
	bar(c, 2, -c/2 - c - 2, -1)
	bar(c, 2, c/2 + 2, -1)
end
local function flashHitmarker()
	if not Misc.hitmarker then return end
	if hitGui then hitGui:Destroy() end
	hitGui = new("ScreenGui", {Name="HitMarker", ResetOnSpawn=false, Parent=parentGui})
	for _, ang in ipairs({45, -45, 135, -135}) do
		new("Frame", {Parent=hitGui, Size=UDim2.fromOffset(14,2), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0, Rotation=ang})
	end
	task.delay(0.2, function() if hitGui then hitGui:Destroy(); hitGui=nil end end)
	if Misc.hitmarkerSound then
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://3690809676"
		s.Volume = 0.4
		s.Parent = parentGui
		s:Play()
		task.delay(0.4, function() s:Destroy() end)
	end
end
local function rebuildTimeLabel()
	if timeLabel then timeLabel:Destroy() timeLabel=nil end
	if not Misc.showTime then return end
	timeLabel = new("TextLabel", {Parent=Gui, Size=UDim2.fromOffset(140,24), Position=UDim2.new(0,10,1,-34), BackgroundTransparency=1, Text="", Font=Enum.Font.GothamBold, TextSize=14, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
end
task.spawn(function()
	while Gui.Parent do
		if timeLabel then timeLabel.Text = "Time: "..string.format("%02d:%02d", Lighting:GetMinutesAfterMidnight()//60, Lighting:GetMinutesAfterMidnight()%60) end
		task.wait(1)
	end
end)

-- ===== FreeCam =====
local FreeCam = {
	enabled = false, speed = 42, sensitivity = 0.22, fov = 70, smoothing = 0.35,
	position = Vector3.zero, yaw = 0, pitch = 0, held = {},
	savedType = nil, savedSubject = nil, savedCFrame = nil, savedFov = nil,
	touchLookId = nil, touchLookPos = nil,
	_curPos = nil, _curCF = nil,
}
local freeCamStepName = "CloudFreeCamStep"
local freeCamOverlay
local function freeCamSetHeld(key, down) FreeCam.held[key] = down end
local function freeCamStop()
	if not FreeCam.enabled then return end
	FreeCam.enabled = false
	pcall(function() RunService:UnbindFromRenderStep(freeCamStepName) end)
	if freeCamOverlay then freeCamOverlay:Destroy(); freeCamOverlay = nil end
	table.clear(FreeCam.held)
	FreeCam.touchLookId, FreeCam.touchLookPos = nil, nil
	FreeCam._curPos, FreeCam._curCF = nil, nil
	local cam = Workspace.CurrentCamera
	if cam then
		cam.CameraType = FreeCam.savedType or Enum.CameraType.Custom
		cam.CameraSubject = FreeCam.savedSubject
		if FreeCam.savedCFrame then cam.CFrame = FreeCam.savedCFrame end
		if FreeCam.savedFov then cam.FieldOfView = FreeCam.savedFov end
	end
end
local function freeCamStart()
	local cam = Workspace.CurrentCamera
	if not cam then return end
	FreeCam.savedType = cam.CameraType
	FreeCam.savedSubject = cam.CameraSubject
	FreeCam.savedCFrame = cam.CFrame
	FreeCam.savedFov = cam.FieldOfView
	FreeCam.position = cam.CFrame.Position
	FreeCam._curPos = FreeCam.position
	FreeCam._curCF = cam.CFrame
	local look = cam.CFrame.LookVector
	FreeCam.yaw = math.atan2(-look.X, -look.Z)
	FreeCam.pitch = math.asin(math.clamp(look.Y, -1, 1))
	FreeCam.enabled = true
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = FreeCam.fov
	freeCamOverlay = new("Frame", {Parent=Gui, Name="FreeCamTouchControls", Size=UDim2.fromOffset(168,150), Position=UDim2.new(1,-184,1,-174), BackgroundTransparency=1, Visible=true, ZIndex=50})
	local function holdButton(label, key, x, y)
		local b = new("TextButton", {Parent=freeCamOverlay, Size=UDim2.fromOffset(48,42), Position=UDim2.fromOffset(x,y), BackgroundColor3=C.panel, BackgroundTransparency=0.12, Text=label, TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=14, BorderSizePixel=0, AutoButtonColor=false, ZIndex=51})
		new("UICorner", {CornerRadius=UDim.new(0,9)}, b)
		new("UIStroke", {Color=C.accent, Transparency=0.25}, b)
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then freeCamSetHeld(key, true) end
		end)
		b.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then freeCamSetHeld(key, false) end
		end)
	end
	holdButton("▲", "forward", 60, 0)
	holdButton("▼", "back", 60, 96)
	holdButton("◀", "left", 8, 48)
	holdButton("▶", "right", 112, 48)
	holdButton("+", "up", 112, 0)
	holdButton("−", "down", 112, 96)
	RunService:BindToRenderStep(freeCamStepName, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not FreeCam.enabled then return end
		local currentCam = Workspace.CurrentCamera
		if not currentCam then return end
		currentCam.CameraType = Enum.CameraType.Scriptable
		currentCam.FieldOfView = FreeCam.fov
		local move = Vector3.zero
		if FreeCam.held.forward or UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Up) then move += Vector3.new(0,0,-1) end
		if FreeCam.held.back or UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.Down) then move += Vector3.new(0,0,1) end
		if FreeCam.held.left or UIS:IsKeyDown(Enum.KeyCode.A) then move += Vector3.new(-1,0,0) end
		if FreeCam.held.right or UIS:IsKeyDown(Enum.KeyCode.D) then move += Vector3.new(1,0,0) end
		if FreeCam.held.up or UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0,1,0) end
		if FreeCam.held.down or UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then move += Vector3.new(0,-1,0) end
		local fast = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 2.5 or 1
		local rotation = CFrame.fromOrientation(FreeCam.pitch, FreeCam.yaw, 0)
		if move.Magnitude > 0 then FreeCam.position += rotation:VectorToWorldSpace(move.Unit) * FreeCam.speed * fast * dt end
		local targetCF = CFrame.new(FreeCam.position) * rotation
		local a = clampi(1 - FreeCam.smoothing, 0.05, 1)
		FreeCam._curCF = FreeCam._curCF and FreeCam._curCF:Lerp(targetCF, a) or targetCF
		currentCam.CFrame = FreeCam._curCF
	end)
end
local function setFreeCam(enabled) if enabled then if not FreeCam.enabled then freeCamStart() end else freeCamStop() end end
keepConnection(UIS.InputChanged:Connect(function(input, processed)
	if not FreeCam.enabled then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		FreeCam.yaw -= input.Delta.X * FreeCam.sensitivity * 0.01
		FreeCam.pitch = math.clamp(FreeCam.pitch - input.Delta.Y * FreeCam.sensitivity * 0.01, -1.50, 1.50)
	elseif input.UserInputType == Enum.UserInputType.Touch and FreeCam.touchLookId == input then
		local pos = input.Position
		local delta = pos - FreeCam.touchLookPos
		FreeCam.touchLookPos = pos
		FreeCam.yaw -= delta.X * FreeCam.sensitivity * 0.01
		FreeCam.pitch = math.clamp(FreeCam.pitch - delta.Y * FreeCam.sensitivity * 0.01, -1.50, 1.50)
	end
end))
keepConnection(UIS.InputBegan:Connect(function(input, processed)
	if not FreeCam.enabled or processed then return end
	if input.UserInputType == Enum.UserInputType.Touch then
		local pos = input.Position
		local overPad = freeCamOverlay and pos.X >= freeCamOverlay.AbsolutePosition.X
			and pos.Y >= freeCamOverlay.AbsolutePosition.Y
			and pos.X <= freeCamOverlay.AbsolutePosition.X + freeCamOverlay.AbsoluteSize.X
			and pos.Y <= freeCamOverlay.AbsolutePosition.Y + freeCamOverlay.AbsoluteSize.Y
		if not overPad then FreeCam.touchLookId = input; FreeCam.touchLookPos = pos end
	end
end))
keepConnection(UIS.InputEnded:Connect(function(input)
	if FreeCam.touchLookId == input then FreeCam.touchLookId, FreeCam.touchLookPos = nil, nil end
end))
keepConnection(LP.CharacterAdded:Connect(function() table.clear(noclipOriginal) end))

-- Third Person
local ThirdPerson = {enabled=false, dist=12, fov=70}
local thirdStep = "CloudThirdPerson"
local function thirdPersonApply()
	if not ThirdPerson.enabled then
		pcall(function() RunService:UnbindFromRenderStep(thirdStep) end)
		local cam = Workspace.CurrentCamera
		if cam then cam.FieldOfView = 70 end
		return
	end
	RunService:BindToRenderStep(thirdStep, Enum.RenderPriority.Camera.Value + 2, function(dt)
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local ch = LP.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = ThirdPerson.fov
		local base = hrp.CFrame
		local offset = base.LookVector * -ThirdPerson.dist + Vector3.new(0, 3, 0)
		cam.CFrame = CFrame.new(base.Position + offset, base.Position + Vector3.new(0,1,0))
	end)
end

-- ===== Aimbot =====
local Aimbot = {enabled=false, fov=120, part="Head", team=true, wall=false, showFov=true, color=Color3.fromRGB(255,255,255), alpha=0.6, thick=1,
	priority="Distance", ignoreKnocked=true, ignoreSleep=true, drawFov=true, targetInfo=true, currentTarget=nil}
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1; fovCircle.Color = Aimbot.color; fovCircle.Transparency = 0.6
fovCircle.Filled = false; fovCircle.Visible = false; fovCircle.NumSides = 60
local aimRay = RaycastParams.new()
aimRay.FilterType = Enum.RaycastFilterType.Exclude
aimRay.FilterDescendantsInstances = Camera and {Camera} or {}
local function aimVisible(part)
	local r = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, aimRay)
	return not r or r.Instance:IsDescendantOf(part.Parent)
end
local function isKnocked(pl)
	local c = charCache[pl]
	if not c or not c.hum then return false end
	if c.hum.PlatformStand then return true end
	local s = c.hum:GetState()
	return s == Enum.HumanoidStateType.Physics or s == Enum.HumanoidStateType.FallingDown
end
local function isSleeping(pl)
	local c = charCache[pl]
	if not c or not c.hum then return false end
	return c.hum:GetState() == Enum.HumanoidStateType.Seated and (c.hrp and c.hrp.Velocity.Magnitude < 1.5)
end
local function aimTarget()
	local vp2 = Camera.ViewportSize
	local cX, cY = vp2.X*0.5, vp2.Y*0.5
	local best, bestScore, bestPart = nil, math.huge, nil
	for _, p in ipairs(Players:GetPlayers()) do
		if p == LP then continue end
		if Aimbot.team and p.Team and p.Team == LP.Team then continue end
		if Aimbot.ignoreKnocked and isKnocked(p) then continue end
		if Aimbot.ignoreSleep and isSleeping(p) then continue end
		local cache = charCache[p]
		local hum = cache and cache.hum
		local part = cache and (cache.ch:FindFirstChild(Aimbot.part) or cache.hrp)
		if not hum or hum.Health <= 0 or not part then continue end
		if Aimbot.wall and not aimVisible(part) then continue end
		local sp, on = Camera:WorldToViewportPoint(part.Position)
		if not on then continue end
		local dx, dy = sp.X - cX, sp.Y - cY
		local d2 = dx*dx + dy*dy
		if sqrt(d2) > Aimbot.fov then continue end
		local score
		if Aimbot.priority == "FOV" then score = sqrt(d2)
		elseif Aimbot.priority == "Health" then score = hum.Health
		elseif Aimbot.priority == "Threat" then
			score = (cache.hrp.Position - Camera.CFrame.Position).Magnitude
			if aimVisible(part) then score = score * 0.5 end
		else score = (cache.hrp.Position - Camera.CFrame.Position).Magnitude end
		if score < bestScore then bestScore, best, bestPart = score, part, p end
	end
	Aimbot.currentTarget = bestPart
	return best
end

-- ===== Bot targeting =====
local BotAim = {enabled=false, maxDist=1000, fov=120, showFov=true, wall=false}
local BotESP = {enabled=false, maxDist=1000, mode="White", custom=Color3.fromRGB(255,255,255), thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25, lines=false}
local BOT_NAMES = {Scientist=true}
local botFovCircle = Drawing.new("Circle")
botFovCircle.Thickness = 1; botFovCircle.Color = Color3.fromRGB(255,255,255); botFovCircle.Transparency = 0.6
botFovCircle.Filled = false; botFovCircle.Visible = false; botFovCircle.NumSides = 60
local botTargets, botDrawings = {}, {}
local function botTargetPart(obj)
	if obj:IsA("BasePart") then return obj end
	if obj:IsA("Model") then
		return obj:FindFirstChild("Head", true) or obj:FindFirstChild("HumanoidRootPart", true) or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end
local botTargetMap = {}
local function botRemoveTarget(obj)
	local entry = botTargetMap[obj]; if not entry then return end
	botTargetMap[obj] = nil
	for i = #botTargets, 1, -1 do if botTargets[i] == entry then Remove(botTargets, i); break end end
	local drawing = botDrawings[obj]
	if drawing then
		pcall(function() drawing.Fill:Remove() end)
		for i=1,8 do pcall(function() drawing.Line[i]:Remove() end); pcall(function() drawing.Outline[i]:Remove() end) end
		pcall(function() drawing.Tracer:Remove() end)
		botDrawings[obj] = nil
	end
end
local function botUpsertTarget(obj)
	if not obj or not obj.Parent or not BOT_NAMES[obj.Name] or not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
	local part = botTargetPart(obj); if not part then return end
	local entry = botTargetMap[obj]
	if entry then entry.part = part else entry = {object=obj, part=part}; botTargetMap[obj] = entry; botTargets[#botTargets+1] = entry end
end
local function findScientistAncestor(obj)
	local current = obj
	while current and current ~= Workspace do
		if BOT_NAMES[current.Name] and (current:IsA("Model") or current:IsA("BasePart")) then return current end
		current = current.Parent
	end
	return nil
end
local botAddedConn = Workspace.DescendantAdded:Connect(function(obj)
	if BOT_NAMES[obj.Name] then botUpsertTarget(obj) else local ancestor = findScientistAncestor(obj); if ancestor then botUpsertTarget(ancestor) end end
end)
local botRemovingConn = Workspace.DescendantRemoving:Connect(function(obj)
	if BOT_NAMES[obj.Name] then botRemoveTarget(obj) else
		local ancestor = findScientistAncestor(obj)
		if ancestor and botTargetMap[ancestor] then
			task.defer(function() if ancestor.Parent then botUpsertTarget(ancestor) end end)
		end
	end
end)
task.spawn(function()
	local descendants = Workspace:GetDescendants()
	for i = 1, #descendants do
		local obj = descendants[i]
		if BOT_NAMES[obj.Name] then botUpsertTarget(obj) end
		if i % 500 == 0 then task.wait() end
	end
end)
local botAimRay = RaycastParams.new(); botAimRay.FilterType = Enum.RaycastFilterType.Exclude
local function botAimVisible(part, targetObject)
	local hit = Workspace:Raycast(Camera.CFrame.Position, part.Position-Camera.CFrame.Position, botAimRay)
	return not hit or hit.Instance == part or hit.Instance:IsDescendantOf(targetObject)
end
local function botAimTarget(camPos)
	local vp = Camera.ViewportSize
	local cx, cy = vp.X*0.5, vp.Y*0.5
	local best, bestD = nil, BotAim.fov
	for _, entry in ipairs(botTargets) do
		local obj, part = entry.object, entry.part
		if obj.Parent and part.Parent then
			local worldDist = (part.Position-camPos).Magnitude
			if worldDist <= BotAim.maxDist and (not BotAim.wall or botAimVisible(part, obj)) then
				local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen then
					local dx, dy = screen.X-cx, screen.Y-cy
					local d = sqrt(dx*dx+dy*dy)
					if d < bestD then bestD, best = d, part end
				end
			end
		end
	end
	return best
end
local function botGetBounds(entry)
	local obj = entry.object
	if obj:IsA("Model") then local ok, cf, size = pcall(function() return obj:GetBoundingBox() end); if ok then return cf, size end end
	local part = entry.part
	if part and part.Parent then return part.CFrame, part.Size end
	return nil
end
local function botDrawFor(entry)
	local d = botDrawings[entry.object]; if d then return d end
	d = {Fill=Drawing.new("Square"), Line={}, Outline={}, Tracer=Drawing.new("Line")}
	d.Fill.Filled = true; d.Fill.Visible = false; d.Fill.Transparency = 0.5
	for i=1,8 do
		local line = Drawing.new("Line"); line.Visible=false; line.Transparency=1
		local outline = Drawing.new("Line"); outline.Visible=false; outline.Transparency=1; outline.Color=Color3.new()
		d.Line[i], d.Outline[i] = line, outline
	end
	d.Tracer.Visible = false; d.Tracer.Transparency = 1
	botDrawings[entry.object] = d
	return d
end
local function botHideBox(d)
	d.Fill.Visible = false
	for i=1,8 do d.Line[i].Visible=false; d.Outline[i].Visible=false end
end
local function botHideDrawing(d) botHideBox(d); d.Tracer.Visible = false end
local function botHideAll() for _, d in pairs(botDrawings) do botHideDrawing(d) end end

-- ===== 2D ESP =====
local CM = {White=Color3.fromRGB(255,255,255), Red=Color3.fromRGB(255,50,50), Green=Color3.fromRGB(50,255,50), Cyan=Color3.fromRGB(0,255,255), Purple=Color3.fromRGB(180,0,255), Custom=Color3.fromRGB(255,255,255)}
local E2 = {
	enabled=false, showBox=true, mode="White", custom=Color3.fromRGB(255,255,255), thick=1,
	outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25, maxDist=2500,
	tagName=true, tagHP=true, tagDistance=true,
	boxStyle="Corner", healthBar=false, healthPos="Left", weaponName=false, heldItem=false,
	showDistance=true, sleepInd=true, knockInd=true, boxBg=false, nameSize=13, textOutline=true,
	visColor=Color3.fromRGB(120,255,120), invisColor=Color3.fromRGB(255,90,90), textColor=Color3.fromRGB(255,255,255),
}
local e2Draw = {}
local e2List = {}
local function e2Add(p)
	if p == LP or e2Draw[p] then return end
	local d = {Fill=Drawing.new("Square"), Line={}, Outline={}, Tag=Drawing.new("Text"), HP=Drawing.new("Line"), HPRect=Drawing.new("Square"), Dist=Drawing.new("Text"), Ind=Drawing.new("Text"), Player=p}
	d.Fill.Filled = true; d.Fill.Visible = false; d.Fill.Transparency = 0.5
	d.HP.Visible = false; d.HPRect.Filled = true; d.HPRect.Visible = false
	d.Tag.Center = true; d.Tag.Outline = true; d.Tag.Size = 13; d.Tag.Visible = false
	d.Dist.Center = true; d.Dist.Outline = true; d.Dist.Size = 12; d.Dist.Visible = false
	d.Ind.Center = true; d.Ind.Outline = true; d.Ind.Size = 11; d.Ind.Visible = false
	for i=1,8 do
		local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
		local o = Drawing.new("Line"); o.Visible=false; o.Transparency=1; o.Color=Color3.new()
		d.Line[i] = l; d.Outline[i] = o
	end
	e2Draw[p] = d
	e2List[#e2List+1] = d
end
local function e2Remove(p)
	local d = e2Draw[p]; if not d then return end
	d.Fill:Remove(); d.Tag:Remove(); d.HP:Remove(); d.HPRect:Remove(); d.Dist:Remove(); d.Ind:Remove()
	for i=1,8 do d.Line[i]:Remove(); d.Outline[i]:Remove() end
	e2Draw[p] = nil
	for i = #e2List, 1, -1 do if e2List[i] == d then Remove(e2List, i); break end end
end
local function e2Hide(d)
	d.Fill.Visible = false; d.Tag.Visible = false; d.HP.Visible = false; d.HPRect.Visible = false
	d.Dist.Visible = false; d.Ind.Visible = false
	for i=1,8 do d.Line[i].Visible = false; d.Outline[i].Visible = false end
end

-- ===== Skeleton =====
local Skeleton = {enabled=false, mode="White", custom=Color3.fromRGB(255,255,255), thick=1.5, maxDist=2500, outline=true, outlineThick=3,
	headCircle=false, headRadius=8, jointDots=false, jointSize=3, colorByDist=false,
	visColor=Color3.fromRGB(255,255,255), invisColor=Color3.fromRGB(255,90,90), fadeDist=2500}
local SKELETON_PAIRS = {
	{"Head","UpperTorso"}, {"UpperTorso","LowerTorso"},
	{"UpperTorso","LeftUpperArm"}, {"LeftUpperArm","LeftLowerArm"}, {"LeftLowerArm","LeftHand"},
	{"UpperTorso","RightUpperArm"}, {"RightUpperArm","RightLowerArm"}, {"RightLowerArm","RightHand"},
	{"LowerTorso","LeftUpperLeg"}, {"LeftUpperLeg","LeftLowerLeg"}, {"LeftLowerLeg","LeftFoot"},
	{"LowerTorso","RightUpperLeg"}, {"RightUpperLeg","RightLowerLeg"}, {"RightLowerLeg","RightFoot"},
	{"Head","Torso"}, {"Torso","Left Arm"}, {"Torso","Right Arm"}, {"Torso","Left Leg"}, {"Torso","Right Leg"},
}
local skeletonDraw = {}
local function skeletonAdd(p)
	if p == LP or skeletonDraw[p] then return end
	local entry = {inner={}, outer={}, headCircle=Drawing.new("Circle"), joints={}}
	entry.headCircle.Visible = false; entry.headCircle.Filled = false; entry.headCircle.NumSides = 24
	for i=1,#SKELETON_PAIRS do
		local a = Drawing.new("Line"); a.Visible=false; a.Transparency=1
		local b = Drawing.new("Line"); b.Visible=false; b.Transparency=1; b.Color=Color3.fromRGB(255,255,255)
		entry.inner[i], entry.outer[i] = a, b
	end
	for i=1,20 do
		local d = Drawing.new("Circle"); d.Visible=false; d.Filled=true; d.NumSides=8; d.Transparency=1
		entry.joints[i] = d
	end
	skeletonDraw[p] = entry
end
local function skeletonHide(entry)
	for i=1,#SKELETON_PAIRS do entry.inner[i].Visible=false; entry.outer[i].Visible=false end
	entry.headCircle.Visible = false
	for i=1,20 do entry.joints[i].Visible = false end
end
local function skeletonRemove(p)
	local entry=skeletonDraw[p]; if not entry then return end
	for i=1,#SKELETON_PAIRS do pcall(function() entry.inner[i]:Remove(); entry.outer[i]:Remove() end) end
	pcall(function() entry.headCircle:Remove() end)
	for i=1,20 do pcall(function() entry.joints[i]:Remove() end) end
	skeletonDraw[p]=nil
end

-- ===== Chams / Lines =====
local Ch = {enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.new(1,1,1), fillA=0.5, outlineA=0, maxDist=2500}
local Ln = {enabled=false, color=Color3.new(1,1,1), thick=1, maxDist=2500}
local chHl, chLn, chFill, chStroke = {}, {}, {}, {}
local CorpseESP = {chams=false, lines=false, maxDist=150, fill=Color3.fromRGB(255,170,70), outline=Color3.fromRGB(255,255,255), fillA=0.45, outlineA=0, lineColor=Color3.fromRGB(255,170,70), lineThick=1.5}
local corpseEntries, corpseList = {}, {}
local corpseAddConn, corpseRemoveConn
local function corpsePart(model)
	if not model or not model:IsA("Model") then return nil end
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end
local function corpseRemove(model)
	local entry = corpseEntries[model]; if not entry then return end
	corpseEntries[model] = nil
	if entry.Highlight then entry.Highlight:Destroy() end
	if entry.Line then pcall(function() entry.Line:Remove() end) end
	for i = #corpseList, 1, -1 do if corpseList[i] == entry then table.remove(corpseList, i); break end end
end
local function corpseAdd(model)
	if not model or not model.Parent or model.Name ~= "DeathBackpack" or not model:IsA("Model") or corpseEntries[model] then return end
	local part = corpsePart(model); if not part then return end
	local highlight = Instance.new("Highlight")
	highlight.Name = "DeathBackpackChams"; highlight.Adornee = model; highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillColor = CorpseESP.fill; highlight.OutlineColor = CorpseESP.outline
	highlight.FillTransparency = CorpseESP.fillA; highlight.OutlineTransparency = CorpseESP.outlineA
	highlight.Enabled = false; highlight.Parent = parentGui
	local line = Drawing.new("Line"); line.Visible = false; line.Transparency = 1
	local entry = {Model = model, Part = part, Highlight = highlight, Line = line}
	corpseEntries[model] = entry; corpseList[#corpseList + 1] = entry
end
local function corpseInit()
	if corpseAddConn then return end
	corpseAddConn = Workspace.DescendantAdded:Connect(function(obj)
		if obj:IsA("Model") and obj.Name == "DeathBackpack" then task.defer(function() corpseAdd(obj) end) end
	end)
	corpseRemoveConn = Workspace.DescendantRemoving:Connect(function(obj)
		if corpseEntries[obj] then corpseRemove(obj) else
			for model in pairs(corpseEntries) do
				if obj == model or obj:IsDescendantOf(model) then
					task.defer(function()
						if model.Parent then local part = corpsePart(model); if part then corpseEntries[model].Part = part else corpseRemove(model) end else corpseRemove(model) end
					end)
					break
				end
			end
		end
	end)
	task.spawn(function()
		local descendants = Workspace:GetDescendants()
		for i = 1, #descendants do
			if not corpseAddConn then return end
			local obj = descendants[i]
			if obj:IsA("Model") and obj.Name == "DeathBackpack" then corpseAdd(obj) end
			if i % 400 == 0 then task.wait() end
		end
	end)
end
local function corpseShutdown()
	if corpseAddConn then corpseAddConn:Disconnect(); corpseAddConn = nil end
	if corpseRemoveConn then corpseRemoveConn:Disconnect(); corpseRemoveConn = nil end
	for i = #corpseList, 1, -1 do corpseRemove(corpseList[i].Model) end
end
local CHAMS_BB_SIZE = UDim2.fromScale(4, 6)
local function chSetup(p)
	if p == LP or chHl[p] then return end
	local bb = new("BillboardGui", {Name="ChamsBB", Size=CHAMS_BB_SIZE, StudsOffset=Vector3.new(0,2,0), AlwaysOnTop=true, LightInfluence=0, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Adornee=p.Character, Parent=parentGui, Enabled=false})
	local il = new("ImageLabel", {Name="ChamsFill", Parent=bb, Size=UDim2.fromScale(1,1), BackgroundTransparency=0, BackgroundColor3=Ch.fill, Image="", ImageTransparency=Ch.fillA, BorderSizePixel=0})
	local stroke = new("UIStroke", {Color=Ch.outline, Thickness=1, Transparency=Ch.outlineA}, il)
	chHl[p] = bb; chFill[p] = il; chStroke[p] = stroke
	local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
	chLn[p] = l
	keepConnection(p.CharacterAdded:Connect(function(c) if bb.Parent then bb.Adornee = c end end))
end
local function chRemove(p)
	local bb = chHl[p]; if bb then bb:Destroy(); chHl[p]=nil end
	chFill[p], chStroke[p] = nil, nil
	local l = chLn[p]; if l then l:Remove(); chLn[p]=nil end
end

-- ===== Ore ESP =====
local O = {
	enabled=false, sulfur=true, metal=true, stone=true, hemp=true,
	fill=Color3.new(1,1,1), outline=Color3.new(0,0,0), fillA=0.5, outlineA=0,
	showLines=true, lineColor=Color3.new(0,0,0), lineThick=1,
	auto=true, interval=60, maxDist=2500, iconSize=24,
	showName=false, showDistance=false, iconMode="Icon", catColor=true, indDist=2500,
}
local ORE = {
	SulfurOre = {img="rbxassetid://76773188904071", name="Sulfur", color=Color3.fromRGB(255,255,0)},
	MetalOre  = {img="rbxassetid://100127831186818", name="Metal",  color=Color3.fromRGB(180,180,180)},
	StoneRock = {img="rbxassetid://140074129710270", name="Stone",  color=Color3.fromRGB(150,150,150)},
	Hemp = {name="Hemp", text=true, color=Color3.fromRGB(80,220,110)},
}
local oCache, oList = {}, {}
local oScanConn, oAddConn, oRemoveConn
local function oreMakeEntry(model, part, info)
	local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
	local bb = new("BillboardGui", {Name="OreBB_"..info.name, Size=UDim2.fromOffset(O.iconSize, O.iconSize), AlwaysOnTop=true, LightInfluence=0, Adornee=part, Parent=parentGui, Enabled=false})
	local holder = new("Frame", {Parent=bb, Size=UDim2.fromScale(1,1), BackgroundTransparency=1})
	local visual
	local useText = info.text or O.iconMode == "Text"
	if useText then
		visual = new("TextLabel", {Name="ResourceName", Parent=holder, Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Text=info.name, TextColor3=info.color, TextStrokeColor3=Color3.new(0,0,0), TextStrokeTransparency=0, Font=Enum.Font.GothamBold, TextScaled=true})
	else
		visual = new("ImageLabel", {Name="Icon", Parent=holder, Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Image=info.img, ImageColor3=info.color, ScaleType=Enum.ScaleType.Fit})
		new("UIStroke", {Color=info.color, Thickness=1, Transparency=0.3}, visual)
	end
	local lbl = new("TextLabel", {Name="Info", Parent=bb, Size=UDim2.new(1,0,0.4,0), Position=UDim2.new(0,0,1,0), BackgroundTransparency=1, Text="", TextColor3=Color3.new(1,1,1), TextStrokeColor3=Color3.new(0,0,0), TextStrokeTransparency=0, Font=Enum.Font.GothamBold, TextScaled=true})
	return {Model=model, Part=part, Line=l, BB=bb, Type=info, Icon=visual, Lbl=lbl}
end
local function oreAddModel(model)
	if not model:IsA("Model") then return end
	local info = ORE[model.Name]
	if not info and string.lower(model.Name) == "hemp" then info = ORE.Hemp end
	if not info or oCache[model] then return end
	local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not part then return end
	local entry = oreMakeEntry(model, part, info)
	oCache[model] = entry; oList[#oList+1] = entry
end
local function oreRemoveModel(model)
	local entry = oCache[model]; if not entry then return end
	if entry.Line then entry.Line:Remove() end
	if entry.BB then entry.BB:Destroy() end
	oCache[model] = nil
	for i = #oList, 1, -1 do if oList[i] == entry then Remove(oList, i); break end end
end
local function oreClear()
	for i = #oList, 1, -1 do local e=oList[i]; if e.Line then e.Line:Remove() end; if e.BB then e.BB:Destroy() end end
	Clear(oList); Clear(oCache)
end
local oreScanGeneration = 0
local function oreScan()
	oreScanGeneration = oreScanGeneration + 1
	local generation = oreScanGeneration
	oreClear()
	task.spawn(function()
		local descendants = Workspace:GetDescendants()
		for i = 1, #descendants do
			if generation ~= oreScanGeneration then return end
			oreAddModel(descendants[i])
			if i % 400 == 0 then task.wait() end
		end
	end)
end
local function oreInitEvents()
	if oAddConn then return end
	local function findOreAncestor(obj)
		local current = obj
		while current and current ~= Workspace do
			if current:IsA("Model") and ORE[current.Name] then return current end
			current = current.Parent
		end
		return nil
	end
	oAddConn = Workspace.DescendantAdded:Connect(function(obj)
		local model = (obj:IsA("Model") and ORE[obj.Name]) and obj or findOreAncestor(obj)
		if model then task.defer(function() if model.Parent then oreAddModel(model) end end) end
	end)
	oRemoveConn = Workspace.DescendantRemoving:Connect(function(obj)
		if obj:IsA("Model") and oCache[obj] then oreRemoveModel(obj) else
			local model = findOreAncestor(obj)
			local entry = model and oCache[model]
			if entry and entry.Part == obj then
				oreRemoveModel(model)
				task.defer(function() if model.Parent then oreAddModel(model) end end)
			end
		end
	end)
end
local function oreShutdownEvents()
	if oAddConn then oAddConn:Disconnect(); oAddConn = nil end
	if oRemoveConn then oRemoveConn:Disconnect(); oRemoveConn = nil end
end
local function oreApplyVisibility()
	for i = 1, #oList do
		local e = oList[i]
		local m = e.Model
		if m.Parent and e.Part.Parent then
			local info = e.Type
			local pass = (info == ORE.SulfurOre and O.sulfur) or (info == ORE.MetalOre and O.metal) or (info == ORE.StoneRock and O.stone) or (info == ORE.Hemp and O.hemp)
			local on = O.enabled and pass
			if e.BB then e.BB.Enabled = on end
			if e.Icon then e.Icon.ImageColor3 = (O.catColor and info.color) or Color3.new(1,1,1) end
			if e.Line then e.Line.Visible = on and O.showLines end
		end
	end
end

-- ===== Lightning =====
local function noGrassAndShaders()
	local Terrain = Workspace:FindFirstChildOfClass("Terrain")
	if Terrain and sethiddenproperty then safe(sethiddenproperty, Terrain, "Decoration", false) end
	Lighting.GlobalShadows = false
	local parts = Workspace:GetDescendants()
	task.spawn(function()
		for i = 1, #parts do
			local v = parts[i]
			if v:IsA("BasePart") and v.CastShadow then v.CastShadow = false end
			if i % 500 == 0 then task.wait() end
		end
	end)
end
local function applyAntiFog()
	if Lighting.FogStart ~= 0 then Lighting.FogStart = 0 end
	if Lighting.FogEnd < 1000000 then Lighting.FogEnd = 1000000 end
	for _, effect in ipairs(Lighting:GetDescendants()) do
		if effect:IsA("Atmosphere") then
			if effect.Density ~= 0 then effect.Density = 0 end
			if effect.Haze ~= 0 then effect.Haze = 0 end
			if effect.Glare ~= 0 then effect.Glare = 0 end
		end
	end
end
local function applyFullbright()
	if Lighting.Brightness ~= 3 then Lighting.Brightness = 3 end
	if Lighting.ClockTime ~= 14 then Lighting.ClockTime = 14 end
	local ambient = Color3.fromRGB(190, 190, 190)
	local outdoor = Color3.fromRGB(220, 220, 220)
	if Lighting.Ambient ~= ambient then Lighting.Ambient = ambient end
	if Lighting.OutdoorAmbient ~= outdoor then Lighting.OutdoorAmbient = outdoor end
	if Lighting.GlobalShadows then Lighting.GlobalShadows = false end
	if Lighting.EnvironmentDiffuseScale ~= 1 then Lighting.EnvironmentDiffuseScale = 1 end
	if Lighting.EnvironmentSpecularScale ~= 1 then Lighting.EnvironmentSpecularScale = 1 end
end
local function enforceLighting()
	if Misc.antiFog then applyAntiFog() end
	if Misc.fullbright then applyFullbright() end
end
for _, prop in ipairs({"FogStart", "FogEnd", "Brightness", "ClockTime", "Ambient", "OutdoorAmbient", "GlobalShadows", "EnvironmentDiffuseScale", "EnvironmentSpecularScale"}) do
	keepConnection(Lighting:GetPropertyChangedSignal(prop):Connect(enforceLighting))
end
keepConnection(Lighting.DescendantAdded:Connect(function(obj) if obj:IsA("Atmosphere") then task.defer(enforceLighting) end end))
local Stretch = {enabled=false, ratio=0.65}
local STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,0.65,0, 0,0,1)
local function applyStretch() STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,Stretch.ratio,0, 0,0,1) end
local function setStretchRatio(r) Stretch.ratio = clampi(r, 0.2, 2.0); if Stretch.enabled then applyStretch() end end

-- ===== FPS Boost =====
local savedQuality, savedShadows
local function setFpsBoost(on)
	if on then
		savedQuality = UserSettings().GameSettings.SavedQualityLevel
		pcall(function() UserSettings().GameSettings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1 end)
		savedShadows = Lighting.GlobalShadows
		Lighting.GlobalShadows = false
		for _, v in ipairs(Lighting:GetDescendants()) do
			if v:IsA("PostEffect") then v.Enabled = false end
			if v:IsA("Atmosphere") then v.Density = 0 end
		end
	else
		if savedQuality then pcall(function() UserSettings().GameSettings.SavedQualityLevel = savedQuality end) end
		if savedShadows ~= nil then Lighting.GlobalShadows = savedShadows end
	end
end

-- ===== Hit detection =====
local lastHealths = {}
task.spawn(function()
	while Gui.Parent do
		if Misc.hitmarker then
			for _, p in ipairs(Players:GetPlayers()) do
				if p == LP then continue end
				local c = charCache[p]
				local hum = c and c.hum
				if hum then
					local prev = lastHealths[p]
					if prev and hum.Health < prev - 0.5 then flashHitmarker() end
					lastHealths[p] = hum.Health
				end
			end
		end
		task.wait(0.1)
	end
end)

local function initPlayer(p)
	e2Add(p); skeletonAdd(p); chSetup(p)
	if p.Character then rebuildChar(p) end
end
for _, p in ipairs(Players:GetPlayers()) do initPlayer(p) end
keepConnection(Players.PlayerAdded:Connect(initPlayer))
keepConnection(Players.PlayerRemoving:Connect(function(p) e2Remove(p); skeletonRemove(p); chRemove(p); charCache[p] = nil; charCacheRetryAt[p] = nil end))

-- ===== Render =====
local renderFrame = 0
local hideBodyClock = 0
local antiFogClock = 0
local e2WasEnabled = false
local skeletonWasEnabled = false
local botWasEnabled = false
local oreWasEnabled = false
local chamsWasActive = false
local targetInfoDrawing
local renderConn = RunService.RenderStepped:Connect(function(dt)
	Camera = Workspace.CurrentCamera or Camera
	if not Camera then return end
	renderFrame = renderFrame + 1
	if Stretch.enabled then
		local cam = Camera
		if cam then
			local current = cam.CFrame
			local look = current.LookVector
			local up = current.UpVector
			if look.Magnitude > 1e-5 and up.Magnitude > 1e-5 then
				look = look.Unit
				local right = look:Cross(up)
				if right.Magnitude > 1e-5 then
					right = right.Unit
					local correctedUp = right:Cross(look).Unit
					local baseCamera = CFrame.fromMatrix(current.Position, right, correctedUp, -look)
					cam.CFrame = baseCamera * STRETCH_CF
				end
			end
		end
	end
	local camCF = Camera.CFrame
	local camPos = camCF.Position

	hideBodyClock = hideBodyClock + dt
	if HideBody.enabled and hideBodyClock >= 0.25 then hideBodyClock = 0; setBodyTransparency(1) end

	fovCircle.Visible = Aimbot.showFov and Aimbot.drawFov
	if fovCircle.Visible then
		local v = Camera.ViewportSize
		fovCircle.Position = Vector2.new(v.X*0.5, v.Y*0.5)
		fovCircle.Radius = Aimbot.fov; fovCircle.Color = Aimbot.color
		fovCircle.Transparency = Aimbot.alpha; fovCircle.Thickness = Aimbot.thick
	end
	if Noclip.enabled then applyNoclip() end
	local localCharacter = LP.Character
	local rayExclusions = localCharacter and {localCharacter, Camera} or {Camera}
	aimRay.FilterDescendantsInstances = rayExclusions
	botAimRay.FilterDescendantsInstances = rayExclusions
	if Aimbot.enabled and not UIS:GetFocusedTextBox() then
		local t = aimTarget()
		if t then Camera.CFrame = CFrame.new(camPos, t.Position) end
	end
	if Aimbot.targetInfo and Aimbot.currentTarget and Aimbot.currentTarget.Parent then
		if not targetInfoDrawing then
			targetInfoDrawing = Drawing.new("Square"); targetInfoDrawing.Filled = false; targetInfoDrawing.Thickness = 1
			targetInfoDrawing.Color = Color3.fromRGB(255,255,255)
		end
		local pos, on = Camera:WorldToViewportPoint(Aimbot.currentTarget.Position)
		if on then
			targetInfoDrawing.Size = Vector2.new(60,60)
			targetInfoDrawing.Position = Vector2.new(pos.X-30, pos.Y-30)
			targetInfoDrawing.Visible = true
		else targetInfoDrawing.Visible = false end
	elseif targetInfoDrawing then targetInfoDrawing.Visible = false end

	botFovCircle.Visible = BotAim.showFov
	if botFovCircle.Visible then
		local v = Camera.ViewportSize
		botFovCircle.Position = Vector2.new(v.X*0.5, v.Y*0.5)
		botFovCircle.Radius = BotAim.fov
		botFovCircle.Color = Aimbot.color
		botFovCircle.Transparency = Aimbot.alpha
		botFovCircle.Thickness = Aimbot.thick
	end
	if BotAim.enabled and not UIS:GetFocusedTextBox() then
		local t = botAimTarget(camPos)
		if t then Camera.CFrame = CFrame.new(camPos, t.Position) end
	end

	-- Bot ESP
	if BotESP.enabled and renderFrame % 2 == 0 then
		local botColor = (BotESP.mode == "Custom" and BotESP.custom) or CM[BotESP.mode] or Color3.new(1,1,1)
		local viewport = Camera.ViewportSize
		for _, entry in ipairs(botTargets) do
			local obj, part = entry.object, entry.part
			local valid = obj and obj.Parent and part and part.Parent
			local dist = valid and (part.Position-camPos).Magnitude or math.huge
			local d = botDrawFor(entry)
			if valid and dist <= BotESP.maxDist then
				local anchor = Camera:WorldToViewportPoint(part.Position)
				if BotESP.lines and anchor.Z > 0 then
					d.Tracer.From = Vector2.new(viewport.X*0.5, viewport.Y)
					d.Tracer.To = Vector2.new(anchor.X, anchor.Y)
					d.Tracer.Color = botColor; d.Tracer.Thickness = BotESP.thick; d.Tracer.Visible = true
				else d.Tracer.Visible = false end
				local cf, size = botGetBounds(entry)
				local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
				local projected = 0
				if cf and size then
					for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
						local corner = cf:PointToWorldSpace(Vector3.new(size.X*x*0.5, size.Y*y*0.5, size.Z*z*0.5))
						local screen = Camera:WorldToViewportPoint(corner)
						if screen.Z > 0 then projected = projected + 1; minX, minY = min(minX, screen.X), min(minY, screen.Y); maxX, maxY = max(maxX, screen.X), max(maxY, screen.Y) end
					end end end
				end
				if projected > 0 then minX, minY = clampi(minX, 0, viewport.X), clampi(minY, 0, viewport.Y); maxX, maxY = clampi(maxX, 0, viewport.X), clampi(maxY, 0, viewport.Y) end
				if projected > 0 and maxX > minX and maxY > minY then
					local w, h = maxX-minX, maxY-minY
					local cx, cy = max(2, w*BotESP.corner), max(2, h*BotESP.corner)
					if BotESP.fill then
						d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(minX,minY)
						d.Fill.Color = botColor; d.Fill.Transparency = BotESP.fillAlpha; d.Fill.Visible = true
					else d.Fill.Visible = false end
					local segs = {
						{minX,minY,minX+cx,minY},{minX,minY,minX,minY+cy},
						{maxX,minY,maxX-cx,minY},{maxX,minY,maxX,minY+cy},
						{minX,maxY,minX+cx,maxY},{minX,maxY,minX,maxY-cy},
						{maxX,maxY,maxX-cx,maxY},{maxX,maxY,maxX,maxY-cy},
					}
					for j=1,8 do
						local seg, line, outline = segs[j], d.Line[j], d.Outline[j]
						line.From = Vector2.new(seg[1],seg[2]); line.To = Vector2.new(seg[3],seg[4])
						line.Color = botColor; line.Thickness = BotESP.thick; line.Visible = true
						if BotESP.outline then outline.From=line.From; outline.To=line.To; outline.Thickness=BotESP.outlineThick; outline.Visible=true else outline.Visible=false end
					end
				else botHideBox(d) end
			else botHideDrawing(d) end
		end
		botWasEnabled = true
	elseif botWasEnabled then
		botHideAll()
		botWasEnabled = false
	end

	-- 2D ESP
	if E2.enabled then
		e2WasEnabled = true
		local color = (E2.mode == "Custom" and E2.custom) or CM[E2.mode] or Color3.new()
		for i = 1, #e2List do
			local d = e2List[i]
			local pl = d.Player
			local cache = charCache[pl]
			local cacheStale = not cache or cache.ch ~= pl.Character or not cache.hrp or not cache.hrp.Parent
				or not cache.hum or not cache.hum.Parent or not cache.head or not cache.head.Parent
			if cacheStale and os.clock() >= (charCacheRetryAt[pl] or 0) then rebuildChar(pl); cache = charCache[pl] end
			local valid = cache and cache.ch == pl.Character and cache.hrp and cache.hrp.Parent
				and cache.hum and cache.hum.Parent and cache.head and cache.head.Parent and cache.hum.Health > 0
			local dist = math.huge
			if valid then
				dist = (cache.hrp.Position - camPos).Magnitude
				if dist > E2.maxDist then valid = false end
			end
			if valid then
				local visible = aimVisible(cache.head)
				local boxColor = visible and color or E2.invisColor
				if E2.showBox then
					local hp = Camera:WorldToViewportPoint(cache.head.Position + Vector3.new(0,0.5,0))
					local rp = Camera:WorldToViewportPoint(cache.hrp.Position - Vector3.new(0,2.5,0))
					if hp.Z > 0 and rp.Z > 0 then
						local h = abs(rp.Y - hp.Y)
						local w = h * 0.55
						local x = (hp.X + rp.X)*0.5 - w*0.5
						local y = min(hp.Y, rp.Y)
						if E2.boxBg then
							d.HPRect.Size = Vector2.new(w,h); d.HPRect.Position = Vector2.new(x,y)
							d.HPRect.Color = Color3.new(0,0,0); d.HPRect.Transparency = 0.6; d.HPRect.Visible = true
						else d.HPRect.Visible = false end
						local cX, cY = w * E2.corner, h * E2.corner
						d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(x,y)
						d.Fill.Color = boxColor; d.Fill.Transparency = E2.fillAlpha; d.Fill.Visible = E2.fill
						local segs
						if E2.boxStyle == "Full" then
							segs = {
								{x,y,x+w,y},{x,y+h,x+w,y+h},{x,y,x,y+h},{x+w,y,x+w,y+h},
								{x,y,x+w,y},{x,y+h,x+w,y+h},{x,y,x,y+h},{x+w,y,x+w,y+h},
							}
						else
							segs = {
								{x,y,x+cX,y},{x,y,x,y+cY},{x+w,y,x+w-cX,y},{x+w,y,x+w,y+cY},
								{x,y+h,x+cX,y+h},{x,y+h,x,y+h-cY},{x+w,y+h,x+w-cX,y+h},{x+w,y+h,x+w,y+h-cY},
							}
						end
						for j=1,8 do
							local s = segs[j]; local l, o = d.Line[j], d.Outline[j]
							l.From = Vector2.new(s[1],s[2]); l.To = Vector2.new(s[3],s[4]); l.Color = boxColor; l.Thickness = E2.thick; l.Visible = true
							if E2.outline then o.From=l.From; o.To=l.To; o.Thickness=E2.outlineThick; o.Visible=true else o.Visible=false end
						end
						if E2.healthBar and cache.hum then
							local frac = clampi(cache.hum.Health / cache.hum.MaxHealth, 0, 1)
							local bx, by, bw, bh = x, y, 3, h
							if E2.healthPos == "Right" then bx = x + w + 2
							elseif E2.healthPos == "Bottom" then bx, by, bw, bh = x, y + h + 2, w, 3 end
							d.HPRect.Size = Vector2.new(bw, bh); d.HPRect.Position = Vector2.new(bx, by)
							d.HPRect.Color = Color3.new(0,0,0); d.HPRect.Transparency = 0.6; d.HPRect.Visible = true
							local fillH = bh * frac
							d.HP.From = Vector2.new(bx, by + bh - fillH); d.HP.To = Vector2.new(bx + bw, by + bh - fillH)
							d.HP.Thickness = 1; d.HP.Color = Color3.fromRGB(255,0,0); d.HP.Visible = true
						else d.HP.Visible = false end
					else
						d.Fill.Visible = false
						for j=1,8 do d.Line[j].Visible=false; d.Outline[j].Visible=false end
						d.HP.Visible = false; d.HPRect.Visible = false
					end
				else
					d.Fill.Visible = false
					for j=1,8 do d.Line[j].Visible=false; d.Outline[j].Visible=false end
					d.HP.Visible = false; d.HPRect.Visible = false
				end
				local tagParts = {}
				if E2.tagName then tagParts[#tagParts+1] = pl.DisplayName or pl.Name end
				if E2.tagHP then tagParts[#tagParts+1] = "HP:"..tostring(floor(cache.hum.Health)) end
				if E2.showDistance then tagParts[#tagParts+1] = tostring(floor(dist)).."m" end
				d.Tag.Size = E2.nameSize
				d.Tag.Text = table.concat(tagParts, " | ")
				d.Tag.Outline = E2.textOutline
				d.Tag.Color = E2.textColor
				local tagPos = Camera:WorldToViewportPoint(cache.head.Position + Vector3.new(0,1.2,0))
				d.Tag.Position = Vector2.new(tagPos.X, tagPos.Y - 16)
				d.Tag.Visible = tagPos.Z > 0 and #tagParts > 0
				local indTxt = ""
				if E2.knockInd and isKnocked(pl) then indTxt = "KNOCKED" end
				if E2.sleepInd and isSleeping(pl) then indTxt = indTxt == "" and "SLEEP" or (indTxt.." | SLEEP") end
				d.Ind.Text = indTxt; d.Ind.Color = Color3.fromRGB(255,80,80)
				d.Ind.Position = Vector2.new(tagPos.X, tagPos.Y - 32)
				d.Ind.Visible = tagPos.Z > 0 and indTxt ~= ""
				if E2.weaponName or E2.heldItem then
					local tool = cache.ch:FindFirstChildOfClass("Tool")
					if tool then
						local t = tool.Name
						local txt = ""
						if E2.weaponName then txt = t end
						if E2.heldItem then txt = (txt ~= "" and (txt.." ") or "").."["..t.."]" end
						d.Dist.Text = txt
						d.Dist.Position = Vector2.new(tagPos.X, tagPos.Y + 4)
						d.Dist.Color = Color3.fromRGB(220,220,220)
						d.Dist.Visible = tagPos.Z > 0
					else d.Dist.Visible = false end
				else d.Dist.Visible = false end
			else e2Hide(d) end
		end
	elseif e2WasEnabled then
		for i = 1, #e2List do e2Hide(e2List[i]) end
		e2WasEnabled = false
	end

	-- Skeleton
	if Skeleton.enabled and renderFrame % 2 == 0 then
		skeletonWasEnabled = true
		for pl, entry in pairs(skeletonDraw) do
			local cache = charCache[pl]
			local bodyIncomplete = cache and cache.ch == pl.Character and cache.body and not (cache.body.UpperTorso or cache.body.Torso)
			if (not cache or cache.ch ~= pl.Character or not cache.hrp or not cache.hrp.Parent or not cache.body or bodyIncomplete) and os.clock() >= (charCacheRetryAt[pl] or 0) then
				rebuildChar(pl); cache = charCache[pl]
			end
			local valid = cache and cache.ch == pl.Character and cache.body and cache.hrp and cache.hrp.Parent and cache.hum and cache.hum.Health > 0
			if valid and (cache.hrp.Position-camPos).Magnitude <= Skeleton.maxDist then
				local body = cache.body
				local skColor
				if Skeleton.colorByDist then
					local dd = (cache.hrp.Position-camPos).Magnitude
					local t = clampi(dd / Skeleton.fadeDist, 0, 1)
					skColor = Skeleton.visColor:Lerp(Skeleton.invisColor, t)
				else
					skColor = aimVisible(cache.head) and Skeleton.visColor or Skeleton.invisColor
				end
				for j,pair in ipairs(SKELETON_PAIRS) do
					local aPart, bPart = body[pair[1]], body[pair[2]]
					local inner, outer = entry.inner[j], entry.outer[j]
					if aPart and bPart and aPart.Parent and bPart.Parent then
						local a = Camera:WorldToViewportPoint(aPart.Position)
						local b = Camera:WorldToViewportPoint(bPart.Position)
						if a.Z > 0 and b.Z > 0 then
							inner.From=Vector2.new(a.X,a.Y); inner.To=Vector2.new(b.X,b.Y); inner.Color=skColor; inner.Thickness=Skeleton.thick; inner.Visible=true
							if Skeleton.outline then outer.From=inner.From; outer.To=inner.To; outer.Color=Color3.new(0,0,0); outer.Thickness=Skeleton.outlineThick; outer.Visible=true else outer.Visible=false end
						else inner.Visible=false; outer.Visible=false end
					else inner.Visible=false; outer.Visible=false end
				end
				if Skeleton.headCircle and cache.head then
					local sp, on = Camera:WorldToViewportPoint(cache.head.Position)
					if on then
						entry.headCircle.Position = Vector2.new(sp.X, sp.Y); entry.headCircle.Radius = Skeleton.headRadius
						entry.headCircle.Color = skColor; entry.headCircle.Thickness = Skeleton.thick; entry.headCircle.Visible = true
					else entry.headCircle.Visible = false end
				else entry.headCircle.Visible = false end
				if Skeleton.jointDots then
					local idx = 0
					local allNames = {"Head","UpperTorso","LowerTorso","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
					for _,name in ipairs(allNames) do
						local part = body[name]
						if part and part.Parent then
							local sp, on = Camera:WorldToViewportPoint(part.Position)
							if on and idx < 20 then
								idx = idx + 1
								local dot = entry.joints[idx]
								dot.Position = Vector2.new(sp.X, sp.Y); dot.Radius = Skeleton.jointSize
								dot.Color = skColor; dot.Visible = true
							end
						end
					end
					for k = idx+1, 20 do entry.joints[k].Visible = false end
				else
					for k = 1, 20 do entry.joints[k].Visible = false end
				end
			else skeletonHide(entry) end
		end
	elseif not Skeleton.enabled and skeletonWasEnabled then
		for _,entry in pairs(skeletonDraw) do skeletonHide(entry) end
		skeletonWasEnabled = false
	end

	-- Chams
	local vp2 = Camera.ViewportSize
	local ox, oy = vp2.X*0.5, vp2.Y
	local chamsActive = Ch.enabled or Ln.enabled
	if chamsActive then
		chamsWasActive = true
		for pl, bb in pairs(chHl) do
			local cache = charCache[pl]
			local valid = cache and cache.hrp and cache.hum and cache.hum.Health > 0
			if valid then
				local dist = (cache.hrp.Position - camPos).Magnitude
				if dist > Ch.maxDist then valid = false end
			end
			if Ch.enabled and valid then
				if bb.Adornee ~= cache.ch then bb.Adornee = cache.ch end
				local fill, stroke = chFill[pl], chStroke[pl]
				if fill then fill.BackgroundColor3 = Ch.fill; fill.ImageTransparency = Ch.fillA end
				if stroke then stroke.Color = Ch.outline; stroke.Transparency = Ch.outlineA end
				bb.Enabled = true
			else bb.Enabled = false end
			local l = chLn[pl]
			if l and Ln.enabled and valid and (cache.hrp.Position - camPos).Magnitude <= Ln.maxDist then
				local sp, on = Camera:WorldToViewportPoint(cache.hrp.Position)
				if on then l.From = Vector2.new(ox,oy); l.To = Vector2.new(sp.X, sp.Y); l.Color = Ln.color; l.Thickness = Ln.thick; l.Visible = true
				else l.Visible = false end
			elseif l then l.Visible = false end
		end
	elseif chamsWasActive then
		for _, bb in pairs(chHl) do bb.Enabled = false end
		for _, line in pairs(chLn) do line.Visible = false end
		chamsWasActive = false
	end

	-- Corpse
	if CorpseESP.chams or CorpseESP.lines then
		local viewport = Camera.ViewportSize
		local lineFrom = Vector2.new(viewport.X * 0.5, viewport.Y)
		for i = #corpseList, 1, -1 do
			local entry = corpseList[i]
			local model = entry.Model
			if not model or not model.Parent then corpseRemove(model) else
				local part = entry.Part
				if not part or not part.Parent or not part:IsDescendantOf(model) then part = corpsePart(model); entry.Part = part end
				if part then
					local distance = (part.Position - camPos).Magnitude
					local inRange = distance <= CorpseESP.maxDist
					local on = inRange and (CorpseESP.chams or CorpseESP.lines)
					local h = entry.Highlight
					if h then h.Enabled = CorpseESP.chams and inRange; h.FillColor = CorpseESP.fill; h.OutlineColor = CorpseESP.outline; h.FillTransparency = CorpseESP.fillA; h.OutlineTransparency = CorpseESP.outlineA end
					local line = entry.Line
					if line and CorpseESP.lines and on then
						local screen, visible = Camera:WorldToViewportPoint(part.Position)
						if visible and screen.Z > 0 then line.From = lineFrom; line.To = Vector2.new(screen.X, screen.Y); line.Color = CorpseESP.lineColor; line.Thickness = CorpseESP.lineThick; line.Visible = true
						else line.Visible = false end
					elseif line then line.Visible = false end
				else
					if entry.Highlight then entry.Highlight.Enabled = false end
					if entry.Line then entry.Line.Visible = false end
				end
			end
		end
	else
		for _, entry in ipairs(corpseList) do if entry.Highlight then entry.Highlight.Enabled = false end; if entry.Line then entry.Line.Visible = false end end
	end

	-- Ore
	if O.enabled and renderFrame % 2 == 0 then
		oreWasEnabled = true
		local vp3 = Camera.ViewportSize
		local cbx, cby = vp3.X*0.5, vp3.Y
		for i = #oList, 1, -1 do
			local e = oList[i]
			local m, p = e.Model, e.Part
			if not m.Parent or not p.Parent then
				if e.Line then e.Line:Remove() end
				if e.BB then e.BB:Destroy() end
				oCache[m] = nil; Remove(oList, i)
			else
				local info = e.Type
				local pass = (info == ORE.SulfurOre and O.sulfur) or (info == ORE.MetalOre and O.metal) or (info == ORE.StoneRock and O.stone) or (info == ORE.Hemp and O.hemp)
				local dist = (p.Position - camPos).Magnitude
				local inRange = dist <= (O.indDist or O.maxDist)
				local on = pass and inRange
				if e.BB then
					e.BB.Enabled = on
					local s = clampi(600 / max(dist, 1), 12, 48)
					e.BB.Size = UDim2.fromOffset(s, s)
					local txt = ""
					if O.showName then txt = info.name end
					if O.showDistance then txt = (txt ~= "" and (txt.." ") or "")..floor(dist).."m" end
					if e.Lbl then e.Lbl.Text = txt; e.Lbl.Visible = on and txt ~= "" end
					if e.Icon and e.Icon:IsA("ImageLabel") then
						e.Icon.ImageColor3 = O.catColor and info.color or Color3.new(1,1,1)
					end
				end
				if O.showLines and on then
					local sp, ok = Camera:WorldToViewportPoint(p.Position)
					if ok then e.Line.From = Vector2.new(cbx, cby); e.Line.To = Vector2.new(sp.X, sp.Y); e.Line.Color = O.lineColor; e.Line.Thickness = O.lineThick; e.Line.Visible = true
					else e.Line.Visible = false end
				else e.Line.Visible = false end
			end
		end
	elseif not O.enabled and oreWasEnabled then
		for i = 1, #oList do local e = oList[i]; if e.BB then e.BB.Enabled = false end; if e.Line then e.Line.Visible = false end end
		oreWasEnabled = false
	end

	if Misc.hideHUD then
		local pg = LP:FindFirstChild("PlayerGui")
		local core = pg and pg:FindFirstChild("CoreGui") or nil
		if core then core.Enabled = false end
	end

	antiFogClock = antiFogClock + dt
	if antiFogClock >= 0.12 then antiFogClock = 0; enforceLighting() end
end)

-- ===== UI tabs =====
makeTab("Combat", {"Aimbot"})
makeTab("Visuals", {"2D", "Skeleton", "Chams&Lines", "Death ESP", "Resources", "Bots"})
makeTab("Camera")
makeTab("Misc")
makeTab("Settings", {"Interface", "Configuration", "Information"})

local aS = makeSection("Aimbot", tabs["Combat"].pages["Aimbot"])
makeToggle(aS, "Enabled", false, function(v) Aimbot.enabled = v end)
makeSlider(aS, "FOV", 10, 800, 120, function(v) Aimbot.fov = v end)
makeDropdown(aS, "Target Part", {"Head","HumanoidRootPart","UpperTorso"}, "Head", function(v) Aimbot.part = v end)
makeDropdown(aS, "Target Priority", {"Distance","FOV","Health","Threat"}, "Distance", function(v) Aimbot.priority = v end)
makeToggle(aS, "Team Check", true, function(v) Aimbot.team = v end)
makeToggle(aS, "Wall Check", false, function(v) Aimbot.wall = v end)
makeToggle(aS, "Ignore Knocked", true, function(v) Aimbot.ignoreKnocked = v end)
makeToggle(aS, "Ignore Sleeping", true, function(v) Aimbot.ignoreSleep = v end)
makeToggle(aS, "Show FOV", true, function(v) Aimbot.showFov = v end)
makeToggle(aS, "Draw FOV Circle", true, function(v) Aimbot.drawFov = v end)
makeToggle(aS, "Target Info", true, function(v) Aimbot.targetInfo = v end)
makeColor(aS, "FOV Color", Color3.fromRGB(255,255,255), function(v) Aimbot.color = v end)
makeSlider(aS, "FOV Transparency", 0, 1, 0.6, function(v) Aimbot.alpha = v end)
makeSlider(aS, "FOV Thickness", 1, 6, 1, function(v) Aimbot.thick = v end)

local botAimSection = makeSection("Aimbot for Bots", tabs["Combat"].pages["Aimbot"])
makeToggle(botAimSection, "Enabled", false, function(v) BotAim.enabled = v end)
makeSlider(botAimSection, "Max Distance", 200, 1000, 1000, function(v) BotAim.maxDist = v end)
makeSlider(botAimSection, "FOV", 10, 800, 120, function(v) BotAim.fov = v end)
makeToggle(botAimSection, "Show FOV", true, function(v) BotAim.showFov = v end)
makeToggle(botAimSection, "Wall Check", false, function(v) BotAim.wall = v end)

local v2 = makeSection("2D ESP", tabs["Visuals"].pages["2D"])
makeToggle(v2, "Enabled", false, function(v) E2.enabled = v end)
makeToggle(v2, "Show Box", true, function(v) E2.showBox = v end)
makeDropdown(v2, "Box Style", {"Full","Corner"}, "Corner", function(v) E2.boxStyle = v end)
makeToggle(v2, "Health Bar", false, function(v) E2.healthBar = v end)
makeDropdown(v2, "Health Position", {"Left","Right","Bottom"}, "Left", function(v) E2.healthPos = v end)
makeToggle(v2, "Weapon Name", false, function(v) E2.weaponName = v end)
makeToggle(v2, "Held Item", false, function(v) E2.heldItem = v end)
makeToggle(v2, "Distance", true, function(v) E2.showDistance = v end)
makeToggle(v2, "Sleeping Indicator", true, function(v) E2.sleepInd = v end)
makeToggle(v2, "Knocked Indicator", true, function(v) E2.knockInd = v end)
makeToggle(v2, "Box Background", false, function(v) E2.boxBg = v end)
makeSlider(v2, "Name Font Size", 9, 20, 13, function(v) E2.nameSize = v end)
makeToggle(v2, "Text Outline", true, function(v) E2.textOutline = v end)
makeColor(v2, "Visible Color", Color3.fromRGB(120,255,120), function(v) E2.visColor = v end)
makeColor(v2, "Invisible Color", Color3.fromRGB(255,90,90), function(v) E2.invisColor = v end)
makeColor(v2, "Text Color", Color3.fromRGB(255,255,255), function(v) E2.textColor = v end)
makeToggle(v2, "Outline", true, function(v) E2.outline = v end)
makeToggle(v2, "Fill", false, function(v) E2.fill = v end)
makeDropdown(v2, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E2.mode = v end)
makeColor(v2, "Custom Color", Color3.fromRGB(255,255,255), function(v) E2.custom = v end)
makeSlider(v2, "Line Thickness", 1, 6, 1, function(v) E2.thick = v end)
makeSlider(v2, "Corner Length", 0, 1, 0.25, function(v) E2.corner = v end)
makeSlider(v2, "Outline Thickness", 1, 8, 2, function(v) E2.outlineThick = v end)
makeSlider(v2, "Fill Transparency", 0, 1, 0.5, function(v) E2.fillAlpha = v end)
makeSlider(v2, "Max Distance", 200, 2500, 2500, function(v) E2.maxDist = v end)
local tagSection = makeSection("Player Nametags", tabs["Visuals"].pages["2D"])
makeToggle(tagSection, "Name", true, function(v) E2.tagName = v end)
makeToggle(tagSection, "HP", true, function(v) E2.tagHP = v end)
makeToggle(tagSection, "Distance", true, function(v) E2.tagDistance = v end)

local skSection = makeSection("Player Skeleton", tabs["Visuals"].pages["Skeleton"])
makeToggle(skSection, "Enabled", false, function(v) Skeleton.enabled = v end)
makeDropdown(skSection, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) Skeleton.mode = v end)
makeColor(skSection, "Custom Color", Color3.fromRGB(255,255,255), function(v) Skeleton.custom = v end)
makeToggle(skSection, "Color By Distance", false, function(v) Skeleton.colorByDist = v end)
makeColor(skSection, "Visible Color", Color3.fromRGB(255,255,255), function(v) Skeleton.visColor = v end)
makeColor(skSection, "Invisible Color", Color3.fromRGB(255,90,90), function(v) Skeleton.invisColor = v end)
makeSlider(skSection, "Fade Distance", 200, 2500, 2500, function(v) Skeleton.fadeDist = v end)
makeSlider(skSection, "Line Thickness", 1, 6, 1.5, function(v) Skeleton.thick = v end)
makeToggle(skSection, "Outline", true, function(v) Skeleton.outline = v end)
makeSlider(skSection, "Outline Thickness", 1, 8, 3, function(v) Skeleton.outlineThick = v end)
makeToggle(skSection, "Head Circle", false, function(v) Skeleton.headCircle = v end)
makeSlider(skSection, "Head Circle Size", 2, 20, 8, function(v) Skeleton.headRadius = v end)
makeToggle(skSection, "Joint Dots", false, function(v) Skeleton.jointDots = v end)
makeSlider(skSection, "Joint Size", 1, 8, 3, function(v) Skeleton.jointSize = v end)
makeSlider(skSection, "Max Distance", 200, 2500, 2500, function(v) Skeleton.maxDist = v end)

local botVisualSection = makeSection("ESP for Bots", tabs["Visuals"].pages["Bots"])
makeToggle(botVisualSection, "Enabled", false, function(v) BotESP.enabled = v end)
makeToggle(botVisualSection, "Lines", false, function(v) BotESP.lines = v end)
makeSlider(botVisualSection, "Max Distance", 200, 1000, 1000, function(v) BotESP.maxDist = v end)
makeDropdown(botVisualSection, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) BotESP.mode = v end)
makeColor(botVisualSection, "Custom Color", Color3.fromRGB(255,255,255), function(v) BotESP.custom = v end)
makeSlider(botVisualSection, "Line Thickness", 1, 6, 1, function(v) BotESP.thick = v end)
makeToggle(botVisualSection, "Outline", true, function(v) BotESP.outline = v end)
makeSlider(botVisualSection, "Outline Thickness", 1, 8, 2, function(v) BotESP.outlineThick = v end)
makeToggle(botVisualSection, "Fill", false, function(v) BotESP.fill = v end)
makeSlider(botVisualSection, "Corner Length", 0, 1, 0.25, function(v) BotESP.corner = v end)
makeSlider(botVisualSection, "Fill Transparency", 0, 1, 0.5, function(v) BotESP.fillAlpha = v end)

local pcl = tabs["Visuals"].pages["Chams&Lines"]
local cs = makeSection("Player Chams", pcl)
makeToggle(cs, "Enabled", false, function(v) Ch.enabled = v end)
makeColor(cs, "Fill Color", Color3.fromRGB(30,30,30), function(v) Ch.fill = v end)
makeColor(cs, "Outline Color", Color3.new(1,1,1), function(v) Ch.outline = v end)
makeSlider(cs, "Fill Transparency", 0, 1, 0.5, function(v) Ch.fillA = v end)
makeSlider(cs, "Outline Transparency", 0, 1, 0, function(v) Ch.outlineA = v end)
makeSlider(cs, "Max Distance", 200, 2500, 2500, function(v) Ch.maxDist = v end)
local ls = makeSection("Player ESP Lines", pcl)
makeToggle(ls, "Enabled", false, function(v) Ln.enabled = v end)
makeColor(ls, "Line Color", Color3.new(1,1,1), function(v) Ln.color = v end)
makeSlider(ls, "Line Thickness", 1, 6, 1, function(v) Ln.thick = v end)
makeSlider(ls, "Max Distance", 200, 2500, 2500, function(v) Ln.maxDist = v end)

local corpseSection = makeSection("DeathBackpack ESP", tabs["Visuals"].pages["Death ESP"])
makeToggle(corpseSection, "DeathBackpack Chams", false, function(v) CorpseESP.chams = v; if v then corpseInit() end end)
makeToggle(corpseSection, "DeathBackpack Lines", false, function(v) CorpseESP.lines = v; if v then corpseInit() end end)
makeColor(corpseSection, "Corpse Fill Color", CorpseESP.fill, function(v) CorpseESP.fill = v end)
makeColor(corpseSection, "Corpse Outline Color", CorpseESP.outline, function(v) CorpseESP.outline = v end)
makeSlider(corpseSection, "Corpse Fill Transparency", 0, 1, CorpseESP.fillA, function(v) CorpseESP.fillA = v end)
makeColor(corpseSection, "Corpse Line Color", CorpseESP.lineColor, function(v) CorpseESP.lineColor = v end)
makeSlider(corpseSection, "Corpse Line Thickness", 1, 6, 1.5, function(v) CorpseESP.lineThick = v end)
makeSlider(corpseSection, "Corpse Max Distance", 25, 150, 150, function(v) CorpseESP.maxDist = v end)

local os_ = makeSection("Resources", tabs["Visuals"].pages["Resources"])
makeToggle(os_, "Enabled", false, function(v) O.enabled = v; if v then oreInitEvents(); if #oList == 0 then oreScan() end else oreShutdownEvents() end end)
makeToggle(os_, "Sulfur Ore", true, function(v) O.sulfur = v; oreApplyVisibility() end)
makeToggle(os_, "Metal Ore", true, function(v) O.metal = v; oreApplyVisibility() end)
makeToggle(os_, "Stone", true, function(v) O.stone = v; oreApplyVisibility() end)
makeToggle(os_, "Hemp", true, function(v) O.hemp = v; oreApplyVisibility() end)
makeToggle(os_, "Show Lines", true, function(v) O.showLines = v; oreApplyVisibility() end)
makeToggle(os_, "Show Name", false, function(v) O.showName = v end)
makeToggle(os_, "Show Distance", false, function(v) O.showDistance = v end)
makeDropdown(os_, "Icon Mode", {"Icon","Text","Both"}, "Icon", function(v) O.iconMode = v end)
makeToggle(os_, "Category Colors", true, function(v) O.catColor = v; oreApplyVisibility() end)
makeSlider(os_, "Individual Distance", 200, 2500, 2500, function(v) O.indDist = v end)
makeColor(os_, "Line Color", Color3.new(0,0,0), function(v) O.lineColor = v end)
makeSlider(os_, "Line Thickness", 1, 6, 1, function(v) O.lineThick = v end)
makeSlider(os_, "Icon Size", 8, 64, 24, function(v) O.iconSize = v end)
makeSlider(os_, "Max Distance", 200, 2500, 2500, function(v) O.maxDist = v end)
makeButton(os_, "Refresh Now", function() oreScan(); oreApplyVisibility() end)

local cameraSection = makeSection("Camera", tabs["Camera"].page)
makeToggle(cameraSection, "Noclip", false, function(v) setNoclip(v) end)
makeToggle(cameraSection, "FreeCam", false, function(v) setFreeCam(v) end)
makeSlider(cameraSection, "FreeCam Speed", 5, 120, 42, function(v) FreeCam.speed = v end)
makeSlider(cameraSection, "Look Sensitivity", 5, 60, 22, function(v) FreeCam.sensitivity = v / 100 end)
makeSlider(cameraSection, "FreeCam FOV", 30, 120, 70, function(v) FreeCam.fov = v end)
makeSlider(cameraSection, "Camera Smoothing", 0, 1, 0.35, function(v) FreeCam.smoothing = v end)
makeToggle(cameraSection, "Third Person", false, function(v) ThirdPerson.enabled = v; thirdPersonApply() end)
makeSlider(cameraSection, "Third Person Distance", 4, 30, 12, function(v) ThirdPerson.dist = v end)
makeSlider(cameraSection, "Third Person FOV", 40, 120, 70, function(v) ThirdPerson.fov = v end)

local mS = makeSection("Misc", tabs["Misc"].page)
makeToggle(mS, "No Grass & Shadows", false, function(v) Misc.noGrass = v; if v then noGrassAndShaders() end end)
makeToggle(mS, "Anti Fog", false, function(v) Misc.antiFog = v; if v then applyAntiFog() end end)
makeToggle(mS, "Fullbright", false, function(v) Misc.fullbright = v; if v then applyFullbright() end end)
makeToggle(mS, "Hide My Body", false, function(v) HideBody.enabled = v; cacheBodyParts(); setBodyTransparency(v and 1 or 0) end)
makeToggle(mS, "Stretch Screen", false, function(v) Stretch.enabled = v; if v then applyStretch() end end)
makeToggle(mS, "FPS Boost", false, function(v) Misc.fpsBoost = v; setFpsBoost(v) end)
makeToggle(mS, "Hide HUD", false, function(v) Misc.hideHUD = v end)
makeToggle(mS, "Crosshair", false, function(v) Misc.crosshair = v; rebuildCrosshair() end)
makeSlider(mS, "Crosshair Size", 2, 20, 6, function(v) Misc.crossSize = v; rebuildCrosshair() end)
makeColor(mS, "Crosshair Color", Color3.new(1,1,1), function(v) Misc.crossColor = v; rebuildCrosshair() end)
makeToggle(mS, "Hitmarker", false, function(v) Misc.hitmarker = v end)
makeToggle(mS, "Hitmarker Sound", false, function(v) Misc.hitmarkerSound = v end)
makeToggle(mS, "World Time Display", false, function(v) Misc.showTime = v; rebuildTimeLabel() end)
local ratioFrame = new("Frame", {Parent=mS, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,6)}, ratioFrame)
new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, ratioFrame)
new("TextLabel", {Parent=ratioFrame, Size=UDim2.new(0.6,-6,1,0), BackgroundTransparency=1, Text="Stretch Ratio", Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
local ratioBox = new("TextBox", {Parent=ratioFrame, Size=UDim2.new(0.4,-12,1,-10), Position=UDim2.new(0.6,6,0,5), BackgroundColor3=C.panel, Text=string.format("%.2f", Stretch.ratio), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, ClearTextOnFocus=false})
new("UICorner", {CornerRadius=UDim.new(0,4)}, ratioBox)
new("UIStroke", {Color=C.stroke}, ratioBox)
ratioBox.FocusLost:Connect(function() local v = tonumber(ratioBox.Text); if v then setStretchRatio(v) end; ratioBox.Text = string.format("%.2f", Stretch.ratio) end)

-- ===== Interface / keybind / scale =====
local menuKeybind = Enum.KeyCode.RightShift
local menuOpen = true
local capturingKey = false
local function setMenuScale(s)
	curScale = s
	Main.Size = UDim2.fromOffset(W*s, H*s)
end
local function setMenuOpen(v)
	menuOpen = v
	Main.Visible = v
	toggleBtn.Visible = not v
end
toggleBtn.MouseButton1Click:Connect(function() setMenuOpen(true) end)
CloseBtn.MouseButton1Click:Connect(function() setMenuOpen(false) end)

keepConnection(UIS.InputBegan:Connect(function(i, gp)
	if capturingKey then return end
	if gp then return end
	if i.KeyCode == menuKeybind and not UIS:GetFocusedTextBox() then
		setMenuOpen(not menuOpen)
	end
end))

-- перетаскивание за шапку
local dragging, dragStart, dragStartPos = false, nil, nil
TopBar.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = true; dragStart = i.Position; dragStartPos = Main.Position
	end
end)
keepConnection(UIS.InputChanged:Connect(function(i)
	if not dragging then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
		local delta = i.Position - dragStart
		Main.Position = UDim2.new(dragStartPos.X.Scale, dragStartPos.X.Offset + delta.X, dragStartPos.Y.Scale, dragStartPos.Y.Offset + delta.Y)
	end
end))
keepConnection(UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end))

-- авто-ресайз под вьюпорт
local function relayout()
	local v = getViewport()
	isSmall = isMobile or v.X < 700
	W = isSmall and min(600, v.X-16) or 600
	H = isSmall and min(440, v.Y-16) or 400
	setMenuScale(curScale)
end
local vpConn
local function bindViewport()
	if vpConn then vpConn:Disconnect(); vpConn = nil end
	local cam = Workspace.CurrentCamera
	if cam then vpConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(relayout) end
end
bindViewport()
keepConnection(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	Camera = Workspace.CurrentCamera
	bindViewport(); relayout()
end))

local uiS = makeSection("Interface", tabs["Settings"].pages["Interface"])
makeButton(uiS, "Menu Keybind (RightShift) — нажми чтобы сменить", function()
	local g = new("ScreenGui", {Parent=parentGui, DisplayOrder=1000, IgnoreGuiInset=true})
	local l = new("TextLabel", {Parent=g, Size=UDim2.new(1,0,1,0), BackgroundColor3=C.bg, Text="Press any key...", TextColor3=C.text, TextSize=24, Font=Enum.Font.GothamBold})
	capturingKey = true
	local conn
	conn = UIS.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Keyboard then
			menuKeybind = i.KeyCode
			l.Text = "Set: "..i.KeyCode.Name
			task.delay(0.6, function() capturingKey = false; g:Destroy(); conn:Disconnect() end)
		end
	end)
end)
makeSlider(uiS, "Menu Scale", 0.6, 1.4, 1, function(v) setMenuScale(v) end)
makeSlider(uiS, "UI Transparency", 0, 1, 0, function(v) Main.BackgroundTransparency = v end)
makeToggle(uiS, "Blur Effect", false, function(v)
	if v then
		if not Lighting:FindFirstChild("CloudBlur") then
			local bl = Instance.new("BlurEffect"); bl.Size = 16; bl.Name = "CloudBlur"; bl.Parent = Lighting
		end
	else
		local bl = Lighting:FindFirstChild("CloudBlur"); if bl then bl:Destroy() end
	end
end)

-- ===== Config =====
local cfgS = makeSection("Configuration", tabs["Settings"].pages["Configuration"])
local CONFIG_DIR = "cloud_configs"
local hasFS = (type(isfolder) == "function") and (type(makefolder) == "function") and (type(writefile) == "function") and (type(readfile) == "function")
if hasFS then pcall(function() if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end end) end

local function snapshotAll()
	local function col3(c) return {c.R, c.G, c.B} end
	return {
		Aimbot = {enabled=Aimbot.enabled, fov=Aimbot.fov, part=Aimbot.part, priority=Aimbot.priority, team=Aimbot.team, wall=Aimbot.wall,
			ignoreKnocked=Aimbot.ignoreKnocked, ignoreSleep=Aimbot.ignoreSleep, showFov=Aimbot.showFov, drawFov=Aimbot.drawFov,
			targetInfo=Aimbot.targetInfo, color=col3(Aimbot.color), alpha=Aimbot.alpha, thick=Aimbot.thick},
		BotAim = {enabled=BotAim.enabled, maxDist=BotAim.maxDist, fov=BotAim.fov, showFov=BotAim.showFov, wall=BotAim.wall},
		BotESP = {enabled=BotESP.enabled, maxDist=BotESP.maxDist, mode=BotESP.mode, custom=col3(BotESP.custom),
			thick=BotESP.thick, outline=BotESP.outline, outlineThick=BotESP.outlineThick, fill=BotESP.fill, fillAlpha=BotESP.fillAlpha,
			corner=BotESP.corner, lines=BotESP.lines},
		E2 = {enabled=E2.enabled, showBox=E2.showBox, boxStyle=E2.boxStyle, mode=E2.mode, custom=col3(E2.custom),
			thick=E2.thick, outline=E2.outline, outlineThick=E2.outlineThick, fill=E2.fill, fillAlpha=E2.fillAlpha, corner=E2.corner,
			maxDist=E2.maxDist, tagName=E2.tagName, tagHP=E2.tagHP, tagDistance=E2.tagDistance, healthBar=E2.healthBar,
			healthPos=E2.healthPos, weaponName=E2.weaponName, heldItem=E2.heldItem, showDistance=E2.showDistance,
			sleepInd=E2.sleepInd, knockInd=E2.knockInd, boxBg=E2.boxBg, nameSize=E2.nameSize, textOutline=E2.textOutline,
			visColor=col3(E2.visColor), invisColor=col3(E2.invisColor), textColor=col3(E2.textColor)},
		Skeleton = {enabled=Skeleton.enabled, mode=Skeleton.mode, custom=col3(Skeleton.custom),
			thick=Skeleton.thick, maxDist=Skeleton.maxDist, outline=Skeleton.outline, outlineThick=Skeleton.outlineThick,
			headCircle=Skeleton.headCircle, headRadius=Skeleton.headRadius, jointDots=Skeleton.jointDots, jointSize=Skeleton.jointSize,
			colorByDist=Skeleton.colorByDist, visColor=col3(Skeleton.visColor),
			invisColor=col3(Skeleton.invisColor), fadeDist=Skeleton.fadeDist},
		Ch = {enabled=Ch.enabled, fill=col3(Ch.fill), outline=col3(Ch.outline), fillA=Ch.fillA, outlineA=Ch.outlineA, maxDist=Ch.maxDist},
		Ln = {enabled=Ln.enabled, color=col3(Ln.color), thick=Ln.thick, maxDist=Ln.maxDist},
		CorpseESP = {chams=CorpseESP.chams, lines=CorpseESP.lines, maxDist=CorpseESP.maxDist,
			fill=col3(CorpseESP.fill), outline=col3(CorpseESP.outline), fillA=CorpseESP.fillA, outlineA=CorpseESP.outlineA,
			lineColor=col3(CorpseESP.lineColor), lineThick=CorpseESP.lineThick},
		O = {enabled=O.enabled, sulfur=O.sulfur, metal=O.metal, stone=O.stone, hemp=O.hemp,
			showLines=O.showLines, lineColor=col3(O.lineColor), lineThick=O.lineThick,
			maxDist=O.maxDist, iconSize=O.iconSize, showName=O.showName, showDistance=O.showDistance,
			iconMode=O.iconMode, catColor=O.catColor, indDist=O.indDist},
		Misc = {noGrass=Misc.noGrass, antiFog=Misc.antiFog, fullbright=Misc.fullbright, hideHUD=Misc.hideHUD,
			fpsBoost=Misc.fpsBoost, crosshair=Misc.crosshair, crossSize=Misc.crossSize, crossColor=col3(Misc.crossColor),
			hitmarker=Misc.hitmarker, hitmarkerSound=Misc.hitmarkerSound, showTime=Misc.showTime},
		FreeCam = {speed=FreeCam.speed, sensitivity=FreeCam.sensitivity, fov=FreeCam.fov, smoothing=FreeCam.smoothing},
		ThirdPerson = {enabled=ThirdPerson.enabled, dist=ThirdPerson.dist, fov=ThirdPerson.fov},
		Stretch = {enabled=Stretch.enabled, ratio=Stretch.ratio},
		Noclip = {enabled=Noclip.enabled},
		UI = {menuScale=curScale, uiTransparency=Main.BackgroundTransparency,
			blur=(Lighting:FindFirstChild("CloudBlur") ~= nil),
			menuKeybind=menuKeybind and menuKeybind.Name or "RightShift"},
	}
end

local function restoreAll(d)
	local function col(t) if type(t)=="table" and #t>=3 then return Color3.new(t[1],t[2],t[3]) end end
	if d.Aimbot then
		for k,v in pairs(d.Aimbot) do if k ~= "color" then Aimbot[k]=v end end
		Aimbot.color = col(d.Aimbot.color) or Aimbot.color
	end
	if d.BotAim then for k,v in pairs(d.BotAim) do BotAim[k]=v end end
	if d.BotESP then
		for k,v in pairs(d.BotESP) do if k ~= "custom" then BotESP[k]=v end end
		BotESP.custom = col(d.BotESP.custom) or BotESP.custom
	end
	if d.E2 then
		for k,v in pairs(d.E2) do if k~="custom" and k~="visColor" and k~="invisColor" and k~="textColor" then E2[k]=v end end
		E2.custom = col(d.E2.custom) or E2.custom
		E2.visColor = col(d.E2.visColor) or E2.visColor
		E2.invisColor = col(d.E2.invisColor) or E2.invisColor
		E2.textColor = col(d.E2.textColor) or E2.textColor
	end
	if d.Skeleton then
		for k,v in pairs(d.Skeleton) do if k~="custom" and k~="visColor" and k~="invisColor" then Skeleton[k]=v end end
		Skeleton.custom = col(d.Skeleton.custom) or Skeleton.custom
		Skeleton.visColor = col(d.Skeleton.visColor) or Skeleton.visColor
		Skeleton.invisColor = col(d.Skeleton.invisColor) or Skeleton.invisColor
	end
	if d.Ch then
		for k,v in pairs(d.Ch) do if k~="fill" and k~="outline" then Ch[k]=v end end
		Ch.fill = col(d.Ch.fill) or Ch.fill
		Ch.outline = col(d.Ch.outline) or Ch.outline
	end
	if d.Ln then
		for k,v in pairs(d.Ln) do if k~="color" then Ln[k]=v end end
		Ln.color = col(d.Ln.color) or Ln.color
	end
	if d.CorpseESP then
		for k,v in pairs(d.CorpseESP) do if k~="fill" and k~="outline" and k~="lineColor" then CorpseESP[k]=v end end
		CorpseESP.fill = col(d.CorpseESP.fill) or CorpseESP.fill
		CorpseESP.outline = col(d.CorpseESP.outline) or CorpseESP.outline
		CorpseESP.lineColor = col(d.CorpseESP.lineColor) or CorpseESP.lineColor
	end
	if d.O then
		for k,v in pairs(d.O) do if k~="lineColor" then O[k]=v end end
		O.lineColor = col(d.O.lineColor) or O.lineColor
	end
	if d.Misc then
		for k,v in pairs(d.Misc) do if k~="crossColor" then Misc[k]=v end end
		Misc.crossColor = col(d.Misc.crossColor) or Misc.crossColor
	end
	if d.FreeCam then for k,v in pairs(d.FreeCam) do FreeCam[k]=v end end
	if d.ThirdPerson then
		for k,v in pairs(d.ThirdPerson) do ThirdPerson[k]=v end
		thirdPersonApply()
	end
	if d.Stretch then
		for k,v in pairs(d.Stretch) do Stretch[k]=v end
		if Stretch.enabled then applyStretch() end
	end
	if d.Noclip then Noclip.enabled = d.Noclip.enabled end
	if d.UI then
		setMenuScale(d.UI.menuScale or 1)
		Main.BackgroundTransparency = d.UI.uiTransparency or 0
		if d.UI.blur then
			if not Lighting:FindFirstChild("CloudBlur") then
				local bl = Instance.new("BlurEffect"); bl.Size = 16; bl.Name = "CloudBlur"; bl.Parent = Lighting
			end
		else
			local bl = Lighting:FindFirstChild("CloudBlur"); if bl then bl:Destroy() end
		end
		if d.UI.menuKeybind then
			local k = Enum.KeyCode[d.UI.menuKeybind]
			if k then menuKeybind = k end
		end
	end
	rebuildCrosshair()
	rebuildTimeLabel()
	oreApplyVisibility()
end

local function loadConfig(name)
	if not hasFS then return end
	local ok, raw = pcall(readfile, CONFIG_DIR.."/"..name..".json")
	if not ok or not raw then return end
	local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if ok2 and type(data) == "table" then pcall(restoreAll, data) end
end

local configList = makeSection("Saved", tabs["Settings"].pages["Configuration"])
local function refreshConfigs()
	for _, c in ipairs(configList:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	if not hasFS then
		local l = new("TextLabel", {Parent=configList, Size=UDim2.new(1,0,0,24), BackgroundTransparency=1, Text="file API недоступен", Font=Enum.Font.Gotham, TextSize=11, TextColor3=C.dim, TextXAlignment=Enum.TextXAlignment.Left})
		return
	end
	local ok, files = pcall(listfiles, CONFIG_DIR)
	if not ok or not files then return end
	for _, f in ipairs(files) do
		local name = f:match("([^/\\]+)%.json$")
		if name then
			local row = makeButton(configList, name, function() loadConfig(name) end)
			row.Name = "cfg_"..name
		end
	end
end

local nameBox = new("TextBox", {Parent=cfgS, Size=UDim2.new(1,0,0,32), BackgroundColor3=C.panel, Text="config1", PlaceholderText="config name", TextColor3=C.text, Font=Enum.Font.Gotham, TextSize=12, BorderSizePixel=0, ClearTextOnFocus=false})
new("UICorner", {CornerRadius=UDim.new(0,6)}, nameBox)
new("UIStroke", {Color=C.stroke}, nameBox)
makeButton(cfgS, "Save", function()
	if not hasFS then return end
	local name = nameBox.Text:gsub("[^%w_%-]", "")
	if name == "" then return end
	local ok, data = pcall(function() return HttpService:JSONEncode(snapshotAll()) end)
	if ok and data then
		pcall(writefile, CONFIG_DIR.."/"..name..".json", data)
		refreshConfigs()
	end
end)
refreshConfigs()

-- ===== Information =====
local infoS = makeSection("Information", tabs["Settings"].pages["Information"])
local function infoLine(t)
	new("TextLabel", {Parent=infoS, Size=UDim2.new(1,0,0,20), BackgroundTransparency=1, Text=t, Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
end
infoLine("CLOUD build v1.0.2")
infoLine("ПК: RightShift — открыть/закрыть меню")
infoLine("Мобила: иконка ☁ слева / крестик")
infoLine("Шапку можно тянуть — окно двигается")

-- старт
selectTab("Combat")
setMenuOpen(true)
relayout()