--[[
Broccoli Script Avanzado:
- Icono flotante (15x15 px) para abrir ventanas de funciones
- Ventanas seleccionables (Visual, ESP, Players, BaseTime, God&Secret, Brainrot, Main, AutoFarm)
- Ventana Visual: ESP, Player, BaseTime, God&Secret, Brainrot
- Ventana Main: velocidad, super jump
- Ventana AutoFarm: selección de qué Brainrot comprar y más controles
--]]

local UserInputService = game:GetService("UserInputService")
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local Players = game:GetService("Players")

-- ### Icono Flotante ###
local screenGui = Instance.new("ScreenGui", player.PlayerGui)
screenGui.Name = "BroccoliUI"

local iconFrame = Instance.new("Frame", screenGui)
iconFrame.Size = UDim2.new(0, 15, 0, 15)
iconFrame.Position = UDim2.new(0, 10, 0, 10)
iconFrame.BackgroundColor3 = Color3.fromRGB(67, 160, 71)
iconFrame.BorderSizePixel = 1
iconFrame.Active = true
iconFrame.Draggable = true

local iconImage = Instance.new("ImageLabel", iconFrame)
iconImage.Size = UDim2.new(1,0,1,0)
iconImage.Position = UDim2.new(0,0,0,0)
iconImage.BackgroundTransparency = 1
-- Puedes poner tu propia imagen en AssetId (ejemplo de emoji brócoli)
iconImage.Image = "rbxassetid://15153746944" -- Cambia por tu propio ícono si tienes

-- ### Ventanas Seleccionables ###
local function createWindow(name, yOffset)
    local frame = Instance.new("Frame", screenGui)
    frame.Name = name .. "Window"
    frame.Size = UDim2.new(0, 320, 0, 340)
    frame.Position = UDim2.new(0, 40, 0, yOffset)
    frame.BackgroundColor3 = Color3.fromRGB(67, 160, 71)
    frame.BorderSizePixel = 2
    frame.Visible = false
    frame.Active = true
    frame.Draggable = true

    local title = Instance.new("TextLabel", frame)
    title.Text = "🥦 " .. name
    title.Position = UDim2.new(0,0,0,0)
    title.Size = UDim2.new(1,0,0,40)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 28
    title.TextColor3 = Color3.fromRGB(255,255,255)
    return frame
end

local windows = {
    Visual = createWindow("Visual", 40),
    Main = createWindow("Main", 80),
    AutoFarm = createWindow("AutoFarm", 120)
}

-- ### Selector de Ventanas ###
local windowButtons = {}
local windowNames = {"Visual", "Main", "AutoFarm"}
for i,win in ipairs(windowNames) do
    local btn = Instance.new("TextButton", screenGui)
    btn.Text = win
    btn.Position = UDim2.new(0, 15, 0, 35+(i-1)*30)
    btn.Size = UDim2.new(0, 80, 0, 28)
    btn.BackgroundColor3 = Color3.fromRGB(27,94,32)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 16
    btn.Visible = false
    btn.MouseButton1Click:Connect(function()
        for _, w in pairs(windows) do w.Visible = false end
        windows[win].Visible = true
    end)
    windowButtons[win] = btn
end

-- Icono flotante abre el selector de ventanas
iconFrame.MouseEnter:Connect(function()
    for _,btn in pairs(windowButtons) do btn.Visible = true end
end)
iconFrame.MouseLeave:Connect(function()
    for _,btn in pairs(windowButtons) do btn.Visible = false end
end)

