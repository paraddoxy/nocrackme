local G = getgenv()
local TK = G.TK
if not TK then return end
local UIS = TK.UIS

function TK.getChar() return TK.plr.Character end
function TK.getHRP() local c=TK.getChar() return c and c:FindFirstChild("HumanoidRootPart") or nil end
function TK.getHumanoid() local c=TK.getChar() return c and c:FindFirstChildOfClass("Humanoid") or nil end
function TK.bindMatches(bind,input)
    if typeof(bind)~="EnumItem" or bind==Enum.KeyCode.Unknown then return false end
    if bind.EnumType==Enum.KeyCode then return input.KeyCode==bind end
    if bind.EnumType==Enum.UserInputType then return input.UserInputType==bind end
    return false
end
function TK.bindName(b)
    if typeof(b)~="EnumItem" then return "NONE" end
    if b==Enum.KeyCode.Unknown then return "NONE" end
    return b.Name
end

function TK.createPageColumns(name)
    local page=Instance.new("Frame",TK.content)
    page.Name=name.."_Page" page.Size=UDim2.new(1,0,1,-34) page.Position=UDim2.new(0,0,0,34)
    page.BackgroundTransparency=1 page.Visible=false
    local col1=Instance.new("Frame",page)
    col1.Size=UDim2.new(0,245,1,0) col1.Position=UDim2.new(0,10,0,0) col1.BackgroundTransparency=1
    local col2=Instance.new("Frame",page)
    col2.Size=UDim2.new(0,245,1,0) col2.Position=UDim2.new(0,270,0,0) col2.BackgroundTransparency=1
    TK.Pages[name]={Page=page,Col1=col1,Col2=col2}
    return col1,col2
end

function TK.createHeader(parent,text)
    local label=Instance.new("TextLabel",parent)
    label.Size=UDim2.new(1,0,0,22) label.BackgroundTransparency=1
    label.Font=Enum.Font.GothamBold label.Text=text
    label.TextColor3=TK.THEME.Accent label.TextSize=16 label.TextXAlignment=Enum.TextXAlignment.Left
    return label
end

function TK.createCheck(parent,yPos,text,defaultState,callback)
    local wrap=Instance.new("TextButton",parent)
    wrap.Size=UDim2.new(1,0,0,26) wrap.Position=UDim2.new(0,0,0,yPos)
    wrap.BackgroundTransparency=1 wrap.Text=""
    local label=Instance.new("TextLabel",wrap)
    label.Size=UDim2.new(1,-50,1,0) label.BackgroundTransparency=1 label.Font=Enum.Font.GothamMedium
    label.Text=text label.TextColor3=defaultState and TK.THEME.Text or TK.THEME.TextDim
    label.TextSize=13 label.TextXAlignment=Enum.TextXAlignment.Left
    local sw=Instance.new("Frame",wrap)
    sw.Size=UDim2.new(0,36,0,20) sw.Position=UDim2.new(1,-36,0.5,-10)
    sw.BackgroundColor3=defaultState and TK.THEME.SwitchOn or TK.THEME.SwitchOff
    sw.BorderSizePixel=0
    Instance.new("UICorner",sw).CornerRadius=UDim.new(1,0)
    local knob=Instance.new("Frame",sw)
    knob.Size=UDim2.new(0,16,0,16) knob.Position=defaultState and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
    knob.BackgroundColor3=Color3.new(1,1,1) knob.BorderSizePixel=0
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)
    local state=defaultState
    local function update(v,fire)
        state=v
        TK.Tween:Create(sw,TweenInfo.new(0.15),{BackgroundColor3=v and TK.THEME.SwitchOn or TK.THEME.SwitchOff}):Play()
        TK.Tween:Create(knob,TweenInfo.new(0.15),{Position=v and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)}):Play()
        TK.Tween:Create(label,TweenInfo.new(0.15),{TextColor3=v and TK.THEME.Text or TK.THEME.TextDim}):Play()
        if fire and callback then pcall(callback,v) end
    end
    TK.addConn(wrap.MouseButton1Click:Connect(function() update(not state,true) end))
    return {Set=function(v) update(v,false) end, Get=function() return state end}
end

