-- =============================================
-- Enhanced Auto Combat GUI
-- Auto Mop controls all
-- =============================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local events = ReplicatedStorage:FindFirstChild("events")
local MainKeys = events and events:FindFirstChild("MainKeys")
local SoloPlrEvents = events and events:FindFirstChild("SoloPlrEvents")
local ValueChange = events and events:FindFirstChild("ValueChange")

local AnimationSystem
pcall(function()
    AnimationSystem = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("AnimationSystem"))
end)

-- ================= CHARACTER SETUP =================
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid", 5)
local playerFolder = character:WaitForChild("Player", 5)
local animator = humanoid:WaitForChild("Animator")

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = newChar:WaitForChild("Humanoid", 5)
    playerFolder = newChar:WaitForChild("Player", 5)
    animator = humanoid:WaitForChild("Animator")
end)

-- ================= SAFETY CHECK =================
local function charSafetyCheck()
    if not character or not character.Parent then return false end
    if not humanoid or humanoid.Health <= 0 then return false end
    local keyChecker = playerFolder and playerFolder:FindFirstChild("KeyChecker")
    local ragdoll = playerFolder and playerFolder:FindFirstChild("Damages") and
                    playerFolder.Damages:FindFirstChild("Ragdoll")
    if keyChecker and keyChecker:IsA("BoolValue") and not keyChecker.Value then return false end
    if ragdoll and ragdoll:IsA("BoolValue") and ragdoll.Value then return false end
    return true
end

-- ================= SETTINGS =================
local weightDebounce = false
local dragRunning = false
local mopRunning = false
local escapeRunning = false
local headlockRunning = false
local weightRunning = false
local escapeConnection = nil
local dragConnection = nil

-- ================= AUTO FUNCTIONS =================
local function startAutoDrag()
    if dragRunning then return end
    dragRunning = true
    dragConnection = task.spawn(function()
        while dragRunning and character and character.Parent do
            if not charSafetyCheck() then task.wait(0.5) continue end
            if MainKeys then pcall(function() MainKeys:FireServer("Drag") end) end
            task.wait(1)
        end
    end)
end

local function stopAutoDrag()
    dragRunning = false
    if dragConnection then task.cancel(dragConnection) dragConnection = nil end
end

local function startAutoMop()
    if mopRunning then return end
    mopRunning = true
    task.spawn(function()
        while mopRunning and character and character.Parent do
            if not charSafetyCheck() then task.wait(0.4) continue end
            local animToPlay = character:FindFirstChild(character.Name) and "Mop2" or "Mop"
            if AnimationSystem then pcall(function() AnimationSystem.PlayAnimation(character, animToPlay) end) end
            if MainKeys then pcall(function() MainKeys:FireServer("Punch") end) end
            task.wait(0.5)
        end
    end)
end

local function stopAutoMop() mopRunning = false end

-- ================= AUTO WEIGHT =================
local function startAutoWeight()
    if weightRunning then return end
    weightRunning = true
    task.spawn(function()
        while weightRunning and character and character.Parent do
            if not charSafetyCheck() then task.wait(0.4) continue end
            if MainKeys then pcall(function() MainKeys:FireServer("Weight") end) end
            task.wait(0.3)  -- Fast spam
        end
    end)
end

local function stopAutoWeight()
    weightRunning = false
end

-- ================= AUTO ESCAPE =================
local function startAutoEscape()
    if escapeRunning then return end
    escapeRunning = true
    escapeConnection = task.spawn(function()
        while escapeRunning and character and character.Parent do
            pcall(function()
                local damages = character:WaitForChild("Player",1):WaitForChild("Damages",1):WaitForChild("values",1):WaitForChild("DamageTool",1)
                local escaped = damages:WaitForChild("Escaped",1)
                if ValueChange then ValueChange:FireServer(escaped, true) end
            end)
            task.wait(0.1)
        end
    end)
end

local function stopAutoEscape()
    escapeRunning = false
    if escapeConnection then task.cancel(escapeConnection) escapeConnection = nil end
end

-- ================= AUTO HEADLOCK =================
local function startAutoHeadlock()
    if headlockRunning then return end
    headlockRunning = true
    task.spawn(function()
        while headlockRunning and character and character.Parent do
            if not charSafetyCheck() then task.wait(0.5) continue end
            pcall(function()
                local anim = Instance.new("Animation")
                anim.AnimationId = "rbxassetid://84747945089379"
                local track = animator:LoadAnimation(anim)
                track.Priority = Enum.AnimationPriority.Action2
                track.Looped = false
                track:Play()
                track.Stopped:Once(function()
                    if MainKeys then MainKeys:FireServer("DamageTool") end
                    anim:Destroy()
                end)
            end)
            task.wait(2)
        end
    end)
end

local function stopAutoHeadlock() headlockRunning = false end

-- ================= SINGLE PRESS FUNCTIONS =================
local function doStomp()
    if not charSafetyCheck() then return end
    pcall(function()
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://16069201225"
        local track = animator:LoadAnimation(anim)
        track.Priority = Enum.AnimationPriority.Action
        track:Play()
        task.delay(2, function() anim:Destroy() end)
    end)
    if MainKeys then pcall(function() MainKeys:FireServer("Stomp") end) end
