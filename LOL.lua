local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

-- Безопасное получение LocalPlayer и PlayerGui
local localPlayer = Players.LocalPlayer
if not localPlayer then
    repeat task.wait() until Players.LocalPlayer
    localPlayer = Players.LocalPlayer
end
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Безопасная очистка старого интерфейса
pcall(function()
    local parentTarget = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    if parentTarget and parentTarget:FindFirstChild("RainHub") then
        parentTarget.RainHub:Destroy()
    end
    if playerGui:FindFirstChild("RainHub") then
        playerGui.RainHub:Destroy()
    end
end)

local MainFont = Enum.Font.SourceSansBold
local UNIVERSE_IMAGE_ID = "rbxassetid://7072718306"

_G.ChillSound = nil
_G.ChillVolume = 1

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RainHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true

pcall(function()
    if typeof(gethui) == "function" then
        ScreenGui.Parent = gethui()
    else
        ScreenGui.Parent = game:GetService("CoreGui")
    end
end)

if not ScreenGui.Parent then
    ScreenGui.Parent = playerGui
end

local themeColor1 = Color3.fromRGB(168, 85, 247)
local themeColor2 = Color3.fromRGB(126, 34, 206)
local isRainbow = false
local currentLang = "RU"

-- Глобальные переменные MM2
_G.ZeusMM2Aimbot = false
_G.AimbotThroughWalls = false 
_G.AimbotFOV = 120
_G.ShowFOVCircle = true
_G.AutoMurderer = false
_G.AutoSheriff = false
_G.MM2Godmode = false

-- ==========================================
-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ И ДЕТЕКЦИЯ MM2
-- ==========================================

local function getPlayerWeapons(p)
    local hasKnife, hasGun = false, false
    if not p then return hasKnife, hasGun end

    local function checkContainer(container)
        if not container then return end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                local name = item.Name:lower()
                if name:find("knife") or name:find("blade") or name:find("dagger") or name == "knife" or item:FindFirstChild("KnifeScript") then
                    hasKnife = true
                elseif name:find("gun") or name:find("revolver") or name:find("pistol") or name == "gun" or name == "revolver" or item:FindFirstChild("GunScript") then
                    hasGun = true
                end
            end
        end
    end

    checkContainer(p.Character)
    checkContainer(p:FindFirstChild("Backpack"))
    return hasKnife, hasGun
end

local infJumpConn = nil
local function setupInfJump()
    if not infJumpConn then
        infJumpConn = UserInputService.JumpRequest:Connect(function()
            if (_G.InfJump or _G.FurInfJ) and localPlayer.Character then
                local hum = localPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)
    end
end
setupInfJump()

-- ==========================================
-- ОКНО ВВОДА КЛЮЧА И ЗАГРУЗКИ
-- ==========================================
local KeySystemGui = Instance.new("Frame", ScreenGui)
KeySystemGui.Size = UDim2.new(0, 380, 0, 220)
KeySystemGui.Position = UDim2.new(0.5, -190, 0.5, -110)
KeySystemGui.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
KeySystemGui.BackgroundTransparency = 0.05
KeySystemGui.ClipsDescendants = true
Instance.new("UICorner", KeySystemGui).CornerRadius = UDim.new(0, 12)

local KeyStroke = Instance.new("UIStroke", KeySystemGui)
KeyStroke.Thickness = 2
KeyStroke.Color = themeColor1

local KeyTitle = Instance.new("TextLabel", KeySystemGui)
KeyTitle.Size = UDim2.new(1, 0, 0, 40)
KeyTitle.Position = UDim2.new(0, 0, 0, 15)
KeyTitle.Text = "RAIN HUB | KEY SYSTEM"
KeyTitle.Font = MainFont
KeyTitle.TextSize = 18
KeyTitle.TextColor3 = Color3.fromRGB(240, 240, 240)
KeyTitle.BackgroundTransparency = 1

local KeyBox = Instance.new("TextBox", KeySystemGui)
KeyBox.Size = UDim2.new(0, 320, 0, 42)
KeyBox.Position = UDim2.new(0.5, -160, 0, 70)
KeyBox.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
KeyBox.PlaceholderText = "Enter Key (Rain)..."
KeyBox.Text = ""
KeyBox.Font = MainFont
KeyBox.TextSize = 14
KeyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", KeyBox).CornerRadius = UDim.new(0, 8)
local BoxSt = Instance.new("UIStroke", KeyBox)
BoxSt.Thickness = 1
BoxSt.Color = Color3.fromRGB(50, 50, 50)

local SubmitBtn = Instance.new("TextButton", KeySystemGui)
SubmitBtn.Size = UDim2.new(0, 320, 0, 42)
SubmitBtn.Position = UDim2.new(0.5, -160, 0, 130)
SubmitBtn.BackgroundColor3 = themeColor1
SubmitBtn.Text = "CHECK KEY"
SubmitBtn.Font = MainFont
SubmitBtn.TextSize = 14
SubmitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", SubmitBtn).CornerRadius = UDim.new(0, 8)

local StatusKeyLabel = Instance.new("TextLabel", KeySystemGui)
StatusKeyLabel.Size = UDim2.new(1, 0, 0, 20)
StatusKeyLabel.Position = UDim2.new(0, 0, 0, 185)
StatusKeyLabel.BackgroundTransparency = 1
StatusKeyLabel.Font = MainFont
StatusKeyLabel.TextSize = 12
StatusKeyLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
StatusKeyLabel.Text = ""

-- PRE-LOAD MENU
local PreLoadGui = Instance.new("Frame", ScreenGui)
PreLoadGui.Size = UDim2.new(0, 380, 0, 220)
PreLoadGui.Position = UDim2.new(0.5, -190, 0.5, -110)
PreLoadGui.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
PreLoadGui.BackgroundTransparency = 0.1
PreLoadGui.ClipsDescendants = true
PreLoadGui.Visible = false
Instance.new("UICorner", PreLoadGui).CornerRadius = UDim.new(0, 12)

local PreLoadStroke = Instance.new("UIStroke", PreLoadGui)
PreLoadStroke.Thickness = 2
PreLoadStroke.Color = themeColor1

local PreLoadBgImage = Instance.new("ImageLabel", PreLoadGui)
PreLoadBgImage.Size = UDim2.new(1, 0, 1, 0)
PreLoadBgImage.BackgroundTransparency = 1
PreLoadBgImage.Image = UNIVERSE_IMAGE_ID
PreLoadBgImage.ScaleType = Enum.ScaleType.Crop
PreLoadBgImage.ImageTransparency = 0.4
PreLoadBgImage.ZIndex = 0

local PreLoadTitle = Instance.new("TextLabel", PreLoadGui)
PreLoadTitle.Size = UDim2.new(1, 0, 0, 40)
PreLoadTitle.Position = UDim2.new(0, 0, 0, 25)
PreLoadTitle.Text = "RAIN HUB | READY"
PreLoadTitle.Font = MainFont
PreLoadTitle.TextSize = 20
PreLoadTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
PreLoadTitle.BackgroundTransparency = 1
PreLoadTitle.ZIndex = 2

local StartLoadBtn = Instance.new("TextButton", PreLoadGui)
StartLoadBtn.Size = UDim2.new(0, 280, 0, 50)
StartLoadBtn.Position = UDim2.new(0.5, -140, 0, 100)
StartLoadBtn.BackgroundColor3 = themeColor1
StartLoadBtn.Text = "ЗАГРУЗИТЬ / LOAD"
StartLoadBtn.Font = MainFont
StartLoadBtn.TextSize = 16
StartLoadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
StartLoadBtn.ZIndex = 2
Instance.new("UICorner", StartLoadBtn).CornerRadius = UDim.new(0, 8)

-- LOADING BAR
local LoadingFrame = Instance.new("Frame", ScreenGui)
LoadingFrame.Size = UDim2.new(0, 380, 0, 220)
LoadingFrame.Position = UDim2.new(0.5, -190, 0.5, -110)
LoadingFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
LoadingFrame.ClipsDescendants = true
LoadingFrame.Visible = false
Instance.new("UICorner", LoadingFrame).CornerRadius = UDim.new(0, 12)

local LoadStroke = Instance.new("UIStroke", LoadingFrame)
LoadStroke.Thickness = 2
LoadStroke.Color = themeColor1

local LoadLabel = Instance.new("TextLabel", LoadingFrame)
LoadLabel.Size = UDim2.new(1, 0, 0, 30)
LoadLabel.Position = UDim2.new(0, 0, 0.5, -35)
LoadLabel.BackgroundTransparency = 1
LoadLabel.Font = MainFont
LoadLabel.TextSize = 16
LoadLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
LoadLabel.Text = "Loading Rain Hub..."

