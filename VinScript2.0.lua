-- Author: Vinomin (tg: @vinom1n)
-- VinScript
-- Maded by Vinomin

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer

-- ========================================
-- ANTI-CHEAT BYPASS MODULE
-- ========================================

local AntiCheatBypass = {}

-- Сохраняем оригинальные функции до их перехвата
local originalMethods = {
    newindex = getrawmetatable and getrawmetatable(game).__newindex or nil,
    namecall = getrawmetatable and getrawmetatable(game).__namecall or nil,
    index = getrawmetatable and getrawmetatable(game).__index or nil
}

-- Скрываем executor environment
local function hideExecutorEnvironment()
    local suspiciousGlobals = {
        "syn", "Synapse", "synapse",
        "SENTINEL_V2", "sentinel",
        "KRNL_LOADED", "krnl",
        "OXYGEN_LOADED", "oxygen",
        "fluxus", "FLUXUS_LOADED",
        "solara", "Solara", "SOLARA_LOADED",
        "getexecutorname", "identifyexecutor",
        "isexecutorclosure", "checkcaller"
    }
    
    for _, globalName in ipairs(suspiciousGlobals) do
        pcall(function()
            getfenv()[globalName] = nil
            _G[globalName] = nil
        end)
    end
end

-- Защита метатаблицы
local function protectMetatable()
    if not getrawmetatable then return end
    
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    local oldIndex = mt.__index
    local oldNewindex = mt.__newindex
    
    setreadonly(mt, false)
    
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        
        if method == "FireServer" or method == "InvokeServer" then
            local remoteName = tostring(self)
            
            local blacklist = {
                "anticheat", "AntiCheat", "AC", "detection",
                "kick", "ban", "report", "log", "security",
                "validate", "check", "verify"
            }
            
            for _, keyword in ipairs(blacklist) do
                if string.find(string.lower(remoteName), string.lower(keyword)) then
                    return
                end
            end
        end
        
        return oldNamecall(self, ...)
    end)
    
    mt.__index = newcclosure(function(self, key)
        if key == "__namecall" or key == "__index" or key == "__newindex" then
            return originalMethods[key:sub(3)]
        end
        return oldIndex(self, key)
    end)
    
    mt.__newindex = newcclosure(function(self, key, value)
        local suspiciousProps = {
            "WalkSpeed", "JumpPower", "JumpHeight",
            "HipHeight", "MaxSlopeAngle", "Health",
            "MaxHealth", "CFrame", "Position", "Velocity"
        }
        
        for _, prop in ipairs(suspiciousProps) do
            if key == prop then
                task.wait(0.02)
            end
        end
        
        return oldNewindex(self, key, value)
    end)
    
    setreadonly(mt, true)
end

-- Защита Remote Events
local blockedRemotes = {}

local function setupRemoteProtection()
    for _, descendant in pairs(game:GetDescendants()) do
        if descendant:IsA("RemoteEvent") or descendant:IsA("RemoteFunction") then
            local remoteName = descendant.Name:lower()
            
            if string.match(remoteName, "anti") or 
               string.match(remoteName, "cheat") or
               string.match(remoteName, "detect") or
               string.match(remoteName, "security") or
               string.match(remoteName, "kick") or
               string.match(remoteName, "ban") then
                
                blockedRemotes[descendant] = true
                
                if descendant:IsA("RemoteEvent") then
                    pcall(function()
                        descendant.OnClientEvent:Connect(function() end)
                    end)
                end
            end
        end
    end
    
    game.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("RemoteEvent") or descendant:IsA("RemoteFunction") then
            local remoteName = descendant.Name:lower()
            
            if string.match(remoteName, "anti") or 
               string.match(remoteName, "cheat") or
               string.match(remoteName, "detect") then
                blockedRemotes[descendant] = true
            end
        end
    end)
end

-- Защита от кика
local function setupAntiKick()
    local oldKick = player.Kick
    player.Kick = function(...)
        warn("Blocked kick attempt")
        return
    end
end

-- Рандомизация heartbeat
local function randomizeHeartbeat()
    local lastTick = tick()
    
    RunService.Heartbeat:Connect(function()
        local currentTick = tick()
        local delta = currentTick - lastTick
        
        if delta < 0.001 then
            task.wait(math.random(1, 5) / 1000)
        end
        
        lastTick = currentTick
    end)
end

-- Инициализация античита
function AntiCheatBypass.Initialize()
    print("[AntiCheat Bypass] Initializing...")
    
    pcall(hideExecutorEnvironment)
    pcall(protectMetatable)
    pcall(setupRemoteProtection)
    pcall(setupAntiKick)
    pcall(randomizeHeartbeat)
    
    print("[AntiCheat Bypass] ✅ Successfully initialized!")
    return true
end

-- ========================================
-- MAIN SCRIPT
-- ========================================

-- Настройки Rage
local MAX_ANGLE = math.rad(60)
local AIM_KEY = Enum.UserInputType.MouseButton2
local MAX_DISTANCE = 1000

-- Настройки FOV
local currentFOV = 70
local MIN_FOV = 70
local MAX_FOV = 120
local isFOVEnabled = false
local originalFOV = 70

-- Состояние
local isAimbotEnabled = false
local isChamsEnabled = false
local isAiming = false
local isSpinBotEnabled = false
local isStrafeEnabled = false
local isPlayerGlowEnabled = false
local isTriggerBotEnabled = false
local isSpeedHackEnabled = false
local isBunnyHopEnabled = false
local isJumpCirclesEnabled = false
local isPingDisplayEnabled = false
local isFPSDisplayEnabled = false
local aimConnection = nil
local spinBotConnection = nil
local strafeConnection = nil
local triggerConnection = nil
local speedHackConnection = nil
local bunnyHopConnection = nil
local jumpCirclesConnection = nil

-- Новые визуальные функции
local isCustomSkyEnabled = false
local isCustomCrosshairEnabled = false
local isHitMarkerEnabled = false
local isXRayEnabled = false

-- Настройки Aimbot
local aimbotSettings = {
    tracers = false
}

-- Переменные для приветственного экрана
local welcomeScreen = nil
local mainGUI = nil
local isGUIVisible = true
local welcomeShown = false

-- Система уведомлений
local activeNotifications = {}
local notificationOffset = 0

-- Настройки Chams
local chamsSettings = {
    fillColor = Color3.fromRGB(255, 105, 180),
    fillTransparency = 0.3,
    outlineColor = Color3.fromRGB(255, 20, 147),
    outlineTransparency = 0.0,
    showNames = false,
    showDistance = false,
    forcefield = false  -- Forcefield теперь часть Chams
}

-- Настройки Glow
local glowSettings = {
    color = Color3.fromRGB(255, 105, 180),
    range = 15,
    enabled = false
}

-- Настройки TriggerBot
local triggerSettings = {
    enabled = false,
    delay = 0.1,
    maxDistance = 100
}

-- Настройки BunnyHop
local bunnyHopSettings = {
    enabled = false,
    currentSpeed = 16,
    maxSpeed = 26,
    speedIncrement = 1,
    jumpCount = 0
}

-- Настройки Custom Crosshair
local crosshairSettings = {
    enabled = false,
    type = "Cross", -- Cross, Dot, Circle, Square
    size = 10,
    thickness = 2,
    color = Color3.fromRGB(255, 255, 255),
    gap = 3,
    outline = true
}

-- Настройки Hit Marker
local hitMarkerSettings = {
    enabled = false,
    color = Color3.fromRGB(255, 255, 255),
    size = 20,
    duration = 0.1
}

-- Цвета GUI
local GUI_COLORS = {
    mainBackground = Color3.fromRGB(40, 40, 40),
    columnBackground = Color3.fromRGB(50, 50, 50),
    title = Color3.fromRGB(255, 105, 180),
    accent = Color3.fromRGB(255, 20, 147),
    text = Color3.fromRGB(240, 240, 240),
    enabled = Color3.fromRGB(50, 205, 50),
    disabled = Color3.fromRGB(200, 200, 200)
}

-- Текущие цвета
local TEXT_COLOR = GUI_COLORS.text
local TITLE_COLOR = GUI_COLORS.title

-- FOV Circle
local fovCircle = nil
local playerGlows = {}
local chamsInstances = {}
local nameLabels = {}
local distanceLabels = {}
local bulletTracers = {}
local jumpCircles = {}
local pingDisplay = nil
local fpsDisplay = nil

-- Новые визуальные элементы
local customCrosshairGui = nil
local hitMarkerGui = nil
local originalSkybox = nil

-- Глобальные переменные для элементов GUI
local guiElements = nil
local settingsFrames = {}

-- Функция для копирования текста в буфер обмена
local function copyToClipboard(text)
    local clipboard = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set)
    if clipboard then
        clipboard(text)
        return true
    else
        local ScreenGui = Instance.new("ScreenGui")
        local TextBox = Instance.new("TextBox")
        ScreenGui.Parent = game:GetService("CoreGui")
        TextBox.Parent = ScreenGui
        TextBox.Text = text
        TextBox:SelectAll()
        TextBox:Copy()
        ScreenGui:Destroy()
        return true
    end
end

-- Функция для показа уведомлений
local function showNotification(message)
    notificationOffset = notificationOffset + 45
    
    local notificationGui = Instance.new("ScreenGui")
    notificationGui.Name = "Notification"
    notificationGui.Parent = game:GetService("CoreGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 200, 0, 35)
    frame.Position = UDim2.new(0.5, -100, 0.6, notificationOffset)
    frame.BackgroundColor3 = GUI_COLORS.title
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 1, -10)
    label.Position = UDim2.new(0, 5, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = message
    label.TextColor3 = TEXT_COLOR
    label.TextTransparency = 0
    label.TextSize = 14
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    frame.Parent = notificationGui
    
    local notificationData = {
        gui = notificationGui,
        frame = frame,
        label = label,
        offset = notificationOffset
    }
    table.insert(activeNotifications, notificationData)
    
    frame.BackgroundTransparency = 1
    label.TextTransparency = 1
    
    local appearTween = TweenService:Create(frame, TweenInfo.new(0.3), {
        BackgroundTransparency = 0.3
    })
    
    local textAppearTween = TweenService:Create(label, TweenInfo.new(0.3), {
        TextTransparency = 0
    })
    
    appearTween:Play()
    textAppearTween:Play()
    
    wait(2)
    
    local textDisappearTween = TweenService:Create(label, TweenInfo.new(0.3), {
        TextTransparency = 1
    })
    textDisappearTween:Play()
    
    wait(0.2)
    
    local disappearTween = TweenService:Create(frame, TweenInfo.new(0.3), {
        BackgroundTransparency = 1
    })
    
    disappearTween:Play()
    
    disappearTween.Completed:Connect(function()
        notificationGui:Destroy()
        
        for i, notif in ipairs(activeNotifications) do
            if notif.gui == notificationGui then
                table.remove(activeNotifications, i)
                break
            end
        end
        
        for i, notif in ipairs(activeNotifications) do
            local newOffset = (i - 1) * 45
            local tween = TweenService:Create(notif.frame, TweenInfo.new(0.3), {
                Position = UDim2.new(0.5, -100, 0.6, newOffset)
            })
            tween:Play()
            notif.offset = newOffset
        end
        
        notificationOffset = #activeNotifications * 45
    end)
end

-- Функция для анимации нажатия кнопки
local function animateButtonClick(button)
    local originalSize = button.Size
    local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    
    local clickTween = TweenService:Create(button, tweenInfo, {
        Size = UDim2.new(originalSize.X.Scale * 0.95, originalSize.X.Offset * 0.95, originalSize.Y.Scale * 0.95, originalSize.Y.Offset * 0.95)
    })
    clickTween:Play()
    
    wait(0.1)
    
    local releaseTween = TweenService:Create(button, tweenInfo, {
        Size = originalSize
    })
    releaseTween:Play()
end

-- Функция для создания цветовой палитры как на csscolor.ru
local function createColorPicker(parent, currentColor, callback)
    local colorPickerGui = Instance.new("ScreenGui")
    colorPickerGui.Name = "ColorPicker"
    colorPickerGui.Parent = game:GetService("CoreGui")
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 300, 0, 350)
    mainFrame.Position = UDim2.new(0.5, -150, 0.5, -175)
    mainFrame.BackgroundColor3 = GUI_COLORS.columnBackground
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 0
    mainFrame.ZIndex = 100
    mainFrame.Parent = colorPickerGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = mainFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 35)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = GUI_COLORS.title
    title.BackgroundTransparency = 0.3
    title.Text = "Color Picker"
    title.TextColor3 = TEXT_COLOR
    title.TextSize = 16
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = title
    
    -- Основные цвета как на csscolor.ru
    local colorGroups = {
        {
            name = "Pink Colors",
            colors = {
                Color3.fromRGB(255, 182, 193), -- LightPink
                Color3.fromRGB(255, 105, 180), -- HotPink
                Color3.fromRGB(255, 20, 147),  -- DeepPink
                Color3.fromRGB(199, 21, 133),  -- MediumVioletRed
                Color3.fromRGB(219, 112, 147)  -- PaleVioletRed
            }
        },
        {
            name = "Red Colors",
            colors = {
                Color3.fromRGB(255, 0, 0),     -- Red
                Color3.fromRGB(178, 34, 34),   -- FireBrick
                Color3.fromRGB(139, 0, 0),     -- DarkRed
                Color3.fromRGB(255, 69, 0),    -- RedOrange
                Color3.fromRGB(205, 92, 92)    -- IndianRed
            }
        },
        {
            name = "Purple Colors",
            colors = {
                Color3.fromRGB(128, 0, 128),   -- Purple
                Color3.fromRGB(147, 112, 219), -- MediumPurple
                Color3.fromRGB(138, 43, 226),  -- BlueViolet
                Color3.fromRGB(75, 0, 130),    -- Indigo
                Color3.fromRGB(186, 85, 211)   -- MediumOrchid
            }
        },
        {
            name = "Blue Colors",
            colors = {
                Color3.fromRGB(0, 0, 255),     -- Blue
                Color3.fromRGB(30, 144, 255),  -- DodgerBlue
                Color3.fromRGB(0, 191, 255),   -- DeepSkyBlue
                Color3.fromRGB(65, 105, 225),  -- RoyalBlue
                Color3.fromRGB(135, 206, 250)  -- LightSkyBlue
            }
        },
        {
            name = "Green Colors",
            colors = {
                Color3.fromRGB(0, 128, 0),     -- Green
                Color3.fromRGB(50, 205, 50),   -- LimeGreen
                Color3.fromRGB(34, 139, 34),   -- ForestGreen
                Color3.fromRGB(144, 238, 144), -- LightGreen
                Color3.fromRGB(60, 179, 113)   -- MediumSeaGreen
            }
        },
        {
            name = "Yellow/Orange",
            colors = {
                Color3.fromRGB(255, 255, 0),   -- Yellow
                Color3.fromRGB(255, 165, 0),   -- Orange
                Color3.fromRGB(255, 215, 0),   -- Gold
                Color3.fromRGB(218, 165, 32),  -- GoldenRod
                Color3.fromRGB(210, 105, 30)   -- Chocolate
            }
        }
    }
    
    local yOffset = 45
    for _, group in ipairs(colorGroups) do
        local groupLabel = Instance.new("TextLabel")
        groupLabel.Size = UDim2.new(1, -20, 0, 20)
        groupLabel.Position = UDim2.new(0, 10, 0, yOffset)
        groupLabel.BackgroundTransparency = 1
        groupLabel.Text = group.name
        groupLabel.TextColor3 = TEXT_COLOR
        groupLabel.TextSize = 12
        groupLabel.Font = Enum.Font.Gotham
        groupLabel.TextXAlignment = Enum.TextXAlignment.Left
        groupLabel.Parent = mainFrame
        
        yOffset = yOffset + 25
        
        local colorRow = Instance.new("Frame")
        colorRow.Size = UDim2.new(1, -20, 0, 30)
        colorRow.Position = UDim2.new(0, 10, 0, yOffset)
        colorRow.BackgroundTransparency = 1
        colorRow.Parent = mainFrame
        
        for i, color in ipairs(group.colors) do
            local colorButton = Instance.new("TextButton")
            colorButton.Size = UDim2.new(0, 50, 0, 25)
            colorButton.Position = UDim2.new(0, (i-1) * 55, 0, 2)
            colorButton.BackgroundColor3 = color
            colorButton.BorderSizePixel = 1
            colorButton.BorderColor3 = Color3.fromRGB(255, 255, 255)
            colorButton.Text = ""
            colorButton.ZIndex = 101
            colorButton.Parent = colorRow
            
            local colorCorner = Instance.new("UICorner")
            colorCorner.CornerRadius = UDim.new(0, 4)
            colorCorner.Parent = colorButton
            
            colorButton.MouseButton1Click:Connect(function()
                callback(color)
                colorPickerGui:Destroy()
                showNotification("Color selected!")
            end)
        end
        
        yOffset = yOffset + 35
    end
    
    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(0, 100, 0, 30)
    closeButton.Position = UDim2.new(0.5, -50, 1, -40)
    closeButton.BackgroundColor3 = GUI_COLORS.title
    closeButton.Text = "Close"
    closeButton.TextColor3 = TEXT_COLOR
    closeButton.TextSize = 14
    closeButton.Font = Enum.Font.GothamBold
    closeButton.ZIndex = 101
    closeButton.Parent = mainFrame
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeButton
    
    closeButton.MouseButton1Click:Connect(function()
        colorPickerGui:Destroy()
    end)
    
    return colorPickerGui
