--==============================================================
-- ULTRA PRO KOTIK LEADER 6.5 FULL CUSTOM SETTINGS
-- Single LocalScript for YOUR OWN Roblox experience
-- Place in: StarterPlayer > StarterPlayerScripts
-- Client-side movement/UI/pet effects. Server authority is still
-- required for competitive or security-critical game mechanics.
--==============================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local COLORS = {
    Background = Color3.fromRGB(12, 10, 20),
    Panel = Color3.fromRGB(25, 20, 38),
    Button = Color3.fromRGB(40, 30, 60),
    Active = Color3.fromRGB(95, 45, 145),
    Purple = Color3.fromRGB(170, 80, 255),
    White = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(185, 175, 200),
    Red = Color3.fromRGB(150, 45, 65)
}

local CONFIG = {
    WalkSpeed = 32,
    JumpPower = 85,
    FlySpeed = 45,
    DashPower = 75,
    SuperDashPower = 125,
    AirDashPower = 85,
    AirJumpPower = 75,
    SlideDuration = 0.65,
    SlideBoost = 8,
    SlidePower = 38,
    LowGravityTarget = 80,
    AuraRate = 25,
    CatFollowDistance = 2,
    CatAnimationSpeed = 9,
    AntiFallOffset = 35,
    DashCooldown = 0.8,
    SuperDashCooldown = 2.5,
    AirDashCooldown = 1.5,
    AntiFallY = workspace.FallenPartsDestroyHeight + 35,
    AntiFlingLimit = 180
}

local State = {
    Fly = false,
    Noclip = false,
    Float = false,
    Speed = false,
    Jump = false,
    LowGravity = false,
    Sit = false,
    AirJump = false,
    InfiniteJump = false,
    AntiFall = false,
    AntiFling = false,
    Aura = false,
    Freecam = false,
    FPS = false,
    Cat = true,
    CatColor = "Orange",
    CatLegMode = "4 LEGS",
    AuraStyle = "Gojo Blue",
    Slide = false
}

local Character, Humanoid, Root
local OriginalCameraType = Camera.CameraType
local OriginalCameraSubject = Camera.CameraSubject
local OriginalFOV = Camera.FieldOfView
local OriginalWalkSpeed, OriginalJumpPower = 16, 50

local function getCharacter(char)
    Character = char or Player.Character
    if not Character then return end
    Humanoid = Character:WaitForChild("Humanoid")
    Root = Character:WaitForChild("HumanoidRootPart")
    OriginalWalkSpeed = Humanoid.WalkSpeed
    OriginalJumpPower = Humanoid.JumpPower
end

getCharacter()

--============================== GUI ==============================

local oldGui = PlayerGui:FindFirstChild("UltraKotikLeader6Fix")
if oldGui then oldGui:Destroy() end

local Gui = Instance.new("ScreenGui")
Gui.Name = "UltraKotikLeader6Fix"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = false
Gui.DisplayOrder = 50
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(590, 430)
Main.Position = UDim2.new(0.5, -295, 0.5, -215)
Main.BackgroundColor3 = COLORS.Background
Main.BorderSizePixel = 0
Main.Parent = Gui

local function addCorner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = obj
end

local function addStroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or COLORS.Purple
    s.Thickness = thickness or 1.5
    s.Parent = obj
end

addCorner(Main, 14)
addStroke(Main, COLORS.Purple, 2)

-- Keep the panel inside small phone/tablet screens.
local MainScale = Instance.new("UIScale")
MainScale.Scale = 1
MainScale.Parent = Main
local function updateMainScale()
    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if not viewport then return end
    MainScale.Scale = math.clamp(math.min(viewport.X / 620, viewport.Y / 470), 0.62, 1)
end
updateMainScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateMainScale)
end

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = COLORS.Panel
Header.BorderSizePixel = 0
Header.Parent = Main
addCorner(Header, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -58, 1, 0)
Title.Position = UDim2.fromOffset(14, 0)
Title.BackgroundTransparency = 1
Title.Text = "🐈 ULTRA PRO KOTIK LEADER 6.5 FULL CUSTOM SETTINGS"
Title.TextColor3 = COLORS.White
Title.TextSize = 17
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(34, 34)
Close.Position = UDim2.new(1, -41, 0, 7)
Close.BackgroundColor3 = COLORS.Red
Close.Text = "X"
Close.TextColor3 = COLORS.White
Close.TextSize = 17
Close.Font = Enum.Font.GothamBold
Close.Parent = Header
addCorner(Close, 8)

-- Minimized restore button: the main panel can be hidden without stopping
-- movement features or destroying the GUI.
local RestoreButton = Instance.new("TextButton")
RestoreButton.Name = "RestoreKotikMenu"
RestoreButton.Size = UDim2.fromOffset(174, 42)
RestoreButton.Position = UDim2.new(0, 18, 0.5, -21)
RestoreButton.BackgroundColor3 = COLORS.Panel
RestoreButton.Text = "☰  РАСКРЫТЬ СКРИПТ"
RestoreButton.TextColor3 = COLORS.White
RestoreButton.TextSize = 13
RestoreButton.Font = Enum.Font.GothamBold
RestoreButton.Visible = false
RestoreButton.Active = true
RestoreButton.Parent = Gui
addCorner(RestoreButton, 10)
addStroke(RestoreButton, COLORS.Purple, 1.5)

local TabBar = Instance.new("ScrollingFrame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, -20, 0, 42)
TabBar.Position = UDim2.fromOffset(10, 55)
TabBar.BackgroundTransparency = 1
TabBar.BorderSizePixel = 0
TabBar.ScrollBarThickness = 3
TabBar.ScrollBarImageColor3 = COLORS.Purple
TabBar.ScrollingDirection = Enum.ScrollingDirection.X
TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
TabBar.Parent = Main

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Parent = TabBar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -20, 1, -110)
Content.Position = UDim2.fromOffset(10, 102)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages, TabButtons, ToggleButtons = {}, {}, {}

local function createPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundColor3 = COLORS.Panel
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 5
    page.ScrollBarImageColor3 = COLORS.Purple
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.Visible = false
    page.Parent = Content
    addCorner(page, 10)

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 9)
    padding.PaddingBottom = UDim.new(0, 12)
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = page

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    Pages[name] = page
    return page
end

local pageNames = {"MOVEMENT", "PET SHOP", "AURA", "EXTRA", "KEYBINDS", "SETTINGS", "SECURITY"}
for _, name in ipairs(pageNames) do createPage(name) end

local function selectPage(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end
    for tabName, button in pairs(TabButtons) do
        button.BackgroundColor3 = tabName == name and COLORS.Active or COLORS.Button
    end
end

for _, name in ipairs(pageNames) do
    local button = Instance.new("TextButton")
    button.Name = name .. "Tab"
    button.Size = UDim2.fromOffset(112, 34)
    button.BackgroundColor3 = COLORS.Button
    button.Text = name
    button.TextColor3 = COLORS.White
    button.TextSize = 11
    button.Font = Enum.Font.GothamBold
    button.Parent = TabBar
    addCorner(button, 8)
    TabButtons[name] = button
end

local function updateTabCanvas()
    TabBar.CanvasSize = UDim2.new(0, TabLayout.AbsoluteContentSize.X + 8, 0, 0)
end
TabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateTabCanvas)
task.defer(updateTabCanvas)
selectPage("MOVEMENT")

local function label(parent, text, height)
    local obj = Instance.new("TextLabel")
    obj.Size = UDim2.new(1, -8, 0, height or 29)
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = COLORS.White
    obj.TextSize = 14
    obj.Font = Enum.Font.Gotham
    obj.TextWrapped = true
    obj.Parent = parent
    return obj