local LoadBarBg = Instance.new("Frame", LoadingFrame)
LoadBarBg.Size = UDim2.new(0, 300, 0, 8)
LoadBarBg.Position = UDim2.new(0.5, -150, 0.5, 10)
LoadBarBg.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Instance.new("UICorner", LoadBarBg).CornerRadius = UDim.new(1, 0)

local LoadBarFill = Instance.new("Frame", LoadBarBg)
LoadBarFill.Size = UDim2.new(0, 0, 1, 0)
LoadBarFill.BackgroundColor3 = themeColor1
Instance.new("UICorner", LoadBarFill).CornerRadius = UDim.new(1, 0)

-- Основное меню
local MainMenu = Instance.new("Frame", ScreenGui)
MainMenu.Size = UDim2.new(0, 520, 0, 330)
MainMenu.Position = UDim2.new(0.5, -260, 0.5, -165)
MainMenu.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
MainMenu.BackgroundTransparency = 0.1
MainMenu.ClipsDescendants = true
MainMenu.Visible = false
Instance.new("UICorner", MainMenu).CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke", MainMenu)
MainStroke.Thickness = 2

SubmitBtn.MouseButton1Click:Connect(function()
    if KeyBox.Text == "Rain" then
        StatusKeyLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
        StatusKeyLabel.Text = "Success!"
        task.wait(0.3)
        KeySystemGui.Visible = false
        PreLoadGui.Visible = true
    else
        StatusKeyLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
        StatusKeyLabel.Text = "Incorrect Key! (Hint: Rain)"
    end
end)

StartLoadBtn.MouseButton1Click:Connect(function()
    PreLoadGui.Visible = false
    LoadingFrame.Visible = true
    
    LoadBarFill.Size = UDim2.new(0, 0, 1, 0)
    local tween = TweenService:Create(LoadBarFill, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)})
    tween:Play()
    tween.Completed:Wait()
    
    LoadingFrame.Visible = false
    KeySystemGui:Destroy()
    PreLoadGui:Destroy()
    LoadingFrame:Destroy()
    MainMenu.Visible = true
end)

-- ==========================================
-- ЛОКАЛИЗАЦИЯ И ТЕКСТЫ
-- ==========================================
local Loc = {
    Title = {RU = "RAIN HUB", EN = "RAIN HUB"},
    
    TabMM2 = {RU = "Мардер Мистери 2", EN = "Murder Mystery 2"},
    TabFur = {RU = "Фур Инфекшн", EN = "Fur Infection Outbreak"},
    TabUniFun = {RU = "Универсал", EN = "Universal"},
    TabBrook = {RU = "Brookhaven RP", EN = "Brookhaven RP"},
    TabChill = {RU = "Музыка FE", EN = "Music FE"},
    TabAuthors = {RU = "Авторы", EN = "Credits & Devs"},
    TabThemes = {RU = "Настройки стиля", EN = "Settings & Style"},

    MM2_1 = {RU = "Подсветка ролей (ESP)", EN = "Role Highlighting (ESP)"},
    MM2_2 = {RU = "Тактический прицел", EN = "Tactical Crosshair"},
    MM2_3_Off = {RU = "Автонаводка: ВЫКЛ", EN = "Aimbot: OFF"},
    MM2_3_On = {RU = "Автонаводка: ВКЛ", EN = "Aimbot: ON"},
    MM2_Wall_Off = {RU = "Просвет стен: Только видимые", EN = "Wall Check: Visible Only"},
    MM2_Wall_On = {RU = "Просвет стен: Сквозь преграды", EN = "Wall Check: Through Walls"},
    MM2_4 = {RU = "Телепорт к оружию", EN = "Teleport to Dropped Gun"},
    MM2_5 = {RU = "Автоматический сбор монет", EN = "Auto Collect Currency"},
    MM2_6 = {RU = "Максимальное освещение", EN = "Fullbright Environment"},
    MM2_7 = {RU = "Ускорение шага (1.5x)", EN = "WalkSpeed Boost (1.5x)"},
    MM2_8 = {RU = "Сброс скорости по умолчанию", EN = "Reset Standard Speed"},
    MM2_9 = {RU = "Радиус обзора FOV", EN = "Toggle FOV Boundary"},
    MM2_FOV_Slider = {RU = "Настройка радиуса FOV", EN = "FOV Radius Scale"},
    
    -- НОВЫЕ ФУНКЦИИ MM2
    MM2_10_Off = {RU = "Авто-Убийца (Бот): ВЫКЛ", EN = "Auto-Murderer Bot: OFF"},
    MM2_10_On = {RU = "Авто-Убийца (Бот): ВКЛ", EN = "Auto-Murderer Bot: ON"},
    MM2_11_Off = {RU = "Авто-Шериф (Бот): ВЫКЛ", EN = "Auto-Sheriff Bot: OFF"},
    MM2_11_On = {RU = "Авто-Шериф (Бот): ВКЛ", EN = "Auto-Sheriff Bot: ON"},
    MM2_12_Off = {RU = "Бессмертие от ножа: ВЫКЛ", EN = "Godmode (Anti-Knife): OFF"},
    MM2_12_On = {RU = "Бессмертие от ножа: ВКЛ", EN = "Godmode (Anti-Knife): ON"},
    MM2_13 = {RU = "Запустить Музыку на сервер (Boombox)", EN = "Play Server Music (Boombox)"},

    Fur_Fly = {RU = "Полет персонажа (Fly)", EN = "Character Flight Mode"},
    Fur_Noclip = {RU = "Прохождение сквозь стены (Noclip)", EN = "Wall Collision Bypass (Noclip)"},
    Fur_InfJump = {RU = "Бесконечный прыжок (Inf Jump)", EN = "Infinite Air Jump"},
    Fur_Speed = {RU = "Ускоренный бег (Speed Hack)", EN = "Running Speed Boost"},
    Fur_Godmode = {RU = "Бессмертие (Godmode)", EN = "Godmode Protection"},
    Fur_TpLoot = {RU = "Телепортировать весь лут ко мне", EN = "Bring All Loot To Me"},
    Fur_RefreshList = {RU = "Обновить список лута", EN = "Refresh Loot List"},
    Fur_PlayerESP = {RU = "ESP Игроков и зараженных", EN = "Players & Infected ESP"},
    Fur_ItemESP = {RU = "ESP Инструментов и лута", EN = "Tools & Items ESP"},
    Fur_Fullbright = {RU = "Максимальное освещение (Fullbright)", EN = "Fullbright Environment"},
    Fur_Hitboxes = {RU = "Увеличение хитбоксов целей", EN = "Enlarge Target Hitboxes"},
    Fur_FOV = {RU = "Широкий угол обзора (Wide FOV)", EN = "Wide Camera FOV"},
    Fur_FPS = {RU = "Оптимизация FPS (FPS Boost)", EN = "FPS Booster Optimizer"},
    Fur_Btools = {RU = "Инструмент удаления объектов (Btools)", EN = "Object Deleter Tool (Btools)"},

    Brook_1 = {RU = "ТП: Секретное убежище", EN = "TP: Secret Vault"},
    Brook_2 = {RU = "ТП: Крыша финансового центра", EN = "TP: Bank Rooftop"},
    Brook_3 = {RU = "ТП: Медицинский блок", EN = "TP: Medical Ward"},
    Brook_4 = {RU = "ТП: Игровая зона парка", EN = "TP: Park Playground"},
    Brook_5 = {RU = "ТП: Аквазона бассейна", EN = "TP: Swimming Pool Area"},
    Brook_6 = {RU = "Запуск трека #1 (Популярный)", EN = "Play Track #1 (Popular)"},
    Brook_7 = {RU = "Запуск басс-трека #2", EN = "Play Bass Track #2"},
    Brook_8 = {RU = "Остановка всех аудиопотоков", EN = "Stop All Audio Streams"},
    Brook_9 = {RU = "Комплексный буст скорости", EN = "Complex Speed & Jump Boost"},

    UF_Fly = {RU = "Активировать полет (Fly)", EN = "Activate Flight Mode"},
    UF_Invis = {RU = "Режим невидимости персонажа", EN = "Character Invisibility"},
    UF_Deleter = {RU = "Инструмент очистки объектов", EN = "Object Deleter Tool"},
    UF_God = {RU = "Бессмертие (Godmode HP)", EN = "Godmode Protection"},
    UF_Spin = {RU = "Вращение модели (Spinbot)", EN = "Spinbot Rotation"},
    UF_Jump = {RU = "Усиленный прыжок (120)", EN = "Enhanced Jump Power (120)"},
    UF_Speed = {RU = "Динамический спринт (32)", EN = "Dynamic Sprint Boost (32)"},
    UF_Respawn = {RU = "Респаун", EN = "Respawn"},
    UF_Esp = {RU = "Универсальный ESP игроков", EN = "Universal Player ESP"},
    UF_InfJump = {RU = "Многократный прыжок (Inf Jump)", EN = "Infinite Air Jump"},
    UF_Noclip = {RU = "Хождение сквозь стены (Noclip)", EN = "Noclip Collision Bypass"},
    UF_Zoom = {RU = "Расширение дальности камеры", EN = "Extended Camera Zoom"},
    UF_ClickTP = {RU = "Инструмент телепорта кликом", EN = "Click-to-TP Utility"},
    UF_Rainbow = {RU = "Радужный игрок", EN = "Rainbow player"},
    UF_Bhop = {RU = "Автоматический распрыг (Bhop)", EN = "Automatic Bunny Hop"},
    UF_Hitbox = {RU = "Расширение хитбоксов целей", EN = "Target Hitbox Expander"},
    UF_Potato = {RU = "Оптимизация графики (FPS Boost)", EN = "Graphics Potato Optimizer"},
    UF_ResetFun = {RU = "Сброс всех визуальных эффектов", EN = "Reset Visual Effects"},

    Chill_Info = {RU = "Введите идентификатор (ID) или ссылку на трек:", EN = "Enter track ID or media link:"},
    Chill_Placeholder = {RU = "ID или ссылка...", EN = "ID or link..."},
    Chill_Play = {RU = "ВОСПРОИЗВЕСТИ АУДИО", EN = "INITIALIZE PLAYBACK"},
    Chill_Stop = {RU = "ОСТАНОВИТЬ ВОСПРОИЗВЕЩЕНИЕ", EN = "TERMINATE AUDIO"},
    Chill_Vol = {RU = "Уровень громкости потока", EN = "Audio Volume Level"},
    Chill_Status = {RU = "Статус: Ожидание сигнала", EN = "Status: Awaiting Signal"},
    Chill_StatusPlay = {RU = "Статус: Активный поток", EN = "Status: Active Stream"},

    Author_Main = {RU = "Главный автор: xlx663", EN = "The main author: xlx663"},
    Author_Co = {RU = "Код & перевод: padoaap", EN = "Code & Translation: padoaap"},

    Th_1 = {RU = "Стиль: Rainbow", EN = "Style: Rainbow"},
    Th_2 = {RU = "Стиль: Кибернетический Янтарь", EN = "Style: Cyber Amber"},
    Th_3 = {RU = "Стиль: Ультрамарин", EN = "Style: Ultramarine"},
    Th_4 = {RU = "Стиль: Изумрудный Неон", EN = "Style: Emerald Neon"},
    Th_5 = {RU = "Стиль: Рубиновый Багрянец", EN = "Style: Ruby Crimson"},
    Th_6 = {RU = "Стиль: Королевский Пурпурный", EN = "Style: Royal Purple"},
    Th_7 = {RU = "Стиль: Матричный Зеленый", EN = "Style: Matrix Emerald"},
    Th_8 = {RU = "Язык интерфейса: RU / EN", EN = "Interface Language: RU / EN"},
}

