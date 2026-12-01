local G = getgenv()
local TK = G.TK
if not TK then return end
local RunService = TK.RunService
local UIS = TK.UIS
local Lighting = TK.Lighting
local Tween = TK.Tween

function TK.setNoClip(on)
    TK.NoClipOn = on local char = TK.getChar(); if not char then return end
    if on then TK.savedCollisions = {} for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then TK.savedCollisions[p] = {p.CanCollide, p.CanTouch, p.CanQuery} p.CanCollide=false p.CanTouch=false p.CanQuery=false end end
    else for p, s in pairs(TK.savedCollisions) do if p.Parent then p.CanCollide=s[1] p.CanTouch=s[2] p.CanQuery=s[3] end end TK.savedCollisions = {} end
end

function TK.setFly(on)
    TK.FlyOn = on local hrp = TK.getHRP()
    if on then if hrp then TK.flyDesired = hrp.Position end if not TK.NoClipOn then TK.flyAutoNoClip = true TK.setNoClip(true) end
    else TK.flyDesired = nil if TK.flyAutoNoClip then TK.flyAutoNoClip = false TK.setNoClip(false) end end
end

function TK.updateFly(dt)
    if not TK.FlyOn or not TK.flyDesired then return end
    local hrp = TK.getHRP(); if not hrp or not hrp.Parent then return end
    local delta = TK.flyDesired - hrp.Position
    if delta.Magnitude > 40 then TK.flyDesired = hrp.Position + delta.Unit * 40 end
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
    hrp.CFrame = CFrame.new(TK.flyDesired) * (hrp.CFrame - hrp.CFrame.Position) hrp.AssemblyLinearVelocity = Vector3.zero
end

function TK.setSpeed(on)
    TK.SpeedOn = on local hum = TK.getHumanoid(); if not hum then return end
    if on then if TK.baseWalk == nil then TK.baseWalk = hum.WalkSpeed end hum.WalkSpeed = TK.SpeedValue
    else pcall(function() hum.WalkSpeed = TK.baseWalk or 16 end) TK.baseWalk = nil end
end

function TK.setFreecam(on)
    TK.FreecamOn = on
    if on then
        local hrp = TK.getHRP()
        if hrp then TK.freecamPos = hrp.Position + Vector3.new(0,5,0) local cf = TK.cam.CFrame TK.freecamRotY = math.atan2(cf.LookVector.X, cf.LookVector.Z) TK.freecamRotX = math.asin(math.clamp(cf.LookVector.Y,-1,1)) TK.freecamSavedPosition = hrp.CFrame end
        TK.cam.CameraType = Enum.CameraType.Scriptable TK.cam.CameraSubject = nil
    else TK.cam.CameraType = Enum.CameraType.Custom local hum = TK.getHumanoid(); if hum then TK.cam.CameraSubject = hum end UIS.MouseBehavior = Enum.MouseBehavior.Default TK.freecamSavedPosition = nil end
end

function TK.updateFreecam(dt)
    if not TK.FreecamOn then return end
    if TK.cam.CameraType ~= Enum.CameraType.Scriptable then TK.cam.CameraType = Enum.CameraType.Scriptable TK.cam.CameraSubject = nil end
    UIS.MouseBehavior = TK.menuOpen and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
    local hrp = TK.getHRP()
    if hrp and hrp.Parent and TK.freecamSavedPosition then hrp.CFrame = TK.freecamSavedPosition hrp.AssemblyLinearVelocity = Vector3.zero end
    local mv = Vector3.zero local lv, rv = TK.cam.CFrame.LookVector, TK.cam.CFrame.RightVector
    if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + lv end
    if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv - lv end
    if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv - rv end
    if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + rv end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.yAxis end
    if mv.Magnitude > 0 then TK.freecamPos = TK.freecamPos + mv.Unit * TK.FreecamSpeed * dt end
    if not TK.menuOpen then local d = UIS:GetMouseDelta() TK.freecamRotY = TK.freecamRotY - d.X * 0.004 TK.freecamRotX = math.clamp(TK.freecamRotX - d.Y * 0.004, -math.rad(89), math.rad(89)) end
    TK.cam.CFrame = CFrame.new(TK.freecamPos) * CFrame.Angles(TK.freecamRotX, TK.freecamRotY, 0)
end

function TK.setFullbright(on)
    TK.FullbrightOn = on
    if on then TK.fbOriginal = {} for p in pairs(TK.fbProps) do TK.fbOriginal[p] = Lighting[p] end for p, v in pairs(TK.fbProps) do pcall(function() Lighting[p] = v end) end pcall(function() Lighting.Brightness = TK.FullbrightBrightness end)
    else if TK.fbOriginal then for p, v in pairs(TK.fbOriginal) do pcall(function() Lighting[p] = v end) end TK.fbOriginal = nil end end
end

