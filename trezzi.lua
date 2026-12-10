-- ============================================================
-- TWKS Cloud — Full script. PART 1
-- ============================================================
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local Workspace    = game:GetService("Workspace")
local Lighting     = game:GetService("Lighting")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService  = game:GetService("HttpService")
local LP           = Players.LocalPlayer
local Camera       = Workspace.CurrentCamera
local lifetimeConnections = {}
local function keepConnection(connection)
    lifetimeConnections[#lifetimeConnections + 1] = connection
    return connection
end

-- BUSH OPTIMIZATION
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
task.spawn(function()
    local descendants = Workspace:GetDescendants()
    for i = 1, #descendants do
        local obj = descendants[i]
        if obj.Name == "Bush" then hideBushTree(obj) end
        if i % 500 == 0 then task.wait() end
    end
end)
local bushAddedConn = Workspace.DescendantAdded:Connect(function(obj)
    if obj.Name == "Bush" then hideBushTree(obj); return end
    local ancestor = obj.Parent
    while ancestor and ancestor ~= Workspace do
        if ancestor.Name == "Bush" then hideBushPart(obj); return end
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

-- HideBody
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
    if not ch then bodyParts = list; return end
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

-- Character cache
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

local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local isMobile = UIS.TouchEnabled
local LOGO = "rbxassetid://103534451144540"
-- ============================================================
-- TWKS Cloud — Full script. PART 2
-- ============================================================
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
            if noclipOriginal[part] == nil then noclipOriginal[part] = part.CanCollide end
            if part.CanCollide then part.CanCollide = false end
        end
    end
end

-- FreeCam
local FreeCam = {
    enabled = false, speed = 42, sensitivity = 0.22,
    position = Vector3.zero, yaw = 0, pitch = 0, held = {},
    savedType = nil, savedSubject = nil, savedCFrame = nil, savedFov = nil,
    touchLookId = nil, touchLookPos = nil,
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
    freeCamOverlay = new("Frame", {
        Parent = parentGui, Name = "FreeCamTouchControls",
        Size = UDim2.fromOffset(168, 150), Position = UDim2.new(1, -184, 1, -174),
        BackgroundTransparency = 1, Visible = true, ZIndex = 50,
    })
    local function holdButton(label, key, x, y)
        local b = new("TextButton", {
            Parent = freeCamOverlay, Size = UDim2.fromOffset(48, 42),
            Position = UDim2.fromOffset(x, y), BackgroundColor3 = Color3.fromRGB(10,10,10),
            BackgroundTransparency = 0.12, Text = label, TextColor3 = Color3.new(1,1,1),
            Font = Enum.Font.GothamBold, TextSize = 14, BorderSizePixel = 0,
            AutoButtonColor = false, ZIndex = 51,
        })
        new("UICorner", {CornerRadius = UDim.new(0, 9)}, b)
        new("UIStroke", {Color = Color3.new(1,1,1), Transparency = 0.25}, b)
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
keepConnection(UIS.InputChanged:Connect(function(input)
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
-- ============================================================
-- TWKS Cloud — Full script. PART 3
-- ============================================================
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
for _, prop in ipairs({"FogStart","FogEnd","Brightness","ClockTime","Ambient","OutdoorAmbient","GlobalShadows","EnvironmentDiffuseScale","EnvironmentSpecularScale"}) do
    keepConnection(Lighting:GetPropertyChangedSignal(prop):Connect(enforceLighting))
end
keepConnection(Lighting.DescendantAdded:Connect(function(obj)
    if obj:IsA("Atmosphere") then task.defer(enforceLighting) end
end))

local Stretch = {enabled=false, ratio=0.65}
local STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,0.65,0, 0,0,1)
local function applyStretch() STRETCH_CF = CFrame.new(0,0,0, 1,0,0, 0,Stretch.ratio,0, 0,0,1) end
local function setStretchRatio(r) Stretch.ratio = clampi(r, 0.2, 2.0); if Stretch.enabled then applyStretch() end end

-- Aimbot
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

-- Bot targeting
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
    if entry then entry.part = part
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
local botAddedConn = Workspace.DescendantAdded:Connect(function(obj)
    if BOT_NAMES[obj.Name] then botUpsertTarget(obj)
    else
        local ancestor = findScientistAncestor(obj)
        if ancestor then botUpsertTarget(ancestor) end
    end
end)
local botRemovingConn = Workspace.DescendantRemoving:Connect(function(obj)
    if BOT_NAMES[obj.Name] then botRemoveTarget(obj)
    else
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
-- ============================================================
-- TWKS Cloud — Full script. PART 4
-- ============================================================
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

-- 2D ESP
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

-- Skeleton ESP
local Skeleton = {enabled=false, mode="White", custom=Color3.fromRGB(255,255,255), thick=1.5, maxDist=2500, outline=true, outlineThick=3}
local SKELETON_DEFAULT_COLOR = Color3.fromRGB(255,255,255)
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

-- Chams / Lines
local Ch = {enabled=false, fill=Color3.fromRGB(30,30,30), outline=Color3.new(1,1,1), fillA=0.5, outlineA=0, maxDist=2500}
local Ln = {enabled=false, color=Color3.new(1,1,1), thick=1, maxDist=2500}
local chHl, chLn, chFill, chStroke = {}, {}, {}, {}
-- ============================================================
-- TWKS Cloud — Full script. PART 5
-- ============================================================
local CorpseESP = {
    chams = false, lines = false, maxDist = 150,
    fill = Color3.fromRGB(255, 170, 70), outline = Color3.fromRGB(255, 255, 255),
    fillA = 0.45, outlineA = 0,
    lineColor = Color3.fromRGB(255, 170, 70), lineThick = 1.5,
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
        if corpseEntries[obj] then corpseRemove(obj)
        else
            for model in pairs(corpseEntries) do
                if obj == model or obj:IsDescendantOf(model) then
                    task.defer(function()
                        if model.Parent then
                            local part = corpsePart(model)
                            if part then corpseEntries[model].Part = part else corpseRemove(model) end
                        else corpseRemove(model) end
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
    local bb = new("BillboardGui", {
        Name = "ChamsBB", Size = CHAMS_BB_SIZE, StudsOffset = Vector3.new(0, 2, 0),
        AlwaysOnTop = true, LightInfluence = 0,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Adornee = p.Character, Parent = parentGui, Enabled = false,
    })
    local il = new("ImageLabel", {
        Name = "ChamsFill", Parent = bb, Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 0, BackgroundColor3 = Ch.fill,
        Image = "", ImageTransparency = Ch.fillA, BorderSizePixel = 0,
    })
    local stroke = new("UIStroke", {Color = Ch.outline, Thickness = 1, Transparency = Ch.outlineA}, il)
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

-- Ore ESP
local O = {
    enabled=false, sulfur=true, metal=true, stone=true, hemp=true,
    fill=Color3.new(1,1,1), outline=Color3.new(0,0,0), fillA=0.5, outlineA=0,
    showLines=true, lineColor=Color3.new(0,0,0), lineThick=1,
    auto=true, interval=60, maxDist=2500, iconSize=24,
}
local ORE = {
    SulfurOre = {img = "rbxassetid://76773188904071", name="Sulfur", color=Color3.fromRGB(255,255,0)},
    MetalOre  = {img = "rbxassetid://100127831186818", name="Metal",  color=Color3.fromRGB(180,180,180)},
    StoneRock = {img = "rbxassetid://140074129710270", name="Stone",  color=Color3.fromRGB(150,150,150)},
    Hemp = {name="Hemp", text=true, color=Color3.fromRGB(80,220,110)},
}
local oCache = {}
local oList = {}
local oScanConn, oAddConn, oRemoveConn
-- ============================================================
-- TWKS Cloud — Full script. PART 6
-- ============================================================
local function oreMakeEntry(model, part, info)
    local l = Drawing.new("Line"); l.Visible=false; l.Transparency=1
    local bb = new("BillboardGui", {
        Name = "OreBB_" .. info.name, Size = UDim2.fromOffset(O.iconSize, O.iconSize),
        AlwaysOnTop = true, LightInfluence = 0, Adornee = part,
        Parent = parentGui, Enabled = false,
    })
    local visual
    if info.text then
        visual = new("TextLabel", {
            Name = "ResourceName", Parent = bb, Size = UDim2.fromScale(1,1),
            BackgroundTransparency = 1, Text = info.name,
            TextColor3 = info.color, TextStrokeColor3 = Color3.new(0,0,0),
            TextStrokeTransparency = 0, Font = Enum.Font.GothamBold, TextScaled = true,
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
        if model then
            task.defer(function() if model.Parent then oreAddModel(model) end end)
        end
    end)
    oRemoveConn = Workspace.DescendantRemoving:Connect(function(obj)
        if obj:IsA("Model") and oCache[obj] then oreRemoveModel(obj)
        else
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
        if not m.Parent or not e.Part.Parent then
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

-- Render loop
local renderFrame = 0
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
-- ============================================================
-- TWKS Cloud — Full script. PART 7
-- ============================================================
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
                    d.Tracer.From = Vector2.new(viewport.X * 0.5, viewport.Y)
                    d.Tracer.To = Vector2.new(anchor.X, anchor.Y)
                    d.Tracer.Color = botColor
                    d.Tracer.Thickness = BotESP.thick
                    d.Tracer.Visible = true
                else d.Tracer.Visible = false end
                local cf, size = botGetBounds(entry)
                local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
                local projected = 0
                if cf and size then
                    for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
                        local corner = cf:PointToWorldSpace(Vector3.new(size.X*x*0.5, size.Y*y*0.5, size.Z*z*0.5))
                        local screen = Camera:WorldToViewportPoint(corner)
                        if screen.Z > 0 then
                            projected = projected + 1
                            minX, minY = min(minX, screen.X), min(minY, screen.Y)
                            maxX, maxY = max(maxX, screen.X), max(maxY, screen.Y)
                        end
                    end end end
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
                        if BotESP.outline then
                            outline.From=line.From; outline.To=line.To
                            outline.Thickness=BotESP.outlineThick; outline.Visible=true
                        else outline.Visible=false end
                    end
                else botHideBox(d) end
            else botHideDrawing(d) end
        end
        botWasEnabled = true
    elseif botWasEnabled then
        botHideAll(); botWasEnabled = false
    end
-- ============================================================
-- TWKS Cloud — Full script. PART 8
-- ============================================================
    if E2.enabled then
        e2WasEnabled = true
        local color = (E2.mode == "Custom" and E2.custom) or CM[E2.mode] or Color3.new()
        for i = 1, #e2List do
            local d = e2List[i]
            local pl = d.Player
            local cache = charCache[pl]
            local cacheStale = not cache or cache.ch ~= pl.Character or not cache.hrp or not cache.hrp.Parent
                or not cache.hum or not cache.hum.Parent or not cache.head or not cache.head.Parent
            if cacheStale and os.clock() >= (charCacheRetryAt[pl] or 0) then
                rebuildChar(pl); cache = charCache[pl]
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
    if Skeleton.enabled and renderFrame % 2 == 0 then
        skeletonWasEnabled = true
        local skColor = SKELETON_DEFAULT_COLOR
        for pl, entry in pairs(skeletonDraw) do
            local cache = charCache[pl]
            local bodyIncomplete = cache and cache.ch == pl.Character and cache.body
                and not (cache.body.UpperTorso or cache.body.Torso)
            if (not cache or cache.ch ~= pl.Character or not cache.hrp or not cache.hrp.Parent or not cache.body or bodyIncomplete)
                and os.clock() >= (charCacheRetryAt[pl] or 0) then
                rebuildChar(pl); cache = charCache[pl]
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
-- ============================================================
-- TWKS Cloud — Full script. PART 9
-- ============================================================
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
    if CorpseESP.chams or CorpseESP.lines then
        local viewport = Camera.ViewportSize
        local lineFrom = Vector2.new(viewport.X * 0.5, viewport.Y)
        for i = #corpseList, 1, -1 do
            local entry = corpseList[i]
            local model = entry.Model
            if not model or not model.Parent then corpseRemove(model)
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
                        else line.Visible = false end
                    elseif line then line.Visible = false end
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
    if p.Character then rebuildChar(p) end
end
for _, p in ipairs(Players:GetPlayers()) do initPlayer(p) end
keepConnection(Players.PlayerAdded:Connect(initPlayer))
keepConnection(Players.PlayerRemoving:Connect(function(p) e2Remove(p); skeletonRemove(p); chRemove(p); charCache[p] = nil; charCacheRetryAt[p] = nil end))
-- ============================================================
-- TWKS Cloud — Full script. PART 10 (NEW UI START)
-- ============================================================
local Theme = {
    bg=Color3.fromRGB(0,0,0), panel=Color3.fromRGB(12,12,12), elem=Color3.fromRGB(20,20,20),
    hover=Color3.fromRGB(32,32,32), accent=Color3.fromRGB(240,240,240),
    text=Color3.fromRGB(255,255,255), dim=Color3.fromRGB(130,130,130), stroke=Color3.fromRGB(34,34,34),
}

local Gui = new("ScreenGui", {
    Name="CloudUI", ResetOnSpawn=false,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset=true, Parent=parentGui,
})
if syn and syn.protect_gui then syn.protect_gui(Gui) end

local vp = Camera.ViewportSize
local isSmall = isMobile or vp.X < 700
local W = isSmall and min(560, vp.X-16) or 620
local H = isSmall and min(460, vp.Y-16) or 420

local UISettings = {scale=1.0, transparency=0.0, animations=true, showButton=true}

-- Animations
local Anim = {}
local function tw(inst, ti, goal) if inst then local t=TweenService:Create(inst, ti, goal); t:Play(); return t end end
function Anim.openRoot(root)
    if not UISettings.animations then root.Visible=true; return end
    root.Visible = true
    root.BackgroundTransparency = 1
    root.Size = UDim2.fromOffset(W*0.96, H*0.96)
    tw(root, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = UISettings.transparency,
        Size = UDim2.fromOffset(W*UISettings.scale, H*UISettings.scale),
    })
end
function Anim.closeRoot(root)
    if not UISettings.animations then root.Visible=false; return end
    local t = TweenService:Create(root, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(W*UISettings.scale*0.96, H*UISettings.scale*0.96),
    })
    t.Completed:Connect(function() root.Visible=false end)
    t:Play()
end
function Anim.toggle(sw, knob, on)
    local dur = UISettings.animations and 0.14 or 0
    tw(knob, TweenInfo.new(dur), {
        Position = on and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8),
        BackgroundColor3 = on and Theme.bg or Theme.dim,
    })
    tw(sw, TweenInfo.new(dur), {BackgroundColor3 = on and Theme.accent or Theme.hover})
end
function Anim.fade(inst, prop, to, dur)
    if inst then tw(inst, TweenInfo.new(dur or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {[prop]=to}) end
end
function Anim.pulse(icon)
    if not icon or not UISettings.animations then return end
    local base = icon.Size
    tw(icon, TweenInfo.new(0.08), {Size=UDim2.fromScale(base.X.Scale*1.15, base.Y.Scale*1.15)})
    task.delay(0.08, function() tw(icon, TweenInfo.new(0.12), {Size=base}) end)
end

-- Components
local Components = {}
function Components.toggle(parent, text, default, cb)
    local state = default or false
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,44), BackgroundColor3=Theme.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,8)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,14), PaddingRight=UDim.new(0,14)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-56,1,0), BackgroundTransparency=1,
        Text=text, Font=Enum.Font.Gotham, TextSize=13, TextColor3=Theme.text, TextXAlignment=Enum.TextXAlignment.Left})
    local sw = new("Frame", {Parent=f, Size=UDim2.fromOffset(38,20), Position=UDim2.new(1,-38,0.5,-10),
        BackgroundColor3=state and Theme.accent or Theme.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0)}, sw)
    local knob = new("Frame", {Parent=sw, Size=UDim2.fromOffset(16,16),
        Position=state and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8),
        BackgroundColor3=state and Theme.bg or Theme.dim, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(1,0)}, knob)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local function apply(v, silent)
        state = v; Anim.toggle(sw, knob, v)
        if cb and not silent then pcall(cb, v) end
    end
    btn.MouseButton1Click:Connect(function() apply(not state) end)
    return {set=function(v) apply(v, true) end, get=function() return state end, frame=f}
