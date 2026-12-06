--====================================================
-- B FPS OPTIMIZER - BY VU GIA BAO
-- Roblox Studio LocalScript
-- Place in StarterPlayer > StarterPlayerScripts
-- Client-side visual settings + floating FPS monitor
--====================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("B_FPS_VUGIABAO")
if oldGui then oldGui:Destroy() end

local BLUE = Color3.fromRGB(0, 170, 255)
local DARK = Color3.fromRGB(5, 10, 22)
local PANEL = Color3.fromRGB(12, 22, 39)
local WHITE = Color3.fromRGB(245, 250, 255)
local GREY = Color3.fromRGB(145, 165, 190)

local gui = Instance.new("ScreenGui")
gui.Name = "B_FPS_VUGIABAO"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = playerGui

local state = {
    Graphics = false,
    Shadows = false,
    Particles = false,
    Texture = false,
    Weather = false,
    FPSStability = false,
    FPSBoost = false,
    AntiLag = false,
    FPSMode = false,
    FPSMonitor = false
}

-- Store each original property once, shared by overlapping options.
local original = {}
local activeConnections = {}
local savedQuality = nil
local qualityModes = {"Graphics", "FPSStability", "FPSBoost", "FPSMode"}

local function saveProperty(instance, property)
    original[instance] = original[instance] or {}
    if original[instance][property] == nil then
        local ok, value = pcall(function()
            return instance[property]
        end)
        if ok then original[instance][property] = value end
    end
end

local function setProperty(instance, property, value)
    saveProperty(instance, property)
    pcall(function()
        instance[property] = value
    end)
end

local function restoreAllProperties()
    for instance, properties in pairs(original) do
        for property, value in pairs(properties) do
            pcall(function()
                instance[property] = value
            end)
        end
    end
    table.clear(original)
end

local function anyQualityMode()
    for _, key in ipairs(qualityModes) do
        if state[key] then return true end
    end
    return false
end

local function updateQuality()
    if anyQualityMode() then
        if savedQuality == nil then
            pcall(function()
                savedQuality = settings().Rendering.QualityLevel
            end)
        end
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
    elseif savedQuality ~= nil then
        pcall(function()
            settings().Rendering.QualityLevel = savedQuality
        end)
        savedQuality = nil
    end
end

local function shouldDisableParticles()
    return state.Particles or state.AntiLag
end

local function shouldDisablePostEffects()
    return state.Weather or state.AntiLag
end

local function applyInstance(instance)
    if state.Shadows and instance:IsA("BasePart") then
        setProperty(instance, "CastShadow", false)
    end

    if state.Texture and instance:IsA("BasePart") then
        setProperty(instance, "Material", Enum.Material.SmoothPlastic)
    end

    if shouldDisableParticles() and (
        instance:IsA("ParticleEmitter")
        or instance:IsA("Trail")
        or instance:IsA("Beam")
    ) then
        setProperty(instance, "Enabled", false)
    end

    if shouldDisablePostEffects() and instance:IsA("PostEffect") then
        setProperty(instance, "Enabled", false)
    end
end

local function disconnectWatcher(key)
    if activeConnections[key] then
        activeConnections[key]:Disconnect()
        activeConnections[key] = nil
    end
end

local function refreshVisuals()
    updateQuality()

    -- Re-apply current combined state to existing objects.
    for _, instance in ipairs(Workspace:GetDescendants()) do
        applyInstance(instance)
    end
    for _, instance in ipairs(Lighting:GetDescendants()) do
        applyInstance(instance)
    end

    if state.Shadows then
        setProperty(Lighting, "GlobalShadows", false)
    end

    -- One watcher only; it checks the combined state, preventing toggle conflicts.
    disconnectWatcher("DescendantAdded")
    activeConnections.DescendantAdded = Workspace.DescendantAdded:Connect(function(instance)
        applyInstance(instance)
    end)
end

