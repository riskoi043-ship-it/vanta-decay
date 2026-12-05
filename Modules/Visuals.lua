-- Modules/Visuals.lua
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LP = Players.LocalPlayer

return function(Config, UI)
    local Tab = UI.AddTab("Visuals")
    
    UI.AddSection(Tab, "PLAYER ESP")
    UI.AddToggle(Tab, "Enable ESP", Config.Visuals, "ESP")
    UI.AddToggle(Tab, "Box ESP", Config.Visuals, "BoxESP")
    UI.AddToggle(Tab, "Name ESP", Config.Visuals, "NameESP")
    UI.AddToggle(Tab, "Health Bar", Config.Visuals, "HealthESP")
    UI.AddToggle(Tab, "Distance", Config.Visuals, "DistanceESP")
    UI.AddToggle(Tab, "Tracers (Lines)", Config.Visuals, "Tracers")
    
    UI.AddSection(Tab, "WORLD ESP")
    UI.AddToggle(Tab, "Loot ESP (Crates/TC)", Config.Visuals, "Loot")
    UI.AddToggle(Tab, "Fullbright", Config.Visuals, "Fullbright")

    if not Drawing then
        UI.AddSection(Tab, "WARNING: Drawing API is missing!")
        return
    end

    local ESP_Objects = {
        Boxes = {},
        Tracers = {},
        Health = {},
        Names = {}
    }
    
    local ESPFolder = Instance.new("Folder", Workspace)
    ESPFolder.Name = "Vanta_ESP_Objects"

    local function CleanupPlayerESP()
        for _, v in pairs(ESP_Objects.Boxes) do pcall(function() v:Remove() end) end
        for _, v in pairs(ESP_Objects.Tracers) do pcall(function() v:Remove() end) end
        for _, v in pairs(ESP_Objects.Health) do pcall(function() v:Remove() end) end
        for _, v in pairs(ESP_Objects.Names) do pcall(function() v:Remove() end) end
        ESP_Objects.Boxes = {}
        ESP_Objects.Tracers = {}
        ESP_Objects.Health = {}
        ESP_Objects.Names = {}
    end

    local function CreateBox()
        local box = {}
        for i = 1, 4 do
            local line = Drawing.new("Line")
            line.Thickness = 1
            line.Color = Config.Colors.Accent
            line.Transparency = 1
            box[i] = line
        end
        return box
    end

    -- Полное выключение визуала (чтобы не лагало)
    if Config.Visuals.Fullbright then
        game:GetService("Lighting").Ambient = Color3.new(1,1,1)
        game:GetService("Lighting").OutdoorAmbient = Color3.new(1,1,1)
    end

    RunService.RenderStepped:Connect(function()
        -- 1. Логика Fullbright
        if Config.Visuals.Fullbright then
            game:GetService("Lighting").Brightness = 3
            game:GetService("Lighting").ClockTime = 14
        end

        -- 2. Отрисовка Player ESP
        if Config.Visuals.ESP then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    local head = p.Character:FindFirstChild("Head")
                    local humanoid = p.Character:FindFirstChild("Humanoid")

                    if hrp and head and humanoid and humanoid.Health > 0 then
                        local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                        local hrpPos, hrpOnScreen = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                        local dist = math.floor((LP.Character.HumanoidRootPart.Position - hrp.Position).Magnitude)

                        if headOnScreen and hrpOnScreen and dist <= Config.Visuals.MaxDistance then
                            -- Создаем объекты, если их нет
                            if not ESP_Objects.Boxes[p.Name] then
                                ESP_Objects.Boxes[p.Name] = CreateBox()
                                ESP_Objects.Health[p.Name] = Drawing.new("Line")
                                ESP_Objects.Names[p.Name] = Drawing.new("Text")
                                ESP_Objects.Tracers[p.Name] = Drawing.new("Line")
                            end

                            local box = ESP_Objects.Boxes[p.Name]
                            local height = math.abs(headPos.Y - hrpPos.Y)
                            local width = height / 2
                            
                            local tl = Vector2.new(headPos.X - width/2, headPos.Y)
                            local tr = Vector2.new(headPos.X + width/2, headPos.Y)
                            local bl = Vector2.new(headPos.X - width/2, hrpPos.Y)
                            local br = Vector2.new(headPos.X + width/2, hrpPos.Y)

                            -- Box ESP
                            if Config.Visuals.BoxESP then
                                box[1].From = tl; box[1].To = tr; box[1].Visible = true
                                box[2].From = tr; box[2].To = br; box[2].Visible = true
                                box[3].From = br; box[3].To = bl; box[3].Visible = true
                                box[4].From = bl; box[4].To = tl; box[4].Visible = true
                            else
                                for i=1,4 do box[i].Visible = false end
                            end

                            -- Health Bar
                            if Config.Visuals.HealthESP then
                                local health = ESP_Objects.Health[p.Name]
                                local perc = humanoid.Health / humanoid.MaxHealth
                                health.From = Vector2.new(tl.X - 6, bl.Y)
                                health.To = Vector2.new(tl.X - 6, bl.Y - (height * perc))
                                health.Color = perc > 0.5 and Color3.new(0,1,0) or Color3.new(1,0,0)
                                health.Thickness = 2
                                health.Visible = true
                            else
                                ESP_Objects.Health[p.Name].Visible = false
                            end

                            -- Name & Distance
                            if Config.Visuals.NameESP or Config.Visuals.DistanceESP then
                                local name = ESP_Objects.Names[p.Name]
                                local textStr = ""
                                if Config.Visuals.NameESP then textStr = textStr .. p.Name .. " " end
                                if Config.Visuals.DistanceESP then textStr = textStr .. "[" .. dist .. "m]" end
                                name.Text = textStr
                                name.Position = Vector2.new((tl.X + tr.X)/2, tl.Y - 18)
                                name.Size = 14
                                name.Center = true
                                name.Outline = true
                                name.Color = Config.Colors.Text
                                name.Visible = true
                            else
                                ESP_Objects.Names[p.Name].Visible = false
                            end

                            -- Tracers
                            if Config.Visuals.Tracers then
                                local tracer = ESP_Objects.Tracers[p.Name]
                                tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                                tracer.To = Vector2.new(headPos.X, headPos.Y)
                                tracer.Color = Config.Colors.Accent
                                tracer.Thickness = 1
                                tracer.Visible = true
                            else
                                ESP_Objects.Tracers[p.Name].Visible = false
                            end

                        else
                            -- Скрываем, если игрок вне экрана или далеко
                            if ESP_Objects.Boxes[p.Name] then
                                for i=1,4 do ESP_Objects.Boxes[p.Name][i].Visible = false end
                                ESP_Objects.Health[p.Name].Visible = false
                                ESP_Objects.Names[p.Name].Visible = false
                                ESP_Objects.Tracers[p.Name].Visible = false
                            end
                        end
                    end
                end
            end
        else
            -- Если ESP выключен, чистим экран
            CleanupPlayerESP()
        end

        -- 3. Loot ESP (Ящики, Шкафы)
        if Config.Visuals.Loot then
            for _, obj in ipairs(Workspace:GetChildren()) do
                if (obj.Name == "Wooden Crate" or obj.Name == "Locked Crate" or obj.Name == "TC" or obj.Name == "Furnace") then
                    if not ESPFolder:FindFirstChild(obj.Name .. obj:GetDebugId()) then
                        local hl = Instance.new("Highlight")
                        hl.Name = obj.Name .. obj:GetDebugId()
                        hl.Adornee = obj
                        hl.FillColor = Config.Colors.LootColor
                        hl.OutlineColor = Config.Colors.LootColor
                        hl.FillTransparency = 0.5
                        hl.Parent = ESPFolder
                    end
                end
            end
        else
            for _, v in ipairs(ESPFolder:GetChildren()) do v:Destroy() end
        end
    end)
end
