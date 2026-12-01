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

TK.VERSION = "v4.1"
TK.EXECUTOR = "Unknown"
pcall(function() if identifyexecutor then TK.EXECUTOR = identifyexecutor() end end)

TK.FlyOn=false TK.NoClipOn=false TK.JumpOn=true TK.JumpValue=55
TK.SpeedOn=false TK.SpeedValue=24 TK.TriggerBotOn=false TK.TriggerRange=12
TK.AutoThrowOn=false TK.AntiFlashOn=false TK.EmoteRunOn=false
TK.EspOn=false TK.EspMode=1 TK.FreecamOn=false TK.FullbrightOn=false
TK.FlySpeed=60 TK.FreecamSpeed=50 TK.FullbrightBrightness=3
TK.currentTab=1 TK.menuOpen=true
TK.Binds={Fly=Enum.KeyCode.F,NoClip=Enum.KeyCode.V,Fullbright=Enum.KeyCode.Z,Freecam=Enum.KeyCode.G}
TK.bindButtons={} TK.uiRefs={} TK.listeningBind=nil
TK.espData={} TK.savedCollisions={}
TK.freecamPos=Vector3.zero TK.freecamRotX=0 TK.freecamRotY=0 TK.freecamSavedPosition=nil
TK.fbProps={Ambient=Color3.fromRGB(178,178,178),OutdoorAmbient=Color3.fromRGB(178,178,178),Brightness=3,FogEnd=1e6,FogStart=1e6,GlobalShadows=false,EnvironmentDiffuseScale=1,EnvironmentSpecularScale=1,ClockTime=14}
TK.antiFlashConnections={} TK.triggerLastAttack=0
TK.emoteConn=nil TK.savedEmoteId=nil TK.emoteAnimConn=nil
TK.baseWalk=nil TK.voidSnapshot=nil TK.safePos=nil TK.flyDesired=nil TK.fpsBoostSaved=nil TK.fbOriginal=nil
TK.flyAutoNoClip=false
TK.connections = {}

TK.THEME = {Bg=Color3.fromRGB(11,11,13),Sidebar=Color3.fromRGB(14,14,17),Card=Color3.fromRGB(18,18,22),CardBorder=Color3.fromRGB(34,34,40),Row=Color3.fromRGB(24,24,28),RowHover=Color3.fromRGB(30,30,36),ControlBg=Color3.fromRGB(32,32,38),Text=Color3.fromRGB(235,235,240),TextDim=Color3.fromRGB(125,125,136),Accent=Color3.fromRGB(255,255,255),Border=Color3.fromRGB(34,34,40),SwitchOn=Color3.fromRGB(235,235,240),SwitchOff=Color3.fromRGB(50,50,58),BarBg=Color3.fromRGB(24,24,28),BarFill=Color3.fromRGB(200,200,210)}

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
MainFrame.Size=UDim2.new(0,750,0,550)
MainFrame.Position=UDim2.new(0.5,-375,0.5,-275)
MainFrame.BackgroundColor3=TK.THEME.Bg MainFrame.BorderSizePixel=0
MainFrame.ClipsDescendants=false MainFrame.Parent=gui
MainFrame.Visible=TK.menuOpen
TK.main=MainFrame
Instance.new("UICorner",MainFrame).CornerRadius=UDim.new(0,16)
local MainStroke=Instance.new("UIStroke",MainFrame) MainStroke.Thickness=1.5 MainStroke.Color=TK.THEME.Border

function TK.toggleMenu(force)
    local target = force or (not TK.menuOpen)
    TK.menuOpen = target
    if target then
        MainFrame.Visible = true
        MainFrame.BackgroundTransparency = 0.4
        TK.Tween:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back), {BackgroundTransparency=0}):Play()
    else
        local t = TK.Tween:Create(MainFrame, TweenInfo.new(0.2), {BackgroundTransparency=0.5})
        t.Completed:Connect(function() if not TK.menuOpen then MainFrame.Visible = false end MainFrame.BackgroundTransparency = 0 end)
        t:Play()
    end
end

local drag, ds, sp = false, nil, nil
addConn(MainFrame.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true ds=i.Position sp=MainFrame.Position end end))
addConn(TK.UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end))
addConn(TK.UIS.InputChanged:Connect(function(i) if drag and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-ds MainFrame.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end))

