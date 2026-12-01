local G = getgenv()
G.TK = G.TK or {}
local TK = G.TK
local MYTK = TK

TK.Players = game:GetService("Players")
TK.RunService = game:GetService("RunService")
TK.UIS = game:GetService("UserInputService")
TK.Lighting = game:GetService("Lighting")
TK.Tween = game:GetService("TweenService")
TK.Stats = game:GetService("Stats")
TK.plr = TK.Players.LocalPlayer
TK.cam = workspace.CurrentCamera
TK.mouse = TK.plr:GetMouse()
TK.VERSION = "v2.5"
TK.EXECUTOR = "Unknown"
TK.BRANCH = "Releas"

pcall(function()
    if identifyexecutor then
        local raw = identifyexecutor()
        if type(raw) == "string" and raw ~= "" then
            local name, ver = raw:match("^([%w_%-%.]+)%s*(.*)$")
            TK.EXECUTOR = name or raw
            if ver and ver ~= "" then TK.BRANCH = ver end
        end
    end
end)

TK.FlyOn=false TK.NoClipOn=false TK.TPOn=false
TK.JumpOn=true TK.JumpValue=55
TK.SpeedOn=false TK.SpeedValue=24
TK.TPKillOn=false TK.TriggerBotOn=false TK.TriggerRange=12
TK.AutoThrowOn=false TK.AntiFlashOn=false TK.EmoteRunOn=false
TK.EspOn=false TK.EspMode=1 TK.EspMaxDistance=500
TK.EspBox=true TK.EspName=true TK.EspHealth=true TK.EspTracer=false
TK.KeyListOn=false TK.FreecamOn=false TK.FullbrightOn=false TK.FpsBoostOn=false
TK.FlySpeed=60 TK.FreecamSpeed=50 TK.FullbrightBrightness=3
TK.currentTab=1 TK.UNLOADED=false TK.menuOpen=true
TK.Binds={Fly=Enum.KeyCode.F,NoClip=Enum.KeyCode.V,TP=Enum.UserInputType.MouseButton3,Fullbright=Enum.KeyCode.Z,Freecam=Enum.KeyCode.G}
TK.bindButtons={} TK.uiRefs={} TK.listeningBind=nil
TK.espData={} TK.savedCollisions={}
TK.freecamPos=Vector3.zero TK.freecamRotX=0 TK.freecamRotY=0 TK.freecamSavedPosition=nil
TK.fbProps={Ambient=Color3.fromRGB(178,178,178),OutdoorAmbient=Color3.fromRGB(178,178,178),Brightness=3,FogEnd=1e6,FogStart=1e6,GlobalShadows=false,EnvironmentDiffuseScale=1,EnvironmentSpecularScale=1,ClockTime=14}
TK.antiFlashConnections={} TK.triggerLastAttack=0
TK.emoteConn=nil TK.savedEmoteId=nil TK.emoteAnimConn=nil
TK.baseWalk=nil TK.voidSnapshot=nil TK.safePos=nil TK.flyDesired=nil TK.fpsBoostSaved=nil TK.fbOriginal=nil
TK.flyAutoNoClip=false
TK.HUNTER_COLOR = Color3.fromRGB(255,60,60)
TK.connections = {}
TK.loaders = {}
TK.themedControls = {}