end
function Components.slider(parent, text, mn, mx, default, cb)
    local range = mx - mn
    local val = default or mn
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,52), BackgroundColor3=Theme.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,8)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,14), PaddingRight=UDim.new(0,14),
        PaddingTop=UDim.new(0,8), PaddingBottom=UDim.new(0,8)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-56,0,16), BackgroundTransparency=1,
        Text=text, Font=Enum.Font.Gotham, TextSize=12, TextColor3=Theme.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,56,0,16), Position=UDim2.new(1,-56,0,0),
        BackgroundTransparency=1, Text=string.format("%.2f", val), Font=Enum.Font.Gotham, TextSize=11,
        TextColor3=Theme.dim, TextXAlignment=Enum.TextXAlignment.Right})
    local bar = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,5), Position=UDim2.new(0,0,0,34),
        BackgroundColor3=Theme.hover, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,3)}, bar)
    local fill = new("Frame", {Parent=bar, Size=UDim2.new((val-mn)/range,0,1,0), BackgroundColor3=Theme.accent, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,3)}, fill)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local drag = false
    local function set(v, silent)
        val = v; fill.Size = UDim2.new((v-mn)/range,0,1,0); vL.Text = string.format("%.2f", v)
        if cb and not silent then pcall(cb, val) end
    end
    local function upd(x)
        local rel = clampi((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        local nv = floor((mn + range*rel)*100 + 0.5)/100
        if nv ~= val then set(nv) end
    end
    btn.InputBegan:Connect(function(i)
        local t = i.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then drag=true; upd(i.Position.X) end
    end)
    keepConnection(UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
    end))
    keepConnection(UIS.InputEnded:Connect(function(i)
        local t = i.UserInputType
        if drag and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then drag=false end
    end))
    return {set=set, get=function() return val end}
end
-- ============================================================
-- TWKS Cloud — Full script. PART 11
-- ============================================================
function Components.button(parent, text, cb)
    local b = new("TextButton", {Parent=parent, Size=UDim2.new(1,0,0,38), BackgroundColor3=Theme.elem,
        Text=text, Font=Enum.Font.Gotham, TextSize=13, TextColor3=Theme.text, BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,8)}, b)
    b.MouseEnter:Connect(function() Anim.fade(b, "BackgroundColor3", Theme.hover, 0.12) end)
    b.MouseLeave:Connect(function() Anim.fade(b, "BackgroundColor3", Theme.elem, 0.12) end)
    b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return b
