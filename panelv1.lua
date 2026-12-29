-- CARS HUB v1.0
-- Interface esthétique mobile (inspirée Moondiety)
-- Accueil : profil + avatar + skins | Lock | Atmosphère | Aim Assist | Réglages
-- Tout est décochable / toggle ON-OFF

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local MarketplaceService = game:GetService("MarketplaceService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ====== ÉTAT GLOBAL ======
local state = {
    targetLock = true,          -- ON par défaut
    targetDist = 50,            -- 10..100
    aimAssist = false,
    aimDist = 150,
    aimForce = 0.25,
    atmoPreset = "default",     -- "default","sunset","night","fog","neon","day"
    theme = 1,
    panelOpacity = 0.08,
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

-- ====== UTILITAIRES ======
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

-- ====== PERSONNAGE ======
local char = player.Character or player.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
local root = char:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(c)
    char = c
    hum = c:WaitForChild("Humanoid")
    root = c:WaitForChild("HumanoidRootPart")
end)

-- ====== TROUVER CIBLE ======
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
                    if d < bestD then
                        bestD = d
                        best = other
                    end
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
        Lighting.ClockTime = 18
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(80,50,60)
        Lighting.FogEnd = 500; Lighting.FogStart = 50
        Lighting.FogColor = Color3.fromRGB(255,150,100)
    end,
    night = function()
        Lighting.ClockTime = 0
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(20,20,40)
        Lighting.FogEnd = 300; Lighting.FogStart = 30
        Lighting.FogColor = Color3.fromRGB(10,10,30)
    end,
    fog = function()
        Lighting.ClockTime = 12
        Lighting.Brightness = 1.5
        Lighting.Ambient = Color3.fromRGB(150,150,150)
        Lighting.FogEnd = 120; Lighting.FogStart = 10
        Lighting.FogColor = Color3.fromRGB(200,200,200)
    end,
    neon = function()
        Lighting.ClockTime = 20
        Lighting.Brightness = 2.5
        Lighting.Ambient = Color3.fromRGB(255,100,200)
        Lighting.FogEnd = 400; Lighting.FogStart = 40
        Lighting.FogColor = Color3.fromRGB(255,80,180)
    end,
    day = function()
        Lighting.ClockTime = 12
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(128,128,128)
        Lighting.FogEnd = 1000; Lighting.FogStart = 100
        Lighting.FogColor = Color3.fromRGB(192,192,192)
    end
}

-- ====== GUI PRINCIPALE ======
local gui = Instance.new("ScreenGui")
gui.Name = "CarsHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- Flottant
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 58, 0, 58)
floatBtn.Position = UDim2.new(0, 18, 0, 90)
floatBtn.BackgroundColor3 = T().accent
floatBtn.TextColor3 = Color3.fromRGB(255,255,255)
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.TextSize = 22
floatBtn.Text = "⚡"
floatBtn.BorderSizePixel = 0
floatBtn.Parent = gui
corner(floatBtn, 30)
local fStroke = Instance.new("UIStroke")
fStroke.Color = Color3.fromRGB(255,255,255)
fStroke.Thickness = 1.5
fStroke.Transparency = 0.5
fStroke.Parent = floatBtn
local fGrad = Instance.new("UIGradient")
fGrad.Color = ColorSequence.new(Color3.fromRGB(255,255,255), Color3.fromRGB(180,180,180))
fGrad.Transparency = NumberSequence.new(0.2, 0.6)
fGrad.Rotation = 45
fGrad.Parent = floatBtn

-- Panel principal
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 520, 0, 360)
panel.Position = UDim2.new(0.5, -260, 0.5, -180)
panel.BackgroundColor3 = T().main
panel.BackgroundTransparency = 0.05
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
corner(panel, 16)
stroke(panel, T().accent, 1.5)

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = Color3.fromRGB(0,0,0)
header.BackgroundTransparency = 0.3
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 16)

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(0, 140, 1, 0)
logo.Position = UDim2.new(0, 14, 0, 0)
logo.BackgroundTransparency = 1
logo.Text = "⚡ CARS HUB"
logo.TextColor3 = T().accent
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 16
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = header

