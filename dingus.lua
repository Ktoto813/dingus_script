-- ==================================================
-- ПОДСВЕТКА ВСЕХ ИГРОКОВ НА КАРТЕ DINGUS
-- ==================================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

-- Настройки
local Settings = {
    Enabled = true,
    EnemyColor = Color3.fromRGB(255, 0, 0),     -- Красный для врагов
    FriendlyColor = Color3.fromRGB(0, 255, 0),   -- Зеленый для союзников
    BotColor = Color3.fromRGB(255, 255, 0),      -- Желтый для ботов
    OutlineColor = Color3.fromRGB(255, 255, 255), -- Белая обводка
    Transparency = 0.5,
    TeamCheck = true,
    MaxDistance = math.huge,  -- Бесконечная дистанция (вся карта)
    ShowBots = true           -- Показывать ботов
}

-- Функция определения ботов
local function IsBot(character)
    if not character then return false end
    
    local container = character.Parent
    if container and container.Name == "HighlightContainer" then
        local name = container.Name
        
        -- Боты имеют случайные имена (буквы + цифры)
        if name:match("^%a+%d+$") then
            return true
        end
        
        -- Боты с длинными именами без смысла
        if #name > 12 and not name:match("%d") then
            return true
        end
    end
    
    return false
end

-- Функция создания подсветки
local function CreateHighlight(character, color)
    if not character then return end
    
    -- Удаляем старую подсветку если есть
    local old = character:FindFirstChild("FullMapHighlight")
    if old then old:Destroy() end
    
    -- Создаем новую подсветку
    local highlight = Instance.new("Highlight")
    highlight.Name = "FullMapHighlight"
    highlight.Adornee = character
    highlight.FillColor = color
    highlight.FillTransparency = Settings.Transparency
    highlight.OutlineColor = Settings.OutlineColor
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = character
    
    return highlight
end

-- Функция поиска всех персонажей на карте
local function FindAllCharacters()
    local characters = {}
    
    -- 1. Игроки (через сервис Players)
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            table.insert(characters, {
                Character = player.Character,
                Player = player,
                Type = "Player"
            })
        end
    end
    
    -- 2. Боты в HighlightContainer
    local container = workspace:FindFirstChild("HighlightContainer")
    if container then
        for _, model in pairs(container:GetChildren()) do
            if model:IsA("Model") then
                local character = model:FindFirstChild("Rig") or model
                if character and character:FindFirstChild("Humanoid") then
                    -- Проверяем, не игрок ли это уже
                    local isPlayer = false
                    for _, player in pairs(Players:GetPlayers()) do
                        if player.Character == character then
                            isPlayer = true
                            break
                        end
                    end
                    
                    if not isPlayer then
                        table.insert(characters, {
                            Character = character,
                            Model = model,
                            Type = "Bot"
                        })
                    end
                end
            end
        end
    end
    
    -- 3. Другие возможные места с персонажами
    local possibleLocations = {
        workspace:FindFirstChild("Zombies"),
        workspace:FindFirstChild("NPCs"),
        workspace:FindFirstChild("Enemies")
    }
    
    for _, location in pairs(possibleLocations) do
        if location then
            for _, obj in pairs(location:GetChildren()) do
                if obj:IsA("Model") and obj:FindFirstChild("Humanoid") then
                    table.insert(characters, {
                        Character = obj,
                        Type = "NPC"
                    })
                end
            end
        end
    end
    
    return characters
end

-- Основная функция обновления подсветки
local function UpdateHighlights()
    if not Settings.Enabled then
        -- Удаляем все подсветки
        for _, v in pairs(workspace:GetDescendants()) do
            if v.Name == "FullMapHighlight" then
                v:Destroy()
            end
        end
        return
    end
    
    local localChar = LocalPlayer.Character
    if not localChar then return end
    
    -- Находим всех персонажей
    local allCharacters = FindAllCharacters()
    
    -- Обновляем подсветку для каждого
    for _, data in pairs(allCharacters) do
        local character = data.Character
        
        -- Определяем цвет
        local color
        
        if data.Type == "Bot" or data.Type == "NPC" then
            if Settings.ShowBots then
                color = Settings.BotColor
            else
                -- Пропускаем ботов если отключены
                local highlight = character:FindFirstChild("FullMapHighlight")
                if highlight then highlight:Destroy() end
                goto continue
            end
        else
            -- Это игрок
            if data.Player == LocalPlayer then
                -- Пропускаем себя
                goto continue
            elseif Settings.TeamCheck and data.Player.Team == LocalPlayer.Team then
                color = Settings.FriendlyColor
            else
                color = Settings.EnemyColor
            end
        end
        
        -- Создаем или обновляем подсветку
        local highlight = character:FindFirstChild("FullMapHighlight")
        if not highlight then
            CreateHighlight(character, color)
        elseif highlight.FillColor ~= color then
            highlight.FillColor = color
        end
        
        ::continue::
    end
end

-- Запускаем постоянное обновление
RunService.RenderStepped:Connect(UpdateHighlights)

-- Обновляем при появлении новых объектов
workspace.DescendantAdded:Connect(function(descendant)
    if descendant:IsA("Model") and descendant:FindFirstChild("Humanoid") then
        -- Небольшая задержка чтобы убедиться что персонаж полностью загружен
        task.wait(0.5)
        UpdateHighlights()
    end
end)

-- Управление клавишами
local Mouse = LocalPlayer:GetMouse()
Mouse.KeyDown:Connect(function(key)
    if key == "h" then
        Settings.Enabled = not Settings.Enabled
        print("🔆 Подсветка всех: " .. (Settings.Enabled and "ВКЛ" or "ВЫКЛ"))
    elseif key == "b" then
        Settings.ShowBots = not Settings.ShowBots
        print("🤖 Боты: " .. (Settings.ShowBots and "ВИДНЫ" or "СКРЫТЫ"))
    elseif key == "t" then
        Settings.TeamCheck = not Settings.TeamCheck
        print("👥 Проверка команды: " .. (Settings.TeamCheck and "ВКЛ" or "ВЫКЛ"))
    end
end)

print("=== ПОДСВЕТКА ВСЕХ ИГРОКОВ ЗАГРУЖЕНА ===")
print("🔴 Красный - враги")
print("🟢 Зеленый - союзники")
print("🟡 Желтый - боты/NPC")
print("")
print("🕹️ УПРАВЛЕНИЕ:")
print("H - вкл/выкл подсветку")
print("B - показать/скрыть ботов")
print("T - вкл/выкл проверку команды")