end
function Components.dropdown(parent, text, opts, default, cb)
    local cur = default or opts[1]; local expanded = false
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,40), BackgroundColor3=Theme.elem, BorderSizePixel=0, ClipsDescendants=true})
    new("UICorner", {CornerRadius=UDim.new(0,8)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,14), PaddingRight=UDim.new(0,14)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-110,0,40), BackgroundTransparency=1,
        Text=text, Font=Enum.Font.Gotham, TextSize=13, TextColor3=Theme.text, TextXAlignment=Enum.TextXAlignment.Left})
    local vL = new("TextLabel", {Parent=f, Size=UDim2.new(0,110,0,40), Position=UDim2.new(1,-110,0,0),
        BackgroundTransparency=1, Text=tostring(cur), Font=Enum.Font.Gotham, TextSize=12, TextColor3=Theme.dim,
        TextXAlignment=Enum.TextXAlignment.Right})
    local lst = new("Frame", {Parent=f, Size=UDim2.new(1,0,0,#opts*28), Position=UDim2.new(0,0,0,40),
        BackgroundColor3=Theme.elem, BorderSizePixel=0, Visible=false})
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder}, lst)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,0,40), BackgroundTransparency=1, Text=""})
    btn.MouseButton1Click:Connect(function()
        expanded = not expanded; lst.Visible = expanded
        f.Size = UDim2.new(1,0,0, expanded and (40 + #opts*28) or 40)
    end)
    for _, opt in ipairs(opts) do
        local ob = new("TextButton", {Parent=lst, Size=UDim2.new(1,0,0,28), BackgroundColor3=Theme.elem,
            Text=tostring(opt), Font=Enum.Font.Gotham, TextSize=12, TextColor3=Theme.text,
            BorderSizePixel=0, AutoButtonColor=false, TextXAlignment=Enum.TextXAlignment.Left})
        new("UIPadding", {PaddingLeft=UDim.new(0,14)}, ob)
        ob.MouseEnter:Connect(function() Anim.fade(ob, "BackgroundColor3", Theme.hover, 0.1) end)
        ob.MouseLeave:Connect(function() Anim.fade(ob, "BackgroundColor3", Theme.elem, 0.1) end)
        ob.MouseButton1Click:Connect(function()
            cur = opt; vL.Text = tostring(opt)
            expanded = false; lst.Visible = false; f.Size = UDim2.new(1,0,0,40)
            if cb then pcall(cb, opt) end
        end)
    end
    return {set=function(v) cur=v; vL.Text=tostring(v) end, get=function() return cur end}
end
function Components.color(parent, text, default, cb)
    local col = default or Color3.new(1,1,1)
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,40), BackgroundColor3=Theme.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,8)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,14), PaddingRight=UDim.new(0,14)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(1,-38,1,0), BackgroundTransparency=1,
        Text=text, Font=Enum.Font.Gotham, TextSize=13, TextColor3=Theme.text, TextXAlignment=Enum.TextXAlignment.Left})
    local box = new("Frame", {Parent=f, Size=UDim2.fromOffset(20,20), Position=UDim2.new(1,-20,0.5,-10),
        BackgroundColor3=col, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,5)}, box)
    new("UIStroke", {Color=Theme.stroke}, box)
    local btn = new("TextButton", {Parent=f, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""})
    local picking = false
    btn.MouseButton1Click:Connect(function()
        if picking then return end; picking = true
        local g = new("ScreenGui", {Parent=parentGui, ResetOnSpawn=false, DisplayOrder=10})
        local fr = new("Frame", {Parent=g, Size=UDim2.fromOffset(220,160), Position=UDim2.new(0.5,-110,0.5,-80),
            BackgroundColor3=Theme.panel, BorderSizePixel=0})
        new("UICorner", {CornerRadius=UDim.new(0,10)}, fr)
        new("UIStroke", {Color=Theme.stroke}, fr)
        new("TextLabel", {Parent=fr, Size=UDim2.new(1,0,0,28), BackgroundTransparency=1,
            Text="RGB", TextColor3=Theme.text, Font=Enum.Font.GothamBold, TextSize=13})
        local v = {r=col.R, g=col.G, b=col.B}
        for i, ch in ipairs({"r","g","b"}) do
            local tf = new("Frame", {Parent=fr, Size=UDim2.new(1,-20,0,30), Position=UDim2.new(0,10,0,30+i*30),
                BackgroundColor3=Theme.elem, BorderSizePixel=0})
            new("UICorner", {CornerRadius=UDim.new(0,6)}, tf)
            new("TextLabel", {Parent=tf, Size=UDim2.new(0,24,1,0), BackgroundTransparency=1,
                Text=ch:upper(), TextColor3=Theme.text, Font=Enum.Font.GothamBold, TextSize=12})
            local tb = new("TextBox", {Parent=tf, Size=UDim2.new(1,-28,1,0), Position=UDim2.new(0,28,0,0),
                BackgroundTransparency=1, Text=tostring(floor(v[ch]*255)), TextColor3=Theme.text,
                Font=Enum.Font.Gotham, TextSize=12, ClearTextOnFocus=false})
            tb.FocusLost:Connect(function()
                local n = tonumber(tb.Text) or 0
                v[ch] = clampi(n,0,255)/255
                box.BackgroundColor3 = Color3.new(v.r,v.g,v.b)
                if cb then pcall(cb, box.BackgroundColor3) end
            end)
        end
        local ob = new("TextButton", {Parent=fr, Size=UDim2.new(1,-20,0,30), Position=UDim2.new(0,10,1,-40),
            BackgroundColor3=Theme.accent, Text="OK", TextColor3=Theme.bg,
            Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, AutoButtonColor=false})
        new("UICorner", {CornerRadius=UDim.new(0,6)}, ob)
        ob.MouseButton1Click:Connect(function() g:Destroy(); picking=false end)
    end)
    return {set=function(v) box.BackgroundColor3=v end}