local function T(key)
    if Loc[key] then
        return Loc[key][currentLang] or Loc[key]["EN"]
    end
    return key
end

local CrosshairGui = Instance.new("Frame", ScreenGui)
CrosshairGui.Size = UDim2.new(0, 24, 0, 24)
CrosshairGui.Position = UDim2.new(0.5, -12, 0.5, -12)
CrosshairGui.BackgroundTransparency = 1
CrosshairGui.Visible = false
CrosshairGui.ZIndex = 100

local CH1 = Instance.new("Frame", CrosshairGui)
CH1.Size = UDim2.new(1, 0, 0, 2)
CH1.Position = UDim2.new(0, 0, 0.5, -1)
CH1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CH1.BorderSizePixel = 0

local CH2 = Instance.new("Frame", CrosshairGui)
CH2.Size = UDim2.new(0, 2, 1, 0)
CH2.Position = UDim2.new(0.5, -1, 0, 0)
CH2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
CH2.BorderSizePixel = 0

local CHCenter = Instance.new("Frame", CrosshairGui)
CHCenter.Size = UDim2.new(0, 4, 0, 4)
CHCenter.Position = UDim2.new(0.5, -2, 0.5, -2)
CHCenter.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CHCenter.BorderSizePixel = 0
Instance.new("UICorner", CHCenter).CornerRadius = UDim.new(1, 0)

local FOVCircleGui = Instance.new("Frame", ScreenGui)
FOVCircleGui.Size = UDim2.new(0, _G.AimbotFOV * 2, 0, _G.AimbotFOV * 2)
FOVCircleGui.Position = UDim2.new(0.5, -_G.AimbotFOV, 0.5, -_G.AimbotFOV)
FOVCircleGui.BackgroundTransparency = 1
FOVCircleGui.Visible = false
FOVCircleGui.ZIndex = 99
Instance.new("UICorner", FOVCircleGui).CornerRadius = UDim.new(1, 0)

local FOVStroke = Instance.new("UIStroke", FOVCircleGui)
FOVStroke.Thickness = 1.5
FOVStroke.Transparency = 0.3

-- ==========================================
-- AIMBOT & BOT LOOPS
-- ==========================================
task.spawn(function()
    while task.wait(0.1) do
        pcall(function()
            local cam = Workspace.CurrentCamera
            local localChar = localPlayer.Character
            if not localChar or not localChar:FindFirstChild("HumanoidRootPart") then return end
            
            local localHasKnife, localHasGun = getPlayerWeapons(localPlayer)

            -- Зевс Аимбот (классика)
            if _G.ZeusMM2Aimbot then
                local nearestTarget = nil
                local shortestDist = math.huge
                
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= localPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        local pChar = p.Character
                        local pHasKnife, pHasGun = getPlayerWeapons(p)
                        local isTargetValid = false
                        
                        if localHasKnife then
                            if not pHasKnife then isTargetValid = true end
                        else
                            if pHasKnife then isTargetValid = true end
                        end
                        
                        if isTargetValid then
                            local targetPart = pChar.HumanoidRootPart
                            local isVisible = true
                            
                            if not _G.AimbotThroughWalls then
                                local origin = cam.CFrame.Position
                                local direction = targetPart.Position - origin
                                local rayParams = RaycastParams.new()
                                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                                rayParams.FilterDescendantsInstances = {localChar, pChar}
                                rayParams.IgnoreWater = true
                                local result = Workspace:Raycast(origin, direction, rayParams)
                                if result then isVisible = false end
                            end
                            
                            if isVisible then
                                local pos, onScreen = cam:WorldToViewportPoint(targetPart.Position)
                                if onScreen then
                                    local screenCenter = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                                    local targetScreenPos = Vector2.new(pos.X, pos.Y)
                                    local dist = (targetScreenPos - screenCenter).Magnitude
                                    
                                    if dist <= _G.AimbotFOV and dist < shortestDist then
                                        shortestDist = dist
                                        nearestTarget = targetPart
                                    end
                                end
                            end
                        end
                    end
                end
                
                if nearestTarget then
                    cam.CFrame = CFrame.new(cam.CFrame.Position, nearestTarget.Position)
                end
            end

            -- АВТО-УБИЙЦА
            if _G.AutoMurderer and localHasKnife then
                local bp = localPlayer:FindFirstChild("Backpack")
                local knifeTool = (bp and bp:FindFirstChild("Knife")) or localChar:FindFirstChild("Knife")
                if knifeTool and bp then localChar.Humanoid:EquipTool(knifeTool) end

                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= localPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        local hum = p.Character:FindFirstChild("Humanoid")
                        local pKnife = getPlayerWeapons(p)
                        if hum and hum.Health > 0 and not pKnife then
                            -- Летим к игроку и атакуем
                            localChar.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 2)
                            local throwRemote = ReplicatedStorage:FindFirstChild("Throw", true) or ReplicatedStorage:FindFirstChild("Slash", true)
                            if throwRemote and throwRemote:IsA("RemoteEvent") then
                                throwRemote:FireServer(p.Character.HumanoidRootPart.Position)
                            end
                            -- Запасной клик
                            if knifeTool then knifeTool:Activate() end
                            break
                        end
                    end
                end
            end

            -- АВТО-ШЕРИФ
            if _G.AutoSheriff and localHasGun then
                local murderer = nil
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= localPlayer then
                        local pKnife, _ = getPlayerWeapons(p)
                        if pKnife and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                            murderer = p
                            break
                        end
                    end
                end

                if murderer then
                    local mRoot = murderer.Character.HumanoidRootPart
                    local shootRemote = ReplicatedStorage:FindFirstChild("ShootGun", true)
                    if shootRemote and shootRemote:IsA("RemoteFunction") then
                        shootRemote:InvokeServer(1, mRoot.Position, "ah")
                    end
                end
            end

            -- БЕССМЕРТИЕ ОТ НОЖА
            if _G.MM2Godmode then
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= localPlayer and p.Character then
                        local pKnife = getPlayerWeapons(p)
                        if pKnife then
                            -- Удаляем TouchInterest у ножа убийцы, чтобы он не мог нанести урон
                            for _, v in ipairs(p.Character:GetDescendants()) do
                                if v:IsA("TouchTransmitter") then
                                    v:Destroy()
                                end
                            end
                        end
                    end
                end
            end

        end)
    end
