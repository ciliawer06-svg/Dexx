-- TWKS build: кэш частей персонажа, matrix-cache для W2VP, BillboardGui вместо Highlight, event-driven ore scan, ore ESP с картинками
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local lifetimeConnections = {}
local function keepConnection(connection)
	lifetimeConnections[#lifetimeConnections + 1] = connection
	return connection
end

-- ===== Always-on Bush optimization (client-side) =====
-- Hide Bush geometry locally; also handle bushes/parts streamed in later.
local function hideBushPart(obj)
	if obj:IsA("BasePart") then
		obj.LocalTransparencyModifier = 1
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		obj.Transparency = 1
	elseif obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") then
		obj.Enabled = false
	end
end

local function hideBushTree(root)
	if root:IsA("BasePart") or root:IsA("Decal") or root:IsA("Texture")
		or root:IsA("ParticleEmitter") or root:IsA("Beam") or root:IsA("Trail") then
		hideBushPart(root)
	end
	task.spawn(function()
		local descendants = root:GetDescendants()
		for i = 1, #descendants do
			hideBushPart(descendants[i])
			if i % 250 == 0 then task.wait() end
		end
	end)
end

-- One initial pass, then event-driven updates (no per-frame work).
task.spawn(function()
	local descendants = Workspace:GetDescendants()
	for i = 1, #descendants do
		local obj = descendants[i]
		if obj.Name == "Bush" then hideBushTree(obj) end
		if i % 500 == 0 then task.wait() end
	end
end)
local bushAddedConn = Workspace.DescendantAdded:Connect(function(obj)
	if obj.Name == "Bush" then
		hideBushTree(obj)
		return
	end
	local ancestor = obj.Parent
	while ancestor and ancestor ~= Workspace do
		if ancestor.Name == "Bush" then
			hideBushPart(obj)
			return
		end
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

-- ===== Character cache (для render loop) =====
local charCache = {}
local charCacheRetryAt = {}
local CHAR_CACHE_RETRY_INTERVAL = 1.0 -- ограничиваем повторное сканирование при Streaming
local function rebuildChar(p)
	charCacheRetryAt[p] = os.clock() + CHAR_CACHE_RETRY_INTERVAL
	local c = p.Character
	if not c then charCache[p] = nil; return end
	local hrp = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	local hd = c:FindFirstChild("Head")
	local part = c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
	-- Cache named body parts for the lightweight 2D skeleton renderer.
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
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local isMobile = UIS.TouchEnabled
local LOGO = "rbxassetid://103534451144540"
local C = {
	bg=Color3.fromRGB(0,0,0), panel=Color3.fromRGB(10,10,10), elem=Color3.fromRGB(18,18,18),
	hover=Color3.fromRGB(28,28,28), accent=Color3.fromRGB(255,255,255),
	text=Color3.fromRGB(255,255,255), dim=Color3.fromRGB(120,120,120), stroke=Color3.fromRGB(30,30,30),
}
local Gui = new("ScreenGui", {Name="CloudUI", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Sibling, Parent=parentGui})
if syn and syn.protect_gui then syn.protect_gui(Gui) end
local vp = Camera.ViewportSize
local isSmall = isMobile or vp.X < 700
local W = isSmall and min(600, vp.X-16) or 600
local H = isSmall and min(440, vp.Y-16) or 400
local Main = new("Frame", {Parent=Gui, Size=UDim2.fromOffset(W,H), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=C.bg, BorderSizePixel=0, ClipsDescendants=true})
new("UICorner", {CornerRadius=UDim.new(0,12)}, Main)
new("UIStroke", {Color=C.stroke, Thickness=1}, Main)
local TopBar = new("Frame", {Parent=Main, Size=UDim2.new(1,0,0,40), BackgroundColor3=C.bg, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,12)}, TopBar)
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,12), Position=UDim2.new(0,0,1,-12), BackgroundColor3=C.bg, BorderSizePixel=0})
local LogoTop = new("ImageLabel", {Parent=TopBar, Size=UDim2.fromOffset(28,28), Position=UDim2.new(0,12,0.5,-14), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("UICorner", {CornerRadius=UDim.new(1,0)}, LogoTop)
new("TextLabel", {Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0,48,0,0), Size=UDim2.new(0,200,1,0), Font=Enum.Font.GothamBold, Text="CLOUD", TextColor3=C.text, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left})
local CloseBtn = new("TextButton", {Parent=TopBar, Size=UDim2.fromOffset(40,40), Position=UDim2.new(1,-40,0,0), BackgroundColor3=C.bg, Text="×", TextColor3=C.dim, Font=Enum.Font.Gotham, TextSize=22, BorderSizePixel=0, AutoButtonColor=false})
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
		local g = new("ScreenGui", {Parent=parentGui, ResetOnSpawn=false})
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

-- ===== Misc =====
local Misc = {noGrass=false, antiFog=false, fullbright=false}
local Noclip = {enabled = false}
local noclipOriginal = {}
local function setNoclip(enabled)
    Noclip.enabled = enabled
    if not enabled then
        for part, original in pairs(noclipOriginal) do
            if part and part.Parent then
                pcall(function() part.CanCollide = original end)
            end
        end
        table.clear(noclipOriginal)
    end
end
local function applyNoclip()
    local character = LP.Character
    if not Noclip.enabled or not character then return end
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if noclipOriginal[part] == nil then
                noclipOriginal[part] = part.CanCollide
            end
            if part.CanCollide then part.CanCollide = false end
        end
    end
end

-- ===== FreeCam =====
local FreeCam = {
    enabled = false,
    speed = 42,
    sensitivity = 0.22,
    position = Vector3.zero,
    yaw = 0,
    pitch = 0,
    held = {},
    savedType = nil,
    savedSubject = nil,
    savedCFrame = nil,
    savedFov = nil,
    touchLookId = nil,
    touchLookPos = nil,
}
local freeCamStepName = "CloudFreeCamStep"
local freeCamOverlay

local function freeCamSetHeld(key, down)
    FreeCam.held[key] = down
end

local function freeCamStop()
    if not FreeCam.enabled then return end
    FreeCam.enabled = false
    pcall(function() RunService:UnbindFromRenderStep(freeCamStepName) end)
    if freeCamOverlay then freeCamOverlay:Destroy(); freeCamOverlay = nil end
    table.clear(FreeCam.held)
    FreeCam.touchLookId, FreeCam.touchLookPos = nil, nil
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
    local look = cam.CFrame.LookVector
    FreeCam.yaw = math.atan2(-look.X, -look.Z)
    FreeCam.pitch = math.asin(math.clamp(look.Y, -1, 1))
    FreeCam.enabled = true
    cam.CameraType = Enum.CameraType.Scriptable

    -- Touch-friendly movement pad; drag on the open screen area to look around.
    freeCamOverlay = new("Frame", {
        Parent = Gui, Name = "FreeCamTouchControls",
        Size = UDim2.fromOffset(168, 150),
        Position = UDim2.new(1, -184, 1, -174),
        BackgroundTransparency = 1, Visible = true, ZIndex = 50,
    })
    local function holdButton(label, key, x, y)
        local b = new("TextButton", {
            Parent = freeCamOverlay, Size = UDim2.fromOffset(48, 42),
            Position = UDim2.fromOffset(x, y), BackgroundColor3 = C.panel,
            BackgroundTransparency = 0.12, Text = label, TextColor3 = C.text,
            Font = Enum.Font.GothamBold, TextSize = 14, BorderSizePixel = 0,
            AutoButtonColor = false, ZIndex = 51,
        })
        new("UICorner", {CornerRadius = UDim.new(0, 9)}, b)
        new("UIStroke", {Color = C.accent, Transparency = 0.25}, b)
        b.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                freeCamSetHeld(key, true)
            end
        end)
        b.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
                freeCamSetHeld(key, false)
            end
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

        local move = Vector3.zero
        if FreeCam.held.forward or UIS:IsKeyDown(Enum.KeyCode.W) or UIS:IsKeyDown(Enum.KeyCode.Up) then move += Vector3.new(0,0,-1) end
        if FreeCam.held.back or UIS:IsKeyDown(Enum.KeyCode.S) or UIS:IsKeyDown(Enum.KeyCode.Down) then move += Vector3.new(0,0,1) end
        if FreeCam.held.left or UIS:IsKeyDown(Enum.KeyCode.A) then move += Vector3.new(-1,0,0) end
        if FreeCam.held.right or UIS:IsKeyDown(Enum.KeyCode.D) then move += Vector3.new(1,0,0) end
        if FreeCam.held.up or UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0,1,0) end
        if FreeCam.held.down or UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.Q) then move += Vector3.new(0,-1,0) end

        local fast = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 2.5 or 1
        local rotation = CFrame.fromOrientation(FreeCam.pitch, FreeCam.yaw, 0)
        if move.Magnitude > 0 then
            FreeCam.position += rotation:VectorToWorldSpace(move.Unit) * FreeCam.speed * fast * dt
        end
        currentCam.CFrame = CFrame.new(FreeCam.position) * rotation
    end)
