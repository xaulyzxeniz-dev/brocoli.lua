--[[
Script Educativo Multifunción para Roblox:
- Super velocidad ajustable
- Super salto ajustable
- Auto farm básico (toca objetos "Farmable" cercanos)
- Auto comprar producto ("Brainrot")
- Server Hop
- Antihit (protección contra daño)
- Notificaciones en pantalla
- UI Visual para controles
- Mensajes automáticos en el chat
- ESP básico (resalta objetos "Importante")
Coloca este script en StarterPlayer > StarterCharacterScripts de TU juego.
--]]

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Valores iniciales
local defaultSpeed = 16
local defaultJump = 50
local antihitEnabled = true
local autoFarmEnabled = false
local autoBuyEnabled = false
local espEnabled = false
local autoChatEnabled = false

-- UI Visual
local screenGui = Instance.new("ScreenGui", player.PlayerGui)
screenGui.Name = "SuperScriptUI"

local function createLabel(text, posY)
    local label = Instance.new("TextLabel", screenGui)
    label.Text = text
    label.Position = UDim2.new(0, 30, 0, posY)
    label.Size = UDim2.new(0, 150, 0, 30)
    label.BackgroundTransparency = 0.5
    return label
end

local function createBox(text, posY)
    local box = Instance.new("TextBox", screenGui)
    box.Text = text
    box.Position = UDim2.new(0, 190, 0, posY)
    box.Size = UDim2.new(0, 70, 0, 30)
    box.BackgroundTransparency = 0.5
    return box
end

local function createButton(text, posY)
    local button = Instance.new("TextButton", screenGui)
    button.Text = text
    button.Position = UDim2.new(0, 30, 0, posY)
    button.Size = UDim2.new(0, 230, 0, 30)
    button.BackgroundTransparency = 0.2
    return button
end

local speedLabel = createLabel("Velocidad", 40)
local speedBox = createBox(tostring(defaultSpeed), 40)
local jumpLabel = createLabel("Salto", 80)
local jumpBox = createBox(tostring(defaultJump), 80)
local hopButton = createButton("Server Hop", 120)
local buyButton = createButton("Auto Comprar Brainrot", 160)
local antihitButton = createButton("Antihit: ON", 200)
local farmButton = createButton("Auto Farm: OFF", 240)
local espButton = createButton("ESP: OFF", 280)
local chatButton = createButton("Auto Chat: OFF", 320)
local notifyLabel = createLabel("Notificaciones:", 360)

-- Funcionalidad: Velocidad ajustable
speedBox.FocusLost:Connect(function()
    local newSpeed = tonumber(speedBox.Text)
    if newSpeed and newSpeed > 0 then
        humanoid.WalkSpeed = newSpeed
    else
        humanoid.WalkSpeed = defaultSpeed
    end
end)

-- Funcionalidad: Salto ajustable
jumpBox.FocusLost:Connect(function()
    local newJump = tonumber(jumpBox.Text)
    if newJump and newJump > 0 then
        humanoid.JumpPower = newJump
    else
        humanoid.JumpPower = defaultJump
    end
end)

-- Server Hop
local TeleportService = game:GetService("TeleportService")
local placeId = game.PlaceId
hopButton.MouseButton1Click:Connect(function()
    TeleportService:Teleport(placeId)
end)

-- Auto Buy Brainrot
buyButton.MouseButton1Click:Connect(function()
    autoBuyEnabled = not autoBuyEnabled
    if autoBuyEnabled then
        buyButton.Text = "Auto Comprar: ON"
        notifyLabel.Text = "Notificaciones: AutoBuy activado"
    else
        buyButton.Text = "Auto Comprar Brainrot"
        notifyLabel.Text = "Notificaciones: AutoBuy desactivado"
    end
end)

-- Antihit
local lastHealth = humanoid.Health
humanoid.HealthChanged:Connect(function()
    if antihitEnabled and humanoid.Health < lastHealth then
        humanoid.Health = lastHealth
        notifyLabel.Text = "Notificaciones: Daño bloqueado (Antihit)"
    end
    lastHealth = humanoid.Health
end)
antihitButton.MouseButton1Click:Connect(function()
    antihitEnabled = not antihitEnabled
    antihitButton.Text = antihitEnabled and "Antihit: ON" or "Antihit: OFF"
    notifyLabel.Text = "Notificaciones: Antihit " .. (antihitEnabled and "activado" or "desactivado")
end)

-- Auto Farm (toca objetos cercanos con nombre "Farmable")
farmButton.MouseButton1Click:Connect(function()
    autoFarmEnabled = not autoFarmEnabled
    farmButton.Text = autoFarmEnabled and "Auto Farm: ON" or "Auto Farm: OFF"
    notifyLabel.Text = "Notificaciones: AutoFarm " .. (autoFarmEnabled and "activado" or "desactivado")
end)

-- ESP (resalta objetos con nombre "Importante")
espButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espButton.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    notifyLabel.Text = "Notificaciones: ESP " .. (espEnabled and "activado" or "desactivado")
end)

-- Auto Chat
chatButton.MouseButton1Click:Connect(function()
    autoChatEnabled = not autoChatEnabled
    chatButton.Text = autoChatEnabled and "Auto Chat: ON" or "Auto Chat: OFF"
    notifyLabel.Text = "Notificaciones: AutoChat " .. (autoChatEnabled and "activado" or "desactivado")
end)

-- Funcionalidad ESP básica
local function applyESP()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "Importante" and espEnabled then
            if not obj:FindFirstChild("SelectionBox") then
                local box = Instance.new("SelectionBox", obj)
                box.Adornee = obj
                box.Color3 = Color3.fromRGB(255, 0, 0)
            end
        elseif obj.Name == "Importante" and not espEnabled then
            if obj:FindFirstChild("SelectionBox") then
                obj.SelectionBox:Destroy()
            end
        end
    end
end

-- Bucle principal para funciones automáticas
spawn(function()
    while true do
        -- AutoBuy
        if autoBuyEnabled then
            local leaderstats = player:FindFirstChild("leaderstats")
            if leaderstats then
                local money = leaderstats:FindFirstChild("Money")
                local productCost = 100
                if money and money.Value >= productCost then
                    local buyEvent = game.ReplicatedStorage:FindFirstChild("BuyProduct")
                    if buyEvent then
                        buyEvent:FireServer("Brainrot")
                        notifyLabel.Text = "Notificaciones: Brainrot comprado"
                    end
                end
            end
        end
        -- AutoFarm
        if autoFarmEnabled and character and humanoid.Health > 0 then
            for _, obj in ipairs(workspace:GetChildren()) do
                if obj.Name == "Farmable" and obj:IsA("Part") then
                    if (character.PrimaryPart.Position - obj.Position).Magnitude < 10 then
                        humanoid:MoveTo(obj.Position)
                        notifyLabel.Text = "Notificaciones: Farmable tocado"
                    end
                end
            end
        end
        -- ESP
        if espEnabled then
            applyESP()
        end
        -- Auto Chat
        if autoChatEnabled then
            game.ReplicatedStorage:WaitForChild("DefaultChatSystemChatEvents")
                .SayMessageRequest:FireServer("¡Estoy usando mi super script educativo!", "All")
            wait(10)
        end
        wait(1)
    end
end)

-- Inicialización de valores
humanoid.WalkSpeed = defaultSpeed
humanoid.JumpPower = defaultJump