-- Watermark
local wmGui=Instance.new("ScreenGui", targetParent)
wmGui.Name="tk_watermark" wmGui.ResetOnSpawn=false wmGui.DisplayOrder=150
local wmFrame=Instance.new("Frame", wmGui)
wmFrame.Size=UDim2.new(0,380,0,32) wmFrame.Position=UDim2.new(0,12,0,12)
wmFrame.BackgroundColor3=TK.THEME.Bg Instance.new("UICorner",wmFrame).CornerRadius=UDim.new(1,0)
Instance.new("UIStroke",wmFrame).Color=TK.THEME.Border
local wmText=Instance.new("TextLabel", wmFrame)
wmText.Size=UDim2.new(1,-20,1,0) wmText.Position=UDim2.new(0,16,0,0) wmText.BackgroundTransparency=1
wmText.Font=Enum.Font.GothamBold wmText.TextSize=12 wmText.TextColor3=TK.THEME.Text wmText.TextXAlignment=Enum.TextXAlignment.Left
wmText.Text = "Tolka | Loading..."
task.spawn(function() while true do task.wait(1) local fps=math.floor(workspace:GetRealPhysicsFPS()) local ping=0 pcall(function() ping=math.floor(TK.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end) wmText.Text=string.format("Tolka | %d FPS | %d ms | %s",fps,ping,TK.EXECUTOR) end end)
local wmDrag,wmStart=false,nil
addConn(wmFrame.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then wmDrag=true wmStart=i.Position-wmFrame.AbsolutePosition end end))
addConn(TK.UIS.InputChanged:Connect(function(i) if wmDrag and i.UserInputType==Enum.UserInputType.MouseMovement then wmFrame.Position=UDim2.fromOffset(i.Position.X-wmStart.X,i.Position.Y-wmStart.Y) end end))
addConn(TK.UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then wmDrag=false end end))

-- Sidebar & Tabs
local Sidebar=Instance.new("Frame",MainFrame) Sidebar.Size=UDim2.new(0,165,1,0) Sidebar.BackgroundColor3=TK.THEME.Sidebar
Instance.new("UICorner",Sidebar).CornerRadius=UDim.new(0,16)
local TabContainer=Instance.new("Frame",Sidebar) TabContainer.Size=UDim2.new(1,-16,0,370) TabContainer.Position=UDim2.new(0,18,0,58) TabContainer.BackgroundTransparency=1
Instance.new("UIListLayout",TabContainer).Padding=UDim.new(0,6)
local ContentHost=Instance.new("Frame",MainFrame) ContentHost.Size=UDim2.new(1,-175,1,-24) ContentHost.Position=UDim2.new(0,170,0,14) ContentHost.BackgroundTransparency=1
local PageTitle=Instance.new("TextLabel",ContentHost) PageTitle.Size=UDim2.new(1,-50,0,22) PageTitle.BackgroundTransparency=1 PageTitle.Font=Enum.Font.GothamBold PageTitle.Text="Movement" PageTitle.TextColor3=TK.THEME.Accent PageTitle.TextSize=16 PageTitle.TextXAlignment=Enum.TextXAlignment.Left

TK.Pages = {} TK.TabButtons = {} TK.categories = {{name="Movement"},{name="Combat"},{name="Visuals"},{name="Misc"}}
for i,cat in ipairs(TK.categories) do
    local btn=Instance.new("TextButton",TabContainer) btn.Size=UDim2.new(1,0,0,26) btn.BackgroundTransparency=1
    btn.Font=(i==1) and Enum.Font.GothamBold or Enum.Font.GothamMedium btn.Text=cat.name btn.TextColor3=(i==1) and TK.THEME.Accent or TK.THEME.TextDim btn.TextSize=14 btn.TextXAlignment=Enum.TextXAlignment.Left
    addConn(btn.MouseButton1Click:Connect(function() if TK.setTab then TK.setTab(i) end end))
    addConn(btn.MouseEnter:Connect(function() if TK.currentTab~=i then btn.TextColor3=TK.THEME.Text end end))
    addConn(btn.MouseLeave:Connect(function() if TK.currentTab~=i then btn.TextColor3=TK.THEME.TextDim end end))
    TK.TabButtons[i]=btn
end

function TK.setTab(idx)
    TK.currentTab=idx for i,btn in pairs(TK.TabButtons) do local cur=(i==idx) btn.TextColor3=cur and TK.THEME.Accent or TK.THEME.TextDim btn.Font=cur and Enum.Font.GothamBold or Enum.Font.GothamMedium end
    for name,data in pairs(TK.Pages) do data.Page.Visible=(TK.categories[idx] and TK.categories[idx].name==name) end
    if TK.categories[idx] then PageTitle.Text=TK.categories[idx].name end
end
TK.setTab(1)