end

local ActionCallbacks, ActionNames, ActionOrder = {}, {}, {}
local refreshToggle
local ActionBindings = {}
local function registerAction(parent, text, callback, explicitId)
    if type(callback) ~= "function" then return nil end
    local id = explicitId or (parent.Name .. "::" .. tostring(text) .. "::" .. tostring(#ActionOrder + 1))
    ActionCallbacks[id] = callback
    ActionNames[id] = tostring(text ~= "" and text or parent.Name)
    if not ActionBindings[id] then ActionBindings[id] = {keyboard = nil, gamepad = nil} end
    table.insert(ActionOrder, id)
    return id
end

local function button(parent, text, callback, height)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, height or 36)
    b.BackgroundColor3 = COLORS.Button
    b.Text = text
    b.TextColor3 = COLORS.White
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = parent
    addCorner(b, 8)
    if callback then
        registerAction(parent, text, callback)
        b.Activated:Connect(callback)
    end
    return b
end

-- Compact +/- controls for live, session-only parameter tuning.
local SettingRefreshers = {}
local function settingStepper(parent, title, configKey, minimum, maximum, step, formatter, onChanged)
    local row = Instance.new("Frame")
    row.Name = "Setting_" .. configKey
    row.Size = UDim2.new(1, -8, 0, 42)
    row.BackgroundColor3 = COLORS.Button
    row.BackgroundTransparency = 0.18
    row.Parent = parent
    addCorner(row, 8)

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0.48, -4, 1, 0)
    nameLabel.Position = UDim2.fromOffset(8, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = title
    nameLabel.TextColor3 = COLORS.White
    nameLabel.TextSize = 12
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextWrapped = true
    nameLabel.Parent = row

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 66, 1, 0)
    valueLabel.Position = UDim2.new(1, -146, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.TextColor3 = COLORS.White
    valueLabel.TextSize = 12
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.Parent = row

    local function refresh()
        local value = CONFIG[configKey]
        valueLabel.Text = formatter and formatter(value) or tostring(value)
    end
    table.insert(SettingRefreshers, refresh)
    local function change(delta)
        local nextValue = math.clamp(CONFIG[configKey] + delta, minimum, maximum)
        local precision = math.max(0, math.ceil(-math.log10(step)) + 1)
        CONFIG[configKey] = tonumber(string.format("%." .. precision .. "f", nextValue)) or nextValue
        if onChanged then onChanged(CONFIG[configKey]) end
        refresh()
    end

    local minus = Instance.new("TextButton")
    minus.Size = UDim2.fromOffset(32, 30)
    minus.Position = UDim2.new(1, -74, 0.5, -15)
    minus.BackgroundColor3 = COLORS.Panel
    minus.Text = "−"
    minus.TextColor3 = COLORS.White
    minus.TextSize = 18
    minus.Font = Enum.Font.GothamBold
    minus.Parent = row
    addCorner(minus, 7)
    minus.Activated:Connect(function() change(-step) end)

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.fromOffset(32, 30)
    plus.Position = UDim2.new(1, -38, 0.5, -15)
    plus.BackgroundColor3 = COLORS.Active
    plus.Text = "+"
    plus.TextColor3 = COLORS.White
    plus.TextSize = 18
    plus.Font = Enum.Font.GothamBold
    plus.Parent = row
    addCorner(plus, 7)
    plus.Activated:Connect(function() change(step) end)
    refresh()
    return row
end

local function toggle(parent, text, key, callback)
    local function activate()
        State[key] = not State[key]
        if callback then callback(State[key]) end
        refreshToggle(key)
    end
    local b = button(parent, text, activate)
    local function refresh()
        b.Text = text .. ": " .. (State[key] and "ON" or "OFF")
        b.BackgroundColor3 = State[key] and COLORS.Active or COLORS.Button
    end
    ToggleButtons[key] = ToggleButtons[key] or {}
    table.insert(ToggleButtons[key], refresh)
    refresh()
    return b
end

refreshToggle = function(key)
    for _, refresh in ipairs(ToggleButtons[key] or {}) do
        refresh()
    end
end

for tabName, tabButton in pairs(TabButtons) do
    local name = tabName
    registerAction(TabBar, "OPEN " .. name, function() selectPage(name) end, "TAB::" .. name)
    tabButton.Activated:Connect(function() selectPage(name) end)
end

--============================== PET ==============================

local CatModel, CatParts = nil, {}
local CatColors = {
    Orange = Color3.fromRGB(235, 135, 45),
    Shadow = Color3.fromRGB(35, 35, 45),
    Snow = Color3.fromRGB(235, 235, 245),
    Pink = Color3.fromRGB(255, 130, 180),
    Purple = Color3.fromRGB(150, 70, 255),
    Ice = Color3.fromRGB(90, 210, 255),
    Gold = Color3.fromRGB(255, 190, 45),
    Rainbow = Color3.fromRGB(255, 80, 180)
}

local function catPart(name, size, color)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Color = color
    p.Anchored = true
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.CastShadow = false
    p.Material = Enum.Material.SmoothPlastic
    p.Parent = CatModel
    CatParts[name] = p
    return p
end

local function createCat()
    if CatModel then CatModel:Destroy() end
    CatParts = {}
    CatModel = Instance.new("Model")
    CatModel.Name = "UltraKotik_LocalPet"
    CatModel.Parent = workspace

    local c = CatColors[State.CatColor] or CatColors.Orange
    catPart("Body", Vector3.new(1.05, 0.85, 1.5), c)
    catPart("Head", Vector3.new(0.9, 0.8, 0.8), c)
    catPart("Muzzle", Vector3.new(0.45, 0.25, 0.25), Color3.fromRGB(245, 180, 190))
    catPart("EarL", Vector3.new(0.25, 0.35, 0.25), c)
    catPart("EarR", Vector3.new(0.25, 0.35, 0.25), c)
    catPart("InnerL", Vector3.new(0.13, 0.18, 0.08), Color3.fromRGB(255, 150, 180))
    catPart("InnerR", Vector3.new(0.13, 0.18, 0.08), Color3.fromRGB(255, 150, 180))
    catPart("EyeL", Vector3.new(0.12, 0.12, 0.08), Color3.fromRGB(20, 20, 20))
    catPart("EyeR", Vector3.new(0.12, 0.12, 0.08), Color3.fromRGB(20, 20, 20))
    catPart("Nose", Vector3.new(0.12, 0.09, 0.08), Color3.fromRGB(255, 100, 150))
    catPart("Tail", Vector3.new(0.22, 0.22, 1.1), c)
    for i = 1, 4 do
        catPart("Leg" .. i, Vector3.new(0.25, 0.65, 0.25), c)
        catPart("Paw" .. i, Vector3.new(0.35, 0.18, 0.4), c)
    end
end

local function applyCatColor()
    if not CatModel then return end
    local c = CatColors[State.CatColor] or CatColors.Orange
    for name, p in pairs(CatParts) do
        if name ~= "Muzzle" and name ~= "Nose" and name ~= "EyeL"
            and name ~= "EyeR" and name ~= "InnerL" and name ~= "InnerR" then
            p.Color = c
        end
    end
end

local clock = 0
local function updateCat()
    if not CatModel or not Root then return end
    for _, p in pairs(CatParts) do p.Transparency = State.Cat and 0 or 1 end
    if not State.Cat then return end

    local base = Root.CFrame * CFrame.new(CONFIG.CatFollowDistance, 0, CONFIG.CatFollowDistance)
    local moving = Humanoid and Humanoid.MoveDirection.Magnitude > 0.1
    local step = moving and math.sin(clock * CONFIG.CatAnimationSpeed) * 0.16 or 0
    local upright = State.CatLegMode == "2 LEGS"

    if upright then
        CatParts.Body.CFrame = base * CFrame.new(0, 1, 0) * CFrame.Angles(math.rad(90), 0, 0)
        CatParts.Head.CFrame = base * CFrame.new(0, 2, -0.05)
    else
        CatParts.Body.CFrame = base * CFrame.new(0, 0.65, 0)
        CatParts.Head.CFrame = base * CFrame.new(0, 1.15, -0.65)
    end

    local head = CatParts.Head.CFrame
    CatParts.Muzzle.CFrame = head * CFrame.new(0, -0.12, -0.42)
    CatParts.EarL.CFrame = head * CFrame.new(-0.28, 0.42, 0)
    CatParts.EarR.CFrame = head * CFrame.new(0.28, 0.42, 0)
    CatParts.InnerL.CFrame = CatParts.EarL.CFrame * CFrame.new(0, 0, -0.14)
    CatParts.InnerR.CFrame = CatParts.EarR.CFrame * CFrame.new(0, 0, -0.14)
    CatParts.EyeL.CFrame = head * CFrame.new(-0.2, 0, -0.42)
    CatParts.EyeR.CFrame = head * CFrame.new(0.2, 0, -0.42)
    CatParts.Nose.CFrame = head * CFrame.new(0, -0.17, -0.48)
    CatParts.Tail.CFrame = base * CFrame.new(0, upright and 0.9 or 0.8, 0.85)
        * CFrame.Angles(math.sin(clock * 3) * 0.18, 0, 0)

    for i = 1, 4 do
        local side = i % 2 == 0 and (upright and 0.28 or 0.35) or (upright and -0.28 or -0.35)
        local front = i <= 2 and -0.45 or 0.5
        local y = upright and (i <= 2 and 0.35 + step or 1) or 0.25 + step
        local limb = base * CFrame.new(side, y, upright and (i <= 2 and 0 or -0.05) or front)
        if upright and i > 2 then
            limb = limb * CFrame.Angles(0, 0, math.rad(side > 0 and -45 or 45))
        end
        CatParts["Leg" .. i].CFrame = limb
        CatParts["Paw" .. i].CFrame = limb * CFrame.new(0, -0.35, -0.03)
    end

    if State.CatColor == "Rainbow" then
        for name, p in pairs(CatParts) do
            local offset = name == "Head" and 0.12 or name == "Body" and 0.3
                or string.find(name, "Leg") and 0.5 or name == "Tail" and 0.7 or 0
            p.Color = Color3.fromHSV((clock * 0.35 + offset) % 1, 0.9, 1)
        end
    end
end

createCat()

local petPage = Pages["PET SHOP"]
label(petPage, "🐈 KOTIK PET SHOP", 32)
toggle(petPage, "SHOW CAT", "Cat")
for _, colorName in ipairs({"Orange","Shadow","Snow","Pink","Purple","Ice","Gold","Rainbow"}) do
    button(petPage, string.upper(colorName) .. " CAT", function()
        State.CatColor = colorName
        applyCatColor()
    end)
end
button(petPage, "2 LEGS", function() State.CatLegMode = "2 LEGS" end)
button(petPage, "4 LEGS", function() State.CatLegMode = "4 LEGS" end)
button(petPage, "RECREATE CAT", createCat)
label(petPage, "⚙️ PET CUSTOM SETTINGS", 28)
settingStepper(petPage, "FOLLOW DISTANCE", "CatFollowDistance", 1, 6, 0.25, function(v) return string.format("%.2f", v) end)
settingStepper(petPage, "WALK ANIMATION SPEED", "CatAnimationSpeed", 2, 18, 1)
--============================== MOVEMENT ==============================

local movementPage = Pages.MOVEMENT
label(movementPage, "🚀 MOVEMENT CONTROLS", 32)

-- Track and restore collision states for noclip.
local collisionCache = {}
local gravityAttachment, gravityForce
local function setLocalGravity(enabled)
    if not Root then return end
    if not enabled then
        if gravityForce then gravityForce:Destroy() gravityForce = nil end
        if gravityAttachment then gravityAttachment:Destroy() gravityAttachment = nil end
        return
    end
    if gravityForce and gravityForce.Parent then return end
    gravityAttachment = Instance.new("Attachment")
    gravityAttachment.Name = "KotikLocalGravityAttachment"
    gravityAttachment.Parent = Root
    gravityForce = Instance.new("VectorForce")
    gravityForce.Name = "KotikLocalGravityForce"
    gravityForce.Attachment0 = gravityAttachment
    gravityForce.RelativeTo = Enum.ActuatorRelativeTo.World
    gravityForce.ApplyAtCenterOfMass = true
    gravityForce.Parent = Root
end

local function setNoclip(enabled)
    if not Character then return end
    if enabled then
        for _, obj in ipairs(Character:GetDescendants()) do
            if obj:IsA("BasePart") and collisionCache[obj] == nil then
                collisionCache[obj] = obj.CanCollide
                obj.CanCollide = false
            end
        end
    else
        for part, oldValue in pairs(collisionCache) do
            if part and part.Parent then part.CanCollide = oldValue end
        end
        table.clear(collisionCache)
    end
end

local flyAttachment, flyVelocity, flyOrientation
local flyInput = Vector2.zero
local flyVertical = 0
local flySpeed = CONFIG.FlySpeed
label(movementPage, "⚙️ MOVEMENT CUSTOM SETTINGS", 30)
settingStepper(movementPage, "WALK SPEED", "WalkSpeed", 16, 100, 2)
settingStepper(movementPage, "JUMP POWER", "JumpPower", 25, 150, 5)
settingStepper(movementPage, "FLY SPEED", "FlySpeed", 10, 150, 5, nil, function(v) flySpeed = v end)
settingStepper(movementPage, "DASH POWER", "DashPower", 10, 200, 5)
settingStepper(movementPage, "SUPER DASH POWER", "SuperDashPower", 20, 250, 5)
settingStepper(movementPage, "AIR DASH POWER", "AirDashPower", 10, 200, 5)
settingStepper(movementPage, "AIR JUMP POWER", "AirJumpPower", 20, 150, 5)
settingStepper(movementPage, "SLIDE DURATION", "SlideDuration", 0.2, 2.5, 0.05, function(v) return string.format("%.2f s", v) end)
settingStepper(movementPage, "SLIDE BOOST", "SlideBoost", 0, 30, 1)
settingStepper(movementPage, "SLIDE POWER", "SlidePower", 5, 100, 5)
settingStepper(movementPage, "DASH COOLDOWN", "DashCooldown", 0.2, 3, 0.1, function(v) return string.format("%.1f s", v) end)
settingStepper(movementPage, "SUPER DASH COOLDOWN", "SuperDashCooldown", 0.5, 6, 0.1, function(v) return string.format("%.1f s", v) end)
settingStepper(movementPage, "AIR DASH COOLDOWN", "AirDashCooldown", 0.2, 5, 0.1, function(v) return string.format("%.1f s", v) end)
settingStepper(movementPage, "LOW GRAVITY TARGET", "LowGravityTarget", 20, 150, 5)
settingStepper(movementPage, "ANTI-FALL HEIGHT", "AntiFallOffset", 10, 100, 5, nil, function(v)
    CONFIG.AntiFallY = workspace.FallenPartsDestroyHeight + v
end)
settingStepper(movementPage, "ANTI-FLING LIMIT", "AntiFlingLimit", 50, 350, 10)
local function stopFly()
    if flyVelocity then flyVelocity:Destroy() flyVelocity = nil end
    if flyOrientation then flyOrientation:Destroy() flyOrientation = nil end
    if flyAttachment then flyAttachment:Destroy() flyAttachment = nil end
end

local function startFly()
    if not Root then return end
    stopFly()
    flyAttachment = Instance.new("Attachment")
    flyAttachment.Name = "KotikFlyAttachment"
    flyAttachment.Parent = Root

    flyVelocity = Instance.new("LinearVelocity")
    flyVelocity.Name = "KotikFlyVelocity"
    flyVelocity.Attachment0 = flyAttachment
    flyVelocity.RelativeTo = Enum.ActuatorRelativeTo.World
    flyVelocity.VectorVelocity = Vector3.zero
    flyVelocity.MaxForce = math.huge
    flyVelocity.Parent = Root

    flyOrientation = Instance.new("AlignOrientation")
    flyOrientation.Name = "KotikFlyOrientation"
    flyOrientation.Attachment0 = flyAttachment
    flyOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
    flyOrientation.MaxTorque = math.huge
    flyOrientation.Responsiveness = 20
    flyOrientation.Parent = Root
end

local function updateFly()
    if not State.Fly or not Root or not flyVelocity then return end
    Camera = workspace.CurrentCamera or Camera
    local cf = Camera.CFrame
    local dir = cf.RightVector * flyInput.X + cf.LookVector * flyInput.Y
    local keyboard = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then keyboard += cf.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then keyboard -= cf.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then keyboard -= cf.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then keyboard += cf.RightVector end
    if flyInput.Magnitude < 0.1 then dir = keyboard end
    if dir.Magnitude > 1 then dir = dir.Unit end
    local vertical = flyVertical
    flyVelocity.VectorVelocity = dir * flySpeed + Vector3.new(0, vertical * flySpeed, 0)
    flyOrientation.CFrame = CFrame.lookAt(Vector3.zero, cf.LookVector)
end

local function dash(power)
    if not Root then return end
    local direction = Humanoid and Humanoid.MoveDirection or Vector3.zero
    if direction.Magnitude < 0.1 then direction = Camera.CFrame.LookVector end
    direction = Vector3.new(direction.X, 0, direction.Z)
    if direction.Magnitude < 0.1 then direction = Vector3.new(0, 0, -1) end
    direction = direction.Unit
    Root:ApplyImpulse((direction * power + Vector3.new(0, math.min(power * 0.12, 12), 0)) * Root.AssemblyMass)
end

local lastDash, lastSuperDash, lastAirDash = 0, 0, 0
local airJumpsUsed = 0
local function doAirJump()
    if not Humanoid or not Root then return end
    local maxJumps = State.InfiniteJump and 999 or 1
    if airJumpsUsed >= maxJumps then return end
    if Humanoid.FloorMaterial ~= Enum.Material.Air then return end
    airJumpsUsed += 1
    Root.AssemblyLinearVelocity = Vector3.new(
        Root.AssemblyLinearVelocity.X,
        CONFIG.AirJumpPower,
        Root.AssemblyLinearVelocity.Z
    )
    Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
end

local slideToken = 0
local function doSlide()
    if not Humanoid or not Root or State.Slide then return end
    slideToken += 1
    local thisSlide = slideToken
    State.Slide = true
    local oldSpeed = Humanoid.WalkSpeed
    Humanoid.WalkSpeed = math.max(oldSpeed, 25) + CONFIG.SlideBoost
    local direction = Humanoid.MoveDirection
    if direction.Magnitude > 0 then
        Root:ApplyImpulse(direction.Unit * Root.AssemblyMass * CONFIG.SlidePower)
    end
    task.delay(CONFIG.SlideDuration, function()
        if thisSlide ~= slideToken then return end
        if Humanoid and Humanoid.Parent then
            Humanoid.WalkSpeed = State.Speed and CONFIG.WalkSpeed or OriginalWalkSpeed
        end
        State.Slide = false
    end)
end

local function runBoundAction(action)
    if action == "Dash" then
        if os.clock() - lastDash >= CONFIG.DashCooldown then lastDash = os.clock(); dash(CONFIG.DashPower) end
    elseif action == "SuperDash" then
        if os.clock() - lastSuperDash >= CONFIG.SuperDashCooldown then lastSuperDash = os.clock(); dash(CONFIG.SuperDashPower) end
    elseif action == "AirDash" then
        if Humanoid and Humanoid.FloorMaterial == Enum.Material.Air and os.clock() - lastAirDash >= CONFIG.AirDashCooldown then
            lastAirDash = os.clock(); dash(CONFIG.AirDashPower)
        end
    elseif action == "Fly" or action == "Noclip" or action == "Float" or action == "Speed" then
        State[action] = not State[action]
        if action == "Fly" then if State.Fly then startFly() else stopFly() end end
        if action == "Noclip" then setNoclip(State.Noclip) end
        refreshToggle(action)
    elseif action == "AirJump" then
        doAirJump()
    elseif action == "Slide" then
        doSlide()
    end
end

toggle(movementPage, "FLY", "Fly", function(on)
    if on then startFly() else stopFly() end
end)
toggle(movementPage, "NOCLIP", "Noclip", setNoclip)
toggle(movementPage, "FLOAT", "Float")
toggle(movementPage, "SPEED", "Speed")
toggle(movementPage, "JUMP", "Jump")
toggle(movementPage, "LOW GRAVITY", "LowGravity")
toggle(movementPage, "SIT", "Sit", function(on)
    if Humanoid then Humanoid.Sit = on end
end)
toggle(movementPage, "AIR JUMP", "AirJump")
toggle(movementPage, "INFINITE JUMP", "InfiniteJump")
toggle(movementPage, "ANTI FALL", "AntiFall")
toggle(movementPage, "ANTI-FLING", "AntiFling")
-- Separate floating DASH controls (DASH / SUPER DASH / AIR DASH).
local DashGui = Instance.new("Frame")
DashGui.Name = "KotikDashControls"
DashGui.Size = UDim2.fromOffset(210, 188)
DashGui.Position = UDim2.new(1, -226, 1, -212)
DashGui.BackgroundColor3 = COLORS.Panel
DashGui.BorderSizePixel = 0
DashGui.Visible = false
DashGui.Active = true
DashGui.Parent = Gui
addCorner(DashGui, 12)
addStroke(DashGui, COLORS.Purple, 1.5)

local DashHeader = Instance.new("TextLabel")
DashHeader.Name = "Header"
DashHeader.Size = UDim2.new(1, -42, 0, 38)
DashHeader.Position = UDim2.fromOffset(10, 0)
DashHeader.BackgroundTransparency = 1
DashHeader.Text = "⚡ DASH CONTROLS"
DashHeader.TextColor3 = COLORS.White
DashHeader.TextSize = 13
DashHeader.Font = Enum.Font.GothamBold
DashHeader.TextXAlignment = Enum.TextXAlignment.Left
DashHeader.Active = true
DashHeader.Parent = DashGui

local DashClose = Instance.new("TextButton")
DashClose.Size = UDim2.fromOffset(30, 28)
DashClose.Position = UDim2.new(1, -36, 0, 5)
DashClose.BackgroundColor3 = COLORS.Red
DashClose.Text = "X"
DashClose.TextColor3 = COLORS.White
DashClose.TextSize = 13
DashClose.Font = Enum.Font.GothamBold
DashClose.Parent = DashGui
addCorner(DashClose, 7)
DashClose.Activated:Connect(function()
    DashGui.Visible = false
end)

local function dashActionButton(title, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 38)
    b.Position = UDim2.fromOffset(10, y)
    b.BackgroundColor3 = COLORS.Button
    b.Text = title
    b.TextColor3 = COLORS.White
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = DashGui
    addCorner(b, 8)
    b.Activated:Connect(callback)
    return b
end

dashActionButton("DASH", 43, function() runBoundAction("Dash") end)
dashActionButton("SUPER DASH", 87, function() runBoundAction("SuperDash") end)
dashActionButton("AIR DASH", 131, function() runBoundAction("AirDash") end)
registerAction(DashGui, "DASH", function() runBoundAction("Dash") end, "DASH_GUI::DASH")
registerAction(DashGui, "SUPER DASH", function() runBoundAction("SuperDash") end, "DASH_GUI::SUPER_DASH")
registerAction(DashGui, "AIR DASH", function() runBoundAction("AirDash") end, "DASH_GUI::AIR_DASH")

-- Drag the separate dash window by its title.
local dashDragging = false
local dashDragInput, dashDragStart, dashStartPosition
DashHeader.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dashDragging = true
        dashDragStart = input.Position
        dashStartPosition = DashGui.Position
        dashDragInput = input
    end
end)
DashHeader.InputEnded:Connect(function(input)
    if input == dashDragInput then
        dashDragging = false
        dashDragInput = nil
    end
end)
UIS.InputChanged:Connect(function(input)
    if dashDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dashDragStart
        DashGui.Position = UDim2.new(
            dashStartPosition.X.Scale, dashStartPosition.X.Offset + delta.X,
            dashStartPosition.Y.Scale, dashStartPosition.Y.Offset + delta.Y
        )
    end
end)