end

local function setFreeCam(enabled)
    if enabled then
        if not FreeCam.enabled then freeCamStart() end
    else
        freeCamStop()
    end
end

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
    if FreeCam.touchLookId == input then
        FreeCam.touchLookId, FreeCam.touchLookPos = nil, nil
    end
end))
keepConnection(LP.CharacterAdded:Connect(function()
    table.clear(noclipOriginal)
end))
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

-- Re-apply only when the game changes Lighting, rather than at a slow half-second
-- interval that can make the scene visibly pulse. The equality checks avoid loops.
for _, prop in ipairs({"FogStart", "FogEnd", "Brightness", "ClockTime", "Ambient",
	"OutdoorAmbient", "GlobalShadows", "EnvironmentDiffuseScale", "EnvironmentSpecularScale"}) do
	keepConnection(Lighting:GetPropertyChangedSignal(prop):Connect(enforceLighting))
end
keepConnection(Lighting.DescendantAdded:Connect(function(obj)
	if obj:IsA("Atmosphere") then
		task.defer(enforceLighting)
	end
end))
local Stretch = {enabled=false, ratio=0.65}
local STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,0.65,0, 0,0,1)
local function applyStretch()
	STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,Stretch.ratio,0, 0,0,1)
end
local function setStretchRatio(r) Stretch.ratio = clampi(r, 0.2, 2.0); if Stretch.enabled then applyStretch() end end

-- ===== Aimbot =====
local Aimbot = {enabled=false, fov=120, part="Head", team=true, wall=false, showFov=true, color=Color3.fromRGB(255,255,255), alpha=0.6, thick=1}
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1; fovCircle.Color = Aimbot.color; fovCircle.Transparency = 0.6
fovCircle.Filled = false; fovCircle.Visible = false; fovCircle.NumSides = 60
local aimRay = RaycastParams.new()
aimRay.FilterType = Enum.RaycastFilterType.Exclude
aimRay.FilterDescendantsInstances = {Camera}
local function aimVisible(part)
	local r = Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, aimRay)
	return not r or r.Instance:IsDescendantOf(part.Parent)
end
local function aimTarget()
	local vp2 = Camera.ViewportSize
	local cX, cY = vp2.X*0.5, vp2.Y*0.5
	local best, bd = nil, Aimbot.fov
	for _, p in ipairs(Players:GetPlayers()) do
		if p == LP then continue end
		if Aimbot.team and p.Team and p.Team == LP.Team then continue end
		local cache = charCache[p]
		local hum = cache and cache.hum
		local part = cache and (cache.ch:FindFirstChild(Aimbot.part) or cache.hrp)
		if not hum or hum.Health <= 0 or not part then continue end
		if Aimbot.wall and not aimVisible(part) then continue end
		local sp, on = Camera:WorldToViewportPoint(part.Position)
		if not on then continue end
		local dx, dy = sp.X - cX, sp.Y - cY
		local d2 = dx*dx + dy*dy
		if d2 < bd*bd then bd = sqrt(d2); best = part end
	end
	return best
end


-- ===== Bot targeting (Scientist only) =====
local BotAim = {enabled=false, maxDist=1000, fov=120, showFov=true, wall=false}
local BotESP = {enabled=false, maxDist=1000, mode="White", custom=Color3.fromRGB(255,255,255), thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25, lines=false}
local BOT_NAMES = {Scientist=true}
local botFovCircle = Drawing.new("Circle")
botFovCircle.Thickness = 1
botFovCircle.Color = Color3.fromRGB(255,255,255)
botFovCircle.Transparency = 0.6
botFovCircle.Filled = false
botFovCircle.Visible = false
botFovCircle.NumSides = 60
local botTargets, botDrawings = {}, {}

local function botTargetPart(obj)
	if obj:IsA("BasePart") then return obj end
	if obj:IsA("Model") then
		return obj:FindFirstChild("Head", true)
			or obj:FindFirstChild("HumanoidRootPart", true)
			or obj.PrimaryPart
			or obj:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local botTargetMap = {}
local function botRemoveTarget(obj)
	local entry = botTargetMap[obj]
	if not entry then return end
	botTargetMap[obj] = nil
	for i = #botTargets, 1, -1 do
		if botTargets[i] == entry then Remove(botTargets, i); break end
	end
	local drawing = botDrawings[obj]
	if drawing then
		pcall(function() drawing.Fill:Remove() end)
		for i=1,8 do
			pcall(function() drawing.Line[i]:Remove() end)
			pcall(function() drawing.Outline[i]:Remove() end)
		end
		pcall(function() drawing.Tracer:Remove() end)
		botDrawings[obj] = nil
	end
end

