-- CARS HUB v2.0 (panelv1.lua) - Version esthétique avancée
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ====== ÉTAT ======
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
    { name="Rouge",  main=Color3.fromRGB(20,14,16), accent=Color3.fromRGB(225,58,68),  text=Color3.fromRGB(255,245,245), glow=Color3.fromRGB(255,90,100) },
    { name="Bleu",   main=Color3.fromRGB(14,20,34), accent=Color3.fromRGB(70,170,255),  text=Color3.fromRGB(240,248,255), glow=Color3.fromRGB(120,200,255) },
    { name="Violet", main=Color3.fromRGB(22,14,34), accent=Color3.fromRGB(180,100,255), text=Color3.fromRGB(250,240,255), glow=Color3.fromRGB(210,150,255) },
    { name="Vert",   main=Color3.fromRGB(12,28,20), accent=Color3.fromRGB(70,220,140),  text=Color3.fromRGB(235,255,245), glow=Color3.fromRGB(120,255,180) },
    { name="Or",     main=Color3.fromRGB(28,22,12), accent=Color3.fromRGB(245,195,70),  text=Color3.fromRGB(255,250,235), glow=Color3.fromRGB(255,220,120) },
}
local function T() return themes[state.theme] end

-- ====== UTILS ======
local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = parent
    return c
end
local function stroke(parent, color, th, transp)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(255,255,255)
    s.Thickness = th or 1
    s.Transparency = transp or 0.6
    s.Parent = parent
    return s