button(movementPage, "OPEN DASH CONTROLS", function()
    DashGui.Visible = not DashGui.Visible
end)
button(movementPage, "SLIDE", doSlide)
button(movementPage, "HOVER", function()
    State.Float = not State.Float
    refreshToggle("Float")
end)
button(movementPage, "RESET MOVEMENT", function()
    slideToken += 1
    State.Slide = false
    for _, key in ipairs({"Fly","Noclip","Float","Speed","Jump","LowGravity","Sit","AirJump","InfiniteJump","AntiFall","AntiFling"}) do
        State[key] = false
        refreshToggle(key)
    end
    setNoclip(false)
    stopFly()
    flyVertical = 0
    flyInput = Vector2.zero
    if Humanoid then
        Humanoid.WalkSpeed = OriginalWalkSpeed
        Humanoid.JumpPower = OriginalJumpPower
        Humanoid.Sit = false
    end
    setLocalGravity(false)
end)

-- Mobile fly pad
local FlyPad = Instance.new("Frame")
FlyPad.Name = "FlyMobileControls"
FlyPad.Size = UDim2.fromOffset(190, 190)
FlyPad.Position = UDim2.new(0, 16, 1, -210)
FlyPad.BackgroundTransparency = 1
FlyPad.Visible = false
FlyPad.Parent = Gui