function TK.setJumpEnabled(on)
    TK.JumpOn = on local hum = TK.getHumanoid(); if not hum then return end
    if on then pcall(function() hum.JumpPower=TK.JumpValue hum.JumpHeight=TK.JumpValue/7 hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,true) end)
    else pcall(function() hum.JumpPower=0 hum.JumpHeight=0 hum:SetStateEnabled(Enum.HumanoidStateType.Jumping,false) end) end
end

function TK.setAntiFlash(on)
    TK.AntiFlashOn = on for _, conn in ipairs(TK.antiFlashConnections) do pcall(function() conn:Disconnect() end) end TK.antiFlashConnections = {}
    if on then local pg = TK.plr:FindFirstChild("PlayerGui") if pg then local c = pg.ChildAdded:Connect(function(child) if not TK.AntiFlashOn then return end task.defer(function() local n = (child.Name or ""):lower() for _, kw in ipairs({"flash","blind","stun","white","fade","shake"}) do if n:find(kw) then pcall(function() if child:IsA("Frame") then child.BackgroundTransparency=1 end if child:IsA("ImageLabel") then child.ImageTransparency=1 end end) end end end) end) table.insert(TK.antiFlashConnections, c) end end
end

function TK.setEmoteRun(on)
    TK.EmoteRunOn = on if TK.emoteAnimConn then TK.emoteAnimConn:Disconnect() TK.emoteAnimConn=nil end if TK.emoteConn then TK.emoteConn:Disconnect() TK.emoteConn=nil end
    if on then local char = TK.getChar() if char then local hum = char:FindFirstChildOfClass("Humanoid") if hum then local animator = hum:FindFirstChildOfClass("Animator") if animator then TK.emoteAnimConn = animator.AnimationPlayed:Connect(function(track) if not TK.EmoteRunOn then return end pcall(function() track.Priority = Enum.AnimationPriority.Action4 end) end) end end end
    TK.emoteConn = RunService.Heartbeat:Connect(function() if not TK.EmoteRunOn then return end local c = TK.getChar(); if not c then return end local h = c:FindFirstChildOfClass("Humanoid"); if not h then return end if h.WalkSpeed < 16 and h.WalkSpeed > 0 then h.WalkSpeed = 16 end end) end
end

function TK.clearEspPlayer(p)
    local d = TK.espData[p]; if not d then return end pcall(function() if d.hl then d.hl:Destroy() end if d.bb then d.bb:Destroy() end end) TK.espData[p] = nil
end
function TK.clearEsp() for p, _ in pairs(TK.espData) do TK.clearEspPlayer(p) end TK.espData = {} end

function TK.updateEspTolka()
    local myHRP = TK.getHRP()
    for _, p in ipairs(TK.Players:GetPlayers()) do
        if p ~= TK.plr and p.Character then
            local char = p.Character local hrp = char:FindFirstChild("HumanoidRootPart") local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and hrp then
                local dist = myHRP and (myHRP.Position-hrp.Position).Magnitude or 0
                if dist <= TK.EspMaxDistance then
                    local d = TK.espData[p]; if not d then d = {char=char} TK.espData[p] = d end
                    local col = Color3.fromRGB(255,255,255)
                    if not d.hl then d.hl = Instance.new("Highlight") d.hl.FillTransparency = 0.55 d.hl.OutlineTransparency = 0 d.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop d.hl.Parent = char end
                    d.hl.Adornee = char d.hl.FillColor = col d.hl.OutlineColor = col
                    if not d.bb then d.bb = Instance.new("BillboardGui") d.bb.Size = UDim2.new(0,140,0,24) d.bb.StudsOffset = Vector3.new(0,3,0) d.bb.AlwaysOnTop = true d.bb.Adornee = hrp d.bb.Parent = char d.tl = Instance.new("TextLabel", d.bb) d.tl.Size = UDim2.new(1,0,1,0) d.tl.BackgroundTransparency = 1 d.tl.Font = Enum.Font.Gotham d.tl.TextSize = 12 d.tl.TextStrokeTransparency = 0.2 end
                    d.bb.Adornee = hrp d.tl.TextColor3 = col
                    d.tl.Text = p.Name .. " ["..math.floor(dist).."m]"
                elseif TK.espData[p] then TK.clearEspPlayer(p) end
            elseif TK.espData[p] then TK.clearEspPlayer(p) end
        end
    end
end

