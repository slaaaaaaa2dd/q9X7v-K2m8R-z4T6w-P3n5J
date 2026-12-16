-- ==============================================
-- CONFIGURAÇÕES
-- ==============================================
local Config = {
    GuiName = "FX_" .. math.random(1000, 9999),
    ProtectGui = true,
    PanicKey = Enum.KeyCode.P,
    Theme = {
        Primary = Color3.fromRGB(255, 128, 0),
        Secondary = Color3.fromRGB(128, 0, 255),
        Background = Color3.fromRGB(20, 20, 40),
        Text = Color3.fromRGB(255, 255, 255),
        Success = Color3.fromRGB(0, 255, 0),
        Danger = Color3.fromRGB(255, 0, 0),
        Warning = Color3.fromRGB(255, 255, 0),
        Staff = Color3.fromRGB(255, 0, 255)
    }
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local VirtualInput
pcall(function() VirtualInput = game:GetService("VirtualInputManager") end)

-- ==============================================
-- SETTINGS
-- ==============================================
local Settings = {
    -- Reconhecimento
    StaffTracker = false, PlayerProfile = false, WeaponDetector = false,
    EventRadar = false, SuspectList = false, EncounterHistory = false,
    WealthEstimator = false, GroupCounter = false, AltDetector = false,
    -- Economia
    PriceTracker = false, CheapAlert = false, Wishlist = false, ProfitCalculator = false,
    AnnouncementSniper = false, SalesLog = false, AutoBuyNPC = false,
    -- Social
    MentionAlert = false, ChatFilter = false, AutoReply = false, SlashCommands = false,
    ChatTranslator = false, PMHistory = false, PlayerMute = false,
    -- Automação
    MacroRecorder = false, EventTrigger = false, ScheduledRoutine = false,
    AutoAccept = false, ActionQueue = false,
    -- Combate
    Prediction = false, AntiAim = false, Hitmarker = false, DamageCounter = false,
    PeekAssist = false, InstantReload = false, TotalAmmo = false, TrainingDummy = false,
    -- Veículos
    AutoPilot = false, RouteRecorder = false, DriftAssist = false, AutoPark = false,
    SpeedHUD = false, LowerSuspension = false, GhostVehicle = false, CustomPaint = false,
    CallVehicle = false, HornLoop = false,
    -- Mundo
    GridSnap = false, SaveLayout = false, CloneProp = false, SpawnProps = false, DeleteProps = false,
    -- Áudio
    Soundboard = false, RadioSwap = false, ProximityBeep = false, BoostVolume = false,
    -- Nicho RP
    TaxiMode = false, MechanicMode = false, DoctorMode = false,
    PoliceMode = false, DeliveryMode = false, MiningMode = false,
    -- Painel
    Favorites = false, Hotbar = false, CompactMode = false, Tooltips = false,
    Changelog = false, BugReport = false, ExportConfig = false, FontSize = 14, CategoryColors = false,
    -- Segurança
    PanicMode = false, VisualOnly = false, ModuleLimit = false, AntiCrash = false, HideGUI = false,
    -- Combate base
    Aimbot = false, AimbotFOV = 90, AimbotSmoothness = 0.5, AimbotPart = "Head",
    SilentAim = false, TriggerBot = false, AutoDefense = false, RapidFire = false,
    NoRecoil = false, InfiniteAmmo = false, Reach = 0,
    -- Veículos base
    AutoSit = false, VehicleGodMode = false, InfiniteFuel = false, AutoRepair = false,
    PullVehicle = false, HoldVehicle = false,
    -- RP base
    AutoWork = false, AutoCollect = false, AutoSell = false, AutoClaim = false, AntiAFK = false,
    -- Troll
    FlingTarget = false, FreezeTarget = false, SpinTarget = false, OrbitTarget = false,
    PullTarget = false, PushTarget = false, ForceJump = false, ReverseWalk = false,
    NeonPlayer = false, InfiniteAlarm = false,
    -- Visual
    ESP = false, VehicleESP = false, Chams = false, Fullbright = false, NoFog = false,
    Radar = false, CustomFOV = false, FOVValue = 70,
    -- Movimento
    Noclip = false, Fly = false, Speed = 16, JumpPower = 50,
    InfiniteJump = false, TeleportClick = false,
    -- Novos
    Friends = {}, Enemies = {}, PlayerNotes = {}, CustomAlerts = {}, Waypoints = {},
    PlayerStats = { Kills = 0, Deaths = 0, MoneyEarned = 0, DistanceTraveled = 0,
                    PlayTime = 0, VehiclesStolen = 0, ItemsCollected = 0 },
    ServerStats = { TotalPlayers = 0, StaffOnline = 0, MostPopularArea = "Spawn",
                    ActiveVehicles = 0, TotalMoney = 0 }
}

-- ==============================================
-- PLAYER / PERSONAGEM
-- ==============================================
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

local character, humanoid, rootPart

local function getRoot(c)
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- ==============================================
-- PROTEÇÃO DE GUI
-- ==============================================
local function protectGui(gui)
    if not Config.ProtectGui then return end
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(gui) end
    end)
    pcall(function()
        if gethui then gui.Parent = gethui() end
    end)
end

-- ==============================================
-- CACHE
-- ==============================================
local Cache = { Tools = {}, Vehicles = {}, Prompts = {}, Players = {} }

local function UpdateCache(skipPrompts)
    Cache.Tools = {}
    if character then
        for _, v in ipairs(character:GetChildren()) do
            if v:IsA("Tool") then Cache.Tools[v.Name] = v end
        end
    end

    Cache.Vehicles = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and (v:FindFirstChild("VehicleSeat") or v:FindFirstChild("Seat")) then
            Cache.Vehicles[v.Name] = v
        end
    end

    if not skipPrompts then
        Cache.Prompts = {}
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                Cache.Prompts[#Cache.Prompts + 1] = v
            end
        end
    end

    Cache.Players = {}
    for _, v in ipairs(Players:GetPlayers()) do
        Cache.Players[v.Name] = v
    end
end

-- ==============================================
-- NOTIFICAÇÕES (empilhadas, sem sobreposição)
-- ==============================================
local NotificationHolder = Instance.new("Frame")
NotificationHolder.Name = "FX_Notifications"
NotificationHolder.Size = UDim2.new(0, 300, 0, 400)
NotificationHolder.Position = UDim2.new(1, -320, 0, 20)
NotificationHolder.BackgroundTransparency = 1
NotificationHolder.Parent = playerGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.Padding = UDim.new(0, 6)
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.Parent = NotificationHolder

local notifCount = 0

local function Notify(title, message, duration, color)
    duration = duration or 3
    color = color or Config.Theme.Primary
    notifCount += 1

    if #NotificationHolder:GetChildren() > 12 then
        for _, c in ipairs(NotificationHolder:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
    end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 0)
    frame.AutomaticSize = Enum.AutomaticSize.Y
    frame.BackgroundColor3 = Config.Theme.Background
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.LayoutOrder = notifCount
    frame.ClipsDescendants = true

    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = 1
    stroke.Transparency = 1
    stroke.Parent = frame

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 6)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = frame

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 2)
    list.Parent = frame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, 0, 0, 16)
    titleLabel.AutomaticSize = Enum.AutomaticSize.Y
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = color
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Parent = frame

    local msgLabel = Instance.new("TextLabel")
    msgLabel.Size = UDim2.new(1, 0, 0, 0)
    msgLabel.AutomaticSize = Enum.AutomaticSize.Y
    msgLabel.BackgroundTransparency = 1
    msgLabel.Text = message
    msgLabel.TextColor3 = Config.Theme.Text
    msgLabel.TextSize = 12
    msgLabel.TextWrapped = true
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.Parent = frame

    frame.Parent = NotificationHolder

    TweenService:Create(frame, TweenInfo.new(0.25), {
        BackgroundTransparency = 0.2
    }):Play()
    TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.2 }):Play()

    task.delay(duration, function()
        if not frame.Parent then return end
        TweenService:Create(frame, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
        task.wait(0.32)
        if frame.Parent then frame:Destroy() end
    end)
end

-- ==============================================
-- ÁUDIO
-- ==============================================
local SoundEffects = { Alert = "rbxassetid://9113070471", Hit = "rbxassetid://9113070471" }

local function PlaySound(soundId)
    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Parent = SoundService
    sound:Play()
    task.delay(2, function()
        if sound.Parent then sound:Destroy() end
    end)
end

-- ==============================================
-- STAFF
-- ==============================================
local StaffList = { "admin", "moderador", "owner", "staff", "developer", "creator" }

local function IsStaff(target)
    if not target then return false end
    local name = target.Name:lower()
    for _, staff in ipairs(StaffList) do
        if name:find(staff, 1, true) then return true end
    end
    return false
end

Players.PlayerAdded:Connect(function(newPlayer)
    if Settings.StaffTracker and IsStaff(newPlayer) then
        Notify("STAFF DETECTADO", newPlayer.Name .. " entrou no servidor!", 5, Config.Theme.Staff)
        PlaySound(SoundEffects.Alert)
    end
end)

-- ==============================================
-- AMIGOS / INIMIGOS / NOTAS / SUSPEITOS
-- ==============================================
local Suspects = {}

local function MarkAsFriend(target)
    if not target then return end
    Settings.Friends[target.UserId] = { Name = target.Name, Time = os.time() }
    Notify("Amigos", target.Name .. " marcado como amigo!", 3, Config.Theme.Success)
end

local function MarkAsEnemy(target)
    if not target then return end
    Settings.Enemies[target.UserId] = { Name = target.Name, Time = os.time() }
    Notify("Inimigos", target.Name .. " marcado como inimigo!", 3, Config.Theme.Danger)
end

local function AddNote(target, note)
    if not target or not note then return end
    Settings.PlayerNotes[target.UserId] = Settings.PlayerNotes[target.UserId] or {}
    table.insert(Settings.PlayerNotes[target.UserId], { Note = note, Time = os.time() })
    Notify("Notas", "Nota adicionada para " .. target.Name, 3)
end

local function AddSuspect(target)
    if not target then return end
    Suspects[target.UserId] = { Name = target.Name, Time = os.time(), Reason = "Manual" }
    Notify("SUSPEITO", target.Name .. " foi marcado!", 3, Config.Theme.Danger)
end

local function RemoveSuspect(target)
    if not target then return end
    Suspects[target.UserId] = nil
    Notify("SUSPEITO", target.Name .. " foi desmarcado!", 3, Config.Theme.Success)
end

-- ==============================================
-- PERFIL / ARMAS / ENCONTROS / RIQUEZA
-- ==============================================
local PlayerProfiles = {}
local ArmedPlayers = {}
local Encounters = {}
local WealthList = {}
local PriceHistory = {}
local WishlistItems = {}

local function GetPlayerProfile(target)
    if not target then return nil end
    local myRoot = getRoot(character)
    local profile = PlayerProfiles[target.UserId] or {
        Name = target.Name, JoinTime = os.time(), IsStaff = IsStaff(target)
    }
    local tRoot = getRoot(target.Character)
    profile.Distance = (myRoot and tRoot) and (myRoot.Position - tRoot.Position).Magnitude or 0
    profile.InVehicle = (target.Character and target.Character:FindFirstChildOfClass("Humanoid")
        and target.Character:FindFirstChildOfClass("Humanoid").SeatPart) ~= nil
    profile.Armed = target.Character ~= nil and target.Character:FindFirstChildOfClass("Tool") ~= nil
    local th = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
    profile.Health = th and th.Health or 0
    PlayerProfiles[target.UserId] = profile
    return profile
end

local function UpdateWeaponDetector()
    if not Settings.WeaponDetector then return end
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Character then
            local tool = target.Character:FindFirstChildOfClass("Tool")
            if tool and not ArmedPlayers[target.UserId] then
                ArmedPlayers[target.UserId] = { Name = target.Name, Tool = tool.Name }
                Notify("ARMA DETECTADA", target.Name .. " está com " .. tool.Name, 3, Config.Theme.Danger)
            elseif not tool then
                ArmedPlayers[target.UserId] = nil
            end
        end
    end
end

local function TrackEncounters()
    if not Settings.EncounterHistory then return end
    local myRoot = getRoot(character)
    if not myRoot then return end
    for _, target in ipairs(Players:GetPlayers()) do
        local tRoot = getRoot(target.Character)
        if target ~= player and tRoot and (myRoot.Position - tRoot.Position).Magnitude < 10 then
            local e = Encounters[target.UserId]
            if e then
                e.LastSeen = os.time()
                e.Encounters += 1
            else
                Encounters[target.UserId] = { Name = target.Name, FirstSeen = os.time(),
                                              LastSeen = os.time(), Encounters = 1 }
            end
        end
    end
end

local function UpdateWealthList()
    if not Settings.WealthEstimator then return end
    WealthList = {}
    for _, target in ipairs(Players:GetPlayers()) do
        local ls = target:FindFirstChild("leaderstats")
        if target ~= player and ls then
            local money = 0
            for _, stat in ipairs(ls:GetChildren()) do
                local v = tonumber(stat.Value)
                if v and (stat.Name:lower():find("money") or stat.Name:lower():find("cash")) then
                    money += v
                end
            end
            WealthList[#WealthList + 1] = { Name = target.Name, Money = money }
        end
    end
    table.sort(WealthList, function(a, b) return a.Money > b.Money end)
end

-- ==============================================
-- PRICE TRACKER (padrões com 2 capturas)
-- ==============================================
local PricePatterns = {
    "vend[oe]ndo%s+(%w+)%s+por%s+(%d+)",
    "(%w+)%s+por%s+(%d+)",
    "pre[çc]o:%s*(%w+)%s*(%d+)",
    "custa%s+(%d+)%s*$"
}

local function TrackPrices(message, author)
    if not Settings.PriceTracker then return end
    for _, pattern in ipairs(PricePatterns) do
        local item, price = message:lower():match(pattern)
        local priceNum = tonumber(price)
        if item and priceNum then
            PriceHistory[item] = PriceHistory[item] or {}
            table.insert(PriceHistory[item], { Price = priceNum, Seller = author, Time = os.time() })

            if Settings.CheapAlert and #PriceHistory[item] > 3 then
                local sum = 0
                for _, p in ipairs(PriceHistory[item]) do sum += p.Price end
                local avg = sum / #PriceHistory[item]
                if priceNum < avg * 0.8 then
                    Notify("ITEM BARATO!", item .. " por " .. priceNum ..
                        " (média " .. math.floor(avg) .. ")", 5, Config.Theme.Warning)
                end
            end
            if Settings.Wishlist and WishlistItems[item] then
                Notify("WISHLIST!", item .. " por " .. priceNum, 5, Config.Theme.Success)
            end
            break
        end
    end
end

-- ==============================================
-- MACRO
-- ==============================================
local Macro = { Recording = false, Playing = false, Actions = {}, Index = 1 }

local function StartRecording()
    Macro.Recording, Macro.Actions = true, {}
    Notify("MACRO", "Gravando ações...", 2)
end

local function StopRecording()
    Macro.Recording = false
    Notify("MACRO", "Parado. " .. #Macro.Actions .. " ações capturadas", 2)
end

local function PlayMacro()
    if #Macro.Actions == 0 or Macro.Playing then return end
    Macro.Playing, Macro.Index = true, 1
    task.spawn(function()
        while Macro.Playing and Macro.Index <= #Macro.Actions do
            local a = Macro.Actions[Macro.Index]
            if a.Type == "Key" then
                if VirtualInput then
                    pcall(function()
                        VirtualInput:SendKeyEvent(true, a.Key, false, game)
                        task.wait(0.03)
                        VirtualInput:SendKeyEvent(false, a.Key, false, game)
                    end)
                end
            elseif a.Type == "Click" then
                pcall(function() VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 1) end)
                task.wait(0.03)
                pcall(function() VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 1) end)
            end
            task.wait(a.Delay or 0.1)
            Macro.Index += 1
        end
        Macro.Playing = false
    end)
end

UserInputService.InputBegan:Connect(function(input, processed)
    if Macro.Recording and not processed then
        table.insert(Macro.Actions, { Type = "Key", Key = input.KeyCode, Delay = 0.1 })
    end
end)

-- ==============================================
-- RADAR DE EVENTOS
-- ==============================================
local function AddEventMarker(position, eventType)
    if not Settings.EventRadar or typeof(position) ~= "Vector3" then return end
    local marker = Instance.new("Part")
    marker.Size = Vector3.new(2, 2, 2)
    marker.Position = position
    marker.Anchored, marker.CanCollide = true, false
    marker.Transparency = 0.5
    marker.Color = eventType == "Shot" and Config.Theme.Danger or Config.Theme.Primary
    local light = Instance.new("PointLight")
    light.Color = marker.Color
    light.Brightness, light.Range = 2, 10
    light.Parent = marker
    marker.Parent = Workspace
    task.delay(10, function()
        if marker.Parent then marker:Destroy() end
    end)
end

Workspace.DescendantAdded:Connect(function(desc)
    if not Settings.EventRadar then return end
    if desc:IsA("Sound") then
        local name = desc.Name:lower()
        local id = tostring(desc.SoundId):lower()
        if name:find("gun") or name:find("shot") or id:find("gun") then
            local parent = desc.Parent
            local pos = parent and (parent:IsA("BasePart") and parent.Position
                or parent:IsA("Model") and parent:FindFirstChild("HumanoidRootPart")
                and parent.HumanoidRootPart.Position)
            if pos then AddEventMarker(pos, "Shot") end
        end
    end
end)

-- ==============================================
-- HITMARKER
-- ==============================================
local Hitmarker = Instance.new("Frame")
Hitmarker.Size = UDim2.new(0, 40, 0, 40)
Hitmarker.Position = UDim2.new(0.5, -20, 0.5, -20)
Hitmarker.BackgroundTransparency = 1
Hitmarker.Visible = false
Hitmarker.Parent = playerGui
for _, rot in ipairs({ 45, -45 }) do
    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 2)
    line.Position = UDim2.new(0, 0, 0.5, -1)
    line.Rotation = rot
    line.BackgroundColor3 = Config.Theme.Danger
    line.BackgroundTransparency = 0.2
    line.BorderSizePixel = 0
    line.Parent = Hitmarker