end
function Components.input(parent, text, default, cb)
    local f = new("Frame", {Parent=parent, Size=UDim2.new(1,0,0,40), BackgroundColor3=Theme.elem, BorderSizePixel=0})
    new("UICorner", {CornerRadius=UDim.new(0,8)}, f)
    new("UIPadding", {PaddingLeft=UDim.new(0,14), PaddingRight=UDim.new(0,14)}, f)
    new("TextLabel", {Parent=f, Size=UDim2.new(0.45,-8,1,0), BackgroundTransparency=1,
        Text=text, Font=Enum.Font.Gotham, TextSize=13, TextColor3=Theme.text, TextXAlignment=Enum.TextXAlignment.Left})
    local tb = new("TextBox", {Parent=f, Size=UDim2.new(0.55,-8,1,-10), Position=UDim2.new(0.45,8,0,5),
        BackgroundColor3=Theme.panel, Text=tostring(default or ""), Font=Enum.Font.Gotham, TextSize=12,
        TextColor3=Theme.text, BorderSizePixel=0, ClearTextOnFocus=false, PlaceholderText="..."})
    new("UICorner", {CornerRadius=UDim.new(0,6)}, tb)
    new("UIStroke", {Color=Theme.stroke}, tb)
    tb.FocusLost:Connect(function() if cb then pcall(cb, tb.Text) end end)
    return {set=function(v) tb.Text=tostring(v) end, get=function() return tb.Text end}
end
-- ============================================================
-- TWKS Cloud — Full script. PART 12
-- ============================================================
local Main = new("Frame", {
    Parent=Gui, Size=UDim2.fromOffset(W, H), Position=UDim2.new(0.5,0,0.5,0),
    AnchorPoint=Vector2.new(0.5,0.5), BackgroundColor3=Theme.bg,
    BorderSizePixel=0, ClipsDescendants=true, Visible=false,
})
new("UICorner", {CornerRadius=UDim.new(0,14)}, Main)
new("UIStroke", {Color=Theme.stroke, Thickness=1}, Main)

local TopBar = new("Frame", {Parent=Main, Size=UDim2.new(1,0,0,52), BackgroundColor3=Theme.bg, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,14)}, TopBar)
new("Frame", {Parent=TopBar, Size=UDim2.new(1,0,0,14), Position=UDim2.new(0,0,1,-14), BackgroundColor3=Theme.bg, BorderSizePixel=0})
new("Frame", {Parent=TopBar, Size=UDim2.new(1,-24,0,1), Position=UDim2.new(0,12,1,-1), BackgroundColor3=Theme.stroke, BorderSizePixel=0})
new("ImageLabel", {Parent=TopBar, Size=UDim2.fromOffset(30,30), Position=UDim2.new(0,14,0.5,-15),
    BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
new("TextLabel", {Parent=TopBar, BackgroundTransparency=1, Position=UDim2.new(0,54,0,0),
    Size=UDim2.new(0,220,1,0), Font=Enum.Font.GothamBold, Text="CLOUD",
    TextColor3=Theme.text, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left})
local CloseBtn = new("TextButton", {Parent=TopBar, Size=UDim2.fromOffset(44,44),
    Position=UDim2.new(1,-48,0.5,-22), BackgroundColor3=Theme.bg, Text="×",
    TextColor3=Theme.dim, Font=Enum.Font.Gotham, TextSize=24, BorderSizePixel=0, AutoButtonColor=false})
CloseBtn.MouseEnter:Connect(function() Anim.fade(CloseBtn, "TextColor3", Theme.text, 0.12) end)
CloseBtn.MouseLeave:Connect(function() Anim.fade(CloseBtn, "TextColor3", Theme.dim, 0.12) end)

local Body = new("Frame", {Parent=Main, Size=UDim2.new(1,0,1,-52), Position=UDim2.new(0,0,0,52), BackgroundTransparency=1, BorderSizePixel=0})
local sidebarW = isMobile and 118 or 156
local Sidebar = new("Frame", {Parent=Body, Size=UDim2.new(0,sidebarW,1,0), BackgroundColor3=Theme.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,12)}, Sidebar)
new("UIPadding", {PaddingTop=UDim.new(0,10), PaddingBottom=UDim.new(0,10), PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10)}, Sidebar)
local SideList = new("Frame", {Parent=Sidebar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1})
new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, SideList)
local Right = new("Frame", {Parent=Body, Size=UDim2.new(1,-(sidebarW+16),1,-16),
    Position=UDim2.new(0,sidebarW+8,0,8), BackgroundTransparency=1, BorderSizePixel=0})
local SubBar = new("Frame", {Parent=Right, Size=UDim2.new(1,0,0,34), BackgroundColor3=Theme.panel, BorderSizePixel=0})
new("UICorner", {CornerRadius=UDim.new(0,8)}, SubBar)
new("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4),
    VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, SubBar)
new("UIPadding", {PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,4), PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4)}, SubBar)
local PageHost = new("Frame", {Parent=Right, Size=UDim2.new(1,0,1,-42), Position=UDim2.new(0,0,0,42), BackgroundTransparency=1, BorderSizePixel=0})

-- Navigation
local tabs = {}
local activeTab, activeSub
local function setSubVisible(tabName, subName)
    local t = tabs[tabName]; if not t then return end
    for n, p in pairs(t.pages) do p.Visible = (n == subName) end
    for n, b in pairs(t.subBtns) do
        local on = (n == subName)
        Anim.fade(b, "BackgroundColor3", on and Theme.hover or Theme.panel, 0.12)
        Anim.fade(b, "TextColor3", on and Theme.text or Theme.dim, 0.12)
    end
    activeSub = subName
