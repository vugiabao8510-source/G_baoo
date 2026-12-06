--====================================================
-- B FPS OPTIMIZER - BY VU GIA BAO
-- MOBILE EDITION | BLACK & NEON BLUE
-- Client-side visual optimization + floating FPS monitor
--====================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

pcall(function()
    local old = CoreGui:FindFirstChild("B_FPS_VUGIABAO")
    if old then old:Destroy() end
end)
pcall(function()
    local old = Player:WaitForChild("PlayerGui"):FindFirstChild("B_FPS_VUGIABAO")
    if old then old:Destroy() end
end)

local GUI = Instance.new("ScreenGui")
GUI.Name = "B_FPS_VUGIABAO"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 999
local parentOK = pcall(function() GUI.Parent = CoreGui end)
if not parentOK then GUI.Parent = Player:WaitForChild("PlayerGui") end

local BLUE = Color3.fromRGB(0, 170, 255)
local DARK = Color3.fromRGB(5, 10, 22)
local PANEL = Color3.fromRGB(12, 22, 39)
local WHITE = Color3.fromRGB(245, 250, 255)
local GREY = Color3.fromRGB(145, 165, 190)

local states = {
    Graphics = false, Shadows = false, Particles = false,
    Texture = false, Weather = false, FPS = false,
    FPSBoost = false, AntiLag = false, FPSMode = false,
    FPSMonitor = false
}

-- Save original values per optimization key so toggles can be reversed.
local saved = {}
local connections = {}
local originalQuality = nil
local FpsWidget = nil
local toggleRefreshers = {}

local function saveValue(key, obj, property)
    saved[key] = saved[key] or {}
    saved[key][obj] = saved[key][obj] or {}
    if saved[key][obj][property] == nil then
        local ok, value = pcall(function() return obj[property] end)
        if ok then saved[key][obj][property] = value end
    end
end

local function changeValue(key, obj, property, value)
    saveValue(key, obj, property)
    pcall(function() obj[property] = value end)
end

local function restoreKey(key)
    if saved[key] then
        for obj, props in pairs(saved[key]) do
            if obj then
                for property, value in pairs(props) do
                    pcall(function() obj[property] = value end)
                end
            end
        end
        saved[key] = nil
    end
end

local function setLowQuality(key, enabled)
    if enabled then
        if originalQuality == nil then
            pcall(function() originalQuality = settings().Rendering.QualityLevel end)
        end
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    elseif originalQuality ~= nil then
        -- Restore quality only when no other low-quality mode remains active.
        if not states.Graphics and not states.FPS and not states.FPSBoost and not states.FPSMode then
            pcall(function() settings().Rendering.QualityLevel = originalQuality end)
            originalQuality = nil
        end
    end
end