end

local function ShowHitmarker()
    if not Settings.Hitmarker then return end
    Hitmarker.Visible = true
    PlaySound(SoundEffects.Hit)
    task.delay(0.12, function()
        Hitmarker.Visible = false
    end)
end

-- ==============================================
-- COMBATE AUX
-- ==============================================
local function GetPredictedPosition(target, bulletSpeed)
    local tRoot = getRoot(target and target.Character)
    local myRoot = getRoot(character)
    if not Settings.Prediction or not tRoot or not myRoot then return nil end
    local dist = (myRoot.Position - tRoot.Position).Magnitude
    local t = dist / (bulletSpeed or 100)
    return tRoot.Position + tRoot.AssemblyLinearVelocity * t
end

-- ==============================================
-- ROTA
-- ==============================================
local Route, RecordingRoute = {}, false

local function StartRouteRecording()
    RecordingRoute, Route = true, {}
    Notify("VEÍCULOS", "Gravando rota...", 2)
end

local function StopRouteRecording()
    RecordingRoute = false
    Notify("VEÍCULOS", "Rota gravada: " .. #Route .. " pontos", 2)
end

local function PlayRoute()
    if #Route == 0 then return end
    task.spawn(function()
        for _, point in ipairs(Route) do
            local r = getRoot(character)
            if r then r.CFrame = point end
            task.wait(0.4)
        end
    end)
end

RunService.RenderStepped:Connect(function()
    if RecordingRoute then
        local r = getRoot(character)
        if r then Route[#Route + 1] = r.CFrame end
    end
end)

-- ==============================================
-- NICHOS RP
-- ==============================================
local TaxiTarget = nil

local function TaxiMode()
    local myRoot = getRoot(character)
    if not myRoot then return end
    if not TaxiTarget or not getRoot(TaxiTarget.Character) then
        local best, bestDist = nil, 25
        for _, t in ipairs(Players:GetPlayers()) do
            local tr = getRoot(t.Character)
            if t ~= player and tr then
                local d = (myRoot.Position - tr.Position).Magnitude
                if d < bestDist then best, bestDist = t, d end
            end
        end
        TaxiTarget = best
    end
    local tr = getRoot(TaxiTarget and TaxiTarget.Character)
    if tr and (myRoot.Position - tr.Position).Magnitude > 8 then
        myRoot.CFrame = CFrame.new(tr.Position + Vector3.new(0, 3, -6))
    end
end

local function DoctorMode()
    for _, t in ipairs(Players:GetPlayers()) do
        local h = t.Character and t.Character:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 and h.Health < h.MaxHealth then
            h.Health = h.MaxHealth
            Notify("MÉDICO", t.Name .. " curado!", 2, Config.Theme.Success)
        end
    end
end

local PoliceWeld = nil

local function PoliceMode()
    local myRoot = getRoot(character)
    if not myRoot then return end
    local suspect = nil
    local bestDist = 20
    for _, t in ipairs(Players:GetPlayers()) do
        local tr = getRoot(t.Character)
        if suspect ~= nil and tr then end
        if t ~= player and Suspects[t.UserId] and tr then
            local d = (myRoot.Position - tr.Position).Magnitude
            if d < bestDist then suspect, bestDist = t, d end
        end
    end
    if not suspect then return end
    local tr = getRoot(suspect.Character)
    if not tr then return end

    if PoliceWeld and PoliceWeld.Parent and PoliceWeld.Part1
        and PoliceWeld.Part1:IsDescendantOf(suspect.Character) then return end
    if PoliceWeld and PoliceWeld.Parent then PoliceWeld:Destroy() end

    local weld = Instance.new("Weld")
    weld.Part0, weld.Part1 = myRoot, tr
    weld.C0 = CFrame.new(0, 0, -3)
    weld.Parent = myRoot
    PoliceWeld = weld
    Notify("POLÍCIA", suspect.Name .. " algemado!", 3, Config.Theme.Danger)
end

-- ==============================================
-- CHAT HELPER
-- ==============================================
local function sayMessage(msg)
    local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    local req = events and events:FindFirstChild("SayMessageRequest")
    if not req then return false end
    pcall(function() req:InvokeServer(msg, "All") end)
    return true
end

-- ==============================================
-- COMANDOS
-- ==============================================
local function cycleTargetPart()
    local order = { "Head", "HumanoidRootPart", "UpperTorso", "Torso" }
    local idx = table.find(order, Settings.AimbotPart) or 1
    Settings.AimbotPart = order[(idx % #order) + 1]
    Notify("Aimbot", "Parte alvo: " .. Settings.AimbotPart, 2)
end

local function doPanic()
    Settings.PanicMode = true
    Settings.Aimbot, Settings.Noclip, Settings.Fly = false, false, false
    Settings.ESP, Settings.Chams, Settings.Radar = false, false, false
    Notify("SEGURANÇA", "PANIC MODE ATIVADO!", 5, Config.Theme.Danger)
    if MainFrame then MainFrame.Visible = false end
    pcall(function() Blur.Size = 0 end)
end

local Commands = {
    god = function()
        if humanoid then humanoid.MaxHealth = math.huge; humanoid.Health = math.huge end
        Notify("Comando", "God mode ativado!", 2)
    end,
    speed = function(arg)
        Settings.Speed = tonumber(arg) or 16
        Notify("Comando", "Velocidade: " .. Settings.Speed, 2)
    end,
    tp = function(arg)
        local t = arg and Players:FindFirstChild(arg)
        local tr = getRoot(t and t.Character)
        local r = getRoot(character)
        if tr and r then
            r.CFrame = tr.CFrame + Vector3.new(0, 3, 0)
            Notify("Comando", "Teleportado para " .. t.Name, 2)
        end
    end,
    kill = function(arg)
        local t = arg and Players:FindFirstChild(arg)
        local h = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
        if h then h.Health = 0; Notify("Comando", t.Name .. " eliminado!", 2) end
    end,
    fly = function()
        Settings.Fly = not Settings.Fly
        Notify("Comando", "Fly: " .. (Settings.Fly and "ON" or "OFF"), 2)
    end,
    noclip = function()
        Settings.Noclip = not Settings.Noclip
        Notify("Comando", "Noclip: " .. (Settings.Noclip and "ON" or "OFF"), 2)
    end,
    friend = function(arg) MarkAsFriend(arg and Players:FindFirstChild(arg)) end,
    enemy = function(arg) MarkAsEnemy(arg and Players:FindFirstChild(arg)) end,
    suspect = function(arg) AddSuspect(arg and Players:FindFirstChild(arg)) end,
    note = function(arg)
        local name, note = (arg or ""):match("(%w+)%s+(.+)")
        if name and note then AddNote(Players:FindFirstChild(name), note) end
    end,
    stats = function()
        local s = Settings.PlayerStats
        Notify("Stats", string.format("Tempo: %d min\nDistância: %d studs",
            math.floor(s.PlayTime / 60), math.floor(s.DistanceTraveled)), 5)
    end,
    help = function()
        Notify("Comandos", "/god /speed [v] /tp [n] /kill [n] /fly /noclip\n"
            .. "/friend /enemy /suspect /note [n] [texto] /stats", 8)
    end
}

-- ==============================================
-- CHAT LISTENER
-- ==============================================
local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
local messagePosted = chatEvents and chatEvents:FindFirstChild("OnMessageDoneFiltering")
if messagePosted then
    messagePosted.OnClientEvent:Connect(function(data)
        local author, message = data.FromSpeaker, data.Message
        if not author or not message then return end

        -- comandos só para o próprio jogador
        if Settings.SlashCommands and author == player.Name and message:sub(1, 1) == "/" then
            local cmd, arg = message:match("^/(%w+)%s*(.*)$")
            if cmd and Commands[cmd] then
                pcall(Commands[cmd], arg ~= "" and arg or nil)
            end
        end

        if Settings.MentionAlert and author ~= player.Name
            and message:lower():find(player.Name:lower(), 1, true) then
            Notify("MENÇÃO", author .. " mencionou você!", 5, Config.Theme.Warning)
            PlaySound(SoundEffects.Alert)
        end

        TrackPrices(message, author)
    end)
end

-- ==============================================
-- HUD: BLUR / RADAR / WATERMARK FUNDO
-- ==============================================
local Blur = Instance.new("BlurEffect")
Blur.Size = 0
Blur.Parent = Lighting

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = Config.GuiName
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = playerGui
protectGui(ScreenGui)
NotificationHolder.Parent = ScreenGui
Hitmarker.Parent = ScreenGui

-- ==============================================
-- RADAR
-- ==============================================
local RadarFrame = Instance.new("Frame")
RadarFrame.Size = UDim2.new(0, 180, 0, 180)
RadarFrame.Position = UDim2.new(0, 10, 0, 90)
RadarFrame.BackgroundColor3 = Color3.new()
RadarFrame.BackgroundTransparency = 0.4
RadarFrame.Visible = false
RadarFrame.ClipsDescendants = true
RadarFrame.Parent = ScreenGui

local radarCorner = Instance.new("UICorner")
radarCorner.CornerRadius = UDim.new(0, 8)
radarCorner.Parent = RadarFrame

local radarCenter = Instance.new("Frame")
radarCenter.Size = UDim2.new(0, 5, 0, 5)
radarCenter.Position = UDim2.new(0.5, -2, 0.5, -2)
radarCenter.BackgroundColor3 = Config.Theme.Primary
radarCenter.Parent = RadarFrame

local RadarScale = 2.2 -- pixels por stud
local radarDots = {}

local function UpdateRadar()
    local myRoot = getRoot(character)
    for _, dot in pairs(radarDots) do
        if dot.Parent then dot:Destroy() end
    end
    radarDots = {}
    if not Settings.Radar or not myRoot then return end

    local myPos = myRoot.Position
    local look = camera.CFrame.LookVector
    local angle = math.atan2(look.X, look.Z)

    for _, t in ipairs(Players:GetPlayers()) do
        local tr = getRoot(t.Character)
        if t ~= player and tr then
            local rel = (tr.Position - myPos) * CFrame.Angles(0, -angle, 0)
            local px = math.clamp(rel.X * RadarScale, -85, 85)
            local pz = math.clamp(rel.Z * RadarScale, -85, 85)
            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 5, 0, 5)
            dot.Position = UDim2.new(0.5, px, 0.5, pz)
            dot.BackgroundColor3 = Settings.Enemies[t.UserId] and Config.Theme.Danger
                or Settings.Friends[t.UserId] and Config.Theme.Success
                or IsStaff(t) and Config.Theme.Staff
                or Config.Theme.Primary
            dot.Parent = RadarFrame
            radarDots[t.UserId] = dot
        end
    end
end

-- ==============================================
-- ANTI-BAN (seguro)
-- ==============================================
pcall(function()
    local oldKick = game.Kick
    game.Kick = function(...)
        warn("[Fanta Xits] Kick interceptado")
        if Settings.HideGUI and ScreenGui then ScreenGui.Enabled = false end
        return oldKick and oldKick(...)
    end
    local oldBan = game.Ban
    game.Ban = function(...)
        warn("[Fanta Xits] Ban interceptado")
        return oldBan and oldBan(...)
    end
end)

-- ==============================================
-- WATERMARK
-- ==============================================
local Watermark = Instance.new("TextLabel")
Watermark.Size = UDim2.new(0, 260, 0, 24)
Watermark.Position = UDim2.new(0, 10, 1, -34)
Watermark.BackgroundColor3 = Config.Theme.Background
Watermark.BackgroundTransparency = 0.4
Watermark.TextColor3 = Config.Theme.Text
Watermark.TextSize = 12
Watermark.Font = Enum.Font.Gotham
Watermark.TextXAlignment = Enum.TextXAlignment.Left
Watermark.Parent = ScreenGui

task.spawn(function()
    local frames = 0
    RunService.RenderStepped:Connect(function() frames += 1 end)
    while Watermark.Parent do
        task.wait(1)
        local ping = 0
        pcall(function()
            ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        Watermark.Text = string.format("Fanta Xits | FPS: %d | Ping: %d | Players: %d",
            frames, math.floor(ping), #Players:GetPlayers())
        frames = 0
    end
end)

-- ==============================================
-- UI PRINCIPAL
-- ==============================================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 700, 0, 620)
MainFrame.Position = UDim2.new(0.5, -350, 0.5, -310)
MainFrame.BackgroundColor3 = Config.Theme.Background
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Config.Theme.Primary
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Config.Theme.Primary),
    ColorSequenceKeypoint.new(0.5, Config.Theme.Secondary),
    ColorSequenceKeypoint.new(1, Config.Theme.Primary)
})
Gradient.Parent = MainStroke

task.spawn(function()
    while MainStroke.Parent do
        for i = 0, 360, 4 do
            Gradient.Rotation = i
            task.wait(0.02)
        end
    end
end)

-- Header arrastável
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.new()
Header.BackgroundTransparency = 0.35
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 10)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -50, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "FANTA XITS ULTIMATE  •  v6.1"
Title.TextColor3 = Config.Theme.Text
Title.TextSize = 20
Title.Font = Enum.Font.GothamBlack
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0, 6)
CloseBtn.BackgroundColor3 = Config.Theme.Danger
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Header

