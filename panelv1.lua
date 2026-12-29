-- CARS HUB v3.0 - Refonte complète horizontale moderne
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
	esp = false,
	fly = false,
	speed = false,
	godmode = false,
	walkSpeed = 16,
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
	{ name="Rouge",  main=Color3.fromRGB(18,12,14), accent=Color3.fromRGB(255,55,75),  text=Color3.fromRGB(255,245,245), glow=Color3.fromRGB(255,90,100) },
	{ name="Bleu",   main=Color3.fromRGB(12,16,28), accent=Color3.fromRGB(70,170,255),  text=Color3.fromRGB(240,248,255), glow=Color3.fromRGB(120,200,255) },
	{ name="Violet", main=Color3.fromRGB(18,12,28), accent=Color3.fromRGB(180,100,255), text=Color3.fromRGB(250,240,255), glow=Color3.fromRGB(210,150,255) },
	{ name="Vert",   main=Color3.fromRGB(10,22,16), accent=Color3.fromRGB(60,230,140),  text=Color3.fromRGB(235,255,245), glow=Color3.fromRGB(120,255,180) },
	{ name="Or",     main=Color3.fromRGB(24,18,10), accent=Color3.fromRGB(255,195,60),  text=Color3.fromRGB(255,250,235), glow=Color3.fromRGB(255,220,120) },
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
	s.Transparency = transp or 0.55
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
		if other \~= player and other.Character then
			local oRoot = other.Character:FindFirstChild("HumanoidRootPart")
			local oHum = other.Character:FindFirstChild("Humanoid")
			if oRoot and oHum and oHum.Health > 0 then
				local enemy = true
				if enemyOnly and player.Team \~= nil then
					enemy = (other.Team \~= player.Team)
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

-- Bouton flottant
local floatContainer = Instance.new("Frame")
floatContainer.Size = UDim2.new(0, 58, 0, 58)
floatContainer.Position = UDim2.new(0, 16, 0, 90)
floatContainer.BackgroundTransparency = 1
floatContainer.Parent = gui

local floatGlow = Instance.new("Frame")
floatGlow.Size = UDim2.new(1, -6, 1, -6)
floatGlow.Position = UDim2.new(0, 3, 0, 3)
floatGlow.BackgroundColor3 = T().accent
floatGlow.BackgroundTransparency = 0.7
floatGlow.BorderSizePixel = 0
floatGlow.Parent = floatContainer
corner(floatGlow, 28)

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(1, -10, 1, -10)
floatBtn.Position = UDim2.new(0, 5, 0, 5)
floatBtn.BackgroundColor3 = T().accent
floatBtn.TextColor3 = Color3.fromRGB(255,255,255)
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.TextSize = 22
floatBtn.Text = "⚡"
floatBtn.BorderSizePixel = 0
floatBtn.Parent = floatContainer
corner(floatBtn, 24)
stroke(floatBtn, Color3.fromRGB(255,255,255), 1.4, 0.45)

-- Panel principal (plus large + horizontal)
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 520, 0, 380)
panel.Position = UDim2.new(0.5, -260, 0.5, -190)
panel.BackgroundColor3 = T().main
panel.BackgroundTransparency = 0.03
panel.BorderSizePixel = 0
panel.Visible = false
panel.ClipsDescendants = true
panel.Parent = gui
corner(panel, 18)
stroke(panel, T().accent, 1.6, 0.55)

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 46)
header.BackgroundColor3 = Color3.fromRGB(0,0,0)
header.BackgroundTransparency = 0.35
header.BorderSizePixel = 0
header.Parent = panel
corner(header, 18)

local logoIcon = Instance.new("Frame")
logoIcon.Size = UDim2.new(0, 28, 0, 28)
logoIcon.Position = UDim2.new(0, 14, 0.5, -14)
logoIcon.BackgroundColor3 = T().accent
logoIcon.BorderSizePixel = 0
logoIcon.Parent = header
corner(logoIcon, 14)

local logoIconTxt = Instance.new("TextLabel")
logoIconTxt.Size = UDim2.new(1, 0, 1, 0)
logoIconTxt.BackgroundTransparency = 1
logoIconTxt.Text = "⚡"
logoIconTxt.TextColor3 = Color3.fromRGB(255,255,255)
logoIconTxt.Font = Enum.Font.GothamBlack
logoIconTxt.TextSize = 15
logoIconTxt.Parent = logoIcon

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(0, 140, 1, 0)
logo.Position = UDim2.new(0, 50, 0, 0)
logo.BackgroundTransparency = 1
logo.Text = "CARS HUB"
logo.TextColor3 = Color3.fromRGB(255,255,255)
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 16
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = header

