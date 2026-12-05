-- Modules/World.lua
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

return function(Config, UI)
    local Tab = UI.AddTab("World")
    
    UI.AddSection(Tab, "ATMOSPHERE")
    UI.AddToggle(Tab, "Winter Vibe (Snow)", Config.World, "WinterVibe")
    UI.AddToggle(Tab, "Custom Fog", Config.World, "Fog")
    UI.AddSlider(Tab, "Fog Distance", 100, 2000, Config.World.FogDistance, Config.World, "FogDistance")
    UI.AddSlider(Tab, "Time of Day (0-24)", 0, 24, Config.World.TimeOfDay, Config.World, "TimeOfDay")

    -- Создаем партикл для снега, привязанный к камере (чтобы снег всегда был перед лицом)
    local snowPart = Instance.new("Part")
    snowPart.Size = Vector3.new(100, 100, 100)
    snowPart.Transparency = 1
    snowPart.CanCollide = false
    snowPart.Parent = Camera
    
    local snowEmitter = Instance.new("ParticleEmitter")
    snowEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
    snowEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
    snowEmitter.Size = NumberSequence.new(0.5)
    snowEmitter.Transparency = NumberSequence.new(0.3)
    snowEmitter.Lifetime = NumberRange.new(1, 3)
    snowEmitter.Rate = 100
    snowEmitter.Speed = NumberRange.new(5, 10)
    snowEmitter.SpreadAngle = Vector2.new(360, 360)
    snowEmitter.Rotation = NumberRange.new(0, 360)
    snowEmitter.RotSpeed = NumberRange.new(-50, 50)
    snowEmitter.Shape = Enum.ParticleEmitterShape.Box
    snowEmitter.EmissionDirection = Enum.NormalId.Bottom
    snowEmitter.Enabled = false
    snowEmitter.Parent = snowPart

    -- Логика обновления
    RunService.RenderStepped:Connect(function()
        -- 1. Winter Vibe (Снег)
        snowEmitter.Enabled = Config.World.WinterVibe
        
        if Config.World.WinterVibe then
            Lighting.Ambient = Color3.fromRGB(150, 150, 150)
            Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150)
            Lighting.ClockTime = 14
            Lighting.Brightness = 2
        end

        -- 2. Fog (Туман)
        if Config.World.Fog then
            Lighting.FogEnd = Config.World.FogDistance
            Lighting.FogStart = 0
            if not Config.World.WinterVibe then
                Lighting.FogColor = Color3.fromRGB(100, 100, 100)
            end
        else
            Lighting.FogEnd = 100000
        end

        -- 3. Time of Day
        if not Config.World.WinterVibe then
            Lighting.ClockTime = Config.World.TimeOfDay
        end
    end)
end
