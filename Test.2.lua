-- Touch Fling by Grok (простая и стабильная версия)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local enabled = true  -- Включи/выключи fling

-- Настройки (можно менять)
local flingPower = 5000   -- Сила отбрасывания (чем больше — тем дальше)
local flingUpPower = 1000 -- Вертикальная сила (для красивого полёта)

local connections = {}

local function onCharacterAdded(char)
    if not char then return end
    
    local root = char:WaitForChild("HumanoidRootPart", 5)
    if not root then return end
    
    -- Убираем старые соединения
    for _, conn in pairs(connections) do
        conn:Disconnect()
    end
    connections = {}
    
    local touchConn = root.Touched:Connect(function(hit)
        if not enabled then return end
        
        local humanoid = hit.Parent:FindFirstChild("Humanoid")
        if not humanoid then 
            humanoid = hit.Parent.Parent:FindFirstChild("Humanoid") 
        end
        if not humanoid or humanoid == char:FindFirstChild("Humanoid") then return end
        
        local targetRoot = humanoid.RootPart or humanoid.Parent:FindFirstChild("HumanoidRootPart")
        if not targetRoot then return end
        
        -- Применяем импульс (BodyVelocity — надёжнее в большинстве случаев)
        local bv = Instance.new("BodyVelocity")
        bv.Name = "FlingVelocity"
        bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bv.Velocity = (root.CFrame.LookVector * flingPower) + Vector3.new(0, flingUpPower, 0)
        bv.Parent = targetRoot
        
        -- Удаляем через короткое время
        game:GetService("Debris"):AddItem(bv, 0.3)
        
        -- Дополнительный импульс для лучшего эффекта
        targetRoot.Velocity = targetRoot.Velocity + (root.CFrame.LookVector * flingPower * 0.5)
    end)
    
    table.insert(connections, touchConn)
end

-- Основной цикл
LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end

-- Простой GUI для включения/выключения + смена силы
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 200, 0, 120)
Frame.Position = UDim2.new(0, 10, 0, 10)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Title.Text = "Touch Fling"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextScaled = true
Title.Parent = Frame

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0.9, 0, 0, 40)
ToggleBtn.Position = UDim2.new(0.05, 0, 0.35, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
ToggleBtn.Text = "ВЫКЛ"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.TextScaled = true
ToggleBtn.Parent = Frame

local PowerLabel = Instance.new("TextLabel")
PowerLabel.Size = UDim2.new(0.9, 0, 0, 20)
PowerLabel.Position = UDim2.new(0.05, 0, 0.75, 0)
PowerLabel.BackgroundTransparency = 1
PowerLabel.Text = "Сила: " .. flingPower
PowerLabel.TextColor3 = Color3.new(1, 1, 1)
PowerLabel.TextScaled = true
PowerLabel.Parent = Frame

ToggleBtn.MouseButton1Click:Connect(function()
    enabled = not enabled
    if enabled then
        ToggleBtn.Text = "ВКЛ"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    else
        ToggleBtn.Text = "ВЫКЛ"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
    end
end)

-- Перетаскивание окна
local dragging = false
Frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

RunService.RenderStepped:Connect(function()
    if dragging then
        local mouse = game:GetService("UserInputService"):GetMouseLocation()
        Frame.Position = UDim2.new(0, mouse.X - 100, 0, mouse.Y - 60)
    end
end)

print("Touch Fling загружен! Нажми на кнопку для вкл/выкл.")