end
local function selectTab(name)
    activeTab = name
    for n, t in pairs(tabs) do
        local on = (n == name)
        Anim.fade(t.btn, "BackgroundColor3", on and Theme.hover or Theme.panel, 0.14)
        Anim.fade(t.btn, "TextColor3", on and Theme.text or Theme.dim, 0.14)
        t.page.Visible = on
        if on and t.subHolder then t.subHolder.Visible = #t.subList > 0 end
        if on and t.icon then Anim.pulse(t.icon) end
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
local function makeTab(name, icon, subs)
    local btn = new("TextButton", {Parent=SideList, Size=UDim2.new(1,0,0,38),
        BackgroundColor3=Theme.panel, Text="", BorderSizePixel=0, AutoButtonColor=false})
    new("UICorner", {CornerRadius=UDim.new(0,8)}, btn)
    new("UIPadding", {PaddingLeft=UDim.new(0,10)}, btn)
    local img = new("ImageLabel", {Parent=btn, Size=UDim2.fromOffset(16,16),
        Position=UDim2.new(0,2,0.5,-8), BackgroundTransparency=1,
        Image=icon, ImageColor3=Theme.dim, ScaleType=Enum.ScaleType.Fit})
    local lbl = new("TextLabel", {Parent=btn, Size=UDim2.new(1,-30,1,0), Position=UDim2.new(0,26,0,0),
        BackgroundTransparency=1, Text=name, Font=Enum.Font.Gotham, TextSize=13,
        TextColor3=Theme.dim, TextXAlignment=Enum.TextXAlignment.Left})
    local page = new("Frame", {Parent=PageHost, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
    local tab = {btn=btn, page=page, pages={}, subBtns={}, subList={}, subHolder=nil, icon=img, label=lbl}
    if subs and #subs > 0 then
        local holder = new("Frame", {Parent=SubBar, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Visible=false})
        new("UIListLayout", {FillDirection=Enum.FillDirection.Horizontal, Padding=UDim.new(0,4),
            VerticalAlignment=Enum.VerticalAlignment.Center, SortOrder=Enum.SortOrder.LayoutOrder}, holder)
        tab.subHolder = holder
        for _, sn in ipairs(subs) do
            local sb = new("TextButton", {Parent=holder, Size=UDim2.new(0,88,1,0), BackgroundColor3=Theme.panel,
                Text=sn, Font=Enum.Font.Gotham, TextSize=12, TextColor3=Theme.dim, BorderSizePixel=0, AutoButtonColor=false})
            new("UICorner", {CornerRadius=UDim.new(0,6)}, sb)
            local p = new("ScrollingFrame", {Parent=page, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1,
                BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=Theme.stroke,
                CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.Y,
                ScrollingDirection=Enum.ScrollingDirection.Y})
            new("UIListLayout", {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder}, p)
            new("UIPadding", {PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10),
                PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,10)}, p)
            p.Visible = false
            tab.pages[sn] = p; tab.subBtns[sn] = sb; tab.subList[#tab.subList+1] = sn
            sb.MouseButton1Click:Connect(function() setSubVisible(name, sn) end)
        end
    end
    tabs[name] = tab
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return tab
end
-- ============================================================
-- TWKS Cloud — Full script. PART 13
-- ============================================================
local function getPage()
    local t = tabs[activeTab]; if not t then return nil end
    if #t.subList > 0 then return t.pages[activeSub] end
    return t.page
end
local function makeSection(title, pp)
    local h = new("Frame", {Parent=pp or getPage(), Size=UDim2.new(1,0,0,0),
        BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y})
    new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, h)
    new("TextLabel", {Parent=h, Size=UDim2.new(1,0,0,20), BackgroundTransparency=1,
        Text=title, Font=Enum.Font.GothamBold, TextSize=12, TextColor3=Theme.text,
        TextXAlignment=Enum.TextXAlignment.Left})
    return h
end

-- Settings Manager
local SettingsManager = {}
local defaultUISettings = {scale=1.0, transparency=0.0, animations=true, showButton=true}
function SettingsManager.apply()
    local s = UISettings
    if Main.Visible then
        Main.Size = UDim2.fromOffset(W*s.scale, H*s.scale)
        Main.BackgroundTransparency = s.transparency
    end
    FloatingBtn.Visible = s.showButton
end
function SettingsManager.set(k, v) UISettings[k]=v; SettingsManager.apply() end
function SettingsManager.reset()
    for k, v in pairs(defaultUISettings) do UISettings[k]=v end
    SettingsManager.apply()
end

-- Floating button
local FloatingBtn = new("TextButton", {
    Parent=Gui, Size=UDim2.fromOffset(52,52), Position=UDim2.new(0,16,0,16),
    BackgroundColor3=Theme.bg, Text="", BorderSizePixel=0, AutoButtonColor=false, Visible=true,
})
new("UICorner", {CornerRadius=UDim.new(1,0)}, FloatingBtn)
new("UIStroke", {Color=Theme.stroke}, FloatingBtn)
new("ImageLabel", {Parent=FloatingBtn, Size=UDim2.new(0.7,0,0.7,0), Position=UDim2.new(0.5,0,0.5,0),
    AnchorPoint=Vector2.new(0.5,0.5), BackgroundTransparency=1, Image=LOGO, ScaleType=Enum.ScaleType.Fit})
do
    local dragging, dragStart, startPos, moved
    FloatingBtn.InputBegan:Connect(function(i)
        local t = i.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            dragging=true; dragStart=i.Position; startPos=FloatingBtn.Position; moved=false
        end
    end)
    keepConnection(UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - dragStart
            if d.Magnitude > 4 then moved = true end
            FloatingBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
        end
    end))
    keepConnection(UIS.InputEnded:Connect(function(i)
        local t = i.UserInputType
        if dragging and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then
            dragging = false
            if not moved then
                if Main.Visible then Anim.closeRoot(Main) else Anim.openRoot(Main) end
            end
        end
    end))
end

-- Window drag
do
    local dragging, dragStart, startPos
    TopBar.InputBegan:Connect(function(i)
        local t = i.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
            dragging=true; dragStart=i.Position; startPos=Main.Position
        end
    end)
    keepConnection(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
        end
    end))
    keepConnection(UIS.InputEnded:Connect(function(i)
        local t = i.UserInputType
        if dragging and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then dragging=false end
    end))
end
CloseBtn.MouseButton1Click:Connect(function() Anim.closeRoot(Main) end)

-- Config Manager
local ConfigManager = {}
local CONFIG_DIR = "TWKS_Configs"
local function ensureFolder()
    if not (writefile and isfolder and makefolder) then return false end
    pcall(function() if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end end)
    return true