TK.THEMES = {
    Dark={Bg=Color3.fromRGB(11,11,13),Sidebar=Color3.fromRGB(14,14,17),Card=Color3.fromRGB(18,18,22),CardBorder=Color3.fromRGB(34,34,40),Row=Color3.fromRGB(24,24,28),RowHover=Color3.fromRGB(30,30,36),ControlBg=Color3.fromRGB(32,32,38),Text=Color3.fromRGB(235,235,240),TextDim=Color3.fromRGB(125,125,136),Accent=Color3.fromRGB(255,255,255),Border=Color3.fromRGB(34,34,40),SwitchOn=Color3.fromRGB(235,235,240),SwitchOff=Color3.fromRGB(50,50,58),BarBg=Color3.fromRGB(24,24,28),BarFill=Color3.fromRGB(200,200,210)},
    Graphite={Bg=Color3.fromRGB(20,21,24),Sidebar=Color3.fromRGB(25,26,30),Card=Color3.fromRGB(31,32,37),CardBorder=Color3.fromRGB(48,50,57),Row=Color3.fromRGB(38,39,45),RowHover=Color3.fromRGB(46,47,54),ControlBg=Color3.fromRGB(50,51,58),Text=Color3.fromRGB(230,231,236),TextDim=Color3.fromRGB(150,152,162),Accent=Color3.fromRGB(140,170,255),Border=Color3.fromRGB(48,50,57),SwitchOn=Color3.fromRGB(140,170,255),SwitchOff=Color3.fromRGB(70,72,80),BarBg=Color3.fromRGB(38,39,45),BarFill=Color3.fromRGB(140,170,255)},
    White={Bg=Color3.fromRGB(240,240,245),Sidebar=Color3.fromRGB(228,228,235),Card=Color3.fromRGB(250,250,255),CardBorder=Color3.fromRGB(200,200,215),Row=Color3.fromRGB(235,235,242),RowHover=Color3.fromRGB(225,225,235),ControlBg=Color3.fromRGB(210,210,222),Text=Color3.fromRGB(30,30,40),TextDim=Color3.fromRGB(110,110,125),Accent=Color3.fromRGB(110,90,230),Border=Color3.fromRGB(200,200,215),SwitchOn=Color3.fromRGB(110,90,230),SwitchOff=Color3.fromRGB(170,170,185),BarBg=Color3.fromRGB(210,210,222),BarFill=Color3.fromRGB(110,90,230)},
    Stone={Bg=Color3.fromRGB(38,36,34),Sidebar=Color3.fromRGB(48,46,44),Card=Color3.fromRGB(56,53,50),CardBorder=Color3.fromRGB(78,74,70),Row=Color3.fromRGB(64,60,57),RowHover=Color3.fromRGB(75,71,67),ControlBg=Color3.fromRGB(80,75,70),Text=Color3.fromRGB(220,215,205),TextDim=Color3.fromRGB(160,152,140),Accent=Color3.fromRGB(210,160,90),Border=Color3.fromRGB(85,80,75),SwitchOn=Color3.fromRGB(210,160,90),SwitchOff=Color3.fromRGB(90,85,80),BarBg=Color3.fromRGB(64,60,57),BarFill=Color3.fromRGB(210,160,90)},
}
TK.THEME = {}
for k,v in pairs(TK.THEMES.Dark) do TK.THEME[k]=v end
TK.currentTheme = "Dark"
TK.themeOrder = {"Dark","Graphite","White","Stone"}

local function addConn(c) table.insert(TK.connections, c) return c end
TK.addConn = addConn

local targetParent = (gethui and gethui()) or (syn and syn.protect_gui and game:GetService("CoreGui")) or TK.plr:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name="tk_ui_main" gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.DisplayOrder=100
gui.Parent=targetParent
TK.gui=gui

local MainFrame = Instance.new("Frame")
MainFrame.Name="MainFrame"
MainFrame.Size=UDim2.new(0,690,0,520)
MainFrame.Position=UDim2.new(0.5,-345,0.5,-260)
MainFrame.BackgroundColor3=TK.THEME.Bg MainFrame.BorderSizePixel=0
MainFrame.ClipsDescendants=false MainFrame.Parent=gui
MainFrame.Visible=TK.menuOpen
TK.main=MainFrame
Instance.new("UICorner",MainFrame).CornerRadius=UDim.new(0,16)
local MainStroke=Instance.new("UIStroke",MainFrame) MainStroke.Thickness=1.5 MainStroke.Color=TK.THEME.Border
TK.mainStroke=MainStroke

function TK.toggleMenu(force)
    if TK.menuAnimating then return end
    local target = force
    if target == nil then target = not TK.menuOpen end
    if target == TK.menuOpen and TK.main.Visible then return end
    TK.menuOpen = target
    TK.menuAnimating = true
    if target then
        TK.main.Visible = true
        TK.main.BackgroundTransparency = 0.4
        TK.Tween:Create(TK.main, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency=0}):Play()
        task.delay(0.25, function() TK.menuAnimating = false end)
    else
        local t = TK.Tween:Create(TK.main, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency=0.5})
        t:Play()
        t.Completed:Connect(function()
            if not TK.menuOpen then TK.main.Visible = false end
            TK.main.BackgroundTransparency = 0
            TK.menuAnimating = false
        end)
    end
end

local HeaderDragBar=Instance.new("Frame",MainFrame)
HeaderDragBar.Size=UDim2.new(1,0,0,36) HeaderDragBar.BackgroundTransparency=1 HeaderDragBar.ZIndex=3
local dragging,dragStart,startPos=false,nil,nil
addConn(HeaderDragBar.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true dragStart=i.Position startPos=MainFrame.Position end
end))
addConn(TK.UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end))
addConn(TK.UIS.InputChanged:Connect(function(i)
    if dragging and i.UserInputType==Enum.UserInputType.MouseMovement then
        local d=i.Position-dragStart
        MainFrame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end))

