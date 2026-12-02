-- Vanta Cheat | Loader
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/riskoi043-ship-it/vanta-decay/refs/heads/main/loader.lua"))()

local base = "https://raw.githubusercontent.com/riskoi043-ship-it/vanta-decay/refs/heads/main/modules/"

local function load(file)
    loadstring(game:HttpGet(base .. file))()
end

print("[Vanta] Loading...")
load("esp.lua")
print("[Vanta] Done.")