local ver = Instance.new("TextLabel")
ver.Size = UDim2.new(0, 42, 0, 18)
ver.Position = UDim2.new(0, 155, 0.5, -9)
ver.BackgroundColor3 = T().accent
ver.BackgroundTransparency = 0.3
ver.Text = "v3.0"
ver.TextColor3 = Color3.fromRGB(255,255,255)
ver.Font = Enum.Font.GothamBold
ver.TextSize = 10
ver.Parent = header
corner(ver, 7)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.Position = UDim2.new(1, -70, 0.5, -14)
minBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
minBtn.BackgroundTransparency = 0.85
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
closeBtn.BackgroundColor3 = Color3.fromRGB(255,65,65)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
corner(closeBtn, 8)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

-- ====== TOP NAV HORIZONTAL ======
local topNav = Instance.new("Frame")
topNav.Size = UDim2.new(1, -20, 0, 36)
topNav.Position = UDim2.new(0, 10, 0, 52)
topNav.BackgroundColor3 = Color3.fromRGB(0,0,0)
topNav.BackgroundTransparency = 0.45
topNav.BorderSizePixel = 0
topNav.Parent = panel
corner(topNav, 10)
stroke(topNav, Color3.fromRGB(255,255,255), 1, 0.88)

local navLayout = Instance.new("UIListLayout")
navLayout.FillDirection = Enum.FillDirection.Horizontal
navLayout.Padding = UDim.new(0, 4)
navLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
navLayout.VerticalAlignment = Enum.VerticalAlignment.Center
navLayout.Parent = topNav

local navPad = Instance.new("UIPadding")
navPad.PaddingLeft = UDim.new(0, 6)
navPad.PaddingRight = UDim.new(0, 6)
navPad.Parent = topNav

local tabList = {
	{ name="Accueil", icon="🏠", id="home" },
	{ name="Target",  icon="🎯", id="lock" },
	{ name="Atmo",    icon="🌅", id="atmo" },
	{ name="Aim",     icon="⚔️", id="aim" },
	{ name="ESP",     icon="👁️", id="esp" },
	{ name="Move",    icon="🚀", id="move" },
	{ name="TP",      icon="📍", id="tp" },
	{ name="Régl.",   icon="⚙️", id="settings" }
}

local tabButtons, pages = {}, {}

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 1, -100)
content.Position = UDim2.new(0, 10, 0, 96)
content.BackgroundTransparency = 1
content.Parent = panel

for _, t in ipairs(tabList) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 58, 0, 28)
	b.BackgroundColor3 = T().accent
	b.BackgroundTransparency = 0.88
	b.Text = t.icon .. " " .. t.name
	b.TextColor3 = T().text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Parent = topNav
	corner(b, 8)
	tabButtons[t.id] = b

	b.MouseEnter:Connect(function()
		if pages[t.id] and pages[t.id].Visible then return end
		tween(b, {BackgroundTransparency = 0.65}, 0.1)
	end)
	b.MouseLeave:Connect(function()
		if pages[t.id] and pages[t.id].Visible then return end
		tween(b, {BackgroundTransparency = 0.88}, 0.1)
	end)

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.CanvasSize = UDim2.new(0,0,0,0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = content
	pages[t.id] = page

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 7)
	layout.Parent = page
end

local function switchPage(id)
	for k,p in pairs(pages) do p.Visible = (k == id) end
	for k,b in pairs(tabButtons) do
		local active = (k == id)
		tween(b, {BackgroundTransparency = active and 0.35 or 0.88}, 0.12)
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
	l.TextSize = 12
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = page
end

local function toggleRow(page, label, stateKey, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -8, 0, 38)
	row.BackgroundColor3 = Color3.fromRGB(0,0,0)
	row.BackgroundTransparency = 0.4
	row.Parent = page
	corner(row, 10)
	stroke(row, Color3.fromRGB(255,255,255), 1, 0.88)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -58, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.TextColor3 = T().text
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local sw = Instance.new("TextButton")
	sw.Size = UDim2.new(0, 40, 0, 22)
	sw.Position = UDim2.new(1, -50, 0.5, -11)
	sw.BackgroundColor3 = state[stateKey] and T().accent or Color3.fromRGB(55,55,60)
	sw.Text = ""
	sw.BorderSizePixel = 0
	sw.AutoButtonColor = false
	sw.Parent = row
	corner(sw, 11)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.Position = state[stateKey] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
	knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
	knob.BorderSizePixel = 0
	knob.Parent = sw
	corner(knob, 8)

	local function refresh()
		tween(sw, {BackgroundColor3 = state[stateKey] and T().accent or Color3.fromRGB(55,55,60)}, 0.15)
		tween(knob, {Position = state[stateKey] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)}, 0.15)
	end

	sw.MouseButton1Click:Connect(function()
		state[stateKey] = not state[stateKey]
		refresh()
		if callback then callback(state[stateKey]) end
	end)
end

