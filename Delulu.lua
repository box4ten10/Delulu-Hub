-- Delulu Hub Launcher: choose the Wind UI library or the Custom GUI and mother fuckerz this isnt vibecoded 

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local WIND_UI_SCRIPT = "https://pastefy.app/3lnAQkB7/raw"
local CUSTOM_GUI_SCRIPT = "https://pastefy.app/1TeWeErS/raw"

local COLORS = {
    Bg = Color3.fromRGB(6, 5, 16),
    Panel = Color3.fromRGB(14, 12, 28),
    TitleBar = Color3.fromRGB(22, 19, 42),
    Card = Color3.fromRGB(28, 24, 54),
    CardHover = Color3.fromRGB(40, 34, 78),
    Orange = Color3.fromRGB(255, 122, 48),
    Cyan = Color3.fromRGB(0, 226, 232),
    Purple = Color3.fromRGB(160, 96, 255),
    Text = Color3.fromRGB(240, 236, 255),
    Muted = Color3.fromRGB(150, 145, 185),
    Red = Color3.fromRGB(255, 80, 90),
}

local function tween(obj, time, props, style, direction)
    local info = TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function addCorner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
    return c
end

local function addStroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Parent = obj
    return s
end

-- Fades one element in after a delay
local function appear(obj, delay)
    if obj:IsA("UIStroke") then
        local original = obj.Transparency
        obj.Transparency = 1
        task.delay(delay, function()
            if obj.Parent then
                tween(obj, 0.5, { Transparency = original })
            end
        end)
        return
    end

    local bgOriginal = obj.BackgroundTransparency
    obj.BackgroundTransparency = 1
    local textOriginal = nil
    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
        textOriginal = obj.TextTransparency
        obj.TextTransparency = 1
    end
    task.delay(delay, function()
        if not obj.Parent then
            return
        end
        tween(obj, 0.5, { BackgroundTransparency = bgOriginal })
        if textOriginal then
            tween(obj, 0.5, { TextTransparency = textOriginal })
        end
    end)
end

-- Fades an element and its children in with the same delay
local function appearGroup(obj, delay)
    appear(obj, delay)
    for _, child in ipairs(obj:GetChildren()) do
        if child:IsA("GuiObject") or child:IsA("UIStroke") then
            appear(child, delay)
        end
    end
end