local function setMenuVisible(state)
    MainFrame.Visible = state
    TweenService:Create(Blur, TweenInfo.new(0.25), { Size = state and 14 or 0 }):Play()
    if state then
        MainFrame.Size = UDim2.new(0, 700, 0, 620)
    end
end

CloseBtn.MouseButton1Click:Connect(function() setMenuVisible(false) end)

do -- drag
    local dragging, dragStart, startPos
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Barra de abas (horizontal)
local TabBar = Instance.new("ScrollingFrame")
TabBar.Size = UDim2.new(1, -20, 0, 40)
TabBar.Position = UDim2.new(0, 10, 0, 46)
TabBar.BackgroundTransparency = 1
TabBar.ScrollBarThickness = 3
TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
TabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
TabBar.ScrollingDirection = Enum.ScrollingDirection.X
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)
TabLayout.Parent = TabBar

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -20, 1, -140)
Content.Position = UDim2.new(0, 10, 0, 94)
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 4
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.Parent = MainFrame

local TabButtons, TabContainers = {}, {}
local CurrentTab

local function switchTab(name)
    for tabName, container in pairs(TabContainers) do
        container.Visible = (tabName == name)
        local btn = TabButtons[tabName]
        if btn then
            btn.BackgroundTransparency = (tabName == name) and 0.1 or 0.6
            btn.TextColor3 = (tabName == name) and Config.Theme.Primary or Config.Theme.Text
        end
    end
    CurrentTab = name
    Content.CanvasPosition = Vector2.new(0, 0)
end

local function CreateTab(name, icon)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 110, 0, 30)
    button.BackgroundColor3 = Color3.new()
    button.BackgroundTransparency = 0.6
    button.Text = icon .. " " .. name
    button.TextColor3 = Config.Theme.Text
    button.TextSize = 12
    button.Font = Enum.Font.Gotham
    button.AutoButtonColor = true
    button.Parent = TabBar

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.BackgroundTransparency = 1
    container.Visible = false
    container.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.Parent = container

    button.MouseButton1Click:Connect(function() switchTab(name) end)

    TabButtons[name] = button
    TabContainers[name] = container
    return container
end

local tabs = {
    { "Reconhecimento", "🔍" }, { "Economia", "💰" }, { "Social", "💬" },
    { "Automação", "⚙️" }, { "Combate", "⚔️" }, { "Veículos", "🚗" },
    { "Mundo", "🌍" }, { "Áudio", "🔊" }, { "Nicho RP", "🎭" },
    { "Trolls", "😈" }, { "Painel", "📊" }, { "Segurança", "🛡️" }
}
for _, t in ipairs(tabs) do CreateTab(t[1], t[2]) end

-- ==============================================
-- COMPONENTES
-- ==============================================
local function StyleRow(frame)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame
    return frame
end

local function CreateLabel(parent, text, color)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 24)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color or Config.Theme.Primary
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function CreateToggle(parent, name, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 34)
    frame.BackgroundColor3 = Color3.new()
    frame.BackgroundTransparency = 0.45
    StyleRow(frame)
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.75, 0, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Config.Theme.Text
    label.TextSize = Settings.FontSize
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 46, 0, 22)
    toggle.Position = UDim2.new(1, -54, 0.5, -11)
    toggle.TextSize = 10
    toggle.Font = Enum.Font.GothamBold
    toggle.TextColor3 = Color3.new(1, 1, 1)
    StyleRow(toggle)
    toggle.Parent = frame

    local enabled = default and true or false
    local function render()
        toggle.BackgroundColor3 = enabled and Config.Theme.Success or Color3.fromRGB(120, 40, 40)
        toggle.Text = enabled and "ON" or "OFF"
    end
    render()

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        render()
        if callback then pcall(callback, enabled) end
    end)

    return frame, toggle
end

local function CreateSlider(parent, name, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 44)
    frame.BackgroundColor3 = Color3.new()
    frame.BackgroundTransparency = 0.45
    StyleRow(frame)
    frame.Parent = parent

    local isInt = (default % 1 == 0) and (min % 1 == 0) and (max % 1 == 0)
    local value = math.clamp(default or min, min, max)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 0, 20)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Config.Theme.Text
    label.TextSize = Settings.FontSize
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -16, 0, 8)
    track.Position = UDim2.new(0, 8, 1, -14)
    track.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    track.Parent = frame
    StyleRow(track)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Config.Theme.Primary
    fill.BorderSizePixel = 0
    fill.Parent = track
    StyleRow(fill)

    local function render()
        local pct = (max ~= min) and (value - min) / (max - min) or 0
        fill.Size = UDim2.new(pct, 0, 1, 0)
        label.Text = isInt and string.format("%s: %d", name, value)
            or string.format("%s: %.2f", name, value)
    end
    render()

    local function setFromX(absX)
        local rel = (absX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
        local pct = math.clamp(rel, 0, 1)
        value = min + (max - min) * pct
        if isInt then value = math.floor(value + 0.5) end
        render()
        if callback then pcall(callback, value) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            setFromX(input.Position.X)
            local conn
            conn = RunService.RenderStepped:Connect(function()
                local state = UserInputService:GetMouseLocation()
                if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    conn:Disconnect()
                    return
                end
                setFromX(state.X)
            end)
        end
    end)

    return frame, track
end

local function CreateButton(parent, name, callback, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 32)
    button.BackgroundColor3 = color or Config.Theme.Primary
    button.BackgroundTransparency = 0.25
    button.Text = name
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = Settings.FontSize
    button.Font = Enum.Font.GothamBold
    StyleRow(button)
    button.Parent = parent
    button.MouseButton1Click:Connect(function()
        if callback then pcall(callback) end
    end)
    return button
end

-- ==============================================
-- ESP
-- ==============================================
local ActiveESP = {}

local function removeESP(targetPlayer)
    local esp = ActiveESP[targetPlayer]
    if esp and esp.Parent then esp:Destroy() end
    ActiveESP[targetPlayer] = nil
end

