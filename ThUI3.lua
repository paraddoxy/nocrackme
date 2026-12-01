local G = getgenv()
local TK = G.TK
if not TK then return end
local MYTK = TK

local RunService = TK.RunService
local UIS = TK.UIS
local Lighting = TK.Lighting
local Tween = TK.Tween
local THEME = TK.THEME

function TK.setNoClip(on)
    TK.NoClipOn = on
    local char = TK.getChar(); if not char then return end
    if on then
        TK.savedCollisions = {}
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                TK.savedCollisions[p] = {p.CanCollide, p.CanTouch, p.CanQuery}
                p.CanCollide=false p.CanTouch=false p.CanQuery=false
            end
        end
    else
        for p, s in pairs(TK.savedCollisions) do
            if p.Parent then p.CanCollide=s[1] p.CanTouch=s[2] p.CanQuery=s[3] end
        end
        TK.savedCollisions = {}
    end
end
function TK.updateNoClipActive()
    if not TK.NoClipOn then return end
    local char = TK.getChar(); if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            if p.CanCollide then
                if not TK.savedCollisions[p] then TK.savedCollisions[p]={true,p.CanTouch,p.CanQuery} end
                p.CanCollide=false
            end
            if p.CanTouch then p.CanTouch=false end
            if p.CanQuery then p.CanQuery=false end
        end
    end
end

function TK.teleportToMouse()
    local hrp = TK.getHRP(); if not hrp then return end
    local hit = TK.mouse.Hit; if not hit then return end
    local target = hit.Position + Vector3.new(0,3,0)
    local wasNoclip = TK.NoClipOn
    if not wasNoclip then TK.setNoClip(true) end
    local startT = tick()
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if tick()-startT>0.25 or not hrp.Parent then
            conn:Disconnect()
            if not wasNoclip and not TK.FlyOn then TK.setNoClip(false) end
            return
        end
        hrp.CFrame = CFrame.new(target)
        hrp.AssemblyLinearVelocity = Vector3.zero
    end)
    if TK.FlyOn then TK.flyDesired = target end
end

function TK.setJumpEnabled(on)
    TK.JumpOn = on
    local hum = TK.getHumanoid(); if not hum then return end
    if on then
        pcall(function()
            hum.JumpPower=TK.JumpValue hum.JumpHeight=TK.JumpValue/7
            hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,true)
        end)
    else
        pcall(function()
            hum.JumpPower=0 hum.JumpHeight=0
            hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
        end)
    end
end
function TK.updateJumpState()
    local hum = TK.getHumanoid(); if not hum then return end
    if not TK.JumpOn then
        if hum.JumpPower ~= 0 then pcall(function() hum.JumpPower=0 end) end
        if hum.JumpHeight ~= 0 then pcall(function() hum.JumpHeight=0 end) end
        pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,false) end)
    else
        if hum.JumpPower ~= TK.JumpValue then pcall(function() hum.JumpPower=TK.JumpValue end) end
    end
end
function TK.doJump()
    if not TK.JumpOn then return end
    local hum, hrp = TK.getHumanoid(), TK.getHRP()
    if not hum or not hrp then return end
    if hum.FloorMaterial ~= Enum.Material.Air then
        pcall(function() hum.JumpPower=TK.JumpValue hum.JumpHeight=TK.JumpValue/7 end)
        hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, TK.JumpValue, hrp.AssemblyLinearVelocity.Z)
    end
end

function TK.setFly(on)
    TK.FlyOn = on
    local hrp = TK.getHRP()
    if on then
        if hrp then TK.flyDesired = hrp.Position end
        if not TK.NoClipOn then
            TK.flyAutoNoClip = true
            TK.setNoClip(true)
        end
    else
        TK.flyDesired = nil
        if TK.flyAutoNoClip then
            TK.flyAutoNoClip = false
            TK.setNoClip(false)
        end
    end