local Stick = Instance.new("Frame")
Stick.Size = UDim2.fromOffset(120, 120)
Stick.Position = UDim2.fromOffset(0, 55)
Stick.BackgroundColor3 = COLORS.Button
Stick.BackgroundTransparency = 0.12
Stick.Parent = FlyPad
addCorner(Stick, 100)
addStroke(Stick, COLORS.Purple, 2)

local StickKnob = Instance.new("Frame")
StickKnob.Size = UDim2.fromOffset(42, 42)
StickKnob.AnchorPoint = Vector2.new(0.5, 0.5)
StickKnob.Position = UDim2.fromScale(0.5, 0.5)
StickKnob.BackgroundColor3 = COLORS.Purple
StickKnob.Parent = Stick
addCorner(StickKnob, 100)

local function padButton(text, pos, size, down, up)
    local b = button(FlyPad, text, nil, size.Y.Offset)
    b.Size = size
    b.Position = pos
    b.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            down()
        end
    end)
    b.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            up()
        end
    end)
    return b
end
padButton("▲", UDim2.fromOffset(130, 55), UDim2.fromOffset(55, 36), function() flyVertical = 1 end, function() if flyVertical == 1 then flyVertical = 0 end end)
padButton("▼", UDim2.fromOffset(130, 96), UDim2.fromOffset(55, 36), function() flyVertical = -1 end, function() if flyVertical == -1 then flyVertical = 0 end end)
local speedUpButton = button(FlyPad, "+ SPEED", function()
    flySpeed = math.clamp(flySpeed + 5, 10, 150)
    CONFIG.FlySpeed = flySpeed
end)
speedUpButton.Size = UDim2.fromOffset(85, 28)
speedUpButton.Position = UDim2.fromOffset(0, 15)

