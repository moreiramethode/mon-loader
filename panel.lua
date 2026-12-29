-- panel.lua
-- Panneau esthétique pour Delta (mobile)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ====== SAUVEGARDE AMBIANCE ORIGINALE ======
local original = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    FogColor = Lighting.FogColor
}

-- ====== THÈMES ======
local themes = {
    { name = "Sombre",   main = Color3.fromRGB(30, 30, 35),  accent = Color3.fromRGB(255, 120, 60),  text = Color3.fromRGB(255, 255, 255) },
    { name = "Bleu",     main = Color3.fromRGB(20, 30, 60),  accent = Color3.fromRGB(80, 180, 255),  text = Color3.fromRGB(255, 255, 255) },
    { name = "Violet",   main = Color3.fromRGB(35, 20, 55),  accent = Color3.fromRGB(190, 110, 255), text = Color3.fromRGB(255, 255, 255) },
    { name = "Vert",     main = Color3.fromRGB(20, 40, 30),  accent = Color3.fromRGB(80, 220, 130),  text = Color3.fromRGB(255, 255, 255) },
    { name = "Rouge",    main = Color3.fromRGB(45, 15, 15),  accent = Color3.fromRGB(255, 70, 70),   text = Color3.fromRGB(255, 255, 255) }
}
local currentTheme = 1

-- ====== ÉTAT ======
local cameraLocked = false

-- ====== GUI PRINCIPAL ======
local gui = Instance.new("ScreenGui")
gui.Name = "EstheticPanel"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.Parent = playerGui

-- Bouton flottant pour ouvrir/fermer
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 60, 0, 60)
floatBtn.Position = UDim2.new(0, 20, 0, 100)
floatBtn.BackgroundColor3 = themes[currentTheme].accent
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.TextSize = 22
floatBtn.Text = "⚡"
floatBtn.BorderSizePixel = 0
floatBtn.AutoButtonColor = true
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

-- Panel principal
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 300, 0, 420)
panel.Position = UDim2.new(0.5, -150, 0.5, -210)
panel.BackgroundColor3 = themes[currentTheme].main
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)

-- Ombre
local shadow = Instance.new("ImageLabel")
shadow.Size = UDim2.new(1, 20, 1, 20)
shadow.Position = UDim2.new(0, -10, 0, -10)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://5028857084"
shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
shadow.ImageTransparency = 0.5
shadow.ScaleType = Enum.ScaleType.Slice
shadow.SliceCenter = Rect.new(24, 24, 276, 276)
shadow.ZIndex = -1
shadow.Parent = panel

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 50)
header.BackgroundColor3 = themes[currentTheme].accent
header.BorderSizePixel = 0
header.Parent = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 16)

local headerTitle = Instance.new("TextLabel")
headerTitle.Size = UDim2.new(1, -80, 1, 0)
headerTitle.Position = UDim2.new(0, 15, 0, 0)
headerTitle.BackgroundTransparency = 1
headerTitle.Text = "⚡  ESTHETIC PANEL"
headerTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
headerTitle.Font = Enum.Font.GothamBlack
headerTitle.TextSize = 16
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -38, 0.5, -15)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.BackgroundTransparency = 0.8
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)

-- Navigation
local nav = Instance.new("Frame")
nav.Size = UDim2.new(1, -20, 0, 36)
nav.Position = UDim2.new(0, 10, 0, 58)
nav.BackgroundColor3 = themes[currentTheme].main
nav.BackgroundTransparency = 0.4
nav.BorderSizePixel = 0
nav.Parent = panel
Instance.new("UICorner", nav).CornerRadius = UDim.new(0, 10)

local navLayout = Instance.new("UIListLayout")
navLayout.FillDirection = Enum.FillDirection.Horizontal
navLayout.Padding = UDim.new(0, 4)
navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
navLayout.VerticalAlignment = Enum.VerticalAlignment.Center
navLayout.Parent = nav

local tabs = {
    { name = "Accueil",     id = "home" },
    { name = "Atmosphère",  id = "atmo" },
    { name = "Temps",       id = "time" },
    { name = "Réglages",    id = "settings" }
}

local tabButtons = {}
local pages = {}

local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, -20, 1, -115)
tabContainer.Position = UDim2.new(0, 10, 0, 100)
tabContainer.BackgroundTransparency = 1
tabContainer.Parent = panel

local function createTabButton(tab)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1/4, -4, 1, -6)
    btn.BackgroundColor3 = themes[currentTheme].accent
    btn.BackgroundTransparency = 1
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Text = tab.name
    btn.BorderSizePixel = 0
    btn.Parent = nav
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    return btn
end