end
local function c3(t) if t and t[1] then return Color3.new(t[1],t[2],t[3]) end end
local function snapshot()
    return {
        Aimbot={enabled=Aimbot.enabled, fov=Aimbot.fov, part=Aimbot.part, team=Aimbot.team, wall=Aimbot.wall,
                showFov=Aimbot.showFov, color={Aimbot.color.R,Aimbot.color.G,Aimbot.color.B},
                alpha=Aimbot.alpha, thick=Aimbot.thick},
        BotAim={enabled=BotAim.enabled, maxDist=BotAim.maxDist, fov=BotAim.fov, showFov=BotAim.showFov, wall=BotAim.wall},
        E2={enabled=E2.enabled, showBox=E2.showBox, mode=E2.mode, custom={E2.custom.R,E2.custom.G,E2.custom.B},
            thick=E2.thick, outline=E2.outline, outlineThick=E2.outlineThick, fill=E2.fill, fillAlpha=E2.fillAlpha,
            corner=E2.corner, maxDist=E2.maxDist, tagName=E2.tagName, tagHP=E2.tagHP, tagDistance=E2.tagDistance},
        Skeleton={enabled=Skeleton.enabled, mode=Skeleton.mode, custom={Skeleton.custom.R,Skeleton.custom.G,Skeleton.custom.B},
                  thick=Skeleton.thick, maxDist=Skeleton.maxDist, outline=Skeleton.outline, outlineThick=Skeleton.outlineThick},
        Ch={enabled=Ch.enabled, fill={Ch.fill.R,Ch.fill.G,Ch.fill.B}, outline={Ch.outline.R,Ch.outline.G,Ch.outline.B},
            fillA=Ch.fillA, outlineA=Ch.outlineA, maxDist=Ch.maxDist},
        Ln={enabled=Ln.enabled, color={Ln.color.R,Ln.color.G,Ln.color.B}, thick=Ln.thick, maxDist=Ln.maxDist},
        Corpse={chams=CorpseESP.chams, lines=CorpseESP.lines, maxDist=CorpseESP.maxDist,
                fill={CorpseESP.fill.R,CorpseESP.fill.G,CorpseESP.fill.B},
                outline={CorpseESP.outline.R,CorpseESP.outline.G,CorpseESP.outline.B},
                fillA=CorpseESP.fillA, outlineA=CorpseESP.outlineA,
                lineColor={CorpseESP.lineColor.R,CorpseESP.lineColor.G,CorpseESP.lineColor.B},
                lineThick=CorpseESP.lineThick},
        O={enabled=O.enabled, sulfur=O.sulfur, metal=O.metal, stone=O.stone, hemp=O.hemp,
           showLines=O.showLines, lineColor={O.lineColor.R,O.lineColor.G,O.lineColor.B},
           lineThick=O.lineThick, maxDist=O.maxDist, iconSize=O.iconSize},
        BotESP={enabled=BotESP.enabled, maxDist=BotESP.maxDist, mode=BotESP.mode,
                custom={BotESP.custom.R,BotESP.custom.G,BotESP.custom.B}, thick=BotESP.thick,
                outline=BotESP.outline, outlineThick=BotESP.outlineThick, fill=BotESP.fill,
                fillAlpha=BotESP.fillAlpha, corner=BotESP.corner, lines=BotESP.lines},
        FreeCam={speed=FreeCam.speed, sensitivity=FreeCam.sensitivity},
        Noclip={enabled=Noclip.enabled},
        Misc={noGrass=Misc.noGrass, antiFog=Misc.antiFog, fullbright=Misc.fullbright},
        Stretch={enabled=Stretch.enabled, ratio=Stretch.ratio},
        HideBody={enabled=HideBody.enabled},
    }
end
-- ============================================================
-- TWKS Cloud — Full script. PART 14
-- ============================================================
local function applySnapshot(s)
    if not s then return end
    if s.Aimbot then for k,v in pairs(s.Aimbot) do if k=="color" then Aimbot.color=c3(v) else Aimbot[k]=v end end end
    if s.BotAim then for k,v in pairs(s.BotAim) do BotAim[k]=v end end
    if s.E2 then for k,v in pairs(s.E2) do if k=="custom" then E2.custom=c3(v) else E2[k]=v end end end
    if s.Skeleton then for k,v in pairs(s.Skeleton) do if k=="custom" then Skeleton.custom=c3(v) else Skeleton[k]=v end end end
    if s.Ch then for k,v in pairs(s.Ch) do if k=="fill" or k=="outline" then Ch[k]=c3(v) else Ch[k]=v end end end
    if s.Ln then for k,v in pairs(s.Ln) do if k=="color" then Ln.color=c3(v) else Ln[k]=v end end end
    if s.Corpse then
        for k,v in pairs(s.Corpse) do
            if k=="fill" or k=="outline" or k=="lineColor" then CorpseESP[k]=c3(v) else CorpseESP[k]=v end
        end
        if CorpseESP.chams or CorpseESP.lines then corpseInit() end
    end
    if s.O then
        for k,v in pairs(s.O) do if k=="lineColor" then O.lineColor=c3(v) else O[k]=v end end
        if O.enabled then oreInitEvents(); oreScan() end
        oreApplyVisibility()
    end
    if s.BotESP then for k,v in pairs(s.BotESP) do if k=="custom" then BotESP.custom=c3(v) else BotESP[k]=v end end end
    if s.FreeCam then FreeCam.speed=s.FreeCam.speed or FreeCam.speed; FreeCam.sensitivity=s.FreeCam.sensitivity or FreeCam.sensitivity end
    if s.Noclip then setNoclip(s.Noclip.enabled) end
    if s.Misc then
        Misc.noGrass=s.Misc.noGrass; Misc.antiFog=s.Misc.antiFog; Misc.fullbright=s.Misc.fullbright
        if Misc.noGrass then noGrassAndShaders() end
        if Misc.antiFog then applyAntiFog() end
        if Misc.fullbright then applyFullbright() end
    end
    if s.Stretch then Stretch.enabled=s.Stretch.enabled; Stretch.ratio=s.Stretch.ratio or Stretch.ratio; if Stretch.enabled then applyStretch() end end
    if s.HideBody then HideBody.enabled=s.HideBody.enabled; if HideBody.enabled then cacheBodyParts(); setBodyTransparency(1) end end
end
function ConfigManager.save(name)
    if not ensureFolder() then return false, "no writefile" end
    if not name or name=="" then return false, "empty name" end
    local ok, json = pcall(function() return HttpService:JSONEncode(snapshot()) end)
    if not ok then return false, "encode fail" end
    local ok2 = pcall(writefile, CONFIG_DIR.."/"..name..".json", json)
    if not ok2 then return false, "write fail" end
    return true
end
function ConfigManager.load(name)
    if not (readfile and isfile) then return false, "no readfile" end
    local path = CONFIG_DIR.."/"..name..".json"
    if not isfile(path) then return false, "no file" end
    local ok, data = pcall(readfile, path)
    if not ok then return false, "read fail" end
    local ok2, s = pcall(function() return HttpService:JSONDecode(data) end)
    if not ok2 then return false, "decode fail" end
    local ok3 = pcall(applySnapshot, s)
    if not ok3 then return false, "apply fail" end
    return true
end
function ConfigManager.delete(name)
    if not (delfile and isfolder and ensureFolder()) then return false, "no delfile" end
    local path = CONFIG_DIR.."/"..name..".json"
    if not (isfile and isfile(path)) then return false, "no file" end
    local ok = pcall(delfile, path)
    if not ok then return false, "delete fail" end
    return true
