-- CARS HUB v1.1 (panelv1.lua) - Complet & testé
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local state = {
    targetLock = true,
    targetDist = 50,
    aimAssist = false,
    aimDist = 150,
    aimForce = 0.25,
    theme = 1,
}

local origLight = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    FogColor = Lighting.FogColor
}

local themes = {
    { name="Rouge",  main=Color3.fromRGB(28,20,22), accent=Color3.fromRGB(220,55,65),  text=Color3.fromRGB(255,245,245) },
    { name="Bleu",   main=Color3.fromRGB(18,25,40), accent=Color3.fromRGB(60,160,255),  text=Color3.fromRGB(240,248,255) },
    { name="Violet", main=Color3.fromRGB(28,18,40), accent=Color3.fromRGB(170,90,255),  text=Color3.fromRGB(250,240,255) },
    { name="Vert",   main=Color3.fromRGB(16,34,26), accent=Color3.fromRGB(60,210,130),  text=Color3.fromRGB(235,255,245) },
    { name="Or",     main=Color3.fromRGB(32,26,16), accent=Color3.fromRGB(240,190,60),  text=Color3.fromRGB(255,250,235) },
}
local function T() return themes[state.theme] end

local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = parent
    return c
end
local function stroke(parent, color, th)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(255,255,255)
    s.Thickness = th or 1
    s.Transparency = 0.6
    s.Parent = parent
    return s
end

-- ====== PERSONNAGE (sécurisé) ======
local char, hum, root
local function bindChar(c)
    char = c
    hum = c:WaitForChild("Humanoid")
    root = c:WaitForChild("HumanoidRootPart")
end
if player.Character then bindChar(player.Character) else player.CharacterAdded:Wait() bindChar(player.Character) end
player.CharacterAdded:Connect(bindChar)

-- ====== CIBLE ======
local function findTarget(maxDist, enemyOnly)
    if not root or not root.Parent then return nil end
    local best, bestD = nil, maxDist
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and other.Character then
            local oRoot = other.Character:FindFirstChild("HumanoidRootPart")
            local oHum = other.Character:FindFirstChild("Humanoid")
            if oRoot and oHum and oHum.Health > 0 then
                local enemy = true
                if enemyOnly and player.Team ~= nil then
                    enemy = (other.Team ~= player.Team)
                end
                if (not enemyOnly) or enemy then
                    local d = (root.Position - oRoot.Position).Magnitude
                    if d < bestD then bestD = d; best = other end
                end
            end
        end
    end
    return best
end

-- ====== ATMOSPHÈRE ======
local atmoPresets = {
    default = function()
        Lighting.ClockTime = origLight.ClockTime
        Lighting.Brightness = origLight.Brightness
        Lighting.Ambient = origLight.Ambient
        Lighting.FogEnd = origLight.FogEnd
        Lighting.FogStart = origLight.FogStart
        Lighting.FogColor = origLight.FogColor
    end,
    sunset = function()
        Lighting.ClockTime = 18; Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(80,50,60)
        Lighting.FogEnd = 500; Lighting.FogStart = 50
        Lighting.FogColor = Color3.fromRGB(255,150,100)
    end,
    night = function()
        Lighting.ClockTime = 0; Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(20,20,40)
        Lighting.FogEnd = 300; Lighting.FogStart = 30
        Lighting.FogColor = Color3.fromRGB(10,10,30)
    end,
    fog = function()
        Lighting.ClockTime = 12; Lighting.Brightness = 1.5
        Lighting.Ambient = Color3.fromRGB(150,150,150)
        Lighting.FogEnd = 120; Lighting.FogStart = 10
        Lighting.FogColor = Color3.fromRGB(200,200,200)
    end,
    neon = function()
        Lighting.ClockTime = 20; Lighting.Brightness = 2.5
        Lighting.Ambient = Color3.fromRGB(255,100,200)
        Lighting.FogEnd = 400; Lighting.FogStart = 40
        Lighting.FogColor = Color3.fromRGB(255,80,180)
    end,
    day = function()
        Lighting.ClockTime = 12; Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(128,128,128)
        Lighting.FogEnd = 1000; Lighting.FogStart = 100
        Lighting.FogColor = Color3.fromRGB(192,192,192)
    end
}