local function optimizeObject(obj, key)
    if key == "Shadows" and obj:IsA("BasePart") then
        changeValue(key, obj, "CastShadow", false)
    end
    if key == "Particles" and
        (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")) then
        changeValue(key, obj, "Enabled", false)
    end
    if key == "Texture" and obj:IsA("BasePart") then
        changeValue(key, obj, "Material", Enum.Material.SmoothPlastic)
    end
    if (key == "Weather" or key == "AntiLag") and obj:IsA("PostEffect") then
        changeValue(key, obj, "Enabled", false)
    end
end

local function applyWorld(key)
    for _, obj in ipairs(Workspace:GetDescendants()) do optimizeObject(obj, key) end
    for _, obj in ipairs(Lighting:GetDescendants()) do optimizeObject(obj, key) end
    if connections[key] then connections[key]:Disconnect() end
    connections[key] = Workspace.DescendantAdded:Connect(function(obj)
        if states[key] then optimizeObject(obj, key) end
    end)
end

local function applyOption(key)
    if key == "Graphics" or key == "FPS" or key == "FPSBoost" or key == "FPSMode" then
        setLowQuality(key, true)
    end
    if key == "Shadows" then
        changeValue(key, Lighting, "GlobalShadows", false)
        applyWorld(key)
    elseif key == "Particles" or key == "Texture" or key == "Weather" or key == "AntiLag" or key == "FPSMode" then
        applyWorld(key)
    end
    if key == "AntiLag" then
        -- Also disable common post-processing effects and particle systems.
        applyWorld("AntiLag")
    end
end

local function setOption(key, enabled)
    states[key] = enabled
    if enabled then
        applyOption(key)
    else
        if connections[key] then connections[key]:Disconnect(); connections[key] = nil end
        restoreKey(key)
        if key == "Shadows" then
            -- GlobalShadows is stored under this key along with world properties.
        end
        if key == "Graphics" or key == "FPS" or key == "FPSBoost" or key == "FPSMode" then
            setLowQuality(key, false)
        end
    end
end

local function restoreAll()
    for key in pairs(states) do
        if states[key] then setOption(key, false) end
    end
    for key in pairs(saved) do restoreKey(key) end
    if originalQuality ~= nil then
        pcall(function() settings().Rendering.QualityLevel = originalQuality end)
        originalQuality = nil
    end
end

--====================================================
-- UI HELPERS
--====================================================
local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Parent = obj
end

local function label(parent, text, size, position, fontSize, color)
    local t = Instance.new("TextLabel")
    t.Size = size
    t.Position = position
    t.BackgroundTransparency = 1
    t.Text = text
    t.TextColor3 = color or WHITE
    t.TextSize = fontSize
    t.Font = Enum.Font.GothamBold
    t.Parent = parent
    return t
end

local function button(parent, text, size, position)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = PANEL
    b.Text = text
    b.TextColor3 = WHITE
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.Parent = parent
    corner(b, 10)
    stroke(b, BLUE, 1.5)
    return b
end

--====================================================
-- MAIN PANEL
--====================================================
local Main = Instance.new("Frame")
Main.Name = "MainPanel"
Main.Size = UDim2.fromOffset(350, 465)
Main.Position = UDim2.new(0.5, -175, 0.5, -232)
Main.BackgroundColor3 = DARK
Main.BorderSizePixel = 0
Main.Parent = GUI
corner(Main, 18)
stroke(Main, BLUE, 2)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 75)
Header.BackgroundTransparency = 1
Header.Parent = Main
local Title = label(Header, "B FPS OPTIMIZER", UDim2.new(1, -90, 0, 35), UDim2.fromOffset(12, 15), 23, BLUE)
local Brand = label(Header, "BY VŨ GIA BẢO", UDim2.new(1, -20, 0, 20), UDim2.fromOffset(12, 48), 12, GREY)

local Minimize = button(Header, "—", UDim2.fromOffset(37, 37), UDim2.new(1, -83, 0, 12))
local Close = button(Header, "×", UDim2.fromOffset(37, 37), UDim2.new(1, -42, 0, 12))

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 1, -150)
Scroll.Position = UDim2.fromOffset(10, 78)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 3
Scroll.ScrollBarImageColor3 = BLUE
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.Parent = Main
local List = Instance.new("UIListLayout")
List.Padding = UDim.new(0, 6)
List.SortOrder = Enum.SortOrder.LayoutOrder
List.Parent = Scroll

local function addToggle(title, description, key)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -5, 0, 53)
    Row.BackgroundColor3 = PANEL
    Row.BorderSizePixel = 0
    Row.Parent = Scroll
    corner(Row, 9)
    local titleLabel = label(Row, title, UDim2.new(1, -90, 0, 25), UDim2.fromOffset(12, 3), 14, WHITE)
    local desc = label(Row, description, UDim2.new(1, -90, 0, 20), UDim2.fromOffset(12, 28), 11, GREY)
    desc.Font = Enum.Font.Gotham
    local Toggle = Instance.new("TextButton")
    Toggle.Size = UDim2.fromOffset(54, 27)
    Toggle.Position = UDim2.new(1, -67, 0.5, -13)
    Toggle.Text = ""
    Toggle.BackgroundColor3 = Color3.fromRGB(50, 60, 80)
    Toggle.Parent = Row
    corner(Toggle, 20)
    local Dot = Instance.new("Frame")
    Dot.Size = UDim2.fromOffset(21, 21)
    Dot.Position = UDim2.fromOffset(3, 3)
    Dot.BackgroundColor3 = WHITE
    Dot.Parent = Toggle
    corner(Dot, 20)
    local function refresh()
        if states[key] then
            Toggle.BackgroundColor3 = BLUE
            Dot.Position = UDim2.new(1, -24, 0, 3)
        else
            Toggle.BackgroundColor3 = Color3.fromRGB(50, 60, 80)
            Dot.Position = UDim2.fromOffset(3, 3)
        end
    end
    Toggle.MouseButton1Click:Connect(function()
        setOption(key, not states[key])
        refresh()
    end)
    toggleRefreshers[key] = refresh
    refresh()