end
local function gradient(parent, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 90
    g.Parent = parent
    return g
end
local function shadow(parent)
    local s = Instance.new("ImageLabel")
    s.Name = "Shadow"
    s.Size = UDim2.new(1, 24, 1, 24)
    s.Position = UDim2.new(0, -12, 0, -12)
    s.BackgroundTransparency = 1
    s.Image = "rbxassetid://5028857084"
    s.ImageColor3 = Color3.fromRGB(0,0,0)
    s.ImageTransparency = 0.45
    s.ScaleType = Enum.ScaleType.Slice
    s.SliceCenter = Rect.new(24,24,276,276)
    s.ZIndex = -1
    s.Parent = parent
    return s
end
local function tween(obj, props, time, style)
    local tw = TweenService:Create(obj, TweenInfo.new(time or 0.15, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

-- ====== PERSONNAGE ======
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

-- Bouton flottant (avec halo)
local floatContainer = Instance.new("Frame")
floatContainer.Size = UDim2.new(0, 64, 0, 64)
floatContainer.Position = UDim2.new(0, 14, 0, 86)
floatContainer.BackgroundTransparency = 1
floatContainer.Parent = gui

local floatGlow = Instance.new("Frame")
floatGlow.Size = UDim2.new(1, -8, 1, -8)
floatGlow.Position = UDim2.new(0, 4, 0, 4)
floatGlow.BackgroundColor3 = T().accent
floatGlow.BackgroundTransparency = 0.75
floatGlow.BorderSizePixel = 0
floatGlow.Parent = floatContainer
corner(floatGlow, 32)

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(1, -12, 1, -12)
floatBtn.Position = UDim2.new(0, 6, 0, 6)
floatBtn.BackgroundColor3 = T().accent
floatBtn.TextColor3 = Color3.fromRGB(255,255,255)
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.TextSize = 24
floatBtn.Text = "⚡"
floatBtn.BorderSizePixel = 0
floatBtn.Parent = floatContainer
corner(floatBtn, 28)
stroke(floatBtn, Color3.fromRGB(255,255,255), 1.5, 0.5)
gradient(floatBtn, Color3.fromRGB(255,255,255), T().main, 135)

-- Panel
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 360, 0, 410)
panel.Position = UDim2.new(0.5, -180, 0.5, -205)
panel.BackgroundColor3 = T().main
panel.BackgroundTransparency = 0.02
panel.BorderSizePixel = 0
panel.Visible = false
panel.ClipsDescendants = true
panel.Parent = gui
corner(panel, 16)
stroke(panel, T().accent, 1.5, 0.65)
shadow(panel)
gradient(panel, Color3.fromRGB(0,0,0), Color3.fromRGB(0,0,0), 45)

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Color3.fromRGB(0,0,0)
header.BackgroundTransparency = 0.4
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 16)

local logoIcon = Instance.new("Frame")
logoIcon.Size = UDim2.new(0, 30, 0, 30)
logoIcon.Position = UDim2.new(0, 12, 0.5, -15)
logoIcon.BackgroundColor3 = T().accent
logoIcon.BorderSizePixel = 0
logoIcon.Parent = header
corner(logoIcon, 15)

local logoIconTxt = Instance.new("TextLabel")
logoIconTxt.Size = UDim2.new(1, 0, 1, 0)
logoIconTxt.BackgroundTransparency = 1
logoIconTxt.Text = "⚡"
logoIconTxt.TextColor3 = Color3.fromRGB(255,255,255)
logoIconTxt.Font = Enum.Font.GothamBlack
logoIconTxt.TextSize = 16
logoIconTxt.Parent = logoIcon

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(0, 130, 1, 0)
logo.Position = UDim2.new(0, 48, 0, 0)
logo.BackgroundTransparency = 1
logo.Text = "CARS HUB"
logo.TextColor3 = Color3.fromRGB(255,255,255)
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 15
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = header

local ver = Instance.new("TextLabel")
ver.Size = UDim2.new(0, 48, 0, 18)
ver.Position = UDim2.new(0, 130, 0.5, -9)
ver.BackgroundColor3 = T().accent
ver.BackgroundTransparency = 0.35
ver.Text = "v2.0"
ver.TextColor3 = Color3.fromRGB(255,255,255)
ver.Font = Enum.Font.GothamBold
ver.TextSize = 9
ver.Parent = header
corner(ver, 8)

-- Icônes décoratives (façon Moondiety)
local decoIcons = {"🔔", "🌐", "🔍", "👤"}
for i, ic in ipairs(decoIcons) do
    local deco = Instance.new("TextButton")
    deco.Size = UDim2.new(0, 22, 0, 22)
    deco.Position = UDim2.new(1, -150 + (i-1)*26, 0.5, -11)
    deco.BackgroundColor3 = Color3.fromRGB(255,255,255)
    deco.BackgroundTransparency = 0.85
    deco.Text = ic
    deco.TextColor3 = Color3.fromRGB(220,220,220)
    deco.TextSize = 10
    deco.Font = Enum.Font.Gotham
    deco.BorderSizePixel = 0
    deco.Parent = header
    corner(deco, 11)
end

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(1, -68, 0.5, -13)
minBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
minBtn.BackgroundTransparency = 0.85
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(255,255,255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.BorderSizePixel = 0
minBtn.Parent = header
corner(minBtn, 8)
minBtn.MouseButton1Click:Connect(function()
    panel.Visible = false
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -36, 0.5, -13)
closeBtn.BackgroundColor3 = Color3.fromRGB(255,70,70)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
corner(closeBtn, 8)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

-- Ligne de séparation du header
local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.Position = UDim2.new(0, 0, 1, -1)
headerLine.BackgroundColor3 = T().accent
headerLine.BackgroundTransparency = 0.5
headerLine.BorderSizePixel = 0
headerLine.Parent = header

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 98, 1, -56)
sidebar.Position = UDim2.new(0, 8, 0, 54)
sidebar.BackgroundColor3 = Color3.fromRGB(0,0,0)
sidebar.BackgroundTransparency = 0.5
sidebar.BorderSizePixel = 0
sidebar.Parent = panel
corner(sidebar, 12)
stroke(sidebar, Color3.fromRGB(255,255,255), 1, 0.85)

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 4)
sideLayout.Parent = sidebar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 6)
sidePad.PaddingLeft = UDim.new(0, 4)
sidePad.PaddingRight = UDim.new(0, 4)
sidePad.Parent = sidebar