end)

local ParticleFolder = Instance.new("Folder", MainMenu)
ParticleFolder.Name = "BackgroundParticles"
local particles = {}

for i = 1, 40 do
    local dot = Instance.new("Frame", ParticleFolder)
    dot.Size = UDim2.new(0, math.random(4, 10), 0, math.random(4, 10))
    dot.Position = UDim2.new(math.random(), 0, -0.1, math.random(0, 330))
    dot.BackgroundTransparency = math.random(4, 8) / 10
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    table.insert(particles, {
        frame = dot,
        speed = math.random(15, 35) / 10000,
        xOffset = math.random(-3, 3) / 1000,
        xPos = math.random(),
        yPos = math.random()
    })
end

local TopBar = Instance.new("Frame", MainMenu)
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
TopBar.BackgroundTransparency = 0.1
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(1, -150, 1, 0)
Title.Position = UDim2.new(0, 16, 0, 0)
Title.Text = T("Title")
Title.Font = MainFont
Title.TextSize = 16
Title.TextColor3 = Color3.fromRGB(240, 240, 240)
Title.BackgroundTransparency = 1
Title.TextXAlignment = Enum.TextXAlignment.Left

local StatsLabel = Instance.new("TextLabel", TopBar)
StatsLabel.Size = UDim2.new(0, 130, 1, 0)
StatsLabel.Position = UDim2.new(1, -140, 0, 0)
StatsLabel.Font = MainFont
StatsLabel.TextSize = 12
StatsLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
StatsLabel.BackgroundTransparency = 1
StatsLabel.TextXAlignment = Enum.TextXAlignment.Right

task.spawn(function()
    while true do
        pcall(function()
            local fps = math.round(1 / RunService.RenderStepped:Wait())
            local ping = 0
            pcall(function() ping = math.round(localPlayer:GetNetworkPing() * 1000) end)
            StatsLabel.Text = "FPS: " .. fps .. " | Ping: " .. ping .. "ms"
        end)
        task.wait(0.8)
    end
end)

local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainMenu.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainMenu.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local ToggleCircle = Instance.new("TextButton", ScreenGui)
ToggleCircle.Size = UDim2.new(0, 48, 0, 48)
ToggleCircle.Position = UDim2.new(0.95, -55, 0.5, -24)
ToggleCircle.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ToggleCircle.Text = "R"
ToggleCircle.Font = MainFont
ToggleCircle.TextSize, ToggleCircle.TextColor3 = 24, Color3.fromRGB(168, 85, 247)
ToggleCircle.ZIndex = 50
Instance.new("UICorner", ToggleCircle).CornerRadius = UDim.new(1, 0)
local ToggleStroke = Instance.new("UIStroke", ToggleCircle)
ToggleStroke.Thickness = 2

local circleDragging, circleDragInput, circleDragStart, circleStartPos
ToggleCircle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        circleDragging = true
        circleDragStart = input.Position
        circleStartPos = ToggleCircle.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then circleDragging = false end
        end)
    end
end)

ToggleCircle.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        circleDragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == circleDragInput and circleDragging then
        local delta = input.Position - circleDragStart
        ToggleCircle.Position = UDim2.new(circleStartPos.X.Scale, circleStartPos.X.Offset + delta.X, circleStartPos.Y.Scale, circleStartPos.Y.Offset + delta.Y)
    end
end)

RunService.RenderStepped:Connect(function()
    local activeColor = themeColor1
    if isRainbow then
        local hue = tick() % 5 / 5
        activeColor = Color3.fromHSV(hue, 1, 1)
    else
        local sine = (math.sin(tick() * 3) + 1) / 2
        activeColor = themeColor1:Lerp(themeColor2, sine)
    end
    
    if MainStroke then MainStroke.Color = activeColor end
    if ToggleStroke then ToggleStroke.Color = activeColor end
    ToggleCircle.TextColor3 = activeColor
    CHCenter.BackgroundColor3 = activeColor
    FOVStroke.Color = activeColor

    FOVCircleGui.Size = UDim2.new(0, _G.AimbotFOV * 2, 0, _G.AimbotFOV * 2)
    FOVCircleGui.Position = UDim2.new(0.5, -_G.AimbotFOV, 0.5, -_G.AimbotFOV)
    FOVCircleGui.Visible = _G.ZeusMM2Aimbot and _G.ShowFOVCircle

    for _, p in ipairs(particles) do
        p.yPos = p.yPos + p.speed
        p.xPos = p.xPos + p.xOffset
        if p.yPos > 1.1 then p.yPos = -0.1 p.xPos = math.random() end
        if p.xPos > 1.0 or p.xPos < 0.0 then p.xOffset = -p.xOffset end
        p.frame.Position = UDim2.new(p.xPos, 0, p.yPos, 0)
        p.frame.BackgroundColor3 = activeColor
    end
end)

local isMinimized = false
ToggleCircle.MouseButton1Click:Connect(function()
    if circleDragging then return end
    isMinimized = not isMinimized
    if isMinimized then
        TweenService:Create(MainMenu, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)}):Play()
    else
        TweenService:Create(MainMenu, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 520, 0, 330)}):Play()
    end
end)

local Sidebar = Instance.new("ScrollingFrame", MainMenu)
Sidebar.Size = UDim2.new(0, 140, 1, -56)
Sidebar.Position = UDim2.new(0, 10, 0, 44)
Sidebar.BackgroundTransparency = 1
Sidebar.ScrollBarThickness = 2
Sidebar.ClipsDescendants = true
local SidebarLayout = Instance.new("UIListLayout", Sidebar)
SidebarLayout.Padding = UDim.new(0, 6)

local ContentContainer = Instance.new("ScrollingFrame", MainMenu)
ContentContainer.Size = UDim2.new(1, -160, 1, -56)
ContentContainer.Position = UDim2.new(0, 155, 0, 44)
ContentContainer.BackgroundTransparency = 1
ContentContainer.ScrollBarThickness = 4
ContentContainer.ClipsDescendants = true
local ContentLayout = Instance.new("UIListLayout", ContentContainer)
ContentLayout.Padding = UDim.new(0, 8)

local function ClearContent()
    for _, child in pairs(ContentContainer:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
end

local function CreateButton(textKey, callback)
    local Btn = Instance.new("TextButton", ContentContainer)
    Btn.Size = UDim2.new(1, -6, 0, 36)
    Btn.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    Btn.Text = T(textKey)
    Btn.Font = MainFont
    Btn.TextSize = 13
    Btn.TextColor3 = Color3.fromRGB(240, 240, 240)
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
    
    local BStroke = Instance.new("UIStroke", Btn)
    BStroke.Thickness = 1
    BStroke.Color = Color3.fromRGB(50, 50, 50)

    Btn.MouseEnter:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(35, 35, 35)}):Play()
        BStroke.Color = themeColor1
    end)
    Btn.MouseLeave:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(18, 18, 18)}):Play()
        BStroke.Color = Color3.fromRGB(50, 50, 50)
    end)
    Btn.MouseButton1Click:Connect(callback)
    return Btn
end

local function CreateStateButton(textKeyOff, textKeyOn, getState, callback)
    local Btn = Instance.new("TextButton", ContentContainer)
    Btn.Size = UDim2.new(1, -6, 0, 36)
    Btn.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    
    local function updateText()
        local state = getState()
        Btn.Text = state and T(textKeyOn) or T(textKeyOff)
    end
    updateText()
    
    Btn.Font = MainFont
    Btn.TextSize = 13
    Btn.TextColor3 = Color3.fromRGB(240, 240, 240)
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
    
    local BStroke = Instance.new("UIStroke", Btn)
    BStroke.Thickness = 1
    BStroke.Color = Color3.fromRGB(50, 50, 50)

    Btn.MouseEnter:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(35, 35, 35)}):Play()
        BStroke.Color = themeColor1
    end)
    Btn.MouseLeave:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(18, 18, 18)}):Play()
        BStroke.Color = Color3.fromRGB(50, 50, 50)
    end)
    
    Btn.MouseButton1Click:Connect(function()
        callback()
        updateText()
    end)
    return Btn
end