end

-- Original six toggles retained.
addToggle("Graphics Optimization", "Giảm chất lượng đồ họa", "Graphics")
addToggle("Shadow Optimization", "Tắt bóng đổ", "Shadows")
addToggle("Particle Optimization", "Giảm hiệu ứng hạt", "Particles")
addToggle("Texture Optimization", "Giảm chất lượng vật liệu", "Texture")
addToggle("Weather Effects", "Tắt hiệu ứng hậu kỳ", "Weather")
addToggle("FPS Stability", "Ưu tiên đồ họa thấp", "FPS")

-- Three requested additions.
addToggle("FPS BOOST", "Giảm tải đồ họa phía máy", "FPSBoost")
addToggle("ANTI-LAG", "Giảm hiệu ứng hạt và hậu kỳ", "AntiLag")
addToggle("FPS MODE", "Chế độ đồ họa thấp", "FPSMode")
addToggle("FPS MONITOR", "Đo FPS nổi bên ngoài menu", "FPSMonitor")

--====================================================
-- FOOTER BUTTONS + STATUS
--====================================================
local Footer = Instance.new("Frame")
Footer.Size = UDim2.new(1, -16, 0, 42)
Footer.Position = UDim2.new(0, 8, 1, -55)
Footer.BackgroundTransparency = 1
Footer.Parent = Main
local Restore = button(Footer, "↶  Khôi phục", UDim2.new(0.32, -3, 1, 0), UDim2.new(0, 0, 0, 0))
local Clean = button(Footer, "✦  Dọn Game", UDim2.new(0.32, -3, 1, 0), UDim2.new(0.34, 0, 0, 0))
local Advanced = button(Footer, "⚙  Cài đặt", UDim2.new(0.32, -3, 1, 0), UDim2.new(0.68, 0, 0, 0))
local Status = label(Main, "B FPS  •  READY", UDim2.new(1, 0, 0, 13), UDim2.new(0, 0, 1, -13), 9, BLUE)

local AdvancedPanel = Instance.new("Frame")
AdvancedPanel.Size = UDim2.fromOffset(250, 190)
AdvancedPanel.Position = UDim2.new(0.5, -125, 0.5, -95)
AdvancedPanel.BackgroundColor3 = DARK
AdvancedPanel.Visible = false
AdvancedPanel.ZIndex = 10
AdvancedPanel.Parent = GUI
corner(AdvancedPanel, 14)
stroke(AdvancedPanel, BLUE, 2)
label(AdvancedPanel, "B CYBER SETTINGS", UDim2.new(1, 0, 0, 38), UDim2.fromOffset(0, 5), 17, BLUE).ZIndex = 11
local ResetPosition = button(AdvancedPanel, "Đặt lại vị trí menu", UDim2.new(1, -24, 0, 37), UDim2.fromOffset(12, 53))
ResetPosition.ZIndex = 11
local LogoInfo = label(AdvancedPanel, "Logo B có thể kéo độc lập", UDim2.new(1, -20, 0, 25), UDim2.fromOffset(10, 98), 11, GREY)
LogoInfo.ZIndex = 11
local AdvancedClose = button(AdvancedPanel, "ĐÓNG", UDim2.new(1, -24, 0, 35), UDim2.fromOffset(12, 140))
AdvancedClose.ZIndex = 11
Advanced.MouseButton1Click:Connect(function() AdvancedPanel.Visible = not AdvancedPanel.Visible end)
AdvancedClose.MouseButton1Click:Connect(function() AdvancedPanel.Visible = false end)

Restore.MouseButton1Click:Connect(function()
    restoreAll()
    for key, refresh in pairs(toggleRefreshers) do refresh() end
    if FpsWidget then FpsWidget.Visible = false end
    Status.Text = "ĐÃ KHÔI PHỤC"
end)

Clean.MouseButton1Click:Connect(function()
    for key, enabled in pairs(states) do
        if enabled and key ~= "FPSMonitor" then applyOption(key) end
    end
    Status.Text = "ĐÃ LÀM MỚI TỐI ƯU"
end)