local speedDownButton = button(FlyPad, "- SPEED", function()
    flySpeed = math.clamp(flySpeed - 5, 10, 150)
    CONFIG.FlySpeed = flySpeed
end)
speedDownButton.Size = UDim2.fromOffset(85, 28)
speedDownButton.Position = UDim2.fromOffset(95, 15)

local stickTouch
local function moveStick(input)
    local center = Vector2.new(60, 60)
    local p = Vector2.new(input.Position.X - Stick.AbsolutePosition.X, input.Position.Y - Stick.AbsolutePosition.Y)
    local delta = p - center
    if delta.Magnitude > 38 then delta = delta.Unit * 38 end
    StickKnob.Position = UDim2.fromOffset(center.X + delta.X, center.Y + delta.Y)
    flyInput = Vector2.new(delta.X / 38, -delta.Y / 38)
end
Stick.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        stickTouch = input
        moveStick(input)
    end
end)
UIS.InputChanged:Connect(function(input)
    if stickTouch and input == stickTouch then
        moveStick(input)
    end
end)
UIS.InputEnded:Connect(function(input)
    if stickTouch and input == stickTouch then
        stickTouch = nil
        flyInput = Vector2.zero
        StickKnob.Position = UDim2.fromScale(0.5, 0.5)
    end
end)

--============================== KEYBINDS ==============================
local keyPage = Pages.KEYBINDS
label(keyPage, "🎮 FULL KEYBINDS — ALL SCRIPT CONTROLS", 34)
label(keyPage, "Выбери устройство и нажми CHANGE у нужного действия. Затем нажми клавишу или кнопку геймпада.", 48)
local activeBindDevice = "keyboard"
local captureBinding = nil
local BindingRows = {}
local keyDeviceLabel = label(keyPage, "Устройство: KEYBOARD", 26)
local function keyName(key)
    return key and key.Name:gsub("Button", "") or "NOT SET"
end
local function refreshBindingRows()
    for id, refs in pairs(BindingRows) do
        local pair = ActionBindings[id]
        refs.text.Text = ActionNames[id] .. " | PC: " .. keyName(pair.keyboard) .. " | GAMEPAD: " .. keyName(pair.gamepad)
        refs.pc.Text = activeBindDevice == "keyboard" and "CHANGE PC" or "PC: " .. keyName(pair.keyboard)
        refs.gp.Text = activeBindDevice == "gamepad" and "CHANGE PAD" or "PAD: " .. keyName(pair.gamepad)
        refs.pc.BackgroundColor3 = activeBindDevice == "keyboard" and COLORS.Active or COLORS.Button
        refs.gp.BackgroundColor3 = activeBindDevice == "gamepad" and COLORS.Active or COLORS.Button
    end
end
button(keyPage, "SELECT KEYBOARD / PC", function()
    activeBindDevice = "keyboard"
    keyDeviceLabel.Text = "Устройство: KEYBOARD / PC"
    refreshBindingRows()
end)
button(keyPage, "SELECT GAMEPAD", function()
    activeBindDevice = "gamepad"
    keyDeviceLabel.Text = "Устройство: GAMEPAD"
    refreshBindingRows()
end)
--============================== AURA ==============================