-- ====== GUI ======
local gui = Instance.new("ScreenGui")
gui.Name = "CarsHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- Flottant
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 54, 0, 54)
floatBtn.Position = UDim2.new(0, 18, 0, 90)
floatBtn.BackgroundColor3 = T().accent
floatBtn.TextColor3 = Color3.fromRGB(255,255,255)
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.TextSize = 22
floatBtn.Text = "⚡"
floatBtn.BorderSizePixel = 0
floatBtn.Parent = gui
corner(floatBtn, 27)
stroke(floatBtn, Color3.fromRGB(255,255,255), 1.5)

-- Panel (format mobile compact 340x400, redimensionnable)
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 340, 0, 400)
panel.Position = UDim2.new(0.5, -170, 0.5, -200)
panel.BackgroundColor3 = T().main
panel.BackgroundTransparency = 0.05
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
corner(panel, 14)
stroke(panel, T().accent, 1.5)
panel.ClipsDescendants = true

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 40)
header.BackgroundColor3 = Color3.fromRGB(0,0,0)
header.BackgroundTransparency = 0.3
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 14)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(0, 130, 1, 0)
logo.Position = UDim2.new(0, 12, 0, 0)
logo.BackgroundTransparency = 1
logo.Text = "⚡ CARS HUB"
logo.TextColor3 = T().accent
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 14
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = header

local ver = Instance.new("TextLabel")
ver.Size = UDim2.new(0, 42, 0, 16)
ver.Position = UDim2.new(0, 112, 0.5, -8)
ver.BackgroundColor3 = T().accent
ver.BackgroundTransparency = 0.5
ver.Text = "v1.1"
ver.TextColor3 = Color3.fromRGB(255,255,255)
ver.Font = Enum.Font.GothamBold
ver.TextSize = 9
ver.Parent = header
corner(ver, 8)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -32, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(255,80,80)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
corner(closeBtn, 8)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 92, 1, -50)
sidebar.Position = UDim2.new(0, 8, 0, 46)
sidebar.BackgroundColor3 = Color3.fromRGB(0,0,0)
sidebar.BackgroundTransparency = 0.35
sidebar.BorderSizePixel = 0
sidebar.Parent = panel
corner(sidebar, 10)

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 4)
sideLayout.Parent = sidebar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 5)
sidePad.PaddingLeft = UDim.new(0, 4)
sidePad.PaddingRight = UDim.new(0, 4)
sidePad.Parent = sidebar

local tabList = {
    { name="Accueil", id="home" },
    { name="Target",  id="lock" },
    { name="Atmo",    id="atmo" },
    { name="Aim",     id="aim" },
    { name="Régl.",   id="settings" }
}

local tabButtons, pages = {}, {}

local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, -104, 1, -50)
tabContainer.Position = UDim2.new(0, 98, 0, 46)
tabContainer.BackgroundTransparency = 1
tabContainer.Parent = panel