local function createESP(targetPlayer)
    local gui = Instance.new("BillboardGui")
    gui.Name = Config.GuiName .. "_ESP"
    gui.Size = UDim2.new(0, 160, 0, 40)
    gui.StudsOffset = Vector3.new(0, 3, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 2000

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = targetPlayer.Name
    nameLabel.TextSize = 14
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = gui

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Size = UDim2.new(1, 0, 0.5, 0)
    infoLabel.Position = UDim2.new(0, 0, 0.5, 0)
    infoLabel.BackgroundTransparency = 1
    infoLabel.TextSize = 12
    infoLabel.Font = Enum.Font.Gotham
    infoLabel.Parent = gui

    ActiveESP[targetPlayer] = gui
    return gui, nameLabel, infoLabel
end

local function UpdateESP()
    local myRoot = getRoot(character)
    for _, t in ipairs(Players:GetPlayers()) do
        if t == player then continue end

        local tRoot = getRoot(t.Character)
        local esp, nameLabel, infoLabel = ActiveESP[t], nil, nil
        if esp and esp.Parent then
            nameLabel = esp:FindFirstChildOfClass("TextLabel")
            infoLabel = esp:FindFirstChildOfClass("TextLabel")
            if nameLabel then
                local labels = esp:GetChildren()
                nameLabel = labels[1]
                infoLabel = labels[2]
            end
        end

        if Settings.ESP and tRoot then
            if not esp or not esp.Parent then
                esp, nameLabel, infoLabel = createESP(t)
                esp.Parent = tRoot
            end
            if nameLabel and infoLabel and myRoot then
                local dist = math.floor((myRoot.Position - tRoot.Position).Magnitude)
                local tool = t.Character:FindFirstChildOfClass("Tool")
                infoLabel.Text = dist .. " studs" .. (tool and (" | " .. tool.Name) or "")
                infoLabel.TextColor3 = Config.Theme.Text
                nameLabel.TextColor3 = Settings.Enemies[t.UserId] and Config.Theme.Danger
                    or Settings.Friends[t.UserId] and Config.Theme.Success
                    or IsStaff(t) and Config.Theme.Staff
                    or Config.Theme.Text
            end
        elseif esp and esp.Parent then
            removeESP(t)
        end
    end
end

-- ==============================================
-- FOV CIRCLE
-- ==============================================
local FOVCircle
pcall(function()
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 2
    FOVCircle.Color = Color3.fromRGB(255, 0, 0)
    FOVCircle.Transparency = 0.5
    FOVCircle.Visible = false
end)

local function FovRadiusPixels()
    local halfH = camera.ViewportSize.Y / 2
    local tanFov = math.tan(math.rad(Settings.AimbotFOV) / 2)
    local tanCam = math.tan(math.rad(camera.FieldOfView) / 2)
    return (tanFov / tanCam) * halfH
end

local function GetTargetInFOV()
    if not camera then return nil end
    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    local radius = FovRadiusPixels()
    local best, bestDist = nil, math.huge
    for _, t in ipairs(Players:GetPlayers()) do
        if t ~= player then
            local part = t.Character and (t.Character:FindFirstChild(Settings.AimbotPart)
                or t.Character:FindFirstChild("Head"))
            if part and part:IsA("BasePart") then
                local screen, onScreen = camera:WorldToViewportPoint(part.Position)
                if onScreen and screen.Z > 0 then
                    local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                    if d <= radius and d < bestDist then best, bestDist = t, d end
                end
            end
        end
    end
    return best
end

-- ==============================================
-- AIMBOT
-- ==============================================
RunService:Rendered... -- (placeholder)
RunService.RenderStepped:Connect(function()
    if FOVCircle then
        FOVCircle.Visible = Settings.Aimbot
        if Settings.Aimbot then
            local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
            FOVCircle.Position = center
            FOVCircle.Radius = FovRadiusPixels()
        end
    end
    if not Settings.Aimbot then return end
    local target = GetTargetInFOV()
    if not target then return end
    local part = target.Character and (target.Character:FindFirstChild(Settings.AimbotPart)
        or target.Character:FindFirstChild("Head"))
    if not part then return end
    local desired = CFrame.lookAt(camera.CFrame.Position, part.Position)
    local alpha = 1 - Settings.AimbotSmoothness
    camera.CFrame = camera.CFrame:Lerp(desired, alpha)
end)
local flyVelocity

local function destroyFly()
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
end
RunService.RenderStepped:Connect(function()
    if not humanoid or not humanoid.Parent then return end
    -- noclip
    if character then
        for _, p in ipairs(character:GetChildren()) do
            if p:IsA("BasePart") then p.CanCollide = not Settings.Noclip end
        end
    end
    -- speed/jump
    if humanoid.WalkSpeed ~= Settings.Speed then humanoid.WalkSpeed = Settings.Speed end
    if humanoid.JumpPower ~= Settings.JumpPower then humanoid.JumpPower = Settings.JumpPower end
    -- fly
    local r = getRoot(character)
    if Settings.Fly and r then
        if not flyVelocity or not flyVelocity.Parent then
            destroyFly()
            flyVelocity = Instance.new("BodyVelocity")
            flyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            flyVelocity.Velocity = Vector3.zero
            flyVelocity.Parent = r
        end
        local dir = Vector3.zero
        local cf = camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
        ...
        flyVelocity.Velocity = dir.Magnitude > 0 and dir.Unit * Settings.Speed * 3 or Vector3.zero
    else
        destroyFly()
    end
end)
local originalBrightness, originalFogEnd
task.spawn(function()
    local clock = 0
    while true do
        task.wait(0.5)
        Lighting.Brightness = Settings.Fullbright and 3 or (lightingDefaultBrightness)
    end
end)
local function applyReach()
    if not character then return end
    local tool = character:FindFirstChildOfClass("Tool")
    local handle = tool and tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then
        if Settings.Reach > 0 then
            ReachBase[tool] = ReachBase[tool] or handle.Size
            handle.Size = ReachBase[tool] * (1 + Settings.Reach / 10)
        else
            if ReachBase[tool] then handle.Size = ReachBase[tool]; ReachBase[tool] = nil end
        end
    end
end
local healthConn
local lastHealth = 0

local function onHealthChanged(health)
    if Settings.DamageCounter and lastHealth > 0 and health < lastHealth then
        Notify("DANO", "Você recebeu " .. math.floor(lastHealth - health) .. " de dano!", 2, Config.Theme.Danger)
    end
    lastHealth = health
end

local function setupCharacter(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    rootPart = char:WaitForChild("HumanoidRootPart")
    destroyFly()
    if healthConn then healthConn:Disconnect() end
    lastHealth = humanoid.Health
    healthConn = humanoid.HealthChanged:Connect(onHealthChanged)
    humanoid.Died:Connect(function()
        Settings.PlayerStats.Deaths += 1
    end)
    humanoid.WalkSpeed = Settings.Speed
    humanoid.JumpPower = Settings.JumpPower
    UpdateCache()
end
if player.Character then setupCharacter(player.Character) end
player.CharacterAdded:Connect(setupCharacter)
local dragging = false
track.InputBegan -> dragging = true; setFromX
UserInputService.InputChanged -> if dragging then setFromX(input.Position.X) end  -- but this is global
UserInputService.InputEnded -> dragging = false
-- ==============================================
-- (continuação — componentes de UI acima definidos)
-- ==============================================
-- ==============================================
-- CONFIGURAÇÕES
-- ==============================================
local Config = {
    GuiName = "FX_" .. math.random(1000, 9999),
    ProtectGui = true,
    PanicKey = Enum.KeyCode.P,
    Theme = {
        Primary = Color3.fromRGB(255, 128, 0),
        Secondary = Color3.fromRGB(128, 0, 255),
        Background = Color3.fromRGB(20, 20, 40),
        Text = Color3.fromRGB(255, 255, 255),
        Success = Color3.fromRGB(0, 255, 0),
        Danger = Color3.fromRGB(255, 0, 0),
        Warning = Color3.fromRGB(255, 255, 0),
        Staff = Color3.fromRGB(255, 0, 255)
    }
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local VirtualInput
pcall(function() VirtualInput = game:GetService("VirtualInputManager") end)

-- ==============================================
-- SETTINGS
-- ==============================================
local Settings = {
    StaffTracker = false, PlayerProfile = false, WeaponDetector = false,
    EventRadar = false, SuspectList = false, EncounterHistory = false,
    WealthEstimator = false, GroupCounter = false, AltDetector = false,
    PriceTracker = false, CheapAlert = false, Wishlist = false, ProfitCalculator = false,
    AnnouncementSniper = false, SalesLog = false, AutoBuyNPC = false,
    MentionAlert = false, ChatFilter = false, AutoReply = false, SlashCommands = false,
    ChatTranslator = false, PMHistory = false, PlayerMute = false,
    MacroRecorder = false, EventTrigger = false, ScheduledRoutine = false,
    AutoAccept = false, ActionQueue = false,
    Prediction = false, AntiAim = false, Hitmarker = false, DamageCounter = false,
    PeekAssist = false, InstantReload = false, TotalAmmo = false, TrainingDummy = false,
    AutoPilot = false, RouteRecorder = false, DriftAssist = false, AutoPark = false,
    SpeedHUD = false, LowerSuspension = false, GhostVehicle = false, CustomPaint = false,
    CallVehicle = false, HornLoop = false,
    GridSnap = false, SaveLayout = false, CloneProp = false, SpawnProps = false, DeleteProps = false,
    Soundboard = false, RadioSwap = false, ProximityBeep = false, BoostVolume = false,
    TaxiMode = false, MechanicMode = false, DoctorMode = false,
    PoliceMode = false, DeliveryMode = false, MiningMode = false,
    Favorites = false, Hotbar = false, CompactMode = false, Tooltips = false,
    Changelog = false, BugReport = false, ExportConfig = false, FontSize = 14, CategoryColors = false,
    PanicMode = false, VisualOnly = false, ModuleLimit = false, AntiCrash = false, HideGUI = false,
    Aimbot = false, AimbotFOV = 90, AimbotSmoothness = 0.5, AimbotPart = "Head",
    SilentAim = false, TriggerBot = false, AutoDefense = false, RapidFire = false,
    NoRecoil = false, InfiniteAmmo = false, Reach = 0,
    AutoSit = false, VehicleGodMode = false, InfiniteFuel = false, AutoRepair = false,
    PullVehicle = false, HoldVehicle = false,
    AutoWork = false, AutoCollect = false, AutoSell = false, AutoClaim = false, AntiAFK = false,
    FlingTarget = false, FreezeTarget = false, SpinTarget = false, OrbitTarget = false,
    PullTarget = false, PushTarget = false, ForceJump = false, ReverseWalk = false,
    NeonPlayer = false, InfiniteAlarm = false,
    ESP = false, VehicleESP = false, Chams = false, Fullbright = false, NoFog = false,
    Radar = false, CustomFOV = false, FOVValue = 70,
    Noclip = false, Fly = false, Speed = 16, JumpPower = 50,
    InfiniteJump = false, TeleportClick = false,
    Friends = {}, Enemies = {}, PlayerNotes = {}, CustomAlerts = {}, Waypoints = {},
    PlayerStats = { Kills = 0, Deaths = 0, MoneyEarned = 0, DistanceTraveled = 0,
                    PlayTime = 0, VehiclesStolen = 0, ItemsCollected = 0 },
    ServerStats = { TotalPlayers = 0, StaffOnline = 0, MostPopularArea = "Spawn",
                    ActiveVehicles = 0, TotalMoney = 0 }
}

-- ==============================================
-- PLAYER / PERSONAGEM
-- ==============================================
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

local character, humanoid, rootPart
local MainFrame, Blur -- declarados aqui porque doPanic usa

local function getRoot(c)
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- ==============================================
-- PROTEÇÃO DE GUI
-- ==============================================
local function protectGui(gui)
    if not Config.ProtectGui then return end
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(gui) end
    end)
    pcall(function()
        if gethui then gui.Parent = gethui() end
    end)
end

-- ==============================================
-- CACHE
-- ==============================================
local Cache = { Tools = {}, Vehicles = {}, Prompts = {}, Players = {} }

local function UpdateCache(skipPrompts)
    Cache.Tools = {}
    if character then
        for _, v in ipairs(character:GetChildren()) do
            if v:IsA("Tool") then Cache.Tools[v.Name] = v end
        end
    end

    Cache.Vehicles = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and (v:FindFirstChild("VehicleSeat") or v:FindFirstChild("Seat")) then
            Cache.Vehicles[v.Name] = v
        end
    end

    if not skipPrompts then
        Cache.Prompts = {}
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                Cache.Prompts[#Cache.Prompts + 1] = v
            end
        end
    end

    Cache.Players = {}
    for _, v in ipairs(Players:GetPlayers()) do
        Cache.Players[v.Name] = v
    end
end

-- ==============================================
-- NOTIFICAÇÕES (empilhadas)
-- ==============================================
local NotificationHolder = Instance.new("Frame")
NotificationHolder.Name = "FX_Notifications"
NotificationHolder.Size = UDim2.new(0, 300, 0, 400)
NotificationHolder.Position = UDim2.new(1, -320, 0, 20)
NotificationHolder.BackgroundTransparency = 1
NotificationHolder.Parent = playerGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.Padding = UDim.new(0, 6)
NotifLayout.Parent = NotificationHolder

local function Notify(title, message, duration, color)
    duration = duration or 3
    color = color or Config.Theme.Primary

    local frames = 0
    for _, c in ipairs(NotificationHolder:GetChildren()) do
        if c:IsA("Frame") then frames += 1 end
    end
    if frames > 10 then
        for _, c in ipairs(NotificationHolder:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() break end
        end
    end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 0)
    frame.AutomaticSize = Enum.AutomaticSize.Y
    frame.BackgroundColor3 = Config.Theme.Background
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.ClipsDescendants = true

    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = 1
    stroke.Transparency = 1
    stroke.Parent = frame

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 6)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = frame

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 2)
    list.Parent = frame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, 0, 0, 16)
    titleLabel.AutomaticSize = Enum.AutomaticSize.Y
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = color
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Parent = frame

    local msgLabel = Instance.new("TextLabel")
    msgLabel.Size = UDim2.new(1, 0, 0, 0)
    msgLabel.AutomaticSize = Enum.AutomaticSize.Y
    msgLabel.BackgroundTransparency = 1
    msgLabel.Text = message
    msgLabel.TextColor3 = Config.Theme.Text
    msgLabel.TextSize = 12
    msgLabel.TextWrapped = true
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.Parent = frame

    frame.Parent = NotificationHolder

    TweenService:Create(frame, TweenInfo.new(0.25), { BackgroundTransparency = 0.15 }):Play()
    TweenService:Create(stroke, TweenInfo.new(0.25), { Transparency = 0.2 }):Play()

    task.delay(duration, function()
        if not frame.Parent then return end
        TweenService:Create(frame, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
        TweenService:Create(stroke, TweenInfo.new(0.3), { Transparency = 1 }):Play()
        task.wait(0.32)
        if frame.Parent then frame:Destroy() end
    end)
end

-- ==============================================
-- ÁUDIO
-- ==============================================
local SoundEffects = { Alert = "rbxassetid://9113070471", Hit = "rbxassetid://9113070471" }

local function PlaySound(soundId)
    local sound = Instance.new("Sound")
    sound.SoundId = soundId
    sound.Parent = SoundService
    sound:Play()
    task.delay(2, function()
        if sound.Parent then sound:Destroy() end
    end)
end

-- ==============================================
-- STAFF
-- ==============================================
local StaffList = { "admin", "moderador", "owner", "staff", "developer", "creator" }

local function IsStaff(target)
    if not target then return false end
    local name = target.Name:lower()
    for _, staff in ipairs(StaffList) do
        if name:find(staff, 1, true) then return true end
    end
    return false
end

Players.PlayerAdded:Connect(function(newPlayer)
    if Settings.StaffTracker and IsStaff(newPlayer) then
        Notify("STAFF DETECTADO", newPlayer.Name .. " entrou no servidor!", 5, Config.Theme.Staff)
        PlaySound(SoundEffects.Alert)
    end
end)

-- ==============================================
-- AMIGOS / INIMIGOS / NOTAS / SUSPEITOS
-- ==============================================
local Suspects = {}

local function MarkAsFriend(target)
    if not target then return end
    Settings.Friends[target.UserId] = { Name = target.Name, Time = os.time() }
    Notify("Amigos", target.Name .. " marcado como amigo!", 3, Config.Theme.Success)
end

local function MarkAsEnemy(target)
    if not target then return end
    Settings.Enemies[target.UserId] = { Name = target.Name, Time = os.time() }
    Notify("Inimigos", target.Name .. " marcado como inimigo!", 3, Config.Theme.Danger)
end

local function AddNote(target, note)
    if not target or not note then return end
    Settings.PlayerNotes[target.UserId] = Settings.PlayerNotes[target.UserId] or {}
    table.insert(Settings.PlayerNotes[target.UserId], { Note = note, Time = os.time() })
    Notify("Notas", "Nota adicionada para " .. target.Name, 3)
end

local function AddSuspect(target)
    if not target then return end
    Suspects[target.UserId] = { Name = target.Name, Time = os.time(), Reason = "Manual" }
    Notify("SUSPEITO", target.Name .. " foi marcado!", 3, Config.Theme.Danger)
end

local function RemoveSuspect(target)
    if not target then return end
    Suspects[target.UserId] = nil
    Notify("SUSPEITO", target.Name .. " desmarcado!", 3, Config.Theme.Success)
end

-- ==============================================
-- PERFIL / ARMAS / ENCONTROS / RIQUEZA
-- ==============================================
local PlayerProfiles = {}
local ArmedPlayers = {}
local Encounters = {}
local WealthList = {}
local PriceHistory = {}
local WishlistItems = {}

local function GetPlayerProfile(target)
    if not target then return nil end
    local myRoot = getRoot(character)
    local profile = PlayerProfiles[target.UserId] or { Name = target.Name, JoinTime = os.time() }
    local tRoot = getRoot(target.Character)
    profile.Distance = (myRoot and tRoot) and (myRoot.Position - tRoot.Position).Magnitude or 0
    local th = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
    profile.InVehicle = th and th.SeatPart ~= nil or false
    profile.Armed = target.Character ~= nil and target.Character:FindFirstChildOfClass("Tool") ~= nil
    profile.Health = th and th.Health or 0
    PlayerProfiles[target.UserId] = profile
    return profile
end

local function UpdateWeaponDetector()
    if not Settings.WeaponDetector then return end
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Character then
            local tool = target.Character:FindFirstChildOfClass("Tool")
            if tool and not ArmedPlayers[target.UserId] then
                ArmedPlayers[target.UserId] = { Name = target.Name, Tool = tool.Name }
                Notify("ARMA DETECTADA", target.Name .. " está com " .. tool.Name, 3, Config.Theme.Danger)
            elseif not tool then
                ArmedPlayers[target.UserId] = nil
            end
        end
    end
end

local function TrackEncounters()
    if not Settings.EncounterHistory then return end
    local myRoot = getRoot(character)
    if not myRoot then return end
    for _, target in ipairs(Players:GetPlayers()) do
        local tRoot = getRoot(target.Character)
        if target ~= player and tRoot and (myRoot.Position - tRoot.Position).Magnitude < 10 then
            local e = Encounters[target.UserId]
            if e then
                e.LastSeen = os.time()
                e.Encounters += 1
            else
                Encounters[target.UserId] = { Name = target.Name, FirstSeen = os.time(),
                                              LastSeen = os.time(), Encounters = 1 }
            end
        end
    end
end

local function UpdateWealthList()
    if not Settings.WealthEstimator then return end
    WealthList = {}
    for _, target in ipairs(Players:GetPlayers()) do
        local ls = target:FindFirstChild("leaderstats")
        if target ~= player and ls then
            local money = 0
            for _, stat in ipairs(ls:GetChildren()) do
                if stat.Name:lower():find("money") or stat.Name:lower():find("cash") then
                    money += tonumber(stat.Value) or 0
                end
            end
            WealthList[#WealthList + 1] = { Name = target.Name, Money = money }
        end
    end
    table.sort(WealthList, function(a, b) return a.Money > b.Money end)
end

-- ==============================================
-- PRICE TRACKER (padrões corrigidos: 2 capturas)
-- ==============================================
local PricePatterns = {
    "vend[oe]ndo%s+(%w+)%s+por%s+(%d+)",
    "(%w+)%s+por%s+(%d+)",
    "pre[çc]o%s*[:=]?%s*(%w+)%s*(%d+)",
    "custa%s+(%d+)"
}

local function TrackPrices(message, author)
    if not Settings.PriceTracker then return end
    local lower = message:lower()
    for _, pattern in ipairs(PricePatterns) do
        local item, price = lower:match(pattern)
        local priceNum = tonumber(price)
        if item and priceNum then
            PriceHistory[item] = PriceHistory[item] or {}
            table.insert(PriceHistory[item], { Price = priceNum, Seller = author, Time = os.time() })

            if Settings.CheapAlert and #PriceHistory[item] > 3 then
                local sum = 0
                for _, p in ipairs(PriceHistory[item]) do sum += p.Price end
                local avg = sum / #PriceHistory[item]
                if priceNum < avg * 0.8 then
                    Notify("ITEM BARATO!", item .. " por " .. priceNum ..
                        " (média " .. math.floor(avg) .. ")", 5, Config.Theme.Warning)
                end
            end
            if Settings.Wishlist and WishlistItems[item] then
                Notify("WISHLIST!", item .. " por " .. priceNum, 5, Config.Theme.Success)
            end
            break
        end
    end
end

-- ==============================================
-- MACRO (VirtualInputManager)
-- ==============================================
local Macro = { Recording = false, Playing = false, Actions = {}, Index = 1 }

local function StartRecording()
    Macro.Recording, Macro.Actions = true, {}
    Notify("MACRO", "Gravando ações...", 2)
end

local function StopRecording()
    Macro.Recording = false
    Notify("MACRO", "Parado: " .. #Macro.Actions .. " ações", 2)
end

local function PlayMacro()
    if #Macro.Actions == 0 or Macro.Playing then return end
    if not VirtualInput then
        Notify("MACRO", "VirtualInputManager indisponível", 3, Config.Theme.Warning)
        return
    end
    Macro.Playing, Macro.Index = true, 1
    task.spawn(function()
        while Macro.Playing and Macro.Index <= #Macro.Actions do
            local a = Macro.Actions[Macro.Index]
            if a.Type == "Key" and a.Key then
                pcall(function()
                    VirtualInput:SendKeyEvent(true, a.Key, false, game)
                    task.wait(0.03)
                    VirtualInput:SendKeyEvent(false, a.Key, false, game)
                end)
            end
            task.wait(a.Delay or 0.1)
            Macro.Index += 1
        end
        Macro.Playing = false
    end)
end

UserInputService.InputBegan:Connect(function(input, processed)
    if Macro.Recording and not processed then
        table.insert(Macro.Actions, { Type = "Key", Key = input.KeyCode, Delay = 0.1 })
    end
end)

-- ==============================================
-- RADAR DE EVENTOS
-- ==============================================
local function AddEventMarker(position)
    if not Settings.EventRadar or typeof(position) ~= "Vector3" then return end
    local marker = Instance.new("Part")
    marker.Size = Vector3.new(2, 2, 2)
    marker.Position = position
    marker.Anchored, marker.CanCollide = true, false
    marker.Transparency, marker.Color = 0.5, Config.Theme.Danger
    local light = Instance.new("PointLight")
    light.Color = marker.Color
    light.Brightness, light.Range = 2, 10
    light.Parent = marker
    marker.Parent = Workspace
    task.delay(10, function()
        if marker.Parent then marker:Destroy() end
    end)
end

Workspace.DescendantAdded:Connect(function(desc)
    if not Settings.EventRadar or not desc:IsA("Sound") then return end
    local name = desc.Name:lower()
    if name:find("gun") or name:find("shot") or name:find("tiro") then
        local parent = desc.Parent
        if not parent then return end
        if parent:IsA("BasePart") then
            AddEventMarker(parent.Position)
        elseif parent:IsA("Model") then
            local r = parent:FindFirstChild("HumanoidRootPart")
            if r then AddEventMarker(r.Position) end
        end
    end
end)

-- ==============================================
-- HITMARKER
-- ==============================================
local Hitmarker = Instance.new("Frame")
Hitmarker.Size = UDim2.new(0, 30, 0, 30)
Hitmarker.Position = UDim2.new(0.5, -15, 0.5, -15)
Hitmarker.BackgroundTransparency = 1
Hitmarker.Visible = false
Hitmarker.Parent = playerGui
for _, rot in ipairs({ 45, -45 }) do
    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 2)
    line.Position = UDim2.new(0, 0, 0.5, -1)
    line.Rotation = rot
    line.BackgroundColor3 = Config.Theme.Danger
    line.BorderSizePixel = 0
    line.Parent = Hitmarker
end

local function ShowHitmarker()
    if not Settings.Hitmarker then return end
    Hitmarker.Visible = true
    PlaySound(SoundEffects.Hit)
    task.delay(0.12, function()
        Hitmarker.Visible = false
    end)
end

-- ==============================================
-- PREDIÇÃO
-- ==============================================
local function GetPredictedPosition(target, bulletSpeed)
    local tRoot = getRoot(target and target.Character)
    local myRoot = getRoot(character)
    if not Settings.Prediction or not tRoot or not myRoot then return nil end
    local t = (myRoot.Position - tRoot.Position).Magnitude / (bulletSpeed or 100)
    return tRoot.Position + tRoot.AssemblyLinearVelocity * t
end

-- ==============================================
-- ROTA
-- ==============================================
local Route, RecordingRoute = {}, false

local function StartRouteRecording()
    RecordingRoute, Route = true, {}
    Notify("VEÍCULOS", "Gravando rota...", 2)
end

local function StopRouteRecording()
    RecordingRoute = false
    Notify("VEÍCULOS", "Rota gravada: " .. #Route .. " pontos", 2)
end

local function PlayRoute()
    if #Route == 0 then return end
    task.spawn(function()
        for _, point in ipairs(Route) do
            local r = getRoot(character)
            if r then r.CFrame = point end
            task.wait(0.4)
        end
    end)
end

RunService.RenderStepped:Connect(function()
    if RecordingRoute then
        local r = getRoot(character)
        if r then Route[#Route + 1] = r.CFrame end
    end
end)

-- ==============================================
-- NICHOS RP
-- ==============================================
local TaxiTarget

local function TaxiMode()
    local myRoot = getRoot(character)
    if not myRoot then return end
    local tr = getRoot(TaxiTarget and TaxiTarget.Character)
    if not tr then
        local best, bestDist = nil, math.huge
        for _, t in ipairs(Players:GetPlayers()) do
            local r = getRoot(t.Character)
            if t ~= player and r then
                local d = (myRoot.Position - r.Position).Magnitude
                if d < bestDist then best, bestDist = t, d end
            end
        end
        TaxiTarget = best
        tr = getRoot(best and best.Character)
    end
    if tr and (myRoot.Position - tr.Position).Magnitude > 8 then
        myRoot.CFrame = CFrame.new(tr.Position + Vector3.new(0, 3, -6))
    end
end

local function DoctorMode()
    for _, t in ipairs(Players:GetPlayers()) do
        local h = t.Character and t.Character:FindFirstChildOfClass("Humanoid")
        if h and h.Health > 0 and h.Health < h.MaxHealth then
            h.Health = h.MaxHealth
            Notify("MÉDICO", t.Name .. " curado!", 2, Config.Theme.Success)
        end
    end
end

local PoliceWeld

local function PoliceMode()
    local myRoot = getRoot(character)
    if not myRoot then return end
    local suspect, bestDist = nil, 20
    for _, t in ipairs(Players:GetPlayers()) do
        local r = getRoot(t.Character)
        if t ~= player and Suspects[t.UserId] and r then
            local d = (myRoot.Position - r.Position).Magnitude
            if d < bestDist then suspect, bestDist = t, d end
        end
    end
    if not suspect then return end
    local tr = getRoot(suspect.Character)
    if not tr then return end
    if PoliceWeld and PoliceWeld.Parent and PoliceWeld.Part1
        and PoliceWeld.Part1:IsDescendantOf(suspect.Character) then
        return
    end
    if PoliceWeld and PoliceWeld.Parent then PoliceWeld:Destroy() end
    local weld = Instance.new("Weld")
    weld.Part0, weld.Part1, weld.C0 = myRoot, tr, CFrame.new(0, 0, -3)
    weld.Parent = myRoot
    PoliceWeld = weld
    Notify("POLÍCIA", suspect.Name .. " algemado!", 3, Config.Theme.Danger)
end

-- ==============================================
-- CHAT
-- ==============================================
local function sayMessage(msg)
    local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
    local req = events and events:FindFirstChild("SayMessageRequest")
    if not req then return false end
    pcall(function() req:InvokeServer(msg, "All") end)
    return true
end

-- ==============================================
-- COMANDOS
-- ==============================================
local function cycleTargetPart()
    local order = { "Head", "UpperTorso", "Torso", "HumanoidRootPart" }
    local idx = table.find(order, Settings.AimbotPart) or 1
    Settings.AimbotPart = order[(idx % #order) + 1]
    Notify("Aimbot", "Parte alvo: " .. Settings.AimbotPart, 2)
end

local function doPanic()
    Settings.PanicMode = true
    Settings.Aimbot, Settings.Noclip, Settings.Fly = false, false, false
    Settings.ESP, Settings.Chams, Settings.Radar = false, false, false
    Notify("SEGURANÇA", "PANIC MODE ATIVADO!", 5, Config.Theme.Danger)
    if MainFrame then MainFrame.Visible = false end
    if Blur then Blur.Size = 0 end
end

local Commands = {
    god = function()
        if humanoid then humanoid.MaxHealth, humanoid.Health = math.huge, math.huge end
        Notify("Comando", "God mode ativado!", 2)
    end,
    speed = function(arg)
        Settings.Speed = tonumber(arg) or 16
        Notify("Comando", "Velocidade: " .. Settings.Speed, 2)
    end,
    tp = function(arg)
        local t = arg and Players:FindFirstChild(arg)
        local tr, r = getRoot(t and t.Character), getRoot(character)
        if tr and r then
            r.CFrame = tr.CFrame + Vector3.new(0, 3, 0)
            Notify("Comando", "Teleportado para " .. t.Name, 2)
        end
    end,
    kill = function(arg)
        local t = arg and Players:FindFirstChild(arg)
        local h = t and t.Character and t.Character:FindFirstChildOfClass("Humanoid")
        if h then h.Health = 0; Notify("Comando", t.Name .. " eliminado!", 2) end
    end,
    fly = function()
        Settings.Fly = not Settings.Fly
        Notify("Comando", "Fly: " .. (Settings.Fly and "ON" or "OFF"), 2)
    end,
    noclip = function()
        Settings.Noclip = not Settings.Noclip
        Notify("Comando", "Noclip: " .. (Settings.Noclip and "ON" or "OFF"), 2)
    end,
    friend = function(arg) MarkAsFriend(arg and Players:FindFirstChild(arg)) end,
    enemy = function(arg) MarkAsEnemy(arg and Players:FindFirstChild(arg)) end,
    suspect = function(arg) AddSuspect(arg and Players:FindFirstChild(arg)) end,
    note = function(arg)
        local name, note = (arg or ""):match("(%w+)%s+(.+)")
        if name and note then AddNote(Players:FindFirstChild(name), note) end
    end,
    stats = function()
        local s = Settings.PlayerStats
        Notify("Stats", string.format("Tempo: %d min | Distância: %d studs",
            math.floor(s.PlayTime / 60), math.floor(s.DistanceTraveled)), 5)
    end,
    help = function()
        Notify("Comandos", "/god /speed [v] /tp [n] /kill [n] /fly /noclip\n"
            .. "/friend [n] /enemy [n] /suspect [n] /note [n] [txt] /stats", 8)
    end
}

-- ==============================================
-- CHAT LISTENER (comandos só do próprio jogador)
-- ==============================================
local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
local messagePosted = chatEvents and chatEvents:FindFirstChild("OnMessageDoneFiltering")
if messagePosted then
    messagePosted.OnClientEvent:Connect(function(data)
        local author, message = data.FromSpeaker, data.Message
        if not author or not message then return end

        if author == player.Name and Settings.SlashCommands and message:sub(1, 1) == "/" then
            local cmd, arg = message:match("^/(%w+)%s*(.*)$")
            if cmd and Commands[cmd] then
                pcall(Commands[cmd], (arg and arg ~= "") and arg or nil)
            end
        end

        if Settings.MentionAlert and author ~= player.Name
            and message:lower():find(player.Name:lower(), 1, true) then
            Notify("MENÇÃO", author .. " mencionou você!", 5, Config.Theme.Warning)
            PlaySound(SoundEffects.Alert)
        end

        TrackPrices(message, author)
    end)
end

-- ==============================================
-- HUD BASE
-- ==============================================
Blur = Instance.new("BlurEffect")
Blur.Size = 0
Blur.Parent = Lighting

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = Config.GuiName
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = playerGui
protectGui(ScreenGui)
NotificationHolder.Parent = ScreenGui
Hitmarker.Parent = ScreenGui

-- ==============================================
-- RADAR
-- ==============================================
local RadarFrame = Instance.new("Frame")
RadarFrame.Size = UDim2.new(0, 180, 0, 180)
RadarFrame.Position = UDim2.new(0, 10, 0, 90)
RadarFrame.BackgroundColor3 = Color3.new()
RadarFrame.BackgroundTransparency = 0.4
RadarFrame.Visible = false
RadarFrame.ClipsDescendants = true
RadarFrame.Parent = ScreenGui

local radarCorner = Instance.new("UICorner")
radarCorner.CornerRadius = UDim.new(0, 8)
radarCorner.Parent = RadarFrame

local radarDots = {}

local function UpdateRadar()
    for _, dot in pairs(radarDots) do
        if dot.Parent then dot:Destroy() end
    end
    radarDots = {}
    local myRoot = getRoot(character)
    RadarFrame.Visible = Settings.Radar and true or false
    if not Settings.Radar or not myRoot then return end

    local myPos = myRoot.Position
    local look = camera.CFrame.LookVector
    local angle = math.atan2(look.X, look.Z)

    for _, t in ipairs(Players:GetPlayers()) do
        local r = getRoot(t.Character)
        if t ~= player and r then
            local rel = CFrame.Angles(0, -angle, 0) * (r.Position - myPos)
            local px = math.clamp(rel.X * 2.2, -85, 85)
            local pz = math.clamp(rel.Z * 2.2, -85, 85)
            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 5, 0, 5)
            dot.Position = UDim2.new(0.5, px - 2, 0.5, pz - 2)
            dot.BackgroundColor3 = Settings.Enemies[t.UserId] and Config.Theme.Danger
                or Settings.Friends[t.UserId] and Config.Theme.Success
                or IsStaff(t) and Config.Theme.Staff
                or Config.Theme.Primary
            dot.Parent = RadarFrame
            radarDots[t.UserId] = dot
        end
    end
end

-- ==============================================
-- ANTI-BAN (seguro)
-- ==============================================
pcall(function()
    local oldKick = game.Kick
    game.Kick = function(...)
        warn("[Fanta Xits] Kick interceptado")
        return oldKick and oldKick(...)
    end
    local oldBan = game.Ban
    game.Ban = function(...)
        warn("[Fanta Xits] Ban interceptado")
        return oldBan and oldBan(...)
    end
end)

-- ==============================================
-- WATERMARK
-- ==============================================
local Watermark = Instance.new("TextLabel")
Watermark.Size = UDim2.new(0, 300, 0, 22)
Watermark.Position = UDim2.new(0, 10, 1, -32)
Watermark.BackgroundColor3 = Config.Theme.Background
Watermark.BackgroundTransparency = 0.4
Watermark.TextColor3 = Config.Theme.Text
Watermark.TextSize = 12
Watermark.Font = Enum.Font.Gotham
Watermark.TextXAlignment = Enum.TextXAlignment.Left
Watermark.Parent = ScreenGui

task.spawn(function()
    local frames = 0
    RunService.RenderStepped:Connect(function() frames += 1 end)
    while Watermark.Parent do
        task.wait(1)
        local ping = 0
        pcall(function()
            ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        Watermark.Text = string.format("Fanta Xits | FPS: %d | Ping: %d | Players: %d",
            frames, math.floor(ping), #Players:GetPlayers())
        frames = 0
    end
end)

-- ==============================================
-- MAINFRAME
-- ==============================================
MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 700, 0, 620)
MainFrame.Position = UDim2.new(0.5, -350, 0.5, -310)
MainFrame.BackgroundColor3 = Config.Theme.Background
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Config.Theme.Primary
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

local Gradient = Instance.new("UIGradient")
Gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Config.Theme.Primary),
    ColorSequenceKeypoint.new(0.5, Config.Theme.Secondary),
    ColorSequenceKeypoint.new(1, Config.Theme.Primary)
})
Gradient.Parent = MainStroke

task.spawn(function()
    while MainStroke.Parent do
        for i = 0, 360, 4 do
            Gradient.Rotation = i
            task.wait(0.02)
        end
    end
end)

-- cabeçalho arrastável
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.new()
Header.BackgroundTransparency = 0.35
Header.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -50, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "FANTA XITS ULTIMATE"
Title.TextColor3 = Config.Theme.Text
Title.TextSize = 20
Title.Font = Enum.Font.GothamBlack
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0, 6)
CloseBtn.BackgroundColor3 = Config.Theme.Danger
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Header

local function setMenuVisible(state)
    MainFrame.Visible = state
    TweenService:Create(Blur, TweenInfo.new(0.25), { Size = state and 14 or 0 }):Play()
end

CloseBtn.MouseButton1Click:Connect(function() setMenuVisible(false) end)

do
    local dragging, dragStart, startPos
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- barra de abas horizontal com scroll
local TabBar = Instance.new("ScrollingFrame")
TabBar.Size = UDim2.new(1, -20, 0, 34)
TabBar.Position = UDim2.new(0, 10, 0, 46)
TabBar.BackgroundTransparency = 1
TabBar.BorderSizePixel = 0
TabBar.ScrollBarThickness = 3
TabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
TabBar.ScrollingDirection = Enum.ScrollingDirection.X
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)
TabLayout.Parent = TabBar

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -20, 1, -136)
Content.Position = UDim2.new(0, 10, 0, 88)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = MainFrame