end
function TK.updateFly(dt)
    if not TK.FlyOn or not TK.flyDesired then return end
    local hrp = TK.getHRP(); if not hrp or not hrp.Parent then return end
    local delta = TK.flyDesired - hrp.Position
    if delta.Magnitude > 40 then
        TK.flyDesired = hrp.Position + delta.Unit * 40
    end
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + TK.cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - TK.cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - TK.cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + TK.cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.yAxis end
    if dir.Magnitude > 0 then TK.flyDesired = TK.flyDesired + dir.Unit * TK.FlySpeed * dt end
    local minY = (workspace.FallenPartsDestroyHeight or -500) + 30
    if TK.flyDesired.Y < minY then TK.flyDesired = Vector3.new(TK.flyDesired.X, minY, TK.flyDesired.Z) end
    hrp.CFrame = CFrame.new(TK.flyDesired) * (hrp.CFrame - hrp.CFrame.Position)
    hrp.AssemblyLinearVelocity = Vector3.zero
end

function TK.setSpeed(on)
    TK.SpeedOn = on
    local hum = TK.getHumanoid(); if not hum then return end
    if on then
        if TK.baseWalk == nil then TK.baseWalk = hum.WalkSpeed end
        hum.WalkSpeed = TK.SpeedValue
    else
        pcall(function() hum.WalkSpeed = TK.baseWalk or 16 end)
        TK.baseWalk = nil
    end
end
function TK.keepSpeed()
    if not TK.SpeedOn and not TK.EmoteRunOn then return end
    local hum = TK.getHumanoid(); if not hum then return end
    if TK.SpeedOn and hum.WalkSpeed ~= TK.SpeedValue then hum.WalkSpeed = TK.SpeedValue end
    if TK.EmoteRunOn and hum.WalkSpeed < 16 and hum.WalkSpeed > 0 then hum.WalkSpeed = 16 end
end

function TK.setFreecam(on)
    TK.FreecamOn = on
    if on then
        local hrp = TK.getHRP()
        if hrp then
            TK.freecamPos = hrp.Position + Vector3.new(0,5,0)
            local cf = TK.cam.CFrame
            TK.freecamRotY = math.atan2(cf.LookVector.X, cf.LookVector.Z)
            TK.freecamRotX = math.asin(math.clamp(cf.LookVector.Y,-1,1))
            TK.freecamSavedPosition = hrp.CFrame
        end
        TK.cam.CameraType = Enum.CameraType.Scriptable
        TK.cam.CameraSubject = nil
    else
        TK.cam.CameraType = Enum.CameraType.Custom
        local hum = TK.getHumanoid(); if hum then TK.cam.CameraSubject = hum end
        UIS.MouseBehavior = Enum.MouseBehavior.Default
        TK.freecamSavedPosition = nil
    end
end
function TK.updateFreecam(dt)
    if not TK.FreecamOn then return end
    if TK.cam.CameraType ~= Enum.CameraType.Scriptable then
        TK.cam.CameraType = Enum.CameraType.Scriptable
        TK.cam.CameraSubject = nil
    end
    UIS.MouseBehavior = TK.menuOpen and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
    local hrp = TK.getHRP()
    if hrp and hrp.Parent and TK.freecamSavedPosition then
        hrp.CFrame = TK.freecamSavedPosition
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
    local mv = Vector3.zero
    local lv, rv = TK.cam.CFrame.LookVector, TK.cam.CFrame.RightVector
    if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + lv end
    if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - lv end
    if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - rv end
    if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + rv end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.yAxis end
    if mv.Magnitude > 0 then TK.freecamPos = TK.freecamPos + mv.Unit * TK.FreecamSpeed * dt end
    if not TK.menuOpen then
        local d = UIS:GetMouseDelta()
        TK.freecamRotY = TK.freecamRotY + d.X * 0.004
        TK.freecamRotX = math.clamp(TK.freecamRotX - d.Y * 0.004, -math.rad(89), math.rad(89))
    end
    TK.cam.CFrame = CFrame.new(TK.freecamPos) * CFrame.Angles(TK.freecamRotX, TK.freecamRotY, 0)
end

function TK.setFullbright(on)
    TK.FullbrightOn = on
    if on then
        TK.fbOriginal = {}
        for p in pairs(TK.fbProps) do TK.fbOriginal[p] = Lighting[p] end
        for p, v in pairs(TK.fbProps) do pcall(function() Lighting[p] = v end) end
        pcall(function() Lighting.Brightness = TK.FullbrightBrightness end)
    else
        if TK.fbOriginal then
            for p, v in pairs(TK.fbOriginal) do pcall(function() Lighting[p] = v end) end
            TK.fbOriginal = nil
        end
    end
