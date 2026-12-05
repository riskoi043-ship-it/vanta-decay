-- Modules/UI.lua
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local UI = {}
local Theme = {
    Bg = Color3.fromRGB(10, 10, 12),
    Panel = Color3.fromRGB(16, 16, 20),
    Accent = Color3.fromRGB(200, 0, 0),
    Text = Color3.fromRGB(240, 240, 240),
    DimText = Color3.fromRGB(150, 150, 150)
}

function UI.Init(Config)
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "DampVantaUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = CoreGui

    -- WATERMARK
    local Watermark = Instance.new("TextLabel", ScreenGui)
    Watermark.Size = UDim2.new(0, 250, 0, 25)
    Watermark.Position = UDim2.new(0, 15, 0, 15)
    Watermark.BackgroundColor3 = Theme.Panel
    Watermark.BackgroundTransparency = 0.5
    Watermark.Text = "  DAMP VANTA V1 | FPS: 60"
    Watermark.TextColor3 = Theme.Accent
    Watermark.Font = Enum.Font.GothamBold
    Watermark.TextSize = 12
    Watermark.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", Watermark).CornerRadius = UDim.new(0, 4)
    Instance.new("UIStroke", Watermark).Color = Theme.Accent

    RunService.RenderStepped:Connect(function()
        local fps = math.floor(1 / RunService.RenderStepped:Wait())
        Watermark.Text = "  DAMP VANTA V1 | FPS: " .. fps
    end)

    -- ГЛАВНОЕ ОКНО
    local Main = Instance.new("Frame", ScreenGui)
    Main.Size = UDim2.new(0, 520, 0, 360)
    Main.Position = UDim2.new(0.5, -260, 0.5, -180)
    Main.BackgroundColor3 = Theme.Bg
    Main.BorderSizePixel = 0
    Main.Visible = false
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 6)
    local MainStroke = Instance.new("UIStroke", Main)
    MainStroke.Color = Theme.Accent
    MainStroke.Thickness = 1.5

    -- Кнопка открытия
    local ToggleBtn = Instance.new("TextButton", ScreenGui)
    ToggleBtn.Size = UDim2.new(0, 40, 0, 40)
    ToggleBtn.Position = UDim2.new(0, 15, 0, 50)
    ToggleBtn.BackgroundColor3 = Theme.Panel
    ToggleBtn.Text = "V"
    ToggleBtn.TextColor3 = Theme.Accent
    ToggleBtn.Font = Enum.Font.GothamBlack
    ToggleBtn.TextSize = 18
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)
    Instance.new("UIStroke", ToggleBtn).Color = Theme.Accent
    ToggleBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

    -- ТОПБАР
    local TopBar = Instance.new("Frame", Main)
    TopBar.Size = UDim2.new(1, 0, 0, 35)
    TopBar.BackgroundColor3 = Theme.Panel
    Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 6)

    local Title = Instance.new("TextLabel", TopBar)
    Title.Size = UDim2.new(1, 0, 1, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "DAMP VANTA | DECAY"
    Title.TextColor3 = Theme.Accent
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 14

    -- DRAG
    local dragging, dragInput, dragStart, startPos
    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = Main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)

    -- БОКОВАЯ ПАНЕЛЬ
    local TabBar = Instance.new("Frame", Main)
    TabBar.Size = UDim2.new(0, 130, 1, -35)
    TabBar.Position = UDim2.new(0, 0, 0, 35)
    TabBar.BackgroundColor3 = Theme.Panel
    TabBar.BorderSizePixel = 0

    local Content = Instance.new("Frame", Main)
    Content.Size = UDim2.new(1, -130, 1, -35)
    Content.Position = UDim2.new(0, 130, 0, 35)
    Content.BackgroundTransparency = 1

    local Tabs = {}
    local UI_API = {}

    function UI_API.AddTab(name)
        local btn = Instance.new("TextButton", TabBar)
        btn.Size = UDim2.new(1, 0, 0, 35)
        btn.BackgroundTransparency = 1
        btn.Text = name
        btn.TextColor3 = Theme.DimText
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 12
        
        local frame = Instance.new("ScrollingFrame", Content)
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundTransparency = 1
        frame.ScrollBarThickness = 2
        frame.Visible = false
        frame.CanvasSize = UDim2.new(0, 0, 0, 0)
        frame.AutomaticCanvasSize = Enum.AutomaticSize.Y

        btn.MouseButton1Click:Connect(function()
            for _, t in pairs(Tabs) do
                t.Frame.Visible = false
                t.Btn.TextColor3 = Theme.DimText
            end
            frame.Visible = true
            btn.TextColor3 = Theme.Accent
        end)
        
        table.insert(Tabs, {Btn = btn, Frame = frame})
        if #Tabs == 1 then
            frame.Visible = true
            btn.TextColor3 = Theme.Accent
        end
        return {Frame = frame, Y = 10}
    end

    function UI_API.AddSection(tab, text)
        local lbl = Instance.new("TextLabel", tab.Frame)
        lbl.Size = UDim2.new(1, -20, 0, 25)
        lbl.Position = UDim2.new(0, 10, 0, tab.Y)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = Theme.Accent
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        tab.Y = tab.Y + 30
    end

    function UI_API.AddToggle(tab, text, keyTable, key)
        local btn = Instance.new("TextButton", tab.Frame)
        btn.Size = UDim2.new(1, -20, 0, 30)
        btn.Position = UDim2.new(0, 10, 0, tab.Y)
        btn.BackgroundColor3 = Theme.Panel
        btn.Text = ""
        btn.AutoButtonColor = false
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

        local lbl = Instance.new("TextLabel", btn)
        lbl.Size = UDim2.new(1, -50, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = Theme.Text
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        local switch = Instance.new("Frame", btn)
        switch.Size = UDim2.new(0, 30, 0, 16)
        switch.Position = UDim2.new(1, -40, 0.5, -8)
        switch.BackgroundColor3 = keyTable[key] and Theme.Accent or Theme.Bg
        Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

        local dot = Instance.new("Frame", switch)
        dot.Size = UDim2.new(0, 12, 0, 12)
        dot.Position = keyTable[key] and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
        dot.BackgroundColor3 = Theme.Text
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        btn.MouseButton1Click:Connect(function()
            keyTable[key] = not keyTable[key]
            TweenService:Create(switch, TweenInfo.new(0.2), {BackgroundColor3 = keyTable[key] and Theme.Accent or Theme.Bg}):Play()
            TweenService:Create(dot, TweenInfo.new(0.2), {Position = keyTable[key] and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)}):Play()
        end)
        tab.Y = tab.Y + 35
    end

    function UI_API.AddSlider(tab, text, min, max, default, keyTable, key)
        local frame = Instance.new("Frame", tab.Frame)
        frame.Size = UDim2.new(1, -20, 0, 45)
        frame.Position = UDim2.new(0, 10, 0, tab.Y)
        frame.BackgroundColor3 = Theme.Panel
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 4)

        local lbl = Instance.new("TextLabel", frame)
        lbl.Size = UDim2.new(1, -20, 0, 20)
        lbl.Position = UDim2.new(0, 10, 0, 5)
        lbl.BackgroundTransparency = 1
        lbl.Text = text .. ": " .. default
        lbl.TextColor3 = Theme.Text
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        local bar = Instance.new("Frame", frame)
        bar.Size = UDim2.new(1, -20, 0, 4)
        bar.Position = UDim2.new(0, 10, 0, 30)
        bar.BackgroundColor3 = Theme.Bg
        bar.BorderSizePixel = 0

        local fill = Instance.new("Frame", bar)
        fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
        fill.BackgroundColor3 = Theme.Accent

        local sliding = false
        bar.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sliding = true end end)
        UserInputService.InputChanged:Connect(function(input)
            if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local pos = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                local val = math.floor(min + (max - min) * pos)
                fill.Size = UDim2.new(pos, 0, 1, 0)
                lbl.Text = text .. ": " .. val
                keyTable[key] = val
            end
        end)
        UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then sliding = false end end)
        tab.Y = tab.Y + 50
    end

    return UI_API
end

return UI
