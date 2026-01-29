-- FERRAMENTA DE BLOCOS NÃO ANCORADOS - BODYVELOCITY (MAIS AGRESSIVO)
-- Pegar blocos + Congelar no ar

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local grabEnabled = false
local heldBlock = nil
local holdDistance = 10
local grabConnection = nil
local bodyVelocity = nil
local bodyGyro = nil
local holdingMinus = false
local holdingPlus = false

-- GUI Principal
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "UnanchoredBlocksGUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Frame Principal
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 240, 0, 180)
mainFrame.Position = UDim2.new(0.5, -120, 0.3, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(100, 200, 255)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

-- Barra de Título
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🧲 Move Blocos"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

-- Botão Minimizar
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -65, 0, 2.5)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
minimizeBtn.Text = "➖"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 14
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Parent = titleBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(1, 0)
minCorner.Parent = minimizeBtn

-- Botão Fechar
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -33, 0, 2.5)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 16
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

-- Botão Minimizado
local miniButton = Instance.new("TextButton")
miniButton.Size = UDim2.new(0, 50, 0, 50)
miniButton.Position = UDim2.new(0, 10, 0, 150)
miniButton.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
miniButton.Text = "🧲"
miniButton.TextColor3 = Color3.fromRGB(255, 255, 255)
miniButton.TextSize = 26
miniButton.Font = Enum.Font.GothamBold
miniButton.Active = true
miniButton.Draggable = true
miniButton.Visible = false
miniButton.Parent = screenGui

local miniCorner2 = Instance.new("UICorner")
miniCorner2.CornerRadius = UDim.new(1, 0)
miniCorner2.Parent = miniButton

-- Botão: Pegar Blocos
local grabBtn = Instance.new("TextButton")
grabBtn.Size = UDim2.new(1, -20, 0, 40)
grabBtn.Position = UDim2.new(0, 10, 0, 45)
grabBtn.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
grabBtn.Text = "✋ Pegar Blocos: OFF"
grabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
grabBtn.TextSize = 12
grabBtn.Font = Enum.Font.GothamBold
grabBtn.Parent = mainFrame

local grabCorner = Instance.new("UICorner")
grabCorner.CornerRadius = UDim.new(0, 8)
grabCorner.Parent = grabBtn

-- Botão: Congelar Bloco
local freezeBtn = Instance.new("TextButton")
freezeBtn.Size = UDim2.new(1, -20, 0, 40)
freezeBtn.Position = UDim2.new(0, 10, 0, 92)
freezeBtn.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
freezeBtn.Text = "🔒 Congelar Bloco"
freezeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
freezeBtn.TextSize = 12
freezeBtn.Font = Enum.Font.GothamBold
freezeBtn.Parent = mainFrame

local freezeCorner = Instance.new("UICorner")
freezeCorner.CornerRadius = UDim.new(0, 8)
freezeCorner.Parent = freezeBtn

-- Frame de Distância
local distanceFrame = Instance.new("Frame")
distanceFrame.Size = UDim2.new(1, -20, 0, 50)
distanceFrame.Position = UDim2.new(0, 10, 0, 120)
distanceFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
distanceFrame.BorderSizePixel = 0
distanceFrame.Visible = false
distanceFrame.Parent = mainFrame

local distanceCorner = Instance.new("UICorner")
distanceCorner.CornerRadius = UDim.new(0, 8)
distanceCorner.Parent = distanceFrame

local distanceLabel = Instance.new("TextLabel")
distanceLabel.Size = UDim2.new(1, 0, 0, 20)
distanceLabel.Position = UDim2.new(0, 0, 0, 2)
distanceLabel.BackgroundTransparency = 1
distanceLabel.Text = "📏 Distância: 10"
distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
distanceLabel.TextSize = 11
distanceLabel.Font = Enum.Font.GothamBold
distanceLabel.Parent = distanceFrame

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0, 50, 0, 25)
minusBtn.Position = UDim2.new(0, 10, 0, 22)
minusBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
minusBtn.Text = "-"
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.TextSize = 18
minusBtn.Font = Enum.Font.GothamBold
minusBtn.Parent = distanceFrame

local minusBtnCorner = Instance.new("UICorner")
minusBtnCorner.CornerRadius = UDim.new(0, 6)
minusBtnCorner.Parent = minusBtn

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0, 50, 0, 25)
plusBtn.Position = UDim2.new(1, -60, 0, 22)
plusBtn.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
plusBtn.Text = "+"
plusBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
plusBtn.TextSize = 18
plusBtn.Font = Enum.Font.GothamBold
plusBtn.Parent = distanceFrame