local function actionButton(page, text, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -8, 0, 34)
	b.BackgroundColor3 = Color3.fromRGB(0,0,0)
	b.BackgroundTransparency = 0.45
	b.Text = text
	b.TextColor3 = T().text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Parent = page
	corner(b, 9)
	stroke(b, Color3.fromRGB(255,255,255), 1, 0.85)
	b.MouseButton1Click:Connect(callback)
	b.MouseEnter:Connect(function() tween(b, {BackgroundTransparency = 0.25}, 0.1) end)
	b.MouseLeave:Connect(function() tween(b, {BackgroundTransparency = 0.45}, 0.1) end)
	return b
end

local function slider(page, label, min, max, default, callback)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -8, 0, 48)
	f.BackgroundColor3 = Color3.fromRGB(0,0,0)
	f.BackgroundTransparency = 0.4
	f.Parent = page
	corner(f, 10)
	stroke(f, Color3.fromRGB(255,255,255), 1, 0.88)

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -16, 0, 18)
	l.Position = UDim2.new(0, 10, 0, 4)
	l.BackgroundTransparency = 1
	l.Text = label .. " : " .. default
	l.TextColor3 = T().text
	l.Font = Enum.Font.GothamBold
	l.TextSize = 11
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = f

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -20, 0, 7)
	bar.Position = UDim2.new(0, 10, 0, 32)
	bar.BackgroundColor3 = Color3.fromRGB(50,50,58)
	bar.BorderSizePixel = 0
	bar.Parent = f
	corner(bar, 4)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
	fill.BackgroundColor3 = T().accent
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, 4)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 15, 0, 15)
	knob.Position = UDim2.new(fill.Size.X.Scale, -7, 0.5, -7)
	knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
	knob.BorderSizePixel = 0
	knob.Parent = bar
	corner(knob, 8)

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
section(homePage, "Profil")

local function infoRow(page, key, value)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -8, 0, 24)
	f.BackgroundTransparency = 1
	f.Parent = page

	local k = Instance.new("TextLabel")
	k.Size = UDim2.new(0, 90, 1, 0)
	k.BackgroundTransparency = 1
	k.Text = key
	k.TextColor3 = Color3.fromRGB(170,170,180)
	k.Font = Enum.Font.Gotham
	k.TextSize = 11
	k.TextXAlignment = Enum.TextXAlignment.Left
	k.Parent = f

	local v = Instance.new("TextLabel")
	v.Size = UDim2.new(1, -95, 1, 0)
	v.Position = UDim2.new(0, 95, 0, 0)
	v.BackgroundTransparency = 1
	v.Text = value
	v.TextColor3 = T().text
	v.Font = Enum.Font.GothamBold
	v.TextSize = 11
	v.TextXAlignment = Enum.TextXAlignment.Left
	v.Parent = f
	return v
end

infoRow(homePage, "Pseudo", "@" .. player.Name)
infoRow(homePage, "Affichage", player.DisplayName)
infoRow(homePage, "UserID", tostring(player.UserId))
infoRow(homePage, "Âge compte", tostring(player.AccountAge) .. " jours")
infoRow(homePage, "Premium", player.MembershipType == Enum.MembershipType.Premium and "Oui" or "Non")

-- ====== PAGE TARGET ======
local lockPage = pages.lock
section(lockPage, "Target Lock")
toggleRow(lockPage, "Verrouiller cible proche", "targetLock")
section(lockPage, "Distance")
slider(lockPage, "Distance (studs)", 10, 120, 50, function(v) state.targetDist = v end)

-- ====== PAGE ATMO ======
local atmoPage = pages.atmo
section(atmoPage, "Ambiance")
for _, a in ipairs({
	{ name="🌅  Coucher de soleil", id="sunset" },
	{ name="🌙  Nuit", id="night" },
	{ name="🌫️  Brouillard", id="fog" },
	{ name="⚡  Néon rose", id="neon" },
	{ name="☀️  Jour", id="day" },
	{ name="🔄  Réinitialiser", id="default" }
}) do
	actionButton(atmoPage, a.name, function() atmoPresets[a.id]() end)
end

-- ====== PAGE AIM ======
local aimPage = pages.aim
section(aimPage, "Aim Assist")
toggleRow(aimPage, "Activer (adversaires)", "aimAssist")
section(aimPage, "Réglages")
slider(aimPage, "Rayon", 50, 350, 150, function(v) state.aimDist = v end)
slider(aimPage, "Force (%)", 5, 60, 25, function(v) state.aimForce = v/100 end)

-- ====== PAGE ESP ======
local espPage = pages.esp
section(espPage, "ESP")
toggleRow(espPage, "Activer ESP joueurs", "esp")

