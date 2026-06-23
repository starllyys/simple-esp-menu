local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Settings = {
    ESP = { Enabled = false, Boxes = true, Names = true, Tracers = false },
    Color = Color3.fromRGB(0, 200, 255)
}

local espObjects = {}
local tracerLines = {}

local function clearESP(player)
    if espObjects[player] then
        for _, obj in pairs(espObjects[player]) do
            if obj then obj:Destroy() end
        end
        espObjects[player] = nil
    end
    if tracerLines[player] then
        tracerLines[player]:Destroy()
        tracerLines[player] = nil
    end
end

local function createESP(player)
    clearESP(player)
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end

    local highlight = Instance.new("Highlight")
    highlight.FillColor = Settings.Color
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.FillTransparency = 0.65
    highlight.OutlineTransparency = 0
    highlight.Adornee = char
    highlight.Parent = char

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 120, 0, 25)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = head
    billboard.Parent = head

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 1, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Settings.Color
    nameLabel.TextStrokeTransparency = 0.3
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.Parent = billboard

    espObjects[player] = { highlight, billboard }
end

local function updateTracers()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and Settings.ESP.Tracers and player.Character then
            local head = player.Character:FindFirstChild("Head")
            if head then
                local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                    if onScreen then
                        if not tracerLines[player] then
                            local line = Drawing.new("Line")
                            line.Thickness = 1.5
                            line.Color = Settings.Color
                            line.Transparency = 0.7
                            tracerLines[player] = line
                        end
                        local line = tracerLines[player]
                        local viewportSize = Camera.ViewportSize
                        line.From = Vector2.new(viewportSize.X / 2, viewportSize.Y)
                        line.To = Vector2.new(screenPos.X, screenPos.Y)
                        line.Visible = true
                    else
                        if tracerLines[player] then
                            tracerLines[player].Visible = false
                        end
                    end
                end
            end
        elseif tracerLines[player] then
            tracerLines[player]:Destroy()
            tracerLines[player] = nil
        end
    end
end

local function refreshESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if Settings.ESP.Enabled and player.Character then
                createESP(player)
            else
                clearESP(player)
            end
        end
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if Settings.ESP.Enabled then createESP(player) end
    end)
    player.CharacterRemoving:Connect(function()
        clearESP(player)
    end)
end)

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            if Settings.ESP.Enabled then createESP(player) end
        end)
        player.CharacterRemoving:Connect(function()
            clearESP(player)
        end)
    end
end

RunService.RenderStepped:Connect(function()
    if Settings.ESP.Tracers then
        updateTracers()
    else
        for _, line in pairs(tracerLines) do
            if line then line:Destroy() end
        end
        tracerLines = {}
    end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "MenuGUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 280, 0, 240)
main.Position = UDim2.new(0.5, -140, 0.5, -120)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Settings.Color
stroke.Thickness = 1.5
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
title.BorderSizePixel = 0
title.Text = "simple esp menu"
title.TextColor3 = Settings.Color
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = main

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = title

local container = Instance.new("Frame")
container.Size = UDim2.new(1, -20, 1, -55)
container.Position = UDim2.new(0, 10, 0, 48)
container.BackgroundTransparency = 1
container.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = container

local function makeToggle(text, default, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = container

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 15
    label.Parent = btn

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 40, 0, 20)
    pill.Position = UDim2.new(1, -52, 0.5, -10)
    pill.BackgroundColor3 = default and Settings.Color or Color3.fromRGB(70, 70, 80)
    pill.Parent = btn

    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(1, 0)
    pc.Parent = pill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.Parent = pill

    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        local goal = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        TweenService:Create(knob, TweenInfo.new(0.2), {Position = goal}):Play()
        TweenService:Create(pill, TweenInfo.new(0.2), {
            BackgroundColor3 = state and Settings.Color or Color3.fromRGB(70, 70, 80)
        }):Play()
        callback(state)
    end)
end

makeToggle("ESP", Settings.ESP.Enabled, function(v)
    Settings.ESP.Enabled = v
    refreshESP()
end)

makeToggle("Tracers", Settings.ESP.Tracers, function(v)
    Settings.ESP.Tracers = v
    if not v then
        for _, line in pairs(tracerLines) do
            if line then line:Destroy() end
        end
        tracerLines = {}
    end
end)

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, 0, 0, 25)
info.BackgroundTransparency = 1
info.Text = "Press LEFT CTRL to toggle menu\n made by @starllyyss on discord"
info.TextColor3 = Color3.fromRGB(150, 150, 160)
info.Font = Enum.Font.Gotham
info.TextSize = 12
info.Parent = container

local menuVisible = true

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.LeftControl then
        menuVisible = not menuVisible
        main.Visible = menuVisible
    end
end)