end

-- Функция для воспроизведения звука колокольчика
local function playBellSound()
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://4590662766"
    sound.Volume = 0.3
    sound.Parent = SoundService
    sound:Play()
    
    sound.Ended:Connect(function()
        sound:Destroy()
    end)
end

-- Анимация появления/исчезновения
local function tweenPosition(object, targetPosition, duration, callback)
    local tweenInfo = TweenInfo.new(
        duration,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    
    local tween = TweenService:Create(object, tweenInfo, {Position = targetPosition})
    tween:Play()
    
    if callback then
        tween.Completed:Connect(callback)
    end
end

-- Функция для плавного изменения размера фрейма
local function tweenSize(frame, targetSize, duration, callback)
    local tweenInfo = TweenInfo.new(
        duration,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    
    local tween = TweenService:Create(frame, tweenInfo, {Size = targetSize})
    tween:Play()
    
    if callback then
        tween.Completed:Connect(callback)
    end
end

-- Функция для обновления цвета текста в зависимости от состояния
local function updateButtonTextColor(button, isEnabled)
    button.TextColor3 = isEnabled and GUI_COLORS.enabled or GUI_COLORS.disabled
end

-- ========================================
-- НОВЫЕ ВИЗУАЛЬНЫЕ ФУНКЦИИ
-- ========================================

-- Custom Sky функция
local function enableCustomSky()
    if isCustomSkyEnabled then return end
    
    -- Сохраняем оригинальное небо
    if not originalSkybox then
        originalSkybox = {}
        for _, sky in pairs(Lighting:GetChildren()) do
            if sky:IsA("Sky") then
                originalSkybox[sky] = true
            end
        end
    end
    
    -- Удаляем существующее небо
    for _, sky in pairs(Lighting:GetChildren()) do
        if sky:IsA("Sky") then
            sky:Destroy()
        end
    end
    
    -- Создаем кастомное небо
    local sky = Instance.new("Sky")
    sky.SkyboxBk = "rbxassetid://570557514"  -- Задняя текстура
    sky.SkyboxDn = "rbxassetid://570557551"  -- Нижняя текстура
    sky.SkyboxFt = "rbxassetid://570557524"  -- Передняя текстура
    sky.SkyboxLf = "rbxassetid://570557537"  -- Левая текстура
    sky.SkyboxRt = "rbxassetid://570557541"  -- Правая текстура
    sky.SkyboxUp = "rbxassetid://570557466"  -- Верхняя текстура
    sky.Parent = Lighting
    
    isCustomSkyEnabled = true
    showNotification("Custom Sky Enabled! 🌌")
end

local function disableCustomSky()
    if not isCustomSkyEnabled then return end
    
    -- Удаляем кастомное небо
    for _, sky in pairs(Lighting:GetChildren()) do
        if sky:IsA("Sky") then
            sky:Destroy()
        end
    end
    
    -- Восстанавливаем оригинальное небо (если возможно)
    if originalSkybox then
        -- В Roblox нельзя напрямую восстановить оригинальное небо,
        -- поэтому просто оставляем стандартное
    end
    
    isCustomSkyEnabled = false
    showNotification("Custom Sky Disabled!")
end

-- Custom Crosshair функция
local function createCustomCrosshair()
    if customCrosshairGui then
        customCrosshairGui:Destroy()
        customCrosshairGui = nil
    end
    
    if not crosshairSettings.enabled then return end
    
    customCrosshairGui = Instance.new("ScreenGui")
    customCrosshairGui.Name = "CustomCrosshair"
    customCrosshairGui.ResetOnSpawn = false
    customCrosshairGui.Parent = game:GetService("CoreGui")
    
    local center = Instance.new("Frame")
    center.Size = UDim2.new(0, crosshairSettings.thickness, 0, crosshairSettings.thickness)
    center.Position = UDim2.new(0.5, -crosshairSettings.thickness/2, 0.5, -crosshairSettings.thickness/2 - 0.01) -- Сдвиг вверх на 7.5 мм
    center.BackgroundColor3 = crosshairSettings.color
    center.BorderSizePixel = 0
    center.Parent = customCrosshairGui
    
    if crosshairSettings.type == "Cross" then
        -- Горизонтальная линия
        local horizontal = Instance.new("Frame")
        horizontal.Size = UDim2.new(0, crosshairSettings.size, 0, crosshairSettings.thickness)
        horizontal.Position = UDim2.new(0.5, -crosshairSettings.size/2, 0.5, -crosshairSettings.thickness/2 - 0.01) -- Сдвиг вверх
        horizontal.BackgroundColor3 = crosshairSettings.color
        horizontal.BorderSizePixel = 0
        horizontal.Parent = customCrosshairGui
        
        -- Вертикальная линия
        local vertical = Instance.new("Frame")
        vertical.Size = UDim2.new(0, crosshairSettings.thickness, 0, crosshairSettings.size)
        vertical.Position = UDim2.new(0.5, -crosshairSettings.thickness/2, 0.5, -crosshairSettings.size/2 - 0.01) -- Сдвиг вверх
        vertical.BackgroundColor3 = crosshairSettings.color
        vertical.BorderSizePixel = 0
        vertical.Parent = customCrosshairGui
        
        -- Обводка
        if crosshairSettings.outline then
            local outlineColor = Color3.new(
                1 - crosshairSettings.color.R,
                1 - crosshairSettings.color.G, 
                1 - crosshairSettings.color.B
            )
            
            -- Обводка для горизонтальной линии
            local horizontalOutline1 = Instance.new("Frame")
            horizontalOutline1.Size = UDim2.new(0, crosshairSettings.size + 2, 0, 1)
            horizontalOutline1.Position = UDim2.new(0.5, -(crosshairSettings.size + 2)/2, 0.5, -crosshairSettings.thickness/2 - 1 - 0.01)
            horizontalOutline1.BackgroundColor3 = outlineColor
            horizontalOutline1.BorderSizePixel = 0
            horizontalOutline1.ZIndex = -1
            horizontalOutline1.Parent = customCrosshairGui
            
            local horizontalOutline2 = Instance.new("Frame")
            horizontalOutline2.Size = UDim2.new(0, crosshairSettings.size + 2, 0, 1)
            horizontalOutline2.Position = UDim2.new(0.5, -(crosshairSettings.size + 2)/2, 0.5, crosshairSettings.thickness/2 - 0.01)
            horizontalOutline2.BackgroundColor3 = outlineColor
            horizontalOutline2.BorderSizePixel = 0
            horizontalOutline2.ZIndex = -1
            horizontalOutline2.Parent = customCrosshairGui
            
            -- Обводка для вертикальной линии
            local verticalOutline1 = Instance.new("Frame")
            verticalOutline1.Size = UDim2.new(0, 1, 0, crosshairSettings.size + 2)
            verticalOutline1.Position = UDim2.new(0.5, -crosshairSettings.thickness/2 - 1, 0.5, -(crosshairSettings.size + 2)/2 - 0.01)
            verticalOutline1.BackgroundColor3 = outlineColor
            verticalOutline1.BorderSizePixel = 0
            verticalOutline1.ZIndex = -1
            verticalOutline1.Parent = customCrosshairGui
            
            local verticalOutline2 = Instance.new("Frame")
            verticalOutline2.Size = UDim2.new(0, 1, 0, crosshairSettings.size + 2)
            verticalOutline2.Position = UDim2.new(0.5, crosshairSettings.thickness/2, 0.5, -(crosshairSettings.size + 2)/2 - 0.01)
            verticalOutline2.BackgroundColor3 = outlineColor
            verticalOutline2.BorderSizePixel = 0
            verticalOutline2.ZIndex = -1
            verticalOutline2.Parent = customCrosshairGui
        end
        
    elseif crosshairSettings.type == "Dot" then
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, crosshairSettings.size, 0, crosshairSettings.size)
        dot.Position = UDim2.new(0.5, -crosshairSettings.size/2, 0.5, -crosshairSettings.size/2 - 0.01) -- Сдвиг вверх
        dot.BackgroundColor3 = crosshairSettings.color
        dot.BorderSizePixel = 0
        
        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = dot
        
        dot.Parent = customCrosshairGui
        
    elseif crosshairSettings.type == "Circle" then
        local circle = Instance.new("ImageLabel")
        circle.Size = UDim2.new(0, crosshairSettings.size, 0, crosshairSettings.size)
        circle.Position = UDim2.new(0.5, -crosshairSettings.size/2, 0.5, -crosshairSettings.size/2 - 0.01) -- Сдвиг вверх
        circle.BackgroundTransparency = 1
        circle.Image = "rbxassetid://5533218378"
        circle.ImageColor3 = crosshairSettings.color
        circle.Parent = customCrosshairGui
    end
end

local function updateCustomCrosshair()
    if customCrosshairGui then
        customCrosshairGui:Destroy()
        customCrosshairGui = nil
    end
    
    if crosshairSettings.enabled then
        createCustomCrosshair()
        showNotification("Custom Crosshair Enabled! 🎯")
    else
        showNotification("Custom Crosshair Disabled!")
    end
end

-- Hit Marker функция
local function createHitMarker()
    if hitMarkerGui then
        hitMarkerGui:Destroy()
        hitMarkerGui = nil
    end
    
    if not hitMarkerSettings.enabled then return end
    
    hitMarkerGui = Instance.new("ScreenGui")
    hitMarkerGui.Name = "HitMarker"
    hitMarkerGui.ResetOnSpawn = false
    hitMarkerGui.Parent = game:GetService("CoreGui")
    
    local marker = Instance.new("Frame")
    marker.Size = UDim2.new(0, hitMarkerSettings.size, 0, hitMarkerSettings.size)
    marker.Position = UDim2.new(0.5, -hitMarkerSettings.size/2, 0.5, -hitMarkerSettings.size/2)
    marker.BackgroundTransparency = 1
    marker.Visible = false
    marker.Parent = hitMarkerGui
    
    -- Создаем крест для хитмаркера
    local line1 = Instance.new("Frame")
    line1.Size = UDim2.new(0, 2, 0, hitMarkerSettings.size/2)
    line1.Position = UDim2.new(0.5, -1, 0.5, -hitMarkerSettings.size/2)
    line1.BackgroundColor3 = hitMarkerSettings.color
    line1.BorderSizePixel = 0
    line1.Parent = marker
    
    local line2 = Instance.new("Frame")
    line2.Size = UDim2.new(0, 2, 0, hitMarkerSettings.size/2)
    line2.Position = UDim2.new(0.5, -1, 0.5, 0)
    line2.BackgroundColor3 = hitMarkerSettings.color
    line2.BorderSizePixel = 0
    line2.Parent = marker
    
    local line3 = Instance.new("Frame")
    line3.Size = UDim2.new(0, hitMarkerSettings.size/2, 0, 2)
    line3.Position = UDim2.new(0.5, -hitMarkerSettings.size/2, 0.5, -1)
    line3.BackgroundColor3 = hitMarkerSettings.color
    line3.BorderSizePixel = 0
    line3.Parent = marker
    
    local line4 = Instance.new("Frame")
    line4.Size = UDim2.new(0, hitMarkerSettings.size/2, 0, 2)
    line4.Position = UDim2.new(0.5, 0, 0.5, -1)
    line4.BackgroundColor3 = hitMarkerSettings.color
    line4.BorderSizePixel = 0
    line4.Parent = marker
    
    return marker
end

local function showHitMarker()
    if not hitMarkerSettings.enabled then return end
    
    local marker = createHitMarker()
    marker.Visible = true
    
    -- Анимация исчезания
    delay(hitMarkerSettings.duration, function()
        if marker then
            marker.Visible = false
        end
    end)
end

local function updateHitMarker()
    if hitMarkerSettings.enabled then
        showNotification("Hit Marker Enabled! 💥")
        -- Симуляция хитмаркера для демонстрации
        delay(1, function()
            showHitMarker()
        end)
    else
        if hitMarkerGui then
            hitMarkerGui:Destroy()
            hitMarkerGui = nil
        end
        showNotification("Hit Marker Disabled!")
    end
end

-- X-Ray функция
local function enableXRay()
    if isXRayEnabled then return end
    
    -- Делаем стены полупрозрачными
    for _, part in pairs(workspace:GetDescendants()) do
        if part:IsA("BasePart") and part.Name:lower():find("wall") or part.Name:lower():find("building") then
            part.LocalTransparencyModifier = 0.7
        end
    end
    
    isXRayEnabled = true
    showNotification("X-Ray Enabled! 👁️")
end

local function disableXRay()
    if not isXRayEnabled then return end
    
    -- Восстанавливаем прозрачность стен
    for _, part in pairs(workspace:GetDescendants()) do
        if part:IsA("BasePart") then
            part.LocalTransparencyModifier = 0
        end
    end
    
    isXRayEnabled = false
    showNotification("X-Ray Disabled!")
end

-- ========================================
-- ОСТАЛЬНЫЕ ФУНКЦИИ СКРИПТА
-- ========================================

-- RAGE функции прицеливания
local function calculateAngle(cameraPos, cameraLook, targetPos)
    local toTarget = (targetPos - cameraPos).Unit
    local dot = cameraLook:Dot(toTarget)
    return math.acos(math.clamp(dot, -1, 1))
end

local function findTargetNearCrosshair()
    if not player.Character then return nil end
    
    local bestTarget = nil
    local smallestAngle = MAX_ANGLE + 0.1
    local camera = workspace.CurrentCamera
    local cameraPos = camera.CFrame.Position
    local cameraLook = camera.CFrame.LookVector
    
    local playerPos = cameraPos
    if player.Character:FindFirstChild("HumanoidRootPart") then
        playerPos = player.Character.HumanoidRootPart.Position
    end
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character then
            local character = otherPlayer.Character
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            
            if humanoid and humanoid.Health > 0 then
                local head = character:FindFirstChild("Head")
                if head then
                    local distance = (head.Position - playerPos).Magnitude
                    if distance <= MAX_DISTANCE then
                        local angle = calculateAngle(cameraPos, cameraLook, head.Position)
                        
                        if angle <= MAX_ANGLE and angle < smallestAngle then
                            smallestAngle = angle
                            bestTarget = head
                        end
                    end
                end
            end
        end
    end
    
    return bestTarget
end

-- Tracers функция (длинная неоновая линия при нажатии ЛКМ)
local function createBulletTracer()
    if not aimbotSettings.tracers then return end
    
    local camera = workspace.CurrentCamera
    local mouse = player:GetMouse()
    
    -- Создаем луч от камеры до точки, куда смотрит мышь (на 3 пикселя ниже)
    local rayOrigin = camera.CFrame.Position
    local mouseHitPos = mouse.Hit.Position
    local adjustedHitPos = Vector3.new(mouseHitPos.X, mouseHitPos.Y - 0.03, mouseHitPos.Z) -- 3 пикселя ниже
    local rayDirection = (adjustedHitPos - rayOrigin).Unit * 1000
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {player.Character}
    raycastParams.IgnoreWater = true
    
    local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
    local endPosition = raycastResult and raycastResult.Position or (rayOrigin + rayDirection)
    
    -- Создаем неоновую линию
    local tracer = Instance.new("Part")
    tracer.Name = "BulletTracer"
    tracer.Anchored = true
    tracer.CanCollide = false
    tracer.Material = Enum.Material.Neon
    tracer.BrickColor = BrickColor.new("Hot pink")
    tracer.Transparency = 0.3
    
    -- Вычисляем длину и позицию линии
    local distance = (endPosition - rayOrigin).Magnitude
    tracer.Size = Vector3.new(0.1, 0.1, distance)
    tracer.CFrame = CFrame.lookAt(rayOrigin, endPosition) * CFrame.new(0, 0, -distance/2)
    
    tracer.Parent = workspace
    
    -- Исчезает через 1 секунду
    delay(1, function()
        for i = 1, 10 do
            if tracer then
                tracer.Transparency = tracer.Transparency + 0.1
                wait(0.1)
            end
        end
        if tracer then
            tracer:Destroy()
        end
    end)
    
    table.insert(bulletTracers, tracer)
end

local function startTracers()
    aimbotSettings.tracers = true
    
    -- Обработчик нажатия ЛКМ
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.UserInputType == Enum.UserInputType.MouseButton1 and aimbotSettings.tracers then
            createBulletTracer()
        end
    end)
    
    showNotification("Bullet Tracers Enabled!")
end