local tabList = {
    { name="Accueil", icon="🏠", id="home" },
    { name="Target",  icon="🎯", id="lock" },
    { name="Atmo",    icon="🌅", id="atmo" },
    { name="Aim",     icon="⚔️", id="aim" },
    { name="Régl.",   icon="⚙️", id="settings" }
}

local tabButtons, pages, tabIndicators = {}, {}, {}

local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, -114, 1, -56)
tabContainer.Position = UDim2.new(0, 108, 0, 54)
tabContainer.BackgroundTransparency = 1
tabContainer.Parent = panel

for _, t in ipairs(tabList) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 28)
    b.BackgroundColor3 = T().accent
    b.BackgroundTransparency = 0.9
    b.Text = " " .. t.icon .. "  " .. t.name
    b.TextColor3 = T().text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Parent = sidebar
    corner(b, 8)
    tabButtons[t.id] = b

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0.8, 0)
    indicator.Position = UDim2.new(0, -4, 0.1, 0)
    indicator.BackgroundColor3 = T().accent
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = b
    corner(indicator, 2)
    tabIndicators[t.id] = indicator

    b.MouseEnter:Connect(function()
        if pages[t.id].Visible then return end
        tween(b, {BackgroundTransparency = 0.75}, 0.1)
    end)
    b.MouseLeave:Connect(function()
        if pages[t.id].Visible then return end
        tween(b, {BackgroundTransparency = 0.9}, 0.1)
    end)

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
        local active = (k == id)
        tween(b, {BackgroundTransparency = active and 0.55 or 0.9, BackgroundColor3 = T().accent}, 0.12)
        b.TextColor3 = T().text
        tabIndicators[k].Visible = active
    end
end
for id, b in pairs(tabButtons) do
    b.MouseButton1Click:Connect(function() switchPage(id) end)
end

-- ====== COMPOSANTS ======
local function section(page, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -10, 0, 20)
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
    row.Size = UDim2.new(1, -10, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(0,0,0)
    row.BackgroundTransparency = 0.4
    row.Parent = page
    corner(row, 10)
    stroke(row, Color3.fromRGB(255,255,255), 1, 0.9)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -58, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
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
    sw.Position = UDim2.new(1, -46, 0.5, -10)
    sw.BackgroundColor3 = state[stateKey] and T().accent or Color3.fromRGB(70,70,75)
    sw.Text = ""
    sw.BorderSizePixel = 0
    sw.AutoButtonColor = false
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
        tween(sw, {BackgroundColor3 = state[stateKey] and T().accent or Color3.fromRGB(70,70,75)}, 0.15)
        tween(knob, {Position = state[stateKey] and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)}, 0.15)
    end

    sw.MouseButton1Click:Connect(function()
        state[stateKey] = not state[stateKey]
        refresh()
        if callback then callback(state[stateKey]) end
    end)
end

local function actionButton(page, text, callback, isToggle)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 32)
    b.BackgroundColor3 = isToggle and T().accent or Color3.fromRGB(0,0,0)
    b.BackgroundTransparency = isToggle and 0.78 or 0.5
    b.Text = text
    b.TextColor3 = T().text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Parent = page
    corner(b, 9)
    stroke(b, Color3.fromRGB(255,255,255), 1, 0.85)
    b.MouseButton1Click:Connect(callback)
    b.MouseEnter:Connect(function() tween(b, {BackgroundTransparency = 0.4}, 0.1) end)
    b.MouseLeave:Connect(function() tween(b, {BackgroundTransparency = isToggle and 0.78 or 0.5}, 0.1) end)
    return b
end

local function slider(page, label, min, max, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -10, 0, 46)
    f.BackgroundColor3 = Color3.fromRGB(0,0,0)
    f.BackgroundTransparency = 0.4
    f.Parent = page
    corner(f, 10)
    stroke(f, Color3.fromRGB(255,255,255), 1, 0.9)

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
    bar.Position = UDim2.new(0, 8, 0, 32)
    bar.BackgroundColor3 = Color3.fromRGB(60,60,70)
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