for i, tab in ipairs(tabs) do
    local btn = createTabButton(tab)
    tabButtons[tab.id] = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = tabContainer
    pages[tab.id] = page

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.Parent = page
end

-- Switch de page
local function switchPage(id)
    for k, p in pairs(pages) do
        p.Visible = (k == id)
    end
    for k, b in pairs(tabButtons) do
        b.BackgroundTransparency = (k == id) and 0 or 1
        b.BackgroundColor3 = themes[currentTheme].accent
    end
end

for id, btn in pairs(tabButtons) do
    btn.MouseButton1Click:Connect(function() switchPage(id) end)
end

-- ====== COMPOSANTS RÉUTILISABLES ======
local function makeSection(title)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, 30)
    f.BackgroundTransparency = 1
    f.Parent = pages[pages and currentPage or "home"] -- override plus bas
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.TextColor3 = themes[currentTheme].accent
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f
    return f
end

local function addSection(page, title)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -8, 0, 24)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.TextColor3 = themes[currentTheme].accent
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = page
end

local function addButton(page, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -8, 0, 38)
    btn.BackgroundColor3 = themes[currentTheme].accent
    btn.BackgroundTransparency = 0.75
    btn.TextColor3 = themes[currentTheme].text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Text = text
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = true
    btn.Parent = page
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ====== PAGE ACCUEIL ======
local homePage = pages.home

-- ViewportFrame pour l'avatar
local vp = Instance.new("ViewportFrame")
vp.Size = UDim2.new(1, -8, 0, 140)
vp.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
vp.BorderSizePixel = 0
vp.Parent = homePage
Instance.new("UICorner", vp).CornerRadius = UDim.new(0, 12)

local vpCamera = Instance.new("Camera")
vpCamera.Parent = vp
vp.CurrentCamera = vpCamera

local charClone = player.Character and player.Character:Clone()
if charClone then
    charClone.Parent = vp
    charClone:MoveTo(Vector3.new(0, 0, 0))
    -- Position de caméra pour voir le perso
    vpCamera.CFrame = CFrame.new(Vector3.new(0, 2, 7), Vector3.new(0, 2, 0))
end

local nameLabel = Instance.new("TextLabel")
nameLabel.Size = UDim2.new(1, -8, 0, 28)
nameLabel.BackgroundTransparency = 1
nameLabel.Text = "👤  " .. player.DisplayName .. " (@" .. player.Name .. ")"
nameLabel.TextColor3 = themes[currentTheme].text
nameLabel.Font = Enum.Font.GothamBold
nameLabel.TextSize = 14
nameLabel.TextXAlignment = Enum.TextXAlignment.Left
nameLabel.Parent = homePage

local descLabel = Instance.new("TextLabel")
descLabel.Size = UDim2.new(1, -8, 0, 60)
descLabel.BackgroundTransparency = 1
descLabel.Text = "Panneau esthétique mobile\nAtmosphère • Temps • Shift Lock\nCouleurs personnalisables"
descLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
descLabel.Font = Enum.Font.Gotham
descLabel.TextSize = 12
descLabel.TextXAlignment = Enum.TextXAlignment.Left
descLabel.TextYAlignment = Enum.TextYAlignment.Top
descLabel.TextWrapped = true
descLabel.Parent = homePage

-- ====== PAGE ATMOSPHÈRE ======
local atmoPage = pages.atmo
addSection(atmoPage, "Atmosphère")

local atmoPresets = {
    {
        name = "🌅  Coucher de soleil",
        apply = function()
            Lighting.ClockTime = 18
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(80, 50, 60)
            Lighting.FogEnd = 500
            Lighting.FogStart = 50
            Lighting.FogColor = Color3.fromRGB(255, 150, 100)
        end
    },
    {
        name = "🌙  Nuit",
        apply = function()
            Lighting.ClockTime = 0
            Lighting.Brightness = 1
            Lighting.Ambient = Color3.fromRGB(20, 20, 40)
            Lighting.FogEnd = 300
            Lighting.FogStart = 30
            Lighting.FogColor = Color3.fromRGB(10, 10, 30)
        end
    },
    {
        name = "🌫️  Brouillard",
        apply = function()
            Lighting.ClockTime = 12
            Lighting.Brightness = 1.5
            Lighting.Ambient = Color3.fromRGB(150, 150, 150)
            Lighting.FogEnd = 120
            Lighting.FogStart = 10
            Lighting.FogColor = Color3.fromRGB(200, 200, 200)
        end
    },
    {
        name = "⚡  Néon rose",
        apply = function()
            Lighting.ClockTime = 20
            Lighting.Brightness = 2.5
            Lighting.Ambient = Color3.fromRGB(255, 100, 200)
            Lighting.FogEnd = 400
            Lighting.FogStart = 40
            Lighting.FogColor = Color3.fromRGB(255, 80, 180)
        end
    },
    {
        name = "☀️  Jour classique",
        apply = function()
            Lighting.ClockTime = 12
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(128, 128, 128)
            Lighting.FogEnd = 1000
            Lighting.FogStart = 100
            Lighting.FogColor = Color3.fromRGB(192, 192, 192)
        end
    },
    {
        name = "🔄  Réinitialiser",
        apply = function()
            Lighting.ClockTime = original.ClockTime
            Lighting.Brightness = original.Brightness
            Lighting.Ambient = original.Ambient
            Lighting.FogEnd = original.FogEnd
            Lighting.FogStart = original.FogStart
            Lighting.FogColor = original.FogColor
        end
    }
}