local function botUpsertTarget(obj)
	if not obj or not obj.Parent or not BOT_NAMES[obj.Name]
		or not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
	local part = botTargetPart(obj)
	if not part then return end
	local entry = botTargetMap[obj]
	if entry then
		entry.part = part
	else
		entry = {object=obj, part=part}
		botTargetMap[obj] = entry
		botTargets[#botTargets+1] = entry
	end
end

local function findScientistAncestor(obj)
	local current = obj
	while current and current ~= Workspace do
		if BOT_NAMES[current.Name] and (current:IsA("Model") or current:IsA("BasePart")) then
			return current
		end
		current = current.Parent
	end
	return nil
end

-- Initial discovery is performed once in small batches. New/removed bots are
-- tracked through events, avoiding repeated full Workspace scans.
local botAddedConn = Workspace.DescendantAdded:Connect(function(obj)
	if BOT_NAMES[obj.Name] then
		botUpsertTarget(obj)
	else
		local ancestor = findScientistAncestor(obj)
		if ancestor then botUpsertTarget(ancestor) end
	end
end)
local botRemovingConn = Workspace.DescendantRemoving:Connect(function(obj)
	if BOT_NAMES[obj.Name] then
		botRemoveTarget(obj)
	else
		local ancestor = findScientistAncestor(obj)
		if ancestor and botTargetMap[ancestor] then
			task.defer(function()
				if ancestor.Parent then botUpsertTarget(ancestor) end
			end)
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

local botAimRay = RaycastParams.new()
botAimRay.FilterType = Enum.RaycastFilterType.Exclude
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
	if obj:IsA("Model") then
		local ok, cf, size = pcall(function() return obj:GetBoundingBox() end)
		if ok then return cf, size end
	end
	local part = entry.part
	if part and part.Parent then return part.CFrame, part.Size end
	return nil
end

local function botDrawFor(entry)
	local d = botDrawings[entry.object]
	if d then return d end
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

local function botHideDrawing(d)
	botHideBox(d)
	d.Tracer.Visible = false
end

local function botHideAll()
	for _, d in pairs(botDrawings) do botHideDrawing(d) end
end

-- ===== 2D ESP =====
local CM = {White=Color3.fromRGB(255,255,255), Red=Color3.fromRGB(255,50,50), Green=Color3.fromRGB(50,255,50), Cyan=Color3.fromRGB(0,255,255), Purple=Color3.fromRGB(180,0,255), Custom=Color3.fromRGB(255,255,255)}
local E2 = {enabled=false, showBox=true, mode="White", custom=Color3.fromRGB(255,255,255), thick=1, outline=true, outlineThick=2, fill=false, fillAlpha=0.5, corner=0.25, maxDist=2500, tagName=true, tagHP=true, tagDistance=true}
local e2Draw = {}
local e2List = {}
local function e2Add(p)
	if p == LP or e2Draw[p] then return end
	local d = {Fill=Drawing.new("Square"), Line={}, Outline={}, Tag=Drawing.new("Text"), Player=p}
	d.Fill.Filled = true; d.Fill.Visible = false; d.Fill.Transparency = 0.5
	d.Tag.Center = true; d.Tag.Outline = true; d.Tag.Size = 13; d.Tag.Visible = false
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
	d.Fill:Remove(); d.Tag:Remove()
	for i=1,8 do d.Line[i]:Remove(); d.Outline[i]:Remove() end
	e2Draw[p] = nil
	for i = #e2List, 1, -1 do if e2List[i] == d then Remove(e2List, i); break end end
end
local function e2Hide(d)
	d.Fill.Visible = false; d.Tag.Visible = false
	for i=1,8 do d.Line[i].Visible = false; d.Outline[i].Visible = false end
end

-- ===== Skeleton ESP (2D line segments) =====
local Skeleton = {enabled=false, mode="White", custom=Color3.fromRGB(255,255,255), thick=1.5, maxDist=2500, outline=true, outlineThick=3}
-- Skeleton starts pure white; the dropdown can change it after the user selects another mode.
local SKELETON_DEFAULT_COLOR = Color3.fromRGB(255,255,255)
local SKELETON_PAIRS = {
	{"Head","UpperTorso"}, {"UpperTorso","LowerTorso"},
	{"UpperTorso","LeftUpperArm"}, {"LeftUpperArm","LeftLowerArm"}, {"LeftLowerArm","LeftHand"},
	{"UpperTorso","RightUpperArm"}, {"RightUpperArm","RightLowerArm"}, {"RightLowerArm","RightHand"},
	{"LowerTorso","LeftUpperLeg"}, {"LeftUpperLeg","LeftLowerLeg"}, {"LeftLowerLeg","LeftFoot"},
	{"LowerTorso","RightUpperLeg"}, {"RightUpperLeg","RightLowerLeg"}, {"RightLowerLeg","RightFoot"},
	-- R6 fallback links (unused R15 names are simply skipped)
	{"Head","Torso"}, {"Torso","Left Arm"}, {"Torso","Right Arm"}, {"Torso","Left Leg"}, {"Torso","Right Leg"},
}
local skeletonDraw = {}
local function skeletonAdd(p)
	if p == LP or skeletonDraw[p] then return end
	local entry = {inner={}, outer={}}
	for i=1,#SKELETON_PAIRS do
		local a = Drawing.new("Line"); a.Visible=false; a.Transparency=1
		local b = Drawing.new("Line"); b.Visible=false; b.Transparency=1; b.Color=Color3.fromRGB(255,255,255)
		entry.inner[i], entry.outer[i] = a, b
	end
	skeletonDraw[p] = entry
end
local function skeletonHide(entry)
	for i=1,#SKELETON_PAIRS do entry.inner[i].Visible=false; entry.outer[i].Visible=false end
end
local function skeletonRemove(p)
	local entry=skeletonDraw[p]; if not entry then return end
	for i=1,#SKELETON_PAIRS do pcall(function() entry.inner[i]:Remove(); entry.outer[i]:Remove() end) end
	skeletonDraw[p]=nil
end

-- ===== Chams / Lines (BillboardGui вместо Highlight) =====
local Ch = {enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.new(1,1,1), fillA=0.5, outlineA=0, maxDist=2500}
local Ln = {enabled=false, color=Color3.new(1,1,1), thick=1, maxDist=2500}
local chHl, chLn, chFill, chStroke = {}, {}, {}, {}
-- DeathBackpack corpse ESP: separate from player Chams.
local CorpseESP = {
    chams = false,
    lines = false,
    maxDist = 150,
    fill = Color3.fromRGB(255, 170, 70),
    outline = Color3.fromRGB(255, 255, 255),
    fillA = 0.45,
    outlineA = 0,
    lineColor = Color3.fromRGB(255, 170, 70),
    lineThick = 1.5,
}
local corpseEntries, corpseList = {}, {}
local corpseAddConn, corpseRemoveConn

local function corpsePart(model)
    if not model or not model:IsA("Model") then return nil end
    return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end

local function corpseRemove(model)
    local entry = corpseEntries[model]
    if not entry then return end
    corpseEntries[model] = nil
    if entry.Highlight then entry.Highlight:Destroy() end
    if entry.Line then pcall(function() entry.Line:Remove() end) end
    for i = #corpseList, 1, -1 do
        if corpseList[i] == entry then table.remove(corpseList, i); break end
    end
end

local function corpseAdd(model)
    if not model or not model.Parent or model.Name ~= "DeathBackpack"
        or not model:IsA("Model") or corpseEntries[model] then return end
    local part = corpsePart(model)
    if not part then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "DeathBackpackChams"
    highlight.Adornee = model
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillColor = CorpseESP.fill
    highlight.OutlineColor = CorpseESP.outline
    highlight.FillTransparency = CorpseESP.fillA
    highlight.OutlineTransparency = CorpseESP.outlineA
    highlight.Enabled = false
    highlight.Parent = parentGui

    local line = Drawing.new("Line")
    line.Visible = false
    line.Transparency = 1

    local entry = {Model = model, Part = part, Highlight = highlight, Line = line}
    corpseEntries[model] = entry
    corpseList[#corpseList + 1] = entry
end

local function corpseInit()
    if corpseAddConn then return end
    corpseAddConn = Workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("Model") and obj.Name == "DeathBackpack" then
            task.defer(function() corpseAdd(obj) end)
        end
    end)
    corpseRemoveConn = Workspace.DescendantRemoving:Connect(function(obj)
        if corpseEntries[obj] then
            corpseRemove(obj)
        else
            for model in pairs(corpseEntries) do
                if obj == model or obj:IsDescendantOf(model) then
                    task.defer(function()
                        if model.Parent then
                            local part = corpsePart(model)
                            if part then corpseEntries[model].Part = part else corpseRemove(model) end
                        else
                            corpseRemove(model)
                        end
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
	-- BillboardGui с ImageLabel вместо Highlight
	local bb = new("BillboardGui", {
		Name = "ChamsBB",
		Size = CHAMS_BB_SIZE,
		StudsOffset = Vector3.new(0, 2, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Adornee = p.Character,
		Parent = parentGui,
		Enabled = false,
	})
	local il = new("ImageLabel", {
		Name = "ChamsFill",
		Parent = bb,
		Size = UDim2.fromScale(1,1),
		BackgroundTransparency = 0,
		BackgroundColor3 = Ch.fill,
		Image = "",
		ImageTransparency = Ch.fillA,
		BorderSizePixel = 0,
	})
	local stroke = new("UIStroke", {Color = Ch.outline, Thickness = 1, Transparency = Ch.outlineA}, il)
	chHl[p] = bb
	chFill[p] = il
	chStroke[p] = stroke
	local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
	chLn[p] = l
	keepConnection(p.CharacterAdded:Connect(function(c) if bb.Parent then bb.Adornee = c end end))
end
local function chRemove(p)
	local bb = chHl[p]; if bb then bb:Destroy(); chHl[p]=nil end
	chFill[p], chStroke[p] = nil, nil
	local l = chLn[p]; if l then l:Remove(); chLn[p]=nil end
end

-- ===== Ore ESP (event-driven, BillboardGui с картинкой) =====
local O = {
	enabled=false, sulfur=true, metal=true, stone=true, hemp=true,
	fill=Color3.new(1,1,1), outline=Color3.new(0,0,0), fillA=0.5, outlineA=0,
	showLines=true, lineColor=Color3.new(0,0,0), lineThick=1,
	auto=true, interval=60, maxDist=2500,
	iconSize=24,
}
local ORE = {
	SulfurOre = {img = "rbxassetid://76773188904071", name="Sulfur", color=Color3.fromRGB(255,255,0)},
	MetalOre  = {img = "rbxassetid://100127831186818", name="Metal",  color=Color3.fromRGB(180,180,180)},
	StoneRock = {img = "rbxassetid://140074129710270", name="Stone",  color=Color3.fromRGB(150,150,150)},
	Hemp = {name="Hemp", text=true, color=Color3.fromRGB(80,220,110)},
}
local oCache = {}  -- [Model] = {Line=..., BB=..., Type=...}
local oList = {}
local oScanConn, oAddConn, oRemoveConn

local function oreMakeEntry(model, part, info)
	local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
	local bb = new("BillboardGui", {
		Name = "OreBB_" .. info.name,
		Size = UDim2.fromOffset(O.iconSize, O.iconSize),
		AlwaysOnTop = true,
		LightInfluence = 0,
		Adornee = part,
		Parent = parentGui,
		Enabled = false,
	})
	local visual
	if info.text then
		visual = new("TextLabel", {
			Name = "ResourceName", Parent = bb, Size = UDim2.fromScale(1,1),
			BackgroundTransparency = 1, Text = info.name,
			TextColor3 = info.color, TextStrokeColor3 = Color3.new(0,0,0),
			TextStrokeTransparency = 0, Font = Enum.Font.GothamBold,
			TextScaled = true,
		})
	else
		visual = new("ImageLabel", {
			Name = "Icon", Parent = bb, Size = UDim2.fromScale(1,1),
			BackgroundTransparency = 1, Image = info.img,
			ImageColor3 = Color3.new(1,1,1), ScaleType = Enum.ScaleType.Fit,
		})
		new("UIStroke", {Color = info.color, Thickness = 1, Transparency = 0.3}, visual)
	end
	return {Model=model, Part=part, Line=l, BB=bb, Type=info, Icon=visual}
end

local function oreAddModel(model)
	if not model:IsA("Model") then return end
	local info = ORE[model.Name]
	if not info and string.lower(model.Name) == "hemp" then info = ORE.Hemp end
	if not info then return end
	if oCache[model] then return end
	local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	if not part then return end
	local entry = oreMakeEntry(model, part, info)
	oCache[model] = entry
	oList[#oList+1] = entry
end

local function oreRemoveModel(model)
	local entry = oCache[model]
	if not entry then return end
	if entry.Line then entry.Line:Remove() end
	if entry.BB then entry.BB:Destroy() end
	oCache[model] = nil
	for i = #oList, 1, -1 do if oList[i] == entry then Remove(oList, i); break end end
end

local function oreClear()
	for i = #oList, 1, -1 do
		local e = oList[i]
		if e.Line then e.Line:Remove() end
		if e.BB then e.BB:Destroy() end
	end
	Clear(oList)
	Clear(oCache)
end

local oreScanGeneration = 0
local function oreScan()
	-- Ore refresh must not touch Bot ESP Drawing objects. Process the snapshot
	-- in batches so a large map does not stall one frame.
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
		if model then
			task.defer(function()
				if model.Parent then oreAddModel(model) end
			end)
		end
	end)
	oRemoveConn = Workspace.DescendantRemoving:Connect(function(obj)
		if obj:IsA("Model") and oCache[obj] then
			oreRemoveModel(obj)
		else
			local model = findOreAncestor(obj)
			local entry = model and oCache[model]
			if entry and entry.Part == obj then
				oreRemoveModel(model)
				task.defer(function()
					if model.Parent then oreAddModel(model) end
				end)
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
		if not m.Parent or not e.Part.Parent then
			-- cleanup lazy
		else
			local info = e.Type
			local pass = (info == ORE.SulfurOre and O.sulfur)
				or (info == ORE.MetalOre and O.metal)
				or (info == ORE.StoneRock and O.stone)
				or (info == ORE.Hemp and O.hemp)
			local on = O.enabled and pass
			if e.BB then e.BB.Enabled = on end
			if e.Icon then e.Icon.ImageColor3 = Color3.new(1,1,1) end
			if e.Line then e.Line.Visible = on and O.showLines end
		end
	end
end

-- ===== Render =====
local renderFrame = 0

-- ===== Bullet Speed Patch (fixed) =====
local BulletPatch = {enabled = false, speed = 3000, remoteNames = {}}
local BULLET_PRESETS = {500, 1000, 3000, 5000, 10000}

-- Имена remote'ов, которые надо патчить. Пусто = все FireServer/InvokeServer.
local BULLET_REMOTE_HINTS = {"bullet", "shoot", "fire", "gun"}

local function isBulletRemote(name)
    if #BULLET_REMOTE_HINTS == 0 then return true end
    local lower = name:lower()
    for _, hint in ipairs(BULLET_REMOTE_HINTS) do
        if lower:find(hint, 1, true) then return true end
    end
    return false
end

-- ОДИН хук. Ранний выход, если патч выключен.
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    if not BulletPatch.enabled then
        return oldNamecall(self, ...)
    end
    local method = getnamecallmethod()
    if method ~= "FireServer" and method ~= "InvokeServer" then
        return oldNamecall(self, ...)
    end
    if not (self:IsA("RemoteEvent") or self:IsA("RemoteFunction")) then
        return oldNamecall(self, ...)
    end
    if not isBulletRemote(self.Name) then
        return oldNamecall(self, ...)
    end
    local args = {...}
    for i = 1, #args do
        local a = args[i]
        if type(a) == "number" and a > 0 and a < 500 then
            args[i] = BulletPatch.speed
        elseif type(a) == "table" then
            for k, v in pairs(a) do
                if type(v) == "number" and v > 0 and v < 500 then
                    a[k] = BulletPatch.speed
                end
            end
        end
    end
    return oldNamecall(self, table.unpack(args))
end)
-- ===== /Bullet Speed Patch =====


local hideBodyClock = 0
local antiFogClock = 0
local e2WasEnabled = false
local skeletonWasEnabled = false
local botWasEnabled = false
local oreWasEnabled = false
local chamsWasActive = false
local renderConn = RunService.RenderStepped:Connect(function(dt)
	renderFrame = renderFrame + 1
	Camera = Workspace.CurrentCamera or Camera
	-- Apply the stretch transform BEFORE any ESP projection this frame.
	-- Previously it ran at the end of RenderStepped, so drawings were projected
	-- with the un-stretched camera while the 3D scene used the stretched camera.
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
    if HideBody.enabled and hideBodyClock >= 0.25 then
        hideBodyClock = 0
        setBodyTransparency(1)
    end

	fovCircle.Visible = Aimbot.showFov
	if Aimbot.showFov then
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

	-- Bot ESP: project bot bounds independently from the tracer.
	if BotESP.enabled and renderFrame % 2 == 0 then
		local botColor = (BotESP.mode == "Custom" and BotESP.custom) or CM[BotESP.mode] or Color3.new(1,1,1)
		local viewport = Camera.ViewportSize
		for _, entry in ipairs(botTargets) do
			local obj, part = entry.object, entry.part
			local valid = obj and obj.Parent and part and part.Parent
			local dist = valid and (part.Position-camPos).Magnitude or math.huge
			local d = botDrawFor(entry)
			if valid and dist <= BotESP.maxDist then
				-- Lines work even when a full box cannot be projected.
				local anchor = Camera:WorldToViewportPoint(part.Position)
				if BotESP.lines and anchor.Z > 0 then
					d.Tracer.From = Vector2.new(viewport.X * 0.5, viewport.Y)
					d.Tracer.To = Vector2.new(anchor.X, anchor.Y)
					d.Tracer.Color = botColor
					d.Tracer.Thickness = BotESP.thick
					d.Tracer.Visible = true
				else
					d.Tracer.Visible = false
				end

				local cf, size = botGetBounds(entry)
				local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
				local projected = 0
				if cf and size then
					for x=-1,1,2 do
						for y=-1,1,2 do
							for z=-1,1,2 do
								local corner = cf:PointToWorldSpace(Vector3.new(size.X*x*0.5, size.Y*y*0.5, size.Z*z*0.5))
								local screen = Camera:WorldToViewportPoint(corner)
								if screen.Z > 0 then
									projected = projected + 1
									minX, minY = min(minX, screen.X), min(minY, screen.Y)
									maxX, maxY = max(maxX, screen.X), max(maxY, screen.Y)
								end
							end
						end
					end
				end
				if projected > 0 then
					minX, minY = clampi(minX, 0, viewport.X), clampi(minY, 0, viewport.Y)
					maxX, maxY = clampi(maxX, 0, viewport.X), clampi(maxY, 0, viewport.Y)
				end
				if projected > 0 and maxX > minX and maxY > minY then
					local w, h = maxX-minX, maxY-minY
					local cx, cy = max(2, w*BotESP.corner), max(2, h*BotESP.corner)
					if BotESP.fill then
						d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(minX,minY)
						d.Fill.Color = botColor; d.Fill.Transparency = BotESP.fillAlpha; d.Fill.Visible = true
					else
						d.Fill.Visible = false
					end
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
						if BotESP.outline then
							outline.From=line.From; outline.To=line.To
							outline.Thickness=BotESP.outlineThick; outline.Visible=true
						else
							outline.Visible=false
						end
					end
				else
					botHideBox(d)
				end
			else
				botHideDrawing(d)
			end
		end
		botWasEnabled = true
	elseif botWasEnabled then
		botHideAll()
		botWasEnabled = false
	end

	-- 2D ESP: nametags are independent from the box toggle.
	if E2.enabled then
		e2WasEnabled = true
		local color = (E2.mode == "Custom" and E2.custom) or CM[E2.mode] or Color3.new()
		for i = 1, #e2List do
			local d = e2List[i]
			local pl = d.Player
			local cache = charCache[pl]
			-- Refresh stale/incomplete character data. Streaming and respawns can
			-- make parts appear after the first cache build.
			local cacheStale = not cache or cache.ch ~= pl.Character or not cache.hrp or not cache.hrp.Parent
				or not cache.hum or not cache.hum.Parent or not cache.head or not cache.head.Parent
			-- Не вызываем GetDescendants каждый кадр: при отсутствующих из-за Streaming
			-- частях повторяем сбор кэша не чаще одного раза в секунду.
			if cacheStale and os.clock() >= (charCacheRetryAt[pl] or 0) then
				rebuildChar(pl)
				cache = charCache[pl]
			end
			local valid = cache and cache.ch == pl.Character and cache.hrp and cache.hrp.Parent
				and cache.hum and cache.hum.Parent and cache.head and cache.head.Parent and cache.hum.Health > 0
			local dist = math.huge
			if valid then
				dist = (cache.hrp.Position - camPos).Magnitude
				if dist > E2.maxDist then valid = false end
			end
			if valid then
				if E2.showBox then
					local hp = Camera:WorldToViewportPoint(cache.head.Position + Vector3.new(0,0.5,0))
					local rp = Camera:WorldToViewportPoint(cache.hrp.Position - Vector3.new(0,2.5,0))
					if hp.Z > 0 and rp.Z > 0 then
						local h = abs(rp.Y - hp.Y)
						local w = h * 0.55
						local x = (hp.X + rp.X)*0.5 - w*0.5
						local y = min(hp.Y, rp.Y)
						local cX, cY = w * E2.corner, h * E2.corner
						if E2.fill then
							d.Fill.Size = Vector2.new(w,h); d.Fill.Position = Vector2.new(x,y)
							d.Fill.Color = color; d.Fill.Transparency = E2.fillAlpha; d.Fill.Visible = true
						else d.Fill.Visible = false end
						local segs = {
							{x,y,x+cX,y},{x,y,x,y+cY},{x+w,y,x+w-cX,y},{x+w,y,x+w,y+cY},
							{x,y+h,x+cX,y+h},{x,y+h,x,y+h-cY},{x+w,y+h,x+w-cX,y+h},{x+w,y+h,x+w,y+h-cY},
						}
						for j=1,8 do
							local s = segs[j]
							local l, o = d.Line[j], d.Outline[j]
							 l.From = Vector2.new(s[1],s[2]); l.To = Vector2.new(s[3],s[4])
							 l.Color = color; l.Thickness = E2.thick; l.Visible = true
							if E2.outline then o.From=l.From; o.To=l.To; o.Thickness=E2.outlineThick; o.Visible=true
							else o.Visible=false end
						end
					else
						d.Fill.Visible = false
						for j=1,8 do d.Line[j].Visible=false; d.Outline[j].Visible=false end
					end
				else
					d.Fill.Visible = false
					for j=1,8 do d.Line[j].Visible=false; d.Outline[j].Visible=false end
				end
				local tagParts = {}
				if E2.tagName then tagParts[#tagParts+1] = pl.DisplayName or pl.Name end
				if E2.tagHP then tagParts[#tagParts+1] = "HP: " .. tostring(floor(cache.hum.Health)) end
				if E2.tagDistance then tagParts[#tagParts+1] = tostring(floor(dist)) .. "m" end
				d.Tag.Text = table.concat(tagParts, " | ")
				local tagPos = Camera:WorldToViewportPoint(cache.head.Position + Vector3.new(0, 1.2, 0))
				d.Tag.Position = Vector2.new(tagPos.X, tagPos.Y - 16)
				d.Tag.Color = color; d.Tag.Visible = tagPos.Z > 0 and #tagParts > 0
			else e2Hide(d) end
		end
	elseif e2WasEnabled then
		for i = 1, #e2List do e2Hide(e2List[i]) end
		e2WasEnabled = false
	end

	-- Skeleton ESP: 30Hz is sufficient for line bones and halves projection work.
	if Skeleton.enabled and renderFrame % 2 == 0 then
		skeletonWasEnabled = true
		-- Force both skeleton layers to white; a dark outline previously covered the white inner line.
		local skColor = SKELETON_DEFAULT_COLOR
		for pl, entry in pairs(skeletonDraw) do
			local cache = charCache[pl]
			local bodyIncomplete = cache and cache.ch == pl.Character and cache.body
				and not (cache.body.UpperTorso or cache.body.Torso)
			if (not cache or cache.ch ~= pl.Character or not cache.hrp or not cache.hrp.Parent or not cache.body or bodyIncomplete)
				and os.clock() >= (charCacheRetryAt[pl] or 0) then
				rebuildChar(pl)
				cache = charCache[pl]
			end
			local valid = cache and cache.ch == pl.Character and cache.body and cache.hrp and cache.hrp.Parent and cache.hum and cache.hum.Health > 0
			if valid and (cache.hrp.Position-camPos).Magnitude <= Skeleton.maxDist then
				local body = cache.body
				for j,pair in ipairs(SKELETON_PAIRS) do
					local aPart, bPart = body[pair[1]], body[pair[2]]
					local inner, outer = entry.inner[j], entry.outer[j]
					if aPart and bPart and aPart.Parent and bPart.Parent then
						local a = Camera:WorldToViewportPoint(aPart.Position)
						local b = Camera:WorldToViewportPoint(bPart.Position)
						if a.Z > 0 and b.Z > 0 then
							inner.From=Vector2.new(a.X,a.Y); inner.To=Vector2.new(b.X,b.Y); inner.Color=skColor; inner.Thickness=Skeleton.thick; inner.Visible=true
							if Skeleton.outline then outer.From=inner.From; outer.To=inner.To; outer.Color=skColor; outer.Thickness=Skeleton.outlineThick; outer.Visible=true else outer.Visible=false end
						else inner.Visible=false; outer.Visible=false end
					else inner.Visible=false; outer.Visible=false end
				end
			else skeletonHide(entry) end
		end
	elseif not Skeleton.enabled and skeletonWasEnabled then
		for _,entry in pairs(skeletonDraw) do skeletonHide(entry) end
		skeletonWasEnabled = false
	end

	-- Chams / Lines (через BillboardGui)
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
			if fill then
				if fill.BackgroundColor3 ~= Ch.fill then fill.BackgroundColor3 = Ch.fill end
				if fill.ImageTransparency ~= Ch.fillA then fill.ImageTransparency = Ch.fillA end
			end
			if stroke then
				if stroke.Color ~= Ch.outline then stroke.Color = Ch.outline end
				if stroke.Transparency ~= Ch.outlineA then stroke.Transparency = Ch.outlineA end
			end
			bb.Enabled = true
		else bb.Enabled = false end
		local l = chLn[pl]
		if l and Ln.enabled and valid and (cache.hrp.Position - camPos).Magnitude <= Ln.maxDist then
			local sp, on = Camera:WorldToViewportPoint(cache.hrp.Position)
			if on then
				l.From = Vector2.new(ox,oy); l.To = Vector2.new(sp.X, sp.Y)
				l.Color = Ln.color; l.Thickness = Ln.thick; l.Visible = true
			else l.Visible = false end
		elseif l then l.Visible = false end
	end
	elseif chamsWasActive then
		for _, bb in pairs(chHl) do bb.Enabled = false end
		for _, line in pairs(chLn) do line.Visible = false end
		chamsWasActive = false
	end

    -- DeathBackpack Chams + Lines (150 studs by default).
    if CorpseESP.chams or CorpseESP.lines then
        local viewport = Camera.ViewportSize
        local lineFrom = Vector2.new(viewport.X * 0.5, viewport.Y)
        for i = #corpseList, 1, -1 do
            local entry = corpseList[i]
            local model = entry.Model
            if not model or not model.Parent then
                corpseRemove(model)
            else
                local part = entry.Part
                if not part or not part.Parent or not part:IsDescendantOf(model) then
                    part = corpsePart(model)
                    entry.Part = part
                end
                if part then
                    local distance = (part.Position - camPos).Magnitude
                    local inRange = distance <= CorpseESP.maxDist
                    local on = inRange and (CorpseESP.chams or CorpseESP.lines)
                    local h = entry.Highlight
                    if h then
                        h.Enabled = CorpseESP.chams and inRange
                        h.FillColor = CorpseESP.fill
                        h.OutlineColor = CorpseESP.outline
                        h.FillTransparency = CorpseESP.fillA
                        h.OutlineTransparency = CorpseESP.outlineA
                    end
                    local line = entry.Line
                    if line and CorpseESP.lines and on then
                        local screen, visible = Camera:WorldToViewportPoint(part.Position)
                        if visible and screen.Z > 0 then
                            line.From = lineFrom
                            line.To = Vector2.new(screen.X, screen.Y)
                            line.Color = CorpseESP.lineColor
                            line.Thickness = CorpseESP.lineThick
                            line.Visible = true
                        else
                            line.Visible = false
                        end
                    elseif line then
                        line.Visible = false
                    end
                else
                    if entry.Highlight then entry.Highlight.Enabled = false end
                    if entry.Line then entry.Line.Visible = false end
                end
            end
        end
    else
        for _, entry in ipairs(corpseList) do
            if entry.Highlight then entry.Highlight.Enabled = false end
            if entry.Line then entry.Line.Visible = false end
        end
    end

	-- Ore (event-driven + BillboardGui)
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
				oCache[m] = nil
				Remove(oList, i)
			else
				local info = e.Type
				local pass = (info == ORE.SulfurOre and O.sulfur)
				or (info == ORE.MetalOre and O.metal)
				or (info == ORE.StoneRock and O.stone)
				or (info == ORE.Hemp and O.hemp)
				local dist = (p.Position - camPos).Magnitude
				local inRange = dist <= O.maxDist
				local on = pass and inRange
				if e.BB then
					e.BB.Enabled = on
					-- адаптивный размер: чем дальше — тем меньше
					local s = clampi(600 / max(dist, 1), 12, 48)
					e.BB.Size = UDim2.fromOffset(s, s)
				end
				if O.showLines and on then
					local sp, ok = Camera:WorldToViewportPoint(p.Position)
					if ok then
						e.Line.From = Vector2.new(cbx, cby); e.Line.To = Vector2.new(sp.X, sp.Y)
						e.Line.Color = O.lineColor; e.Line.Thickness = O.lineThick; e.Line.Visible = true
					else e.Line.Visible = false end
				else e.Line.Visible = false end
			end
		end
	elseif not O.enabled and oreWasEnabled then
		for i = 1, #oList do
			local e = oList[i]
			if e.BB then e.BB.Enabled = false end
			if e.Line then e.Line.Visible = false end
		end
		oreWasEnabled = false
	end

	antiFogClock = antiFogClock + dt
	if antiFogClock >= 0.12 then
		antiFogClock = 0
		enforceLighting()
	end
end)

local function initPlayer(p)
	e2Add(p); skeletonAdd(p); chSetup(p)
	-- Populate cache immediately if the character already exists.
	if p.Character then rebuildChar(p) end
end
for _, p in ipairs(Players:GetPlayers()) do initPlayer(p) end
keepConnection(Players.PlayerAdded:Connect(initPlayer))
keepConnection(Players.PlayerRemoving:Connect(function(p) e2Remove(p); skeletonRemove(p); chRemove(p); charCache[p] = nil; charCacheRetryAt[p] = nil end))

-- ===== UI =====
makeTab("Combat", {"Aimbot"})
makeTab("Visuals", {"2D", "Skeleton", "Chams&Lines", "Death ESP", "Resources", "Bots"})
makeTab("Camera")
makeTab("Misc")
makeTab("Settings")

local aS = makeSection("Aimbot", tabs["Combat"].pages["Aimbot"])
makeToggle(aS, "Enabled", false, function(v) Aimbot.enabled = v end)
makeSlider(aS, "FOV", 10, 800, 120, function(v) Aimbot.fov = v end)
makeDropdown(aS, "Target Part", {"Head","HumanoidRootPart","UpperTorso"}, "Head", function(v) Aimbot.part = v end)
makeToggle(aS, "Team Check", true, function(v) Aimbot.team = v end)
makeToggle(aS, "Wall Check", false, function(v) Aimbot.wall = v end)
makeToggle(aS, "Show FOV", true, function(v) Aimbot.showFov = v end)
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
local tagSection = makeSection("Player Nametags", tabs["Visuals"].pages["2D"])
makeToggle(tagSection, "Name", true, function(v) E2.tagName = v end)
makeToggle(tagSection, "HP", true, function(v) E2.tagHP = v end)
makeToggle(tagSection, "Distance", true, function(v) E2.tagDistance = v end)
makeToggle(v2, "Outline", true, function(v) E2.outline = v end)
makeToggle(v2, "Fill", false, function(v) E2.fill = v end)
makeDropdown(v2, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) E2.mode = v end)
makeColor(v2, "Custom Color", Color3.fromRGB(255,255,255), function(v) E2.custom = v end)
makeSlider(v2, "Line Thickness", 1, 6, 1, function(v) E2.thick = v end)
makeSlider(v2, "Corner Length", 0, 1, 0.25, function(v) E2.corner = v end)
makeSlider(v2, "Outline Thickness", 1, 8, 2, function(v) E2.outlineThick = v end)
makeSlider(v2, "Fill Transparency", 0, 1, 0.5, function(v) E2.fillAlpha = v end)
makeSlider(v2, "Max Distance", 200, 2500, 2500, function(v) E2.maxDist = v end)

local skSection = makeSection("Player Skeleton", tabs["Visuals"].pages["Skeleton"])
makeToggle(skSection, "Enabled", false, function(v) Skeleton.enabled = v end)
makeDropdown(skSection, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, "White", function(v) Skeleton.mode = v end)
makeColor(skSection, "Custom Color", Color3.fromRGB(255,255,255), function(v) Skeleton.custom = v end)
makeSlider(skSection, "Line Thickness", 1, 6, 1.5, function(v) Skeleton.thick = v end)
makeToggle(skSection, "Outline", true, function(v) Skeleton.outline = v end)
makeSlider(skSection, "Outline Thickness", 1, 8, 3, function(v) Skeleton.outlineThick = v end)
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
makeToggle(corpseSection, "DeathBackpack Chams", false, function(v)
    CorpseESP.chams = v
    if v then corpseInit() end
end)
makeToggle(corpseSection, "DeathBackpack Lines", false, function(v)
    CorpseESP.lines = v
    if v then corpseInit() end
end)
makeColor(corpseSection, "Corpse Fill Color", CorpseESP.fill, function(v) CorpseESP.fill = v end)
makeColor(corpseSection, "Corpse Outline Color", CorpseESP.outline, function(v) CorpseESP.outline = v end)
makeSlider(corpseSection, "Corpse Fill Transparency", 0, 1, CorpseESP.fillA, function(v) CorpseESP.fillA = v end)
makeColor(corpseSection, "Corpse Line Color", CorpseESP.lineColor, function(v) CorpseESP.lineColor = v end)
makeSlider(corpseSection, "Corpse Line Thickness", 1, 6, 1.5, function(v) CorpseESP.lineThick = v end)
makeSlider(corpseSection, "Corpse Max Distance", 25, 150, 150, function(v) CorpseESP.maxDist = v end)

local os = makeSection("Resources", tabs["Visuals"].pages["Resources"])
makeToggle(os, "Enabled", false, function(v)
	O.enabled = v
	if v then
		oreInitEvents()
		if #oList == 0 then oreScan() end
	else
		oreShutdownEvents()
	end
end)
makeToggle(os, "Sulfur Ore", true, function(v) O.sulfur = v; oreApplyVisibility() end)
makeToggle(os, "Metal Ore", true, function(v) O.metal = v; oreApplyVisibility() end)
makeToggle(os, "Stone", true, function(v) O.stone = v; oreApplyVisibility() end)
makeToggle(os, "Hemp", true, function(v) O.hemp = v; oreApplyVisibility() end)
makeToggle(os, "Show Lines", true, function(v) O.showLines = v; oreApplyVisibility() end)
makeColor(os, "Line Color", Color3.new(0,0,0), function(v) O.lineColor = v end)
makeSlider(os, "Line Thickness", 1, 6, 1, function(v) O.lineThick = v end)
makeSlider(os, "Icon Size", 8, 64, 24, function(v) O.iconSize = v end)
makeSlider(os, "Max Distance", 200, 2500, 2500, function(v) O.maxDist = v end)
makeButton(os, "Refresh Now", function() oreScan(); oreApplyVisibility() end)

local cameraSection = makeSection("Camera", tabs["Camera"].page)
makeToggle(cameraSection, "Noclip", false, function(v) setNoclip(v) end)
makeToggle(cameraSection, "FreeCam", false, function(v) setFreeCam(v) end)
makeSlider(cameraSection, "FreeCam Speed", 5, 120, 42, function(v) FreeCam.speed = v end)
makeSlider(cameraSection, "Look Sensitivity", 5, 60, 22, function(v) FreeCam.sensitivity = v / 100 end)

local mS = makeSection("Misc", tabs["Misc"].page)
makeToggle(mS, "No Grass & Shadows", false, function(v) Misc.noGrass = v; if v then noGrassAndShaders() end end)
makeToggle(mS, "Anti Fog", false, function(v) Misc.antiFog = v; if v then applyAntiFog() end end)
makeToggle(mS, "Fullbright", false, function(v) Misc.fullbright = v; if v then applyFullbright() end end)
makeToggle(mS, "Hide My Body", false, function(v) HideBody.enabled = v; cacheBodyParts(); setBodyTransparency(v and 1 or 0) end)
makeToggle(mS, "Stretch Screen", false, function(v) Stretch.enabled = v; if v then applyStretch() end end)

-- Fast Bullets UI
makeToggle(mS, "Fast Bullets", false, function(v) BulletPatch.enabled = v end)
makeDropdown(mS, "Bullet Speed", {"500","1000","3000","5000","10000"}, "3000", function(v)
    BulletPatch.speed = tonumber(v) or 3000
end)
-- /Fast Bullets UI


local ratioFrame = new("Frame", {Parent=mS, Size=UDim2.new(1,0,0,36), BackgroundColor3=C.elem, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,6)}, ratioFrame)
new("UIPadding", {PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12)}, ratioFrame)
new("TextLabel", {Parent=ratioFrame, Size=UDim2.new(0.6,-6,1,0), BackgroundTransparency=1, Text="Stretch Ratio", Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, TextXAlignment=Enum.TextXAlignment.Left})
local ratioBox = new("TextBox", {Parent=ratioFrame, Size=UDim2.new(0.4,-12,1,-10), Position=UDim2.new(0.6,6,0,5), BackgroundColor3=C.panel, Text=string.format("%.2f", Stretch.ratio), Font=Enum.Font.Gotham, TextSize=12, TextColor3=C.text, BorderSizePixel=0, ClearTextOnFocus=false})
new("UICorner", {CornerRadius=UDim.new(0,4)}, ratioBox)
new("UIStroke", {Color=C.stroke}, ratioBox)
ratioBox.FocusLost:Connect(function()
	local v = tonumber(ratioBox.Text)
	if v then setStretchRatio(v) end
	ratioBox.Text = string.format("%.2f", Stretch.ratio)
end)

local stS = makeSection("Menu", tabs["Settings"].page)
makeButton(stS, "Unload", function()
	if renderConn then renderConn:Disconnect() end
	for i = #lifetimeConnections, 1, -1 do
		local connection = lifetimeConnections[i]
		if connection then pcall(function() connection:Disconnect() end) end
		lifetimeConnections[i] = nil
	end
	if bushAddedConn then bushAddedConn:Disconnect() end
	if botAddedConn then botAddedConn:Disconnect() end
	if botRemovingConn then botRemovingConn:Disconnect() end
	oreShutdownEvents()
    corpseShutdown()
    setNoclip(false)
	oreScanGeneration = oreScanGeneration + 1
	oreClear()
	for pl in pairs(chHl) do chRemove(pl) end
	for pl in pairs(e2Draw) do e2Remove(pl) end
	for pl in pairs(skeletonDraw) do skeletonRemove(pl) end
	fovCircle:Remove()
	botFovCircle:Remove()
	for _, d in pairs(botDrawings) do
		pcall(function() d.Fill:Remove() end)
		for i=1,8 do pcall(function() d.Line[i]:Remove(); d.Outline[i]:Remove() end) end
		pcall(function() d.Tracer:Remove() end)
	end
	Gui:Destroy()
end)

selectTab("Visuals")







-- ===== TWKS WATERMARK V3 =====
-- Удаляем старые версии, если остались
for _, n in ipairs({"TWKS_Watermark", "TWKS_PlayerCounter"}) do
    local old = Gui:FindFirstChild(n)
    if old then old:Destroy() end
end

local function buildWatermarkV3()
    -- Общие данные для пинга и FPS
    local Stats = game:GetService("Stats")
    local pingItem = Stats.Network.ServerStatsItem["Data Ping"]
    local fps = 60
    local fpsClock = 0
    local fpsFrames = 0
    
    -- Подключаем подсчет FPS к рендер-циклу (независимо от основного чита)
    keepConnection(RunService.RenderStepped:Connect(function(dt)
        fpsClock = fpsClock + dt
        fpsFrames = fpsFrames + 1
        if fpsClock >= 0.5 then
            fps = math.floor(fpsFrames / fpsClock + 0.5)
            fpsClock = 0
            fpsFrames = 0
        end
    end))

    -- 1. ВЕРХНИЙ ВАТЕРМАРКС (Максимально вверх)
    local wm = Instance.new("Frame")
    wm.Name = "TWKS_Watermark"
    wm.Parent = Gui
    wm.AnchorPoint = Vector2.new(0.5, 0)
    wm.Position = UDim2.new(0.5, 0, 0, 4) -- 4 пикселя от самого верха
    wm.Size = UDim2.new(0, 290, 0, 28)
    wm.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    wm.BackgroundTransparency = 0.2
    wm.BorderSizePixel = 0
    wm.ZIndex = 1000

    local wmCorner = Instance.new("UICorner")
    wmCorner.CornerRadius = UDim.new(0, 6)
    wmCorner.Parent = wm

    local wmStroke = Instance.new("UIStroke")
    wmStroke.Color = Color3.fromRGB(40, 40, 40)
    wmStroke.Thickness = 1
    wmStroke.Parent = wm

    local wmLayout = Instance.new("UIListLayout")
    wmLayout.Parent = wm
    wmLayout.FillDirection = Enum.FillDirection.Horizontal
    wmLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    wmLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    wmLayout.Padding = UDim.new(0, 8)
    wmLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local icon = Instance.new("ImageLabel")
    icon.Parent = wm
    icon.LayoutOrder = 1
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.new(0, 16, 0, 16)
    icon.Image = LOGO or "rbxassetid://103534451144540"
    icon.ScaleType = Enum.ScaleType.Fit

    local title = Instance.new("TextLabel")
    title.Parent = wm
    title.LayoutOrder = 2
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(0, 45, 1, 0)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Text = "CLOUD"
    title.TextXAlignment = Enum.TextXAlignment.Left

    local sep1 = Instance.new("Frame")
    sep1.Parent = wm
    sep1.LayoutOrder = 3
    sep1.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    sep1.BorderSizePixel = 0
    sep1.Size = UDim2.new(0, 1, 0.6, 0)

    local pingLabel = Instance.new("TextLabel")
    pingLabel.Parent = wm
    pingLabel.LayoutOrder = 4
    pingLabel.BackgroundTransparency = 1
    pingLabel.Size = UDim2.new(0, 45, 1, 0)
    pingLabel.Font = Enum.Font.GothamSemibold
    pingLabel.TextSize = 11
    pingLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
    pingLabel.Text = "0ms"
    pingLabel.TextXAlignment = Enum.TextXAlignment.Center

    local sep2 = Instance.new("Frame")
    sep2.Parent = wm
    sep2.LayoutOrder = 5
    sep2.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    sep2.BorderSizePixel = 0
    sep2.Size = UDim2.new(0, 1, 0.6, 0)

    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Parent = wm
    fpsLabel.LayoutOrder = 6
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.Size = UDim2.new(0, 45, 1, 0)
    fpsLabel.Font = Enum.Font.GothamSemibold
    fpsLabel.TextSize = 11
    fpsLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
    fpsLabel.Text = "60 FPS"
    fpsLabel.TextXAlignment = Enum.TextXAlignment.Center

    -- 2. СЧЁТЧИК ИГРОКОВ (Чуть ниже, маленький)
    local pc = Instance.new("Frame")
    pc.Name = "TWKS_PlayerCounter"
    pc.Parent = Gui
    pc.AnchorPoint = Vector2.new(0.5, 0)
    pc.Position = UDim2.new(0.5, 0, 0, 38) -- Сразу под ватермарксом
    pc.Size = UDim2.new(0, 100, 0, 18)
    pc.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    pc.BackgroundTransparency = 0.3
    pc.BorderSizePixel = 0
    pc.ZIndex = 999

    local pcCorner = Instance.new("UICorner")
    pcCorner.CornerRadius = UDim.new(0, 4)
    pcCorner.Parent = pc

    local pcStroke = Instance.new("UIStroke")
    pcStroke.Color = Color3.fromRGB(40, 40, 40)
    pcStroke.Thickness = 1
    pcStroke.Parent = pc

    local pcLabel = Instance.new("TextLabel")
    pcLabel.Parent = pc
    pcLabel.BackgroundTransparency = 1
    pcLabel.Size = UDim2.new(1, 0, 1, 0)
    pcLabel.Font = Enum.Font.GothamSemibold
    pcLabel.TextSize = 10
    pcLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    pcLabel.Text = "Players: 0"

    -- 3. ЛОГИКА ОБНОВЛЕНИЯ
    local function updateLabels()
        -- Пинг
        local success, pingValue = pcall(function() return pingItem:GetValue() end)
        if success and pingValue then
            pingLabel.Text = tostring(math.floor(pingValue)) .. "ms"
            -- Красим пинг в зависимости от значения
            if pingValue < 60 then pingLabel.TextColor3 = Color3.fromRGB(100, 255, 100) -- Зеленый
            elseif pingValue < 120 then pingLabel.TextColor3 = Color3.fromRGB(255, 255, 100) -- Желтый
            else pingLabel.TextColor3 = Color3.fromRGB(255, 100, 100) end -- Красный
        else
            pingLabel.Text = "?ms"
            pingLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
        
        -- FPS
        fpsLabel.Text = tostring(fps) .. " FPS"
        
        -- Игроки (без LocalPlayer)
        local count = 0
        local lp = Players.LocalPlayer
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then count = count + 1 end
        end
        pcLabel.Text = "Players: " .. tostring(count)
    end

    -- Первичный вызов и цикл обновления
    updateLabels()
    task.spawn(function()
        while wm.Parent do
            task.wait(1) -- Обновляем раз в секунду
            if wm.Parent then
                pcall(updateLabels)
            end
        end
    end)
end

buildWatermarkV3()
-- ===== /TWKS WATERMARK V3 =====


-- ===== TWKS WATERMARK V3 =====
-- Удаляем старые версии, если остались
for _, n in ipairs({"TWKS_Watermark", "TWKS_PlayerCounter"}) do
    local old = Gui:FindFirstChild(n)
    if old then old:Destroy() end
end

local function buildWatermarkV3()
    -- Общие данные для пинга и FPS
    local Stats = game:GetService("Stats")
    local pingItem = Stats.Network.ServerStatsItem["Data Ping"]
    local fps = 60
    local fpsClock = 0
    local fpsFrames = 0
    
    -- Подключаем подсчет FPS к рендер-циклу (независимо от основного чита)
    keepConnection(RunService.RenderStepped:Connect(function(dt)
        fpsClock = fpsClock + dt
        fpsFrames = fpsFrames + 1
        if fpsClock >= 0.5 then
            fps = math.floor(fpsFrames / fpsClock + 0.5)
            fpsClock = 0
            fpsFrames = 0
        end
    end))

    -- 1. ВЕРХНИЙ ВАТЕРМАРКС (Максимально вверх)
    local wm = Instance.new("Frame")
    wm.Name = "TWKS_Watermark"
    wm.Parent = Gui
    wm.AnchorPoint = Vector2.new(0.5, 0)
    wm.Position = UDim2.new(0.5, 0, 0, 4) -- 4 пикселя от самого верха
    wm.Size = UDim2.new(0, 290, 0, 28)
    wm.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    wm.BackgroundTransparency = 0.2
    wm.BorderSizePixel = 0
    wm.ZIndex = 1000

    local wmCorner = Instance.new("UICorner")
    wmCorner.CornerRadius = UDim.new(0, 6)
    wmCorner.Parent = wm

    local wmStroke = Instance.new("UIStroke")
    wmStroke.Color = Color3.fromRGB(40, 40, 40)
    wmStroke.Thickness = 1
    wmStroke.Parent = wm

    local wmLayout = Instance.new("UIListLayout")
    wmLayout.Parent = wm
    wmLayout.FillDirection = Enum.FillDirection.Horizontal
    wmLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    wmLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    wmLayout.Padding = UDim.new(0, 8)
    wmLayout.SortOrder = Enum.SortOrder.LayoutOrder

    local icon = Instance.new("ImageLabel")
    icon.Parent = wm
    icon.LayoutOrder = 1
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.new(0, 16, 0, 16)
    icon.Image = LOGO or "rbxassetid://103534451144540"
    icon.ScaleType = Enum.ScaleType.Fit

    local title = Instance.new("TextLabel")
    title.Parent = wm
    title.LayoutOrder = 2
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(0, 45, 1, 0)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Text = "CLOUD"
    title.TextXAlignment = Enum.TextXAlignment.Left

    local sep1 = Instance.new("Frame")
    sep1.Parent = wm
    sep1.LayoutOrder = 3
    sep1.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    sep1.BorderSizePixel = 0
    sep1.Size = UDim2.new(0, 1, 0.6, 0)

    local pingLabel = Instance.new("TextLabel")
    pingLabel.Parent = wm
    pingLabel.LayoutOrder = 4
    pingLabel.BackgroundTransparency = 1
    pingLabel.Size = UDim2.new(0, 45, 1, 0)
    pingLabel.Font = Enum.Font.GothamSemibold
    pingLabel.TextSize = 11
    pingLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
    pingLabel.Text = "0ms"
    pingLabel.TextXAlignment = Enum.TextXAlignment.Center

    local sep2 = Instance.new("Frame")
    sep2.Parent = wm
    sep2.LayoutOrder = 5
    sep2.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    sep2.BorderSizePixel = 0
    sep2.Size = UDim2.new(0, 1, 0.6, 0)

    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Parent = wm
    fpsLabel.LayoutOrder = 6
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.Size = UDim2.new(0, 45, 1, 0)
    fpsLabel.Font = Enum.Font.GothamSemibold
    fpsLabel.TextSize = 11
    fpsLabel.TextColor3 = Color3.fromRGB(0, 200, 255)
    fpsLabel.Text = "60 FPS"
    fpsLabel.TextXAlignment = Enum.TextXAlignment.Center

    -- 2. СЧЁТЧИК ИГРОКОВ (Чуть ниже, маленький)
    local pc = Instance.new("Frame")
    pc.Name = "TWKS_PlayerCounter"
    pc.Parent = Gui
    pc.AnchorPoint = Vector2.new(0.5, 0)
    pc.Position = UDim2.new(0.5, 0, 0, 38) -- Сразу под ватермарксом
    pc.Size = UDim2.new(0, 100, 0, 18)
    pc.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    pc.BackgroundTransparency = 0.3
    pc.BorderSizePixel = 0
    pc.ZIndex = 999

    local pcCorner = Instance.new("UICorner")
    pcCorner.CornerRadius = UDim.new(0, 4)
    pcCorner.Parent = pc

    local pcStroke = Instance.new("UIStroke")
    pcStroke.Color = Color3.fromRGB(40, 40, 40)
    pcStroke.Thickness = 1
    pcStroke.Parent = pc

    local pcLabel = Instance.new("TextLabel")
    pcLabel.Parent = pc
    pcLabel.BackgroundTransparency = 1
    pcLabel.Size = UDim2.new(1, 0, 1, 0)
    pcLabel.Font = Enum.Font.GothamSemibold
    pcLabel.TextSize = 10
    pcLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    pcLabel.Text = "Players: 0"

    -- 3. ЛОГИКА ОБНОВЛЕНИЯ
    local function updateLabels()
        -- Пинг
        local success, pingValue = pcall(function() return pingItem:GetValue() end)
        if success and pingValue then
            pingLabel.Text = tostring(math.floor(pingValue)) .. "ms"
            -- Красим пинг в зависимости от значения
            if pingValue < 60 then pingLabel.TextColor3 = Color3.fromRGB(100, 255, 100) -- Зеленый
            elseif pingValue < 120 then pingLabel.TextColor3 = Color3.fromRGB(255, 255, 100) -- Желтый
            else pingLabel.TextColor3 = Color3.fromRGB(255, 100, 100) end -- Красный
        else
            pingLabel.Text = "?ms"
            pingLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
        
        -- FPS
        fpsLabel.Text = tostring(fps) .. " FPS"
        
        -- Игроки (без LocalPlayer)
        local count = 0
        local lp = Players.LocalPlayer
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp then count = count + 1 end
        end
        pcLabel.Text = "Players: " .. tostring(count)
    end

    -- Первичный вызов и цикл обновления
    updateLabels()
    task.spawn(function()
        while wm.Parent do
            task.wait(1) -- Обновляем раз в секунду
            if wm.Parent then
                pcall(updateLabels)
            end
        end
    end)
end

buildWatermarkV3()
-- ===== /TWKS WATERMARK V3 =====

local drag, dS, sP
TopBar.InputBegan:Connect(function(i)
	local t = i.UserInputType
	if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then drag = true; dS = i.Position; sP = Main.Position end
end)
keepConnection(UIS.InputChanged:Connect(function(i)
	if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dS
		Main.Position = UDim2.new(sP.X.Scale, sP.X.Offset + d.X, sP.Y.Scale, sP.Y.Offset + d.Y)
	end
end))
keepConnection(UIS.InputEnded:Connect(function(i)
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

keepConnection(UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then Main.Visible = not Main.Visible end
end))