local function CreateSlider(textKey, minVal, maxVal, getVal, setVal)
    local Container = Instance.new("Frame", ContentContainer)
    Container.Size = UDim2.new(1, -6, 0, 54)
    Container.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    Instance.new("UICorner", Container).CornerRadius = UDim.new(0, 8)
    local CStroke = Instance.new("UIStroke", Container)
    CStroke.Thickness = 1
    CStroke.Color = Color3.fromRGB(50, 50, 50)

    local Label = Instance.new("TextLabel", Container)
    Label.Size = UDim2.new(1, -12, 0, 22)
    Label.Position = UDim2.new(0, 8, 0, 4)
    Label.BackgroundTransparency = 1
    Label.Font = MainFont
    Label.TextSize = 13
    Label.TextColor3 = Color3.fromRGB(240, 240, 240)
    Label.TextXAlignment = Enum.TextXAlignment.Left

    local function updateLabel()
        Label.Text = T(textKey) .. ": " .. string.format("%.1f", getVal())
    end
    updateLabel()

    local Track = Instance.new("Frame", Container)
    Track.Size = UDim2.new(1, -24, 0, 6)
    Track.Position = UDim2.new(0, 12, 0, 34)
    Track.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

    local Knob = Instance.new("Frame", Track)
    Knob.Size = UDim2.new(0, 14, 0, 14)
    Knob.Position = UDim2.new(math.clamp((getVal() - minVal) / (maxVal - minVal), 0, 1), -7, 0.5, -7)
    Knob.BackgroundColor3 = themeColor1
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

    local draggingSlider = false
    Knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
        end
    end)
    Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            local pos = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
            local newVal = minVal + pos * (maxVal - minVal)
            setVal(newVal)
            Knob.Position = UDim2.new(pos, -7, 0.5, -7)
            updateLabel()
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local pos = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
            local newVal = minVal + pos * (maxVal - minVal)
            setVal(newVal)
            Knob.Position = UDim2.new(pos, -7, 0.5, -7)
            updateLabel()
        end
    end)
end

-- ==========================================
-- УПРАВЛЕНИЕ ПОДКЛЮЧЕНИЯМИ
-- ==========================================
local globalConnections = {
    Noclip = nil,
    FurNoclip = nil,
    Speed = nil,
    God = nil,
}

local activeThreads = {
    AutoCoins = false,
    RainbowSkin = false,
    Bhop = false
}

local Tabs = {}
local activeTabFunc = nil

Tabs["TabMM2"] = function()
    -- Основные функции
    CreateStateButton("MM2_10_Off", "MM2_10_On", function() return _G.AutoMurderer end, function() _G.AutoMurderer = not _G.AutoMurderer end)
    CreateStateButton("MM2_11_Off", "MM2_11_On", function() return _G.AutoSheriff end, function() _G.AutoSheriff = not _G.AutoSheriff end)
    CreateStateButton("MM2_12_Off", "MM2_12_On", function() return _G.MM2Godmode end, function() _G.MM2Godmode = not _G.MM2Godmode end)
    
    -- БУМБОКС (Серверная Музыка)
    local BoomboxInput = Instance.new("TextBox", ContentContainer)
    BoomboxInput.Size = UDim2.new(1, -6, 0, 36)
    BoomboxInput.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    BoomboxInput.PlaceholderText = "Music ID для сервера..."
    BoomboxInput.Text = ""
    BoomboxInput.Font = MainFont
    BoomboxInput.TextSize = 13
    BoomboxInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", BoomboxInput).CornerRadius = UDim.new(0, 8)
    local BBStroke = Instance.new("UIStroke", BoomboxInput)
    BBStroke.Thickness = 1
    BBStroke.Color = Color3.fromRGB(50, 50, 50)

    CreateButton("MM2_13", function()
        local id = tonumber(BoomboxInput.Text)
        if id then
            pcall(function()
                -- Поиск бумбокса и отправка звука на весь сервер
                local radioRemote = ReplicatedStorage:FindFirstChild("UpdateRadio", true) or ReplicatedStorage:FindFirstChild("PlayAudio", true)
                if radioRemote and radioRemote:IsA("RemoteEvent") then
                    radioRemote:FireServer(id)
                else
                    -- Ищем бумбокс у любого игрока/у себя и перехватываем
                    for _, p in pairs(Players:GetPlayers()) do
                        local bp = p:FindFirstChild("Backpack")
                        local char = p.Character
                        local radio = (char and char:FindFirstChild("Radio")) or (bp and bp:FindFirstChild("Radio"))
                        if radio then
                            local remote = radio:FindFirstChildOfClass("RemoteEvent")
                            if remote then
                                remote:FireServer("Play", id)
                            end
                        end
                    end
                end
            end)
        end
    end)

    -- Стандартные MM2 функции
    CreateButton("MM2_1", function()
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= localPlayer and v.Character then
                local char = v.Character
                if not char:FindFirstChild("MM2_ESP") then
                    local hl = Instance.new("Highlight", char)
                    hl.Name, hl.FillColor = "MM2_ESP", Color3.fromRGB(0, 255, 0)
                    task.spawn(function()
                        while char and char.Parent do
                            local hasKnife, hasGun = getPlayerWeapons(v)
                            if hasKnife then hl.FillColor = Color3.fromRGB(255, 0, 0)
                            elseif hasGun then hl.FillColor = Color3.fromRGB(0, 100, 255)
                            else hl.FillColor = Color3.fromRGB(0, 255, 0) end
                            task.wait(1)
                        end
                    end)
                end
            end
        end
    end)
    CreateButton("MM2_2", function() CrosshairGui.Visible = not CrosshairGui.Visible end)
    CreateButton("MM2_6", function() Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows = 2, 14, false end)
    
    CreateButton("MM2_9", function() _G.ShowFOVCircle = not _G.ShowFOVCircle end)
    CreateStateButton("MM2_3_Off", "MM2_3_On", function() return _G.ZeusMM2Aimbot end, function() _G.ZeusMM2Aimbot = not _G.ZeusMM2Aimbot end)
    CreateStateButton("MM2_Wall_Off", "MM2_Wall_On", function() return _G.AimbotThroughWalls end, function() _G.AimbotThroughWalls = not _G.AimbotThroughWalls end)
    CreateSlider("MM2_FOV_Slider", 20, 400, function() return _G.AimbotFOV end, function(val) _G.AimbotFOV = val end)
    
    CreateButton("MM2_7", function()
        local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 24 end
    end)
    CreateButton("MM2_8", function()
        local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end)
    CreateButton("MM2_4", function()
        local drop = Workspace:FindFirstChild("GunDrop", true)
        if drop and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
            localPlayer.Character.HumanoidRootPart.CFrame = drop.CFrame + Vector3.new(0, 3, 0)
        end
    end)
    CreateButton("MM2_5", function()
        activeThreads.AutoCoins = not activeThreads.AutoCoins
        if activeThreads.AutoCoins then
            task.spawn(function()
                while activeThreads.AutoCoins do
                    task.wait(0.2)
                    pcall(function()
                        for _, coin in pairs(Workspace:GetDescendants()) do
                            if coin.Name == "Coin_Server" or coin.Name == "Coin" then
                                if coin:FindFirstChild("TouchInterest") and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                    localPlayer.Character.HumanoidRootPart.CFrame = coin.CFrame
                                end
                            end
                        end
                    end)
                end
            end)
        end
    end)
end