local wmGui=Instance.new("ScreenGui")
wmGui.Name="tk_watermark" wmGui.ResetOnSpawn=false wmGui.DisplayOrder=150
wmGui.Parent=targetParent
TK.wmGui=wmGui
local wmFrame=Instance.new("Frame",wmGui)
wmFrame.Size=UDim2.new(0,380,0,32) wmFrame.Position=UDim2.new(0,12,0,12)
wmFrame.BackgroundColor3=TK.THEME.Bg wmFrame.BorderSizePixel=0 wmFrame.Active=true
Instance.new("UICorner",wmFrame).CornerRadius=UDim.new(1,0)
local wmStroke=Instance.new("UIStroke",wmFrame) wmStroke.Color=TK.THEME.Border wmStroke.Thickness=1.5
TK.wmFrame=wmFrame TK.wmStroke=wmStroke
local wmAccent=Instance.new("Frame",wmFrame)
wmAccent.Size=UDim2.new(0,4,1,-12) wmAccent.Position=UDim2.new(0,8,0,6)
wmAccent.BackgroundColor3=TK.THEME.Accent wmAccent.BorderSizePixel=0
Instance.new("UICorner",wmAccent).CornerRadius=UDim.new(1,0)
TK.wmAccent=wmAccent
local wmText=Instance.new("TextLabel",wmFrame)
wmText.Size=UDim2.new(1,-20,1,0) wmText.Position=UDim2.new(0,16,0,0)
wmText.BackgroundTransparency=1 wmText.Font=Enum.Font.GothamBold
wmText.TextSize=12 wmText.TextColor3=TK.THEME.Text
wmText.TextXAlignment=Enum.TextXAlignment.Left
wmText.Text="Tolka | Loading..."
TK.wmText=wmText

local wmDrag,wmStart=false,nil
addConn(wmFrame.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then wmDrag=true wmStart=i.Position-wmFrame.AbsolutePosition end
end))
addConn(TK.UIS.InputChanged:Connect(function(i)
    if wmDrag and i.UserInputType==Enum.UserInputType.MouseMovement then
        wmFrame.Position=UDim2.fromOffset(i.Position.X-wmStart.X,i.Position.Y-wmStart.Y)
    end
end))
addConn(TK.UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then wmDrag=false end end))

task.spawn(function()
    while true do
        if getgenv().TK ~= MYTK or TK.UNLOADED then break end
        task.wait(1)
        local okFps,fps=pcall(function() return math.floor(workspace:GetRealPhysicsFPS()) end)
        if not okFps or not fps or fps<1 then fps=60 end
        local ping=0
        pcall(function()
            local stats=TK.Stats.Network.ServerStatsItem["Data Ping"]
            if stats then ping=math.floor(stats:GetValue()) end
        end)
        wmText.Text=string.format("Tolka | %d FPS | %d ms | %s | %s", fps, ping, TK.BRANCH, TK.EXECUTOR)
    end
end)

local Sidebar=Instance.new("Frame",MainFrame)
Sidebar.Size=UDim2.new(0,155,1,0) Sidebar.BackgroundColor3=TK.THEME.Sidebar Sidebar.BorderSizePixel=0
Instance.new("UICorner",Sidebar).CornerRadius=UDim.new(0,16)
TK.sidebar=Sidebar

local logoIcon=Instance.new("TextLabel",Sidebar)
logoIcon.Size=UDim2.new(0,24,0,24) logoIcon.Position=UDim2.new(0,16,0,17)
logoIcon.BackgroundColor3=TK.THEME.Accent logoIcon.Text="T"
logoIcon.TextColor3=TK.THEME.Bg logoIcon.Font=Enum.Font.GothamBlack
logoIcon.TextSize=14 logoIcon.BorderSizePixel=0
Instance.new("UICorner",logoIcon).CornerRadius=UDim.new(0,6)
TK.logoIcon=logoIcon

local TabContainer=Instance.new("Frame",Sidebar)
TabContainer.Size=UDim2.new(1,-16,0,370) TabContainer.Position=UDim2.new(0,18,0,58)
TabContainer.BackgroundTransparency=1
Instance.new("UIListLayout",TabContainer).Padding=UDim.new(0,6)
TK.tabContainer=TabContainer