for _, preset in ipairs(atmoPresets) do
    addButton(atmoPage, preset.name, preset.apply)
end

-- ====== PAGE TEMPS ======
local timePage = pages.time
addSection(timePage, "Heure du jeu")

local timeLabel = Instance.new("TextLabel")
timeLabel.Size = UDim2.new(1, -8, 0, 40)
timeLabel.BackgroundTransparency = 1
timeLabel.Text = "🕐  " .. string.format("%.1f", Lighting.ClockTime) .. " h"
timeLabel.TextColor3 = themes[currentTheme].text
timeLabel.Font = Enum.Font.GothamBold
timeLabel.TextSize = 16
timeLabel.TextXAlignment = Enum.TextXAlignment.Left
timeLabel.Parent = timePage

-- Mise à jour en temps réel
RunService.RenderStepped:Connect(function()
    if timeLabel and timeLabel.Parent then
        timeLabel.Text = "🕐  " .. string.format("%.1f", Lighting.ClockTime) .. " h"
    end
end)

local timePresets = {
    { name = "🌅  Lever du soleil (6h)",  val = 6 },
    { name = "☀️  Midi (12h)",            val = 12 },
    { name = "🌇  Coucher (18h)",         val = 18 },
    { name = "🌙  Nuit (0h)",             val = 0 },
    { name = "🌌  Aube (4h)",             val = 4 }
}

for _, tp in ipairs(timePresets) do
    addButton(timePage, tp.name, function()
        Lighting.ClockTime = tp.val
    end)
end

-- ====== PAGE RÉGLAGES ======
local settingsPage = pages.settings
addSection(settingsPage, "Shift Lock / Caméra")

local shiftBtn = addButton(settingsPage, "🔓  Shift Lock : OFF", function() end)
shiftBtn.MouseButton1Click:Connect(function()
    cameraLocked = not cameraLocked
    if cameraLocked then
        player.CameraMode = Enum.CameraMode.LockFirstPerson
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = 0.5
        shiftBtn.Text = "🔒  Shift Lock : ON"
    else
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = 400
        shiftBtn.Text = "🔓  Shift Lock : OFF"
    end
end)

addSection(settingsPage, "Couleur du panneau")

for i, theme in ipairs(themes) do
    addButton(settingsPage, "🎨  " .. theme.name, function()
        currentTheme = i
        -- Mettre à jour les couleurs
        panel.BackgroundColor3 = theme.main
        header.BackgroundColor3 = theme.accent
        nav.BackgroundColor3 = theme.main
        floatBtn.BackgroundColor3 = theme.accent
        for _, b in pairs(tabButtons) do
            b.BackgroundColor3 = theme.accent
            b.TextColor3 = theme.text
        end
        for _, p in pairs(pages) do
            for _, child in ipairs(p:GetChildren()) do
                if child:IsA("TextButton") then
                    child.BackgroundColor3 = theme.accent
                    child.TextColor3 = theme.text
                elseif child:IsA("TextLabel") then
                    child.TextColor3 = theme.text
                end
            end
        end
        timeLabel.TextColor3 = theme.text
    end)
end

-- ====== FERMER / OUVRIR ======
floatBtn.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
end)

closeBtn.MouseButton1Click:Connect(function()
    panel.Visible = false
end)

-- ====== DÉPLAÇABLE ======
local function makeDraggable(frame, dragArea)
    local dragging = false
    local dragStart = nil
    local startPos = nil

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(panel, header)
makeDraggable(floatBtn, floatBtn)

-- Ouvrir sur la page d'accueil
switchPage("home")
print("Esthetic Panel chargé.")