end
function TK.setFpsBoost(on)
    TK.FpsBoostOn = on
    if on then
        TK.fpsBoostSaved = {materials={}, globalShadows=Lighting.GlobalShadows, fogEnd=Lighting.FogEnd}
        task.spawn(function()
            local count = 0
            for _, v in ipairs(workspace:GetDescendants()) do
                if TK.UNLOADED or getgenv().TK ~= MYTK then return end
                if v:IsA("BasePart") and v.Material ~= Enum.Material.SmoothPlastic then
                    TK.fpsBoostSaved.materials[v] = v.Material
                    v.Material = Enum.Material.SmoothPlastic
                end
                count = count + 1
                if count % 200 == 0 then task.wait() end
            end
        end)
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
    else
        if TK.fpsBoostSaved then
            for part, mat in pairs(TK.fpsBoostSaved.materials) do
                if part.Parent then pcall(function() part.Material = mat end) end
            end
            pcall(function() Lighting.GlobalShadows = TK.fpsBoostSaved.globalShadows end)
            pcall(function() Lighting.FogEnd = TK.fpsBoostSaved.fogEnd end)
            TK.fpsBoostSaved = nil
        end
    end
end

TK.HUNTER_KEYWORDS = {"hunter","killer","murderer","monster","slasher","chaser","jason","michael","ghost","demon"}
TK.WEAPON_KEYWORDS = {"knife","axe","machete","sword","sickle","scythe","weapon","blade","cleaver","hammer"}
function TK.hasWeapon(container)
    if not container then return false end
    for _, t in ipairs(container:GetChildren()) do
        if t:IsA("Tool") then
            local tn = t.Name:lower()
            for _, kw in ipairs(TK.WEAPON_KEYWORDS) do if tn:find(kw) then return true end end
        end
    end
    return false
end
function TK.isHunter(p)
    if p.Team then
        local tn = p.Team.Name:lower()
        for _, kw in ipairs(TK.HUNTER_KEYWORDS) do if tn:find(kw) then return true end end
    end
    for _, attr in ipairs({"Role","role","Hunter","Killer","IsKiller","IsHunter"}) do
        local v = p:GetAttribute(attr)
        if type(v) == "string" then
            local lv = v:lower()
            for _, kw in ipairs(TK.HUNTER_KEYWORDS) do if lv:find(kw) then return true end end
        elseif type(v) == "boolean" and v then
            local la = attr:lower()
            if la:find("hunter") or la:find("killer") then return true end
        end
    end
    local char = p.Character
    if char then
        for _, attr in ipairs({"Role","role","Hunter","Killer"}) do
            local v = char:GetAttribute(attr)
            if type(v) == "string" then
                local lv = v:lower()
                for _, kw in ipairs(TK.HUNTER_KEYWORDS) do if lv:find(kw) then return true end end
            end
        end
        if TK.hasWeapon(char) then return true end
    end
    if TK.hasWeapon(p:FindFirstChild("Backpack")) then return true end
    return false
end
function TK.getNearestKiller(maxRange)
    local hrp = TK.getHRP(); if not hrp then return nil end
    local nearest, nearestDist = nil, math.huge
    for _, p in ipairs(TK.Players:GetPlayers()) do
        if p ~= TK.plr and p.Character and TK.isHunter(p) then
            local phrp = p.Character:FindFirstChild("HumanoidRootPart")
            local phum = p.Character:FindFirstChildOfClass("Humanoid")
            if phrp and phum and phum.Health > 0 then
                local d = (phrp.Position - hrp.Position).Magnitude
                if d < nearestDist and d <= maxRange then nearestDist = d nearest = p end
            end
        end
    end
    return nearest
end

function TK.updateTriggerBot()
    if not TK.TriggerBotOn then return end
    local char = TK.getChar(); if not char then return end
    local killer = TK.getNearestKiller(TK.TriggerRange); if not killer then return end
    local tool = char:FindFirstChildOfClass("Tool"); if not tool then return end
    local now = tick()
    if now - TK.triggerLastAttack < 0.08 then return end
    TK.triggerLastAttack = now
    pcall(function() tool:Activate() end)
end