local ContentHost=Instance.new("Frame",MainFrame)
ContentHost.Size=UDim2.new(1,-165,1,-24) ContentHost.Position=UDim2.new(0,160,0,14)
ContentHost.BackgroundTransparency=1
TK.content=ContentHost

local PageTitle=Instance.new("TextLabel",ContentHost)
PageTitle.Size=UDim2.new(1,-50,0,22) PageTitle.BackgroundTransparency=1
PageTitle.Font=Enum.Font.GothamBold PageTitle.Text="Movement" PageTitle.TextColor3=TK.THEME.Accent PageTitle.TextSize=16
PageTitle.TextXAlignment=Enum.TextXAlignment.Left
TK.pageTitle=PageTitle

local GearBtn=Instance.new("TextButton",ContentHost)
GearBtn.Size=UDim2.new(0,30,0,30) GearBtn.Position=UDim2.new(1,-30,0,-4)
GearBtn.BackgroundColor3=TK.THEME.Card GearBtn.Text="⚙"
GearBtn.TextColor3=TK.THEME.TextDim GearBtn.Font=Enum.Font.GothamBold GearBtn.TextSize=18
GearBtn.BorderSizePixel=0 GearBtn.AutoButtonColor=false GearBtn.ZIndex=50
Instance.new("UICorner",GearBtn).CornerRadius=UDim.new(0,8)
addConn(GearBtn.MouseButton1Click:Connect(function() if TK.settingsPanel then TK.settingsPanel.Visible=not TK.settingsPanel.Visible end end))

TK.Pages = {}
TK.TabButtons = {}
TK.categories = {{name="Movement"},{name="Combat"},{name="Visuals"},{name="Misc"}}
for i,cat in ipairs(TK.categories) do
    local btn=Instance.new("TextButton",TabContainer)
    btn.Size=UDim2.new(1,0,0,26) btn.BackgroundTransparency=1
    btn.Font=(i==1) and Enum.Font.GothamBold or Enum.Font.GothamMedium
    btn.Text=cat.name btn.TextColor3=(i==1) and TK.THEME.Accent or TK.THEME.TextDim
    btn.TextSize=14 btn.TextXAlignment=Enum.TextXAlignment.Left
    addConn(btn.MouseButton1Click:Connect(function() if TK.setTab then TK.setTab(i) end end))
    addConn(btn.MouseEnter:Connect(function()
        if TK.currentTab~=i then TK.Tween:Create(btn,TweenInfo.new(0.15),{TextColor3=TK.THEME.Text}):Play() end
    end))
    addConn(btn.MouseLeave:Connect(function()
        if TK.currentTab~=i then TK.Tween:Create(btn,TweenInfo.new(0.15),{TextColor3=TK.THEME.TextDim}):Play() end
    end))
    TK.TabButtons[i]=btn
end

function TK.setTab(idx)
    TK.currentTab=idx
    for i,btn in pairs(TK.TabButtons) do
        local cur=(i==idx)
        TK.Tween:Create(btn,TweenInfo.new(0.18),{TextColor3=cur and TK.THEME.Accent or TK.THEME.TextDim}):Play()
        btn.Font=cur and Enum.Font.GothamBold or Enum.Font.GothamMedium
    end
    for name,data in pairs(TK.Pages) do
        data.Page.Visible=(TK.categories[idx] and TK.categories[idx].name==name)
    end
    if TK.categories[idx] then TK.pageTitle.Text=TK.categories[idx].name end
end
TK.setTab(1)

