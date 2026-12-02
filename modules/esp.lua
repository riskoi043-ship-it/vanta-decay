-- Vanta ESP | Decay [Rust]
-- modules/esp.lua

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

local ESP = {}
ESP.Enabled = true
ESP.Color = Color3.fromRGB(255, 50, 50)
ESP.MaxDistance = 300

local highlights = {}

local function removeHighlight(player)
    if highlights[player] then
        highlights[player]:Destroy()
        highlights[player] = nil
    end
end

local function addHighlight(player)
    if player == lp then return end
    
    local function onChar(char)
        removeHighlight(player)
        
        local hl = Instance.new("Highlight")
        hl.Name = "VantaESP"
        hl.FillColor = ESP.Color
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.Adornee = char
        hl.Parent = char
        highlights[player] = hl
    end
    
    if player.Character then onChar(player.Character) end
    player.CharacterAdded:Connect(onChar)
end

for _, p in pairs(Players:GetPlayers()) do
    addHighlight(p)
end
Players.PlayerAdded:Connect(addHighlight)
Players.PlayerRemoving:Connect(removeHighlight)

-- Дистанция + имя над головой
RunService.Heartbeat:Connect(function()
    if not ESP.Enabled then return end
    for _, p in pairs(Players:GetPlayers()) do
        if p == lp then continue end
        local char = p.Character
        if not char then continue end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local lhrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not hrp or not lhrp then continue end
        
        local dist = (hrp.Position - lhrp.Position).Magnitude
        if highlights[p] then
            highlights[p].Enabled = dist <= ESP.MaxDistance
        end
    end
end)

print("[Vanta] ESP loaded")
return ESP
