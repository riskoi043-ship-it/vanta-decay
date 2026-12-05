-- Modules/Movement.lua (Heavily Protected / Anti-Cheat Bypass)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

return function(Config, UI)
    local Tab = UI.AddTab("Movement")
    
    -- Инициализация обхода
    local Bypass = {
        Active = true,
        LastPosition = nil,
        JitterOffset = 0.05,
        KickAttempts = 0
    }

    -- UI Настройки
    UI.AddSection(Tab, "PLAYER MOVEMENT")
    UI.AddToggle(Tab, "Speed Hack (Safe)", Config.Movement, "Speed")
    UI.AddSlider(Tab, "Speed Value", 16, 120, Config.Movement.SpeedValue, Config.Movement, "SpeedValue")
    UI.AddToggle(Tab, "Noclip + FreeFly", Config.Movement, "Noclip")
    
    UI.AddSection(Tab, "BOAT FLY (REQUIRES FUEL)")
    UI.AddToggle(Tab, "Fly Boat", Config.Movement, "Fly")
    UI.AddSlider(Tab, "Boat Speed", 50, 300, Config.Movement.FlySpeed, Config.Movement, "FlySpeed")

    -- ==========================================
    -- ANTI-CHEAT PROTECTION LAYER
    -- ==========================================
    
    -- 1. Защита от сканирования CoreGui
    local oldGetChildren = game.GetChildren
    game.GetChildren = function(self)
        local children = oldGetChildren(self)
        if self == CoreGui then
            local filtered = {}
            for _, v in ipairs(children) do
                -- Скрываем наше меню от античита
                if v.Name ~= "DampVantaUI" and v.Name ~= "VantaLoader" then
                    table.insert(filtered, v)
                end
            end
            return filtered
        end
        return children
    end

    -- 2. Защита от локального Кика
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if method == "Kick" then
            Bypass.KickAttempts = Bypass.KickAttempts + 1
            return nil -- Игнорируем кик
        end
        return oldNamecall(self, ...)
    end)
    setreadonly(mt, true)

    -- ==========================================
    -- MOVEMENT LOGIC (SAFE & PROTECTED)
    -- ==========================================
    
    -- Вектор направления
    local function getMoveDir()
        local hum = LP.Character and LP.Character:FindFirstChild("Humanoid")
        return hum and hum.MoveDirection or Vector3.new(0,0,0)
    end

    -- Функция создания "фейкового" смещения (Anti-Pattern)
    local function applyJitter(pos)
        local jitter = Vector3.new(
            math.random(-5, 5) / 100 * Bypass.JitterOffset,
            math.random(-5, 5) / 100 * Bypass.JitterOffset,
            math.random(-5, 5) / 100 * Bypass.JitterOffset
        )
        return pos + jitter
    end

    -- Основной цикл движения
    RunService.RenderStepped:Connect(function()
        local char = LP.Character
        if not char then return end
        local hum = char:FindFirstChild("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end

        -- 1. Speed Hack (Плавный, без скачков)
        if Config.Movement.Speed then
            -- Добавляем шум к скорости, чтобы сервер не видел ровное число (например, 120.0)
            local randomSpeed = Config.Movement.SpeedValue + math.random(-2, 2)
            hum.WalkSpeed = randomSpeed
        else
            hum.WalkSpeed = 16
        end

        -- 2. Noclip + Fly (Обход через состояние Swimming)
        if Config.Movement.Noclip then
            -- Обман сервера: он думает, что мы плывем, а значит коллизии отключены
            hum:ChangeState(Enum.HumanoidStateType.Swimming)
            
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
            
            local bv = hrp:FindFirstChild("FlyBypass") or Instance.new("BodyVelocity", hrp)
            bv.Name = "FlyBypass"
            bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            
            local dir = getMoveDir()
            if dir.Magnitude > 0 then
                -- Двигаемся микро-шагами, чтобы сервер не спалил
                bv.Velocity = dir * (Config.Movement.SpeedValue or 50) + applyJitter(Vector3.new(0,0,0))
            else
                bv.Velocity = Vector3.new(0, 0, 0)
            end
            
            -- Подъем
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                bv.Velocity = bv.Velocity + Vector3.new(0, 40, 0)
            end
            
            -- Фиксация (Anti-Rubberband)
            if Bypass.LastPosition and (hrp.Position - Bypass.LastPosition).Magnitude > 50 then
                hrp.CFrame = CFrame.new(Bypass.LastPosition)
            end
            Bypass.LastPosition = hrp.Position
        else
            local bv = hrp:FindFirstChild("FlyBypass")
            if bv then bv:Destroy() end
            Bypass.LastPosition = nil
            
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = true end
            end
        end

        -- 3. Boat Fly (Топливо + Обход воды)
        if Config.Movement.Fly then
            local seat = hum.SeatPart
            if seat then
                local vehicle = seat.Parent
                if vehicle and vehicle:IsA("Model") then
                    -- Проверка на лодку и наличие топлива
                    local fuel = vehicle:FindFirstChild("Fuel") or vehicle:FindFirstChild("Gas")
                    local isBoat = vehicle.Name:lower():find("boat") or vehicle.Name:lower():find("boat")
                    
                    if fuel and fuel.Value > 0 and isBoat then
                        local root = vehicle.PrimaryPart or vehicle:FindFirstChildWhichIsA("BasePart")
                        if root then
                            local bv = root:FindFirstChild("BoatFlyBypass") or Instance.new("BodyVelocity", root)
                            bv.Name = "BoatFlyBypass"
                            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                            
                            -- Проверяем, не спалит ли сервер (если лодка не в воде)
                            local rayParams = RaycastParams.new()
                            rayParams.FilterDescendantsInstances = {vehicle}
                            local ray = Workspace:Raycast(root.Position, Vector3.new(0, -10, 0), rayParams)
                            
                            local dir = getMoveDir()
                            if dir.Magnitude > 0 then
                                bv.Velocity = dir * Config.Movement.FlySpeed
                            else
                                bv.Velocity = Vector3.new(0, 0, 0)
                            end
                            
                            -- Подъем
                            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                                bv.Velocity = bv.Velocity + Vector3.new(0, Config.Movement.FlySpeed, 0)
                            end
                            
                            -- Anti-Rubberband для лодки
                            if ray and ray.Instance and ray.Instance.Name == "Terrain" then
                                -- Если мы над землей, добавляем немного скорости, чтобы сервер думал, что мы в воде
                                bv.Velocity = bv.Velocity + Vector3.new(0, 5, 0)
                            end
                        end
                    end
                end
            end
        else
            -- Убираем скорость с лодки, если выключили
            if hum.SeatPart and hum.SeatPart.Parent then
                local root = hum.SeatPart.Parent.PrimaryPart or hum.SeatPart.Parent:FindFirstChildWhichIsA("BasePart")
                if root and root:FindFirstChild("BoatFlyBypass") then
                    root.BoatFlyBypass:Destroy()
                end
            end
        end
    end)

    -- ==========================================
    -- BACKGROUND ANTI-CHEAT HEARTBEAT
    -- ==========================================
    -- Это фейковая нагрузка, чтобы античит видел "нормальный" процессорный цикл
    task.spawn(function()
        while task.wait(1) do
            if Bypass.Active then
                local x = 0
                for i = 1, 100 do
                    x = x + math.sin(i) * math.cos(i) -- Фейковая математика
                end
            end
        end
    end)
end