local plusBtnCorner = Instance.new("UICorner")
plusBtnCorner.CornerRadius = UDim.new(0, 6)
plusBtnCorner.Parent = plusBtn

-- MIRA NO CENTRO DA TELA
local crosshair = Instance.new("Frame")
crosshair.Name = "Crosshair"
crosshair.Size = UDim2.new(0, 4, 0, 4)
crosshair.Position = UDim2.new(0.5, -2, 0.48, -2)
crosshair.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
crosshair.BorderSizePixel = 0
crosshair.ZIndex = 10
crosshair.Parent = screenGui

local crosshairCorner = Instance.new("UICorner")
crosshairCorner.CornerRadius = UDim.new(1, 0)
crosshairCorner.Parent = crosshair

local crosshairH = Instance.new("Frame")
crosshairH.Size = UDim2.new(0, 16, 0, 2)
crosshairH.Position = UDim2.new(0.5, -8, 0.48, -1)
crosshairH.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
crosshairH.BorderSizePixel = 0
crosshairH.ZIndex = 10
crosshairH.Parent = screenGui

local crosshairV = Instance.new("Frame")
crosshairV.Size = UDim2.new(0, 2, 0, 16)
crosshairV.Position = UDim2.new(0.5, -1, 0.48, -8)
crosshairV.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
crosshairV.BorderSizePixel = 0
crosshairV.ZIndex = 10
crosshairV.Parent = screenGui

-- Função: Pegar Bloco (APENAS NÃO ANCORADOS)
local function getTargetBlock()
    local ray = camera:ScreenPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {player.Character}
    
    local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
    
    if result and result.Instance:IsA("BasePart") and not result.Instance.Anchored then
        return result.Instance
    end
    
    return nil
end

-- Função: Soltar Bloco
local function releaseBlock()
    if bodyVelocity then
        bodyVelocity:Destroy()
        bodyVelocity = nil
    end
    if bodyGyro then
        bodyGyro:Destroy()
        bodyGyro = nil
    end
    heldBlock = nil
    distanceFrame.Visible = false
    mainFrame.Size = UDim2.new(0, 240, 0, 180)
end

-- Botão: Pegar Blocos
grabBtn.MouseButton1Click:Connect(function()
    grabEnabled = not grabEnabled
    
    if grabEnabled then
        grabBtn.Text = "✋ Pegar Blocos: ON"
        grabBtn.BackgroundColor3 = Color3.fromRGB(40, 167, 69)
        distanceFrame.Visible = true
        mainFrame.Size = UDim2.new(0, 240, 0, 240)
        
        grabConnection = RunService.RenderStepped:Connect(function()
            if grabEnabled then
                if not heldBlock then
                    local targetBlock = getTargetBlock()
                    
                    if targetBlock and not targetBlock.Anchored then
                        heldBlock = targetBlock
                        
                        -- TORNA VOCÊ O DONO DO BLOCO
                        pcall(function()
                            if heldBlock:CanSetNetworkOwnership() then
                                heldBlock:SetNetworkOwner(player)
                            end
                        end)
                        
                        -- SE O BLOCO ESTÁ CONGELADO, DESCONGELA ELE
                        local frozenPos = heldBlock:FindFirstChild("FrozenPosition")
                        local frozenGyro = heldBlock:FindFirstChild("FrozenGyro")
                        
                        if frozenPos then
                            frozenPos:Destroy()
                        end
                        if frozenGyro then
                            frozenGyro:Destroy()
                        end
                        
                        -- Define distância inicial
                        local charPos = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                        if charPos then
                            holdDistance = (targetBlock.Position - charPos.Position).Magnitude
                            distanceLabel.Text = "📏 Distância: " .. math.floor(holdDistance)
                        end
                        
                        -- 🔥 NOVO: USA BODYVELOCITY em vez de BodyPosition (mais agressivo!)
                        bodyVelocity = Instance.new("BodyVelocity")
                        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
                        bodyVelocity.P = 10000
                        bodyVelocity.Parent = heldBlock
                        
                        -- CRIA BODYGYRO COM FORÇA ULTRA AUMENTADA
                        bodyGyro = Instance.new("BodyGyro")
                        bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                        bodyGyro.D = 2500
                        bodyGyro.P = 50000
                        bodyGyro.CFrame = heldBlock.CFrame
                        bodyGyro.Parent = heldBlock
                    end
                end
                
                -- FORÇA VOCÊ COMO DONO CONTINUAMENTE
                if heldBlock and heldBlock.Parent then
                    pcall(function()
                        if heldBlock:CanSetNetworkOwnership() then
                            heldBlock:SetNetworkOwner(player)
                        end
                    end)
                end
                
                -- 🔥 Atualiza VELOCIDADE do bloco em direção à posição desejada
                if heldBlock and heldBlock.Parent and not heldBlock.Anchored and bodyVelocity then
                    local targetPos = camera.CFrame.Position + (camera.CFrame.LookVector * holdDistance)
                    local direction = (targetPos - heldBlock.Position)
                    
                    -- Calcula velocidade proporcional à distância (quanto mais longe, mais rápido)
                    local speed = math.clamp(direction.Magnitude * 5, 0, 200)
                    bodyVelocity.Velocity = direction.Unit * speed
                    
                elseif heldBlock and (not heldBlock.Parent or heldBlock.Anchored) then
                    releaseBlock()
                end
            end
        end)
    else
        grabBtn.Text = "✋ Pegar Blocos: OFF"
        grabBtn.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
        releaseBlock()
        
        if grabConnection then
            grabConnection:Disconnect()
            grabConnection = nil
        end
    end
end)