-- ### Ventana Visual ###
do
    local frame = windows.Visual

    -- ESP Toggle
    local espBtn = Instance.new("TextButton", frame)
    espBtn.Text = "ESP: OFF"
    espBtn.Position = UDim2.new(0, 20, 0, 60)
    espBtn.Size = UDim2.new(0, 120, 0, 28)
    espBtn.BackgroundColor3 = Color3.fromRGB(27,94,32)
    espBtn.TextColor3 = Color3.new(1,1,1)
    espBtn.Font = Enum.Font.Gotham
    espBtn.TextSize = 16

    local espEnabled = false
    espBtn.MouseButton1Click:Connect(function()
        espEnabled = not espEnabled
        espBtn.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    end)
    -- ESP básica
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
    spawn(function() while true do if espEnabled then applyESP() end wait(1) end end)

    -- Lista jugadores Brainrot, God, Secret
    local playerListLabel = Instance.new("TextLabel", frame)
    playerListLabel.Text = "Jugadores Brainrot, God, Secret:"
    playerListLabel.Position = UDim2.new(0, 20, 0, 100)
    playerListLabel.Size = UDim2.new(0, 260, 0, 22)
    playerListLabel.BackgroundTransparency = 1
    playerListLabel.TextColor3 = Color3.new(1,1,1)
    playerListLabel.Font = Enum.Font.GothamBold
    playerListLabel.TextSize = 15

    local playerListBox = Instance.new("TextBox", frame)
    playerListBox.Text = ""
    playerListBox.Position = UDim2.new(0, 20, 0, 122)
    playerListBox.Size = UDim2.new(0, 260, 0, 60)
    playerListBox.BackgroundTransparency = 0.5
    playerListBox.TextColor3 = Color3.new(1, 1, 1)
    playerListBox.Font = Enum.Font.Gotham
    playerListBox.TextSize = 14
    playerListBox.MultiLine = true
    playerListBox.ClearTextOnFocus = false

    local refreshPlayersBtn = Instance.new("TextButton", frame)
    refreshPlayersBtn.Text = "Actualizar"
    refreshPlayersBtn.Position = UDim2.new(0, 200, 0, 187)
    refreshPlayersBtn.Size = UDim2.new(0, 80, 0, 22)
    refreshPlayersBtn.BackgroundColor3 = Color3.fromRGB(27,94,32)
    refreshPlayersBtn.TextColor3 = Color3.new(1,1,1)
    refreshPlayersBtn.Font = Enum.Font.Gotham
    refreshPlayersBtn.TextSize = 12

    local function refreshPlayerList()
        local text = ""
        for _, plr in ipairs(Players:GetPlayers()) do
            local stats = plr:FindFirstChild("leaderstats")
            if stats then
                local tags = {}
                if stats:FindFirstChild("Brainrot") and stats.Brainrot.Value > 0 then table.insert(tags,"Brainrot") end
                if stats:FindFirstChild("God") and stats.God.Value > 0 then table.insert(tags,"God") end
                if stats:FindFirstChild("Secret") and stats.Secret.Value > 0 then table.insert(tags,"Secret") end
                if #tags > 0 then
                    text = text .. plr.Name .. " [" .. table.concat(tags,", ") .. "]\n"
                end
            end
        end
        playerListBox.Text = text ~= "" and text or "No hay jugadores especiales."
    end
    refreshPlayersBtn.MouseButton1Click:Connect(refreshPlayerList)
    refreshPlayerList()

    -- Base Time
    local baseListLabel = Instance.new("TextLabel", frame)
    baseListLabel.Text = "Tiempo de bases:"
    baseListLabel.Position = UDim2.new(0, 20, 0, 215)
    baseListLabel.Size = UDim2.new(0, 260, 0, 22)
    baseListLabel.BackgroundTransparency = 1
    baseListLabel.TextColor3 = Color3.new(1,1,1)
    baseListLabel.Font = Enum.Font.GothamBold
    baseListLabel.TextSize = 15

    local baseListBox = Instance.new("TextBox", frame)
    baseListBox.Text = ""
    baseListBox.Position = UDim2.new(0, 20, 0, 237)
    baseListBox.Size = UDim2.new(0, 260, 0, 60)
    baseListBox.BackgroundTransparency = 0.5
    baseListBox.TextColor3 = Color3.new(1, 1, 1)
    baseListBox.Font = Enum.Font.Gotham
    baseListBox.TextSize = 14
    baseListBox.MultiLine = true
    baseListBox.ClearTextOnFocus = false

    local refreshBasesBtn = Instance.new("TextButton", frame)
    refreshBasesBtn.Text = "Actualizar"
    refreshBasesBtn.Position = UDim2.new(0, 200, 0, 302)
    refreshBasesBtn.Size = UDim2.new(0, 80, 0, 22)
    refreshBasesBtn.BackgroundColor3 = Color3.fromRGB(27,94,32)
    refreshBasesBtn.TextColor3 = Color3.new(1,1,1)
    refreshBasesBtn.Font = Enum.Font.Gotham
    refreshBasesBtn.TextSize = 12

    local function refreshBaseList()
        local text = ""
        if workspace:FindFirstChild("Bases") then
            for _, base in ipairs(workspace.Bases:GetChildren()) do
                local timeLeft = base:FindFirstChild("TimeLeft")
                text = text .. (base.Name or "Base") .. ": "
                text = text .. (timeLeft and tostring(timeLeft.Value) .. "s" or "sin tiempo") .. "\n"
            end
            baseListBox.Text = text ~= "" and text or "No hay bases encontradas."
        end
    end
    refreshBasesBtn.MouseButton1Click:Connect(refreshBaseList)
    refreshBaseList()
end