function TK.applyTheme(name)
    if not TK.THEMES[name] then return end
    TK.currentTheme=name
    for k,v in pairs(TK.THEMES[name]) do TK.THEME[k]=v end
    TK.main.BackgroundColor3=TK.THEME.Bg TK.mainStroke.Color=TK.THEME.Border
    TK.sidebar.BackgroundColor3=TK.THEME.Sidebar
    TK.logoIcon.BackgroundColor3=TK.THEME.Accent TK.logoIcon.TextColor3=TK.THEME.Bg
    if TK.wmFrame then TK.wmFrame.BackgroundColor3=TK.THEME.Bg TK.wmStroke.Color=TK.THEME.Border TK.wmAccent.BackgroundColor3=TK.THEME.Accent TK.wmText.TextColor3=TK.THEME.Text end
    for i,btn in pairs(TK.TabButtons) do
        local cur=(i==TK.currentTab)
        btn.TextColor3=cur and TK.THEME.Accent or TK.THEME.TextDim
    end
    for _,rec in ipairs(TK.themedControls) do
        if rec.obj and rec.obj.Parent and (not rec.cond or rec.cond()) then pcall(function() rec.obj[rec.prop] = TK.THEME[rec.key] end) end
    end
    if TK.settingsPanel then TK.settingsPanel.BackgroundColor3=TK.THEME.Bg TK.setStroke.Color=TK.THEME.Border TK.setHeader.BackgroundColor3=TK.THEME.Card TK.setTitle.TextColor3=TK.THEME.Accent TK.setCredits.TextColor3=TK.THEME.Text TK.setCredits2.TextColor3=TK.THEME.TextDim TK.themeLabel.TextColor3=TK.THEME.Text TK.closeSettings.BackgroundColor3=TK.THEME.Card TK.closeSettings.TextColor3=TK.THEME.Text end
    if TK.keyFrame then TK.keyFrame.BackgroundColor3=TK.THEME.Bg TK.keyTitle.BackgroundColor3=TK.THEME.Sidebar TK.keyTitleTxt.TextColor3=TK.THEME.TextDim end
    if TK.setThemeFill then TK.setThemeFill(name) end
end

local SettingsPanel=Instance.new("Frame",MainFrame)
SettingsPanel.Size=UDim2.new(0,360,0,360) SettingsPanel.Position=UDim2.new(0.5,-180,0.5,-180)
SettingsPanel.BackgroundColor3=TK.THEME.Bg SettingsPanel.BorderSizePixel=0
SettingsPanel.ZIndex=500 SettingsPanel.Visible=false SettingsPanel.Active=true
Instance.new("UICorner",SettingsPanel).CornerRadius=UDim.new(0,16)
local SetStroke=Instance.new("UIStroke",SettingsPanel) SetStroke.Color=TK.THEME.Border
TK.settingsPanel=SettingsPanel TK.setStroke=SetStroke
local SetHeader=Instance.new("Frame",SettingsPanel)
SetHeader.Size=UDim2.new(1,0,0,90) SetHeader.BackgroundColor3=TK.THEME.Card
SetHeader.BorderSizePixel=0 SetHeader.ZIndex=502
Instance.new("UICorner",SetHeader).CornerRadius=UDim.new(0,16)
TK.setHeader=SetHeader
local SetTitle=Instance.new("TextLabel",SetHeader)
SetTitle.Size=UDim2.new(1,-40,0,34) SetTitle.Position=UDim2.new(0,20,0,12)
SetTitle.BackgroundTransparency=1 SetTitle.Text="Tolkahack"
SetTitle.TextColor3=TK.THEME.Accent SetTitle.Font=Enum.Font.GothamBlack
SetTitle.TextSize=26 SetTitle.TextXAlignment=Enum.TextXAlignment.Left SetTitle.ZIndex=503
TK.setTitle=SetTitle
local SetCredits=Instance.new("TextLabel",SetHeader)
SetCredits.Size=UDim2.new(1,-40,0,14) SetCredits.Position=UDim2.new(0,20,0,48)
SetCredits.BackgroundTransparency=1 SetCredits.Text="Кодер: Prddox"
SetCredits.TextColor3=TK.THEME.Text SetCredits.Font=Enum.Font.Gotham
SetCredits.TextSize=11 SetCredits.TextXAlignment=Enum.TextXAlignment.Left SetCredits.ZIndex=503
TK.setCredits=SetCredits
local SetCredits2=Instance.new("TextLabel",SetHeader)
SetCredits2.Size=UDim2.new(1,-40,0,14) SetCredits2.Position=UDim2.new(0,20,0,62)
SetCredits2.BackgroundTransparency=1 SetCredits2.Text="Соавтор: makaroni"
SetCredits2.TextColor3=TK.THEME.TextDim SetCredits2.Font=Enum.Font.Gotham
SetCredits2.TextSize=11 SetCredits2.TextXAlignment=Enum.TextXAlignment.Left SetCredits2.ZIndex=503
TK.setCredits2=SetCredits2

local SetDrag,SetDragStart,SetStartPos=false,nil,nil
addConn(SetHeader.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 then SetDrag=true SetDragStart=i.Position SetStartPos=SettingsPanel.Position end
end))
addConn(TK.UIS.InputChanged:Connect(function(i)
    if SetDrag and i.UserInputType==Enum.UserInputType.MouseMovement then
        SettingsPanel.Position=UDim2.new(SetStartPos.X.Scale,SetStartPos.X.Offset+(i.Position-SetDragStart).X,SetStartPos.Y.Scale,SetStartPos.Y.Offset+(i.Position-SetDragStart).Y)
    end
end))
addConn(TK.UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then SetDrag=false end end))

