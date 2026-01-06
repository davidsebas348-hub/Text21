--[[
AUTOFARM DE COINS COMPLETO
- AutoFarm estable
- AntiTrap funcional
- AutoJump constante
- GodMode confiable
- GUI movible con botones
- Contador confiable
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- RemoteEvent opcional
local collectRemote = ReplicatedStorage:FindFirstChild("CollectCoinEvent")
if collectRemote and not collectRemote:IsA("RemoteEvent") then
    collectRemote = nil
end

-- ===== Variables =====
local char = player.Character or player.CharacterAdded:Wait()
local humanoid = char:WaitForChild("Humanoid")
local root = char:WaitForChild("HumanoidRootPart")

local autofarming = false
local godmodeActive = false
local antiTrapActive = false
local autoJumpActive = false
local coinsCollected = 0

local collectedSet = {}
local connectedSet = {}
local healthConn

-- ===== GUI =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoCoinGui"
screenGui.Parent = PlayerGui
screenGui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 220)
frame.Position = UDim2.new(0.04, 0, 0.7, 0)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BorderSizePixel = 0
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,8)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -12, 0, 28)
title.Position = UDim2.new(0, 6, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(220,220,220)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "Auto collect coins (algunas funciones no sirven)"

local countLabel = Instance.new("TextLabel", frame)
countLabel.Size = UDim2.new(1, -12, 0, 26)
countLabel.Position = UDim2.new(0,6,0,36)
countLabel.BackgroundTransparency = 1
countLabel.TextColor3 = Color3.fromRGB(255,255,255)
countLabel.Font = Enum.Font.SourceSansBold
countLabel.TextSize = 16
countLabel.Text = "Coins: 0"

-- Botones
local btnAutoFarm = Instance.new("TextButton", frame)
btnAutoFarm.Size = UDim2.new(1, -12, 0, 34)
btnAutoFarm.Position = UDim2.new(0,6,0,66)
btnAutoFarm.Text = "AutoFarm: OFF"
btnAutoFarm.Font = Enum.Font.SourceSansBold
btnAutoFarm.TextScaled = true
btnAutoFarm.BackgroundColor3 = Color3.fromRGB(60,150,80)
btnAutoFarm.TextColor3 = Color3.fromRGB(255,255,255)

local btnGodMode = Instance.new("TextButton", frame)
btnGodMode.Size = UDim2.new(1, -12, 0, 34)
btnGodMode.Position = UDim2.new(0,6,0,106)
btnGodMode.Text = "GodMode: OFF"
btnGodMode.Font = Enum.Font.SourceSansBold
btnGodMode.TextScaled = true
btnGodMode.BackgroundColor3 = Color3.fromRGB(200,60,60)
btnGodMode.TextColor3 = Color3.fromRGB(255,255,255)

local btnAntiTrap = Instance.new("TextButton", frame)
btnAntiTrap.Size = UDim2.new(1, -12, 0, 34)
btnAntiTrap.Position = UDim2.new(0,6,0,146)
btnAntiTrap.Text = "AntiTrap: OFF"
btnAntiTrap.Font = Enum.Font.SourceSansBold
btnAntiTrap.TextScaled = true
btnAntiTrap.BackgroundColor3 = Color3.fromRGB(100,100,250)
btnAntiTrap.TextColor3 = Color3.fromRGB(255,255,255)

local btnAutoJump = Instance.new("TextButton", frame)
btnAutoJump.Size = UDim2.new(1, -12, 0, 28)
btnAutoJump.Position = UDim2.new(0,6,0,186)
btnAutoJump.Text = "AutoJump: OFF"
btnAutoJump.Font = Enum.Font.SourceSansBold
btnAutoJump.TextScaled = true
btnAutoJump.BackgroundColor3 = Color3.fromRGB(180,180,60)
btnAutoJump.TextColor3 = Color3.fromRGB(255,255,255)

-- ===== Funciones =====
local function applyGodMode()
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Health = humanoid.MaxHealth
        if healthConn then healthConn:Disconnect() end
        healthConn = humanoid.HealthChanged:Connect(function()
            if godmodeActive and humanoid.Health < humanoid.MaxHealth then
                humanoid.Health = humanoid.MaxHealth
            end
        end)
    end
end

local function deactivateGodMode()
    if healthConn then
        healthConn:Disconnect()
        healthConn = nil
    end
end

-- ===== Coin Helpers =====
local function isCoinPart(part)
    if not part or not part:IsA("BasePart") then return false end
    if part.Transparency > 0.9 then return false end -- coins invisibles ignoradas
    local n = part.Name:lower()
    return n:find("coin") or n:find("money") or n:find("cash")
end

local function findAllCoins()
    local list = {}
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if isCoinPart(inst) and not collectedSet[inst] then
            table.insert(list, inst)
        elseif inst:IsA("Model") then
            for _, c in ipairs(inst:GetDescendants()) do
                if isCoinPart(c) and not collectedSet[c] then
                    table.insert(list, c)
                end
            end
        end
    end
    return list
end

local function handleCoinTouch(coinPart, otherPart)
    if not coinPart or not otherPart then return end
    if collectedSet[coinPart] then return end
    local pl = Players:GetPlayerFromCharacter(otherPart.Parent)
    if pl ~= player then return end
    collectedSet[coinPart] = true
    coinsCollected += 1
    countLabel.Text = "Coins: "..coinsCollected
    pcall(function()
        coinPart.Transparency = 1
        coinPart.CanCollide = false
        coinPart.Anchored = true
        task.delay(0.05,function()
            if coinPart and coinPart.Parent then coinPart:Destroy() end
        end)
    end)
end

local function connectCoinPart(part)
    if not part or not part:IsA("BasePart") then return end
    if connectedSet[part] then return end
    connectedSet[part] = true
    part.Touched:Connect(function(other)
        handleCoinTouch(part, other)
    end)
end

local function connectAllExistingCoins()
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if isCoinPart(inst) then
            connectCoinPart(inst)
        elseif inst:IsA("Model") then
            for _, c in ipairs(inst:GetDescendants()) do
                if isCoinPart(c) then connectCoinPart(c) end
            end
        end
    end
end

Workspace.DescendantAdded:Connect(function(inst)
    task.wait(0.03)
    if isCoinPart(inst) then
        connectCoinPart(inst)
    elseif inst:IsA("Model") then
        for _, c in ipairs(inst:GetDescendants()) do
            if isCoinPart(c) then connectCoinPart(c) end
        end
    end
end)

-- ===== Pathfinding AutoFarm =====
local function walkToPosition(pos)
    if not root or not humanoid then return end
    local path = PathfindingService:CreatePath({
        AgentRadius = 2,
        AgentHeight = 5,
        AgentCanJump = true
    })
    local success = pcall(function() path:ComputeAsync(root.Position,pos) end)
    if not success then return end
    if path.Status == Enum.PathStatus.Success then
        for _, wp in ipairs(path:GetWaypoints()) do
            if not autofarming then return end
            humanoid:MoveTo(wp.Position)
            humanoid.MoveToFinished:Wait()
        end
    end
end

-- ===== Loop AutoFarm =====
local function startAutoFarmLoop()
    task.spawn(function()
        local lastPos = root.Position
        local stuckTime = 0
        while autofarming do
            task.wait(0.05)
            -- Respawn check
            if not player.Character or not player.Character.Parent then
                task.wait(1)
                char = player.Character or player.CharacterAdded:Wait()
                humanoid = char:WaitForChild("Humanoid")
                root = char:WaitForChild("HumanoidRootPart")
            end

            -- AutoJump
            if autoJumpActive and humanoid then
                humanoid.Jump = true
            end

            local coins = findAllCoins()
            if #coins == 0 then
                task.wait(0.1)
                continue
            end

            table.sort(coins,function(a,b)
                return (a.Position-root.Position).Magnitude < (b.Position-root.Position).Magnitude
            end)
            local target = coins[1]
            if target and target.Parent then
                -- AntiTrap
                if antiTrapActive then
                    if (root.Position - lastPos).Magnitude < 1 then
                        stuckTime += 0.05
                        if stuckTime > 0.5 then humanoid.Jump = true end
                        if stuckTime > 1.5 then
                            root.CFrame = CFrame.new(target.Position + Vector3.new(0,2,0))
                            stuckTime = 0
                        end
                    else
                        stuckTime = 0
                    end
                    lastPos = root.Position
                end

                walkToPosition(target.Position)
                task.wait(0.2)
            end
        end
    end)
end

-- ===== Botones =====
btnAutoFarm.MouseButton1Click:Connect(function()
    autofarming = not autofarming
    if autofarming then
        btnAutoFarm.Text = "AutoFarm: ON"
        connectAllExistingCoins()
        startAutoFarmLoop()
    else
        btnAutoFarm.Text = "AutoFarm: OFF"
    end
end)

btnAntiTrap.MouseButton1Click:Connect(function()
    antiTrapActive = not antiTrapActive
    btnAntiTrap.Text = antiTrapActive and "AntiTrap: ON" or "AntiTrap: OFF"
end)

btnAutoJump.MouseButton1Click:Connect(function()
    autoJumpActive = not autoJumpActive
    btnAutoJump.Text = autoJumpActive and "AutoJump: ON" or "AutoJump: OFF"
end)

btnGodMode.MouseButton1Click:Connect(function()
    godmodeActive = not godmodeActive
    btnGodMode.Text = godmodeActive and "GodMode: ON" or "GodMode: OFF"
    if godmodeActive then applyGodMode() else deactivateGodMode() end
end)

-- ===== Respawn Handling =====
player.CharacterAdded:Connect(function(c)
    char = c
    humanoid = char:WaitForChild("Humanoid")
    root = char:WaitForChild("HumanoidRootPart")
    if godmodeActive then applyGodMode() end
end)

-- ===== GUI Movible =====
local dragging, dragInput, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                   startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Inicializar
connectAllExistingCoins()