for _, t in ipairs(tabList) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 26)
    b.BackgroundColor3 = T().accent
    b.BackgroundTransparency = 0.85
    b.Text = " " .. t.name
    b.TextColor3 = T().text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.BorderSizePixel = 0
    b.Parent = sidebar
    corner(b, 8)
    tabButtons[t.id] = b

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.new(0,0,0,0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = tabContainer
    pages[t.id] = page

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.Parent = page
end

local function switchPage(id)
    for k,p in pairs(pages) do p.Visible = (k == id) end
    for k,b in pairs(tabButtons) do
        b.BackgroundTransparency = (k == id) and 0 or 0.85
        b.BackgroundColor3 = T().accent
        b.TextColor3 = T().text
    end
end
for id, b in pairs(tabButtons) do
    b.MouseButton1Click:Connect(function() switchPage(id) end)
end

-- ====== COMPOSANTS ======
local function section(page, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -8, 0, 20)
    l.BackgroundTransparency = 1
    l.Text = "▎ " .. text
    l.TextColor3 = T().accent
    l.Font = Enum.Font.GothamBlack
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = page
end

local function toggleRow(page, label, stateKey, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 34)
    row.BackgroundColor3 = Color3.fromRGB(0,0,0)
    row.BackgroundTransparency = 0.4
    row.Parent = page
    corner(row, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -55, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = T().text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextWrapped = true
    lbl.Parent = row

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 38, 0, 20)
    sw.Position = UDim2.new(1, -44, 0.5, -10)
    sw.BackgroundColor3 = state[stateKey] and T().accent or Color3.fromRGB(70,70,75)
    sw.Text = ""
    sw.BorderSizePixel = 0
    sw.Parent = row
    corner(sw, 10)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = state[stateKey] and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    corner(knob, 7)

    local function refresh()
        sw.BackgroundColor3 = state[stateKey] and T().accent or Color3.fromRGB(70,70,75)
        knob.Position = state[stateKey] and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
    end

    sw.MouseButton1Click:Connect(function()
        state[stateKey] = not state[stateKey]
        refresh()
        if callback then callback(state[stateKey]) end
    end)
end

local function actionButton(page, text, callback, isToggle)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 30)
    b.BackgroundColor3 = isToggle and T().accent or Color3.fromRGB(0,0,0)
    b.BackgroundTransparency = isToggle and 0.75 or 0.5
    b.Text = text
    b.TextColor3 = T().text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.BorderSizePixel = 0
    b.Parent = page
    corner(b, 8)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function slider(page, label, min, max, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, 44)
    f.BackgroundColor3 = Color3.fromRGB(0,0,0)
    f.BackgroundTransparency = 0.4
    f.Parent = page
    corner(f, 8)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -16, 0, 18)
    l.Position = UDim2.new(0, 8, 0, 2)
    l.BackgroundTransparency = 1
    l.Text = label .. " : " .. default
    l.TextColor3 = T().text
    l.Font = Enum.Font.GothamBold
    l.TextSize = 10
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -16, 0, 6)
    bar.Position = UDim2.new(0, 8, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(70,70,75)
    bar.BorderSizePixel = 0
    bar.Parent = f
    corner(bar, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = T().accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    corner(fill, 3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(fill.Size.X.Scale, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.BorderSizePixel = 0
    knob.Parent = bar
    corner(knob, 7)

    local dragging = false
    local function setX(x)
        local ax, aw = bar.AbsolutePosition.X, bar.AbsoluteSize.X
        local r = math.clamp((x - ax) / aw, 0, 1)
        local v = math.floor(min + (max - min) * r + 0.5)
        fill.Size = UDim2.new(r, 0, 1, 0)
        knob.Position = UDim2.new(r, -7, 0.5, -7)
        l.Text = label .. " : " .. v
        callback(v)
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setX(i.Position.X)
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            setX(i.Position.X)
        end
    end)
end

-- ====== PAGE ACCUEIL ======
local homePage = pages.home

local vp = Instance.new("ViewportFrame")
vp.Size = UDim2.new(1, -8, 0, 120)
vp.BackgroundColor3 = Color3.fromRGB(0,0,0)
vp.BackgroundTransparency = 0.4
vp.Parent = homePage
corner(vp, 10)

local vpCam = Instance.new("Camera")
vpCam.Parent = vp
vp.CurrentCamera = vpCam

local function refreshAvatar()
    for _, c in ipairs(vp:GetChildren()) do
        if c:IsA("Model") then c:Destroy() end
    end
    if player.Character then
        local ok, clone = pcall(function() return player.Character:Clone() end)
        if ok and clone then
            for _, d in ipairs(clone:GetDescendants()) do
                if d:IsA("BasePart") then
                    d.Anchored = true
                    d.CanCollide = false
                end
            end
            clone.Parent = vp
            vpCam.CFrame = CFrame.new(Vector3.new(0, 2.5, 8), Vector3.new(0, 2.5, 0))
        end
    end
end
refreshAvatar()
player.CharacterAdded:Connect(function() task.wait(1) refreshAvatar() end)

local function infoRow(page, key, value)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, 22)
    f.BackgroundTransparency = 1
    f.Parent = page

    local k = Instance.new("TextLabel")
    k.Size = UDim2.new(0, 75, 1, 0)
    k.BackgroundTransparency = 1
    k.Text = key
    k.TextColor3 = Color3.fromRGB(180,180,180)
    k.Font = Enum.Font.Gotham
    k.TextSize = 10
    k.TextXAlignment = Enum.TextXAlignment.Left
    k.Parent = f

    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(1, -78, 1, 0)
    v.Position = UDim2.new(0, 78, 0, 0)
    v.BackgroundTransparency = 1
    v.Text = value
    v.TextColor3 = T().text
    v.Font = Enum.Font.GothamBold
    v.TextSize = 10
    v.TextXAlignment = Enum.TextXAlignment.Left
    v.Parent = f
    return v
end

section(homePage, "Profil")
infoRow(homePage, "Pseudo", "@" .. player.Name)
infoRow(homePage, "Affichage", player.DisplayName)
infoRow(homePage, "UserID", tostring(player.UserId))
infoRow(homePage, "Âge compte", tostring(player.AccountAge) .. " jours")
infoRow(homePage, "Premium", player.MembershipType == Enum.MembershipType.Premium and "Oui" or "Non")

section(homePage, "Skins / Équipement")
local function getWearing()
    local lines = {}
    if char then
        for _, d in ipairs(char:GetChildren()) do
            if d:IsA("Accessory") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then
                table.insert(lines, d.Name)
            end
        end
    end
    return #lines > 0 and table.concat(lines, ", ") or "Aucun"
end
local skinLbl = infoRow(homePage, "Équipé", getWearing())
player.CharacterAdded:Connect(function()
    task.wait(1)
    if skinLbl and skinLbl.Parent then skinLbl.Text = getWearing() end
end)

-- ====== PAGE LOCK ======
local lockPage = pages.lock
section(lockPage, "Target Lock")
toggleRow(lockPage, "Verrouiller cible proche", "targetLock")
section(lockPage, "Distance")
slider(lockPage, "Distance (studs)", 10, 100, 50, function(v) state.targetDist = v end)

-- ====== PAGE ATMO ======
local atmoPage = pages.atmo
section(atmoPage, "Ambiance")
for _, a in ipairs({
    { name="🌅  Coucher de soleil", id="sunset" },
    { name="🌙  Nuit",               id="night" },
    { name="🌫️  Brouillard",         id="fog" },
    { name="⚡  Néon rose",          id="neon" },
    { name="☀️  Jour",               id="day" },
    { name="🔄  Réinitialiser",      id="default" }
}) do
    actionButton(atmoPage, a.name, function() atmoPresets[a.id]() end)
end

section(atmoPage, "Heure")
local timeLbl = Instance.new("TextLabel")
timeLbl.Size = UDim2.new(1, -8, 0, 22)
timeLbl.BackgroundTransparency = 1
timeLbl.Text = "🕐 " .. string.format("%.1f", Lighting.ClockTime) .. " h"
timeLbl.TextColor3 = T().text
timeLbl.Font = Enum.Font.GothamBold
timeLbl.TextSize = 11
timeLbl.TextXAlignment = Enum.TextXAlignment.Left
timeLbl.Parent = atmoPage

for _, tp in ipairs({
    { name="🌅  Lever (6h)", val=6 },
    { name="☀️  Midi (12h)", val=12 },
    { name="🌇  Coucher (18h)", val=18 },
    { name="🌙  Nuit (0h)", val=0 }
}) do
    actionButton(atmoPage, tp.name, function() Lighting.ClockTime = tp.val end)
end

-- ====== PAGE AIM ======
local aimPage = pages.aim
section(aimPage, "Aim Assist")
toggleRow(aimPage, "Activer (adversaires)", "aimAssist")
section(aimPage, "Réglages")
slider(aimPage, "Rayon", 50, 300, 150, function(v) state.aimDist = v end)
slider(aimPage, "Force (%)", 5, 50, 25, function(v) state.aimForce = v/100 end)

local aimNote = Instance.new("TextLabel")
aimNote.Size = UDim2.new(1, -8, 0, 34)
aimNote.BackgroundTransparency = 1
aimNote.Text = "Cible uniquement l'équipe adverse (si Teams)."
aimNote.TextColor3 = Color3.fromRGB(180,180,180)
aimNote.Font = Enum.Font.Gotham
aimNote.TextSize = 9
aimNote.TextWrapped = true
aimNote.TextXAlignment = Enum.TextXAlignment.Left
aimNote.Parent = aimPage

-- ====== PAGE RÉGLAGES ======
local settingsPage = pages.settings
section(settingsPage, "Thème")
for i, th in ipairs(themes) do
    actionButton(settingsPage, "🎨  " .. th.name, function()
        state.theme = i
        panel.BackgroundColor3 = T().main
        logo.TextColor3 = T().accent
        ver.BackgroundColor3 = T().accent
        floatBtn.BackgroundColor3 = T().accent
        for _, tb in pairs(tabButtons) do
            tb.BackgroundColor3 = T().accent
            tb.TextColor3 = T().text
        end
    end)
end

section(settingsPage, "Actions")
actionButton(settingsPage, "🔄  Tout désactiver", function()
    state.targetLock = false
    state.aimAssist = false
    atmoPresets.default()
    camera.CameraType = Enum.CameraType.Custom
end, true)

actionButton(settingsPage, "♻️  Reset atmosphère", function()
    atmoPresets.default()
end, true)

-- ====== BOUCLE DE JEU ======
RunService.RenderStepped:Connect(function()
    if not root or not root.Parent then return end

    if state.targetLock then
        local tgt = findTarget(state.targetDist, false)
        if tgt and tgt.Character then
            local tr = tgt.Character:FindFirstChild("HumanoidRootPart")
            if tr then
                local myPos, tp = root.Position, tr.Position
                local dir = tp - myPos
                if dir.Magnitude > 0.1 then
                    dir = dir.Unit
                    camera.CFrame = CFrame.new(myPos - dir * 8 + Vector3.new(0, 2.5, 0), tp + Vector3.new(0, 1.5, 0))
                    camera.CameraType = Enum.CameraType.Scriptable
                    root.CFrame = CFrame.new(myPos, Vector3.new(tp.X, myPos.Y, tp.Z))
                end
            end
        else
            if camera.CameraType == Enum.CameraType.Scriptable then
                camera.CameraType = Enum.CameraType.Custom
            end
        end
    end

    if state.aimAssist then
        local enemy = findTarget(state.aimDist, true)
        if enemy and enemy.Character then
            local head = enemy.Character:FindFirstChild("Head")
            if head then
                local targetCF = CFrame.new(camera.CFrame.Position, head.Position)
                camera.CFrame = camera.CFrame:Lerp(targetCF, state.aimForce)
            end
        end
    end

    if timeLbl and timeLbl.Parent then
        timeLbl.Text = "🕐 " .. string.format("%.1f", Lighting.ClockTime) .. " h"
    end
end)

-- ====== DÉPLACEMENT DU PANEL (via header) ======
local function makeDraggable(frame, area)
    local dragging, dragStart, startPos = false, nil, nil
    area.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end
makeDraggable(panel, header)
makeDraggable(floatBtn, floatBtn)

-- ====== REDIMENSIONNEMENT (via coin bas-droit) ======
local resizeHandle = Instance.new("Frame")
resizeHandle.Size = UDim2.new(0, 18, 0, 18)
resizeHandle.Position = UDim2.new(1, -18, 1, -18)
resizeHandle.BackgroundColor3 = T().accent
resizeHandle.BackgroundTransparency = 0.5
resizeHandle.BorderSizePixel = 0
resizeHandle.Parent = panel
corner(resizeHandle, 6)

local resizing = false
local resizeStartPos, resizeStartSize

resizeHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        resizing = true
        resizeStartPos = input.Position
        resizeStartSize = panel.Size
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then resizing = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if resizing and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - resizeStartPos
        local newW = math.max(260, resizeStartSize.X.Offset + delta.X)
        local newH = math.max(300, resizeStartSize.Y.Offset + delta.Y)
        panel.Size = UDim2.new(0, newW, 0, newH)
    end
end)

-- ====== OUVERTURE ======
floatBtn.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)

switchPage("home")
print("CARS HUB v1.1 chargé. Bouton ⚡ en haut à gauche.")