local ver = Instance.new("TextLabel")
ver.Size = UDim2.new(0, 60, 0, 18)
ver.Position = UDim2.new(0, 130, 0.5, -9)
ver.BackgroundColor3 = T().accent
ver.BackgroundTransparency = 0.6
ver.Text = "v1.0"
ver.TextColor3 = Color3.fromRGB(255,255,255)
ver.Font = Enum.Font.GothamBold
ver.TextSize = 10
ver.Parent = header
corner(ver, 8)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(0, 220, 1, 0)
statusLbl.Position = UDim2.new(1, -290, 0, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = ""
statusLbl.TextColor3 = Color3.fromRGB(200,200,200)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 10
statusLbl.TextXAlignment = Enum.TextXAlignment.Right
statusLbl.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.Position = UDim2.new(1, -70, 0.5, -14)
minBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
minBtn.BackgroundTransparency = 0.8
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(255,255,255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.BorderSizePixel = 0
minBtn.Parent = header
corner(minBtn, 8)
minBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -36, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(255,80,80)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
corner(closeBtn, 8)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 140, 1, -56)
sidebar.Position = UDim2.new(0, 8, 0, 50)
sidebar.BackgroundColor3 = Color3.fromRGB(0,0,0)
sidebar.BackgroundTransparency = 0.35
sidebar.BorderSizePixel = 0
sidebar.Parent = panel
corner(sidebar, 12)

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 6)
sideLayout.Parent = sidebar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 8)
sidePad.PaddingLeft = UDim.new(0, 6)
sidePad.PaddingRight = UDim.new(0, 6)
sidePad.Parent = sidebar

local tabList = {
    { name="Accueil",   id="home" },
    { name="Target",    id="lock" },
    { name="Atmosphère",id="atmo" },
    { name="Aim Assist",id="aim" },
    { name="Réglages",  id="settings" }
}

local tabButtons, pages = {}, {}

-- Conteneur pages
local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, -156, 1, -56)
tabContainer.Position = UDim2.new(0, 148, 0, 50)
tabContainer.BackgroundTransparency = 1
tabContainer.Parent = panel

for _, t in ipairs(tabList) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 30)
    b.BackgroundColor3 = T().accent
    b.BackgroundTransparency = 0.85
    b.Text = "  " .. t.name
    b.TextColor3 = T().text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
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
    layout.Padding = UDim.new(0, 6)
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

-- ====== COMPOSANTS UI ======
local function section(page, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -12, 0, 22)
    l.BackgroundTransparency = 1
    l.Text = "▎ " .. text
    l.TextColor3 = T().accent
    l.Font = Enum.Font.GothamBlack
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = page
end

local function toggleRow(page, label, stateKey, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -12, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(0,0,0)
    row.BackgroundTransparency = 0.4
    row.Parent = page
    corner(row, 10)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -90, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = T().text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local star = Instance.new("TextButton")
    star.Size = UDim2.new(0, 24, 0, 24)
    star.Position = UDim2.new(1, -80, 0.5, -12)
    star.BackgroundTransparency = 1
    star.Text = "☆"
    star.TextColor3 = Color3.fromRGB(220,220,220)
    star.TextSize = 16
    star.Font = Enum.Font.GothamBold
    star.Parent = row

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 40, 0, 22)
    sw.Position = UDim2.new(1, -46, 0.5, -11)
    sw.BackgroundColor3 = state[stateKey] and T().accent or Color3.fromRGB(70,70,75)
    sw.Text = ""
    sw.BorderSizePixel = 0
    sw.Parent = row
    corner(sw, 12)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = state[stateKey] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    corner(knob, 8)

    local function refresh()
        sw.BackgroundColor3 = state[stateKey] and T().accent or Color3.fromRGB(70,70,75)
        knob.Position = state[stateKey] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    end

    sw.MouseButton1Click:Connect(function()
        state[stateKey] = not state[stateKey]
        refresh()
        if callback then callback(state[stateKey]) end
    end)

    star.MouseButton1Click:Connect(function()
        star.Text = (star.Text == "☆") and "★" or "☆"
        star.TextColor3 = (star.Text == "★") and Color3.fromRGB(255,200,50) or Color3.fromRGB(220,220,220)
    end)

    return row, refresh