local TabButtons, TabContainers = {}, {}
local CurrentTab

local function switchTab(name)
    for tabName, container in pairs(TabContainers) do
        container.Visible = (tabName == name)
        local btn = TabButtons[tabName]
        if btn then
            btn.BackgroundTransparency = (tabName == name) and 0.15 or 0.6
            btn.TextColor3 = (tabName == name) and Config.Theme.Primary or Config.Theme.Text
        end
    end
    CurrentTab = name
    Content.CanvasPosition = Vector2.new(0, 0)
end

local function CreateTab(name, icon)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 108, 0, 28)
    button.BackgroundColor3 = Color3.new()
    button.BackgroundTransparency = 0.6
    button.Text = icon .. " " .. name
    button.TextColor3 = Config.Theme.Text
    button.TextSize = 12
    button.Font = Enum.Font.Gotham
    button.Parent = TabBar

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -8, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.BackgroundTransparency = 1
    container.Visible = false
    container.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.Parent = container

    button.MouseButton1Click:Connect(function() switchTab(name) end)

    TabButtons[name] = button
    TabContainers[name] = container
    return container
end

-- ==============================================
-- COMPONENTES
-- ==============================================
local function StyleRow(inst)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = inst
    return inst
end

local function CreateToggle(parent, name, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 34)
    frame.BackgroundColor3 = Color3.new()
    frame.BackgroundTransparency = 0.45
    StyleRow(frame)
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.75, 0, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Config.Theme.Text
    label.TextSize = Settings.FontSize
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 46, 0, 22)
    toggle.Position = UDim2.new(1, -54, 0.5, -11)
    toggle.TextSize = 10
    toggle.Font = Enum.Font.GothamBold
    toggle.TextColor3 = Color3.new(1, 1, 1)
    StyleRow(toggle)
    toggle.Parent = frame

    local enabled = default and true or false
    local function render()
        toggle.BackgroundColor3 = enabled and Config.Theme.Success or Color3.fromRGB(120, 40, 40)
        toggle.Text = enabled and "ON" or "OFF"
    end
    render()

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        render()
        if callback then pcall(callback, enabled) end
    end)

    return frame, toggle
