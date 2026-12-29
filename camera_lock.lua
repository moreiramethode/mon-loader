-- camera_lock.lua
-- Bouton mobile déplaçable pour verrouiller la caméra

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Création de l'interface
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CameraLockGUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "LockButton"
button.Size = UDim2.new(0, 110, 0, 50)
button.Position = UDim2.new(0.5, -55, 0.75, 0)
button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
button.BackgroundTransparency = 0.2
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Font = Enum.Font.GothamBold
button.TextSize = 14
button.Text = "Caméra : Libre"
button.BorderSizePixel = 0
button.AutoButtonColor = true
button.Parent = screenGui

-- Coins arrondis
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = button

-- État
local cameraLocked = false
local lockedCFrame = nil
local lockedType = nil

-- Rendre le bouton déplaçable
local dragging = false
local dragStart = nil
local startPos = nil

button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = button.Position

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
        button.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Fonction de verrouillage / déverrouillage
local function setLock(state)
    cameraLocked = state

    if state then
        lockedCFrame = camera.CFrame
        lockedType = camera.CameraType
        button.Text = "Caméra : Verrouillée"
        button.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    else
        button.Text = "Caméra : Libre"
        button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        lockedCFrame = nil
        lockedType = nil
    end
end

-- Appliquer le verrouillage à chaque frame
RunService.RenderStepped:Connect(function()
    if cameraLocked and lockedCFrame then
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = lockedCFrame
    end
end)

-- Clic sur le bouton
button.MouseButton1Click:Connect(function()
    setLock(not cameraLocked)
end)

print("Camera Lock chargé. Bouton déplaçable à l'écran.")