local auraColors = {
    ["Gojo Blue"] = Color3.fromRGB(70, 160, 255),
    ["Dark Purple"] = Color3.fromRGB(145, 50, 255),
    ["Fire Red"] = Color3.fromRGB(255, 65, 45),
    ["Toxic Green"] = Color3.fromRGB(80, 255, 100),
    ["Pink Love"] = Color3.fromRGB(255, 100, 190),
    ["Golden"] = Color3.fromRGB(255, 195, 45)
}
local auraAttachment, auraEmitter
local function clearAura()
    if auraAttachment then auraAttachment:Destroy() end
    auraAttachment, auraEmitter = nil, nil
end
local function applyAura()
    clearAura()
    if not Root then return end
    auraAttachment = Instance.new("Attachment")
    auraAttachment.Name = "KotikAuraAttachment"
    auraAttachment.Parent = Root
    auraEmitter = Instance.new("ParticleEmitter")
    auraEmitter.Name = "KotikAuraParticles"
    auraEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    auraEmitter.Rate = CONFIG.AuraRate
    auraEmitter.Lifetime = NumberRange.new(0.5, 1.2)
    auraEmitter.Speed = NumberRange.new(1, 3)
    auraEmitter.SpreadAngle = Vector2.new(180, 180)
    auraEmitter.LightEmission = 1
    auraEmitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.25),
        NumberSequenceKeypoint.new(1, 0)
    })
    auraEmitter.Color = ColorSequence.new(auraColors[State.AuraStyle])
    auraEmitter.Parent = auraAttachment
end

local auraPage = Pages.AURA
label(auraPage, "✨ KOTIK AURA", 32)
toggle(auraPage, "AURA", "Aura", function(on)
    if on then applyAura() else clearAura() end
end)
for styleName in pairs(auraColors) do
    button(auraPage, string.upper(styleName), function()
        State.AuraStyle = styleName
        if State.Aura then applyAura() end
    end)
end
label(auraPage, "⚙️ AURA CUSTOM SETTINGS", 28)
settingStepper(auraPage, "PARTICLES PER SECOND", "AuraRate", 5, 100, 5, nil, function(v)
    if auraEmitter then auraEmitter.Rate = v end
end)

--============================== EXTRA / FREECAM ==============================

local extraPage = Pages.EXTRA
label(extraPage, "🎥 EXTRA FEATURES", 32)
local fpsLabel = label(extraPage, "FPS: -- | PING: --", 30)
toggle(extraPage, "FPS COUNTER", "FPS", function(on) fpsLabel.Visible = on end)

local freecamConnection
local freecamPosition
local freecamRotation = Vector2.zero
local freecamSpeed = 45
CONFIG.FreecamSpeed = freecamSpeed
label(extraPage, "⚙️ CAMERA CUSTOM SETTINGS", 28)
settingStepper(extraPage, "FREECAM SPEED", "FreecamSpeed", 10, 150, 5, nil, function(v) freecamSpeed = v end)
local freecamOriginalType, freecamOriginalSubject, freecamOriginalFOV
local freecamLookTouch
local freecamLastTouchPosition
local function stopFreecam()
    local wasActive = freecamConnection ~= nil or freecamOriginalType ~= nil
    if freecamConnection then
        freecamConnection:Disconnect()
        freecamConnection = nil
    end
    State.Freecam = false
    if wasActive then
        Camera = workspace.CurrentCamera or Camera
        Camera.CameraType = freecamOriginalType or OriginalCameraType
        Camera.CameraSubject = (Humanoid and Humanoid.Parent and Humanoid)
            or freecamOriginalSubject or OriginalCameraSubject
        Camera.FieldOfView = freecamOriginalFOV or OriginalFOV
    end
    refreshToggle("Freecam")
    freecamOriginalType, freecamOriginalSubject, freecamOriginalFOV = nil, nil, nil
    freecamLookTouch, freecamLastTouchPosition = nil, nil
end
local function startFreecam()
    if freecamConnection then freecamConnection:Disconnect() end
    freecamOriginalType = Camera.CameraType
    freecamOriginalSubject = Camera.CameraSubject
    freecamOriginalFOV = Camera.FieldOfView
    State.Freecam = true
    freecamPosition = Camera.CFrame.Position
    local initialPitch, initialYaw = Camera.CFrame:ToOrientation()
    freecamRotation = Vector2.new(initialPitch, initialYaw)
    Camera.CameraType = Enum.CameraType.Scriptable
    freecamConnection = RunService.RenderStepped:Connect(function(dt)
        Camera = workspace.CurrentCamera or Camera
        local cf = CFrame.new(freecamPosition) * CFrame.fromOrientation(freecamRotation.X, freecamRotation.Y, 0)
        local move = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
        if UIS.TouchEnabled then
            move += cf.RightVector * flyInput.X + cf.LookVector * flyInput.Y
            move += Vector3.yAxis * flyVertical
        end
        if move.Magnitude > 0 then freecamPosition += move.Unit * freecamSpeed * dt end
        Camera.CFrame = CFrame.new(freecamPosition) * CFrame.fromOrientation(freecamRotation.X, freecamRotation.Y, 0)
        Camera.FieldOfView = 70
    end)
end

-- On touch devices, drag on the right half of the screen to rotate Freecam.
UIS.InputBegan:Connect(function(input, gameProcessed)
    if not State.Freecam or gameProcessed or input.UserInputType ~= Enum.UserInputType.Touch then return end
    local viewport = Camera.ViewportSize
    if input.Position.X >= viewport.X * 0.45 then
        freecamLookTouch = input
        freecamLastTouchPosition = input.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if State.Freecam and freecamLookTouch and input == freecamLookTouch then
        local delta = input.Position - freecamLastTouchPosition
        freecamLastTouchPosition = input.Position
        freecamRotation = Vector2.new(
            math.clamp(freecamRotation.X - delta.Y * 0.004, math.rad(-85), math.rad(85)),
            freecamRotation.Y - delta.X * 0.004
        )
    end
end)
UIS.InputEnded:Connect(function(input)
    if input == freecamLookTouch then
        freecamLookTouch, freecamLastTouchPosition = nil, nil
    end
end)
toggle(extraPage, "FREECAM", "Freecam", function(on)
    if on then startFreecam() else stopFreecam() end
end)
button(extraPage, "RESET CHARACTER", function()
    if Humanoid then Humanoid.Health = 0 end
end)
button(extraPage, "RESET FOV", function()
    Camera = workspace.CurrentCamera or Camera
    Camera.FieldOfView = OriginalFOV
end)

--============================== SETTINGS / SECURITY ==============================

