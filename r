-- DELTA ANTI-BAT - FULL WORKING SOURCE Ⓞⓤⓢⓢⓐⓜⓐ
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- ===== COLORS =====
local C_MAIN_BG = Color3.fromRGB(10, 12, 10)
local C_CARD_BG = Color3.fromRGB(15, 26, 20)
local C_NEON_GREEN = Color3.fromRGB(0, 220, 90)
local C_TEXT_WHITE = Color3.fromRGB(255, 255, 255)
local C_TEXT_GRAY = Color3.fromRGB(130, 130, 130)
local C_TOGGLE_OFF = Color3.fromRGB(28, 28, 30)

-- ===== VARIABLES =====
local antiBatEnabled = false
local antiBatConnection = nil
local owned = false
local SPOOF_RANGE = 4000

-- ===== STEAL NETWORK OWNERSHIP =====
local function stealOwnership()
    if owned then return true end
    
    local char = player.Character
    if not char then return false end
    
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    
    pcall(function()
        game:GetService("NetworkClient"):SetOwnership(hrp, true)
        owned = true
    end)
    
    return owned
end

-- ===== ANTI-BAT CORE (WITH VELOCITY RESTORE) =====
local function startAntiBat()
    if antiBatConnection then return end
    
    if not stealOwnership() then
        print("⚠️ Failed to steal ownership, anti-bat may not work while holding items")
    end
    
    antiBatEnabled = true
    
    antiBatConnection = RunService.Heartbeat:Connect(function()
        if not antiBatEnabled then return end
        
        local char = player.Character
        if not char then return end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        
        -- SAVE real velocity
        local realVelocity = hrp.AssemblyLinearVelocity
        
        -- SET fake velocity (this makes aimbot miss)
        local fakeVelocity = Vector3.new(
            math.random(-SPOOF_RANGE, SPOOF_RANGE),
            realVelocity.Y,
            math.random(-SPOOF_RANGE, SPOOF_RANGE)
        )
        
        hrp.AssemblyLinearVelocity = fakeVelocity
        
        -- RESTORE real velocity (so you don't fly away)
        task.wait()
        if hrp and antiBatEnabled then
            hrp.AssemblyLinearVelocity = realVelocity
        end
    end)
end

local function stopAntiBat()
    antiBatEnabled = false
    if antiBatConnection then
        antiBatConnection:Disconnect()
        antiBatConnection = nil
    end
end

-- ===== UI CREATION =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Oussama_AntiBat"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = player.PlayerGui end

-- Main Frame
local mainFrame = Instance.new("Frame", ScreenGui)
mainFrame.Size = UDim2.new(0, 310, 0, 135)
mainFrame.Position = UDim2.new(0.5, -155, 0.4, -67)
mainFrame.BackgroundColor3 = C_MAIN_BG
mainFrame.BorderSizePixel = 0
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 6)

-- Draggable
local dragging, dragInput, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)
mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
mainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Title
local titleLabel = Instance.new("TextLabel", mainFrame)
titleLabel.Size = UDim2.new(0.8, 0, 0, 35)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Ⓞⓤⓢⓢⓐⓜⓐ anti bat | DELTA"
titleLabel.TextColor3 = C_TEXT_WHITE
titleLabel.Font = Enum.Font.GothamMedium
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Dot
local topDot = Instance.new("Frame", mainFrame)
topDot.Size = UDim2.new(0, 8, 0, 8)
topDot.Position = UDim2.new(1, -20, 0, 14)
topDot.BackgroundColor3 = C_NEON_GREEN
topDot.BorderSizePixel = 0
Instance.new("UICorner", topDot).CornerRadius = UDim.new(1, 0)

-- Card
local cardFrame = Instance.new("Frame", mainFrame)
cardFrame.Size = UDim2.new(1, -24, 0, 75)
cardFrame.Position = UDim2.new(0, 12, 0, 42)
cardFrame.BackgroundColor3 = Color3.fromRGB(15, 26, 20)
cardFrame.BorderSizePixel = 0
Instance.new("UICorner", cardFrame).CornerRadius = UDim.new(0, 10)

local cardStroke = Instance.new("UIStroke", cardFrame)
cardStroke.Color = C_NEON_GREEN
cardStroke.Thickness = 1.5

-- Label
local labelAntiBat = Instance.new("TextLabel", cardFrame)
labelAntiBat.Size = UDim2.new(0.6, 0, 0, 25)
labelAntiBat.Position = UDim2.new(0, 16, 0, 14)
labelAntiBat.BackgroundTransparency = 1
labelAntiBat.Text = "Anti Bat"
labelAntiBat.TextColor3 = C_TEXT_WHITE
labelAntiBat.Font = Enum.Font.GothamBold
labelAntiBat.TextSize = 18
labelAntiBat.TextXAlignment = Enum.TextXAlignment.Left

-- Status
local statusLabel = Instance.new("TextLabel", cardFrame)
statusLabel.Size = UDim2.new(0.6, 0, 0, 20)
statusLabel.Position = UDim2.new(0, 16, 0, 39)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "INACTIVE"
statusLabel.TextColor3 = C_TEXT_GRAY
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 12
statusLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Toggle
local toggleTrack = Instance.new("Frame", cardFrame)
toggleTrack.Size = UDim2.new(0, 46, 0, 24)
toggleTrack.Position = UDim2.new(1, -62, 0.5, -12)
toggleTrack.BackgroundColor3 = C_TOGGLE_OFF
toggleTrack.BorderSizePixel = 0
Instance.new("UICorner", toggleTrack).CornerRadius = UDim.new(1, 0)

local toggleThumb = Instance.new("Frame", toggleTrack)
toggleThumb.Size = UDim2.new(0, 18, 0, 18)
toggleThumb.Position = UDim2.new(0, 3, 0.5, -9)
toggleThumb.BackgroundColor3 = C_TEXT_WHITE
toggleThumb.BorderSizePixel = 0
Instance.new("UICorner", toggleThumb).CornerRadius = UDim.new(1, 0)

local clickBtn = Instance.new("TextButton", toggleTrack)
clickBtn.Size = UDim2.new(1, 0, 1, 0)
clickBtn.BackgroundTransparency = 1
clickBtn.Text = ""

-- Toggle Logic
clickBtn.MouseButton1Click:Connect(function()
    if not antiBatEnabled then
        startAntiBat()
        statusLabel.Text = "ACTIVE"
        statusLabel.TextColor3 = C_NEON_GREEN
        TweenService:Create(toggleTrack, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(10, 45, 25)}):Play()
        TweenService:Create(toggleThumb, TweenInfo.new(0.15), {Position = UDim2.new(1, -21, 0.5, -9)}):Play()
    else
        stopAntiBat()
        statusLabel.Text = "INACTIVE"
        statusLabel.TextColor3 = C_TEXT_GRAY
        TweenService:Create(toggleTrack, TweenInfo.new(0.15), {BackgroundColor3 = C_TOGGLE_OFF}):Play()
        TweenService:Create(toggleThumb, TweenInfo.new(0.15), {Position = UDim2.new(0, 3, 0.5, -9)}):Play()
    end
end)

print("✅ Delta Anti-Bat Loaded - Turn ON then hold your weapon")