TK.BOMB_KEYWORDS = {"water","bomb","bottle","grenade","flash","smoke"}
function TK.findBombTool()
    local char = TK.getChar(); if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name:lower()
            for _, kw in ipairs(TK.BOMB_KEYWORDS) do if n:find(kw) then return t end end
        end
    end
    local bp = TK.plr:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                local n = t.Name:lower()
                for _, kw in ipairs(TK.BOMB_KEYWORDS) do if n:find(kw) then return t end end
            end
        end
    end
    return nil
end
TK.lastBombThrow = 0
function TK.updateAutoThrow()
    if not TK.AutoThrowOn then return end
    local char = TK.getChar(); if not char then return end
    local killer = TK.getNearestKiller(TK.TriggerRange + 8); if not killer then return end
    local bomb = TK.findBombTool(); if not bomb then return end
    local now = tick()
    if now - TK.lastBombThrow < 0.5 then return end
    TK.lastBombThrow = now
    if bomb.Parent ~= char then pcall(function() bomb.Parent = char end) end
    task.wait(0.05)
    pcall(function() bomb:Activate() end)
end

TK.FLASH_KEYWORDS = {"flash","blind","stun","white","fade","shake"}
function TK.cleanFlashObject(obj)
    if not obj or not TK.AntiFlashOn then return end
    local n = (obj.Name or ""):lower()
    for _, kw in ipairs(TK.FLASH_KEYWORDS) do
        if n:find(kw) then
            pcall(function()
                if obj:IsA("Frame") then obj.BackgroundTransparency=1 end
                if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then obj.ImageTransparency=1 end
                if obj:IsA("TextLabel") then obj.TextTransparency=1 end
            end)
            return
        end
    end
end
function TK.setAntiFlash(on)
    TK.AntiFlashOn = on
    for _, conn in ipairs(TK.antiFlashConnections) do pcall(function() conn:Disconnect() end) end
    TK.antiFlashConnections = {}
    if on then
        local pg = TK.plr:FindFirstChild("PlayerGui")
        if pg then
            local c = pg.ChildAdded:Connect(function(child)
                if not TK.AntiFlashOn then return end
                task.defer(function() TK.cleanFlashObject(child) end)
            end)
            table.insert(TK.antiFlashConnections, c)
            for _, d in ipairs(pg:GetChildren()) do TK.cleanFlashObject(d) end
        end
    end
end

function TK.setEmoteRun(on)
    TK.EmoteRunOn = on
    if TK.emoteAnimConn then TK.emoteAnimConn:Disconnect() TK.emoteAnimConn=nil end
    if TK.emoteConn then TK.emoteConn:Disconnect() TK.emoteConn=nil end
    if on then
        local char = TK.getChar()
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                local animator = hum:FindFirstChildOfClass("Animator")
                if animator then
                    TK.emoteAnimConn = animator.AnimationPlayed:Connect(function(track)
                        if not TK.EmoteRunOn then return end
                        local aid = track.Animation and track.Animation.AnimationId
                        if aid then TK.savedEmoteId = aid end
                        pcall(function() track.Priority = Enum.AnimationPriority.Action4 end)
                    end)
                end
            end
        end
        TK.emoteConn = RunService.Heartbeat:Connect(function()
            if not TK.EmoteRunOn then return end
            local c = TK.getChar(); if not c then return end
            local h = c:FindFirstChildOfClass("Humanoid"); if not h then return end
            if h.WalkSpeed < 16 and h.WalkSpeed > 0 then h.WalkSpeed = 16 end
        end)
    end
end

function TK.clearEspPlayer(p)
    local d = TK.espData[p]; if not d then return end
    pcall(function()
        if d.hl then d.hl:Destroy() end
        if d.bb then d.bb:Destroy() end
    end)
    TK.espData[p] = nil
end
function TK.clearEsp()
    for p, _ in pairs(TK.espData) do TK.clearEspPlayer(p) end
    TK.espData = {}