end
function ConfigManager.list()
    if not (listfiles and isfolder and ensureFolder()) then return {} end
    local ok, files = pcall(listfiles, CONFIG_DIR)
    if not ok or not files then return {} end
    local names = {}
    for _, p in ipairs(files) do
        local n = p:match("([^/\\]+)%.json$")
        if n then names[#names+1] = n end
    end
    return names
end

-- Build tabs
makeTab("Main",     "rbxassetid://10734950309", nil)
makeTab("Visuals",  "rbxassetid://10734949963", {"2D","Skeleton","Chams&Lines","Death ESP","Resources","Bots"})
makeTab("Player",   "rbxassetid://10734949035", nil)
makeTab("Movement", "rbxassetid://10734947789", nil)
makeTab("Misc",     "rbxassetid://10734946987", nil)
makeTab("Configs",  "rbxassetid://10734946079", nil)
makeTab("Settings", "rbxassetid://10734945725", nil)
-- ============================================================
-- TWKS Cloud — Full script. PART 15
-- ============================================================
-- Main tab
do
    local p = tabs["Main"].page
    local s = makeSection("Combat", p)
    Components.toggle(s, "Aimbot Enabled", Aimbot.enabled, function(v) Aimbot.enabled=v end)
    Components.slider(s, "Aimbot FOV", 10, 800, Aimbot.fov, function(v) Aimbot.fov=v end)
    Components.dropdown(s, "Target Part", {"Head","HumanoidRootPart","UpperTorso"}, Aimbot.part, function(v) Aimbot.part=v end)
    Components.toggle(s, "Team Check", Aimbot.team, function(v) Aimbot.team=v end)
    Components.toggle(s, "Wall Check", Aimbot.wall, function(v) Aimbot.wall=v end)
    Components.toggle(s, "Show FOV", Aimbot.showFov, function(v) Aimbot.showFov=v end)
    Components.color(s, "FOV Color", Aimbot.color, function(v) Aimbot.color=v end)
    Components.slider(s, "FOV Transparency", 0, 1, Aimbot.alpha, function(v) Aimbot.alpha=v end)
    Components.slider(s, "FOV Thickness", 1, 6, Aimbot.thick, function(v) Aimbot.thick=v end)
    local s2 = makeSection("Bot Aimbot", p)
    Components.toggle(s2, "Enabled", BotAim.enabled, function(v) BotAim.enabled=v end)
    Components.slider(s2, "Max Distance", 200, 1000, BotAim.maxDist, function(v) BotAim.maxDist=v end)
    Components.slider(s2, "FOV", 10, 800, BotAim.fov, function(v) BotAim.fov=v end)
    Components.toggle(s2, "Show FOV", BotAim.showFov, function(v) BotAim.showFov=v end)
    Components.toggle(s2, "Wall Check", BotAim.wall, function(v) BotAim.wall=v end)
    local s3 = makeSection("Quick Access", p)
    Components.toggle(s3, "2D ESP", E2.enabled, function(v) E2.enabled=v end)
    Components.toggle(s3, "Skeleton", Skeleton.enabled, function(v) Skeleton.enabled=v end)
    Components.toggle(s3, "Chams", Ch.enabled, function(v) Ch.enabled=v end)
    Components.toggle(s3, "Ore ESP", O.enabled, function(v)
        O.enabled=v
        if v then oreInitEvents(); if #oList==0 then oreScan() end else oreShutdownEvents() end
    end)
end

-- Visuals / 2D
do
    local p = tabs["Visuals"].pages["2D"]
    local s = makeSection("2D ESP", p)
    Components.toggle(s, "Enabled", E2.enabled, function(v) E2.enabled=v end)
    Components.toggle(s, "Show Box", E2.showBox, function(v) E2.showBox=v end)
    Components.toggle(s, "Outline", E2.outline, function(v) E2.outline=v end)
    Components.toggle(s, "Fill", E2.fill, function(v) E2.fill=v end)
    Components.dropdown(s, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, E2.mode, function(v) E2.mode=v end)
    Components.color(s, "Custom Color", E2.custom, function(v) E2.custom=v end)
    Components.slider(s, "Line Thickness", 1, 6, E2.thick, function(v) E2.thick=v end)
    Components.slider(s, "Corner Length", 0, 1, E2.corner, function(v) E2.corner=v end)
    Components.slider(s, "Outline Thickness", 1, 8, E2.outlineThick, function(v) E2.outlineThick=v end)
    Components.slider(s, "Fill Transparency", 0, 1, E2.fillAlpha, function(v) E2.fillAlpha=v end)
    Components.slider(s, "Max Distance", 200, 2500, E2.maxDist, function(v) E2.maxDist=v end)
    local tagS = makeSection("Nametags", p)
    Components.toggle(tagS, "Name", E2.tagName, function(v) E2.tagName=v end)
    Components.toggle(tagS, "HP", E2.tagHP, function(v) E2.tagHP=v end)
    Components.toggle(tagS, "Distance", E2.tagDistance, function(v) E2.tagDistance=v end)
end

-- Visuals / Skeleton
do
    local p = tabs["Visuals"].pages["Skeleton"]
    local s = makeSection("Player Skeleton", p)
    Components.toggle(s, "Enabled", Skeleton.enabled, function(v) Skeleton.enabled=v end)
    Components.dropdown(s, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, Skeleton.mode, function(v) Skeleton.mode=v end)
    Components.color(s, "Custom Color", Skeleton.custom, function(v) Skeleton.custom=v end)
    Components.slider(s, "Line Thickness", 1, 6, Skeleton.thick, function(v) Skeleton.thick=v end)
    Components.toggle(s, "Outline", Skeleton.outline, function(v) Skeleton.outline=v end)
    Components.slider(s, "Outline Thickness", 1, 8, Skeleton.outlineThick, function(v) Skeleton.outlineThick=v end)
    Components.slider(s, "Max Distance", 200, 2500, Skeleton.maxDist, function(v) Skeleton.maxDist=v end)
end
-- ============================================================
-- TWKS Cloud — Full script. PART 16
-- ============================================================
-- Visuals / Chams&Lines
do
    local p = tabs["Visuals"].pages["Chams&Lines"]
    local cs = makeSection("Player Chams", p)
    Components.toggle(cs, "Enabled", Ch.enabled, function(v) Ch.enabled=v end)
    Components.color(cs, "Fill Color", Ch.fill, function(v) Ch.fill=v end)
    Components.color(cs, "Outline Color", Ch.outline, function(v) Ch.outline=v end)
    Components.slider(cs, "Fill Transparency", 0, 1, Ch.fillA, function(v) Ch.fillA=v end)
    Components.slider(cs, "Outline Transparency", 0, 1, Ch.outlineA, function(v) Ch.outlineA=v end)
    Components.slider(cs, "Max Distance", 200, 2500, Ch.maxDist, function(v) Ch.maxDist=v end)
    local ls = makeSection("Player ESP Lines", p)
    Components.toggle(ls, "Enabled", Ln.enabled, function(v) Ln.enabled=v end)
    Components.color(ls, "Line Color", Ln.color, function(v) Ln.color=v end)
    Components.slider(ls, "Line Thickness", 1, 6, Ln.thick, function(v) Ln.thick=v end)
    Components.slider(ls, "Max Distance", 200, 2500, Ln.maxDist, function(v) Ln.maxDist=v end)
end

-- Visuals / Death ESP
do
    local p = tabs["Visuals"].pages["Death ESP"]
    local s = makeSection("DeathBackpack ESP", p)
    Components.toggle(s, "Chams", CorpseESP.chams, function(v) CorpseESP.chams=v; if v then corpseInit() end end)
    Components.toggle(s, "Lines", CorpseESP.lines, function(v) CorpseESP.lines=v; if v then corpseInit() end end)
    Components.color(s, "Fill Color", CorpseESP.fill, function(v) CorpseESP.fill=v end)
    Components.color(s, "Outline Color", CorpseESP.outline, function(v) CorpseESP.outline=v end)
    Components.slider(s, "Fill Transparency", 0, 1, CorpseESP.fillA, function(v) CorpseESP.fillA=v end)
    Components.color(s, "Line Color", CorpseESP.lineColor, function(v) CorpseESP.lineColor=v end)
    Components.slider(s, "Line Thickness", 1, 6, CorpseESP.lineThick, function(v) CorpseESP.lineThick=v end)
    Components.slider(s, "Max Distance", 25, 150, CorpseESP.maxDist, function(v) CorpseESP.maxDist=v end)
end

-- Visuals / Resources
do
    local p = tabs["Visuals"].pages["Resources"]
    local s = makeSection("Resources", p)
    Components.toggle(s, "Enabled", O.enabled, function(v)
        O.enabled=v
        if v then oreInitEvents(); if #oList==0 then oreScan() end else oreShutdownEvents() end
    end)
    Components.toggle(s, "Sulfur Ore", O.sulfur, function(v) O.sulfur=v; oreApplyVisibility() end)
    Components.toggle(s, "Metal Ore", O.metal, function(v) O.metal=v; oreApplyVisibility() end)
    Components.toggle(s, "Stone", O.stone, function(v) O.stone=v; oreApplyVisibility() end)
    Components.toggle(s, "Hemp", O.hemp, function(v) O.hemp=v; oreApplyVisibility() end)
    Components.toggle(s, "Show Lines", O.showLines, function(v) O.showLines=v; oreApplyVisibility() end)
    Components.color(s, "Line Color", O.lineColor, function(v) O.lineColor=v end)
    Components.slider(s, "Line Thickness", 1, 6, O.lineThick, function(v) O.lineThick=v end)
    Components.slider(s, "Icon Size", 8, 64, O.iconSize, function(v) O.iconSize=v end)
    Components.slider(s, "Max Distance", 200, 2500, O.maxDist, function(v) O.maxDist=v end)
    Components.button(s, "Refresh Now", function() oreScan(); oreApplyVisibility() end)
end

-- Visuals / Bots
do
    local p = tabs["Visuals"].pages["Bots"]
    local s = makeSection("ESP for Bots", p)
    Components.toggle(s, "Enabled", BotESP.enabled, function(v) BotESP.enabled=v end)
    Components.toggle(s, "Lines", BotESP.lines, function(v) BotESP.lines=v end)
    Components.slider(s, "Max Distance", 200, 1000, BotESP.maxDist, function(v) BotESP.maxDist=v end)
    Components.dropdown(s, "Color Mode", {"White","Red","Green","Cyan","Purple","Custom"}, BotESP.mode, function(v) BotESP.mode=v end)
    Components.color(s, "Custom Color", BotESP.custom, function(v) BotESP.custom=v end)
    Components.slider(s, "Line Thickness", 1, 6, BotESP.thick, function(v) BotESP.thick=v end)
    Components.toggle(s, "Outline", BotESP.outline, function(v) BotESP.outline=v end)
    Components.slider(s, "Outline Thickness", 1, 8, BotESP.outlineThick, function(v) BotESP.outlineThick=v end)
    Components.toggle(s, "Fill", BotESP.fill, function(v) BotESP.fill=v end)
    Components.slider(s, "Corner Length", 0, 1, BotESP.corner, function(v) BotESP.corner=v end)
    Components.slider(s, "Fill Transparency", 0, 1, BotESP.fillAlpha, function(v) BotESP.fillAlpha=v end)
end

-- Player
do
    local p = tabs["Player"].page
    local s = makeSection("Player", p)
    Components.toggle(s, "Hide My Body", HideBody.enabled, function(v)
        HideBody.enabled=v; cacheBodyParts(); setBodyTransparency(v and 1 or 0)
    end)
    Components.button(s, "Rebuild Character Cache", function()
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP then rebuildChar(pl) end
        end
    end)
end
-- ============================================================
-- TWKS Cloud — Full script. PART 17
-- ============================================================
-- Movement
do
    local p = tabs["Movement"].page
    local s = makeSection("Movement", p)
    Components.toggle(s, "Noclip", Noclip.enabled, function(v) setNoclip(v) end)
    Components.toggle(s, "FreeCam", FreeCam.enabled, function(v) setFreeCam(v) end)
    Components.slider(s, "FreeCam Speed", 5, 120, FreeCam.speed, function(v) FreeCam.speed=v end)
    Components.slider(s, "Look Sensitivity", 5, 60, FreeCam.sensitivity*100, function(v) FreeCam.sensitivity=v/100 end)
end

-- Misc
do
    local p = tabs["Misc"].page
    local s = makeSection("Misc", p)
    Components.toggle(s, "No Grass & Shadows", Misc.noGrass, function(v) Misc.noGrass=v; if v then noGrassAndShaders() end end)
    Components.toggle(s, "Anti Fog", Misc.antiFog, function(v) Misc.antiFog=v; if v then applyAntiFog() end end)
    Components.toggle(s, "Fullbright", Misc.fullbright, function(v) Misc.fullbright=v; if v then applyFullbright() end end)
    Components.toggle(s, "Stretch Screen", Stretch.enabled, function(v) Stretch.enabled=v; if v then applyStretch() end end)
    Components.input(s, "Stretch Ratio", string.format("%.2f", Stretch.ratio), function(t)
        local v = tonumber(t); if v then setStretchRatio(v) end
    end)
end

-- Configs
do
    local p = tabs["Configs"].page
    local s = makeSection("Save / Load", p)
    local nameRef = {value = "config1"}
    Components.input(s, "Name", nameRef.value, function(t) nameRef.value=t end)
    Components.button(s, "Save Current", function()
        local ok, err = ConfigManager.save(nameRef.value)
        if not ok then warn("[Config] "..tostring(err)) end
    end)
    Components.button(s, "Load", function()
        local ok, err = ConfigManager.load(nameRef.value)
        if not ok then warn("[Config] "..tostring(err)) end
    end)
    Components.button(s, "Delete", function()
        local ok, err = ConfigManager.delete(nameRef.value)
        if not ok then warn("[Config] "..tostring(err)) end
    end)
    local s2 = makeSection("Saved Configs", p)
    local listFrame = new("Frame", {Parent=s2, Size=UDim2.new(1,0,0,0), BackgroundTransparency=1, AutomaticSize=Enum.AutomaticSize.Y})
    new("UIListLayout", {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder}, listFrame)
    Components.button(s2, "Refresh List", function()
        for _, c in ipairs(listFrame:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for i, n in ipairs(ConfigManager.list()) do
            local b = Components.button(listFrame, "▶ "..n, function()
                nameRef.value = n; ConfigManager.load(n)
            end)
            b.LayoutOrder = i
        end
    end)
end

-- Settings
do
    local p = tabs["Settings"].page
    local s = makeSection("Interface", p)
    Components.slider(s, "Menu Scale", 0.6, 1.4, UISettings.scale, function(v) SettingsManager.set("scale", v) end)
    Components.slider(s, "Menu Transparency", 0, 0.8, UISettings.transparency, function(v) SettingsManager.set("transparency", v) end)
    Components.toggle(s, "Animations", UISettings.animations, function(v) SettingsManager.set("animations", v) end)
    Components.toggle(s, "Show Floating Button", UISettings.showButton, function(v) SettingsManager.set("showButton", v) end)
    Components.button(s, "Reset Interface", function() SettingsManager.reset() end)
    local s2 = makeSection("Session", p)
    Components.button(s2, "Unload UI + Functions", function()
        if renderConn then renderConn:Disconnect() end
        for i = #lifetimeConnections, 1, -1 do
            local c = lifetimeConnections[i]
            if c then pcall(function() c:Disconnect() end) end
            lifetimeConnections[i] = nil
        end
        if bushAddedConn then bushAddedConn:Disconnect() end
        if botAddedConn then botAddedConn:Disconnect() end
        if botRemovingConn then botRemovingConn:Disconnect() end
        oreShutdownEvents(); corpseShutdown(); setNoclip(false)
        oreScanGeneration = oreScanGeneration + 1
        oreClear()
        for pl in pairs(chHl) do chRemove(pl) end
        for pl in pairs(e2Draw) do e2Remove(pl) end
        for pl in pairs(skeletonDraw) do skeletonRemove(pl) end
        pcall(function() fovCircle:Remove() end)
        pcall(function() botFovCircle:Remove() end)
        for _, d in pairs(botDrawings) do
            pcall(function() d.Fill:Remove() end)
            for i=1,8 do pcall(function() d.Line[i]:Remove(); d.Outline[i]:Remove() end) end
            pcall(function() d.Tracer:Remove() end)
        end
        Gui:Destroy()
    end)
end

-- Startup
selectTab("Main")
SettingsManager.apply()
Anim.openRoot(Main)