end

local function CreateSlider(parent, name, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 46)
    frame.BackgroundColor3 = Color3.new()
    frame.BackgroundTransparency = 0.45
    StyleRow(frame)
    frame.Parent = parent

    local isInt = (default % 1 == 0)
    local value = math.clamp(default or min, min, max)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 0, 20)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Config.Theme.Text
    label.TextSize = Settings.FontSize
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -16, 0, 8)
    track.Position = UDim2.new(0, 8, 1, -16)
    track.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    StyleRow(track)
    track.Parent = frame

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Config.Theme.Primary
    fill.BorderSizePixel = 0
    StyleRow(fill)
    fill.Parent = track

    local function render()
        local pct = (max ~= min) and (value - min) / (max - min) or 0
        fill.Size = UDim2.new(pct, 0, 1, 0)
        label.Text = isInt and string.format("%s: %d", name, value)
            or string.format("%s: %.2f", name, value)
    end
    render()

    local function setFromX(absX)
        local pct = math.clamp((absX - track.AbsolutePosition.X)
            / math.max(track.AbsoluteSize.X, 1), 0, 1)
        value = min + (max - min) * pct
        if isInt then value = math.floor(value + 0.5) end
        render()
        if callback then pcall(callback, value) end
    end

    local dragging = false
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return frame, track
end