end
function TK.updateEsp()
    if not TK.EspOn then return end
    local myHRP = TK.getHRP()
    for _, p in ipairs(TK.Players:GetPlayers()) do
        if p ~= TK.plr and p.Character then
            local char = p.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and hrp then
                local dist = myHRP and (myHRP.Position-hrp.Position).Magnitude or 0
                if dist <= TK.EspMaxDistance then
                    local d = TK.espData[p]
                    if not d then d = {char=char} TK.espData[p] = d end
                    local col = TK.isHunter(p) and TK.HUNTER_COLOR or Color3.fromRGB(255,255,255)
                    if not d.hl then
                        d.hl = Instance.new("Highlight")
                        d.hl.FillTransparency = 0.55
                        d.hl.OutlineTransparency = 0
                        d.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        d.hl.Parent = char
                    end
                    d.hl.Adornee = char
                    d.hl.FillColor = col
                    d.hl.OutlineColor = col
                    if not d.bb then
                        d.bb = Instance.new("BillboardGui")
                        d.bb.Size = UDim2.new(0,140,0,24)
                        d.bb.StudsOffset = Vector3.new(0,3,0)
                        d.bb.AlwaysOnTop = true
                        d.bb.Adornee = hrp
                        d.bb.Parent = char
                        d.tl = Instance.new("TextLabel", d.bb)
                        d.tl.Size = UDim2.new(1,0,1,0)
                        d.tl.BackgroundTransparency = 1
                        d.tl.Font = Enum.Font.Gotham
                        d.tl.TextSize = 12
                        d.tl.TextStrokeTransparency = 0.2
                    end
                    d.bb.Adornee = hrp
                    d.tl.TextColor3 = col
                    d.tl.Text = p.Name .. " ["..math.floor(dist).."m]" .. (TK.isHunter(p) and " [HUNTER]" or "")
                elseif TK.espData[p] then
                    TK.clearEspPlayer(p)
                end
            elseif TK.espData[p] then
                TK.clearEspPlayer(p)
            end
        end
    end
end

function TK.updateAntiVoid()
    local hrp, hum = TK.getHRP(), TK.getHumanoid()
    if not hrp or not hrp.Parent then return end
    local minY = (workspace.FallenPartsDestroyHeight or -500) + 20
    if hum and hum.FloorMaterial ~= Enum.Material.Air and hrp.Position.Y > minY + 30 then
        TK.safePos = hrp.Position
    end
    local fellBelow = hrp.Position.Y < minY
    local fallingFast = hrp.AssemblyLinearVelocity.Y < -40
    if fellBelow or (fallingFast and TK.safePos) then
        local target = TK.safePos or (hrp.Position + Vector3.new(0,50,0))
        hrp.CFrame = CFrame.new(target + Vector3.new(0,3,0))
        hrp.AssemblyLinearVelocity = Vector3.zero
        if TK.FlyOn then TK.flyDesired = target end
    end
end

function TK.unloadScript()
    TK.UNLOADED = true
    for _, conn in ipairs(TK.connections) do pcall(function() conn:Disconnect() end) end
    TK.connections = {}
    for _, conn in ipairs(TK.antiFlashConnections) do pcall(function() conn:Disconnect() end) end
    TK.antiFlashConnections = {}
    if TK.emoteAnimConn then pcall(function() TK.emoteAnimConn:Disconnect() end) TK.emoteAnimConn=nil end
    if TK.emoteConn then pcall(function() TK.emoteConn:Disconnect() end) TK.emoteConn=nil end
    pcall(function() if TK.FlyOn then TK.setFly(false) end end)
    pcall(function() if TK.NoClipOn then TK.setNoClip(false) end end)
    pcall(function() if TK.SpeedOn then TK.setSpeed(false) end end)
    pcall(function() if TK.FreecamOn then TK.setFreecam(false) end end)
    pcall(function() if TK.FullbrightOn then TK.setFullbright(false) end end)
    pcall(function() if TK.FpsBoostOn then TK.setFpsBoost(false) end end)
    pcall(function() if TK.AntiFlashOn then TK.setAntiFlash(false) end end)
    pcall(function() TK.clearEsp() end)
    pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default end)
    pcall(function() if TK.gui then TK.gui:Destroy() end end)
    pcall(function() if TK.keyGui then TK.keyGui:Destroy() end end)
    pcall(function() if TK.eggGui then TK.eggGui:Destroy() end end)
end
if TK.unloadBtn then
    TK.addConn(TK.unloadBtn.MouseButton1Click:Connect(TK.unloadScript))
end

TK.addConn(UIS.JumpRequest:Connect(function()
    if TK.JumpOn and not TK.FlyOn and not TK.FreecamOn then TK.doJump() end
end))