local function stopTracers()
    aimbotSettings.tracers = false
    
    -- Удаляем все трассеры
    for _, tracer in ipairs(bulletTracers) do
        if tracer then
            tracer:Destroy()
        end
    end
    bulletTracers = {}
    
    showNotification("Bullet Tracers Disabled!")
end

local function startAiming()
    if not isAimbotEnabled or not player.Character then 
        return 
    end
    
    isAiming = true
    
    local camera = workspace.CurrentCamera
    if camera then
        originalFOV = camera.FieldOfView
    end
    
    -- Normal Aimbot
    aimConnection = RunService.Heartbeat:Connect(function(delta)
        if not isAiming or not isAimbotEnabled or not player.Character then 
            if aimConnection then
                aimConnection:Disconnect()
            end
            return 
        end
        
        local targetHead = findTargetNearCrosshair()
        if targetHead then
            local camera = workspace.CurrentCamera
            camera.CFrame = CFrame.new(camera.CFrame.Position, targetHead.Position)
        end
    end)
end

local function stopAiming()
    isAiming = false
    
    if isFOVEnabled then
        updateCameraFOV()
    else
        restoreOriginalFOV()
    end
    
    if aimConnection then
        aimConnection:Disconnect()
        aimConnection = nil
    end
end

-- TriggerBot функция
local function startTriggerBot()
    if not player.Character then return end
    
    isTriggerBotEnabled = true
    
    triggerConnection = RunService.Heartbeat:Connect(function()
        if not isTriggerBotEnabled or not player.Character then
            if triggerConnection then
                triggerConnection:Disconnect()
                triggerConnection = nil
            end
            return
        end
        
        local camera = workspace.CurrentCamera
        if not camera then return end
        
        local mouse = player:GetMouse()
        local mouseTarget = mouse.Target
        
        if mouseTarget then
            local targetModel = mouseTarget:FindFirstAncestorOfClass("Model")
            if targetModel then
                local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
                if targetPlayer and targetPlayer ~= player then
                    local humanoid = targetModel:FindFirstChildOfClass("Humanoid")
                    if humanoid and humanoid.Health > 0 then
                        local distance = (targetModel:FindFirstChild("Head") or targetModel:FindFirstChild("HumanoidRootPart") or mouseTarget).Position - camera.CFrame.Position
                        if distance.Magnitude <= triggerSettings.maxDistance then
                            local raycastParams = RaycastParams.new()
                            raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
                            raycastParams.FilterDescendantsInstances = {player.Character, targetModel}
                            raycastParams.IgnoreWater = true
                            
                            local raycastResult = workspace:Raycast(
                                camera.CFrame.Position,
                                distance.Unit * distance.Magnitude,
                                raycastParams
                            )
                            
                            if not raycastResult then
                                mouse1click()
                                wait(triggerSettings.delay)
                            end
                        end
                    end
                end
            end
        end
    end)
    
    showNotification("TriggerBot Enabled!")
end

local function stopTriggerBot()
    isTriggerBotEnabled = false
    if triggerConnection then
        triggerConnection:Disconnect()
        triggerConnection = nil
    end
    showNotification("TriggerBot Disabled!")
end

-- SpinBot функция
local function startSpinBot()
    if not player.Character then return end
    
    local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    
    isSpinBotEnabled = true
    local spinSpeed = 50
    
    spinBotConnection = RunService.Heartbeat:Connect(function(delta)
        if not isSpinBotEnabled or not player.Character or not humanoidRootPart then
            if spinBotConnection then
                spinBotConnection:Disconnect()
                spinBotConnection = nil
            end
            return
        end
        
        humanoidRootPart.CFrame = humanoidRootPart.CFrame * CFrame.Angles(0, math.rad(spinSpeed * delta * 60), 0)
    end)
    
    showNotification("SpinBot Enabled!")
end

local function stopSpinBot()
    isSpinBotEnabled = false
    if spinBotConnection then
        spinBotConnection:Disconnect()
        spinBotConnection = nil
    end
    showNotification("SpinBot Disabled!")
end

-- Strafe функция с FastStop (скорость 27)
local function startStrafe()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    isStrafeEnabled = true
    
    if not humanoid:FindFirstChild("OriginalWalkSpeed") then
        local originalWalkSpeed = Instance.new("NumberValue")
        originalWalkSpeed.Name = "OriginalWalkSpeed"
        originalWalkSpeed.Value = humanoid.WalkSpeed
        originalWalkSpeed.Parent = humanoid
    end
    
    -- Установка скорости 27
    humanoid.WalkSpeed = 27
    
    -- Убираем замедление при смене направления
    strafeConnection = RunService.Heartbeat:Connect(function()
        if not isStrafeEnabled or not player.Character or not humanoid then
            if strafeConnection then
                strafeConnection:Disconnect()
                strafeConnection = nil
            end
            return
        end
        
        local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            local currentVelocity = rootPart.Velocity
            local moveDirection = humanoid.MoveDirection
            
            -- Убираем замедление при резкой смене направления
            if moveDirection.Magnitude > 0.1 then
                -- Сохраняем полную скорость при движении в любом направлении
                local newVelocity = moveDirection * humanoid.WalkSpeed
                rootPart.Velocity = Vector3.new(newVelocity.X, currentVelocity.Y, newVelocity.Z)
            elseif moveDirection.Magnitude < 0.1 and currentVelocity.Magnitude > 1 then
                -- Мгновенная остановка только когда нет направления движения
                rootPart.Velocity = Vector3.new(0, currentVelocity.Y, 0)
            end
        end
    end)
    
    showNotification("Strafe Enabled! Speed 27 + No Slowdown [X]")
end

local function stopStrafe()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    isStrafeEnabled = false
    
    local originalWalkSpeed = humanoid:FindFirstChild("OriginalWalkSpeed")
    if originalWalkSpeed then
        humanoid.WalkSpeed = originalWalkSpeed.Value
    end
    
    if strafeConnection then
        strafeConnection:Disconnect()
        strafeConnection = nil
    end
    
    showNotification("Strafe Disabled! Speed restored")
end

-- SpeedHack функция (скорость 22)
local function startSpeedHack()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    isSpeedHackEnabled = true
    
    if not humanoid:FindFirstChild("OriginalWalkSpeed") then
        local originalWalkSpeed = Instance.new("NumberValue")
        originalWalkSpeed.Name = "OriginalWalkSpeed"
        originalWalkSpeed.Value = humanoid.WalkSpeed
        originalWalkSpeed.Parent = humanoid
    end
    
    -- Установка скорости 22
    humanoid.WalkSpeed = 22
    
    showNotification("SpeedHack Enabled! Speed 22 [H]")
end

local function stopSpeedHack()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    isSpeedHackEnabled = false
    
    local originalWalkSpeed = humanoid:FindFirstChild("OriginalWalkSpeed")
    if originalWalkSpeed then
        humanoid.WalkSpeed = originalWalkSpeed.Value
    end
    
    showNotification("SpeedHack Disabled! Speed restored")
end

-- BunnyHop функция
local function startBunnyHop()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    isBunnyHopEnabled = true
    
    -- Сохраняем оригинальную скорость
    if not humanoid:FindFirstChild("OriginalWalkSpeed") then
        local originalWalkSpeed = Instance.new("NumberValue")
        originalWalkSpeed.Name = "OriginalWalkSpeed"
        originalWalkSpeed.Value = humanoid.WalkSpeed
        originalWalkSpeed.Parent = humanoid
    end
    
    -- Сбрасываем счетчик прыжков
    bunnyHopSettings.jumpCount = 0
    bunnyHopSettings.currentSpeed = 16
    
    bunnyHopConnection = RunService.Heartbeat:Connect(function()
        if not isBunnyHopEnabled or not player.Character or not humanoid then
            if bunnyHopConnection then
                bunnyHopConnection:Disconnect()
                bunnyHopConnection = nil
            end
            return
        end
        
        -- Проверяем, зажат ли пробел
        local spacePressed = UserInputService:IsKeyDown(Enum.KeyCode.Space)
        
        if spacePressed and humanoid:GetState() == Enum.HumanoidStateType.Running then
            -- Прыжок
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            
            -- Увеличиваем скорость после прыжка
            if bunnyHopSettings.jumpCount < 10 then
                bunnyHopSettings.jumpCount = bunnyHopSettings.jumpCount + 1
                bunnyHopSettings.currentSpeed = math.min(
                    bunnyHopSettings.currentSpeed + bunnyHopSettings.speedIncrement,
                    bunnyHopSettings.maxSpeed
                )
            end
            
            -- Устанавливаем текущую скорость
            humanoid.WalkSpeed = bunnyHopSettings.currentSpeed
            
            -- Небольшая задержка между прыжками
            wait(0.2)
        end
    end)
    
    showNotification("BunnyHop Enabled! Hold Space to bunny hop")
end

local function stopBunnyHop()
    if not player.Character then return end
    
    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    
    isBunnyHopEnabled = false
    
    -- Восстанавливаем оригинальную скорость
    local originalWalkSpeed = humanoid:FindFirstChild("OriginalWalkSpeed")
    if originalWalkSpeed then
        humanoid.WalkSpeed = originalWalkSpeed.Value
    end
    
    if bunnyHopConnection then
        bunnyHopConnection:Disconnect()
        bunnyHopConnection = nil
    end
    
    showNotification("BunnyHop Disabled!")
end

-- Jump Circles функция (круги в стороны при прыжке)
local function createJumpCircle(position)
    if not isJumpCirclesEnabled then return end
    
    -- Создаем круг в случайном направлении от игрока
    local angle = math.random() * 2 * math.pi
    local distance = math.random(5, 15) -- Расстояние от игрока
    local circlePos = position + Vector3.new(
        math.cos(angle) * distance,
        0, -- На уровне земли
        math.sin(angle) * distance
    )
    
    local circle = Instance.new("Part")
    circle.Name = "JumpCircle"
    circle.Size = Vector3.new(0.1, 0.1, 0.1)
    circle.Position = circlePos
    circle.Anchored = true
    circle.CanCollide = false
    circle.Material = Enum.Material.Neon
    circle.BrickColor = BrickColor.new("Hot pink")
    circle.Shape = Enum.PartType.Cylinder
    circle.Parent = workspace
    
    -- Поворачиваем цилиндр горизонтально
    circle.Orientation = Vector3.new(0, 0, 90)
    
    local mesh = Instance.new("CylinderMesh")
    mesh.Parent = circle
    
    -- Анимация появления и исчезания
    local targetSize = 3
    local growthTime = 0.3
    local fadeTime = 0.7
    
    -- Плавное увеличение
    for i = 1, 10 do
        circle.Size = Vector3.new(0.1, targetSize * (i/10), targetSize * (i/10))
        circle.Transparency = 0.7 - (0.5 * (i/10))
        wait(growthTime/10)
    end
    
    -- Плавное исчезание
    for i = 1, 10 do
        circle.Transparency = 0.2 + (0.8 * (i/10))
        wait(fadeTime/10)
    end
    
    circle:Destroy()
    
    table.insert(jumpCircles, circle)
end

local function startJumpCircles()
    isJumpCirclesEnabled = true
    
    jumpCirclesConnection = RunService.Heartbeat:Connect(function()
        if not isJumpCirclesEnabled or not player.Character then
            return
        end
        
        local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
        local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
        
        if humanoid and rootPart then
            -- Проверяем, начался ли прыжок
            if humanoid:GetState() == Enum.HumanoidStateType.Jumping then
                -- Создаем несколько кругов в разных направлениях
                for i = 1, 3 do
                    createJumpCircle(rootPart.Position)
                end
                wait(0.5) -- Задержка между группами кругов
            end
        end
    end)
    
    showNotification("Jump Circles Enabled! (Side circles)")
end

local function stopJumpCircles()
    isJumpCirclesEnabled = false
    
    -- Удаляем все круги
    for _, circle in ipairs(jumpCircles) do
        if circle then
            circle:Destroy()
        end
    end
    jumpCircles = {}
    
    if jumpCirclesConnection then
        jumpCirclesConnection:Disconnect()
        jumpCirclesConnection = nil
    end
    
    showNotification("Jump Circles Disabled!")
end

-- Ping Display функция
local function createPingDisplay()
    if pingDisplay then
        pingDisplay:Destroy()
        pingDisplay = nil
    end
    
    local pingGui = Instance.new("ScreenGui")
    pingGui.Name = "PingDisplay"
    pingGui.ResetOnSpawn = false
    pingGui.Parent = game:GetService("CoreGui")
    
    local pingFrame = Instance.new("Frame")
    pingFrame.Size = UDim2.new(0, 100, 0, 30)
    pingFrame.Position = UDim2.new(0, 10, 0, 50)
    pingFrame.BackgroundColor3 = GUI_COLORS.mainBackground
    pingFrame.BackgroundTransparency = 0.3
    pingFrame.BorderSizePixel = 0
    pingFrame.Parent = pingGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = pingFrame
    
    local pingLabel = Instance.new("TextLabel")
    pingLabel.Size = UDim2.new(1, -10, 1, -10)
    pingLabel.Position = UDim2.new(0, 5, 0, 5)
    pingLabel.BackgroundTransparency = 1
    pingLabel.Text = "Ping: 0ms"
    pingLabel.TextColor3 = TEXT_COLOR
    pingLabel.TextSize = 14
    pingLabel.Font = Enum.Font.Gotham
    pingLabel.Parent = pingFrame
    
    -- Делаем фрейм перетаскиваемым
    local dragging = false
    local dragInput, dragStart, startPos
    
    pingFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = pingFrame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    pingFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            pingFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    -- Обновление пинга
    local pingConnection
    pingConnection = RunService.Heartbeat:Connect(function()
        if not isPingDisplayEnabled then
            pingConnection:Disconnect()
            pingGui:Destroy()
            return
        end
        
        -- Симуляция пинга (в реальном скрипте нужно получать реальный пинг)
        local simulatedPing = math.random(20, 60)
        pingLabel.Text = "Ping: " .. simulatedPing .. "ms"
    end)
    
    pingDisplay = pingGui
    showNotification("Ping Display Enabled! Drag to move")
end

-- FPS Display функция
local function createFPSDisplay()
    if fpsDisplay then
        fpsDisplay:Destroy()
        fpsDisplay = nil
    end
    
    local fpsGui = Instance.new("ScreenGui")
    fpsGui.Name = "FPSDisplay"
    fpsGui.ResetOnSpawn = false
    fpsGui.Parent = game:GetService("CoreGui")
    
    local fpsFrame = Instance.new("Frame")
    fpsFrame.Size = UDim2.new(0, 100, 0, 30)
    fpsFrame.Position = UDim2.new(0, 10, 0, 90)
    fpsFrame.BackgroundColor3 = GUI_COLORS.mainBackground
    fpsFrame.BackgroundTransparency = 0.3
    fpsFrame.BorderSizePixel = 0
    fpsFrame.Parent = fpsGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = fpsFrame
    
    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(1, -10, 1, -10)
    fpsLabel.Position = UDim2.new(0, 5, 0, 5)
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.Text = "FPS: 0"
    fpsLabel.TextColor3 = TEXT_COLOR
    fpsLabel.TextSize = 14
    fpsLabel.Font = Enum.Font.Gotham
    fpsLabel.Parent = fpsFrame
    
    -- Делаем фрейм перетаскиваемым
    local dragging = false
    local dragInput, dragStart, startPos
    
    fpsFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = fpsFrame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    fpsFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            fpsFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    -- Обновление FPS
    local fpsConnection
    local lastTime = tick()
    local frameCount = 0
    
    fpsConnection = RunService.Heartbeat:Connect(function()
        if not isFPSDisplayEnabled then
            fpsConnection:Disconnect()
            fpsGui:Destroy()
            return
        end
        
        frameCount = frameCount + 1
        local currentTime = tick()
        
        if currentTime - lastTime >= 1 then
            local fps = math.floor(frameCount / (currentTime - lastTime))
            fpsLabel.Text = "FPS: " .. fps
            frameCount = 0
            lastTime = currentTime
        end
    end)
    
    fpsDisplay = fpsGui
    showNotification("FPS Display Enabled! Drag to move")
end

-- Функция для обновления FOV
local function updateFOV()
    if isFOVEnabled then
        local camera = workspace.CurrentCamera
        if camera then
            camera.FieldOfView = currentFOV
        end
        showNotification("FOV Enabled: " .. currentFOV)
    else
        restoreOriginalFOV()
        showNotification("FOV Disabled")
    end
end

-- Функция для сохранения оригинального FOV
local function saveOriginalFOV()
    local camera = workspace.CurrentCamera
    if camera then
        originalFOV = camera.FieldOfView
    end
end

-- Функция для восстановления оригинального FOV
local function restoreOriginalFOV()
    local camera = workspace.CurrentCamera
    if camera then
        camera.FieldOfView = originalFOV
    end
end

-- Функция для обновления FOV камеры
local function updateCameraFOV()
    if not isFOVEnabled then return end
    
    local camera = workspace.CurrentCamera
    if camera then
        camera.FieldOfView = currentFOV
    end