local settingsPage = Pages.SETTINGS
label(settingsPage, "⚙️ ULTRA KOTIK SETTINGS", 32)
button(settingsPage, "SHOW CAT", function() State.Cat = true refreshToggle("Cat") end)
button(settingsPage, "HIDE CAT", function() State.Cat = false refreshToggle("Cat") end)
button(settingsPage, "RECREATE CAT", createCat)
button(settingsPage, "RESET FOV", function()
    Camera = workspace.CurrentCamera or Camera
    Camera.FieldOfView = OriginalFOV
end)
button(settingsPage, "RESET ALL LOCAL SETTINGS", function()
    slideToken += 1
    State.Slide = false
    for _, key in ipairs({"Fly", "Noclip", "Float", "Speed", "Jump", "LowGravity", "Sit", "AirJump", "InfiniteJump", "AntiFall", "AntiFling", "Aura", "Freecam", "FPS"}) do
        State[key] = false
        refreshToggle(key)
    end
    stopFly()
    stopFreecam()
    clearAura()
    setNoclip(false)
    setLocalGravity(false)
    flyVertical = 0
    flyInput = Vector2.zero
    if Humanoid and Humanoid.Parent then
        Humanoid.WalkSpeed = OriginalWalkSpeed
        Humanoid.JumpPower = OriginalJumpPower
        Humanoid.Sit = false
    end
    State.Cat = true
    State.CatColor = "Orange"
    State.CatLegMode = "4 LEGS"
    State.AuraStyle = "Gojo Blue"
    flySpeed = CONFIG.FlySpeed
    freecamSpeed = CONFIG.FreecamSpeed or 45
    CONFIG.WalkSpeed = 32
    CONFIG.JumpPower = 85
    CONFIG.FlySpeed = 45
    CONFIG.DashPower = 75
    CONFIG.SuperDashPower = 125
    CONFIG.AirDashPower = 85
    CONFIG.AirJumpPower = 75
    CONFIG.SlideDuration = 0.65
    CONFIG.SlideBoost = 8
    CONFIG.SlidePower = 38
    CONFIG.DashCooldown = 0.8
    CONFIG.SuperDashCooldown = 2.5
    CONFIG.AirDashCooldown = 1.5
    CONFIG.LowGravityTarget = 80
    CONFIG.AntiFallOffset = 35
    CONFIG.AntiFallY = workspace.FallenPartsDestroyHeight + CONFIG.AntiFallOffset
    CONFIG.AntiFlingLimit = 180
    CONFIG.AuraRate = 25
    CONFIG.CatFollowDistance = 2
    CONFIG.CatAnimationSpeed = 9
    CONFIG.FreecamSpeed = 45
    flySpeed = CONFIG.FlySpeed
    freecamSpeed = CONFIG.FreecamSpeed
    for _, refreshSetting in ipairs(SettingRefreshers) do
        refreshSetting()
    end
    applyCatColor()
    refreshToggle("Cat")
    if CatModel then
        for _, part in pairs(CatParts) do part.Transparency = 0 end
    end
    Camera.FieldOfView = OriginalFOV
end)

local securityPage = Pages.SECURITY
label(securityPage, "🛡️ KOTIK SECURITY", 32)
label(securityPage, "ANTI-FLING and ANTI FALL are available on the MOVEMENT page.", 38)
label(securityPage, "These are local client-side helpers, not server security. Validate important game rules on the server.", 58)

-- Build a binding row for EVERY clickable script action, including all tabs
-- and the separate DASH window. Bindings are intentionally session-only.
for _, id in ipairs(ActionOrder) do
    local row = Instance.new("Frame")
    row.Name = "Bind_" .. tostring(#BindingRows + 1)
    row.Size = UDim2.new(1, -8, 0, 58)
    row.BackgroundColor3 = COLORS.Button
    row.BackgroundTransparency = 0.25
    row.Parent = keyPage
    addCorner(row, 7)
    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1, -12, 0, 22)
    txt.Position = UDim2.fromOffset(7, 2)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = COLORS.White
    txt.TextSize = 11
    txt.Font = Enum.Font.GothamBold
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.Text = ActionNames[id]
    txt.Parent = row
    local pc = Instance.new("TextButton")
    pc.Size = UDim2.new(0.49, -5, 0, 27)
    pc.Position = UDim2.new(0, 5, 0, 27)
    pc.BackgroundColor3 = COLORS.Button
    pc.TextColor3 = COLORS.White
    pc.TextSize = 10
    pc.Font = Enum.Font.GothamBold
    pc.Parent = row
    addCorner(pc, 6)
    local gp = pc:Clone()
    gp.Size = UDim2.new(0.49, -5, 0, 27)
    gp.Position = UDim2.new(0.51, 0, 0, 27)
    gp.Parent = row
    addCorner(gp, 6)
    BindingRows[id] = {text = txt, pc = pc, gp = gp}
    pc.Activated:Connect(function()
        activeBindDevice = "keyboard"
        captureBinding = id
        keyDeviceLabel.Text = "Нажми клавишу для: " .. ActionNames[id]
        pc.Text = "PRESS KEY..."
        pc.BackgroundColor3 = COLORS.Active
    end)
    gp.Activated:Connect(function()
        activeBindDevice = "gamepad"
        captureBinding = id
        keyDeviceLabel.Text = "Нажми кнопку геймпада для: " .. ActionNames[id]
        gp.Text = "PRESS BUTTON..."
        gp.BackgroundColor3 = COLORS.Active
    end)
end

-- Defaults for the three DASH actions and the original movement shortcuts.
local function setDefault(id, keyboard, gamepad)
    if ActionBindings[id] then
        ActionBindings[id].keyboard = keyboard
        ActionBindings[id].gamepad = gamepad
    end
