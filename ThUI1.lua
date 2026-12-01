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

TK.VERSION = "v5.0"
TK.EXECUTOR = "Unknown"
pcall(function() if identifyexecutor then TK.EXECUTOR = identifyexecutor() end end)

TK.FlyOn=false TK.NoClipOn=false TK.JumpOn=true TK.JumpValue=55
TK.SpeedOn=false TK.SpeedValue=24 TK.TriggerBotOn=false TK.TriggerRange=12
TK.AutoThrowOn=false TK.AntiFlashOn=false TK.EmoteRunOn=false
TK.EspOn=false TK.EspMode=1 TK.EspMaxDistance=1000
TK.FreecamOn=false TK.FullbrightOn=false TK.FlySpeed=60 TK.FreecamSpeed=50 TK.FullbrightBrightness=3
TK.currentTab=1 TK.menuOpen=true
TK.Binds={Fly=Enum.KeyCode.F,NoClip=Enum.KeyCode.V,Fullbright=Enum.KeyCode.Z,Freecam=Enum.KeyCode.G}
TK.bindButtons={} TK.uiRefs={} TK.listeningBind=nil
TK.espData={} TK.savedCollisions={}
TK.freecamPos=Vector3.zero TK.freecamRotX=0 TK.freecamRotY=0 TK.freecamSavedPosition=nil
TK.fbProps={Ambient=Color3.fromRGB(178,178,178),OutdoorAmbient=Color3.fromRGB(178,178,178),Brightness=3,FogEnd=1e6,FogStart=1e6,GlobalShadows=false,EnvironmentDiffuseScale=1,EnvironmentSpecularScale=1,ClockTime=14}
TK.antiFlashConnections={} TK.baseWalk=nil TK.flyDesired=nil TK.fbOriginal=nil
TK.connections = {}

TK.THEME = {Bg=Color3.fromRGB(11,11,13),Sidebar=Color3.fromRGB(14,14,17),Card=Color3.fromRGB(18,18,22),CardBorder=Color3.fromRGB(34,34,40),Row=Color3.fromRGB(24,24,28),RowHover=Color3.fromRGB(30,30,36),ControlBg=Color3.fromRGB(32,32,38),Text=Color3.fromRGB(235,235,240),TextDim=Color3.fromRGB(125,125,136),Accent=Color3.fromRGB(255,255,255),Border=Color3.fromRGB(34,34,40),SwitchOn=Color3.fromRGB(235,235,240),SwitchOff=Color3.fromRGB(50,50,58),BarBg=Color3.fromRGB(24,24,28),BarFill=Color3.fromRGB(200,200,210)}

local function addConn(c) table.insert(TK.connections, c) return c end
TK.addConn = addConn

local targetParent = (gethui and gethui()) or (syn and syn.protect_gui and game:GetService("CoreGui")) or TK.plr:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name="tk_ui_main" gui.ResetOnSpawn=false gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.DisplayOrder=100 gui.Parent=targetParent
TK.gui=gui

-- ИКОНКА МЕРСЕДЕСА (Векторная звезда)
local MainFrame = Instance.new("Frame", gui)
MainFrame.Name="MainFrame" MainFrame.Size=UDim2.new(0,750,0,560) MainFrame.Position=UDim2.new(0.5,-375,0.5,-280)
MainFrame.BackgroundColor3=TK.THEME.Bg MainFrame.BorderSizePixel=0 MainFrame.Visible=TK.menuOpen
Instance.new("UICorner",MainFrame).CornerRadius=UDim.new(0,16)
Instance.new("UIStroke",MainFrame).Color=TK.THEME.Border

function TK.toggleMenu(force)
    local target = force or (not TK.menuOpen)
    TK.menuOpen = target
    if target then MainFrame.Visible = true MainFrame.BackgroundTransparency = 0.4 TK.Tween:Create(MainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back), {BackgroundTransparency=0}):Play()
    else local t = TK.Tween:Create(MainFrame, TweenInfo.new(0.2), {BackgroundTransparency=0.5}) t.Completed:Connect(function() if not TK.menuOpen then MainFrame.Visible = false end MainFrame.BackgroundTransparency = 0 end) t:Play() end
end

local drag, ds, sp = false, nil, nil
addConn(MainFrame.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true ds=i.Position sp=MainFrame.Position end end))
addConn(TK.UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end))
addConn(TK.UIS.InputChanged:Connect(function(i) if drag and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-ds MainFrame.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) end end))