TK.CS2_Init = function()
    local CS2_ScreenGui = Instance.new("ScreenGui")
    CS2_ScreenGui.Name = "CS2_ESP_V7" CS2_ScreenGui.ResetOnSpawn = false CS2_ScreenGui.IgnoreGuiInset = false CS2_ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling CS2_ScreenGui.DisplayOrder = 100 CS2_ScreenGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    TK.CS2_Gui = CS2_ScreenGui
    local ESP = {}
    local function createLine(parent) local line = Instance.new("Frame") line.BackgroundColor3 = Color3.new(1,1,1) line.BorderSizePixel = 0 line.AnchorPoint = Vector2.new(0.5,0.5) line.Visible = false line.ZIndex = 10 line.Parent = parent return line end
    local function setLine(line, p1, p2, thick) local delta = p2 - p1 local length = delta.Magnitude if length < 0.05 then line.Visible = false return end line.Position = UDim2.fromOffset((p1.X+p2.X)/2, (p1.Y+p2.Y)/2) line.Size = UDim2.fromOffset(length, thick) line.Rotation = math.deg(math.atan2(delta.Y, delta.X)) line.Visible = true end
    local function createESP(player)
        if player == TK.plr or ESP[player] then return end
        local data = { Player=player, Gui=Instance.new("Frame"), Box={} }
        data.Gui.BackgroundTransparency=1 data.Gui.Size=UDim2.fromOffset(1,1) data.Gui.Visible=false data.Gui.Parent=CS2_ScreenGui
        for i=1,8 do data.Box[i]=createLine(data.Gui) end
        ESP[player]=data
    end
    for _, p in ipairs(TK.Players:GetPlayers()) do createESP(p) end
    TK.Players.PlayerAdded:Connect(createESP)
    TK.CS2_Render = function()
        for p, data in pairs(ESP) do
            if not p.Character or not p.Character:FindFirstChild("HumanoidRootPart") then data.Gui.Visible=false else
                local root = p.Character.HumanoidRootPart
                local screenPos, onScreen = TK.cam:WorldToViewportPoint(root.Position)
                if onScreen and screenPos.Z > 0 then
                    local dist = (TK.cam.CFrame.Position - root.Position).Magnitude
                    if dist <= TK.EspMaxDistance then
                        data.Gui.Visible = true
                        local size = 50 * (10 / math.max(screenPos.Z, 1))
                        setLine(data.Box[1], Vector2.new(screenPos.X-size, screenPos.Y-size), Vector2.new(screenPos.X+size, screenPos.Y-size), 1)
                        setLine(data.Box[2], Vector2.new(screenPos.X+size, screenPos.Y-size), Vector2.new(screenPos.X+size, screenPos.Y+size), 1)
                        setLine(data.Box[3], Vector2.new(screenPos.X+size, screenPos.Y+size), Vector2.new(screenPos.X-size, screenPos.Y+size), 1)
                        setLine(data.Box[4], Vector2.new(screenPos.X-size, screenPos.Y+size), Vector2.new(screenPos.X-size, screenPos.Y-size), 1)
                    else data.Gui.Visible = false end
                else data.Gui.Visible=false end
            end
        end
    end
end

TK.CS2_Cleanup = function()
    if TK.CS2_Gui then TK.CS2_Gui:Destroy() TK.CS2_Gui = nil end
    TK.CS2_Render = nil
end

TK.addConn(TK.UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if TK.listeningBind then
        if input.KeyCode == Enum.KeyCode.Escape then TK.assignBind(TK.listeningBind, Enum.KeyCode.Unknown) TK.listeningBind = nil return end
        local nb
        if input.KeyCode ~= Enum.KeyCode.Unknown then nb = input.KeyCode elseif input.UserInputType.Name:match("MouseButton") then nb = input.UserInputType end
        if nb then TK.assignBind(TK.listeningBind, nb) TK.listeningBind = nil end
        return
    end
    if input.KeyCode == Enum.KeyCode.RightShift then TK.toggleMenu() return end
    if TK.bindMatches(TK.Binds.Fly, input) then TK.FlyOn = not TK.FlyOn TK.setFly(TK.FlyOn) if TK.uiRefs.Fly then TK.uiRefs.Fly.Set(TK.FlyOn) end
    elseif TK.bindMatches(TK.Binds.NoClip, input) then TK.NoClipOn = not TK.NoClipOn TK.setNoClip(TK.NoClipOn) if TK.uiRefs.NoClip then TK.uiRefs.NoClip.Set(TK.NoClipOn) end
    elseif TK.bindMatches(TK.Binds.Fullbright, input) then TK.FullbrightOn = not TK.FullbrightOn TK.setFullbright(TK.FullbrightOn) if TK.uiRefs.Fullbright then TK.uiRefs.Fullbright.Set(TK.FullbrightOn) end
    elseif TK.bindMatches(TK.Binds.Freecam, input) then TK.FreecamOn = not TK.FreecamOn TK.setFreecam(TK.FreecamOn) if TK.uiRefs.Freecam then TK.uiRefs.Freecam.Set(TK.FreecamOn) end end
end))

TK.addConn(TK.RunService.Heartbeat:Connect(function(dt)
    if TK.FlyOn then TK.updateFly(dt) end
    if TK.FreecamOn then TK.updateFreecam(dt) end
    if TK.EspOn then
        if TK.EspMode == 1 then TK.updateEspTolka() elseif TK.EspMode == 2 then 
            if not TK.CS2_Render then TK.CS2_Init() end
            if TK.CS2_Render then TK.CS2_Render() end
        end
    end
end))