local function runScript(url)
    local ok, err = pcall(function()
        loadstring(game:HttpGet(url))()
    end)
    if not ok then
        warn("Delulu Hub could not start: " .. tostring(err))
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "DeluluHubLauncher"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 5000
local parented = pcall(function()
    gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not parented or not gui.Parent then
    gui.Parent = player:WaitForChild("PlayerGui")
end

-- Space background
local space = Instance.new("Frame")
space.Name = "Space"
space.Size = UDim2.fromScale(1, 1)
space.BackgroundColor3 = COLORS.Bg
space.BackgroundTransparency = 1
space.BorderSizePixel = 0
space.Parent = gui
tween(space, 0.8, { BackgroundTransparency = 0.2 })

-- Nebula glows that slowly breathe
local function nebula(color, x, y, size)
    local n = Instance.new("Frame")
    n.Size = UDim2.fromOffset(size, size)
    n.Position = UDim2.fromScale(x, y)
    n.AnchorPoint = Vector2.new(0.5, 0.5)
    n.BackgroundColor3 = color
    n.BackgroundTransparency = 0.92
    n.BorderSizePixel = 0
    n.Parent = space
    addCorner(n, size)
    task.spawn(function()
        while n.Parent do
            tween(n, 6 + math.random() * 3, { BackgroundTransparency = 0.97 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
            tween(n, 6 + math.random() * 3, { BackgroundTransparency = 0.88 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
        end
    end)
end
nebula(COLORS.Purple, 0.15, 0.25, 700)
nebula(COLORS.Cyan, 0.85, 0.7, 600)
nebula(COLORS.Orange, 0.8, 0.15, 500)

-- Twinkling stars
for _ = 1, 140 do
    local star = Instance.new("Frame")
    local size = math.random(1, 3)
    star.Size = UDim2.fromOffset(size, size)
    star.Position = UDim2.fromScale(math.random(), math.random())
    star.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    star.BackgroundTransparency = 1
    star.BorderSizePixel = 0
    star.Parent = space
    addCorner(star, 3)
    task.delay(math.random() * 2, function()
        while star.Parent do
            local duration = 1 + math.random() * 2
            tween(star, duration, { BackgroundTransparency = math.random() * 0.4 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
            tween(star, duration, { BackgroundTransparency = 0.9 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
        end
    end)
end

-- Shooting stars
task.spawn(function()
    while space.Parent do
        task.wait(3 + math.random() * 4)
        local streak = Instance.new("Frame")
        streak.Size = UDim2.fromOffset(140, 2)
        streak.Position = UDim2.fromScale(math.random() * 0.6, math.random() * 0.3)
        streak.Rotation = 25
        streak.BackgroundColor3 = Color3.fromRGB(200, 230, 255)
        streak.BackgroundTransparency = 0.2
        streak.BorderSizePixel = 0
        streak.Parent = space
        local t = tween(streak, 0.9, {
            Position = UDim2.new(streak.Position.X.Scale + 0.35, 0, streak.Position.Y.Scale + 0.25, 0),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        t.Completed:Connect(function()
            streak:Destroy()
        end)
    end
end)

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(620, 440)
panel.Position = UDim2.new(0.5, -310, 0.5, -220)
panel.BackgroundColor3 = COLORS.Panel
panel.BackgroundTransparency = 0.05
panel.BorderSizePixel = 0
panel.ClipsDescendants = true
panel.Parent = gui
addCorner(panel, 18)
addStroke(panel, COLORS.Cyan, 1.5)

local panelScale = Instance.new("UIScale")
panelScale.Scale = 0.8
panelScale.Parent = panel
tween(panelScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- Title bar (drag handle)
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 60)
titleBar.BackgroundColor3 = COLORS.TitleBar
titleBar.BorderSizePixel = 0
titleBar.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 320, 1, 0)
title.Position = UDim2.fromOffset(20, 0)
title.BackgroundTransparency = 1
title.Text = "DELULU HUB"
title.TextColor3 = COLORS.Orange
title.Font = Enum.Font.GothamBlack
title.TextSize = 30
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

local version = Instance.new("TextLabel")
version.Size = UDim2.new(0, 80, 1, 0)
version.Position = UDim2.new(1, -130, 0, 0)
version.BackgroundTransparency = 1
version.Text = "v.1.2"
version.TextColor3 = COLORS.Muted
version.Font = Enum.Font.GothamBold
version.TextSize = 16
version.TextXAlignment = Enum.TextXAlignment.Right
version.Parent = titleBar

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(36, 36)
closeButton.Position = UDim2.new(1, -48, 0.5, -18)
closeButton.BackgroundColor3 = COLORS.Card
closeButton.Text = "X"
closeButton.TextColor3 = COLORS.Text
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 18
closeButton.AutoButtonColor = false
closeButton.BorderSizePixel = 0
closeButton.Parent = titleBar
addCorner(closeButton, 10)

-- Subtitle
local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -40, 0, 28)
subtitle.Position = UDim2.fromOffset(20, 74)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Select the interface you want to load"
subtitle.TextColor3 = COLORS.Muted
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 18
subtitle.Parent = panel

-- Status line
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -40, 0, 24)
status.Position = UDim2.fromOffset(20, 376)
status.BackgroundTransparency = 1
status.Text = "Choose an interface to continue"
status.TextColor3 = COLORS.Muted
status.Font = Enum.Font.Gotham
status.TextSize = 15
status.Parent = panel

-- Footer
local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, 0, 0, 24)
footer.Position = UDim2.new(0, 0, 1, -30)
footer.BackgroundTransparency = 1
footer.Text = "by @Box4ten10 on yt"
footer.TextColor3 = COLORS.Muted
footer.Font = Enum.Font.GothamSemibold
footer.TextSize = 13
footer.Parent = panel

local closing = false

local function closeLauncher(onDone)
    if closing then
        return
    end
    closing = true
    tween(panelScale, 0.35, { Scale = 0.8 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    tween(panel, 0.35, { BackgroundTransparency = 1 })
    local fade = tween(space, 0.45, { BackgroundTransparency = 1 })
    fade.Completed:Connect(function()
        gui:Destroy()
        if onDone then
            onDone()
        end
    end)
end

closeButton.MouseEnter:Connect(function()
    tween(closeButton, 0.2, { BackgroundColor3 = COLORS.Red })
end)
closeButton.MouseLeave:Connect(function()
    tween(closeButton, 0.2, { BackgroundColor3 = COLORS.Card })
end)
closeButton.MouseButton1Click:Connect(function()
    closeLauncher(nil)
end)

local dragging, dragStart, startPos = false, nil, nil

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local function makeCard(y, titleText, descText, accent, url)
    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, -60, 0, 110)
    card.Position = UDim2.new(0, 30, 0, y)
    card.BackgroundColor3 = COLORS.Card
    card.AutoButtonColor = false
    card.Text = ""
    card.BorderSizePixel = 0
    card.Parent = panel
    addCorner(card, 14)
    local stroke = addStroke(card, accent, 1.5)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 6, 1, -28)
    bar.Position = UDim2.fromOffset(14, 14)
    bar.BackgroundColor3 = accent
    bar.BorderSizePixel = 0
    bar.Parent = card
    addCorner(bar, 3)

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, -70, 0, 40)
    heading.Position = UDim2.fromOffset(36, 16)
    heading.BackgroundTransparency = 1
    heading.Text = titleText
    heading.TextColor3 = COLORS.Text
    heading.Font = Enum.Font.GothamBlack
    heading.TextSize = 26
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.Parent = card

    local description = Instance.new("TextLabel")
    description.Size = UDim2.new(1, -70, 0, 40)
    description.Position = UDim2.fromOffset(36, 58)
    description.BackgroundTransparency = 1
    description.Text = descText
    description.TextColor3 = COLORS.Muted
    description.Font = Enum.Font.Gotham
    description.TextSize = 15
    description.TextWrapped = true
    description.TextXAlignment = Enum.TextXAlignment.Left
    description.TextYAlignment = Enum.TextYAlignment.Top
    description.Parent = card

    card.MouseEnter:Connect(function()
        tween(card, 0.25, { BackgroundColor3 = COLORS.CardHover })
        tween(stroke, 0.25, { Thickness = 3 })
    end)
    card.MouseLeave:Connect(function()
        tween(card, 0.25, { BackgroundColor3 = COLORS.Card })
        tween(stroke, 0.25, { Thickness = 1.5 })
    end)

    card.MouseButton1Click:Connect(function()
        if closing then
            return
        end
        tween(card, 0.12, { Size = UDim2.new(1, -70, 0, 104) })
        task.spawn(function()
            for i = 1, 3 do
                status.Text = "Loading " .. titleText .. string.rep(".", i)
                task.wait(0.3)
            end
        end)
        task.delay(1, function()
            closeLauncher(function()
                runScript(url)
            end)
        end)
    end)

    return card
end

local windCard = makeCard(120, "Wind UI Library", "Modern tabs and the full feature set in the WindUI style.", COLORS.Cyan, WIND_UI_SCRIPT)
local customCard = makeCard(248, "Custom GUI", "Just a screen gui that is big and a little bit cool", COLORS.Orange, CUSTOM_GUI_SCRIPT)

appear(title, 0.15)
appear(version, 0.2)
appear(closeButton, 0.25)
appear(subtitle, 0.35)
appearGroup(windCard, 0.45)
appearGroup(customCard, 0.6)
appear(status, 0.75)
appear(footer, 0.85)