local function restoreVisuals()
    disconnectWatcher("DescendantAdded")
    restoreAllProperties()
    if savedQuality ~= nil then
        pcall(function()
            settings().Rendering.QualityLevel = savedQuality
        end)
        savedQuality = nil
    end
end

local function setOption(key, enabled)
    state[key] = enabled

    if key == "FPSMonitor" then
        return
    end

    if key == "Graphics" or key == "FPSStability"
        or key == "FPSBoost" or key == "FPSMode" then
        updateQuality()
    end

    refreshVisuals()
end

local function restoreEverything()
    for key in pairs(state) do
        state[key] = false
    end
    restoreVisuals()
end

-- UI helpers
local function addCorner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = object
end

local function addStroke(object, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Parent = object
end

local function makeLabel(parent, text, size, position, fontSize, color)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color or WHITE
    label.TextSize = fontSize
    label.Font = Enum.Font.GothamBold
    label.Parent = parent
    return label
end

local function makeButton(parent, text, size, position)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = PANEL
    button.Text = text
    button.TextColor3 = WHITE
    button.TextSize = 13
    button.Font = Enum.Font.GothamBold
    button.Parent = parent
    addCorner(button, 9)
    addStroke(button, BLUE, 1.3)
    return button
end

local main = Instance.new("Frame")
main.Name = "MainPanel"
main.Size = UDim2.fromOffset(340, 465)
main.Position = UDim2.new(0.5, -170, 0.5, -232)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.Parent = gui
addCorner(main, 17)
addStroke(main, BLUE, 2)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 72)
header.BackgroundTransparency = 1
header.Parent = main

local title = makeLabel(header, "B FPS OPTIMIZER",
    UDim2.new(1, -95, 0, 32), UDim2.fromOffset(12, 10), 21, BLUE)
title.Active = true
makeLabel(header, "BY VŨ GIA BẢO",
    UDim2.new(1, -20, 0, 20), UDim2.fromOffset(12, 42), 11, GREY)

local minimize = makeButton(header, "—", UDim2.fromOffset(34, 34),
    UDim2.new(1, -78, 0, 12))
local close = makeButton(header, "×", UDim2.fromOffset(34, 34),
    UDim2.new(1, -39, 0, 12))

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -18, 1, -145)
scroll.Position = UDim2.fromOffset(9, 75)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = BLUE
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local toggleRefresh = {}

local function addToggle(name, description, key)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -4, 0, 51)
    row.BackgroundColor3 = PANEL
    row.BorderSizePixel = 0
    row.Parent = scroll
    addCorner(row, 8)

    makeLabel(row, name, UDim2.new(1, -82, 0, 24),
        UDim2.fromOffset(10, 2), 13, WHITE)
    local desc = makeLabel(row, description, UDim2.new(1, -82, 0, 18),
        UDim2.fromOffset(10, 27), 10, GREY)
    desc.Font = Enum.Font.Gotham

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.fromOffset(50, 25)
    toggle.Position = UDim2.new(1, -62, 0.5, -12)
    toggle.Text = ""
    toggle.BackgroundColor3 = Color3.fromRGB(50, 60, 80)
    toggle.Parent = row
    addCorner(toggle, 18)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(19, 19)
    dot.Position = UDim2.fromOffset(3, 3)
    dot.BackgroundColor3 = WHITE
    dot.Parent = toggle
    addCorner(dot, 15)

    local function refresh()
        if state[key] then
            toggle.BackgroundColor3 = BLUE
            dot.Position = UDim2.new(1, -22, 0, 3)
        else
            toggle.BackgroundColor3 = Color3.fromRGB(50, 60, 80)
            dot.Position = UDim2.fromOffset(3, 3)
        end
    end

    toggle.MouseButton1Click:Connect(function()
        setOption(key, not state[key])
        refresh()
    end)
    toggleRefresh[key] = refresh
    refresh()
end