end

-- Player Glow функция
local function createPlayerGlow(character)
    if not character or not character.Parent or not isPlayerGlowEnabled then return end
    
    if playerGlows[character] then
        playerGlows[character]:Destroy()
        playerGlows[character] = nil
    end
    
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    
    local glow = Instance.new("PointLight")
    glow.Name = "PlayerGlow"
    glow.Color = glowSettings.color
    glow.Brightness = 1.5
    glow.Range = glowSettings.range
    glow.Shadows = false
    glow.Parent = humanoidRootPart
    
    playerGlows[character] = glow
end

local function removePlayerGlow(character)
    if playerGlows[character] then
        playerGlows[character]:Destroy()
        playerGlows[character] = nil
    end
end

local function updatePlayerGlow(character)
    if playerGlows[character] then
        playerGlows[character].Color = glowSettings.color
        playerGlows[character].Range = glowSettings.range
    end
end

local function updatePlayerGlows()
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer.Character then
            createPlayerGlow(otherPlayer.Character)
        end
    end
    if player.Character then
        createPlayerGlow(player.Character)
    end
end

local function togglePlayerGlows()
    if isPlayerGlowEnabled then
        updatePlayerGlows()
        showNotification("Player Glow Enabled! [G]")
    else
        for character, _ in pairs(playerGlows) do
            removePlayerGlow(character)
        end
        playerGlows = {}
        showNotification("Player Glow Disabled!")
    end
end

-- Chams система с Forcefield
local function applyForcefieldMaterial(character)
    if not character or not character.Parent then return end
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Material = Enum.Material.ForceField
            part.Transparency = 0.3
            part.Color = GUI_COLORS.title
        end
    end
end

local function removeForcefieldMaterial(character)
    if not character then return end
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Material = Enum.Material.Plastic
            part.Transparency = 0
            part.Color = Color3.fromRGB(255, 255, 255)
        end
    end
end

local function createNameLabel(player, character)
    if nameLabels[player] then
        if nameLabels[player].connection then
            nameLabels[player].connection:Disconnect()
        end
        nameLabels[player].gui:Destroy()
        nameLabels[player] = nil
    end
    
    local nameGui = Instance.new("ScreenGui")
    nameGui.Name = "NameLabel_" .. player.Name
    nameGui.ResetOnSpawn = false
    nameGui.Parent = game:GetService("CoreGui")
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 200, 0, 20)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 14
    label.Font = Enum.Font.GothamBold
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextStrokeTransparency = 0
    label.Visible = false
    label.ZIndex = 10
    label.Parent = nameGui
    
    nameLabels[player] = {gui = nameGui, label = label}
    
    local function updateNameLabel()
        if not chamsSettings.showNames or not character or not character.Parent then 
            label.Visible = false
            return 
        end
        
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        local head = character:FindFirstChild("Head")
        
        if not humanoidRootPart or not head then 
            label.Visible = false
            return 
        end
        
        local camera = workspace.CurrentCamera
        if not camera then return end
        
        local headPosition = head.Position + Vector3.new(0, 2, 0)
        local screenPoint, onScreen = camera:WorldToViewportPoint(headPosition)
        
        if onScreen then
            label.Position = UDim2.new(0, screenPoint.X - 100, 0, screenPoint.Y - 50)
            label.Visible = true
        else
            label.Visible = false
        end
    end
    
    local connection = RunService.RenderStepped:Connect(updateNameLabel)
    nameLabels[player].connection = connection
end

local function createDistanceLabel(player, character)
    if distanceLabels[player] then
        if distanceLabels[player].connection then
            distanceLabels[player].connection:Disconnect()
        end
        distanceLabels[player].gui:Destroy()
        distanceLabels[player] = nil
    end
    
    local distanceGui = Instance.new("ScreenGui")
    distanceGui.Name = "DistanceLabel_" .. player.Name
    distanceGui.ResetOnSpawn = false
    distanceGui.Parent = game:GetService("CoreGui")
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, 200, 0, 20)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = "0m"
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextStrokeTransparency = 0
    label.Visible = false
    label.ZIndex = 10
    label.Parent = distanceGui
    
    distanceLabels[player] = {gui = distanceGui, label = label}
    
    local function updateDistanceLabel()
        if not chamsSettings.showDistance or not character or not character.Parent then 
            label.Visible = false
            return 
        end
        
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        local head = character:FindFirstChild("Head")
        
        if not humanoidRootPart or not head then 
            label.Visible = false
            return 
        end
        
        local camera = workspace.CurrentCamera
        if not camera then return end
        
        local headPosition = head.Position + Vector3.new(0, 1.5, 0)
        local screenPoint, onScreen = camera:WorldToViewportPoint(headPosition)
        
        if onScreen then
            local distance = (humanoidRootPart.Position - camera.CFrame.Position).Magnitude
            label.Text = math.floor(distance) .. "m"
            label.Position = UDim2.new(0, screenPoint.X - 100, 0, screenPoint.Y - 30)
            label.Visible = true
        else
            label.Visible = false
        end
    end
    
    local connection = RunService.RenderStepped:Connect(updateDistanceLabel)
    distanceLabels[player].connection = connection
end

local function removeNameLabel(player)
    if nameLabels[player] then
        if nameLabels[player].connection then
            nameLabels[player].connection:Disconnect()
        end
        nameLabels[player].gui:Destroy()
        nameLabels[player] = nil
    end
end

local function removeDistanceLabel(player)
    if distanceLabels[player] then
        if distanceLabels[player].connection then
            distanceLabels[player].connection:Disconnect()
        end
        distanceLabels[player].gui:Destroy()
        distanceLabels[player] = nil
    end
end

local function applyChams(character, playerObj)
    if not character or not character.Parent or not isChamsEnabled then return end
    
    if chamsInstances[character] then
        for _, instance in pairs(chamsInstances[character]) do
            if instance then
                instance:Destroy()
            end
        end
    end
    
    chamsInstances[character] = {}
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "NeonChams"
    highlight.Parent = character
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    
    highlight.FillColor = chamsSettings.fillColor
    highlight.FillTransparency = chamsSettings.fillTransparency
    highlight.OutlineColor = chamsSettings.outlineColor
    highlight.OutlineTransparency = chamsSettings.outlineTransparency
    highlight.Enabled = true
    
    table.insert(chamsInstances[character], highlight)
    
    -- Применяем Forcefield материал если включено
    if chamsSettings.forcefield then
        applyForcefieldMaterial(character)
    end
    
    if playerObj and playerObj ~= player then
        if chamsSettings.showNames then
            createNameLabel(playerObj, character)
        end
        if chamsSettings.showDistance then
            createDistanceLabel(playerObj, character)
        end
    end
end

local function removeChams(character, playerObj)
    if chamsInstances[character] then
        for _, instance in pairs(chamsInstances[character]) do
            if instance then
                instance:Destroy()
            end
        end
        chamsInstances[character] = nil
    end
    
    -- Убираем Forcefield материал
    removeForcefieldMaterial(character)
    
    if playerObj then
        removeNameLabel(playerObj)
        removeDistanceLabel(playerObj)
    end
end

local function updateChams()
    if isChamsEnabled then
        for _, otherPlayer in pairs(Players:GetPlayers()) do
            if otherPlayer ~= player and otherPlayer.Character then
                applyChams(otherPlayer.Character, otherPlayer)
            end
        end
    else
        for character, _ in pairs(chamsInstances) do
            removeChams(character)
        end
        chamsInstances = {}
        
        for playerObj, _ in pairs(nameLabels) do
            removeNameLabel(playerObj)
        end
        nameLabels = {}
        
        for playerObj, _ in pairs(distanceLabels) do
            removeDistanceLabel(playerObj)
        end
        distanceLabels = {}
    end
end

local function updateNameAndDistanceLabels()
    for playerObj, data in pairs(nameLabels) do
        if playerObj.Character then
            removeNameLabel(playerObj)
            if chamsSettings.showNames then
                createNameLabel(playerObj, playerObj.Character)
            end
        end
    end
    
    for playerObj, data in pairs(distanceLabels) do
        if playerObj.Character then
            removeDistanceLabel(playerObj)
            if chamsSettings.showDistance then
                createDistanceLabel(playerObj, playerObj.Character)
            end
        end
    end
end

-- Функция для применения ночных настроек
local function applyNightSettings()
    if not Lighting:FindFirstChild("OriginalSettings") then
        local original = Instance.new("Folder")
        original.Name = "OriginalSettings"
        original.Parent = Lighting
        
        local time = Instance.new("NumberValue")
        time.Name = "TimeOfDay"
        time.Value = Lighting.TimeOfDay
        time.Parent = original
        
        local brightness = Instance.new("NumberValue")
        brightness.Name = "Brightness"
        brightness.Value = Lighting.Brightness
        brightness.Parent = original
        
        local ambient = Instance.new("Color3Value")
        ambient.Name = "Ambient"
        ambient.Value = Lighting.Ambient
        ambient.Parent = original
        
        local outdoorAmbient = Instance.new("Color3Value")
        outdoorAmbient.Name = "OutdoorAmbient"
        outdoorAmbient.Value = Lighting.OutdoorAmbient
        outdoorAmbient.Parent = original
    end
    
    Lighting.TimeOfDay = "00:00:00"
    Lighting.Brightness = 0.1
    Lighting.Ambient = Color3.fromRGB(50, 50, 70)
    Lighting.OutdoorAmbient = Color3.fromRGB(50, 50, 70)
end

-- Функция для удаления анимаций
local function removeAnimations()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("AnimationController") or obj:IsA("Animator") then
            obj:Destroy()
        end
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player.Character then
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Running, false)
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
                humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
            end
        end
    end
end

-- Функция для создания FOV круга
local function createFOVCircle()
    if fovCircle then
        fovCircle:Destroy()
    end
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FOVCircle"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = game:GetService("CoreGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 100, 0, 100)
    frame.Position = UDim2.new(0.5, -50, 0.5, -50)
    frame.BackgroundTransparency = 1
    frame.Visible = true
    frame.Parent = screenGui
    
    local circle = Instance.new("ImageLabel")
    circle.Size = UDim2.new(1, 0, 1, 0)
    circle.BackgroundTransparency = 1
    circle.Image = "rbxassetid://5533218378"
    circle.ImageColor3 = GUI_COLORS.title
    circle.ImageTransparency = 0.4
    circle.Parent = frame
    
    fovCircle = frame
end

-- Функция для создания настроек функции
local function createFunctionSettings(parentFrame, functionName, yOffset, height)
    local settingsFrame = Instance.new("Frame")
    settingsFrame.Name = functionName .. "Settings"
    settingsFrame.Size = UDim2.new(1, -20, 0, 0)
    settingsFrame.Position = UDim2.new(0, 10, 0, yOffset)
    settingsFrame.BackgroundColor3 = GUI_COLORS.mainBackground
    settingsFrame.BackgroundTransparency = 0.5
    settingsFrame.BorderSizePixel = 0
    settingsFrame.Visible = false
    settingsFrame.ClipsDescendants = true
    settingsFrame.Parent = parentFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = settingsFrame
    
    settingsFrames[functionName] = {
        frame = settingsFrame,
        height = height or 120
    }
    return settingsFrame
end

-- Функция для пересчета позиций фреймов
local function updateFramePositions(parentFrame)
    local baseY = 45
    local currentY = baseY
    
    for _, child in pairs(parentFrame:GetChildren()) do
        if child:IsA("TextButton") and child.Name ~= "TitleLabel" then
            child.Position = UDim2.new(0, 10, 0, currentY)
            currentY = currentY + child.Size.Y.Offset + 5
            
            local settingsKey = child.Name
            if settingsFrames[settingsKey] and settingsFrames[settingsKey].frame.Visible then
                settingsFrames[settingsKey].frame.Position = UDim2.new(0, 10, 0, currentY)
                currentY = currentY + settingsFrames[settingsKey].height + 5
            end
        end
    end
    
    parentFrame.Size = UDim2.new(0, 280, 0, currentY + 10)
end

-- Функция для переключения настроек функции
local function toggleFunctionSettings(functionName, parentFrame)
    local settingsData = settingsFrames[functionName]
    if not settingsData then return end
    
    local settingsFrame = settingsData.frame
    local isOpening = not settingsFrame.Visible
    
    for name, data in pairs(settingsFrames) do
        if name ~= functionName and data.frame.Visible and data.frame.Parent == parentFrame then
            tweenSize(data.frame, UDim2.new(1, -20, 0, 0), 0.2, function()
                data.frame.Visible = false
                updateFramePositions(parentFrame)
            end)
        end
    end
    
    if isOpening then
        settingsFrame.Visible = true
        tweenSize(settingsFrame, UDim2.new(1, -20, 0, settingsData.height), 0.2, function()
            updateFramePositions(parentFrame)
        end)
    else
        tweenSize(settingsFrame, UDim2.new(1, -20, 0, 0), 0.2, function()
            settingsFrame.Visible = false
            updateFramePositions(parentFrame)
        end)
    end
end

-- Обработчики для игроков
local function setupPlayerHandlers()
    local function onPlayerAdded(otherPlayer)
        otherPlayer.CharacterAdded:Connect(function(character)
            wait(1)
            
            if isChamsEnabled then
                applyChams(character, otherPlayer)
            end
            
            if isPlayerGlowEnabled then
                createPlayerGlow(character)
            end
        end)
        
        otherPlayer.CharacterRemoving:Connect(function(character)
            removeChams(character, otherPlayer)
            removePlayerGlow(character)
        end)
        
        if otherPlayer.Character then
            wait(1)
            if isChamsEnabled then
                applyChams(otherPlayer.Character, otherPlayer)
            end
            if isPlayerGlowEnabled then
                createPlayerGlow(otherPlayer.Character)
            end
        end
    end

    player.CharacterAdded:Connect(function(character)
        wait(1)
        if isPlayerGlowEnabled then
            createPlayerGlow(character)
        end
    end)

    player.CharacterRemoving:Connect(function(character)
        removePlayerGlow(character)
    end)

    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            onPlayerAdded(otherPlayer)
        else
            if player.Character then
                wait(1)
                if isPlayerGlowEnabled then
                    createPlayerGlow(player.Character)
                end
            end
        end
    end

    Players.PlayerAdded:Connect(onPlayerAdded)
    
    Players.PlayerRemoving:Connect(function(leftPlayer)
        if leftPlayer.Character then
            removeChams(leftPlayer.Character, leftPlayer)
            removePlayerGlow(leftPlayer.Character)
        end
        removeNameLabel(leftPlayer)
        removeDistanceLabel(leftPlayer)
    end)
end

-- Глобальные обработчики ввода
local function setupGlobalInputHandlers()
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.RightShift then
            isGUIVisible = not isGUIVisible
            if guiElements and guiElements.mainPanel then
                guiElements.mainPanel.Visible = isGUIVisible
                showNotification("GUI " .. (isGUIVisible and "Enabled!" or "Disabled!"))
            end
        end
        
        if input.KeyCode == Enum.KeyCode.RightControl then
            isAimbotEnabled = not isAimbotEnabled
            if guiElements and guiElements.aimbotButton then
                updateButtonTextColor(guiElements.aimbotButton, isAimbotEnabled)
            end
            showNotification("RAGE Aimbot " .. (isAimbotEnabled and "Enabled!" or "Disabled!"))
        end
        
        if input.KeyCode == Enum.KeyCode.B then
            isChamsEnabled = not isChamsEnabled
            if guiElements and guiElements.chamsButton then
                updateButtonTextColor(guiElements.chamsButton, isChamsEnabled)
            end
            updateChams()
            showNotification("Chams " .. (isChamsEnabled and "Enabled!" or "Disabled!"))
        end
        
        if input.KeyCode == Enum.KeyCode.G then
            isPlayerGlowEnabled = not isPlayerGlowEnabled
            if guiElements and guiElements.glowButton then
                updateButtonTextColor(guiElements.glowButton, isPlayerGlowEnabled)
            end
            togglePlayerGlows()
        end
        
        if input.KeyCode == Enum.KeyCode.X then
            if isStrafeEnabled then
                stopStrafe()
            else
                startStrafe()
            end
            if guiElements and guiElements.strafeButton then
                updateButtonTextColor(guiElements.strafeButton, isStrafeEnabled)
            end
        end
        
        if input.KeyCode == Enum.KeyCode.H then
            if isSpeedHackEnabled then
                stopSpeedHack()
            else
                startSpeedHack()
            end
            if guiElements and guiElements.speedHackButton then
                updateButtonTextColor(guiElements.speedHackButton, isSpeedHackEnabled)
            end
        end
        
        if input.UserInputType == AIM_KEY and isAimbotEnabled then
            startAiming()
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == AIM_KEY then
            stopAiming()
        end
    end)
end

