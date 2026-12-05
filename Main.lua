-- Main.lua
local baseUrl = "https://raw.githubusercontent.com/riskoi043-ship-it/vanta-decay/main/Modules/"

local successConfig, Config = pcall(function() return loadstring(game:HttpGet(baseUrl .. "Config.lua"))() end)
if not successConfig then return warn("Config error: " .. tostring(Config)) end

local successUI, UI = pcall(function() return loadstring(game:HttpGet(baseUrl .. "UI.lua"))() end)
if not successUI then return warn("UI error: " .. tostring(UI)) end

local Menu = UI.Init(Config)

local modules = {"Combat.lua", "Visuals.lua", "Movement.lua", "World.lua"}

for _, mod in ipairs(modules) do
    local s, err = pcall(function()
        loadstring(game:HttpGet(baseUrl .. mod))(Config, Menu)
    end)
    if not s then
        warn("[" .. mod .. "] Error: " .. tostring(err))
    end
end