local function CreateButton(parent, name, callback, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 30)
    button.BackgroundColor3 = color or Config.Theme.Primary
    button.BackgroundTransparency = 0.25
    button.Text = name
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = Settings.FontSize
    button.Font = Enum.Font.GothamBold
    StyleRow(button)
    button.Parent = parent
    button.MouseButton1Click:Connect(function()
        if callback then pcall(callback) end
    end)
    return button
end

-- ==============================================
-- ESP
-- ==============================================
local ActiveESP = {}

local function removeESP(t)
    local esp = ActiveESP[t]
    if esp and esp.Parent then esp:Destroy() end
    ActiveESP[t] = nil
end

local function UpdateESP()
    local myRoot = getRoot(character)
    for _, t in ipairs(Players:GetPlayers()) do
        if t ~= player then
            local tRoot = getRoot(t.Character)
            local esp = ActiveESP[t]

            if Settings.ESP and tRoot then
                if not esp or not esp.Parent then
                    esp = Instance.new("BillboardGui")
                    esp.Size = UDim2.new(0, 160, 0, 36)
                    esp.StudsOffset = Vector3.new(0, 3, 0)
                    esp.AlwaysOnTop = true

                    local nl = Instance.new("TextLabel")
                    nl.Name = "NameLabel"
                    nl.Size = UDim2.new(1, 0, 0.5, 0)
                    nl.BackgroundTransparency = 1
                    nl.TextSize = 14
                    nl.Font = Enum.Font.GothamBold
                    nl.Parent = esp

                    local il = Instance.new("TextLabel")
                    il.Name = "InfoLabel"
                    il.Size = UDim2.new(1, 0, 0.5, 0)
                    il.Position = UDim2.new(0, 0, 0.5, 0)
                    il.BackgroundTransparency = 1
                    il.TextSize = 12
                    il.Font = Enum.Font.Gotham
                    il.Parent = esp

                    esp.Parent = tRoot
                    ActiveESP[t] = esp
                end
                local nl, il = esp:FindFirstChild("NameLabel"), esp:FindFirstChild("InfoLabel")
                if nl and myRoot then
                    nl.Text = t.Name
                    nl.TextColor3 = Settings.Enemies[t.UserId] and Config.Theme.Danger
                        or Settings.Friends[t.UserId] and Config.Theme.Success
                        or IsStaff(t) and Config.Theme.Staff
                        or Config.Theme.Text
                    il.Text = math.floor((myRoot.Position - tRoot.Position).Magnitude) .. " studs"
                    il.TextColor3 = Config.Theme.Warning
                end
            elseif esp and esp.Parent then
                removeESP(t)
            end
        end
    end
end

-- ==============================================
-- FOV / MIRA
-- ==============================================
local FOVCircle
pcall(function()
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 2
    FOVCircle.Color = Color3.fromRGB(255, 0, 0)
    FOVCircle.Transparency = 0.5
    FOVCircle.Visible = false
end)

local function FovRadiusPixels()
    return (math.tan(math.rad(Settings.AimbotFOV) / 2)
        / math.tan(math.rad(camera.FieldOfView) / 2)) * (camera.ViewportSize.Y / 2)
end

local function GetTargetInFOV()
    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    local radius = FovRadiusPixels()
    local best, bestDist = nil, math.huge
    for _, t in ipairs(Players:GetPlayers()) do
        if t ~= player and t.Character then
            local part = t.Character:FindFirstChild(Settings.AimbotPart)
                or t.Character:FindFirstChild("Head")
            if part and part:IsA("BasePart") then
                local screen, onScreen = camera:WorldToViewportPoint(part.Position)
                if onScreen and screen.Z > 0 then
                    local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                    if d <= radius and d < bestDist then best, bestDist = t, d end
                end
            end
        end
    end
    return best
end

-- ==============================================
-- BODY VELOCITY (FLY)
-- ==============================================
local flyVelocity

local function destroyFly()
    if flyVelocity then flyVelocity:Destroy(); flyVelocity = nil end
end

-- ==============================================
-- SETUP DO PERSONAGEM
-- ==============================================
local healthConn, lastHealth = nil, 0
local reachBase = {}

local function applyReach()
    if not character then return end
    local tool = character:FindFirstChildOfClass("Tool")
    local handle = tool and tool:FindFirstChild("Handle")
    if handle and handle:IsA("BasePart") then
        if Settings.Reach > 0 then
            reachBase[tool] = reachBase[tool] or handle.Size
            handle.Size = reachBase[tool] * (1 + Settings.Reach / 10)
        elseif reachBase[tool] then
            handle.Size = reachBase[tool]
            reachBase[tool] = nil
        end
    end
end