local vpFrame = Instance.new("Frame")
vpFrame.Size = UDim2.new(1, -10, 0, 130)
vpFrame.BackgroundColor3 = T().main
vpFrame.BackgroundTransparency = 0.3
vpFrame.Parent = homePage
corner(vpFrame, 12)
stroke(vpFrame, T().accent, 1, 0.7)

local vp = Instance.new("ViewportFrame")
vp.Size = UDim2.new(1, -8, 1, -8)
vp.Position = UDim2.new(0, 4, 0, 4)
vp.BackgroundTransparency = 1
vp.Parent = vpFrame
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
    f.Size = UDim2.new(1, -10, 0, 22)
    f.BackgroundTransparency = 1
    f.Parent = page

    local k = Instance.new("TextLabel")
    k.Size = UDim2.new(0, 80, 1, 0)
    k.BackgroundTransparency = 1
    k.Text = key
    k.TextColor3 = Color3.fromRGB(180,180,180)
    k.Font = Enum.Font.Gotham
    k.TextSize = 10
    k.TextXAlignment = Enum.TextXAlignment.Left
    k.Parent = f

    local v = Instance.new("TextLabel")
    v.Size = UDim2.new(1, -82, 1, 0)
    v.Position = UDim2.new(0, 82, 0, 0)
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
timeLbl.Size = UDim2.new(1, -10, 0, 22)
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
aimNote.Size = UDim2.new(1, -10, 0, 34)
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
        logo.TextColor3 = Color3.fromRGB(255,255,255)
        ver.BackgroundColor3 = T().accent
        floatBtn.BackgroundColor3 = T().accent
        floatGlow.BackgroundColor3 = T().accent
        logoIcon.BackgroundColor3 = T().accent
        headerLine.BackgroundColor3 = T().accent
        sidebar.BackgroundColor3 = Color3.fromRGB(0,0,0)
        for _, tb in pairs(tabButtons) do
            tb.BackgroundColor3 = T().accent
            tb.TextColor3 = T().text
        end
        for _, ind in pairs(tabIndicators) do ind.BackgroundColor3 = T().accent end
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

-- ====== DRAG ======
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
makeDraggable(floatContainer, floatContainer)

-- ====== REDIMENSIONNEMENT ======
local resizeHandle = Instance.new("Frame")
resizeHandle.Size = UDim2.new(0, 22, 0, 22)
resizeHandle.Position = UDim2.new(1, -22, 1, -22)
resizeHandle.BackgroundColor3 = T().accent
resizeHandle.BackgroundTransparency = 0.65
resizeHandle.BorderSizePixel = 0
resizeHandle.Parent = panel
corner(resizeHandle, 6)
stroke(resizeHandle, Color3.fromRGB(255,255,255), 1, 0.5)

local resizeIcon = Instance.new("TextLabel")
resizeIcon.Size = UDim2.new(1,0,1,0)
resizeIcon.BackgroundTransparency = 1
resizeIcon.Text = "◢"
resizeIcon.TextColor3 = Color3.fromRGB(255,255,255)
resizeIcon.Font = Enum.Font.GothamBold
resizeIcon.TextSize = 10
resizeIcon.Parent = resizeHandle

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
        local newW = math.max(280, resizeStartSize.X.Offset + delta.X)
        local newH = math.max(320, resizeStartSize.Y.Offset + delta.Y)
        panel.Size = UDim2.new(0, newW, 0, newH)
    end
end)

-- ====== OUVERTURE / ANIMATION ======
floatBtn.MouseButton1Click:Connect(function()
    if panel.Visible then
        local tw = tween(panel, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}, 0.15)
        tw.Completed:Connect(function() panel.Visible = false end)
    else
        panel.Visible = true
        local targetPos = panel.Position
        local targetSize = panel.Size
        panel.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 20)
        panel.Size = UDim2.new(0, targetSize.X.Offset * 0.9, 0, targetSize.Y.Offset * 0.9)
        tween(panel, {Position = targetPos, Size = targetSize}, 0.18)
    end
end)

switchPage("home")
print("CARS HUB v2.0 chargé.")
