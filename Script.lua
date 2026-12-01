local Player = game.Players.LocalPlayer
local Character = Player.Character or Player.CharacterAdded:Wait()
local Root = Character:WaitForChild("HumanoidRootPart")
local Hum = Character:WaitForChild("Humanoid")
local UIS = game:GetService("UserInputService")

-- // CONFIG
local SQUEEZE_POWER = 155
local FORWARD_OOMPH = 18 
local DETECTION_DIST = 3.5 
local SYSTEM_ACTIVE = true 

-- // UI SETUP
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SqueezeGui"
ScreenGui.Parent = Player:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false 

local MainButton = Instance.new("TextButton")
MainButton.Name = "SqueezeButton"
MainButton.Size = UDim2.new(0, 60, 0, 30) 
MainButton.Position = UDim2.new(0.5, -30, 0.8, 0)
MainButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40) 
MainButton.BackgroundTransparency = 0.3 -- 0.3 Transparency
MainButton.BorderSizePixel = 2
MainButton.BorderColor3 = Color3.new(0, 0, 0)
MainButton.Text = "SQUEEZE ON"
MainButton.TextColor3 = Color3.new(1, 1, 1)
MainButton.Font = Enum.Font.SourceSansBold
MainButton.TextSize = 10 
MainButton.Parent = ScreenGui

-- // MODERN DRAGGING SYSTEM (PC & MOBILE)
local dragging, dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    MainButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

MainButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainButton.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

MainButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- // CORE LOGIC
local function canSqueeze()
    Character = Player.Character or Player.CharacterAdded:Wait()
    Root = Character:WaitForChild("HumanoidRootPart")
    Hum = Character:WaitForChild("Humanoid")

    if UIS:IsKeyDown(Enum.KeyCode.W) then return false end

    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {Character}
    
    local moveDir = Hum.MoveDirection.Magnitude > 0 and Hum.MoveDirection or Root.CFrame.LookVector
    
    local checkDirections = {
        moveDir,
        (CFrame.new(Vector3.zero, moveDir) * CFrame.Angles(0, math.rad(45), 0)).LookVector,
        (CFrame.new(Vector3.zero, moveDir) * CFrame.Angles(0, math.rad(-45), 0)).LookVector
    }

    for _, dir in pairs(checkDirections) do
        local res = workspace:Raycast(Root.Position, dir * DETECTION_DIST, params)
        if res then
            local topRes = workspace:Raycast(Root.Position + Vector3.new(0, 5, 0), dir * DETECTION_DIST, params)
            if not topRes then return true, dir end
        end
    end
    return false
end

local function doSqueeze()
    if not SYSTEM_ACTIVE then return end
    
    local success, direction = canSqueeze()
    if not success then return end

    for _, v in pairs(Root:GetChildren()) do
        if v:IsA("BodyVelocity") or v:IsA("BodyAngularVelocity") then v:Destroy() end
    end

    Root.AssemblyLinearVelocity = Vector3.new(
        direction.X * FORWARD_OOMPH, 
        SQUEEZE_POWER, 
        direction.Z * FORWARD_OOMPH
    )
    
    Hum:ChangeState(Enum.HumanoidStateType.Jumping)
end

-- // TOGGLE FUNCTION
local function toggleSystem()
    SYSTEM_ACTIVE = not SYSTEM_ACTIVE
    MainButton.Text = SYSTEM_ACTIVE and "SQUEEZE ON" or "SQUEEZE OFF"
    MainButton.TextColor3 = SYSTEM_ACTIVE and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
end

-- // CONNECTIONS
UIS.JumpRequest:Connect(doSqueeze)

MainButton.MouseButton1Click:Connect(toggleSystem)

-- Keypress changed to C
UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.C then
        toggleSystem()
    end
end)