-- Функция для создания эффекта свечения курсора
local function createCursorGlowEffect(welcomeScreen)
    local cursorGui = Instance.new("ScreenGui")
    cursorGui.Name = "CursorGlow"
    cursorGui.ResetOnSpawn = false
    cursorGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    cursorGui.Parent = welcomeScreen
    
    -- Основное свечение курсора
    local glowFrame = Instance.new("Frame")
    glowFrame.Size = UDim2.new(0, 120, 0, 120)
    glowFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    glowFrame.BackgroundTransparency = 1
    glowFrame.ZIndex = 10
    glowFrame.Parent = cursorGui
    
    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(1, 0)
    glowCorner.Parent = glowFrame
    
    -- Внешнее свечение
    local outerGlow = Instance.new("ImageLabel")
    outerGlow.Size = UDim2.new(1, 0, 1, 0)
    outerGlow.BackgroundTransparency = 1
    outerGlow.Image = "rbxassetid://5533218378"
    outerGlow.ImageColor3 = Color3.fromRGB(255, 105, 180)
    outerGlow.ImageTransparency = 0.7
    outerGlow.ScaleType = Enum.ScaleType.Slice
    outerGlow.SliceCenter = Rect.new(100, 100, 100, 100)
    outerGlow.Parent = glowFrame
    
    -- Внутреннее свечение
    local innerGlow = Instance.new("ImageLabel")
    innerGlow.Size = UDim2.new(0.6, 0, 0.6, 0)
    innerGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    innerGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
    innerGlow.BackgroundTransparency = 1
    innerGlow.Image = "rbxassetid://5533218378"
    innerGlow.ImageColor3 = Color3.fromRGB(255, 20, 147)
    innerGlow.ImageTransparency = 0.5
    innerGlow.Parent = glowFrame
    
    -- Анимация пульсации
    local pulseConnection
    pulseConnection = RunService.Heartbeat:Connect(function()
        local mouse = game:GetService("Players").LocalPlayer:GetMouse()
        glowFrame.Position = UDim2.new(0, mouse.X, 0, mouse.Y)
        
        -- Пульсация свечения
        local time = tick()
        local pulse = math.sin(time * 3) * 0.1 + 0.9
        outerGlow.ImageTransparency = 0.7 + (pulse * 0.2)
        innerGlow.ImageTransparency = 0.5 + (pulse * 0.3)
    end)
    
    return cursorGui, pulseConnection
end

-- Функция для создания вращающихся элементов (уменьшена скорость)
local function createRotatingElements(parent)
    local rotatingContainer = Instance.new("Frame")
    rotatingContainer.Size = UDim2.new(1, 0, 1, 0)
    rotatingContainer.BackgroundTransparency = 1
    rotatingContainer.Parent = parent
    
    -- Создаем несколько вращающихся кругов
    local circles = {}
    local circleCount = 3
    
    for i = 1, circleCount do
        local circleFrame = Instance.new("Frame")
        circleFrame.Size = UDim2.new(0, 80 + i * 40, 0, 80 + i * 40)
        circleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        circleFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        circleFrame.BackgroundTransparency = 1
        circleFrame.Parent = rotatingContainer
        
        local elements = {}
        local elementCount = 8
        
        for j = 1, elementCount do
            local element = Instance.new("Frame")
            element.Size = UDim2.new(0, 12, 0, 12)
            element.AnchorPoint = Vector2.new(0.5, 0.5)
            element.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
            element.BackgroundTransparency = 0.7
            element.BorderSizePixel = 0
            element.Parent = circleFrame
            
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = element
            
            table.insert(elements, {
                frame = element,
                angle = (j - 1) * (360 / elementCount),
                radius = 35 + i * 20,
                speed = 0.2 + i * 0.15 -- Уменьшена скорость вращения
            })
        end
        
        table.insert(circles, elements)
    end
    
    -- Анимация вращения
    local rotationConnection
    rotationConnection = RunService.Heartbeat:Connect(function()
        for _, circle in ipairs(circles) do
            for _, element in ipairs(circle) do
                element.angle = element.angle + element.speed
                if element.angle >= 360 then
                    element.angle = element.angle - 360
                end
                
                local rad = math.rad(element.angle)
                local x = math.cos(rad) * element.radius
                local y = math.sin(rad) * element.radius
                
                element.frame.Position = UDim2.new(0.5, x, 0.5, y)
                
                -- Пульсация прозрачности
                local pulse = (math.sin(element.angle * 0.1) + 1) * 0.5
                element.frame.BackgroundTransparency = 0.3 + pulse * 0.4
            end
        end
    end)
    
    return rotatingContainer, rotationConnection
end

-- Создание приветственного экрана с вращающимися элементами
local function createWelcomeScreen()
    welcomeScreen = Instance.new("ScreenGui")
    welcomeScreen.Name = "WelcomeScreen"
    welcomeScreen.IgnoreGuiInset = true
    welcomeScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    welcomeScreen.Parent = game:GetService("CoreGui")
    
    -- Основной фрейм с закругленными углами
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0.6, 0, 0.6, 0)
    mainFrame.Position = UDim2.new(0.2, 0, -0.6, 0)
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.Position = UDim2.new(0.5, 0, -0.6, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.ZIndex = 2
    mainFrame.Parent = welcomeScreen
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 24)
    corner.Parent = mainFrame

    -- Обводка для фрейма
    local stroke = Instance.new("UIStroke")
    stroke.Color = GUI_COLORS.title
    stroke.Thickness = 3
    stroke.Parent = mainFrame

    -- Добавляем вращающиеся элементы на фон
    local rotatingContainer, rotationConnection = createRotatingElements(mainFrame)

    -- Заголовок (без прозрачности)
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(0.6, 0, 0.4, 0)
    titleLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "VinScript"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 48
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextStrokeTransparency = 0.8
    titleLabel.TextStrokeColor3 = GUI_COLORS.title
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 3
    titleLabel.Parent = mainFrame
    
    -- Подзаголовок (без прозрачности)
    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Size = UDim2.new(0.6, 0, 0.1, 0)
    subtitleLabel.Position = UDim2.new(0.05, 0, 0.5, 0)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Text = "Made by Vinomin, with love"
    subtitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    subtitleLabel.TextSize = 19
    subtitleLabel.Font = Enum.Font.Gotham
    subtitleLabel.TextStrokeTransparency = 0.8
    subtitleLabel.TextStrokeColor3 = GUI_COLORS.title
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    subtitleLabel.ZIndex = 3
    subtitleLabel.Parent = mainFrame
    
    -- Кнопка START (без прозрачности)
    local startButton = Instance.new("TextButton")
    startButton.Size = UDim2.new(0.4, 0, 0.12, 0)
    startButton.Position = UDim2.new(0.05, 0, 0.7, 0)
    startButton.BackgroundColor3 = GUI_COLORS.title
    startButton.BackgroundTransparency = 0
    startButton.Text = "START"
    startButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    startButton.TextSize = 24
    startButton.Font = Enum.Font.GothamBold
    startButton.TextStrokeTransparency = 1
    startButton.ZIndex = 3
    startButton.Visible = true
    startButton.Parent = mainFrame
    
    local buttonCorner = Instance.new("UICorner")
    buttonCorner.CornerRadius = UDim.new(0, 12)
    buttonCorner.Parent = startButton
    
    -- Обводка кнопки
    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Color = Color3.fromRGB(255, 255, 255)
    buttonStroke.Thickness = 2
    buttonStroke.Transparency = 0.5
    buttonStroke.Parent = startButton
    
    -- Кнопка Discord
    local discordButton = Instance.new("TextButton")
    discordButton.Size = UDim2.new(0, 70, 0, 70)
    discordButton.Position = UDim2.new(0.85, -35, 0.85, -35)
    discordButton.BackgroundColor3 = Color3.fromRGB(23, 23, 23)
    discordButton.BackgroundTransparency = 0.1
    discordButton.Text = "D"
    discordButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    discordButton.TextSize = 28
    discordButton.Font = Enum.Font.GothamBold
    discordButton.ZIndex = 3
    discordButton.Parent = mainFrame
    
    local discordCorner = Instance.new("UICorner")
    discordCorner.CornerRadius = UDim.new(0, 12)
    discordCorner.Parent = discordButton
    
    -- Эффекты при наведении на кнопки
    startButton.MouseEnter:Connect(function()
        local tween = TweenService:Create(startButton, TweenInfo.new(0.2), {
            BackgroundColor3 = GUI_COLORS.accent
        })
        tween:Play()
    end)
    
    startButton.MouseLeave:Connect(function()
        local tween = TweenService:Create(startButton, TweenInfo.new(0.2), {
            BackgroundColor3 = GUI_COLORS.title
        })
        tween:Play()
    end)
    
    discordButton.MouseEnter:Connect(function()
        local tween = TweenService:Create(discordButton, TweenInfo.new(0.2), {
            BackgroundTransparency = 0,
            Size = UDim2.new(0, 75, 0, 75)
        })
        tween:Play()
    end)
    
    discordButton.MouseLeave:Connect(function()
        local tween = TweenService:Create(discordButton, TweenInfo.new(0.2), {
            BackgroundTransparency = 0.1,
            Size = UDim2.new(0, 70, 0, 70)
        })
        tween:Play()
    end)
    
    discordButton.MouseButton1Click:Connect(function()
        local discordLink = "https://discord.gg/YKCS4CkQ2s"
        if copyToClipboard(discordLink) then
            showNotification("Discord link copied!")
        else
            showNotification("Failed to copy: " .. discordLink)
        end
    end)
    
    return mainFrame, startButton, rotationConnection
end