local function setupCharacter(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    rootPart = char:WaitForChild("HumanoidRootPart")
    destroyFly()

    if healthConn then healthConn:Disconnect() end
    lastHealth = humanoid.Health
    healthConn = humanoid.HealthChanged:Connect(function(hp)
        if Settings.DamageCounter and hp < lastHealth then
            Notify("DANO", "Você recebeu " .. math.floor(lastHealth - hp) .. " de dano!",
                2, Config.Theme.Danger)
        end
        lastHealth = hp
    end)
    humanoid.Died:Connect(function()
        Settings.PlayerStats.Deaths += 1
        destroyFly()
    end)

    humanoid.WalkSpeed = Settings.Speed
    humanoid.JumpPower = Settings.JumpPower
    UpdateCache()
end

if player.Character then setupCharacter(player.Character) end
player.CharacterAdded:Connect(setupCharacter)

-- ==============================================
-- LOOPS DE ESTADO
-- ==============================================
RunService.RenderStepped:Connect(function()
    -- Noclip
    if character then
        for _, p in ipairs(character:GetChildren()) do
            if p:IsA("BasePart") then p.CanCollide = not Settings.Noclip end
        end
    end

    -- Speed / Jump
    if humanoid and humanoid.Parent then
        if humanoid.WalkSpeed ~= Settings.Speed then humanoid.WalkSpeed = Settings.Speed end
        if humanoid.JumpPower ~= Settings.JumpPower then humanoid.JumpPower = Settings.JumpPower end
    end

    -- Fly
    local r = getRoot(character)
    if Settings.Fly and r then
        if not flyVelocity or not flyVelocity.Parent then
            destroyFly()
            flyVelocity = Instance.new("BodyVelocity")
            flyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            flyVelocity.Velocity = Vector3.zero
            flyVelocity.Parent = r
        end
        local dir = Vector3.zero
        local cf = camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.yAxis end
        flyVelocity.Velocity = dir.Magnitude > 0 and dir.Unit * (Settings.Speed * 3) or Vector3.zero
    else
        destroyFly()
    end

    -- FOV visual + aimbot
    if FOVCircle then
        FOVCircle.Visible = Settings.Aimbot
        if Settings.Aimbot then
            FOVCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
            FOVCircle.Radius = FovRadiusPixels()
        end
    end
    if Settings.Aimbot then
        local target = GetTargetInFOV()
        local part = target and target.Character
            and (target.Character:FindFirstChild(Settings.AimbotPart)
                or target.Character:FindFirstChild("Head"))
        if part then
            local desired = CFrame.lookAt(camera.CFrame.Position, part.Position)
            camera.CFrame = camera.CFrame:Lerp(desired, 1 - Settings.AimbotSmoothness)
        end
    end
end)

-- visuals simples
task.spawn(function()
    local baseBrightness = Lighting.Brightness
    local baseFogEnd = Lighting.FogEnd
    local baseFOV = camera.FieldOfView
    while ScreenGui.Parent do
        task.wait(0.5)
        Lighting.Brightness = Settings.Fullbright and 3 or baseBrightness
        Lighting.FogEnd = Settings.NoFog and 1e5 or baseFogEnd
        camera.FieldOfView = Settings.CustomFOV and Settings.FOVValue or baseFOV
        applyReach()
    end
end)

UserInputService.JumpRequest:Connect(function()
    if Settings.InfiniteJump and humanoid and humanoid.Parent then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- hitmarker ao atirar
task.spawn(function()
    while ScreenGui.Parent do
        local tool = character and character:FindFirstChildOfClass("Tool")
        if tool then ShowHitmarker() end
        task.wait(0.15)
    end
end)
-- ==============================================
-- CONFIGURAÇÃO DAS ABAS
-- ==============================================
local tabDefs = {
    { "Reconhecimento", "🔍", function(tab)
        CreateToggle(tab, "Staff Tracker", Settings.StaffTracker, function(v) Settings.StaffTracker = v end)
        CreateToggle(tab, "Perfil de Jogador", Settings.PlayerProfile, function(v) Settings.PlayerProfile = v end)
        CreateToggle(tab, "Detector de Arma", Settings.WeaponDetector, function(v) Settings.WeaponDetector = v end)
        CreateToggle(tab, "Radar de Eventos", Settings.EventRadar, function(v) Settings.EventRadar = v end)
        CreateToggle(tab, "Histórico de Encontros", Settings.EncounterHistory, function(v) Settings.EncounterHistory = v end)
        CreateToggle(tab, "Estimativa de Riqueza", Settings.WealthEstimator, function(v) Settings.WealthEstimator = v end)
        CreateButton(tab, "Ver Suspeitos", function()
            local m = "=== SUSPEITOS ==="
            for _, s in pairs(Suspects) do m = m .. "\n" .. s.Name end
            Notify("Suspeitos", m, 5)
        end)
        CreateButton(tab, "Ver Ranking de Riqueza", function()
            UpdateWealthList()
            local m = "=== RANKING ==="
            for i, d in ipairs(WealthList) do
                if i > 10 then break end
                m = m .. "\n" .. i .. ". " .. d.Name .. " - $" .. d.Money
            end
            Notify("Riqueza", m, 5)
        end)
        CreateButton(tab, "Ver Estatísticas", function()
            local s = Settings.PlayerStats
            Notify("Stats", string.format("Mortes: %d | Tempo: %d min | Distância: %d",
                s.Deaths, math.floor(s.PlayTime / 60), math.floor(s.DistanceTraveled)), 5)
        end)
    end },

    { "Economia", "💰", function(tab)
        CreateToggle(tab, "Price Tracker", Settings.PriceTracker, function(v) Settings.PriceTracker = v end)
        CreateToggle(tab, "Alerta de Item Barato", Settings.CheapAlert, function(v) Settings.CheapAlert = v end)
        CreateToggle(tab, "Lista de Desejos", Settings.Wishlist, function(v) Settings.Wishlist = v end)
        CreateButton(tab, "Ver Histórico de Preços", function()
            local m = "=== PREÇOS ==="
            for item, prices in pairs(PriceHistory) do
                m = m .. "\n" .. item .. ": $" .. prices[#prices].Price
            end
            Notify("Preços", m, 5)
        end)
    end },

    { "Social", "💬", function(tab)
        CreateToggle(tab, "Alerta de Menção", Settings.MentionAlert, function(v) Settings.MentionAlert = v end)
        CreateToggle(tab, "Comandos Slash", Settings.SlashCommands, function(v) Settings.SlashCommands = v end)
        CreateToggle(tab, "Tradutor de Chat", Settings.ChatTranslator, function(v) Settings.ChatTranslator = v end)
        CreateButton(tab, "Dizer mensagem de teste", function()
            if not sayMessage("Fanta Xits carregado!") then
                Notify("Chat", "Chat legado não encontrado", 3, Config.Theme.Warning)
            end
        end)
    end },

    { "Automação", "⚙️", function(tab)
        CreateToggle(tab, "Gravador de Macro", Settings.MacroRecorder, function(v) Settings.MacroRecorder = v end)
        CreateToggle(tab, "Anti-AFK", Settings.AntiAFK, function(v) Settings.AntiAFK = v end)
        CreateButton(tab, "Iniciar Gravação", StartRecording)
        CreateButton(tab, "Parar Gravação", StopRecording)
        CreateButton(tab, "Reproduzir Macro", PlayMacro)
    end },

    { "Combate", "⚔️", function(tab)
        CreateToggle(tab, "Aimbot", Settings.Aimbot, function(v) Settings.Aimbot = v end)
        CreateSlider(tab, "FOV do Aimbot", 10, 300, Settings.AimbotFOV, function(v) Settings.AimbotFOV = v end)
        CreateSlider(tab, "Suavidade", 0.05, 1, Settings.AimbotSmoothness, function(v) Settings.AimbotSmoothness = v end)
        CreateButton(tab, "Alternar Parte Alvo", cycleTargetPart)
        CreateToggle(tab, "Prediction", Settings.Prediction, function(v) Settings.Prediction = v end)
        CreateToggle(tab, "Hitmarker", Settings.Hitmarker, function(v) Settings.Hitmarker = v end)
        CreateToggle(tab, "Contador de Dano", Settings.DamageCounter, function(v) Settings.DamageCounter = v end)
        CreateToggle(tab, "Auto-Defesa", Settings.AutoDefense, function(v) Settings.AutoDefense = v end)
        CreateToggle(tab, "No Recoil", Settings.NoRecoil, function(v) Settings.NoRecoil = v end)
        CreateSlider(tab, "Alcance (studs)", 0, 20, Settings.Reach, function(v) Settings.Reach = v end)
        CreateButton(tab, "Spawn Dummy de Treino", function()
            local r = getRoot(character)
            if not r then return end
            local dummy = Instance.new("Model")
            dummy.Name = "TrainingDummy"
            local part = Instance.new("Part")
            part.Size = Vector3.new(2, 5, 1)
            part.CFrame = r.CFrame * CFrame.new(0, 0, -10)
            part.Anchored, part.Color = true, Config.Theme.Danger
            part.Parent = dummy
            local h = Instance.new("Humanoid")
            h.MaxHealth, h.Health = 100, 100
            h.Parent = dummy
            dummy.Parent = Workspace
            Notify("Combate", "Dummy spawnado!", 3)
        end)
    end },

    { "Veículos", "🚗", function(tab)
        CreateToggle(tab, "Gravador de Rota", Settings.RouteRecorder, function(v) Settings.RouteRecorder = v end)
        CreateToggle(tab, "HUD de Velocidade", Settings.SpeedHUD, function(v) Settings.SpeedHUD = v end)
        CreateToggle(tab, "Carro Fantasma", Settings.GhostVehicle, function(v) Settings.GhostVehicle = v end)
        CreateButton(tab, "Iniciar Gravação de Rota", StartRouteRecording)
        CreateButton(tab, "Parar Gravação", StopRouteRecording)
        CreateButton(tab, "Reproduzir Rota", PlayRoute)
    end },

    { "Mundo", "🌍", function(tab)
        CreateButton(tab, "Spawn Cone", function()
            local r = getRoot(character)
            if not r then return end
            local cone = Instance.new("Part")
            cone.Shape = Enum.PartType.Cylinder
            cone.Size = Vector3.new(2, 1, 1)
            cone.CFrame = r.CFrame * CFrame.new(0, 1, -5)
            cone.Anchored, cone.Color = true, Config.Theme.Warning
            cone.Parent = Workspace
            Notify("Mundo", "Cone spawnado!", 2)
        end)
        CreateButton(tab, "Spawn Placa", function()
            local r = getRoot(character)
            if not r then return end
            local plate = Instance.new("Part")
            plate.Size = Vector3.new(4, 2, 0.1)
            plate.CFrame = r.CFrame * CFrame.new(0, 1, -5)
            plate.Anchored, plate.Color = true, Config.Theme.Primary
            plate.Parent = Workspace
            Notify("Mundo", "Placa spawnada!", 2)
        end)
    end },

    { "Áudio", "🔊", function(tab)
        CreateToggle(tab, "Soundboard", Settings.Soundboard, function(v) Settings.Soundboard = v end)
        CreateToggle(tab, "Boost de Volume", Settings.BoostVolume, function(v) Settings.BoostVolume = v end)
        CreateButton(tab, "Tocar Alerta", function() PlaySound(SoundEffects.Alert) end)
    end },

    { "Nicho RP", "🎭", function(tab)
        CreateToggle(tab, "Modo Taxista", Settings.TaxiMode, function(v) Settings.TaxiMode = v; TaxiTarget = nil end)
        CreateToggle(tab, "Modo Médico", Settings.DoctorMode, function(v) Settings.DoctorMode = v end)
        CreateToggle(tab, "Modo Policial", Settings.PoliceMode, function(v) Settings.PoliceMode = v end)
        CreateButton(tab, "Executar Modos Ativos", function()
            if Settings.TaxiMode then TaxiMode() end
            if Settings.DoctorMode then DoctorMode() end
            if Settings.PoliceMode then PoliceMode() end
        end)
    end },

    { "Trolls", "😈", function(tab)
        CreateToggle(tab, "🌀 Giro no Alvo", Settings.SpinTarget, function(v)
            Settings.SpinTarget = v
            local t = GetClosestTarget()
            local r = getRoot(t and t.Character)
            if v and r then
                task.spawn(function()
                    while Settings.SpinTarget and r.Parent do
                        r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(25), 0)
                        task.wait(0.02)
                    end
                end)
            end
        end)
        CreateToggle(tab, "🦘 Pulo Forçado", Settings.ForceJump, function(v)
            Settings.ForceJump = v
            local h = GetClosestTarget()
            h = h and h.Character and h.Character:FindFirstChildOfClass("Humanoid")
            if v and h then
                task.spawn(function()
                    while Settings.ForceJump and h.Parent do
                        h:ChangeState(Enum.HumanoidStateType.Jumping)
                        task.wait(0.15)
                    end
                end)
            end
        end)
        CreateToggle(tab, "🌈 Neon no Alvo", Settings.NeonPlayer, function(v)
            Settings.NeonPlayer = v
            local t = GetClosestTarget()
            local c = t and t.Character
            if v and c then
                task.spawn(function()
                    local hue = 0
                    while Settings.NeonPlayer and c.Parent do
                        hue = (hue + 0.05) % 1
                        for _, p in ipairs(c:GetChildren()) do
                            if p:IsA("BasePart") then
                                p.Material, p.Color = Enum.Material.Neon, Color3.fromHSV(hue, 1, 1)
                            end
                        end
                        task.wait(0.1)
                    end
                end)
            end
        end)
        CreateButton(tab, "🚀 Lançar para o Espaço", function()
            local r = getRoot(GetClosestTarget() and GetClosestTarget().Character)
            if r then r.AssemblyLinearVelocity = Vector3.new(0, 800, 0) end
        end)
        CreateButton(tab, "👽 Cabeça Gigante", function()
            local h = GetClosestTarget() and GetClosestTarget().Character
            h = h and h:FindFirstChild("Head")
            if h then h.Size = Vector3.new(8, 8, 8) end
        end)
        CreateButton(tab, "👻 Modo Fantasma", function()
            local c = GetClosestTarget() and GetClosestTarget().Character
            if c then
                for _, p in ipairs(c:GetChildren()) do
                    if p:IsA("BasePart") then p.Transparency, p.CanCollide = 1, false end
                end
            end
        end)
        CreateButton(tab, "👑 Fake Admin", function()
            local t = GetClosestTarget()
            sayMessage("[ADMIN] " .. (t and t.Name or "Alguém") .. " foi banido!")
        end)
        CreateButton(tab, "😜 Spam de Emojis", function()
            task.spawn(function()
                local e = { "😂", "🤣", "💀", "🤡", "👽" }
                for _ = 1, 8 do
                    sayMessage(e[math.random(#e)])
                    task.wait(0.4)
                end
            end)
        end)
    end },

    { "Painel", "📊", function(tab)
        CreateToggle(tab, "Modo Compacto", Settings.CompactMode, function(v)
            Settings.CompactMode = v
            MainFrame.Size = v and UDim2.new(0, 420, 0, 620) or UDim2.new(0, 700, 0, 620)
        end)
        CreateSlider(tab, "Tamanho da Fonte", 10, 20, Settings.FontSize, function(v) Settings.FontSize = v end)
        CreateToggle(tab, "Tooltips", Settings.Tooltips, function(v) Settings.Tooltips = v end)
    end },

    { "Segurança", "🛡️", function(tab)
        CreateToggle(tab, "Panic Mode", Settings.PanicMode, function(v)
            Settings.PanicMode = v
            if v then doPanic() end
        end)
        CreateToggle(tab, "Anti-Crash", Settings.AntiCrash, function(v) Settings.AntiCrash = v end)
        CreateToggle(tab, "Esconder GUI", Settings.HideGUI, function(v)
            Settings.HideGUI = v
            Watermark.Visible = not v
        end)
        CreateButton(tab, "Salvar Configurações", function()
            local ok = pcall(function()
                writefile("FantaXits_Config.json", HttpService:JSONEncode(Settings))
            end)
            Notify("Config", ok and "Salvo!" or "writefile indisponível",
                3, ok and Config.Theme.Success or Config.Theme.Warning)
        end)
        CreateButton(tab, "Carregar Configurações", function()
            local ok = pcall(function()
                if isfile("FantaXits_Config.json") then
                    local data = HttpService:JSONDecode(readfile("FantaXits_Config.json"))
                    for k, v in pairs(data) do
                        if Settings[k] ~= nil then Settings[k] = v end
                    end
                end
            end)
            Notify("Config", ok and "Carregado (reabra o menu)" or "Falhou",
                3, ok and Config.Theme.Success or Config.Theme.Danger)
        end)
    end }
}

for _, def in ipairs(tabDefs) do
    local container = CreateTab(def[1], def[2])
    pcall(def[3], container)
end

switchTab("Reconhecimento")

-- ==============================================
-- ALVO MAIS PRÓXIMO
-- ==============================================
function GetClosestTarget()
    local myRoot = getRoot(character)
    if not myRoot then return nil end
    local best, bestDist = nil, math.huge
    for _, t in ipairs(Players:GetPlayers()) do
        local r = getRoot(t.Character)
        if t ~= player and r then
            local d = (myRoot.Position - r.Position).Magnitude
            if d < bestDist then best, bestDist = t, d end
        end
    end
    return best
end

-- ==============================================
-- KEYBINDS
-- ==============================================
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.X then
        setMenuVisible(not MainFrame.Visible)
    elseif input.KeyCode == Enum.KeyCode.N then
        Settings.Noclip = not Settings.Noclip
        Notify("Movimento", "Noclip: " .. (Settings.Noclip and "ON" or "OFF"), 1)
    elseif input.KeyCode == Enum.KeyCode.F then
        Settings.Fly = not Settings.Fly
        Notify("Movimento", "Fly: " .. (Settings.Fly and "ON" or "OFF"), 1)
    elseif input.KeyCode == Config.PanicKey then
        doPanic()
    end
end)

-- ==============================================
-- BOTÃO MOBILE
-- ==============================================
local MobileButton = Instance.new("TextButton")
MobileButton.Size = UDim2.new(0, 50, 0, 50)
MobileButton.Position = UDim2.new(1, -60, 1, -70)
MobileButton.BackgroundColor3 = Config.Theme.Primary
MobileButton.Text = "FX"
MobileButton.TextColor3 = Color3.new(1, 1, 1)
MobileButton.TextSize = 16
MobileButton.Font = Enum.Font.GothamBold
MobileButton.Parent = ScreenGui
MobileButton.MouseButton1Click:Connect(function() setMenuVisible(not MainFrame.Visible) end)

-- ==============================================
-- LOOPS DE MANUTENÇÃO
-- ==============================================
task.spawn(function()
    local lastPos = getRoot(character) and getRoot(character).Position
    local cacheClock = 0
    while ScreenGui.Parent do
        task.wait(1)
        Settings.PlayerStats.PlayTime += 1

        local r = getRoot(character)
        if r then
            if lastPos then
                Settings.PlayerStats.DistanceTraveled += (r.Position - lastPos).Magnitude
            end
            lastPos = r.Position
        end

        cacheClock += 1
        UpdateCache(cacheClock % 5 ~= 0)
        UpdateWeaponDetector()
        TrackEncounters()
        UpdateWealthList()
        UpdateESP()
        UpdateRadar()

        if Settings.TaxiMode then pcall(TaxiMode) end
        if Settings.DoctorMode then pcall(DoctorMode) end
        if Settings.PoliceMode then pcall(PoliceMode) end
    end
end)

-- anti-crash real (fps por amostragem de tempo)
task.spawn(function()
    local samples = {}
    while ScreenGui.Parent do
        table.insert(samples, os.clock())
        if #samples > 30 then table.remove(samples, 1) end
        if Settings.AntiCrash and #samples > 10 then
            local fps = (#samples - 1) / math.max(samples[#samples] - samples[1], 1e-4)
            if fps < 20 then
                Settings.ESP, Settings.Chams, Settings.Radar = false, false, false
                Notify("ANTI-CRASH", "FPS baixo! Efeitos desligados", 3, Config.Theme.Warning)
            end
        end
        task.wait(0.5)
    end
end)

-- ==============================================
-- BOOT
-- ==============================================
Notify("Fanta Xits", "Pronto! X = menu | P = panic", 4)
print("[Fanta Xits] v6.1 carregado. X = menu, P = panic, /help no chat.")