-- Original six toggles
addToggle("Graphics Optimization", "Giảm chất lượng đồ họa", "Graphics")
addToggle("Shadow Optimization", "Tắt bóng đổ", "Shadows")
addToggle("Particle Optimization", "Tắt hiệu ứng hạt", "Particles")
addToggle("Texture Optimization", "Giảm chi tiết vật liệu", "Texture")
addToggle("Weather Effects", "Tắt hiệu ứng hậu kỳ", "Weather")
addToggle("FPS Stability", "Ưu tiên chất lượng đồ họa thấp", "FPSStability")

-- Three requested additions + FPS display switch
addToggle("FPS BOOST", "Giảm tải đồ họa phía máy", "FPSBoost")
addToggle("ANTI-LAG", "Giảm hiệu ứng hạt và hậu kỳ", "AntiLag")
addToggle("FPS MODE", "Chế độ đồ họa thấp", "FPSMode")
addToggle("FPS MONITOR", "Đo FPS nổi ngoài menu", "FPSMonitor")

local footer = Instance.new("Frame")
footer.Size = UDim2.new(1, -16, 0, 38)
footer.Position = UDim2.new(0, 8, 1, -51)
footer.BackgroundTransparency = 1
footer.Parent = main

local restoreButton = makeButton(footer, "Khôi phục",
    UDim2.new(0.33, -3, 1, 0), UDim2.new(0, 0, 0, 0))
local cleanButton = makeButton(footer, "Làm mới",
    UDim2.new(0.33, -3, 1, 0), UDim2.new(0.335, 0, 0, 0))
local settingsButton = makeButton(footer, "Cài đặt",
    UDim2.new(0.33, -3, 1, 0), UDim2.new(0.67, 0, 0, 0))

local status = makeLabel(main, "B FPS  •  READY",
    UDim2.new(1, 0, 0, 12), UDim2.new(0, 0, 1, -12), 9, BLUE)

-- Floating FPS counter, independent of menu visibility
local fpsWidget = Instance.new("Frame")
fpsWidget.Name = "FloatingFPS"
fpsWidget.Size = UDim2.fromOffset(86, 28)
fpsWidget.Position = UDim2.new(0, 10, 0, 105)
fpsWidget.BackgroundColor3 = DARK
fpsWidget.BackgroundTransparency = 0.12
fpsWidget.Visible = false
fpsWidget.Parent = gui
addCorner(fpsWidget, 8)
addStroke(fpsWidget, BLUE, 1.4)

local fpsLabel = makeLabel(fpsWidget, "FPS  --",
    UDim2.new(1, 0, 1, 0), UDim2.fromOffset(0, 0), 13,
    Color3.fromRGB(0, 255, 150))

local frameCount, elapsed = 0, 0
local fpsConnection = RunService.RenderStepped:Connect(function(dt)
    fpsWidget.Visible = state.FPSMonitor
    if not state.FPSMonitor then
        frameCount, elapsed = 0, 0
        return
    end

    frameCount += 1
    elapsed += dt
    if elapsed >= 0.5 then
        local fps = math.floor(frameCount / elapsed + 0.5)
        fpsLabel.Text = "FPS  " .. tostring(fps)
        if fps >= 50 then
            fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
        elseif fps >= 30 then
            fpsLabel.TextColor3 = Color3.fromRGB(255, 210, 50)
        else
            fpsLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
        end
        frameCount, elapsed = 0, 0
    end
end)

-- Circular B logo
local logo = Instance.new("TextButton")
logo.Name = "B_Cyber_Logo"
logo.Size = UDim2.fromOffset(74, 74)
logo.Position = UDim2.new(0, 22, 0.5, -37)
logo.BackgroundColor3 = Color3.fromRGB(3, 12, 30)
logo.Text = ""
logo.Parent = gui
addCorner(logo, 50)
addStroke(logo, BLUE, 3)

local inner = Instance.new("Frame")
inner.Active = false
inner.Size = UDim2.new(1, -10, 1, -10)
inner.Position = UDim2.fromOffset(5, 5)
inner.BackgroundColor3 = Color3.fromRGB(10, 28, 60)
inner.Parent = logo
addCorner(inner, 50)
addStroke(inner, Color3.fromRGB(20, 100, 220), 1.3)

