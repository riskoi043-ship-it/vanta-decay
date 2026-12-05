-- Modules/Config.lua
local Config = {
    Combat = {
        Aimbot = false,
        TargetPart = "Head", 
        FOV = 150,
        Smoothness = 0.25,
        HitChance = 100,
        MagicBullets = false,
        AutoShoot = false,
        NoRecoil = false,
        HitboxExpander = false,
        SilentAim = false
    },
    Visuals = {
        ESP = false,
        BoxESP = false,
        NameESP = false,
        HealthESP = false,
        DistanceESP = false,
        Tracers = false,
        Loot = false,
        Fullbright = false,
        MaxDistance = 1000
    },
    Movement = {
        Speed = false,
        SpeedValue = 50,
        JumpPower = false,
        JumpValue = 100,
        Fly = false,
        FlySpeed = 60,
        Noclip = false,
        Phase = false
    },
    World = {
        WinterVibe = false,
        Fog = false,
        FogDistance = 1000,
        TimeOfDay = 14
    },
    Colors = {
        Bg = Color3.fromRGB(10, 10, 12),
        Panel = Color3.fromRGB(16, 16, 20),
        Accent = Color3.fromRGB(200, 0, 0),
        Text = Color3.fromRGB(240, 240, 240),
        DimText = Color3.fromRGB(150, 150, 150),
        Enemy = Color3.fromRGB(255, 50, 50),
        LootColor = Color3.fromRGB(0, 255, 100)
    }
}

return Config