TK.addConn(UIS.InputBegan:Connect(function(input, gp)
    if TK.UNLOADED or getgenv().TK ~= MYTK then return end
    if TK.listeningBind then
        if input.KeyCode == Enum.KeyCode.Escape then
            TK.assignBind(TK.listeningBind, Enum.KeyCode.Unknown)
            TK.listeningBind = nil
            return
        end
        local nb
        if input.KeyCode ~= Enum.KeyCode.Unknown then nb = input.KeyCode
        elseif input.UserInputType.Name:match("MouseButton") then nb = input.UserInputType end
        if nb then TK.assignBind(TK.listeningBind, nb) TK.listeningBind = nil end
        return
    end
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        TK.menuOpen = not TK.menuOpen
        if TK.main then TK.main.Visible = TK.menuOpen end
        return
    end
    if TK.bindMatches(TK.Binds.Fly, input) then
        TK.FlyOn = not TK.FlyOn TK.setFly(TK.FlyOn)
        if TK.uiRefs.Fly and TK.uiRefs.Fly.Set then TK.uiRefs.Fly.Set(TK.FlyOn) end
    elseif TK.bindMatches(TK.Binds.NoClip, input) then
        TK.NoClipOn = not TK.NoClipOn TK.setNoClip(TK.NoClipOn)
        if TK.uiRefs.NoClip and TK.uiRefs.NoClip.Set then TK.uiRefs.NoClip.Set(TK.NoClipOn) end
    elseif TK.bindMatches(TK.Binds.TP, input) then
        if TK.TPOn then TK.teleportToMouse() end
    elseif TK.bindMatches(TK.Binds.Fullbright, input) then
        TK.FullbrightOn = not TK.FullbrightOn TK.setFullbright(TK.FullbrightOn)
        if TK.uiRefs.Fullbright and TK.uiRefs.Fullbright.Set then TK.uiRefs.Fullbright.Set(TK.FullbrightOn) end
    elseif TK.bindMatches(TK.Binds.Freecam, input) then
        TK.FreecamOn = not TK.FreecamOn TK.setFreecam(TK.FreecamOn)
        if TK.uiRefs.Freecam and TK.uiRefs.Freecam.Set then TK.uiRefs.Freecam.Set(TK.FreecamOn) end
    end
end))

TK.addConn(TK.plr.CharacterAdded:Connect(function(char)
    if TK.UNLOADED or getgenv().TK ~= MYTK then return end
    task.wait(0.5)
    TK.flyDesired = nil TK.baseWalk = nil TK.voidSnapshot = nil TK.safePos = nil
    TK.savedCollisions = {} TK.freecamSavedPosition = nil TK.savedEmoteId = nil
    TK.clearEsp()
    task.wait(0.3)
    if TK.NoClipOn then TK.NoClipOn = false if TK.uiRefs.NoClip and TK.uiRefs.NoClip.Set then TK.uiRefs.NoClip.Set(false) end end
    if TK.FreecamOn then
        TK.FreecamOn = false TK.setFreecam(false)
        if TK.uiRefs.Freecam and TK.uiRefs.Freecam.Set then TK.uiRefs.Freecam.Set(false) end
    end
    if not TK.JumpOn then
        task.wait(0.2)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                hum.JumpPower=0 hum.JumpHeight=0
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,false)
            end)
        end
    end
end))

local heartbeatAcc = 0
TK.addConn(RunService.Heartbeat:Connect(function(dt)
    if TK.UNLOADED or getgenv().TK ~= MYTK then return end
    if TK.FreecamOn then TK.updateFreecam(dt) else TK.updateFly(dt) end
    if TK.NoClipOn then TK.updateNoClipActive() end
    if TK.SpeedOn or TK.EmoteRunOn then TK.keepSpeed() end
    TK.updateJumpState()
    if not TK.FreecamOn then TK.updateAntiVoid() end
    if TK.TriggerBotOn then TK.updateTriggerBot() end
    if TK.AutoThrowOn then TK.updateAutoThrow() end

    heartbeatAcc = heartbeatAcc + dt
    if heartbeatAcc >= 0.1 then
        heartbeatAcc = 0
        if TK.KeyListOn then TK.refreshKeyList() end
        if TK.EspOn then TK.updateEsp() end
    end
end))

print("[TK] PART 3 loaded")
