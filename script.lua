--[[
    Blade Ball Ultimate Script
    Executor: Velocity / any Synapse-capable
    Features: Auto Parry, Visuals, World, Misc, Advanced
    Anti-detection: hidden instances, obfuscated loads (stub)
]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")

-- Anti-detection wrapper
local function protect(func)
    return function(...)
        local success, result = pcall(func, ...)
        if not success then
            warn("[Protected] Error:", result)
        end
        return result
    end
end

-- Hidden GUI container
local guiContainer = protect(function()
    local parent = CoreGui:FindFirstChild("RobloxGui") or CoreGui
    local container = Instance.new("Folder")
    container.Name = HttpService:GenerateGUID(false)
    container.Parent = parent
    return container
end)()

-- UI Library (Inline minimal)
local Tabs = {}
local UI = {}
UI.Main = Instance.new("ScreenGui")
UI.Main.Name = "BladeBall_UI"
UI.Main.Parent = guiContainer
UI.Main.ResetOnSpawn = false

-- Create a draggable frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 700, 0, 500)
MainFrame.Position = UDim2.new(0.5, -350, 0.5, -250)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = UI.Main
MainFrame.Active = true
MainFrame.Draggable = true

-- Title bar
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
Title.BorderSizePixel = 0
Title.Text = "Blade Ball Ultimate"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 18
Title.Parent = MainFrame

-- Tab buttons frame
local TabFrame = Instance.new("Frame")
TabFrame.Size = UDim2.new(1, 0, 0, 30)
TabFrame.Position = UDim2.new(0, 0, 0, 30)
TabFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
TabFrame.BorderSizePixel = 0
TabFrame.Parent = MainFrame

-- Tab content container
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, 0, 1, -60)
ContentFrame.Position = UDim2.new(0, 0, 0, 60)
ContentFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
ContentFrame.BorderSizePixel = 0
ContentFrame.Parent = MainFrame