-- Botão: Congelar Bloco
freezeBtn.MouseButton1Click:Connect(function()
    if heldBlock and heldBlock.Parent and bodyVelocity then
        -- Congela o bloco na posição atual
        local currentPos = heldBlock.Position
        
        -- Remove o bodyVelocity que estava seguindo a câmera
        if bodyVelocity then
            bodyVelocity:Destroy()
        end
        if bodyGyro then
            bodyGyro:Destroy()
        end
        
        -- 🔥 Cria BodyPosition FIXO para congelar (não velocity)
        local freezePosition = Instance.new("BodyPosition")
        freezePosition.Name = "FrozenPosition"
        freezePosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        freezePosition.D = 5000
        freezePosition.P = 100000
        freezePosition.Position = currentPos
        freezePosition.Parent = heldBlock
        
        local freezeGyro = Instance.new("BodyGyro")
        freezeGyro.Name = "FrozenGyro"
        freezeGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        freezeGyro.D = 2500
        freezeGyro.P = 50000
        freezeGyro.CFrame = heldBlock.CFrame
        freezeGyro.Parent = heldBlock
        
        -- Solta o bloco do controle
        bodyVelocity = nil
        bodyGyro = nil
        heldBlock = nil
        
        -- DESATIVA O PEGAR BLOCOS
        grabEnabled = false
        grabBtn.Text = "✋ Pegar Blocos: OFF"
        grabBtn.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
        distanceFrame.Visible = false
        mainFrame.Size = UDim2.new(0, 240, 0, 180)
        
        if grabConnection then
            grabConnection:Disconnect()
            grabConnection = nil
        end
        
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "🔒 Bloco Congelado!";
            Text = "O bloco está travado no ar";
            Duration = 2;
        })
    else
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "⚠️ Aviso";
            Text = "Você precisa estar segurando um bloco!";
            Duration = 2;
        })
    end
end)

-- Segurar botões + e -
minusBtn.MouseButton1Down:Connect(function()
    holdingMinus = true
end)

minusBtn.MouseButton1Up:Connect(function()
    holdingMinus = false
end)

plusBtn.MouseButton1Down:Connect(function()
    holdingPlus = true
end)

plusBtn.MouseButton1Up:Connect(function()
    holdingPlus = false
end)

-- Atualizar distância continuamente
RunService.RenderStepped:Connect(function()
    if holdingMinus then
        holdDistance = math.max(3, holdDistance - 0.5)
        distanceLabel.Text = "📏 Distância: " .. math.floor(holdDistance)
    end
    
    if holdingPlus then
        holdDistance = holdDistance + 0.5
        distanceLabel.Text = "📏 Distância: " .. math.floor(holdDistance)
    end
end)

-- Botão: Minimizar
minimizeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    miniButton.Visible = true
end)

-- Botão: Restaurar
miniButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = true
    miniButton.Visible = false
end)

-- Botão: Fechar
closeBtn.MouseButton1Click:Connect(function()
    grabEnabled = false
    releaseBlock()
    
    if grabConnection then
        grabConnection:Disconnect()
    end
    
    screenGui:Destroy()
end)

print("✅ Ferramenta de Blocos Carregada! (BODYVELOCITY)")
print("✋ Usa BodyVelocity (mais agressivo)")
print("🔒 Congelar blocos no ar")
print("🚀 Deve funcionar melhor com blocos no chão!")