-- ====== PAGE MOVE ======
local movePage = pages.move
section(movePage, "Mouvement")
toggleRow(movePage, "Fly", "fly")
toggleRow(movePage, "Speed Boost", "speed", function(on)
	if hum then
		hum.WalkSpeed = on and 50 or 16
	end
end)
toggleRow(movePage, "Godmode", "godmode")
slider(movePage, "Vitesse WalkSpeed", 16, 100, 50, function(v)
	state.walkSpeed = v
	if state.speed and hum then hum.WalkSpeed = v end
end)

-- ====== PAGE TP ======
local tpPage = pages.tp
section(tpPage, "Téléportation")
actionButton(tpPage, "📍  TP vers cible la plus proche", function()
	local tgt = findTarget(500, false)
	if tgt and tgt.Character and root then
		local tr = tgt.Character:FindFirstChild("HumanoidRootPart")
		if tr then
			root.CFrame = tr.CFrame + Vector3.new(0, 3, 0)
		end
	end
end)
actionButton(tpPage, "🎲  TP aléatoire (joueur)", function()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p \~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			table.insert(list, p)
		end
	end
	if #list > 0 and root then
		local r = list[math.random(1, #list)]
		root.CFrame = r.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
	end
end)

-- ====== PAGE RÉGLAGES ======
local settingsPage = pages.settings
section(settingsPage, "Thème")
for i, th in ipairs(themes) do
	actionButton(settingsPage, "🎨  " .. th.name, function()
		state.theme = i
		panel.BackgroundColor3 = T().main
		floatBtn.BackgroundColor3 = T().accent
		floatGlow.BackgroundColor3 = T().accent
		logoIcon.BackgroundColor3 = T().accent
		ver.BackgroundColor3 = T().accent
		for _, tb in pairs(tabButtons) do
			tb.BackgroundColor3 = T().accent
		end
	end)
end

section(settingsPage, "Actions")
actionButton(settingsPage, "🔄  Tout désactiver", function()
	state.targetLock = false
	state.aimAssist = false
	state.esp = false
	state.fly = false
	state.speed = false
	state.godmode = false
	if hum then hum.WalkSpeed = 16 end
	atmoPresets.default()
	camera.CameraType = Enum.CameraType.Custom
end)

-- ====== BOUCLE ======
local flyBV, flyBG
RunService.RenderStepped:Connect(function()
	if not root or not root.Parent then return end

	-- Target Lock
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

	-- Aim Assist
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

	-- Godmode
	if state.godmode and hum then
		hum.Health = hum.MaxHealth
	end

	-- Fly simple
	if state.fly and root then
		if not flyBV then
			flyBV = Instance.new("BodyVelocity")
			flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
			flyBV.Velocity = Vector3.zero
			flyBV.Parent = root
			flyBG = Instance.new("BodyGyro")
			flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			flyBG.P = 9e4
			flyBG.Parent = root
		end
		local dir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
		flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.zero
		flyBG.CFrame = camera.CFrame
	else
		if flyBV then flyBV:Destroy() flyBV = nil end
		if flyBG then flyBG:Destroy() flyBG = nil end
	end
end)

-- ESP simple
local espFolder = Instance.new("Folder")
espFolder.Name = "CarsHubESP"
espFolder.Parent = gui

RunService.Heartbeat:Connect(function()
	if not state.esp then
		for _, v in ipairs(espFolder:GetChildren()) do v:Destroy() end
		return
	end
	for _, other in ipairs(Players:GetPlayers()) do
		if other \~= player and other.Character then
			local hrp = other.Character:FindFirstChild("HumanoidRootPart")
			local hum2 = other.Character:FindFirstChild("Humanoid")
			if hrp and hum2 and hum2.Health > 0 then
				local bill = espFolder:FindFirstChild(other.Name)
				if not bill then
					bill = Instance.new("BillboardGui")
					bill.Name = other.Name
					bill.Size = UDim2.new(0, 100, 0, 40)
					bill.AlwaysOnTop = true
					bill.StudsOffset = Vector3.new(0, 3, 0)
					bill.Adornee = hrp
					bill.Parent = espFolder

					local txt = Instance.new("TextLabel")
					txt.Size = UDim2.new(1,0,1,0)
					txt.BackgroundTransparency = 1
					txt.Text = other.Name
					txt.TextColor3 = T().accent
					txt.Font = Enum.Font.GothamBold
					txt.TextSize = 14
					txt.TextStrokeTransparency = 0.4
					txt.Parent = bill
				end
			end
		end
	end
end)

-- Drag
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

-- Ouverture
floatBtn.MouseButton1Click:Connect(function()
	if panel.Visible then
		panel.Visible = false
	else
		panel.Visible = true
		panel.Size = UDim2.new(0, 480, 0, 350)
		tween(panel, {Size = UDim2.new(0, 520, 0, 380)}, 0.18)
	end
end)

switchPage("home")
print("CARS HUB v3.0 chargé - Refonte horizontale moderne")