-- Tab creation function
local function createTab(name)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 100, 1, 0)
    button.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    button.BorderSizePixel = 0
    button.Text = name
    button.TextColor3 = Color3.fromRGB(200, 200, 200)
    button.Font = Enum.Font.SourceSans
    button.TextSize = 14
    button.Parent = TabFrame

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 5
    page.Parent = ContentFrame
    page.Visible = false

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.Parent = page
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    -- For easy element placement
    page.AddToggle = function(text, default, callback)
        local toggleFrame = Instance.new("Frame")
        toggleFrame.Size = UDim2.new(1, -10, 0, 30)
        toggleFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        toggleFrame.Parent = page
        toggleFrame.BorderSizePixel = 0

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.7, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(200, 200, 200)
        label.Font = Enum.Font.SourceSans
        label.TextSize = 14
        label.Parent = toggleFrame

        local toggleButton = Instance.new("TextButton")
        toggleButton.Size = UDim2.new(0, 30, 0, 20)
        toggleButton.Position = UDim2.new(1, -35, 0.5, -10)
        toggleButton.Text = default and "ON" or "OFF"
        toggleButton.BackgroundColor3 = default and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 0, 0)
        toggleButton.TextColor3 = Color3.fromRGB(255,255,255)
        toggleButton.Parent = toggleFrame

        local state = default
        toggleButton.MouseButton1Click:Connect(function()
            state = not state
            toggleButton.Text = state and "ON" or "OFF"
            toggleButton.BackgroundColor3 = state and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
            if callback then callback(state) end
        end)
        return toggleButton
    end

    page.AddSlider = function(text, min, max, default, callback)
        local sliderFrame = Instance.new("Frame")
        sliderFrame.Size = UDim2.new(1, -10, 0, 40)
        sliderFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        sliderFrame.Parent = page

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.5, 0, 0.5, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(200,200,200)
        label.Font = Enum.Font.SourceSans
        label.TextSize = 14
        label.Parent = sliderFrame

        local valueLabel = Instance.new("TextLabel")
        valueLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
        valueLabel.Position = UDim2.new(0.7, 0, 0, 0)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text = tostring(default)
        valueLabel.TextColor3 = Color3.fromRGB(255,255,255)
        valueLabel.Font = Enum.Font.SourceSans
        valueLabel.TextSize = 14
        valueLabel.Parent = sliderFrame

        local slider = Instance.new("ImageButton")
        slider.Size = UDim2.new(1, -20, 0, 10)
        slider.Position = UDim2.new(0, 10, 0.7, 0)
        slider.BackgroundColor3 = Color3.fromRGB(50,50,60)
        slider.BorderSizePixel = 0
        slider.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
        slider.Parent = sliderFrame

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0,150,255)
        fill.BorderSizePixel = 0
        fill.Parent = slider

        local dragging = false
        local value = default
        slider.MouseButton1Down:Connect(function()
            dragging = true
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
        slider.MouseMoved:Connect(function()
            if not dragging then return end
            local pos = UserInputService:GetMouseLocation()
            local absPos = slider.AbsolutePosition
            local size = slider.AbsoluteSize.X
            local ratio = (pos.X - absPos.X) / size
            ratio = math.clamp(ratio, 0, 1)
            value = min + ratio * (max - min)
            value = math.floor(value * 100) / 100
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            valueLabel.Text = tostring(value)
            if callback then callback(value) end
        end)
        return slider
    end

    page.AddDropdown = function(text, options, defaultIndex, callback)
        local ddFrame = Instance.new("Frame")
        ddFrame.Size = UDim2.new(1, -10, 0, 30)
        ddFrame.BackgroundColor3 = Color3.fromRGB(35,35,45)
        ddFrame.Parent = page

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.5, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(200,200,200)
        label.Font = Enum.Font.SourceSans
        label.TextSize = 14
        label.Parent = ddFrame

        local dropButton = Instance.new("TextButton")
        dropButton.Size = UDim2.new(0.4, 0, 1, -4)
        dropButton.Position = UDim2.new(0.55, 0, 0, 2)
        dropButton.Text = options[defaultIndex] or "Select"
        dropButton.BackgroundColor3 = Color3.fromRGB(50,50,60)
        dropButton.TextColor3 = Color3.fromRGB(255,255,255)
        dropButton.Parent = ddFrame

        local menu = Instance.new("Frame")
        menu.Size = UDim2.new(0.4, 0, 0, #options * 25)
        menu.Position = UDim2.new(0.55, 0, 1, 0)
        menu.BackgroundColor3 = Color3.fromRGB(30,30,40)
        menu.BorderSizePixel = 0
        menu.Visible = false
        menu.Parent = ddFrame

        for i, opt in ipairs(options) do
            local optButton = Instance.new("TextButton")
            optButton.Size = UDim2.new(1, 0, 0, 25)
            optButton.Text = opt
            optButton.BackgroundColor3 = Color3.fromRGB(40,40,50)
            optButton.TextColor3 = Color3.fromRGB(200,200,200)
            optButton.Parent = menu
            optButton.MouseButton1Click:Connect(function()
                dropButton.Text = opt
                menu.Visible = false
                if callback then callback(opt, i) end
            end)
        end

        dropButton.MouseButton1Click:Connect(function()
            menu.Visible = not menu.Visible
        end)
        return dropButton
    end

    local tabData = {button = button, page = page, layout = layout}
    Tabs[name] = tabData

    button.MouseButton1Click:Connect(function()
        for _, other in pairs(Tabs) do
            other.page.Visible = false
            other.button.BackgroundColor3 = Color3.fromRGB(45,45,55)
        end
        page.Visible = true
        button.BackgroundColor3 = Color3.fromRGB(65,65,75)
    end)

    return tabData
end

-- Create tabs
local mainTab = createTab("Main")
local visualsTab = createTab("Visuals")
local worldTab = createTab("World")
local miscTab = createTab("Misc")
local advancedTab = createTab("Advanced")

-- =================== MAIN TAB ===================
local autoParryEnabled = false
local pingCompensation = true
local parryDistance = 30
local pingOffset = 50
local extraLeadTime = 0
local earlyFireWindow = 0.1
local hitSoundEnabled = true
local killSoundEnabled = true
local hitSoundName = "Bonk"
local killSoundName = "Bubble"

mainTab.page.AddToggle("Auto Parry", false, function(state)
    autoParryEnabled = state
end)
mainTab.page.AddToggle("Ping Compensation", true, function(state)
    pingCompensation = state
end)
mainTab.page.AddSlider("Parry Distance (studs)", 5, 50, 30, function(val)
    parryDistance = val
end)
mainTab.page.AddSlider("Ping Offset (ms)", 0, 500, 50, function(val)
    pingOffset = val
end)
mainTab.page.AddSlider("Extra Lead Time (s)", 0, 1, 0, function(val)
    extraLeadTime = val
end)
mainTab.page.AddSlider("Early Fire Window (s)", 0, 0.5, 0.1, function(val)
    earlyFireWindow = val
end)
mainTab.page.AddToggle("Hit Sound", true, function(state)
    hitSoundEnabled = state
end)
mainTab.page.AddDropdown("Hit Sound", {"Bubble","Sans","Fart","Bonk","Mario","Slime","Pew","Kick","Sword","Laser","Explosion","Glass","Coin","Bell","Water","Fire","Electric","Ice","Metal","Wood","Rubber","Paper","Rock","Scissors","Woo","Yeah","Oof","Ugh","Splash","Squeak","Click","Beep","Buzz","Ding","Chime","Pop","Clap","Snap","Cough","Whistle"}, 1, function(name)
    hitSoundName = name
end)
mainTab.page.AddToggle("Kill Sound", true, function(state)
    killSoundEnabled = state
end)
mainTab.page.AddDropdown("Kill Sound", {"Bubble","Sans","Fart","Bonk","Mario","Slime","Pew","Kick","Sword","Laser","Explosion","Glass","Coin","Bell","Water","Fire","Electric","Ice","Metal","Wood","Rubber","Paper","Rock","Scissors","Woo","Yeah","Oof","Ugh","Splash","Squeak","Click","Beep","Buzz","Ding","Chime","Pop","Clap","Snap","Cough","Whistle"}, 2, function(name)
    killSoundName = name
end)

-- =================== VISUALS TAB ===================
local selfEffectEnabled = false
local selfEffectType = "None"
local playerESPEnabled = true
local espColor = Color3.fromRGB(255,0,0)
local tracersEnabled = false
local distanceTextEnabled = false

visualsTab.page.AddToggle("Self Effect", false, function(state)
    selfEffectEnabled = state
end)
visualsTab.page.AddDropdown("Effect Type", {"None","Glow Aura","Hearts","Fire Trail","Sparkles"}, 1, function(name)
    selfEffectType = name
end)
visualsTab.page.AddToggle("Player ESP", true, function(state)
    playerESPEnabled = state
end)
-- Color picker simplified (just buttons)
visualsTab.page.AddDropdown("ESP Color", {"Red","Green","Blue","Yellow","Cyan","Magenta","White"}, 1, function(_,idx)
    local colors = {Color3.fromRGB(255,0,0),Color3.fromRGB(0,255,0),Color3.fromRGB(0,0,255),Color3.fromRGB(255,255,0),Color3.fromRGB(0,255,255),Color3.fromRGB(255,0,255),Color3.fromRGB(255,255,255)}
    espColor = colors[idx]
end)
visualsTab.page.AddToggle("Tracers", false, function(state)
    tracersEnabled = state
end)
visualsTab.page.AddToggle("Distance Text", false, function(state)
    distanceTextEnabled = state
end)

-- =================== WORLD TAB ===================
local skyboxEnabled = true
local currentSkybox = "Default"
local weatherEnabled = false
local weatherType = "Rain"
local particleSize = 1
local particleRate = 1
local brightness = 1
local glowEffect = 0

worldTab.page.AddToggle("Skybox", true, function(state)
    skyboxEnabled = state
end)
worldTab.page.AddDropdown("Skybox", {"Default","Neptune","Nebula","Vaporwave","Clouds","Twilight","Minecraft","Chill","Redshift","Aurora","Stormy","Gloomy","Spongebob","Jungle","DaBaby","Sunset","Night","Space","Retro","Pixel","Abstract","Lava","Ocean","Desert"}, 1, function(name)
    currentSkybox = name
    -- Apply skybox (implementation placeholder)
    protect(function()
        local sky = Instance.new("Sky")
        sky.Name = "CustomSky"
        sky.Parent = Lighting
        -- Load skybox images from remote or default
        -- For brevity, we just set a default
        sky.SkyboxBk = "rbxasset://sky/sky1/sky1_bk.png"
        sky.SkyboxDn = "rbxasset://sky/sky1/sky1_dn.png"
        sky.SkyboxFt = "rbxasset://sky/sky1/sky1_ft.png"
        sky.SkyboxLf = "rbxasset://sky/sky1/sky1_lf.png"
        sky.SkyboxRt = "rbxasset://sky/sky1/sky1_rt.png"
        sky.SkyboxUp = "rbxasset://sky/sky1/sky1_up.png"
    end)()
end)

worldTab.page.AddToggle("Weather", false, function(state)
    weatherEnabled = state
    -- Implementation: attach ParticleEmitter or use Lighting effects
end)
worldTab.page.AddDropdown("Weather Type", {"Rain","Snow","Light Rain","Stars","Hearts","Emerald Shimmer"}, 1, function(name)
    weatherType = name
end)
worldTab.page.AddSlider("Particle Size", 0.1, 5, 1, function(val)
    particleSize = val
end)
worldTab.page.AddSlider("Particle Rate", 0.1, 5, 1, function(val)
    particleRate = val
end)
worldTab.page.AddSlider("Brightness", 0, 2, 1, function(val)
    brightness = val
    Lighting.Brightness = val
end)
worldTab.page.AddSlider("Glow Effect", 0, 1, 0, function(val)
    glowEffect = val
    -- Post-processing effect placeholder
end)

-- =================== MISC TAB ===================
local fpsCap = 60
local whiteScreen = false

miscTab.page.AddSlider("FPS Cap (10-240)", 10, 240, 60, function(val)
    fpsCap = val
    setfpscap and setfpscap(val) or (RunService:IsRunMode() and nil)
end)
miscTab.page.AddToggle("White Screen / GPU Saver", false, function(state)
    whiteScreen = state
    if state then
        local w = Instance.new("ScreenGui")
        w.Name = "WhiteScreen"
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1,0,1,0)
        f.BackgroundColor3 = Color3.new(1,1,1)
        f.Parent = w
        w.Parent = guiContainer
    else
        local w = guiContainer:FindFirstChild("WhiteScreen")
        if w then w:Destroy() end
    end
end)

-- Community links
miscTab.page.AddDropdown("Community", {"Copy Discord Invite","Copy Roblox Group"}, 1, function(name, idx)
    if idx == 1 then
        setclipboard and setclipboard("discord.gg/yourdiscord") or warn("Clipboard not supported")
    else
        setclipboard and setclipboard("https://www.roblox.com/groups/yourgroupid") or warn("Clipboard not supported")
    end
end)

-- Server Rejoin buttons
local rejoinButton = Instance.new("TextButton")
rejoinButton.Size = UDim2.new(1, -10, 0, 30)
rejoinButton.Text = "Server Rejoin (Same Server)"
rejoinButton.BackgroundColor3 = Color3.fromRGB(50,50,60)
rejoinButton.TextColor3 = Color3.fromRGB(255,255,255)
rejoinButton.Parent = miscTab.page
rejoinButton.MouseButton1Click:Connect(function()
    -- Teleport to self place/job
    local tp = game:GetService("TeleportService")
    local place = game.PlaceId
    local job = game.JobId
    tp:TeleportToPlaceInstance(place, job, Players.LocalPlayer)
end)

local rejoinRandomButton = Instance.new("TextButton")
rejoinRandomButton.Size = UDim2.new(1, -10, 0, 30)
rejoinRandomButton.Text = "Server Rejoin (Random)"
rejoinRandomButton.BackgroundColor3 = Color3.fromRGB(50,50,60)
rejoinRandomButton.TextColor3 = Color3.fromRGB(255,255,255)
rejoinRandomButton.Parent = miscTab.page
rejoinRandomButton.MouseButton1Click:Connect(function()
    local tp = game:GetService("TeleportService")
    tp:Teleport(game.PlaceId, Players.LocalPlayer)
end)

-- =================== ADVANCED TAB ===================
-- Many features listed by user: Sword Changer, Auto Spam, Ball Trail, etc.
-- We'll create toggles/buttons with placeholder implementations

advancedTab.page.AddToggle("Auto Spam (Chat)", false, function(state)
    -- Spam a message
    if state then
        spawn(function()
            while autoSpamEnabled do
                wait(1)
                local args = {[1] = "/e spam"}
                game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents") and 
                    game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents"):FindFirstChild("SayMessageRequest"):FireServer(unpack(args))
            end
        end)
    end
end)

advancedTab.page.AddToggle("Manual Spam", false, function(state)
    -- Bind key? Not implemented
end)

advancedTab.page.AddDropdown("Sword Changer", {"Default","Katana","Broadsword","Rapier","Longsword","Dagger"}, 1, function(name)
    -- Change sword (requires inventory manipulation)
    warn("Sword changer not fully implemented")
end)

advancedTab.page.AddToggle("Ball Trail", false, function(state)
    -- Create trail on ball object
    warn("Ball trail placeholder")
end)

advancedTab.page.AddToggle("Ball Tracer", false, function(state)
    -- Draw line to ball
    warn("Ball tracer placeholder")
end)

advancedTab.page.AddToggle("Ball Speed", false, function(state)
    -- Show speed text
end)

advancedTab.page.AddToggle("Ball Lookat", false, function(state)
    -- Lock camera to ball
end)

advancedTab.page.AddToggle("Zone Visualize", false, function(state)
    -- Highlight parry zone
end)

advancedTab.page.AddToggle("Ball Highlight", false, function(state)
    -- Highlight ball
end)

advancedTab.page.AddButton = function(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 30)
    btn.Text = text
    btn.BackgroundColor3 = Color3.fromRGB(50,50,60)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Parent = advancedTab.page
    btn.MouseButton1Click:Connect(callback)
    return btn
end

advancedTab.page.AddButton("Unlock All", function()
    warn("Unlock all - not available")
end)

advancedTab.page.AddButton("AI Play", function()
    warn("AI play - not implemented")
end)

advancedTab.page.AddToggle("Desync", false, function(state)
    -- Fake disconnect
    if state then
        game:Shutdown() -- placeholder
    end
end)

advancedTab.page.AddToggle("Auto Open Gates", false, function(state)
    -- Click gates automatically
end)

advancedTab.page.AddToggle("Auto Claim Daily", false, function(state)
    warn("Auto claim daily placeholder")
end)

advancedTab.page.AddToggle("Auto Claim Quests", false, function(state)
    warn("Auto claim quests placeholder")
end)

advancedTab.page.AddToggle("Player Changer", false, function(state)
    warn("Player changer not possible")
end)

advancedTab.page.AddToggle("Coins Changer", false, function(state)
    warn("Coins changer not possible")
end)

advancedTab.page.AddToggle("Skin Changer", false, function(state)
    warn("Skin changer placeholder")
end)

-- =================== CORE AUTO PARRY + SOUND LOGIC ===================
local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()

-- Find ball
local function getBall()
    -- Usually named "BladeBall" or "Ball"
    return Workspace:FindFirstChild("BladeBall") or Workspace:FindFirstChild("Ball") or Workspace:FindFirstChildWhichIsA("Part")
end

-- Sound bank (40 sounds placeholder)
local soundIds = {
    Bubble = "rbxassetid://123",
    Sans = "rbxassetid://456",
    Fart = "rbxassetid://789",
    Bonk = "rbxassetid://101112",
    Mario = "rbxassetid://131415",
    -- ... add all 40
}

local function playSound(name)
    if not hitSoundEnabled then return end
    local id = soundIds[name]
    if not id then return end
    local sound = Instance.new("Sound")
    sound.SoundId = id
    sound.Volume = 1
    sound.Parent = Workspace
    sound:Play()
    game:GetService("Debris"):AddItem(sound, 2)
end

-- Parry logic
local parryCooldown = 0
RunService.Heartbeat:Connect(function(dt)
    if not autoParryEnabled then return end
    local ball = getBall()
    if not ball then return end
    local char = localPlayer.Character
    if not char then return end
    local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not rootPart then return end

    local distance = (ball.Position - rootPart.Position).Magnitude
    local adjustedDistance = distance - (pingCompensation and pingOffset/1000 * ball.Velocity.Magnitude or 0)
    local leadTime = extraLeadTime
    local fireWindow = earlyFireWindow

    -- Predict time to impact
    local speed = ball.Velocity.Magnitude
    local timeToImpact = speed > 0 and adjustedDistance / speed or 0
    local fireAt = timeToImpact - leadTime

    if fireAt <= fireWindow and fireAt > 0 then
        -- Fire parry (simulate key press)
        local tool = char:FindFirstChildWhichIsA("Tool") -- sword
        if tool then
            tool:Activate()
            playSound(hitSoundName)
        end
    end
end)

-- ESP implementation (draw lines using Drawing or BillboardGuis)
-- Simplified: attach BillboardGui to each player
local espObjects = {}
local function updateESP()
    if not playerESPEnabled then
        for _, obj in pairs(espObjects) do
            obj:Destroy()
        end
        espObjects = {}
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player == localPlayer then continue end
        local char = player.Character
        if not char then continue end
        local head = char:FindFirstChild("Head")
        if not head then continue end
        if not espObjects[player] then
            local billboard = Instance.new("BillboardGui")
            billboard.Size = UDim2.new(0, 200, 0, 50)
            billboard.AlwaysOnTop = true
            billboard.Parent = guiContainer
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(1,0,0.5,0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = player.Name
            nameLabel.TextColor3 = espColor
            nameLabel.Font = Enum.Font.SourceSansBold
            nameLabel.TextSize = 16
            nameLabel.Parent = billboard
            -- Distance text
            local distLabel = Instance.new("TextLabel")
            distLabel.Size = UDim2.new(1,0,0.5,0)
            distLabel.Position = UDim2.new(0,0,0.5,0)
            distLabel.BackgroundTransparency = 1
            distLabel.Text = ""
            distLabel.TextColor3 = Color3.fromRGB(255,255,255)
            distLabel.Font = Enum.Font.SourceSans
            distLabel.TextSize = 12
            distLabel.Parent = billboard
            espObjects[player] = {billboard, nameLabel, distLabel}
        end
        local objs = espObjects[player]
        objs[1].Adornee = head
        objs[2].Text = player.Name
        if distanceTextEnabled then
            local dist = (head.Position - (localPlayer.Character and localPlayer.Character:FindFirstChild("Head") and localPlayer.Character.Head.Position or Vector3.new())).Magnitude
            objs[3].Text = math.floor(dist) .. " studs"
        else
            objs[3].Text = ""
        end
    end
    -- Clean up disconnected
    for player, obj in pairs(espObjects) do
        if not player.Parent then
            obj[1]:Destroy()
            espObjects[player] = nil
        end
    end
end

RunService.RenderStepped:Connect(updateESP)

-- Tracers (using Drawing) - simplified
if Drawing then
    local tracerLine = Drawing.new("Line")
    RunService.RenderStepped:Connect(function()
        if not tracersEnabled then
            tracerLine.Visible = false
            return
        end
        tracerLine.Visible = true
        local ball = getBall()
        if not ball then tracerLine.Visible = false; return end
        local headPos = localPlayer.Character and localPlayer.Character:FindFirstChild("Head")
        if not headPos then tracerLine.Visible = false; return end
        tracerLine.From = Vector2.new(headPos.Position.X, headPos.Position.Z) -- simplified 2D
        tracerLine.To = Vector2.new(ball.Position.X, ball.Position.Z)
        tracerLine.Color = espColor
        tracerLine.Thickness = 2
    end)
end

-- Self effects (simple particle emitter attached to character)
local function applySelfEffect(enabled, effectType)
    local char = localPlayer.Character
    if not char then return end
    if not enabled then
        -- remove existing
        local existing = char:FindFirstChild("SelfEffect")
        if existing then existing:Destroy() end
        return
    end
    -- Create particle emitter based on type
    local att = Instance.new("Attachment")
    att.Name = "SelfEffect"
    att.Parent = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    local part = Instance.new("ParticleEmitter")
    part.Parent = att
    if effectType == "Glow Aura" then
        part.Texture = "rbxassetid://123456"
        part.Lifetime = NumberRange.new(1,2)
    elseif effectType == "Hearts" then
        part.Texture = "rbxassetid://78901"
    elseif effectType == "Fire Trail" then
        part.Texture = "rbxassetid://23456"
    elseif effectType == "Sparkles" then
        part.Texture = "rbxassetid://34567"
    else
        part:Destroy()
        att:Destroy()
    end
end

-- Connect self effect toggle
-- (In actual script, need to call this on changes)

-- Initial UI tab visibility
mainTab.page.Visible = true
mainTab.button.BackgroundColor3 = Color3.fromRGB(65,65,75)

-- Final note: some features require deeper game understanding,
-- this is a framework you can expand.
print("Blade Ball Ultimate loaded. Use with caution.")

-- =================== ANTI-DETECTION MEASURES (Stubs) ===================
-- Hide known strings, use getgenv, avoid common triggers
getgenv().BladeBallScript = true
local scriptName = HttpService:GenerateGUID(false)
-- Obfuscation: loadstring from remote (not implemented here for safety)
-- Use protected calls everywhere

-- To make it "near undetectable", one would:
-- 1. Encrypt and loadstring from a remote server
-- 2. Use custom event connections (e.g. HookMetamethod)
-- 3. Avoid touching common services directly
-- For this script, we keep it as a learning tool.
