local CoreGui = game:GetService("CoreGui")

if CoreGui:FindFirstChild("VantaLoader") then CoreGui.VantaLoader:Destroy() end

local ValidKeys = {
    ["VANTA-9A2B-4C1D-8E3F"] = true, ["VANTA-7G5H-1J2K-6L4M"] = true, ["VANTA-3N8P-9Q1R-5S7T"] = true, ["VANTA-2U4V-8W6X-1Y3Z"] = true, ["VANTA-5A7B-3C9D-1E4F"] = true,
    ["VANTA-6G2H-8J1K-4L7M"] = true, ["VANTA-1N5P-9Q3R-2S6T"] = true, ["VANTA-8U2V-4W7X-1Y9Z"] = true, ["VANTA-4A1B-7C3D-9E2F"] = true, ["VANTA-3G6H-1J8K-5L2M"] = true,
    ["VANTA-9N4P-2Q7R-6S1T"] = true, ["VANTA-1U8V-3W5X-9Y4Z"] = true, ["VANTA-7A2B-6C8D-3E1F"] = true, ["VANTA-5G9H-2J4K-7L8M"] = true, ["VANTA-2N1P-5Q9R-4S3T"] = true,
    ["VANTA-8U6V-1W2X-7Y5Z"] = true, ["VANTA-1A3B-9C5D-2E8F"] = true, ["VANTA-6G4H-7J1K-3L9M"] = true, ["VANTA-4N8P-2Q5R-1S7T"] = true, ["VANTA-3U1V-8W9X-4Y6Z"] = true,
    ["VANTA-9A5B-1C7D-8E4F"] = true, ["VANTA-2G8H-3J9K-5L1M"] = true, ["VANTA-7N4P-6Q2R-9S8T"] = true, ["VANTA-1U5V-4W8X-3Y2Z"] = true, ["VANTA-8A7B-2C4D-6E9F"] = true,
    ["VANTA-3G1H-5J7K-8L4M"] = true, ["VANTA-9N6P-1Q3R-7S2T"] = true, ["VANTA-5U4V-9W2X-1Y8Z"] = true, ["VANTA-4A9B-8C1D-3E7F"] = true, ["VANTA-7G3H-2J6K-9L5M"] = true,
    ["VANTA-1N8P-4Q7R-5S2T"] = true, ["VANTA-6U2V-7W9X-8Y1Z"] = true, ["VANTA-2A6B-5C9D-1E3F"] = true, ["VANTA-9G4H-8J2K-7L6M"] = true, ["VANTA-3N1P-5Q8R-2S4T"] = true,
    ["VANTA-8U7V-1W3X-9Y5Z"] = true, ["VANTA-5A1B-3C6D-9E8F"] = true, ["VANTA-1G7H-4J9K-2L5M"] = true, ["VANTA-8N3P-6Q1R-7S9T"] = true, ["VANTA-4U5V-2W8X-6Y1Z"] = true,
    ["VANTA-7A4B-9C2D-5E1F"] = true, ["VANTA-2G9H-1J5K-8L3M"] = true, ["VANTA-5N7P-3Q4R-1S6T"] = true, ["VANTA-9U1V-6W5X-2Y7Z"] = true, ["VANTA-3A8B-7C1D-4E6F"] = true,
    ["VANTA-6G5H-9J3K-1L2M"] = true, ["VANTA-1N4P-8Q6R-3S5T"] = true, ["VANTA-7U8V-2W1X-5Y9Z"] = true, ["VANTA-4A2B-6C3D-8E7F"] = true, ["VANTA-8G1H-5J4K-6L9M"] = true
}

local function IsKeyUsed(key)
    if not isfile or not readfile then return false end
    if not isfile("vanta_keys.txt") then return false end
    for usedKey in string.gmatch(readfile("vanta_keys.txt"), "[^\n]+") do
        if usedKey == key then return true end
    end
    return false
end

local function MarkKeyUsed(key)
    if not writefile then return end
    local content = isfile("vanta_keys.txt") and readfile("vanta_keys.txt") or ""
    writefile("vanta_keys.txt", content .. key .. "\n")
end

-- UI Loader
local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "VantaLoader"; ScreenGui.ResetOnSpawn = false

local KeyFrame = Instance.new("Frame", ScreenGui)
KeyFrame.Size = UDim2.new(0, 300, 0, 150); KeyFrame.Position = UDim2.new(0.5, -150, 0.5, -75)
KeyFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Instance.new("UICorner", KeyFrame).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", KeyFrame).Color = Color3.fromRGB(200, 0, 0)

local Title = Instance.new("TextLabel", KeyFrame)
Title.Size = UDim2.new(1, 0, 0, 40); Title.BackgroundTransparency = 1; Title.Text = "DAMP VANTA | KEY SYSTEM"
Title.TextColor3 = Color3.fromRGB(200, 0, 0); Title.Font = Enum.Font.GothamBold; Title.TextSize = 16

local Input = Instance.new("TextBox", KeyFrame)
Input.Size = UDim2.new(0.8, 0, 0, 35); Input.Position = UDim2.new(0.1, 0, 0.4, 0)
Input.BackgroundColor3 = Color3.fromRGB(25, 25, 25); Input.TextColor3 = Color3.new(1, 1, 1)
Input.PlaceholderText = "Введи ключ (VANTA-...)"; Input.PlaceholderColor3 = Color3.new(0.5, 0.5, 0.5)
Input.Font = Enum.Font.Gotham; Input.TextSize = 12; Instance.new("UICorner", Input).CornerRadius = UDim.new(0, 4)

local SubmitBtn = Instance.new("TextButton", KeyFrame)
SubmitBtn.Size = UDim2.new(0.8, 0, 0, 30); SubmitBtn.Position = UDim2.new(0.1, 0, 0.7, 0)
SubmitBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0); SubmitBtn.Text = "АКТИВИРОВАТЬ"
SubmitBtn.TextColor3 = Color3.new(1, 1, 1); SubmitBtn.Font = Enum.Font.GothamBold; SubmitBtn.TextSize = 12
Instance.new("UICorner", SubmitBtn).CornerRadius = UDim.new(0, 4)

local Status = Instance.new("TextLabel", KeyFrame)
Status.Size = UDim2.new(1, 0, 0, 20); Status.Position = UDim2.new(0, 0, 0.9, 0)
Status.BackgroundTransparency = 1; Status.Text = ""; Status.TextColor3 = Color3.fromRGB(255, 50, 50); Status.TextSize = 10

SubmitBtn.MouseButton1Click:Connect(function()
    local key = Input.Text
    if ValidKeys[key] then
        if IsKeyUsed(key) then
            Status.Text = "Этот ключ уже был использован!"
        else
            Status.Text = "Успешно! Загрузка..."
            Status.TextColor3 = Color3.fromRGB(0, 255, 100)
            MarkKeyUsed(key)
            task.wait(1)
            ScreenGui:Destroy()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/riskoi043-ship-it/vanta-decay/main/Main.lua"))()
        end
    else
        Status.Text = "Неверный ключ. Купи в t.me/GrafScript"
    end
end)