local crown = makeLabel(inner, "♛", UDim2.new(1, 0, 0, 20),
    UDim2.fromOffset(0, 3), 17, BLUE)
crown.Active = false
local bLetter = makeLabel(inner, "B", UDim2.new(1, 0, 0, 42),
    UDim2.fromOffset(0, 20), 36, WHITE)
bLetter.Active = false

-- Settings panel
local settingsPanel = Instance.new("Frame")
settingsPanel.Size = UDim2.fromOffset(230, 130)
settingsPanel.Position = UDim2.new(0.5, -115, 0.5, -65)
settingsPanel.BackgroundColor3 = DARK
settingsPanel.Visible = false
settingsPanel.Parent = gui
addCorner(settingsPanel, 12)
addStroke(settingsPanel, BLUE, 2)
makeLabel(settingsPanel, "B CYBER SETTINGS",
    UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 5), 15, BLUE)
local resetPosition = makeButton(settingsPanel, "Đặt lại vị trí",
    UDim2.new(1, -20, 0, 34), UDim2.fromOffset(10, 43))
local closeSettings = makeButton(settingsPanel, "Đóng",
    UDim2.new(1, -20, 0, 30), UDim2.fromOffset(10, 85))

settingsButton.MouseButton1Click:Connect(function()
    settingsPanel.Visible = not settingsPanel.Visible
end)
closeSettings.MouseButton1Click:Connect(function()
    settingsPanel.Visible = false
end)

restoreButton.MouseButton1Click:Connect(function()
    restoreEverything()
    for _, refresh in pairs(toggleRefresh) do refresh() end
    fpsWidget.Visible = false
    status.Text = "ĐÃ KHÔI PHỤC"
end)

cleanButton.MouseButton1Click:Connect(function()
    refreshVisuals()
    status.Text = "ĐÃ ÁP DỤNG LẠI CẤU HÌNH"
end)

-- Touch + mouse dragging
local function makeDraggable(object, handle, clickAction)
    local dragging = false
    local moved = false
    local startInputPosition
    local startObjectPosition
    local activeInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            activeInput = input
            startInputPosition = input.Position
            startObjectPosition = object.Position
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            activeInput = input
        end
    end)

    local moveConnection = UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - startInputPosition
            if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then
                moved = true
            end
            object.Position = UDim2.new(
                startObjectPosition.X.Scale,
                startObjectPosition.X.Offset + delta.X,
                startObjectPosition.Y.Scale,
                startObjectPosition.Y.Offset + delta.Y
            )
        end
    end)

    local endConnection = UIS.InputEnded:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1
        ) then
            dragging = false
            if not moved and clickAction then clickAction() end
        end
    end)

    return moveConnection, endConnection
end

local dragConnections = {}
local c1, c2 = makeDraggable(main, title)
table.insert(dragConnections, c1)
table.insert(dragConnections, c2)

local l1, l2 = makeDraggable(logo, logo, function()
    main.Visible = not main.Visible
end)
table.insert(dragConnections, l1)
table.insert(dragConnections, l2)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    logo.Visible = true
end)

close.MouseButton1Click:Connect(function()
    restoreEverything()
    if fpsConnection then fpsConnection:Disconnect() end
    for _, connection in ipairs(dragConnections) do
        if connection then connection:Disconnect() end
    end
    gui:Destroy()
end)

resetPosition.MouseButton1Click:Connect(function()
    main.Position = UDim2.new(0.5, -170, 0.5, -232)
    logo.Position = UDim2.new(0, 22, 0.5, -37)
    fpsWidget.Position = UDim2.new(0, 10, 0, 105)
    settingsPanel.Position = UDim2.new(0.5, -115, 0.5, -65)
    status.Text = "ĐÃ ĐẶT LẠI VỊ TRÍ"
end)

print("B FPS OPTIMIZER | READY | BY VU GIA BAO")