Tabs["TabFur"] = function()
    CreateButton("Fur_Fly", function()
        _G.FurFlyActive = not _G.FurFlyActive
        local char = localPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local root = char.HumanoidRootPart
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        
        if _G.FurFlyActive then
            humanoid.PlatformStand = true
            _G.FurBV = Instance.new("BodyVelocity", root)
            _G.FurBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            _G.FurBV.Velocity = Vector3.new(0, 0, 0)
            _G.FurBG = Instance.new("BodyGyro", root)
            _G.FurBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            _G.FurBG.CFrame = root.CFrame
            _G.FurFlyConn = RunService.RenderStepped:Connect(function()
                pcall(function()
                    local cam = Workspace.CurrentCamera
                    _G.FurBG.CFrame = cam.CFrame
                    local moveDir = humanoid.MoveDirection
                    if moveDir.Magnitude > 0 then
                        local camCF = cam.CFrame
                        local rel = camCF:VectorToObjectSpace(moveDir)
                        _G.FurBV.Velocity = camCF:VectorToWorldSpace(Vector3.new(rel.X, rel.Y, rel.Z)) * 45
                    else
                        _G.FurBV.Velocity = Vector3.new(0, 0, 0)
                    end
                end)
            end)
        else
            humanoid.PlatformStand = false
            if _G.FurBV then _G.FurBV:Destroy() end
            if _G.FurBG then _G.FurBG:Destroy() end
            if _G.FurFlyConn then _G.FurFlyConn:Disconnect() end
        end
    end)

    CreateButton("Fur_Noclip", function()
        _G.FurNoclipActive = not _G.FurNoclipActive
        if _G.FurNoclipActive then
            if not globalConnections.FurNoclip then
                globalConnections.FurNoclip = RunService.Stepped:Connect(function()
                    pcall(function()
                        local char = localPlayer.Character
                        if char then
                            for _, p in ipairs(char:GetDescendants()) do
                                if p:IsA("BasePart") then p.CanCollide = false end
                            end
                        end
                    end)
                end)
            end
        else
            if globalConnections.FurNoclip then
                globalConnections.FurNoclip:Disconnect()
                globalConnections.FurNoclip = nil
            end
        end
    end)

    CreateButton("Fur_InfJump", function()
        _G.FurInfJ = not _G.FurInfJ
    end)

    CreateButton("Fur_Speed", function()
        _G.FurSpeedActive = not _G.FurSpeedActive
        if _G.FurSpeedActive then
            if not globalConnections.Speed then
                globalConnections.Speed = RunService.RenderStepped:Connect(function()
                    pcall(function()
                        local char = localPlayer.Character
                        if char and char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid").MoveDirection.Magnitude > 0 then
                            char.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame + char:FindFirstChildOfClass("Humanoid").MoveDirection * 0.7
                        end
                    end)
                end)
            end
        else
            if globalConnections.Speed then
                globalConnections.Speed:Disconnect()
                globalConnections.Speed = nil
            end
        end
    end)

    CreateButton("Fur_Godmode", function()
        _G.FurGodActive = not _G.FurGodActive
        if _G.FurGodActive then
            if not globalConnections.God then
                globalConnections.God = RunService.Stepped:Connect(function()
                    pcall(function()
                        local char = localPlayer.Character
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if hum then hum.Health = hum.MaxHealth end
                    end)
                end)
            end
        else
            if globalConnections.God then
                globalConnections.God:Disconnect()
                globalConnections.God = nil
            end
        end
    end)

    local function BringAllLoot()
        pcall(function()
            local char = localPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local root = char.HumanoidRootPart
            local targetItems = {"flashlight", "katana", "shovel", "armor", "vest", "knife", "crowbar", "m9", "lom", "fonar", "lopata"}
            
            for _, obj in ipairs(Workspace:GetDescendants()) do
                local nameLower = string.lower(obj.Name)
                local isTarget = obj:IsA("Tool")
                for _, kw in ipairs(targetItems) do
                    if string.find(nameLower, kw) then
                        isTarget = true
                        break
                    end
                end
                
                if isTarget then
                    local handle = obj:FindFirstChild("Handle") or (obj:IsA("BasePart") and obj)
                    if handle and not handle.Anchored then
                        handle.CFrame = root.CFrame + Vector3.new(0, 1, 0)
                        pcall(function()
                            if firetouchinterest then
                                firetouchinterest(root, handle, 0)
                                task.spawn(function() firetouchinterest(root, handle, 1) end)
                            end
                        end)
                        for _, prompt in ipairs(obj:GetDescendants()) do
                            if prompt:IsA("ProximityPrompt") then
                                prompt.HoldDuration = 0
                                pcall(function()
                                    if fireproximityprompt then fireproximityprompt(prompt) end
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end

    CreateButton("Fur_TpLoot", function()
        BringAllLoot()
    end)

    local ItemListContainer = Instance.new("ScrollingFrame", ContentContainer)
    ItemListContainer.Size = UDim2.new(1, -6, 0, 160)
    ItemListContainer.BackgroundTransparency = 0.5
    ItemListContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    ItemListContainer.ScrollBarThickness = 3
    Instance.new("UICorner", ItemListContainer).CornerRadius = UDim.new(0, 8)
    local ListStroke = Instance.new("UIStroke", ItemListContainer)
    ListStroke.Color = themeColor1
    ListStroke.Thickness = 1

    local ListLayout = Instance.new("UIListLayout", ItemListContainer)
    ListLayout.Padding = UDim.new(0, 4)

    local function PopulateLootList()
        for _, child in ipairs(ItemListContainer:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        pcall(function()
            local targetItems = {"flashlight", "katana", "shovel", "armor", "vest", "knife", "crowbar", "m9", "lom", "fonar", "lopata"}
            for _, obj in ipairs(Workspace:GetDescendants()) do
                local nameLower = string.lower(obj.Name)
                local isTarget = obj:IsA("Tool")
                for _, kw in ipairs(targetItems) do
                    if string.find(nameLower, kw) then
                        isTarget = true
                        break
                    end
                end
                if isTarget then
                    local itemBtn = Instance.new("TextButton", ItemListContainer)
                    itemBtn.Size = UDim2.new(1, -6, 0, 30)
                    itemBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
                    itemBtn.Text = " [BRING]: " .. obj.Name
                    itemBtn.Font = MainFont
                    itemBtn.TextSize = 11
                    itemBtn.TextColor3 = themeColor1
                    itemBtn.TextXAlignment = Enum.TextXAlignment.Left
                    Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 6)
                    
                    itemBtn.MouseButton1Click:Connect(function()
                        pcall(function()
                            local char = localPlayer.Character
                            local root = char and char:FindFirstChild("HumanoidRootPart")
                            local handle = obj:FindFirstChild("Handle") or (obj:IsA("BasePart") and obj)
                            if root and handle and not handle.Anchored then
                                handle.CFrame = root.CFrame + Vector3.new(0, 1, 0)
                                if firetouchinterest then
                                    firetouchinterest(root, handle, 0)
                                    task.spawn(function() firetouchinterest(root, handle, 1) end)
                                end
                                for _, prompt in ipairs(obj:GetDescendants()) do
                                    if prompt:IsA("ProximityPrompt") then
                                        prompt.HoldDuration = 0
                                        pcall(function()
                                            if fireproximityprompt then fireproximityprompt(prompt) end
                                        end)
                                    end
                                end
                            end
                        end)
                    end)
                end
            end
            ItemListContainer.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 10)
        end)
    end

    CreateButton("Fur_RefreshList", function()
        PopulateLootList()
    end)
    PopulateLootList()

    CreateButton("Fur_PlayerESP", function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= localPlayer and p.Character and not p.Character:FindFirstChild("Fur_ESP") then
                local hl = Instance.new("Highlight", p.Character)
                hl.Name = "Fur_ESP"
                hl.FillColor = Color3.fromRGB(255, 50, 50)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            end
        end
    end)

    CreateButton("Fur_ItemESP", function()
        local targetItems = {"flashlight", "katana", "shovel", "armor", "vest", "knife", "crowbar", "m9", "lom", "fonar", "lopata"}
        for _, v in ipairs(Workspace:GetDescendants()) do
            pcall(function()
                local nameLower = string.lower(v.Name)
                local isTarget = v:IsA("Tool")
                for _, kw in ipairs(targetItems) do
                    if string.find(nameLower, kw) then isTarget = true break end
                end
                if isTarget and not v:FindFirstChild("FurToolESP") then
                    local hl = Instance.new("Highlight", v)
                    hl.Name = "FurToolESP"
                    hl.FillColor = Color3.fromRGB(255, 255, 0)
                    hl.OutlineColor = themeColor1
                end
            end)
        end
    end)

    CreateButton("Fur_Fullbright", function()
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.Brightness = 2
        Lighting.GlobalShadows = false
    end)

    CreateButton("Fur_Hitboxes", function()
        pcall(function()
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= localPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    p.Character.HumanoidRootPart.Size = Vector3.new(4, 4, 4)
                    p.Character.HumanoidRootPart.Transparency = 0.7
                    p.Character.HumanoidRootPart.CanCollide = false
                end
            end
        end)
    end)

    CreateButton("Fur_FOV", function()
        Workspace.CurrentCamera.FieldOfView = 100
    end)

    CreateButton("Fur_FPS", function()
        Lighting.GlobalShadows = false
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic end
        end
    end)

    CreateButton("Fur_Btools", function()
        pcall(function()
            local tool = Instance.new("Tool")
            tool.Name = "Rain_Btools_Delete"
            tool.RequiresHandle = false
            tool.Activated:Connect(function()
                pcall(function()
                    local mouse = localPlayer:GetMouse()
                    if mouse.Target then mouse.Target:Destroy() end
                end)
            end)
            tool.Parent = localPlayer:FindFirstChild("Backpack")
        end)
    end)
end

Tabs["TabUniFun"] = function()
    CreateButton("UF_Fly", function()
        _G.FlyEnabled = not _G.FlyEnabled
        local char = localPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local hrp = char.HumanoidRootPart
        if _G.FlyEnabled then
            local bp = Instance.new("BodyPosition", hrp)
            bp.Name, bp.MaxForce = "HubFlyBP", Vector3.new(math.huge, math.huge, math.huge)
            bp.Position = hrp.Position
            local bg = Instance.new("BodyGyro", hrp)
            bg.Name, bg.MaxTorque = "HubFlyBG", Vector3.new(math.huge, math.huge, math.huge)
            bg.CFrame = hrp.CFrame
            task.spawn(function()
                while _G.FlyEnabled and char and char.Parent do
                    bp.Position = hrp.Position + (Workspace.CurrentCamera.CFrame.LookVector * 50)
                    bg.CFrame = Workspace.CurrentCamera.CFrame
                    task.wait()
                end
                if bp then bp:Destroy() end
                if bg then bg:Destroy() end
            end)
        else
            if hrp:FindFirstChild("HubFlyBP") then hrp.HubFlyBP:Destroy() end
            if hrp:FindFirstChild("HubFlyBG") then hrp.HubFlyBG:Destroy() end
        end
    end)
    CreateButton("UF_Jump", function()
        local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = 120 end
    end)
    CreateButton("UF_Speed", function()
        local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 32 end
    end)
    CreateButton("UF_God", function()
        local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.MaxHealth, hum.Health = 999999, 999999
        end
    end)
    CreateButton("UF_InfJump", function()
        _G.InfJump = not _G.InfJump
    end)
    CreateButton("UF_Noclip", function()
        _G.Noclip = not _G.Noclip
        if _G.Noclip then
            if not globalConnections.Noclip then
                globalConnections.Noclip = RunService.Stepped:Connect(function()
                    if _G.Noclip and localPlayer.Character then
                        for _, v in pairs(localPlayer.Character:GetDescendants()) do
                            if v:IsA("BasePart") then v.CanCollide = false end
                        end
                    end
                end)
            end
        else
            if globalConnections.Noclip then
                globalConnections.Noclip:Disconnect()
                globalConnections.Noclip = nil
            end
        end
    end)
    CreateButton("UF_ClickTP", function()
        local bp = localPlayer:FindFirstChild("Backpack")
        if not bp then return end
        local tool = Instance.new("Tool", bp)
        tool.Name = "ClickTP"
        tool.Activated:Connect(function()
            local mouse = localPlayer:GetMouse()
            if mouse.Target and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
                localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
            end
        end)
    end)
    
    CreateButton("UF_Spin", function()
        _G.Spinning = not _G.Spinning
        local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            local att = hrp:FindFirstChild("SpinAttachment") or Instance.new("Attachment", hrp)
            att.Name = "SpinAttachment"
            local av = hrp:FindFirstChild("SpinVelocity") or Instance.new("AngularVelocity", hrp)
            av.Name = "SpinVelocity"
            av.Attachment0 = att
            av.AngularVelocity = Vector3.new(0, 60, 0)
            av.MaxTorque = math.huge
            if not _G.Spinning then av:Destroy() att:Destroy() end
        end
    end)
    CreateButton("UF_Invis", function()
        local char = localPlayer.Character
        if char then
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then v.Transparency = 1
                elseif v:IsA("Decal") then v.Transparency = 1 end
            end
        end
    end)
    CreateButton("UF_Deleter", function()
        local bp = localPlayer:FindFirstChild("Backpack")
        if not bp then return end
        local t1 = Instance.new("Tool", bp)
        t1.Name = "Deleter"
        t1.Activated:Connect(function()
            local cam = Workspace.CurrentCamera
            local unit = cam:ScreenPointToRay(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Exclude
            rp.FilterDescendantsInstances = {localPlayer.Character}
            local res = Workspace:Raycast(unit.Origin, unit.Direction * 100, rp)
            if res and res.Instance then res.Instance:Destroy() end
        end)
    end)
    CreateButton("UF_Respawn", function()
        local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
    end)
    CreateButton("UF_Esp", function()
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= localPlayer and v.Character and not v.Character:FindFirstChild("PRO_ESP") then
                local hl = Instance.new("Highlight", v.Character)
                hl.Name, hl.FillColor, hl.OutlineColor = "PRO_ESP", themeColor1, Color3.fromRGB(255, 255, 255)
            end
        end
    end)
    CreateButton("UF_Zoom", function() localPlayer.CameraMaxZoomDistance = 10000 end)
    CreateButton("UF_Rainbow", function()
        activeThreads.RainbowSkin = not activeThreads.RainbowSkin
        if activeThreads.RainbowSkin then
            task.spawn(function()
                while activeThreads.RainbowSkin do
                    task.wait(0.1)
                    pcall(function()
                        local char = localPlayer.Character
                        if char then
                            local hue = (tick() % 5) / 5
                            local col = Color3.fromHSV(hue, 1, 1)
                            for _, v in pairs(char:GetChildren()) do
                                if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then v.Color = col end
                            end
                        end
                    end)
                end
            end)
        end
    end)
    CreateButton("UF_Hitbox", function()
        pcall(function()
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= localPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = p.Character.HumanoidRootPart
                    hrp.Size = Vector3.new(5, 5, 5)
                    hrp.Transparency = 0.6
                    hrp.CanCollide = false
                end
            end
        end)
    end)
    CreateButton("UF_Potato", function()
        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
            for _, v in pairs(Workspace:GetDescendants()) do
                if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic v.Reflectance = 0
                elseif v:IsA("Decal") or v:IsA("Texture") then v:Destroy() end
            end
        end)
    end)
    CreateButton("UF_Bhop", function()
        activeThreads.Bhop = not activeThreads.Bhop
        if activeThreads.Bhop then
            task.spawn(function()
                while activeThreads.Bhop do
                    task.wait()
                    pcall(function()
                        local char = localPlayer.Character
                        if char then
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum and hum.FloorMaterial ~= Enum.Material.Air then
                                hum:ChangeState(Enum.HumanoidStateType.Jumping)
                            end
                        end
                    end)
                end
            end)
        end
    end)
    CreateButton("UF_ResetFun", function()
        activeThreads.RainbowSkin = false
        activeThreads.Bhop = false
        _G.Noclip = false
        local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
    end)
end

Tabs["TabBrook"] = function()
    local function playCustomBrookhavenMusic(audioId)
        pcall(function()
            for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
                if v:IsA("RemoteEvent") then
                    local nameLower = v.Name:lower()
                    if nameLower:find("music") or nameLower:find("boombox") or nameLower:find("audio") or nameLower:find("sound") then
                        pcall(function() v:FireServer(audioId) end)
                    end
                end
            end

            local char = localPlayer.Character
            if not char then return end
            local bp = localPlayer:FindFirstChild("Backpack")
            local boombox = char:FindFirstChildOfClass("Tool") or (bp and bp:FindFirstChildOfClass("Tool"))
            if boombox and boombox:FindFirstChild("Handle") then
                local handle = boombox.Handle
                local existingSound = handle:FindFirstChild("CustomHubMusic")
                if existingSound then existingSound:Stop() existingSound:Destroy() end
                
                local sound = Instance.new("Sound", handle)
                sound.Name = "CustomHubMusic"
                sound.SoundId = "rbxassetid://" .. tostring(audioId)
                sound.Volume = 3
                sound.Looped = true
                sound:Play()
            end
        end)
    end

    CreateButton("Brook_1", function() if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(70, -45, -830) end end)
    CreateButton("Brook_2", function() if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(10, 80, -315) end end)
    CreateButton("Brook_3", function() if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(-310, 20, 110) end end)
    CreateButton("Brook_4", function() if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(135, 18, -150) end end)
    CreateButton("Brook_5", function() if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then localPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(200, 18, 50) end end)

    local AudioBox = Instance.new("TextBox", ContentContainer)
    AudioBox.Size = UDim2.new(1, -6, 0, 36)
    AudioBox.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    AudioBox.PlaceholderText = "Audio ID..."
    AudioBox.Text = ""
    AudioBox.Font = MainFont
    AudioBox.TextSize = 13
    AudioBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", AudioBox).CornerRadius = UDim.new(0, 8)
    local BoxStroke = Instance.new("UIStroke", AudioBox)
    BoxStroke.Thickness = 1
    BoxStroke.Color = Color3.fromRGB(50, 50, 50)

    CreateButton(currentLang == "RU" and "Запустить свой ID музыки" or "Play Custom Audio ID", function()
        local id = tonumber(AudioBox.Text)
        if id then playCustomBrookhavenMusic(id) end
    end)
    CreateButton("Brook_6", function() playCustomBrookhavenMusic(1845720002) end)
    CreateButton("Brook_7", function() playCustomBrookhavenMusic(6023426915) end)
    CreateButton("Brook_8", function()
        pcall(function()
            local char = localPlayer.Character
            local bp = localPlayer:FindFirstChild("Backpack")
            if char then
                local tool = char:FindFirstChildOfClass("Tool") or (bp and bp:FindFirstChildOfClass("Tool"))
                if tool and tool:FindFirstChild("Handle") then
                    local sound = tool.Handle:FindFirstChild("CustomHubMusic")
                    if sound then sound:Stop() sound:Destroy() end
                end
            end
            for _, v in pairs(Workspace:GetDescendants()) do if v:IsA("Sound") and v.Playing then v:Stop() end end
        end)
    end)

    CreateButton("Brook_9", function()
        local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 40 hum.JumpPower = 100 end
    end)
end

Tabs["TabChill"] = function()
    local InfoLabel = Instance.new("TextLabel", ContentContainer)
    InfoLabel.Size = UDim2.new(1, -6, 0, 24)
    InfoLabel.BackgroundTransparency = 1
    InfoLabel.Text = T("Chill_Info")
    InfoLabel.Font = MainFont
    InfoLabel.TextSize = 12
    InfoLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    InfoLabel.TextXAlignment = Enum.TextXAlignment.Left

    local ChillAudioBox = Instance.new("TextBox", ContentContainer)
    ChillAudioBox.Size = UDim2.new(1, -6, 0, 36)
    ChillAudioBox.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    ChillAudioBox.PlaceholderText = T("Chill_Placeholder")
    ChillAudioBox.Text = ""
    ChillAudioBox.Font = MainFont
    ChillAudioBox.TextSize = 13
    ChillAudioBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", ChillAudioBox).CornerRadius = UDim.new(0, 8)
    local CBoxStroke = Instance.new("UIStroke", ChillAudioBox)
    CBoxStroke.Thickness = 1
    CBoxStroke.Color = Color3.fromRGB(50, 50, 50)

    local StatusLabel = Instance.new("TextLabel", ContentContainer)
    StatusLabel.Size = UDim2.new(1, -6, 0, 24)
    StatusLabel.BackgroundTransparency = 1
    StatusLabel.Text = T("Chill_Status")
    StatusLabel.Font = MainFont
    StatusLabel.TextSize = 12
    StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    StatusLabel.TextXAlignment = Enum.TextXAlignment.Left

    local function playChillTrack(inputString)
        pcall(function()
            local audioId = string.match(tostring(inputString), "asset/(%d+)") or 
                            string.match(tostring(inputString), "library/(%d+)") or 
                            string.match(tostring(inputString), "(%d+)")
            
            audioId = tonumber(audioId)
            if not audioId then return end

            if _G.ChillSound then
                _G.ChillSound:Stop()
                _G.ChillSound:Destroy()
                _G.ChillSound = nil
            end
            
            local sound = Instance.new("Sound", SoundService)
            sound.Name = "RainHub_ChillSound"
            sound.SoundId = "rbxassetid://" .. tostring(audioId)
            sound.Volume = _G.ChillVolume or 1
            sound.Looped = true
            sound:Play()
            _G.ChillSound = sound
            StatusLabel.Text = T("Chill_StatusPlay")
            StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
        end)
    end

    local PlayBtn = Instance.new("TextButton", ContentContainer)
    PlayBtn.Size = UDim2.new(1, -6, 0, 46)
    PlayBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    PlayBtn.Text = T("Chill_Play")
    PlayBtn.Font = MainFont
    PlayBtn.TextSize = 14
    PlayBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", PlayBtn).CornerRadius = UDim.new(0, 8)
    local PlayStroke = Instance.new("UIStroke", PlayBtn)
    PlayStroke.Thickness = 2
    PlayStroke.Color = themeColor1

    PlayBtn.MouseButton1Click:Connect(function()
        if ChillAudioBox.Text ~= "" then
            playChillTrack(ChillAudioBox.Text)
        end
    end)

    CreateButton("Chill_Stop", function()
        pcall(function()
            if _G.ChillSound then
                _G.ChillSound:Stop()
                _G.ChillSound:Destroy()
                _G.ChillSound = nil
            end
            StatusLabel.Text = T("Chill_Status")
            StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        end)
    end)

    CreateSlider("Chill_Vol", 0, 3, function()
        return _G.ChillVolume or 1
    end, function(val)
        _G.ChillVolume = val
        if _G.ChillSound then _G.ChillSound.Volume = val end
    end)
end

Tabs["TabAuthors"] = function()
    local Author1 = Instance.new("TextButton", ContentContainer)
    Author1.Size = UDim2.new(1, -6, 0, 40)
    Author1.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    Author1.Text = T("Author_Main")
    Author1.Font = MainFont
    Author1.TextSize = 13
    Author1.TextColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", Author1).CornerRadius = UDim.new(0, 8)
    local A1Str = Instance.new("UIStroke", Author1)
    A1Str.Thickness = 1
    A1Str.Color = Color3.fromRGB(50, 50, 50)

    local Author2 = Instance.new("TextButton", ContentContainer)
    Author2.Size = UDim2.new(1, -6, 0, 40)
    Author2.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    Author2.Text = T("Author_Co")
    Author2.Font = MainFont
    Author2.TextSize = 13
    Author2.TextColor3 = Color3.fromRGB(255, 255, 255)
    Instance.new("UICorner", Author2).CornerRadius = UDim.new(0, 8)
    local A2Str = Instance.new("UIStroke", Author2)
    A2Str.Thickness = 1
    A2Str.Color = Color3.fromRGB(50, 50, 50)
end

local function rebuildSidebar()
    for _, child in pairs(Sidebar:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    
    local tabList = {
        {"TabMM2", "TabMM2"},
        {"TabFur", "TabFur"},
        {"TabUniFun", "TabUniFun"},
        {"TabBrook", "TabBrook"},
        {"TabChill", "TabChill"},
        {"TabAuthors", "TabAuthors"},
        {"TabThemes", "TabThemes"},
    }
    
    for _, tData in ipairs(tabList) do
        local tKey = tData[1]
        local tFuncKey = tData[2]
        
        local TabBtn = Instance.new("TextButton", Sidebar)
        TabBtn.Size = UDim2.new(1, 0, 0, 32)
        TabBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
        TabBtn.Text = T(tKey)
        TabBtn.Font = MainFont
        TabBtn.TextSize, TabBtn.TextColor3 = 12, Color3.fromRGB(200, 200, 200)
        Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 6)
        
        local TStroke = Instance.new("UIStroke", TabBtn)
        TStroke.Thickness = 1
        TStroke.Color = Color3.fromRGB(40, 40, 40)

        TabBtn.MouseButton1Click:Connect(function()
            ClearContent()
            activeTabFunc = Tabs[tFuncKey]
            if activeTabFunc then activeTabFunc() end
            ContentContainer.CanvasSize = UDim2.new(0, 0, 0, ContentLayout.AbsoluteContentSize.Y + 10)
        end)
    end
    Sidebar.CanvasSize = UDim2.new(0, 0, 0, SidebarLayout.AbsoluteContentSize.Y + 10)
end

Tabs["TabThemes"] = function()
    CreateButton("Th_1", function() isRainbow = true end)
    CreateButton("Th_2", function() isRainbow = false themeColor1 = Color3.fromRGB(255, 140, 0) themeColor2 = Color3.fromRGB(255, 60, 0) end)
    CreateButton("Th_3", function() isRainbow = false themeColor1 = Color3.fromRGB(0, 150, 255) themeColor2 = Color3.fromRGB(0, 50, 200) end)
    CreateButton("Th_4", function() isRainbow = false themeColor1 = Color3.fromRGB(0, 255, 80) themeColor2 = Color3.fromRGB(0, 120, 30) end)
    CreateButton("Th_5", function() isRainbow = false themeColor1 = Color3.fromRGB(255, 0, 0) themeColor2 = Color3.fromRGB(150, 0, 0) end)
    CreateButton("Th_6", function() isRainbow = false themeColor1 = Color3.fromRGB(160, 32, 240) themeColor2 = Color3.fromRGB(80, 0, 130) end)
    CreateButton("Th_7", function() isRainbow = false themeColor1 = Color3.fromRGB(50, 255, 50) themeColor2 = Color3.fromRGB(0, 100, 0) end)
    CreateButton("Th_8", function()
        if currentLang == "EN" then currentLang = "RU" else currentLang = "EN" end
        Title.Text = T("Title")
        rebuildSidebar()
        if activeTabFunc then
            ClearContent()
            activeTabFunc()
            ContentContainer.CanvasSize = UDim2.new(0, 0, 0, ContentLayout.AbsoluteContentSize.Y + 10)
        end
    end)
end

rebuildSidebar()
activeTabFunc = Tabs["TabMM2"]
if activeTabFunc then activeTabFunc() end
ContentContainer.CanvasSize = UDim2.new(0, 0, 0, ContentLayout.AbsoluteContentSize.Y + 10)