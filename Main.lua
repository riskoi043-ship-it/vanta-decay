-- Main.lua
local baseUrl = "https://raw.githubusercontent.com/riskoi043-ship-it/vanta-decay/main/Modules/"

-- Загрузка конфига
local Config = loadstring(game:HttpGet(baseUrl .. "Config.lua"))()

-- Загрузка UI
local UI = loadstring(game:HttpGet(baseUrl .. "UI.lua"))()
local Menu = UI.Init(Config)

-- Загрузка модулей
local success, err = pcall(function()
    loadstring(game:HttpGet(baseUrl .. "Combat.lua"))(Config, Menu)
    loadstring(game:HttpGet(baseUrl .. "Visuals.lua"))(Config, Menu)
    loadstring(game:HttpGet(baseUrl .. "Movement.lua"))(Config, Menu)
    loadstring(game:HttpGet(baseUrl .. "World.lua"))(Config, Menu)
end)

if not success then
    print("[DAMP VANTA] Ошибка загрузки модуля: " .. tostring(err))
end