-- Создание основного GUI
local function createMainGUI()
    mainGUI = Instance.new("ScreenGui")
    mainGUI.Name = "MainGUI"
    mainGUI.ResetOnSpawn = false
    mainGUI.Parent = game:GetService("CoreGui")
    
    -- Основная темно-серая панель
    local mainPanel = Instance.new("Frame")
    mainPanel.Size = UDim2.new(0, 911, 0, 500)
    mainPanel.Position = UDim2.new(0.5, -455, 0.5, -250)
    mainPanel.BackgroundColor3 = GUI_COLORS.mainBackground
    mainPanel.BackgroundTransparency = 0.1
    mainPanel.BorderSizePixel = 0
    mainPanel.Visible = true
    mainPanel.Parent = mainGUI

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 15)
    mainCorner.Parent = mainPanel

    -- Столбец Combat
    local combatFrame = Instance.new("Frame")
    combatFrame.Size = UDim2.new(0, 280, 0, 450)
    combatFrame.Position = UDim2.new(0, 20, 0, 20)
    combatFrame.BackgroundColor3 = GUI_COLORS.columnBackground
    combatFrame.BackgroundTransparency = 0.1
    combatFrame.BorderSizePixel = 0
    combatFrame.Visible = true
    combatFrame.Parent = mainPanel

    local combatCorner = Instance.new("UICorner")
    combatCorner.CornerRadius = UDim.new(0, 10)
    combatCorner.Parent = combatFrame

    local combatTitleLabel = Instance.new("TextLabel")
    combatTitleLabel.Name = "TitleLabel"
    combatTitleLabel.Size = UDim2.new(1, -20, 0, 35)
    combatTitleLabel.Position = UDim2.new(0, 10, 0, 5)
    combatTitleLabel.BackgroundColor3 = GUI_COLORS.title
    combatTitleLabel.BackgroundTransparency = 0.2
    combatTitleLabel.BorderSizePixel = 0
    combatTitleLabel.Text = "COMBAT"
    combatTitleLabel.TextColor3 = TEXT_COLOR
    combatTitleLabel.TextTransparency = 0
    combatTitleLabel.TextSize = 16
    combatTitleLabel.Font = Enum.Font.GothamBold
    combatTitleLabel.Parent = combatFrame

    local combatTitleCorner = Instance.new("UICorner")
    combatTitleCorner.CornerRadius = UDim.new(0, 8)
    combatTitleCorner.Parent = combatTitleLabel

    -- Aimbot
    local aimbotButton = Instance.new("TextButton")
    aimbotButton.Name = "AimbotButton"
    aimbotButton.Size = UDim2.new(1, -20, 0, 35)
    aimbotButton.Position = UDim2.new(0, 10, 0, 45)
    aimbotButton.BackgroundColor3 = GUI_COLORS.mainBackground
    aimbotButton.BackgroundTransparency = 0.3
    aimbotButton.Text = "Aimbot [R-Ctrl]"
    aimbotButton.TextColor3 = GUI_COLORS.disabled
    aimbotButton.TextSize = 14
    aimbotButton.Font = Enum.Font.Gotham
    aimbotButton.TextXAlignment = Enum.TextXAlignment.Left
    aimbotButton.Parent = combatFrame

    local aimbotCorner = Instance.new("UICorner")
    aimbotCorner.CornerRadius = UDim.new(0, 6)
    aimbotCorner.Parent = aimbotButton

    -- FOV
    local fovButton = Instance.new("TextButton")
    fovButton.Name = "FOVButton"
    fovButton.Size = UDim2.new(1, -20, 0, 35)
    fovButton.Position = UDim2.new(0, 10, 0, 85)
    fovButton.BackgroundColor3 = GUI_COLORS.mainBackground
    fovButton.BackgroundTransparency = 0.3
    fovButton.Text = "FOV"
    fovButton.TextColor3 = GUI_COLORS.disabled
    fovButton.TextSize = 14
    fovButton.Font = Enum.Font.Gotham
    fovButton.TextXAlignment = Enum.TextXAlignment.Left
    fovButton.Parent = combatFrame

    local fovCorner = Instance.new("UICorner")
    fovCorner.CornerRadius = UDim.new(0, 6)
    fovCorner.Parent = fovButton

    -- TriggerBot
    local triggerButton = Instance.new("TextButton")
    triggerButton.Name = "TriggerButton"
    triggerButton.Size = UDim2.new(1, -20, 0, 35)
    triggerButton.Position = UDim2.new(0, 10, 0, 125)
    triggerButton.BackgroundColor3 = GUI_COLORS.mainBackground
    triggerButton.BackgroundTransparency = 0.3
    triggerButton.Text = "TriggerBot"
    triggerButton.TextColor3 = GUI_COLORS.disabled
    triggerButton.TextSize = 14
    triggerButton.Font = Enum.Font.Gotham
    triggerButton.TextXAlignment = Enum.TextXAlignment.Left
    triggerButton.Parent = combatFrame

    local triggerCorner = Instance.new("UICorner")
    triggerCorner.CornerRadius = UDim.new(0, 6)
    triggerCorner.Parent = triggerButton

    -- Столбец Visual
    local visualFrame = Instance.new("Frame")
    visualFrame.Size = UDim2.new(0, 280, 0, 450)
    visualFrame.Position = UDim2.new(0, 315, 0, 20)
    visualFrame.BackgroundColor3 = GUI_COLORS.columnBackground
    visualFrame.BackgroundTransparency = 0.1
    visualFrame.BorderSizePixel = 0
    visualFrame.Visible = true
    visualFrame.Parent = mainPanel

    local visualCorner = Instance.new("UICorner")
    visualCorner.CornerRadius = UDim.new(0, 10)
    visualCorner.Parent = visualFrame

    local visualTitleLabel = Instance.new("TextLabel")
    visualTitleLabel.Name = "TitleLabel"
    visualTitleLabel.Size = UDim2.new(1, -20, 0, 35)
    visualTitleLabel.Position = UDim2.new(0, 10, 0, 5)
    visualTitleLabel.BackgroundColor3 = GUI_COLORS.title
    visualTitleLabel.BackgroundTransparency = 0.2
    visualTitleLabel.BorderSizePixel = 0
    visualTitleLabel.Text = "VISUAL"
    visualTitleLabel.TextColor3 = TEXT_COLOR
    visualTitleLabel.TextTransparency = 0
    visualTitleLabel.TextSize = 16
    visualTitleLabel.Font = Enum.Font.GothamBold
    visualTitleLabel.Parent = visualFrame

    local visualTitleCorner = Instance.new("UICorner")
    visualTitleCorner.CornerRadius = UDim.new(0, 8)
    visualTitleCorner.Parent = visualTitleLabel

    -- Chams
    local chamsButton = Instance.new("TextButton")
    chamsButton.Name = "ChamsButton"
    chamsButton.Size = UDim2.new(1, -20, 0, 35)
    chamsButton.Position = UDim2.new(0, 10, 0, 45)
    chamsButton.BackgroundColor3 = GUI_COLORS.mainBackground
    chamsButton.BackgroundTransparency = 0.3
    chamsButton.Text = "Chams [B]"
    chamsButton.TextColor3 = GUI_COLORS.disabled
    chamsButton.TextSize = 14
    chamsButton.Font = Enum.Font.Gotham
    chamsButton.TextXAlignment = Enum.TextXAlignment.Left
    chamsButton.Parent = visualFrame

    local chamsCorner = Instance.new("UICorner")
    chamsCorner.CornerRadius = UDim.new(0, 6)
    chamsCorner.Parent = chamsButton

    -- Player Glow
    local glowButton = Instance.new("TextButton")
    glowButton.Name = "GlowButton"
    glowButton.Size = UDim2.new(1, -20, 0, 35)
    glowButton.Position = UDim2.new(0, 10, 0, 85)
    glowButton.BackgroundColor3 = GUI_COLORS.mainBackground
    glowButton.BackgroundTransparency = 0.3
    glowButton.Text = "Player Glow [G]"
    glowButton.TextColor3 = GUI_COLORS.disabled
    glowButton.TextSize = 14
    glowButton.Font = Enum.Font.Gotham
    glowButton.TextXAlignment = Enum.TextXAlignment.Left
    glowButton.Parent = visualFrame

    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(0, 6)
    glowCorner.Parent = glowButton

    -- Jump Circles
    local jumpCirclesButton = Instance.new("TextButton")
    jumpCirclesButton.Name = "JumpCirclesButton"
    jumpCirclesButton.Size = UDim2.new(1, -20, 0, 35)
    jumpCirclesButton.Position = UDim2.new(0, 10, 0, 125)
    jumpCirclesButton.BackgroundColor3 = GUI_COLORS.mainBackground
    jumpCirclesButton.BackgroundTransparency = 0.3
    jumpCirclesButton.Text = "Jump Circles"
    jumpCirclesButton.TextColor3 = GUI_COLORS.disabled
    jumpCirclesButton.TextSize = 14
    jumpCirclesButton.Font = Enum.Font.Gotham
    jumpCirclesButton.TextXAlignment = Enum.TextXAlignment.Left
    jumpCirclesButton.Parent = visualFrame

    local jumpCirclesCorner = Instance.new("UICorner")
    jumpCirclesCorner.CornerRadius = UDim.new(0, 6)
    jumpCirclesCorner.Parent = jumpCirclesButton

    -- HUD Settings
    local hudButton = Instance.new("TextButton")
    hudButton.Name = "HUDButton"
    hudButton.Size = UDim2.new(1, -20, 0, 35)
    hudButton.Position = UDim2.new(0, 10, 0, 165)
    hudButton.BackgroundColor3 = GUI_COLORS.mainBackground
    hudButton.BackgroundTransparency = 0.3
    hudButton.Text = "HUD Settings"
    hudButton.TextColor3 = GUI_COLORS.disabled
    hudButton.TextSize = 14
    hudButton.Font = Enum.Font.Gotham
    hudButton.TextXAlignment = Enum.TextXAlignment.Left
    hudButton.Parent = visualFrame

    local hudCorner = Instance.new("UICorner")
    hudCorner.CornerRadius = UDim.new(0, 6)
    hudCorner.Parent = hudButton

    -- NEW VISUAL FEATURES
    -- Custom Sky
    local customSkyButton = Instance.new("TextButton")
    customSkyButton.Name = "CustomSkyButton"
    customSkyButton.Size = UDim2.new(1, -20, 0, 35)
    customSkyButton.Position = UDim2.new(0, 10, 0, 205)
    customSkyButton.BackgroundColor3 = GUI_COLORS.mainBackground
    customSkyButton.BackgroundTransparency = 0.3
    customSkyButton.Text = "Custom Sky 🌌"
    customSkyButton.TextColor3 = GUI_COLORS.disabled
    customSkyButton.TextSize = 14
    customSkyButton.Font = Enum.Font.Gotham
    customSkyButton.TextXAlignment = Enum.TextXAlignment.Left
    customSkyButton.Parent = visualFrame

    local customSkyCorner = Instance.new("UICorner")
    customSkyCorner.CornerRadius = UDim.new(0, 6)
    customSkyCorner.Parent = customSkyButton

    -- Custom Crosshair
    local crosshairButton = Instance.new("TextButton")
    crosshairButton.Name = "CrosshairButton"
    crosshairButton.Size = UDim2.new(1, -20, 0, 35)
    crosshairButton.Position = UDim2.new(0, 10, 0, 245)
    crosshairButton.BackgroundColor3 = GUI_COLORS.mainBackground
    crosshairButton.BackgroundTransparency = 0.3
    crosshairButton.Text = "Custom Crosshair 🎯"
    crosshairButton.TextColor3 = GUI_COLORS.disabled
    crosshairButton.TextSize = 14
    crosshairButton.Font = Enum.Font.Gotham
    crosshairButton.TextXAlignment = Enum.TextXAlignment.Left
    crosshairButton.Parent = visualFrame

    local crosshairCorner = Instance.new("UICorner")
    crosshairCorner.CornerRadius = UDim.new(0, 6)
    crosshairCorner.Parent = crosshairButton

    -- Hit Marker
    local hitMarkerButton = Instance.new("TextButton")
    hitMarkerButton.Name = "HitMarkerButton"
    hitMarkerButton.Size = UDim2.new(1, -20, 0, 35)
    hitMarkerButton.Position = UDim2.new(0, 10, 0, 285)
    hitMarkerButton.BackgroundColor3 = GUI_COLORS.mainBackground
    hitMarkerButton.BackgroundTransparency = 0.3
    hitMarkerButton.Text = "Hit Marker 💥"
    hitMarkerButton.TextColor3 = GUI_COLORS.disabled
    hitMarkerButton.TextSize = 14
    hitMarkerButton.Font = Enum.Font.Gotham
    hitMarkerButton.TextXAlignment = Enum.TextXAlignment.Left
    hitMarkerButton.Parent = visualFrame

    local hitMarkerCorner = Instance.new("UICorner")
    hitMarkerCorner.CornerRadius = UDim.new(0, 6)
    hitMarkerCorner.Parent = hitMarkerButton

    -- X-Ray
    local xrayButton = Instance.new("TextButton")
    xrayButton.Name = "XRayButton"
    xrayButton.Size = UDim2.new(1, -20, 0, 35)
    xrayButton.Position = UDim2.new(0, 10, 0, 325)
    xrayButton.BackgroundColor3 = GUI_COLORS.mainBackground
    xrayButton.BackgroundTransparency = 0.3
    xrayButton.Text = "X-Ray 👁️"
    xrayButton.TextColor3 = GUI_COLORS.disabled
    xrayButton.TextSize = 14
    xrayButton.Font = Enum.Font.Gotham
    xrayButton.TextXAlignment = Enum.TextXAlignment.Left
    xrayButton.Parent = visualFrame

    local xrayCorner = Instance.new("UICorner")
    xrayCorner.CornerRadius = UDim.new(0, 6)
    xrayCorner.Parent = xrayButton

    -- Столбец Movement
    local movementFrame = Instance.new("Frame")
    movementFrame.Size = UDim2.new(0, 280, 0, 450)
    movementFrame.Position = UDim2.new(0, 610, 0, 20)
    movementFrame.BackgroundColor3 = GUI_COLORS.columnBackground
    movementFrame.BackgroundTransparency = 0.1
    movementFrame.BorderSizePixel = 0
    movementFrame.Visible = true
    movementFrame.Parent = mainPanel

    local movementCorner = Instance.new("UICorner")
    movementCorner.CornerRadius = UDim.new(0, 10)
    movementCorner.Parent = movementFrame

    local movementTitleLabel = Instance.new("TextLabel")
    movementTitleLabel.Name = "TitleLabel"
    movementTitleLabel.Size = UDim2.new(1, -20, 0, 35)
    movementTitleLabel.Position = UDim2.new(0, 10, 0, 5)
    movementTitleLabel.BackgroundColor3 = GUI_COLORS.title
    movementTitleLabel.BackgroundTransparency = 0.2
    movementTitleLabel.BorderSizePixel = 0
    movementTitleLabel.Text = "MOVEMENT"
    movementTitleLabel.TextColor3 = TEXT_COLOR
    movementTitleLabel.TextTransparency = 0
    movementTitleLabel.TextSize = 16
    movementTitleLabel.Font = Enum.Font.GothamBold
    movementTitleLabel.Parent = movementFrame

    local movementTitleCorner = Instance.new("UICorner")
    movementTitleCorner.CornerRadius = UDim.new(0, 8)
    movementTitleCorner.Parent = movementTitleLabel

    -- Spinbot
    local spinbotButton = Instance.new("TextButton")
    spinbotButton.Name = "SpinbotButton"
    spinbotButton.Size = UDim2.new(1, -20, 0, 35)
    spinbotButton.Position = UDim2.new(0, 10, 0, 45)
    spinbotButton.BackgroundColor3 = GUI_COLORS.mainBackground
    spinbotButton.BackgroundTransparency = 0.3
    spinbotButton.Text = "Spinbot"
    spinbotButton.TextColor3 = GUI_COLORS.disabled
    spinbotButton.TextSize = 14
    spinbotButton.Font = Enum.Font.Gotham
    spinbotButton.TextXAlignment = Enum.TextXAlignment.Left
    spinbotButton.Parent = movementFrame

    local spinbotCorner = Instance.new("UICorner")
    spinbotCorner.CornerRadius = UDim.new(0, 6)
    spinbotCorner.Parent = spinbotButton

    -- Strafe
    local strafeButton = Instance.new("TextButton")
    strafeButton.Name = "StrafeButton"
    strafeButton.Size = UDim2.new(1, -20, 0, 35)
    strafeButton.Position = UDim2.new(0, 10, 0, 85)
    strafeButton.BackgroundColor3 = GUI_COLORS.mainBackground
    strafeButton.BackgroundTransparency = 0.3
    strafeButton.Text = "Strafe + FastStop [X]"
    strafeButton.TextColor3 = GUI_COLORS.disabled
    strafeButton.TextSize = 14
    strafeButton.Font = Enum.Font.Gotham
    strafeButton.TextXAlignment = Enum.TextXAlignment.Left
    strafeButton.Parent = movementFrame

    local strafeCorner = Instance.new("UICorner")
    strafeCorner.CornerRadius = UDim.new(0, 6)
    strafeCorner.Parent = strafeButton

    -- SpeedHack
    local speedHackButton = Instance.new("TextButton")
    speedHackButton.Name = "SpeedHackButton"
    speedHackButton.Size = UDim2.new(1, -20, 0, 35)
    speedHackButton.Position = UDim2.new(0, 10, 0, 125)
    speedHackButton.BackgroundColor3 = GUI_COLORS.mainBackground
    speedHackButton.BackgroundTransparency = 0.3
    speedHackButton.Text = "SpeedHack [H]"
    speedHackButton.TextColor3 = GUI_COLORS.disabled
    speedHackButton.TextSize = 14
    speedHackButton.Font = Enum.Font.Gotham
    speedHackButton.TextXAlignment = Enum.TextXAlignment.Left
    speedHackButton.Parent = movementFrame

    local speedHackCorner = Instance.new("UICorner")
    speedHackCorner.CornerRadius = UDim.new(0, 6)
    speedHackCorner.Parent = speedHackButton

    -- BunnyHop
    local bunnyHopButton = Instance.new("TextButton")
    bunnyHopButton.Name = "BunnyHopButton"
    bunnyHopButton.Size = UDim2.new(1, -20, 0, 35)
    bunnyHopButton.Position = UDim2.new(0, 10, 0, 165)
    bunnyHopButton.BackgroundColor3 = GUI_COLORS.mainBackground
    bunnyHopButton.BackgroundTransparency = 0.3
    bunnyHopButton.Text = "BunnyHop"
    bunnyHopButton.TextColor3 = GUI_COLORS.disabled
    bunnyHopButton.TextSize = 14
    bunnyHopButton.Font = Enum.Font.Gotham
    bunnyHopButton.TextXAlignment = Enum.TextXAlignment.Left
    bunnyHopButton.Parent = movementFrame

    local bunnyHopCorner = Instance.new("UICorner")
    bunnyHopCorner.CornerRadius = UDim.new(0, 6)
    bunnyHopCorner.Parent = bunnyHopButton

    -- Создаем настройки для функций
    local aimbotSettingsFrame = createFunctionSettings(combatFrame, "AimbotButton", 85, 120)
    local chamsSettingsFrame = createFunctionSettings(visualFrame, "ChamsButton", 85, 180)
    local glowSettingsFrame = createFunctionSettings(visualFrame, "GlowButton", 125, 120)
    local hudSettingsFrame = createFunctionSettings(visualFrame, "HUDButton", 165, 150)
    local triggerSettingsFrame = createFunctionSettings(combatFrame, "TriggerButton", 165, 120)
    local crosshairSettingsFrame = createFunctionSettings(visualFrame, "CrosshairButton", 245, 180)
    local hitMarkerSettingsFrame = createFunctionSettings(visualFrame, "HitMarkerButton", 285, 120)
    
    -- Настройки для Aimbot
    local tracersFrame = Instance.new("Frame")
    tracersFrame.Size = UDim2.new(1, -20, 0, 25)
    tracersFrame.Position = UDim2.new(0, 10, 0, 10)
    tracersFrame.BackgroundTransparency = 1
    tracersFrame.Parent = aimbotSettingsFrame

    local tracersLabel = Instance.new("TextLabel")
    tracersLabel.Size = UDim2.new(0.7, 0, 1, 0)
    tracersLabel.Position = UDim2.new(0, 0, 0, 0)
    tracersLabel.BackgroundTransparency = 1
    tracersLabel.Text = "Bullet Tracers"
    tracersLabel.TextColor3 = TEXT_COLOR
    tracersLabel.TextSize = 12
    tracersLabel.Font = Enum.Font.Gotham
    tracersLabel.TextXAlignment = Enum.TextXAlignment.Left
    tracersLabel.Parent = tracersFrame

    local tracersToggle = Instance.new("TextButton")
    tracersToggle.Size = UDim2.new(0, 20, 0, 20)
    tracersToggle.Position = UDim2.new(0.7, 0, 0, 2)
    tracersToggle.BackgroundColor3 = aimbotSettings.tracers and GUI_COLORS.enabled or GUI_COLORS.disabled
    tracersToggle.Text = ""
    tracersToggle.Parent = tracersFrame

    local tracersToggleCorner = Instance.new("UICorner")
    tracersToggleCorner.CornerRadius = UDim.new(0, 4)
    tracersToggleCorner.Parent = tracersToggle

    local aimbotInfoLabel = Instance.new("TextLabel")
    aimbotInfoLabel.Size = UDim2.new(1, -20, 0, 60)
    aimbotInfoLabel.Position = UDim2.new(0, 10, 0, 40)
    aimbotInfoLabel.BackgroundTransparency = 1
    aimbotInfoLabel.Text = "Creates neon bullet tracers when shooting\nColor: Hot Pink\nDuration: 1 second"
    aimbotInfoLabel.TextColor3 = TEXT_COLOR
    aimbotInfoLabel.TextSize = 10
    aimbotInfoLabel.Font = Enum.Font.Gotham
    aimbotInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    aimbotInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    aimbotInfoLabel.Parent = aimbotSettingsFrame

    -- Настройки для Chams
    local fillColorLabel = Instance.new("TextLabel")
    fillColorLabel.Size = UDim2.new(1, -20, 0, 25)
    fillColorLabel.Position = UDim2.new(0, 10, 0, 10)
    fillColorLabel.BackgroundTransparency = 1
    fillColorLabel.Text = "Fill Color"
    fillColorLabel.TextColor3 = TEXT_COLOR
    fillColorLabel.TextSize = 12
    fillColorLabel.Font = Enum.Font.Gotham
    fillColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    fillColorLabel.Parent = chamsSettingsFrame

    local fillColorPreview = Instance.new("TextButton")
    fillColorPreview.Size = UDim2.new(0, 60, 0, 20)
    fillColorPreview.Position = UDim2.new(0, 10, 0, 35)
    fillColorPreview.BackgroundColor3 = chamsSettings.fillColor
    fillColorPreview.BackgroundTransparency = chamsSettings.fillTransparency
    fillColorPreview.BorderSizePixel = 1
    fillColorPreview.BorderColor3 = Color3.fromRGB(255, 255, 255)
    fillColorPreview.Text = ""
    fillColorPreview.Parent = chamsSettingsFrame

    local fillColorPreviewCorner = Instance.new("UICorner")
    fillColorPreviewCorner.CornerRadius = UDim.new(0, 4)
    fillColorPreviewCorner.Parent = fillColorPreview

    local outlineColorLabel = Instance.new("TextLabel")
    outlineColorLabel.Size = UDim2.new(1, -20, 0, 25)
    outlineColorLabel.Position = UDim2.new(0, 10, 0, 60)
    outlineColorLabel.BackgroundTransparency = 1
    outlineColorLabel.Text = "Outline Color"
    outlineColorLabel.TextColor3 = TEXT_COLOR
    outlineColorLabel.TextSize = 12
    outlineColorLabel.Font = Enum.Font.Gotham
    outlineColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    outlineColorLabel.Parent = chamsSettingsFrame

    local outlineColorPreview = Instance.new("TextButton")
    outlineColorPreview.Size = UDim2.new(0, 60, 0, 20)
    outlineColorPreview.Position = UDim2.new(0, 10, 0, 85)
    outlineColorPreview.BackgroundColor3 = chamsSettings.outlineColor
    outlineColorPreview.BackgroundTransparency = chamsSettings.outlineTransparency
    outlineColorPreview.BorderSizePixel = 1
    outlineColorPreview.BorderColor3 = Color3.fromRGB(255, 255, 255)
    outlineColorPreview.Text = ""
    outlineColorPreview.Parent = chamsSettingsFrame

    local outlineColorPreviewCorner = Instance.new("UICorner")
    outlineColorPreviewCorner.CornerRadius = UDim.new(0, 4)
    outlineColorPreviewCorner.Parent = outlineColorPreview

    -- Forcefield toggle
    local forcefieldFrame = Instance.new("Frame")
    forcefieldFrame.Size = UDim2.new(1, -20, 0, 25)
    forcefieldFrame.Position = UDim2.new(0, 10, 0, 110)
    forcefieldFrame.BackgroundTransparency = 1
    forcefieldFrame.Parent = chamsSettingsFrame

    local forcefieldLabel = Instance.new("TextLabel")
    forcefieldLabel.Size = UDim2.new(0.7, 0, 1, 0)
    forcefieldLabel.Position = UDim2.new(0, 0, 0, 0)
    forcefieldLabel.BackgroundTransparency = 1
    forcefieldLabel.Text = "Forcefield Material"
    forcefieldLabel.TextColor3 = TEXT_COLOR
    forcefieldLabel.TextSize = 12
    forcefieldLabel.Font = Enum.Font.Gotham
    forcefieldLabel.TextXAlignment = Enum.TextXAlignment.Left
    forcefieldLabel.Parent = forcefieldFrame

    local forcefieldToggle = Instance.new("TextButton")
    forcefieldToggle.Size = UDim2.new(0, 20, 0, 20)
    forcefieldToggle.Position = UDim2.new(0.7, 0, 0, 2)
    forcefieldToggle.BackgroundColor3 = chamsSettings.forcefield and GUI_COLORS.enabled or GUI_COLORS.disabled
    forcefieldToggle.Text = ""
    forcefieldToggle.Parent = forcefieldFrame

    local forcefieldToggleCorner = Instance.new("UICorner")
    forcefieldToggleCorner.CornerRadius = UDim.new(0, 4)
    forcefieldToggleCorner.Parent = forcefieldToggle

    -- Names toggle
    local namesFrame = Instance.new("Frame")
    namesFrame.Size = UDim2.new(1, -20, 0, 25)
    namesFrame.Position = UDim2.new(0, 10, 0, 135)
    namesFrame.BackgroundTransparency = 1
    namesFrame.Parent = chamsSettingsFrame

    local namesLabel = Instance.new("TextLabel")
    namesLabel.Size = UDim2.new(0.7, 0, 1, 0)
    namesLabel.Position = UDim2.new(0, 0, 0, 0)
    namesLabel.BackgroundTransparency = 1
    namesLabel.Text = "Names"
    namesLabel.TextColor3 = TEXT_COLOR
    namesLabel.TextSize = 12
    namesLabel.Font = Enum.Font.Gotham
    namesLabel.TextXAlignment = Enum.TextXAlignment.Left
    namesLabel.Parent = namesFrame

    local namesToggle = Instance.new("TextButton")
    namesToggle.Size = UDim2.new(0, 20, 0, 20)
    namesToggle.Position = UDim2.new(0.7, 0, 0, 2)
    namesToggle.BackgroundColor3 = chamsSettings.showNames and GUI_COLORS.enabled or GUI_COLORS.disabled
    namesToggle.Text = ""
    namesToggle.Parent = namesFrame

    local namesToggleCorner = Instance.new("UICorner")
    namesToggleCorner.CornerRadius = UDim.new(0, 4)
    namesToggleCorner.Parent = namesToggle

    -- Distance toggle
    local distanceFrame = Instance.new("Frame")
    distanceFrame.Size = UDim2.new(1, -20, 0, 25)
    distanceFrame.Position = UDim2.new(0, 10, 0, 160)
    distanceFrame.BackgroundTransparency = 1
    distanceFrame.Parent = chamsSettingsFrame

    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Size = UDim2.new(0.7, 0, 1, 0)
    distanceLabel.Position = UDim2.new(0, 0, 0, 0)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.Text = "Distance"
    distanceLabel.TextColor3 = TEXT_COLOR
    distanceLabel.TextSize = 12
    distanceLabel.Font = Enum.Font.Gotham
    distanceLabel.TextXAlignment = Enum.TextXAlignment.Left
    distanceLabel.Parent = distanceFrame

    local distanceToggle = Instance.new("TextButton")
    distanceToggle.Size = UDim2.new(0, 20, 0, 20)
    distanceToggle.Position = UDim2.new(0.7, 0, 0, 2)
    distanceToggle.BackgroundColor3 = chamsSettings.showDistance and GUI_COLORS.enabled or GUI_COLORS.disabled
    distanceToggle.Text = ""
    distanceToggle.Parent = distanceFrame

    local distanceToggleCorner = Instance.new("UICorner")
    distanceToggleCorner.CornerRadius = UDim.new(0, 4)
    distanceToggleCorner.Parent = distanceToggle

    -- Настройки для Player Glow
    local glowColorLabel = Instance.new("TextLabel")
    glowColorLabel.Size = UDim2.new(1, -20, 0, 25)
    glowColorLabel.Position = UDim2.new(0, 10, 0, 10)
    glowColorLabel.BackgroundTransparency = 1
    glowColorLabel.Text = "Glow Color"
    glowColorLabel.TextColor3 = TEXT_COLOR
    glowColorLabel.TextSize = 12
    glowColorLabel.Font = Enum.Font.Gotham
    glowColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    glowColorLabel.Parent = glowSettingsFrame

    local glowColorPreview = Instance.new("TextButton")
    glowColorPreview.Size = UDim2.new(0, 60, 0, 20)
    glowColorPreview.Position = UDim2.new(0, 10, 0, 35)
    glowColorPreview.BackgroundColor3 = glowSettings.color
    glowColorPreview.BorderSizePixel = 1
    glowColorPreview.BorderColor3 = Color3.fromRGB(255, 255, 255)
    glowColorPreview.Text = ""
    glowColorPreview.Parent = glowSettingsFrame

    local glowColorPreviewCorner = Instance.new("UICorner")
    glowColorPreviewCorner.CornerRadius = UDim.new(0, 4)
    glowColorPreviewCorner.Parent = glowColorPreview

    -- Строка для настройки дальности свечения
    local glowRangeFrame = Instance.new("Frame")
    glowRangeFrame.Size = UDim2.new(1, -20, 0, 25)
    glowRangeFrame.Position = UDim2.new(0, 10, 0, 60)
    glowRangeFrame.BackgroundTransparency = 1
    glowRangeFrame.Parent = glowSettingsFrame

    local glowRangeLabel = Instance.new("TextLabel")
    glowRangeLabel.Size = UDim2.new(0.5, 0, 1, 0)
    glowRangeLabel.Position = UDim2.new(0, 0, 0, 0)
    glowRangeLabel.BackgroundTransparency = 1
    glowRangeLabel.Text = "Range:"
    glowRangeLabel.TextColor3 = TEXT_COLOR
    glowRangeLabel.TextSize = 12
    glowRangeLabel.Font = Enum.Font.Gotham
    glowRangeLabel.TextXAlignment = Enum.TextXAlignment.Left
    glowRangeLabel.Parent = glowRangeFrame

    local glowRangeValue = Instance.new("TextLabel")
    glowRangeValue.Size = UDim2.new(0.5, 0, 1, 0)
    glowRangeValue.Position = UDim2.new(0.5, 0, 0, 0)
    glowRangeValue.BackgroundTransparency = 1
    glowRangeValue.Text = tostring(glowSettings.range)
    glowRangeValue.TextColor3 = TEXT_COLOR
    glowRangeValue.TextSize = 12
    glowRangeValue.Font = Enum.Font.GothamBold
    glowRangeValue.TextXAlignment = Enum.TextXAlignment.Right
    glowRangeValue.Parent = glowRangeFrame

    -- Настройки для HUD (Модули)
    local modulesLabel = Instance.new("TextLabel")
    modulesLabel.Size = UDim2.new(1, -20, 0, 25)
    modulesLabel.Position = UDim2.new(0, 10, 0, 10)
    modulesLabel.BackgroundTransparency = 1
    modulesLabel.Text = "MODULES"
    modulesLabel.TextColor3 = TEXT_COLOR
    modulesLabel.TextSize = 14
    modulesLabel.Font = Enum.Font.GothamBold
    modulesLabel.TextXAlignment = Enum.TextXAlignment.Left
    modulesLabel.Parent = hudSettingsFrame

    -- Ping Display toggle
    local pingFrame = Instance.new("Frame")
    pingFrame.Size = UDim2.new(1, -20, 0, 25)
    pingFrame.Position = UDim2.new(0, 10, 0, 40)
    pingFrame.BackgroundTransparency = 1
    pingFrame.Parent = hudSettingsFrame

    local pingLabel = Instance.new("TextLabel")
    pingLabel.Size = UDim2.new(0.7, 0, 1, 0)
    pingLabel.Position = UDim2.new(0, 0, 0, 0)
    pingLabel.BackgroundTransparency = 1
    pingLabel.Text = "Ping Display"
    pingLabel.TextColor3 = TEXT_COLOR
    pingLabel.TextSize = 12
    pingLabel.Font = Enum.Font.Gotham
    pingLabel.TextXAlignment = Enum.TextXAlignment.Left
    pingLabel.Parent = pingFrame

    local pingToggle = Instance.new("TextButton")
    pingToggle.Size = UDim2.new(0, 20, 0, 20)
    pingToggle.Position = UDim2.new(0.7, 0, 0, 2)
    pingToggle.BackgroundColor3 = isPingDisplayEnabled and GUI_COLORS.enabled or GUI_COLORS.disabled
    pingToggle.Text = ""
    pingToggle.Parent = pingFrame

    local pingToggleCorner = Instance.new("UICorner")
    pingToggleCorner.CornerRadius = UDim.new(0, 4)
    pingToggleCorner.Parent = pingToggle

    -- FPS Display toggle
    local fpsFrame = Instance.new("Frame")
    fpsFrame.Size = UDim2.new(1, -20, 0, 25)
    fpsFrame.Position = UDim2.new(0, 10, 0, 70)
    fpsFrame.BackgroundTransparency = 1
    fpsFrame.Parent = hudSettingsFrame

    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(0.7, 0, 1, 0)
    fpsLabel.Position = UDim2.new(0, 0, 0, 0)
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.Text = "FPS Display"
    fpsLabel.TextColor3 = TEXT_COLOR
    fpsLabel.TextSize = 12
    fpsLabel.Font = Enum.Font.Gotham
    fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
    fpsLabel.Parent = fpsFrame

    local fpsToggle = Instance.new("TextButton")
    fpsToggle.Size = UDim2.new(0, 20, 0, 20)
    fpsToggle.Position = UDim2.new(0.7, 0, 0, 2)
    fpsToggle.BackgroundColor3 = isFPSDisplayEnabled and GUI_COLORS.enabled or GUI_COLORS.disabled
    fpsToggle.Text = ""
    fpsToggle.Parent = fpsFrame

    local fpsToggleCorner = Instance.new("UICorner")
    fpsToggleCorner.CornerRadius = UDim.new(0, 4)
    fpsToggleCorner.Parent = fpsToggle

    local hudInfoLabel = Instance.new("TextLabel")
    hudInfoLabel.Size = UDim2.new(1, -20, 0, 50)
    hudInfoLabel.Position = UDim2.new(0, 10, 0, 100)
    hudInfoLabel.BackgroundTransparency = 1
    hudInfoLabel.Text = "Modules can be dragged around the screen\nRight Shift - Hide/Show GUI"
    hudInfoLabel.TextColor3 = TEXT_COLOR
    hudInfoLabel.TextSize = 10
    hudInfoLabel.Font = Enum.Font.Gotham
    hudInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    hudInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    hudInfoLabel.Parent = hudSettingsFrame

    -- Настройки для TriggerBot
    local triggerDelayLabel = Instance.new("TextLabel")
    triggerDelayLabel.Size = UDim2.new(1, -20, 0, 25)
    triggerDelayLabel.Position = UDim2.new(0, 10, 0, 10)
    triggerDelayLabel.BackgroundTransparency = 1
    triggerDelayLabel.Text = "Delay: " .. triggerSettings.delay .. "s"
    triggerDelayLabel.TextColor3 = TEXT_COLOR
    triggerDelayLabel.TextSize = 12
    triggerDelayLabel.Font = Enum.Font.Gotham
    triggerDelayLabel.TextXAlignment = Enum.TextXAlignment.Left
    triggerDelayLabel.Parent = triggerSettingsFrame

    local triggerDistanceLabel = Instance.new("TextLabel")
    triggerDistanceLabel.Size = UDim2.new(1, -20, 0, 25)
    triggerDistanceLabel.Position = UDim2.new(0, 10, 0, 40)
    triggerDistanceLabel.BackgroundTransparency = 1
    triggerDistanceLabel.Text = "Max Distance: " .. triggerSettings.maxDistance
    triggerDistanceLabel.TextColor3 = TEXT_COLOR
    triggerDistanceLabel.TextSize = 12
    triggerDistanceLabel.Font = Enum.Font.Gotham
    triggerDistanceLabel.TextXAlignment = Enum.TextXAlignment.Left
    triggerDistanceLabel.Parent = triggerSettingsFrame

    local triggerInfoLabel = Instance.new("TextLabel")
    triggerInfoLabel.Size = UDim2.new(1, -20, 0, 50)
    triggerInfoLabel.Position = UDim2.new(0, 10, 0, 70)
    triggerInfoLabel.BackgroundTransparency = 1
    triggerInfoLabel.Text = "Auto-shoots when aiming at visible enemies"
    triggerInfoLabel.TextColor3 = TEXT_COLOR
    triggerInfoLabel.TextSize = 10
    triggerInfoLabel.Font = Enum.Font.Gotham
    triggerInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    triggerInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    triggerInfoLabel.Parent = triggerSettingsFrame

    -- Настройки для Custom Crosshair
    local crosshairTypeLabel = Instance.new("TextLabel")
    crosshairTypeLabel.Size = UDim2.new(1, -20, 0, 25)
    crosshairTypeLabel.Position = UDim2.new(0, 10, 0, 10)
    crosshairTypeLabel.BackgroundTransparency = 1
    crosshairTypeLabel.Text = "Type: " .. crosshairSettings.type
    crosshairTypeLabel.TextColor3 = TEXT_COLOR
    crosshairTypeLabel.TextSize = 12
    crosshairTypeLabel.Font = Enum.Font.Gotham
    crosshairTypeLabel.TextXAlignment = Enum.TextXAlignment.Left
    crosshairTypeLabel.Parent = crosshairSettingsFrame

    local crosshairColorLabel = Instance.new("TextLabel")
    crosshairColorLabel.Size = UDim2.new(1, -20, 0, 25)
    crosshairColorLabel.Position = UDim2.new(0, 10, 0, 40)
    crosshairColorLabel.BackgroundTransparency = 1
    crosshairColorLabel.Text = "Color"
    crosshairColorLabel.TextColor3 = TEXT_COLOR
    crosshairColorLabel.TextSize = 12
    crosshairColorLabel.Font = Enum.Font.Gotham
    crosshairColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    crosshairColorLabel.Parent = crosshairSettingsFrame

    local crosshairColorPreview = Instance.new("TextButton")
    crosshairColorPreview.Size = UDim2.new(0, 60, 0, 20)
    crosshairColorPreview.Position = UDim2.new(0, 10, 0, 65)
    crosshairColorPreview.BackgroundColor3 = crosshairSettings.color
    crosshairColorPreview.BorderSizePixel = 1
    crosshairColorPreview.BorderColor3 = Color3.fromRGB(255, 255, 255)
    crosshairColorPreview.Text = ""
    crosshairColorPreview.Parent = crosshairSettingsFrame

    local crosshairColorPreviewCorner = Instance.new("UICorner")
    crosshairColorPreviewCorner.CornerRadius = UDim.new(0, 4)
    crosshairColorPreviewCorner.Parent = crosshairColorPreview

    local crosshairSizeLabel = Instance.new("TextLabel")
    crosshairSizeLabel.Size = UDim2.new(1, -20, 0, 25)
    crosshairSizeLabel.Position = UDim2.new(0, 10, 0, 90)
    crosshairSizeLabel.BackgroundTransparency = 1
    crosshairSizeLabel.Text = "Size: " .. crosshairSettings.size
    crosshairSizeLabel.TextColor3 = TEXT_COLOR
    crosshairSizeLabel.TextSize = 12
    crosshairSizeLabel.Font = Enum.Font.Gotham
    crosshairSizeLabel.TextXAlignment = Enum.TextXAlignment.Left
    crosshairSizeLabel.Parent = crosshairSettingsFrame

    local crosshairInfoLabel = Instance.new("TextLabel")
    crosshairInfoLabel.Size = UDim2.new(1, -20, 0, 50)
    crosshairInfoLabel.Position = UDim2.new(0, 10, 0, 120)
    crosshairInfoLabel.BackgroundTransparency = 1
    crosshairInfoLabel.Text = "Customizable crosshair with different types\nand colors"
    crosshairInfoLabel.TextColor3 = TEXT_COLOR
    crosshairInfoLabel.TextSize = 10
    crosshairInfoLabel.Font = Enum.Font.Gotham
    crosshairInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    crosshairInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    crosshairInfoLabel.Parent = crosshairSettingsFrame

    -- Настройки для Hit Marker
    local hitMarkerColorLabel = Instance.new("TextLabel")
    hitMarkerColorLabel.Size = UDim2.new(1, -20, 0, 25)
    hitMarkerColorLabel.Position = UDim2.new(0, 10, 0, 10)
    hitMarkerColorLabel.BackgroundTransparency = 1
    hitMarkerColorLabel.Text = "Color"
    hitMarkerColorLabel.TextColor3 = TEXT_COLOR
    hitMarkerColorLabel.TextSize = 12
    hitMarkerColorLabel.Font = Enum.Font.Gotham
    hitMarkerColorLabel.TextXAlignment = Enum.TextXAlignment.Left
    hitMarkerColorLabel.Parent = hitMarkerSettingsFrame

    local hitMarkerColorPreview = Instance.new("TextButton")
    hitMarkerColorPreview.Size = UDim2.new(0, 60, 0, 20)
    hitMarkerColorPreview.Position = UDim2.new(0, 10, 0, 35)
    hitMarkerColorPreview.BackgroundColor3 = hitMarkerSettings.color
    hitMarkerColorPreview.BorderSizePixel = 1
    hitMarkerColorPreview.BorderColor3 = Color3.fromRGB(255, 255, 255)
    hitMarkerColorPreview.Text = ""
    hitMarkerColorPreview.Parent = hitMarkerSettingsFrame

    local hitMarkerColorPreviewCorner = Instance.new("UICorner")
    hitMarkerColorPreviewCorner.CornerRadius = UDim.new(0, 4)
    hitMarkerColorPreviewCorner.Parent = hitMarkerColorPreview

    local hitMarkerSizeLabel = Instance.new("TextLabel")
    hitMarkerSizeLabel.Size = UDim2.new(1, -20, 0, 25)
    hitMarkerSizeLabel.Position = UDim2.new(0, 10, 0, 60)
    hitMarkerSizeLabel.BackgroundTransparency = 1
    hitMarkerSizeLabel.Text = "Size: " .. hitMarkerSettings.size
    hitMarkerSizeLabel.TextColor3 = TEXT_COLOR
    hitMarkerSizeLabel.TextSize = 12
    hitMarkerSizeLabel.Font = Enum.Font.Gotham
    hitMarkerSizeLabel.TextXAlignment = Enum.TextXAlignment.Left
    hitMarkerSizeLabel.Parent = hitMarkerSettingsFrame

    local hitMarkerInfoLabel = Instance.new("TextLabel")
    hitMarkerInfoLabel.Size = UDim2.new(1, -20, 0, 50)
    hitMarkerInfoLabel.Position = UDim2.new(0, 10, 0, 90)
    hitMarkerInfoLabel.BackgroundTransparency = 1
    hitMarkerInfoLabel.Text = "Shows hit marker when hitting enemies"
    hitMarkerInfoLabel.TextColor3 = TEXT_COLOR
    hitMarkerInfoLabel.TextSize = 10
    hitMarkerInfoLabel.Font = Enum.Font.Gotham
    hitMarkerInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
    hitMarkerInfoLabel.TextYAlignment = Enum.TextYAlignment.Top
    hitMarkerInfoLabel.Parent = hitMarkerSettingsFrame

    guiElements = {
        mainFrame = combatFrame,
        visualFrame = visualFrame,
        movementFrame = movementFrame,
        mainPanel = mainPanel,
        aimbotButton = aimbotButton,
        fovButton = fovButton,
        triggerButton = triggerButton,
        chamsButton = chamsButton,
        glowButton = glowButton,
        jumpCirclesButton = jumpCirclesButton,
        hudButton = hudButton,
        customSkyButton = customSkyButton,
        crosshairButton = crosshairButton,
        hitMarkerButton = hitMarkerButton,
        xrayButton = xrayButton,
        spinbotButton = spinbotButton,
        strafeButton = strafeButton,
        speedHackButton = speedHackButton,
        bunnyHopButton = bunnyHopButton,
        fillColorPreview = fillColorPreview,
        outlineColorPreview = outlineColorPreview,
        forcefieldToggle = forcefieldToggle,
        namesToggle = namesToggle,
        distanceToggle = distanceToggle,
        glowColorPreview = glowColorPreview,
        glowRangeValue = glowRangeValue,
        tracersToggle = tracersToggle,
        pingToggle = pingToggle,
        fpsToggle = fpsToggle,
        crosshairColorPreview = crosshairColorPreview,
        hitMarkerColorPreview = hitMarkerColorPreview
    }
    
    return guiElements