end

local function actionButton(page, text, callback, isToggle)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 34)
    b.BackgroundColor3 = isToggle and T().accent or Color3.fromRGB(0,0,0)
    b.BackgroundTransparency = isToggle and 0.75 or 0.5
    b.Text = text
    b.TextColor3 = T().text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.BorderSizePixel = 0
    b.Parent = page
    corner(b, 10)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function slider(page, label, min, max, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -12, 0, 48)
    f.BackgroundColor3 = Color3.fromRGB(0,0,0)
    f.BackgroundTransparency = 0.4
    f.Parent = page
    corner(f, 10)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -20, 0, 20)
    l.Position = UDim2.new(0, 10, 0, 2)
    l.BackgroundTransparency = 1
    l.Text = label .. " : " .. default
    l.TextColor3 = T().text
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 32)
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
vp.Size = UDim2.new(1, -12, 0, 140)
vp.BackgroundColor3 = Color3.fromRGB(0,0,0)
vp.BackgroundTransparency = 0.4
vp.Parent = homePage
corner(vp, 12)

local vpCam = Instance.new("Camera")
vpCam.Parent = vp
vp.CurrentCamera = vpCam

if player.Character then
    local clone = player.Character:Clone()
    clone.Parent = vp
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then d.Anchored = true end
    end
    vpCam.CFrame = CFrame.new(Vector3.new(0, 2.5, 8), Vector3.new(0, 2.5, 0))
end

-- Infos joueur
local function infoRow(page, key, value)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -12, 0, 26)
    f.BackgroundTransparency = 1
    f.Parent = page

    local k = Instance.new("TextLabel")
    k.Size = UDim2.new(0, 100, 1, 0)
    k.BackgroundTransparency = 1
    k.Text = key
    k.TextColor3 = Color3.fromRGB(180,180,180)
    k.Font = Enum.Font.Gotham
    k.TextSize = 11
    k.TextXAlignment = Enum.TextXAlignment.Left
    k.Parent = f

    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(1, -105, 1, 0)
    v.Position = UDim2.new(0, 105, 0, 0)
    v.BackgroundTransparency = 1
    v.Text = value
    v.TextColor3 = T().text
    v.Font = Enum.Font.GothamBold
    v.TextSize = 11
    v.TextXAlignment = Enum.TextXAlignment.Left
    v.Parent = f
    return v
end

section(homePage, "Profil")
infoRow(homePage, "Pseudo", "@" .. player.Name)
infoRow(homePage, "Affichage", player.DisplayName)
infoRow(homePage, "UserID", tostring(player.UserId))
local ageDays = math.floor((os.time() - (player.AccountAge * 86400)) / 86400)
infoRow(homePage, "Âge compte", tostring(player.AccountAge) .. " jours")
infoRow(homePage, "Premium", player.MembershipType == Enum.MembershipType.Premium and "Oui" or "Non")

section(homePage, "Skins / Équipement")
local function getWearing()
    local lines = {}
    for _, d in ipairs(char:GetChildren()) do
        if d:IsA("Accessory") or d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then
            table.insert(lines, d.Name)
        end
    end
    return #lines > 0 and table.concat(lines, ", ") or "Aucun"
end
local skinLbl = infoRow(homePage, "Équipé", getWearing())
local hatLbl = infoRow(homePage, "Chapeaux", "—")
local shirtLbl = infoRow(homePage, "Chemise", "—")

player.CharacterAdded:Connect(function()
    task.wait(1)
    if skinLbl and skinLbl.Parent then
        skinLbl.Text = getWearing()
    end
end)

-- ====== PAGE LOCK ======
local lockPage = pages.lock
section(lockPage, "Target Lock")
toggleRow(lockPage, "Verrouiller la cible (< 50 studs)", "targetLock")
section(lockPage, "Distance")
slider(lockPage, "Distance (studs)", 10, 100, 50, function(v) state.targetDist = v end)