-- ### Ventana Main ###
do
    local frame = windows.Main
    -- Velocidad
    local speedLabel = Instance.new("TextLabel", frame)
    speedLabel.Text = "Velocidad"
    speedLabel.Position = UDim2.new(0, 20, 0, 60)
    speedLabel.Size = UDim2.new(0, 120, 0, 30)
    speedLabel.BackgroundTransparency = 0.5
    speedLabel.TextColor3 = Color3.new(1,1,1)
    speedLabel.Font = Enum.Font.GothamSemibold
    speedLabel.TextSize = 18

    local speedBox = Instance.new("TextBox", frame)
    speedBox.Text = "16"
    speedBox.Position = UDim2.new(0, 150, 0, 60)
    speedBox.Size = UDim2.new(0, 120, 0, 30)
    speedBox.BackgroundTransparency = 0.5
    speedBox.Font = Enum.Font.GothamSemibold
    speedBox.TextSize = 18
    speedBox.TextColor3 = Color3.new(0,0.7,0)

    local jumpLabel = Instance.new("TextLabel", frame)
    jumpLabel.Text = "Super Jump"
    jumpLabel.Position = UDim2.new(0, 20, 0, 100)
    jumpLabel.Size = UDim2.new(0, 120, 0, 30)
    jumpLabel.BackgroundTransparency = 0.5
    jumpLabel.TextColor3 = Color3.new(1,1,1)
    jumpLabel.Font = Enum.Font.GothamSemibold
    jumpLabel.TextSize = 18

    local jumpBox = Instance.new("TextBox", frame)
    jumpBox.Text = "50"
    jumpBox.Position = UDim2.new(0, 150, 0, 100)
    jumpBox.Size = UDim2.new(0, 120, 0, 30)
    jumpBox.BackgroundTransparency = 0.5
    jumpBox.Font = Enum.Font.GothamSemibold
    jumpBox.TextSize = 18
    jumpBox.TextColor3 = Color3.new(0,0.7,0)

    local defaultSpeed, maxSpeed, minSpeed = 16, 500, 1
    local defaultJump = 50

    speedBox.FocusLost:Connect(function()
        local val = tonumber(speedBox.Text)
        if val and val >= minSpeed and val <= maxSpeed then
            humanoid.WalkSpeed = val
        else
            humanoid.WalkSpeed = defaultSpeed
            speedBox.Text = tostring(defaultSpeed)
        end
    end)
    jumpBox.FocusLost:Connect(function()
        local val = tonumber(jumpBox.Text)
        if val and val >= 1 and val <= 500 then
            humanoid.JumpPower = val
        else
            humanoid.JumpPower = defaultJump
            jumpBox.Text = tostring(defaultJump)
        end
    end)
    humanoid.WalkSpeed = defaultSpeed
    humanoid.JumpPower = defaultJump
end

-- ### Ventana AutoFarm ###
do
    local frame = windows.AutoFarm
    local autoFarmBtn = Instance.new("TextButton", frame)
    autoFarmBtn.Text = "AutoFarm: OFF"
    autoFarmBtn.Position = UDim2.new(0, 20, 0, 60)
    autoFarmBtn.Size = UDim2.new(0, 120, 0, 28)
    autoFarmBtn.BackgroundColor3 = Color3.fromRGB(27,94,32)
    autoFarmBtn.TextColor3 = Color3.new(1,1,1)
    autoFarmBtn.Font = Enum.Font.Gotham
    autoFarmBtn.TextSize = 16

    local autoFarmEnabled = false
    autoFarmBtn.MouseButton1Click:Connect(function()
        autoFarmEnabled = not autoFarmEnabled
        autoFarmBtn.Text = autoFarmEnabled and "AutoFarm: ON" or "AutoFarm: OFF"
    end)

    -- Selector de Brainrot para comprar
    local buyLabel = Instance.new("TextLabel", frame)
    buyLabel.Text = "Comprar Brainrot:"
    buyLabel.Position = UDim2.new(0, 20, 0, 100)
    buyLabel.Size = UDim2.new(0, 120, 0, 28)
    buyLabel.BackgroundTransparency = 1
    buyLabel.Font = Enum.Font.GothamBold
    buyLabel.TextSize = 15
    buyLabel.TextColor3 = Color3.new(1,1,1)

    local buyBox = Instance.new("TextBox", frame)
    buyBox.Text = "Brainrot"
    buyBox.Position = UDim2.new(0, 150, 0, 100)
    buyBox.Size = UDim2.new(0, 120, 0, 28)
    buyBox.BackgroundTransparency = 0.5
    buyBox.Font = Enum.Font.Gotham
    buyBox.TextSize = 15
    buyBox.TextColor3 = Color3.new(0,0.7,0)

    spawn(function()
        while true do
            if autoFarmEnabled and character and humanoid.Health > 0 then
                for _, obj in ipairs(workspace:GetChildren()) do
                    if obj.Name == "Farmable" and obj:IsA("Part") then
                        if (character.PrimaryPart.Position - obj.Position).Magnitude < 10 then
                            humanoid:MoveTo(obj.Position)
                        end
                    end
                end
                -- Auto Buy Brainrot seleccionado
                local leaderstats = player:FindFirstChild("leaderstats")
                if leaderstats then
                    local money = leaderstats:FindFirstChild("Money")
                    local productCost = 100
                    local buyEvent = game.ReplicatedStorage:FindFirstChild("BuyProduct")
                    if buyEvent and money and money.Value >= productCost then
                        buyEvent:FireServer(buyBox.Text)
                    end
                end
            end
            wait(1)
        end
    end)
end

-- Inicialmente muestra la ventana Main
windows.Main.Visible = true