end

local function doPush()
    if not charSafetyCheck() then return end
    pcall(function()
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://114623424134605"
        local track = animator:LoadAnimation(anim)
        track.Priority = Enum.AnimationPriority.Action
        track:Play()
        task.delay(2, function() anim:Destroy() end)
    end)
    if MainKeys then pcall(function() MainKeys:FireServer("Push") end) end
end

local function doHeal()
    if not charSafetyCheck() then return end
    if SoloPlrEvents then
        pcall(function()
            local args = { "Health" }
            SoloPlrEvents:FireServer(unpack(args))
        end)
    end
end

-- ================= GUI =================
local PANEL_COLOR = Color3.fromRGB(120, 70, 180)
local TITLE_COLOR = Color3.fromRGB(90, 40, 150)
local STROKE_COLOR = Color3.fromRGB(200, 160, 255)
local BUTTON_BASE = Color3.fromRGB(140, 90, 200)
local BUTTON_ON = Color3.fromRGB(180, 130, 255)
local BUTTON_FLASH = Color3.fromRGB(220, 180, 255)

local sg = Instance.new("ScreenGui")
sg.Name = "AutoCombatGUI"
sg.ResetOnSpawn = false
sg.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 180, 0, 365)
panel.Position = UDim2.new(0.98, -200, 0.98, -385)
panel.BackgroundColor3 = PANEL_COLOR
panel.BackgroundTransparency = 0.35
panel.Parent = sg
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = STROKE_COLOR
stroke.Thickness = 1.5
stroke.Parent = panel

-- Title Bar + Drag
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 28)
titleBar.BackgroundColor3 = TITLE_COLOR
titleBar.BackgroundTransparency = 0.3
titleBar.Parent = panel
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 12)

local dragging, dragStart, startPos, dragInput
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
    end
end)

titleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- ================= Control Button Creator =================
local function createControl(name, yOffset, startFunc, stopFunc)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.92, 0, 0, 36)
    btn.Position = UDim2.new(0.04, 0, 0, yOffset)
    btn.BackgroundColor3 = BUTTON_BASE
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 14
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = name .. " OFF"
    btn.Parent = panel
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        if name == "Auto Weight" and weightDebounce then return end
        if name == "Auto Weight" then
            weightDebounce = true
            task.delay(0.3, function() weightDebounce = false end)
        end

        local isOn = btn.Text:find("ON") ~= nil
        local shouldTurnOn = not isOn

        if shouldTurnOn then
            btn.Text = name .. " ON"
            btn.BackgroundColor3 = BUTTON_ON
            startFunc()
        else
            btn.Text = name .. " OFF"
            btn.BackgroundColor3 = BUTTON_BASE
            stopFunc()
        end
    end)
    return btn
end

-- ================= Single Button Creator =================
local function createSingleButton(name, yOffset, actionFunc, baseColor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.92, 0, 0, 36)
    btn.Position = UDim2.new(0.04, 0, 0, yOffset)
    btn.BackgroundColor3 = baseColor or BUTTON_BASE
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 14
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = name
    btn.Parent = panel
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        btn.BackgroundColor3 = BUTTON_FLASH
        task.spawn(actionFunc)
        task.delay(0.15, function()
            btn.BackgroundColor3 = baseColor or BUTTON_BASE
        end)
    end)
    return btn
end

-- ================= BUTTONS =================
local y = 38
local dragBtn     = createControl("Auto Drag", y, startAutoDrag, stopAutoDrag); y += 40
local mopBtn      = createControl("Auto Mop", y, startAutoMop, stopAutoMop); y += 40
local weightBtn   = createControl("Auto Weight", y, startAutoWeight, stopAutoWeight); y += 40
local escapeBtn   = createControl("Auto Escape", y, startAutoEscape, stopAutoEscape); y += 40
local headlockBtn = createControl("Auto Headlock", y, startAutoHeadlock, stopAutoHeadlock); y += 40

-- Single Press Buttons
local stompBtn = createSingleButton("Stomp", y, doStomp); y += 40
local pushBtn  = createSingleButton("Push", y, doPush); y += 40
local healBtn  = createSingleButton("Heal", y, doHeal); y += 40

-- ================= AUTO MOP MASTER CONTROL =================
mopBtn.MouseButton1Click:Connect(function()
    task.wait()
    local shouldBeOn = mopRunning
    local functions = {
        {dragBtn, startAutoDrag, stopAutoDrag},
        {weightBtn, startAutoWeight, stopAutoWeight},
        {escapeBtn, startAutoEscape, stopAutoEscape},
        {headlockBtn, startAutoHeadlock, stopAutoHeadlock}
    }
    for _, data in ipairs(functions) do
        local btn = data[1]
        local startF = data[2]
        local stopF = data[3]
        if shouldBeOn then
            if btn.Text:find("OFF") then
                btn.Text = btn.Text:gsub("OFF", "ON")
                btn.BackgroundColor3 = BUTTON_ON
                startF()
            end
        else
            if btn.Text:find("ON") then
                btn.Text = btn.Text:gsub("ON", "OFF")
                btn.BackgroundColor3 = BUTTON_BASE
                stopF()
            end
        end
    end
end)

print("✅ Enhanced Auto Combat GUI Loaded")
