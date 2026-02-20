-- dingus_esp.lua - Скопируй это в Pastebin/GitHub

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

-- Настройки
local Settings = {
    Enabled = true,
    PlayerColor = Color3.fromRGB(255, 0, 0),  -- Красный для игроков
    BotColor = Color3.fromRGB(255, 255, 0),   -- Желтый для ботов
    TeamColor = Color3.fromRGB(0, 255, 0),    -- Зеленый для союзников
    MaxDistance = 1000
}

-- Создаем GUI
local ESPgui = Instance.new("ScreenGui")
ESPgui.Name = "DingusESP"
ESPgui.ResetOnSpawn = false
ESPgui.Parent = game:GetService("CoreGui")

-- Функция создания ESP
local function CreateESP(character, color, name)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_" .. name
    billboard.Adornee = character:FindFirstChild("HumanoidRootPart") or character
    billboard.Size = UDim2.new(0, 150, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = ESPgui
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.5
    frame.Parent = billboard
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = color
    nameLabel.Text = name
    nameLabel.TextSize = 14
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = frame
    
    return billboard
end

-- Хранилище ESP
local ESPObjects = {}

-- Обновление
RunService.RenderStepped:Connect(function()
    if not Settings.Enabled then
        for _, obj in pairs(ESPObjects) do
            if obj then obj.Enabled = false end
        end
        return
    end
    
    local container = workspace:FindFirstChild("HighlightContainer")
    if not container then return end
    
    local localChar = LocalPlayer.Character
    if not localChar then return end
    
    for _, model in pairs(container:GetChildren()) do
        if model:IsA("Model") then
            local character = model:FindFirstChild("Rig") or model
            local root = character:FindFirstChild("HumanoidRootPart")
            local humanoid = character:FindFirstChild("Humanoid")
            
            if root and humanoid then
                -- Определяем тип
                local isBot = model.Name:match("%a+%d+$") or #model.Name > 10
                local color = isBot and Settings.BotColor or Settings.PlayerColor
                
                -- Создаем или обновляем ESP
                local esp = ESPObjects[model.Name]
                if not esp then
                    esp = CreateESP(character, color, model.Name)
                    ESPObjects[model.Name] = esp
                end
                
                -- Обновляем позицию
                local pos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(root.Position)
                esp.Enabled = onScreen
            end
        end
    end
end)

-- Управление
local Mouse = LocalPlayer:GetMouse()
Mouse.KeyDown:Connect(function(key)
    if key == "p" then
        Settings.Enabled = not Settings.Enabled
        print("ESP: " .. (Settings.Enabled and "ON" or "OFF"))
    end
end)

print("Dingus ESP загружен! Нажми P для вкл/выкл")