-- ====== PAGE ATMO ======
local atmoPage = pages.atmo
section(atmoPage, "Ambiance")
local atmoMap = {
    { name="🌅  Coucher de soleil", id="sunset" },
    { name="🌙  Nuit",               id="night" },
    { name="🌫️  Brouillard",         id="fog" },
    { name="⚡  Néon rose",          id="neon" },
    { name="☀️  Jour",               id="day" },
    { name="🔄  Réinitialiser",      id="default" }
}
for _, a in ipairs(atmoMap) do
    actionButton(atmoPage, a.name, function()
        state.atmoPreset = a.id
        atmoPresets[a.id]()
    end)
end

section(atmoPage, "Heure")
local timeLbl = Instance.new("TextLabel")
timeLbl.Size = UDim2.new(1, -12, 0, 24)
timeLbl.BackgroundTransparency = 1
timeLbl.Text = "🕐 " .. string.format("%.1f", Lighting.ClockTime) .. " h"
timeLbl.TextColor3 = T().text
timeLbl.Font = Enum.Font.GothamBold
timeLbl.TextSize = 13
timeLbl.TextXAlignment = Enum.TextXAlignment.Left
timeLbl.Parent = atmoPage

RunService.RenderStepped:Connect(function()
    if timeLbl and timeLbl.Parent then
        timeLbl.Text = "🕐 " .. string.format("%.1f", Lighting.ClockTime) .. " h"
    end
end)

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
toggleRow(aimPage, "Activer (adversaires uniquement)", "aimAssist")
section(aimPage, "Réglages")
slider(aimPage, "Rayon de détection", 50, 300, 150, function(v) state.aimDist = v end)
slider(aimPage, "Force (%)", 5, 50, 25, function(v) state.aimForce = v/100 end)

local aimNote = Instance.new("TextLabel")
aimNote.Size = UDim2.new(1, -12, 0, 40)
aimNote.BackgroundTransparency = 1
aimNote.Text = "Cible uniquement l'équipe adverse (si le jeu a des Teams)."
aimNote.TextColor3 = Color3.fromRGB(180,180,180)
aimNote.Font = Enum.Font.Gotham
aimNote.TextSize = 10
aimNote.TextWrapped = true
aimNote.TextXAlignment = Enum.TextXAlignment.Left
aimNote.Parent = aimPage

-- ====== PAGE RÉGLAGES ======
local settingsPage = pages.settings
section(settingsPage, "Thème")
for i, th in ipairs(themes) do
    local b = actionButton(settingsPage, "🎨  " .. th.name, function()
        state.theme = i
        -- Reapply
        panel.BackgroundColor3 = T().main
        header.BackgroundColor3 = Color3.fromRGB(0,0,0)
        sidebar.BackgroundColor3 = Color3.fromRGB(0,0,0)
        logo.TextColor3 = T().accent
        ver.BackgroundColor3 = T().accent
        floatBtn.BackgroundColor3 = T().accent
        for _, tb in pairs(tabButtons) do
            tb.BackgroundColor3 = T().accent
            tb.TextColor3 = T().text
        end
        for _, p in pairs(pages) do
            for _, c in ipairs(p:GetChildren()) do
                if c:IsA("TextLabel") then c.TextColor3 = T().text end
                if c:IsA("TextButton") then
                    c.BackgroundColor3 = T().accent
                    c.TextColor3 = T().text
                end
            end
        end
    end)
end

section(settingsPage, "Actions")
actionButton(settingsPage, "🔄  Tout désactiver", function()
    state.targetLock = false
    state.aimAssist = false
    state.atmoPreset = "default"
    atmoPresets.default()
    camera.CameraType = Enum.CameraType.Custom
end, true)

actionButton(settingsPage, "♻️  Réinitialiser l'atmosphère", function()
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

    -- HUD info
    if statusLbl and statusLbl.Parent then
        local tgt = findTarget(state.targetDist, false)
        local distTxt = tgt and string.format("%.0f studs", (root.Position - tgt.Character.HumanoidRootPart.Position).Magnitude) or "aucune"
        statusLbl.Text = string.format("Cible: %s | FPS: %d", distTxt, math.floor(1/RunService.RenderStepped:Wait() or 60))
    end
end)

-- ====== FERMER / OUVRIR / DRAG ======
floatBtn.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)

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

switchPage("home")
print("CARS HUB v1.0 chargé.")
