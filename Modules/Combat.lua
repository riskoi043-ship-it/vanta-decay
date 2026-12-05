-- Modules/Combat.lua
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LP = Players.LocalPlayer

return function(Config, UI)
    local Tab = UI.AddTab("Combat")
    
    UI.AddSection(Tab, "AIMBOT SETTINGS")
    UI.AddToggle(Tab, "Enable Aimbot", Config.Combat, "Aimbot")
    UI.AddToggle(Tab, "Silent Aim", Config.Combat, "SilentAim")
    UI.AddSlider(Tab, "FOV", 50, 500, Config.Combat.FOV, Config.Combat, "FOV")
    UI.AddSlider(Tab, "Smoothness", 0.05, 1.0, Config.Combat.Smoothness, Config.Combat, "Smoothness")
    UI.AddSlider(Tab, "Hit Chance (%)", 1, 100, Config.Combat.HitChance, Config.Combat, "HitChance")
    
    UI.AddSection(Tab, "WEAPON EXPLOITS")
    UI.AddToggle(Tab, "Magic Bullets (Wallbang)", Config.Combat, "MagicBullets")
    UI.AddToggle(Tab, "No Recoil", Config.Combat, "NoRecoil")
    UI.AddToggle(Tab, "Hitbox Expander", Config.Combat, "HitboxExpander")

    -- Хук для Магических пуль (Wallbang), Отдачи и Хитбоксов
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    setreadonly(mt, false)
    
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        
        -- Wallbang (Игнорируем карту при выстреле)
        if Config.Combat.MagicBullets and (method == "Raycast" or method == "FindPartOnRay") then
            if typeof(args[2]) == "RaycastParams" then
                args[2].FilterType = Enum.RaycastFilterType.Exclude
                args[2].FilterDescendantsInstances = {Workspace}
            end
        end
        
        -- Отключение отдачи (Из дампа RecoilConfig)
        if Config.Combat.NoRecoil and method == "GetRecoil" then
            return Vector3.new(0, 0, 0)
        end
        
        return oldNamecall(self, unpack(args))
    end)
    setreadonly(mt, true)

    -- Главный цикл Аимбота и Хитбоксов
    RunService.RenderStepped:Connect(function()
        if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then return end
        
        local target = nil
        local dist = Config.Combat.FOV
        local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
        
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                -- Хитбокс Экспандер (Увеличение головы)
                if Config.Combat.HitboxExpander then
                    local head = p.Character:FindFirstChild("Head")
                    if head then head.Size = Vector3.new(10, 10, 10) end
                end

                local part = p.Character:FindFirstChild(Config.Combat.TargetPart)
                if part then
                    local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local mag = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                        if mag < dist then
                            dist = mag
                            target = part
                        end
                    end
                end
            end
        end
        
        if target and (Config.Combat.Aimbot or Config.Combat.SilentAim) then
            -- Проверка шанса попадания
            if math.random(1, 100) <= Config.Combat.HitChance then
                if Config.Combat.SilentAim then
                    -- Сайлент Аим: Мгновенно наводит камеру (можно заменить на хук Mouse.Hit)
                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
                else
                    -- Обычный плавный Аимбот
                    Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), Config.Combat.Smoothness)
                end
                
                if Config.Combat.AutoShoot then
                    if mouse1click then mouse1click() end
                end
            end
        end
    end)
end
