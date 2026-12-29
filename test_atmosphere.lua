-- test_atmosphere.lua
-- Change l'atmosphère uniquement pour toi (local / client-side)
-- Inoffensif : aucun effet sur les autres joueurs

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

-- Sauvegarde des valeurs d'origine pour pouvoir revenir en arrière
local original = {
    ClockTime = Lighting.ClockTime,
    Brightness = Lighting.Brightness,
    Ambient = Lighting.Ambient,
    FogEnd = Lighting.FogEnd,
    FogColor = Lighting.FogColor,
    FogStart = Lighting.FogStart
}

-- Crée ou récupère l'Atmosphere
local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
    atmosphere = Instance.new("Atmosphere")
    atmosphere.Parent = Lighting
end

-- Applique un ambiance "coucher de soleil rose/orange"
Lighting.ClockTime = 18
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(80, 50, 60)
Lighting.FogEnd = 500
Lighting.FogStart = 50
Lighting.FogColor = Color3.fromRGB(255, 150, 100)

atmosphere.Density = 0.4
atmosphere.Offset = 0.2
atmosphere.Color = Color3.fromRGB(255, 180, 140)
atmosphere.Decay = Color3.fromRGB(120, 80, 60)
atmosphere.Glare = 0.3
atmosphere.Haze = 1.5

print("Atmosphère modifiée (local uniquement).")

-- Optionnel : retour à la normale après 15 secondes
task.delay(15, function()
    Lighting.ClockTime = original.ClockTime
    Lighting.Brightness = original.Brightness
    Lighting.Ambient = original.Ambient
    Lighting.FogEnd = original.FogEnd
    Lighting.FogColor = original.FogColor
    Lighting.FogStart = original.FogStart
    print("Atmosphère restaurée.")
end)
