-- Vanta Cheat | Loader v1.0B
-- github.com/riskoi043-ship-it/vanta-decay

local base = "https://raw.githubusercontent.com/riskoi043-ship-it/vanta-decay/refs/heads/main/"

local function load(file)
    loadstring(game:HttpGet(base .. file))()
end

print("[Vanta] Loading v1.0B...")
load("modules/esp.lua")
print("[Vanta] Ready.")
