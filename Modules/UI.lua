-- Modules/UI.lua (Simplified Mobile Version)
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local UI = {}

function UI.Init(Config)
    local Colors = Config.Colors
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "DampVantaUI"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = CoreGui

    -- Кнопка открытия меню
    local ToggleBtn = Instance.new("TextButton", ScreenGui)
    ToggleBtn.Size = UDim2.new(0, 45, 0, 45)
    ToggleBtn.Position = UDim2.new(0, 20, 0, 100)
    ToggleBtn.BackgroundColor3 = Colors.Panel
    ToggleBtn.Text = "V"
    ToggleBtn.TextColor3 = Colors.Accent
    ToggleBtn.Font = Enum.Font.GothamBlack
    ToggleBtn.TextSize = 20
    ToggleBtn.BorderSizePixel = 0
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", ToggleBtn).Color = Colors.Accent

    -- Главное окно (Фиксированный размер)
    local Main = Instance.new("Frame", ScreenGui)
    Main.Size = UDim2.new(0, 450, 0, 300)
    Main.Position = UDim2.new(0.5, -225, 0.5, -150)
    Main.BackgroundColor3 = Colors.Bg
    Main.BorderSizePixel = 0
    Main.Visible = false
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 6)
    Instance.new("UIStroke", Main).Color = Colors.Accent

    -- Верхняя панель (Заголовок)
    local TopBar = Instance.new("TextLabel", Main)
    TopBar.Size = UDim2.new(1, 0, 0, 35)
    TopBar.BackgroundColor3 = Colors.Panel
    TopBar.Text = "DAMP VANTA"
    TopBar.TextColor3 = Colors.Accent
    TopBar.Font = Enum.Font.GothamBold
    TopBar.TextSize = 14
    TopBar.BorderSizePixel = 0
    Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 6)

    ToggleBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

    -- Перетаскивание
    local dragging, startPos, dragStart
    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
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

    -- Контейнер для вкладок
    local Content = Instance.new("Frame", Main)
    Content.Size = UDim2.new(1, 0, 1, -35)
    Content.Position = UDim2.new(0, 0, 0, 35)
    Content.BackgroundTransparency = 1

    local Tabs = {}
    local UI_API = {}

    -- Функция создания вкладки
    function UI_API.AddTab(name)
        if #Tabs > 0 then
            -- Если это не первая вкладка, просто добавляем кнопку наверх
            -- (Для упрощения мы просто сваливаем все кнопки в один скролл)
        end
        
        local frame = Instance.new("ScrollingFrame", Content)
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundTransparency = 1
        frame.ScrollBarThickness = 2
        frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
        
        -- Заголовок вкладки
        local header = Instance.new("TextLabel", frame)
        header.Size = UDim2.new(1, 0, 0, 30)
        header.BackgroundColor3 = Colors.Accent
        header.Text = name
        header.TextColor3 = Color3.new(1,1,1)
        header.Font = Enum.Font.GothamBold
        header.TextSize = 14

        return {Frame = frame, Y = 35}
    end

    -- Создание кнопки (Toggle)
    function UI_API.AddToggle(tab, text, keyTable, key)
        local btn = Instance.new("TextButton", tab.Frame)
        btn.Size = UDim2.new(0.9, 0, 0, 30)
        btn.Position = UDim2.new(0.05, 0, 0, tab.Y)
        btn.BackgroundColor3 = Colors.Panel
        btn.Text = text .. ": OFF"
        btn.TextColor3 = Colors.Text
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 12
        
        btn.MouseButton1Click:Connect(function()
            keyTable[key] = not keyTable[key]
            btn.Text = text .. ": " .. (keyTable[key] and "ON" or "OFF")
            btn.TextColor3 = keyTable[key] and Color3.new(0,1,0) or Colors.Text
        end)
        tab.Y = tab.Y + 35
    end

    -- Создание слайдера (Упрощенный, кнопочный)
    function UI_API.AddSlider(tab, text, min, max, default, keyTable, key)
        local frame = Instance.new("Frame", tab.Frame)
        frame.Size = UDim2.new(0.9, 0, 0, 40)
        frame.Position = UDim2.new(0.05, 0, 0, tab.Y)
        frame.BackgroundColor3 = Colors.Panel
        
        local lbl = Instance.new("TextLabel", frame)
        lbl.Size = UDim2.new(1, 0, 0, 20)
        lbl.BackgroundTransparency = 1
        lbl.Text = text .. ": " .. default
        lbl.TextColor3 = Colors.Text
        lbl.TextSize = 12
        
        local minus = Instance.new("TextButton", frame)
        minus.Size = UDim2.new(0.4, 0, 0, 15)
        minus.Position = UDim2.new(0.05, 0, 0.5, 0)
        minus.Text = "-"
        minus.BackgroundColor3 = Colors.Bg
        
        local plus = Instance.new("TextButton", frame)
        plus.Size = UDim2.new(0.4, 0, 0, 15)
        plus.Position = UDim2.new(0.55, 0, 0.5, 0)
        plus.Text = "+"
        plus.BackgroundColor3 = Colors.Bg

        minus.MouseButton1Click:Connect(function() keyTable[key] = math.max(min, keyTable[key] - 10); lbl.Text = text..": "..keyTable[key] end)
        plus.MouseButton1Click:Connect(function() keyTable[key] = math.min(max, keyTable[key] + 10); lbl.Text = text..": "..keyTable[key] end)
        
        tab.Y = tab.Y + 45
    end

    function UI_API.AddSection(tab, text)
        local lbl = Instance.new("TextLabel", tab.Frame)
        lbl.Size = UDim2.new(0.9, 0, 0, 20)
        lbl.Position = UDim2.new(0.05, 0, 0, tab.Y)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.TextColor3 = Colors.Accent
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        tab.Y = tab.Y + 25
    end

    return UI_API
end

return UI