function TK.createDropdown(parent, yPos, labelText, options, defaultVal, callback)
    local wrap = Instance.new("Frame", parent)
    wrap.Size = UDim2.new(1,0,0,30) wrap.Position = UDim2.new(0,0,0,yPos)
    wrap.BackgroundTransparency = 1
    local lbl = Instance.new("TextLabel", wrap)
    lbl.Size = UDim2.new(0.4,0,1,0) lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium lbl.Text = labelText
    lbl.TextColor3 = TK.THEME.TextDim lbl.TextSize = 13 lbl.TextXAlignment = Enum.TextXAlignment.Left
    local btn = Instance.new("TextButton", wrap)
    btn.Size = UDim2.new(0.6,-10,0,24) btn.Position = UDim2.new(0.4,10,0.5,-12)
    btn.BackgroundColor3 = TK.THEME.Row btn.Text = " "..tostring(defaultVal)
    btn.TextColor3 = TK.THEME.Text btn.Font = Enum.Font.GothamMedium btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left btn.BorderSizePixel = 0
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,6)
    Instance.new("UIStroke",btn).Color=TK.THEME.Border
    local arrow = Instance.new("TextLabel", btn)
    arrow.Size = UDim2.new(0,20,1,0) arrow.Position = UDim2.new(1,-20,0,0)
    arrow.BackgroundTransparency = 1 arrow.Text = "▼"
    arrow.TextColor3 = TK.THEME.TextDim arrow.Font = Enum.Font.Gotham arrow.TextSize = 10
    local list = Instance.new("Frame", wrap)
    list.Size = UDim2.new(0.6,-10,0,0) list.Position = UDim2.new(0.4,10,1,4)
    list.BackgroundColor3 = TK.THEME.Card list.BorderSizePixel = 0
    list.ClipsDescendants = true list.Visible = false
    Instance.new("UICorner",list).CornerRadius=UDim.new(0,6)
    Instance.new("UIStroke",list).Color=TK.THEME.Border
    local layout = Instance.new("UIListLayout", list)
    layout.Padding = UDim.new(0,2) layout.SortOrder = Enum.SortOrder.LayoutOrder
    local currentVal = defaultVal
    local isOpen = false
    local function toggle(v)
        isOpen = v
        if v then
            list.Visible = true
            TK.Tween:Create(list,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{Size=UDim2.new(0.6,-10,0,#options*26 + 4)}):Play()
            TK.Tween:Create(arrow,TweenInfo.new(0.2),{Rotation=180}):Play()
        else
            TK.Tween:Create(list,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{Size=UDim2.new(0.6,-10,0,0)}):Play()
            TK.Tween:Create(arrow,TweenInfo.new(0.2),{Rotation=0}):Play()
            task.delay(0.2, function() if not isOpen then list.Visible = false end end)
        end
    end
    TK.addConn(btn.MouseButton1Click:Connect(function() toggle(not isOpen) end))
    for _, opt in ipairs(options) do
        local oBtn = Instance.new("TextButton", list)
        oBtn.Size = UDim2.new(1,0,0,24) oBtn.BackgroundTransparency = 1
        oBtn.Text = " "..tostring(opt) oBtn.TextColor3 = TK.THEME.TextDim
        oBtn.Font = Enum.Font.GothamMedium oBtn.TextSize = 12
        oBtn.TextXAlignment = Enum.TextXAlignment.Left
        oBtn.MouseEnter:Connect(function() oBtn.BackgroundColor3=TK.THEME.RowHover end)
        oBtn.MouseLeave:Connect(function() oBtn.BackgroundColor3=TK.THEME.Card end)
        TK.addConn(oBtn.MouseButton1Click:Connect(function()
            currentVal = opt btn.Text = " "..tostring(opt)
            toggle(false) if callback then pcall(callback, opt) end
        end))
    end
    return {Get=function() return currentVal end, Set=function(v) currentVal=v btn.Text=" "..tostring(v) end}
end

function TK.createSlider(parent,yPos,labelText,minVal,maxVal,defaultVal,suffix,callback)
    local wrap=Instance.new("Frame",parent)
    wrap.Size=UDim2.new(1,0,0,42) wrap.Position=UDim2.new(0,0,0,yPos)
    wrap.BackgroundTransparency=1
    local title=Instance.new("TextLabel",wrap)
    title.Size=UDim2.new(0.7,0,0,16) title.BackgroundTransparency=1
    title.Font=Enum.Font.GothamMedium title.Text=labelText
    title.TextColor3=TK.THEME.TextDim title.TextSize=13 title.TextXAlignment=Enum.TextXAlignment.Left
    local valueLabel=Instance.new("TextLabel",wrap)
    valueLabel.Size=UDim2.new(0.3,0,0,16) valueLabel.Position=UDim2.new(0.7,0,0,0)
    valueLabel.BackgroundTransparency=1 valueLabel.Font=Enum.Font.GothamMedium
    valueLabel.Text=string.format("%.0f",defaultVal)..suffix
    valueLabel.TextColor3=TK.THEME.TextDim valueLabel.TextSize=13 valueLabel.TextXAlignment=Enum.TextXAlignment.Right
    local bar=Instance.new("TextButton",wrap)
    bar.Size=UDim2.new(1,0,0,6) bar.Position=UDim2.new(0,0,0,24)
    bar.BackgroundColor3=TK.THEME.BarBg bar.Text="" bar.AutoButtonColor=false
    Instance.new("UICorner",bar).CornerRadius=UDim.new(1,0)
    local relScale=math.clamp((defaultVal-minVal)/(maxVal-minVal),0,1)
    local fill=Instance.new("Frame",bar)
    fill.Size=UDim2.new(relScale,0,1,0) fill.BackgroundColor3=TK.THEME.BarFill
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
    local knob=Instance.new("Frame",bar)
    knob.Size=UDim2.new(0,12,0,12) knob.Position=UDim2.new(relScale,-6,0.5,-6)
    knob.BackgroundColor3=TK.THEME.Text knob.BorderSizePixel=0
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)
    local isSliding=false
    local function update(inputX)
        local percent=math.clamp((inputX-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
        local val=math.floor(minVal+(maxVal-minVal)*percent + 0.5)
        valueLabel.Text=string.format("%.0f",val)..suffix
        fill.Size=UDim2.new(percent,0,1,0)
        knob.Position=UDim2.new(percent,-6,0.5,-6)
        if callback then pcall(callback,val) end
    end
    TK.addConn(bar.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then isSliding=true update(i.Position.X) end
    end))
    TK.addConn(TK.UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then isSliding=false end end))
    TK.addConn(TK.UIS.InputChanged:Connect(function(i)
        if isSliding and i.UserInputType==Enum.UserInputType.MouseMovement then update(i.Position.X) end
    end))
    return {Get=function() return tonumber(valueLabel.Text:match("[%d%.]+")) end}
end

function TK.createButton(parent,yPos,text,callback)
    local b=Instance.new("TextButton",parent)
    b.Size=UDim2.new(1,0,0,30) b.Position=UDim2.new(0,0,0,yPos)
    b.BackgroundColor3=TK.THEME.Card b.Text=text
    b.TextColor3=TK.THEME.Text b.Font=Enum.Font.GothamBold b.TextSize=13
    b.BorderSizePixel=0 b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    Instance.new("UIStroke",b).Color=TK.THEME.Border
    TK.addConn(b.MouseEnter:Connect(function() TK.Tween:Create(b,TweenInfo.new(0.1),{BackgroundColor3=TK.THEME.RowHover}):Play() end))
    TK.addConn(b.MouseLeave:Connect(function() TK.Tween:Create(b,TweenInfo.new(0.1),{BackgroundColor3=TK.THEME.Card}):Play() end))
    TK.addConn(b.MouseButton1Click:Connect(function() if callback then pcall(callback) end end))
    return b
end

function TK.addToggleBind(parent,yPos,label,default,cb,bindKey)
    local wrap=Instance.new("Frame",parent)
    wrap.Size=UDim2.new(1,0,0,30) wrap.Position=UDim2.new(0,0,0,yPos)
    wrap.BackgroundTransparency=1
    local chk=TK.createCheck(wrap,2,label,default,cb)
    chk.Container=wrap
    if bindKey then
        local btn=Instance.new("TextButton",wrap)
        btn.Size=UDim2.new(0,70,0,20) btn.Position=UDim2.new(1,-110,0.5,-10)
        btn.BackgroundColor3=TK.THEME.Card btn.Text=TK.bindName(TK.Binds[bindKey])
        btn.TextColor3=TK.THEME.TextDim btn.Font=Enum.Font.GothamMedium btn.TextSize=10
        btn.BorderSizePixel=0 btn.AutoButtonColor=false
        Instance.new("UICorner",btn).CornerRadius=UDim.new(0,5)
        Instance.new("UIStroke",btn).Color=TK.THEME.Border
        TK.bindButtons[bindKey]=btn
        TK.addConn(btn.MouseButton1Click:Connect(function()
            btn.Text="..." btn.TextColor3=TK.THEME.Accent
            TK.listeningBind=bindKey
        end))
    end
    TK.uiRefs[bindKey]=chk
    return chk
end

function TK.buildMovement()
    local c1,c2=TK.createPageColumns("Movement")
    TK.createHeader(c1,"Flight & Noclip")
    TK.addToggleBind(c1,28,"Fly",TK.FlyOn,function(s) if TK.setFly then TK.setFly(s) end TK.FlyOn=s end,"Fly")
    TK.createSlider(c1,58,"Fly Speed",10,200,TK.FlySpeed,"",function(v) TK.FlySpeed=v end)
    TK.addToggleBind(c1,106,"Noclip",TK.NoClipOn,function(s) TK.NoClipOn=s if TK.setNoClip then TK.setNoClip(s) end end,"NoClip")
    TK.addToggleBind(c1,134,"Click TP",TK.TPOn,function(s) TK.TPOn=s end,"TP")
    TK.createHeader(c2,"Ground Movement")
    TK.createCheck(c2,28,"Jump Enabled",TK.JumpOn,function(s) TK.JumpOn=s if TK.setJumpEnabled then TK.setJumpEnabled(s) end end)
    TK.createSlider(c2,54,"Jump Power",20,150,TK.JumpValue,"",function(v) TK.JumpValue=v if TK.JumpOn and TK.getHumanoid then local hum=TK.getHumanoid() if hum then pcall(function() hum.JumpPower=v hum.JumpHeight=v/7 end) end end end)
    TK.createCheck(c2,102,"Speed Enabled",TK.SpeedOn,function(s) TK.SpeedOn=s if TK.setSpeed then TK.setSpeed(s) end end)
    TK.createSlider(c2,128,"Walk Speed",16,60,TK.SpeedValue,"",function(v) TK.SpeedValue=v if TK.SpeedOn and TK.getHumanoid then local hum=TK.getHumanoid() if hum then hum.WalkSpeed=v end end end)
    TK.createButton(c2,176,"Teleport to Mouse",function() if TK.teleportToMouse then TK.teleportToMouse() end end)
end

function TK.buildCombat()
    local c1,c2=TK.createPageColumns("Combat")
    TK.createHeader(c1,"Trigger Bot")
    TK.createCheck(c1,28,"Trigger Bot",TK.TriggerBotOn,function(s) TK.TriggerBotOn=s end)
    TK.createSlider(c1,54,"Range",5,30,TK.TriggerRange,"m",function(v) TK.TriggerRange=v end)
    TK.createCheck(c1,102,"TP Kill",TK.TPKillOn,function(s) TK.TPKillOn=s end)
    TK.createHeader(c2,"Utilities")
    TK.createCheck(c2,28,"Auto Throw Bomb",TK.AutoThrowOn,function(s) TK.AutoThrowOn=s end)
    TK.createCheck(c2,52,"Anti Flash",TK.AntiFlashOn,function(s) TK.AntiFlashOn=s if TK.setAntiFlash then TK.setAntiFlash(s) end end)
end

function TK.buildVisuals()
    local c1,c2=TK.createPageColumns("Visuals")
    TK.createHeader(c1,"ESP Settings")
    TK.createCheck(c1,28,"Player ESP",TK.EspOn,function(s) TK.EspOn=s if not s and TK.clearEsp then TK.clearEsp() end end)
    TK.createSlider(c1,54,"Max Distance",50,2000,TK.EspMaxDistance,"m",function(v) TK.EspMaxDistance=v end)
    TK.createDropdown(c1, 100, "ESP Toggle", {"Boxes", "Names", "Health"}, "Boxes", function(val)
        if val == "Boxes" then TK.EspBox = not TK.EspBox
        elseif val == "Names" then TK.EspName = not TK.EspName
        elseif val == "Health" then TK.EspHealth = not TK.EspHealth end
    end)
    TK.createHeader(c2,"Camera & Light")
    TK.addToggleBind(c2,28,"Freecam",TK.FreecamOn,function(s) TK.FreecamOn=s if TK.setFreecam then TK.setFreecam(s) end end,"Freecam")
    TK.createSlider(c2,56,"Camera Speed",10,200,TK.FreecamSpeed,"",function(v) TK.FreecamSpeed=v end)
    TK.addToggleBind(c2,104,"Fullbright",TK.FullbrightOn,function(s) TK.FullbrightOn=s if TK.setFullbright then TK.setFullbright(s) end end,"Fullbright")
    TK.createSlider(c2,132,"Brightness",1,10,TK.FullbrightBrightness,"",function(v) TK.FullbrightBrightness=v if TK.FullbrightOn and TK.Lighting then pcall(function() TK.Lighting.Brightness=v end) end end)
end

function TK.buildMisc()
    local c1,c2=TK.createPageColumns("Misc")
    TK.createHeader(c1,"Character")
    TK.createCheck(c1,28,"Emote While Running",TK.EmoteRunOn,function(s) TK.EmoteRunOn=s if TK.setEmoteRun then TK.setEmoteRun(s) end end)
    TK.createCheck(c1,52,"Show Binds",TK.KeyListOn,function(s) TK.KeyListOn=s if TK.keyFrame then TK.keyFrame.Visible=s end end)
    TK.createHeader(c2,"Client")
    TK.createCheck(c2,28,"FPS Boost",TK.FpsBoostOn,function(s) TK.FpsBoostOn=s if TK.setFpsBoost then TK.setFpsBoost(s) end end)
    TK.createButton(c2,56,"Rejoin",function() game:GetService("TeleportService"):Teleport(game.PlaceId, TK.plr) end)
end

TK.buildMovement()
TK.buildCombat()
TK.buildVisuals()
TK.buildMisc()

TK.setTab(1)