local ThemeLabel=Instance.new("TextLabel",SettingsPanel)
ThemeLabel.Size=UDim2.new(1,-40,0,20) ThemeLabel.Position=UDim2.new(0,20,0,110)
ThemeLabel.BackgroundTransparency=1 ThemeLabel.Text="Theme"
ThemeLabel.TextColor3=TK.THEME.Text ThemeLabel.Font=Enum.Font.GothamBold
ThemeLabel.TextSize=12 ThemeLabel.TextXAlignment=Enum.TextXAlignment.Left ThemeLabel.ZIndex=502
TK.themeLabel=ThemeLabel

local themeButtonRow=Instance.new("Frame",SettingsPanel)
themeButtonRow.Size=UDim2.new(1,-40,0,30) themeButtonRow.Position=UDim2.new(0,20,0,136)
themeButtonRow.BackgroundTransparency=1 themeButtonRow.ZIndex=502
local themeButtonLayout=Instance.new("UIListLayout",themeButtonRow)
themeButtonLayout.FillDirection=Enum.FillDirection.Horizontal
themeButtonLayout.Padding=UDim.new(0,4) themeButtonLayout.SortOrder=Enum.SortOrder.LayoutOrder
TK.themeButtons={}
function TK.setThemeFill(name)
    for i,btn in ipairs(TK.themeButtons) do
        local active=(TK.themeOrder[i]==name)
        TK.Tween:Create(btn,TweenInfo.new(0.15),{BackgroundColor3=active and TK.THEME.Accent or TK.THEME.Row}):Play()
        local lbl=btn:FindFirstChildOfClass("TextLabel")
        if lbl then TK.Tween:Create(lbl,TweenInfo.new(0.15),{TextColor3=active and TK.THEME.Bg or TK.THEME.TextDim}):Play() end
    end
end
for i,name in ipairs(TK.themeOrder) do
    local b=Instance.new("TextButton",themeButtonRow)
    b.Size=UDim2.new(0.25,-3,1,0) b.BackgroundColor3=TK.THEME.Row
    b.Text="" b.AutoButtonColor=false b.BorderSizePixel=0 b.ZIndex=503
    Instance.new("UICorner",b).CornerRadius=UDim.new(1,0)
    Instance.new("UIStroke",b).Color=TK.THEME.Border
    local lbl=Instance.new("TextLabel",b)
    lbl.Size=UDim2.new(1,0,1,0) lbl.BackgroundTransparency=1
    lbl.Text=name lbl.Font=Enum.Font.GothamBold lbl.TextSize=11
    lbl.TextColor3=TK.THEME.TextDim lbl.ZIndex=504
    addConn(b.MouseButton1Click:Connect(function() TK.applyTheme(name) end))
    table.insert(TK.themeButtons,b)
end
TK.setThemeFill("Dark")

local UnloadBtn=Instance.new("TextButton",SettingsPanel)
UnloadBtn.Size=UDim2.new(1,-40,0,38) UnloadBtn.Position=UDim2.new(0,20,0,182)
UnloadBtn.BackgroundColor3=Color3.fromRGB(120,40,50) UnloadBtn.Text="Полная выгрузка скрипта"
UnloadBtn.TextColor3=Color3.fromRGB(255,200,200) UnloadBtn.Font=Enum.Font.GothamBold
UnloadBtn.TextSize=12 UnloadBtn.BorderSizePixel=0 UnloadBtn.ZIndex=502
Instance.new("UICorner",UnloadBtn).CornerRadius=UDim.new(0,8)
TK.unloadBtn=UnloadBtn
local CloseSettings=Instance.new("TextButton",SettingsPanel)
CloseSettings.Size=UDim2.new(1,-40,0,34) CloseSettings.Position=UDim2.new(0,20,1,-50)
CloseSettings.BackgroundColor3=TK.THEME.Card CloseSettings.Text="Закрыть"
CloseSettings.TextColor3=TK.THEME.Text CloseSettings.Font=Enum.Font.GothamBold
CloseSettings.TextSize=12 CloseSettings.BorderSizePixel=0 CloseSettings.ZIndex=502
Instance.new("UICorner",CloseSettings).CornerRadius=UDim.new(0,8)
TK.closeSettings=CloseSettings
addConn(CloseSettings.MouseButton1Click:Connect(function() SettingsPanel.Visible=false end))