end
for id, name in pairs(ActionNames) do
    local upper = string.upper(name)
    if upper == "DASH" then setDefault(id, Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
    elseif upper == "SUPER DASH" then setDefault(id, Enum.KeyCode.E, Enum.KeyCode.ButtonB)
    elseif upper == "AIR DASH" then setDefault(id, Enum.KeyCode.R, Enum.KeyCode.ButtonX)
    elseif upper == "FLY" then setDefault(id, Enum.KeyCode.F, Enum.KeyCode.DPadUp)
    elseif upper == "NOCLIP" then setDefault(id, Enum.KeyCode.N, Enum.KeyCode.ButtonR1)
    elseif upper == "FLOAT" then setDefault(id, Enum.KeyCode.H, Enum.KeyCode.ButtonL1)
    elseif upper == "SPEED" then setDefault(id, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
    elseif upper == "AIR JUMP" then setDefault(id, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
    elseif upper == "SLIDE" then setDefault(id, Enum.KeyCode.C, Enum.KeyCode.ButtonR3)
    end
end
button(keyPage, "CLEAR ALL CUSTOM BINDS", function()
    for _, pair in pairs(ActionBindings) do pair.keyboard = nil; pair.gamepad = nil end
    captureBinding = nil
    keyDeviceLabel.Text = "Все назначения очищены"
    refreshBindingRows()
end)
button(keyPage, "RESET DEFAULT BINDS", function()
    for _, pair in pairs(ActionBindings) do pair.keyboard = nil; pair.gamepad = nil end
    for id, name in pairs(ActionNames) do
        local upper = string.upper(name)
        if upper == "DASH" then setDefault(id, Enum.KeyCode.Q, Enum.KeyCode.ButtonY)
        elseif upper == "SUPER DASH" then setDefault(id, Enum.KeyCode.E, Enum.KeyCode.ButtonB)
        elseif upper == "AIR DASH" then setDefault(id, Enum.KeyCode.R, Enum.KeyCode.ButtonX)
        elseif upper == "FLY" then setDefault(id, Enum.KeyCode.F, Enum.KeyCode.DPadUp)
        elseif upper == "NOCLIP" then setDefault(id, Enum.KeyCode.N, Enum.KeyCode.ButtonR1)
        elseif upper == "FLOAT" then setDefault(id, Enum.KeyCode.H, Enum.KeyCode.ButtonL1)
        elseif upper == "SPEED" then setDefault(id, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
        elseif upper == "AIR JUMP" then setDefault(id, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
        elseif upper == "SLIDE" then setDefault(id, Enum.KeyCode.C, Enum.KeyCode.ButtonR3) end
    end
    captureBinding = nil
    keyDeviceLabel.Text = "Стандартные назначения восстановлены"
    refreshBindingRows()
end)
refreshBindingRows()

UIS.InputBegan:Connect(function(input, gameProcessed)
    if captureBinding then
        local isKeyboard = input.UserInputType == Enum.UserInputType.Keyboard
        local isGamepad = input.UserInputType == Enum.UserInputType.Gamepad1
            or input.UserInputType == Enum.UserInputType.Gamepad2
            or input.UserInputType == Enum.UserInputType.Gamepad3
            or input.UserInputType == Enum.UserInputType.Gamepad4
        if activeBindDevice == "keyboard" and isKeyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
            ActionBindings[captureBinding].keyboard = input.KeyCode
        elseif activeBindDevice == "gamepad" and isGamepad and input.KeyCode ~= Enum.KeyCode.Unknown then
            ActionBindings[captureBinding].gamepad = input.KeyCode
        else
            return
        end
        captureBinding = nil
        keyDeviceLabel.Text = "Назначение сохранено до закрытия скрипта"
        refreshBindingRows()
        return
    end
    if gameProcessed then return end
    local device = input.UserInputType == Enum.UserInputType.Keyboard and "keyboard"
        or ((input.UserInputType == Enum.UserInputType.Gamepad1 or input.UserInputType == Enum.UserInputType.Gamepad2
        or input.UserInputType == Enum.UserInputType.Gamepad3 or input.UserInputType == Enum.UserInputType.Gamepad4) and "gamepad")
    if not device or input.KeyCode == Enum.KeyCode.Unknown then return end
    for id, pair in pairs(ActionBindings) do
        if pair[device] == input.KeyCode then
            local callback = ActionCallbacks[id]
            if callback then callback() end
        end
    end
end)

--============================== DRAG / CLOSE ==============================

local dragging, dragStart, startPosition = false, nil, nil
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local heartbeatConnection
local characterAddedConnection
local characterRemovingConnection
local jumpRequestConnection

local function cleanup()
    State.Fly = false
    State.Freecam = false
    State.Aura = false
    State.Noclip = false
    State.FPS = false
    State.AntiFall = false
    State.AntiFling = false
    stopFly()
    stopFreecam()
    clearAura()
    setNoclip(false)
    if CatModel then CatModel:Destroy() CatModel = nil end
    if Humanoid and Humanoid.Parent then
        Humanoid.WalkSpeed = OriginalWalkSpeed
        Humanoid.JumpPower = OriginalJumpPower
        Humanoid.Sit = false
    end
    setLocalGravity(false)
    flyVertical = 0
    flyInput = Vector2.zero
    if heartbeatConnection then heartbeatConnection:Disconnect() heartbeatConnection = nil end
    if characterAddedConnection then characterAddedConnection:Disconnect() characterAddedConnection = nil end
    if characterRemovingConnection then characterRemovingConnection:Disconnect() characterRemovingConnection = nil end
    if jumpRequestConnection then jumpRequestConnection:Disconnect() jumpRequestConnection = nil end
end

Close.Activated:Connect(function()
    Main.Visible = false
    RestoreButton.Visible = true
end)

RestoreButton.Activated:Connect(function()
    Main.Visible = true
    RestoreButton.Visible = false
end)

-- Allow the restore button to be moved around the screen on touch or mouse.
local restoreDragging = false
local restoreDragInput, restoreDragStart, restoreStartPosition
RestoreButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        restoreDragging = true
        restoreDragInput = input
        restoreDragStart = input.Position
        restoreStartPosition = RestoreButton.Position
    end
end)

RestoreButton.InputEnded:Connect(function(input)
    if input == restoreDragInput then
        restoreDragging = false
        restoreDragInput = nil
    end
end)

UIS.InputChanged:Connect(function(input)
    if restoreDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - restoreDragStart
        RestoreButton.Position = UDim2.new(
            restoreStartPosition.X.Scale,
            restoreStartPosition.X.Offset + delta.X,
            restoreStartPosition.Y.Scale,
            restoreStartPosition.Y.Offset + delta.Y
        )
    end
end)

--============================== INPUT / ENGINE ==============================

jumpRequestConnection = UIS.JumpRequest:Connect(function()
    if State.InfiniteJump or State.AirJump then
        doAirJump()
    end
end)

local lastSafeCFrame
local lastAntiFallTime = 0
local fpsFrames, fpsValue = 0, 0
local function updateMovement(dt)
    if not Character or not Humanoid or not Root then return end

    if Humanoid.FloorMaterial ~= Enum.Material.Air then
        airJumpsUsed = 0
        if Root.AssemblyLinearVelocity.Magnitude < 65 then
            lastSafeCFrame = Root.CFrame
        end
    end

    if State.Speed then
        Humanoid.WalkSpeed = CONFIG.WalkSpeed
    elseif not State.Slide then
        Humanoid.WalkSpeed = OriginalWalkSpeed
    end

    Humanoid.UseJumpPower = true
    Humanoid.JumpPower = State.Jump and CONFIG.JumpPower or OriginalJumpPower

    setLocalGravity(State.LowGravity)
    if State.LowGravity and gravityForce and Root then
        local targetGravity = CONFIG.LowGravityTarget
        local compensation = math.max(0, workspace.Gravity - targetGravity)
        gravityForce.Force = Vector3.new(0, Root.AssemblyMass * compensation, 0)
    end

    if State.Noclip then setNoclip(true) end

    if State.Float and not State.Fly and Root.AssemblyLinearVelocity.Y < 0 then
        Root.AssemblyLinearVelocity = Vector3.new(
            Root.AssemblyLinearVelocity.X, 0, Root.AssemblyLinearVelocity.Z
        )
    end

    if State.AntiFall and Root.Position.Y < CONFIG.AntiFallY and lastSafeCFrame
        and os.clock() - lastAntiFallTime > 1.5 then
        lastAntiFallTime = os.clock()
        Root.AssemblyLinearVelocity = Vector3.zero
        Root.CFrame = lastSafeCFrame + Vector3.new(0, 4, 0)
    end

    if State.AntiFling and Root.AssemblyLinearVelocity.Magnitude > CONFIG.AntiFlingLimit then
        Root.AssemblyLinearVelocity = Root.AssemblyLinearVelocity.Unit * CONFIG.AntiFlingLimit
    end
end

heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
    clock += dt
    fpsFrames += 1
    updateCat()
    updateMovement(dt)
    updateFly()
    FlyPad.Visible = (State.Fly or State.Freecam) and UIS.TouchEnabled
end)

task.spawn(function()
    while Gui.Parent do
        task.wait(1)
        fpsValue = fpsFrames
        fpsFrames = 0
        local ping = "--"
        pcall(function()
            ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
        end)
        fpsLabel.Text = "FPS: " .. tostring(fpsValue) .. " | PING: " .. tostring(ping)
        fpsLabel.Visible = State.FPS
    end
end)

characterAddedConnection = Player.CharacterAdded:Connect(function(char)
    stopFly()
    clearAura()
    stopFreecam()
    collisionCache = {}
    getCharacter(char)
    Camera = workspace.CurrentCamera or Camera
    task.wait(0.25)
    if Humanoid then
        Camera.CameraSubject = Humanoid
    end
    if State.Fly then startFly() end
    if State.Aura then applyAura() end
    if State.Noclip then setNoclip(true) end
    if State.LowGravity then setLocalGravity(true) end
end)

characterRemovingConnection = Player.CharacterRemoving:Connect(function()
    stopFly()
    setNoclip(false)
    setLocalGravity(false)
    clearAura()
    if CatModel then CatModel:Destroy() CatModel = nil end
end)

print("ULTRA PRO KOTIK LEADER 6.5 FULL CUSTOM SETTINGS LOADED")