-- Sidebar & Logo
local Sidebar=Instance.new("Frame",MainFrame) Sidebar.Size=UDim2.new(0,165,1,0) Sidebar.BackgroundColor3=TK.THEME.Sidebar
Instance.new("UICorner",Sidebar).CornerRadius=UDim.new(0,16)
local LogoContainer=Instance.new("Frame",Sidebar) LogoContainer.Size=UDim2.new(0,24,0,24) LogoContainer.Position=UDim2.new(0,16,0,17) LogoContainer.BackgroundTransparency=1
local Circle=Instance.new("Frame",LogoContainer) Circle.Size=UDim2.new(1,0,1,0) Circle.BackgroundTransparency=1 Instance.new("UICorner",Circle).CornerRadius=UDim.new(1,0)
local CStroke=Instance.new("UIStroke",Circle) CStroke.Thickness=1.4 CStroke.Color=TK.THEME.Accent
local Pivot=Instance.new("Frame",LogoContainer) Pivot.Size=UDim2.new(0,0,0,0) Pivot.Position=UDim2.new(0.5,0,0.5,0) Pivot.BackgroundTransparency=1
for _, angle in ipairs({0,120,-120}) do
    local h=Instance.new("Frame",Pivot) h.Size=UDim2.new(0,0,0,0) h.BackgroundTransparency=1 h.Rotation=angle
    local r=Instance.new("Frame",h) r.Size=UDim2.new(0,1.4,0,10.5) r.AnchorPoint=Vector2.new(0.5,1) r.Position=UDim2.new(0,0,0,0) r.BackgroundColor3=TK.THEME.Accent r.BorderSizePixel=0
end
local Cap=Instance.new("Frame",LogoContainer) Cap.Size=UDim2.new(0,2,0,2) Cap.AnchorPoint=Vector2.new(0.5,0.5) Cap.Position=UDim2.new(0.5,0,0.5,0) Cap.BackgroundColor3=TK.THEME.Accent Cap.BorderSizePixel=0

local TabContainer=Instance.new("Frame",Sidebar) TabContainer.Size=UDim2.new(1,-16,0,370) TabContainer.Position=UDim2.new(0,18,0,58) TabContainer.BackgroundTransparency=1
Instance.new("UIListLayout",TabContainer).Padding=UDim.new(0,6)
local ContentHost=Instance.new("Frame",MainFrame) ContentHost.Size=UDim2.new(1,-175,1,-90) ContentHost.Position=UDim2.new(0,170,0,14) ContentHost.BackgroundTransparency=1
local PageTitle=Instance.new("TextLabel",ContentHost) PageTitle.Size=UDim2.new(1,-50,0,22) PageTitle.BackgroundTransparency=1 PageTitle.Font=Enum.Font.GothamBold PageTitle.Text="Movement" PageTitle.TextColor3=TK.THEME.Accent PageTitle.TextSize=16 PageTitle.TextXAlignment=Enum.TextXAlignment.Left

-- ПРОФИЛЬ ВНИЗУ
local Profile=Instance.new("Frame",Sidebar) Profile.Size=UDim2.new(1,-24,0,40) Profile.Position=UDim2.new(0,14,1,-54) Profile.BackgroundTransparency=1
local Avatar=Instance.new("ImageLabel",Profile) Avatar.Size=UDim2.new(0,32,0,32) Avatar.BackgroundColor3=TK.THEME.Card Instance.new("UICorner",Avatar).CornerRadius=UDim.new(1,0)
task.spawn(function() local ok,url=pcall(function() return TK.Players:GetUserThumbnailAsync(TK.plr.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100) end) if ok and url then Avatar.Image=url end end)
local NameLbl=Instance.new("TextLabel",Profile) NameLbl.Size=UDim2.new(1,-40,0,16) NameLbl.Position=UDim2.new(0,40,0,2) NameLbl.BackgroundTransparency=1 NameLbl.Font=Enum.Font.GothamBold NameLbl.Text=TK.plr.Name NameLbl.TextColor3=TK.THEME.Text NameLbl.TextSize=13 NameLbl.TextXAlignment=Enum.TextXAlignment.Left
local Days=Instance.new("TextLabel",Profile) Days.Size=UDim2.new(1,-40,0,14) Days.Position=UDim2.new(0,40,0,18) Days.BackgroundTransparency=1 Days.Font=Enum.Font.Gotham Days.TextColor3=TK.THEME.TextDim Days.TextSize=11 Days.TextXAlignment=Enum.TextXAlignment.Left
task.spawn(function() local ok,days=pcall(function() return TK.plr.AccountAge end) if ok and days then Days.Text=days.." дней в игре" else Days.Text="Неизвестно" end end)

-- Вкладки с иконками
TK.Pages = {} TK.TabButtons = {} 
TK.categories = {{name="Movement",icon="🏃"},{name="Combat",icon="⚔️"},{name="Visuals",icon="👁️"},{name="Misc",icon="⚙️"}}
for i,cat in ipairs(TK.categories) do
    local btn=Instance.new("TextButton",TabContainer) btn.Size=UDim2.new(1,0,0,28) btn.BackgroundTransparency=1
    btn.Font=(i==1) and Enum.Font.GothamBold or Enum.Font.GothamMedium btn.Text=cat.icon.."  "..cat.name btn.TextColor3=(i==1) and TK.THEME.Accent or TK.THEME.TextDim btn.TextSize=14 btn.TextXAlignment=Enum.TextXAlignment.Left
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
