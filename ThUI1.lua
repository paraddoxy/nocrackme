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

TK.VERSION = "v5.1"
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

-- MAIN FRAME
local MainFrame = Instance.new("Frame", gui)
MainFrame.Name="MainFrame" MainFrame.Size=UDim2.new(0,690,0,520) MainFrame.Position=UDim2.new(0.5,-345,0.5,-260)
MainFrame.BackgroundColor3=TK.THEME.Bg MainFrame.BorderSizePixel=0 MainFrame.Visible=TK.menuOpen
Instance.new("UICorner",MainFrame).CornerRadius=UDim.new(0,14)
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

-- SIDEBAR
local Sidebar=Instance.new("Frame",MainFrame) Sidebar.Size=UDim2.new(0,155,1,0) Sidebar.BackgroundColor3=TK.THEME.Sidebar Instance.new("UICorner",Sidebar).CornerRadius=UDim.new(0,14)
local SideCover=Instance.new("Frame",Sidebar) SideCover.Size=UDim2.new(0,16,1,0) SideCover.Position=UDim2.new(1,-16,0,0) SideCover.BackgroundColor3=TK.THEME.Sidebar SideCover.BorderSizePixel=0

-- MERCEDES LOGO (Оригинал)
local LogoContainer = Instance.new("Frame", Sidebar)
LogoContainer.Size = UDim2.new(0, 24, 0, 24) LogoContainer.Position = UDim2.new(0, 16, 0, 17) LogoContainer.BackgroundTransparency = 1
local LogoCircle = Instance.new("Frame", LogoContainer) LogoCircle.Size = UDim2.new(1, 0, 1, 0) LogoCircle.BackgroundTransparency = 1 Instance.new("UICorner", LogoCircle).CornerRadius = UDim.new(1, 0)
local CircleStroke = Instance.new("UIStroke", LogoCircle) CircleStroke.Thickness = 1.4 CircleStroke.Color = TK.THEME.Accent
local CenterPivot = Instance.new("Frame", LogoContainer) CenterPivot.Size = UDim2.new(0, 0, 0, 0) CenterPivot.Position = UDim2.new(0.5, 0, 0.5, 0) CenterPivot.BackgroundTransparency = 1
for _, angle in ipairs({0, 120, -120}) do
	local holder = Instance.new("Frame", CenterPivot) holder.Size = UDim2.new(0, 0, 0, 0) holder.BackgroundTransparency = 1 holder.Rotation = angle
	local ray = Instance.new("Frame", holder) ray.Size = UDim2.new(0, 1.4, 0, 10.5) ray.AnchorPoint = Vector2.new(0.5, 1) ray.Position = UDim2.new(0, 0, 0, 0) ray.BackgroundColor3 = TK.THEME.Accent ray.BorderSizePixel = 0
end
local CenterCap = Instance.new("Frame", LogoContainer) CenterCap.Size = UDim2.new(0, 2, 0, 2) CenterCap.AnchorPoint = Vector2.new(0.5, 0.5) CenterCap.Position = UDim2.new(0.5, 0, 0.5, 0) CenterCap.BackgroundColor3 = TK.THEME.Accent CenterCap.BorderSizePixel = 0

local BrandText = Instance.new("TextLabel", Sidebar) BrandText.Size = UDim2.new(0, 90, 0, 24) BrandText.Position = UDim2.new(0, 48, 0, 17) BrandText.BackgroundTransparency = 1 BrandText.Font = Enum.Font.GothamBold BrandText.Text = "Tolkahack" BrandText.TextColor3 = TK.THEME.Accent BrandText.TextSize = 16 BrandText.TextXAlignment = Enum.TextXAlignment.Left

local TabContainer = Instance.new("Frame", Sidebar) TabContainer.Size = UDim2.new(1, -16, 0, 370) TabContainer.Position = UDim2.new(0, 18, 0, 58) TabContainer.BackgroundTransparency = 1 Instance.new("UIListLayout", TabContainer).Padding = UDim.new(0, 6)

-- PROFILE (Оригинал)
local ProfileFrame = Instance.new("Frame", Sidebar) ProfileFrame.Size = UDim2.new(1, -24, 0, 40) ProfileFrame.Position = UDim2.new(0, 14, 1, -54) ProfileFrame.BackgroundTransparency = 1
local Avatar = Instance.new("ImageLabel", ProfileFrame) Avatar.Size = UDim2.new(0, 32, 0, 32) Avatar.BackgroundTransparency = 1 Instance.new("UICorner", Avatar).CornerRadius = UDim.new(1, 0)
task.spawn(function() local ok,url=pcall(function() return TK.Players:GetUserThumbnailAsync(TK.plr.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100) end) if ok and url then Avatar.Image=url end end)
local NameLabel = Instance.new("TextLabel", ProfileFrame) NameLabel.Size = UDim2.new(0, 80, 0, 16) NameLabel.Position = UDim2.new(0, 40, 0, 1) NameLabel.BackgroundTransparency = 1 NameLabel.Font = Enum.Font.GothamBold NameLabel.Text = TK.plr.Name NameLabel.TextColor3 = TK.THEME.Accent NameLabel.TextSize = 13 NameLabel.TextXAlignment = Enum.TextXAlignment.Left
local RankLabel = Instance.new("TextLabel", ProfileFrame) RankLabel.Size = UDim2.new(0, 80, 0, 14) RankLabel.Position = UDim2.new(0, 40, 0, 17) RankLabel.BackgroundTransparency = 1 RankLabel.Font = Enum.Font.Gotham RankLabel.TextColor3 = TK.THEME.TextDim RankLabel.TextSize = 11 RankLabel.TextXAlignment = Enum.TextXAlignment.Left
task.spawn(function() local ok,days=pcall(function() return TK.plr.AccountAge end) if ok and days then RankLabel.Text = days .. " days" else RankLabel.Text = "Unknown" end end)

local ContentHost = Instance.new("Frame", MainFrame) ContentHost.Size = UDim2.new(1, -165, 1, -24) ContentHost.Position = UDim2.new(0, 160, 0, 14) ContentHost.BackgroundTransparency = 1
local PageTitle=Instance.new("TextLabel",ContentHost) PageTitle.Size=UDim2.new(1,-50,0,22) PageTitle.BackgroundTransparency=1 PageTitle.Font=Enum.Font.GothamBold PageTitle.Text="Movement" PageTitle.TextColor3=TK.THEME.Accent PageTitle.TextSize=16 PageTitle.TextXAlignment=Enum.TextXAlignment.Left

TK.Pages = {} TK.TabButtons = {} 
TK.categories = {{name="Movement"},{name="Combat"},{name="Visuals"},{name="Misc"}}
for i,cat in ipairs(TK.categories) do
    local btn=Instance.new("TextButton",TabContainer) btn.Size=UDim2.new(1,0,0,24) btn.BackgroundTransparency=1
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