end

-- Основная логика инициализации
local function initialize()
    -- Инициализация античита
    pcall(AntiCheatBypass.Initialize)
    
    setupGlobalInputHandlers()
    setupPlayerHandlers()
    
    local welcomeFrame, startButton, rotationConnection = createWelcomeScreen()
    
    tweenPosition(welcomeFrame, UDim2.new(0.5, 0, 0.5, 0), 0.8)
    
    local connection
    connection = startButton.MouseButton1Click:Connect(function()
        playBellSound()
        
        local clickTween = TweenService:Create(startButton, TweenInfo.new(0.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0.38, 0, 0.11, 0)
        })
        clickTween:Play()
        
        wait(0.1)
        
        local releaseTween = TweenService:Create(startButton, TweenInfo.new(0.2, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
            Size = UDim2.new(0.4, 0, 0.12, 0)
        })
        releaseTween:Play()
        
        connection:Disconnect()
        if rotationConnection then
            rotationConnection:Disconnect()
        end
        
        wait(0.5)
        
        tweenPosition(welcomeFrame, UDim2.new(0.5, 0, -0.6, 0), 0.8, function()
            welcomeScreen:Destroy()
            welcomeShown = true
            
            createMainGUI()
            
            applyNightSettings()
            removeAnimations()
            createFOVCircle()
            saveOriginalFOV()
            
            print("✅ VinScript успешно загружен!")
            print("🛡️ Anti-Cheat Bypass активирован!")
            print("✨ Новый дизайн с вращающимися элементами!")
            print("🎨 Добавлены новые визуальные функции: Custom Sky, Crosshair, Hit Marker, X-Ray!")
            print("🔄 Обновления: Jump Circles в стороны, Bullet Tracers ниже, Forcefield в Chams")

            -- Обработчики для кнопок COMBAT
            guiElements.aimbotButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.aimbotButton)
                isAimbotEnabled = not isAimbotEnabled
                updateButtonTextColor(guiElements.aimbotButton, isAimbotEnabled)
                showNotification("Aimbot " .. (isAimbotEnabled and "Enabled!" or "Disabled!"))
            end)
            
            guiElements.fovButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.fovButton)
                isFOVEnabled = not isFOVEnabled
                updateButtonTextColor(guiElements.fovButton, isFOVEnabled)
                updateFOV()
            end)
            
            guiElements.triggerButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.triggerButton)
                if isTriggerBotEnabled then
                    stopTriggerBot()
                else
                    startTriggerBot()
                end
                updateButtonTextColor(guiElements.triggerButton, isTriggerBotEnabled)
            end)
            
            -- Обработчики для кнопок VISUAL
            guiElements.chamsButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.chamsButton)
                isChamsEnabled = not isChamsEnabled
                updateButtonTextColor(guiElements.chamsButton, isChamsEnabled)
                updateChams()
                showNotification("Chams " .. (isChamsEnabled and "Enabled!" or "Disabled!"))
            end)
            
            guiElements.glowButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.glowButton)
                isPlayerGlowEnabled = not isPlayerGlowEnabled
                updateButtonTextColor(guiElements.glowButton, isPlayerGlowEnabled)
                togglePlayerGlows()
            end)
            
            guiElements.jumpCirclesButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.jumpCirclesButton)
                if isJumpCirclesEnabled then
                    stopJumpCircles()
                else
                    startJumpCircles()
                end
                updateButtonTextColor(guiElements.jumpCirclesButton, isJumpCirclesEnabled)
            end)
            
            guiElements.hudButton.MouseButton2Click:Connect(function()
                showNotification("HUD Settings - Modules can be dragged around")
            end)
            
            -- NEW VISUAL FEATURES HANDLERS
            guiElements.customSkyButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.customSkyButton)
                if isCustomSkyEnabled then
                    disableCustomSky()
                else
                    enableCustomSky()
                end
                updateButtonTextColor(guiElements.customSkyButton, isCustomSkyEnabled)
            end)
            
            guiElements.crosshairButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.crosshairButton)
                crosshairSettings.enabled = not crosshairSettings.enabled
                updateButtonTextColor(guiElements.crosshairButton, crosshairSettings.enabled)
                updateCustomCrosshair()
            end)
            
            guiElements.hitMarkerButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.hitMarkerButton)
                hitMarkerSettings.enabled = not hitMarkerSettings.enabled
                updateButtonTextColor(guiElements.hitMarkerButton, hitMarkerSettings.enabled)
                updateHitMarker()
            end)
            
            guiElements.xrayButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.xrayButton)
                if isXRayEnabled then
                    disableXRay()
                else
                    enableXRay()
                end
                updateButtonTextColor(guiElements.xrayButton, isXRayEnabled)
            end)
            
            -- Обработчики для кнопок MOVEMENT
            guiElements.spinbotButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.spinbotButton)
                if isSpinBotEnabled then
                    stopSpinBot()
                else
                    startSpinBot()
                end
                updateButtonTextColor(guiElements.spinbotButton, isSpinBotEnabled)
            end)
            
            guiElements.strafeButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.strafeButton)
                if isStrafeEnabled then
                    stopStrafe()
                else
                    startStrafe()
                end
                updateButtonTextColor(guiElements.strafeButton, isStrafeEnabled)
            end)
            
            guiElements.speedHackButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.speedHackButton)
                if isSpeedHackEnabled then
                    stopSpeedHack()
                else
                    startSpeedHack()
                end
                updateButtonTextColor(guiElements.speedHackButton, isSpeedHackEnabled)
            end)
            
            guiElements.bunnyHopButton.MouseButton1Click:Connect(function()
                animateButtonClick(guiElements.bunnyHopButton)
                if isBunnyHopEnabled then
                    stopBunnyHop()
                else
                    startBunnyHop()
                end
                updateButtonTextColor(guiElements.bunnyHopButton, isBunnyHopEnabled)
            end)
            
            -- Обработчики для настроек Aimbot
            guiElements.aimbotButton.MouseButton2Click:Connect(function()
                toggleFunctionSettings("AimbotButton", guiElements.mainFrame)
            end)
            
            guiElements.tracersToggle.MouseButton1Click:Connect(function()
                if aimbotSettings.tracers then
                    stopTracers()
                else
                    startTracers()
                end
                guiElements.tracersToggle.BackgroundColor3 = aimbotSettings.tracers and GUI_COLORS.enabled or GUI_COLORS.disabled
            end)
            
            -- Обработчики для настроек Chams
            guiElements.chamsButton.MouseButton2Click:Connect(function()
                toggleFunctionSettings("ChamsButton", guiElements.visualFrame)
            end)
            
            guiElements.fillColorPreview.MouseButton1Click:Connect(function()
                createColorPicker(guiElements.fillColorPreview, chamsSettings.fillColor, function(newColor)
                    chamsSettings.fillColor = newColor
                    guiElements.fillColorPreview.BackgroundColor3 = newColor
                    updateChams()
                    showNotification("Fill color updated!")
                end)
            end)
            
            guiElements.outlineColorPreview.MouseButton1Click:Connect(function()
                createColorPicker(guiElements.outlineColorPreview, chamsSettings.outlineColor, function(newColor)
                    chamsSettings.outlineColor = newColor
                    guiElements.outlineColorPreview.BackgroundColor3 = newColor
                    updateChams()
                    showNotification("Outline color updated!")
                end)
            end)
            
            guiElements.forcefieldToggle.MouseButton1Click:Connect(function()
                chamsSettings.forcefield = not chamsSettings.forcefield
                guiElements.forcefieldToggle.BackgroundColor3 = chamsSettings.forcefield and GUI_COLORS.enabled or GUI_COLORS.disabled
                updateChams()
                showNotification("Forcefield " .. (chamsSettings.forcefield and "Enabled!" or "Disabled!"))
            end)
            
            guiElements.namesToggle.MouseButton1Click:Connect(function()
                chamsSettings.showNames = not chamsSettings.showNames
                guiElements.namesToggle.BackgroundColor3 = chamsSettings.showNames and GUI_COLORS.enabled or GUI_COLORS.disabled
                updateNameAndDistanceLabels()
                showNotification("Names " .. (chamsSettings.showNames and "Enabled!" or "Disabled!"))
            end)
            
            guiElements.distanceToggle.MouseButton1Click:Connect(function()
                chamsSettings.showDistance = not chamsSettings.showDistance
                guiElements.distanceToggle.BackgroundColor3 = chamsSettings.showDistance and GUI_COLORS.enabled or GUI_COLORS.disabled
                updateNameAndDistanceLabels()
                showNotification("Distance " .. (chamsSettings.showDistance and "Enabled!" or "Disabled!"))
            end)
            
            -- Обработчики для настроек Player Glow
            guiElements.glowButton.MouseButton2Click:Connect(function()
                toggleFunctionSettings("GlowButton", guiElements.visualFrame)
            end)
            
            guiElements.glowColorPreview.MouseButton1Click:Connect(function()
                createColorPicker(guiElements.glowColorPreview, glowSettings.color, function(newColor)
                    glowSettings.color = newColor
                    guiElements.glowColorPreview.BackgroundColor3 = newColor
                    updatePlayerGlows()
                    showNotification("Glow color updated!")
                end)
            end)
            
            -- Обработчики для настроек HUD (Модули)
            guiElements.hudButton.MouseButton2Click:Connect(function()
                toggleFunctionSettings("HUDButton", guiElements.visualFrame)
            end)
            
            guiElements.pingToggle.MouseButton1Click:Connect(function()
                isPingDisplayEnabled = not isPingDisplayEnabled
                guiElements.pingToggle.BackgroundColor3 = isPingDisplayEnabled and GUI_COLORS.enabled or GUI_COLORS.disabled
                if isPingDisplayEnabled then
                    createPingDisplay()
                elseif pingDisplay then
                    pingDisplay:Destroy()
                    pingDisplay = nil
                end
                showNotification("Ping Display " .. (isPingDisplayEnabled and "Enabled!" or "Disabled!"))
            end)
            
            guiElements.fpsToggle.MouseButton1Click:Connect(function()
                isFPSDisplayEnabled = not isFPSDisplayEnabled
                guiElements.fpsToggle.BackgroundColor3 = isFPSDisplayEnabled and GUI_COLORS.enabled or GUI_COLORS.disabled
                if isFPSDisplayEnabled then
                    createFPSDisplay()
                elseif fpsDisplay then
                    fpsDisplay:Destroy()
                    fpsDisplay = nil
                end
                showNotification("FPS Display " .. (isFPSDisplayEnabled and "Enabled!" or "Disabled!"))
            end)
            
            -- Обработчики для настроек TriggerBot
            guiElements.triggerButton.MouseButton2Click:Connect(function()
                toggleFunctionSettings("TriggerButton", guiElements.mainFrame)
            end)
            
            -- Обработчики для настроек Custom Crosshair
            guiElements.crosshairButton.MouseButton2Click:Connect(function()
                toggleFunctionSettings("CrosshairButton", guiElements.visualFrame)
            end)
            
            guiElements.crosshairColorPreview.MouseButton1Click:Connect(function()
                createColorPicker(guiElements.crosshairColorPreview, crosshairSettings.color, function(newColor)
                    crosshairSettings.color = newColor
                    guiElements.crosshairColorPreview.BackgroundColor3 = newColor
                    updateCustomCrosshair()
                    showNotification("Crosshair color updated!")
                end)
            end)
            
            -- Обработчики для настроек Hit Marker
            guiElements.hitMarkerButton.MouseButton2Click:Connect(function()
                toggleFunctionSettings("HitMarkerButton", guiElements.visualFrame)
            end)
            
            guiElements.hitMarkerColorPreview.MouseButton1Click:Connect(function()
                createColorPicker(guiElements.hitMarkerColorPreview, hitMarkerSettings.color, function(newColor)
                    hitMarkerSettings.color = newColor
                    guiElements.hitMarkerColorPreview.BackgroundColor3 = newColor
                    updateHitMarker()
                    showNotification("Hit Marker color updated!")
                end)
            end)
        end)
    end)
end

-- Запуск скрипта
initialize()