--====================================================
-- SMALL FLOATING FPS DISPLAY (outside the menu)
--====================================================
FpsWidget = Instance.new("Frame")
FpsWidget.Name = "FloatingFPS"
FpsWidget.Size = UDim2.fromOffset(88, 28)
FpsWidget.Position = UDim2.new(0, 12, 0, 105)
FpsWidget.BackgroundColor3 = DARK
FpsWidget.BackgroundTransparency = 0.12
FpsWidget.Visible = false
FpsWidget.Parent = GUI
corner(FpsWidget, 9)
stroke(FpsWidget, BLUE, 1.5)
local FpsLabel = label(FpsWidget, "FPS  --", UDim2.new(1, 0, 1, 0), UDim2.fromOffset(0, 0), 13, Color3.fromRGB(0, 255, 150))

local frameCount, elapsed = 0, 0
local fpsConnection
fpsConnection = RunService.RenderStepped:Connect(function(dt)
    if not GUI.Parent then
        if fpsConnection then fpsConnection:Disconnect() end
        return
    end
    FpsWidget.Visible = states.FPSMonitor
    if not states.FPSMonitor then return end
    frameCount = frameCount + 1
    elapsed = elapsed + dt
    if elapsed >= 0.5 then
        local fps = math.floor(frameCount / elapsed + 0.5)
        FpsLabel.Text = "FPS  " .. tostring(fps)
        if fps >= 50 then
            FpsLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
        elseif fps >= 30 then
            FpsLabel.TextColor3 = Color3.fromRGB(255, 210, 50)
        else
            FpsLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
        end
        frameCount, elapsed = 0, 0
    end
end)

--====================================================
-- CIRCULAR B CYBER LOGO
--====================================================
local Logo = Instance.new("TextButton")
Logo.Name = "B_Cyber_Logo"
Logo.Size = UDim2.fromOffset(78, 78)
Logo.Position = UDim2.new(0, 25, 0.5, -39)
Logo.BackgroundColor3 = Color3.fromRGB(3, 12, 30)
Logo.Text = ""
Logo.Parent = GUI
corner(Logo, 50)
stroke(Logo, BLUE, 3)
local Inner = Instance.new("Frame")
Inner.Size = UDim2.new(1, -10, 1, -10)
Inner.Position = UDim2.fromOffset(5, 5)
Inner.BackgroundColor3 = Color3.fromRGB(10, 28, 60)
Inner.Parent = Logo
corner(Inner, 50)
stroke(Inner, Color3.fromRGB(20, 100, 220), 1.5)
local Crown = label(Inner, "♛", UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 4), 18, BLUE)
Crown.ZIndex = 5
local BLetter = label(Inner, "B", UDim2.new(1, 0, 0, 45), UDim2.fromOffset(0, 22), 39, WHITE)
BLetter.ZIndex = 5

--====================================================
-- DRAG SYSTEM
--====================================================
local function makeDraggable(object, handle, onClick)
    local dragging, moved = false, false
    local startPosition, startInput
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = false
            startInput = input.Position
            startPosition = object.Position
        end
    end)
    local changedConn = UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - startInput
            if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then moved = true end
            object.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)
    local endedConn = UIS.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            if not moved and onClick then onClick() end
        end
    end)
    table.insert(connections, changedConn)
    table.insert(connections, endedConn)
end

makeDraggable(Main, Title)
makeDraggable(Logo, Logo, function() Main.Visible = not Main.Visible end)

Minimize.MouseButton1Click:Connect(function() Main.Visible = false; Logo.Visible = true end)
Close.MouseButton1Click:Connect(function()
    restoreAll()
    GUI:Destroy()
    for _, connection in pairs(connections) do
        if connection then pcall(function() connection:Disconnect() end) end
    end
    if fpsConnection then fpsConnection:Disconnect() end
end)
ResetPosition.MouseButton1Click:Connect(function()
    Main.Position = UDim2.new(0.5, -175, 0.5, -232)
    Logo.Position = UDim2.new(0, 25, 0.5, -39)
    AdvancedPanel.Position = UDim2.new(0.5, -125, 0.5, -95)
    FpsWidget.Position = UDim2.new(0, 12, 0, 105)
    Status.Text = "ĐÃ ĐẶT LẠI VỊ TRÍ"
end)

print("B FPS OPTIMIZER | 6 OLD + 3 NEW + FPS MONITOR | BY VU GIA BAO")
