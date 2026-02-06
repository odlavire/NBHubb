--// NB HUB - RAYFIELD (ESP + JUMPDUO + HITBOX)
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "NB Hub",
    LoadingTitle = "NB Hub",
    LoadingSubtitle = "by NB",
    ConfigurationSaving = { Enabled = false }
})

local Tab = Window:CreateTab("Nb", 4483362458)

--// SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer

----------------------------------------------------------------
-- VARIÁVEIS
----------------------------------------------------------------
local ESPEnabled = false
local TracerEnabled = false
local AimbotEnabled = false
local JumpDuo = false

local HitboxEnabled = false
local HitboxSize = 5

local FOVSize = 150

local ESPObjects = {}
local Tracers = {}
local OriginalHitbox = {}

----------------------------------------------------------------
-- ESP / TRACER
----------------------------------------------------------------
local function CreateESP(player)
    if player == LocalPlayer then return end
    local box = Drawing.new("Square")
    box.Thickness = 1
    box.Color = Color3.fromRGB(255,255,255)
    box.Filled = false
    box.Visible = false
    ESPObjects[player] = box
end

local function CreateTracer(player)
    if player == LocalPlayer then return end
    local line = Drawing.new("Line")
    line.Thickness = 1
    line.Color = Color3.fromRGB(255,255,255)
    line.Visible = false
    Tracers[player] = line
end

----------------------------------------------------------------
-- AIMBOT
----------------------------------------------------------------
local function GetClosestPlayer()
    local closest, shortest = nil, math.huge
    for _,p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character
        and p.Character:FindFirstChild("Head")
        and p.Character:FindFirstChild("Humanoid")
        and p.Character.Humanoid.Health > 0 then

            local pos, vis = Camera:WorldToViewportPoint(p.Character.Head.Position)
            if vis then
                local dist = (Vector2.new(pos.X,pos.Y)
                - Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y/2)).Magnitude

                if dist < shortest and dist < FOVSize then
                    shortest = dist
                    closest = p
                end
            end
        end
    end
    return closest
end

----------------------------------------------------------------
-- HITBOX
----------------------------------------------------------------
local function ApplyHitbox(player)
    if player ~= LocalPlayer and player.Character then
        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            if not OriginalHitbox[player] then
                OriginalHitbox[player] = hrp.Size
            end
            hrp.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
            hrp.Transparency = 0.6
            hrp.Material = Enum.Material.Neon
            hrp.CanCollide = false
        end
    end
end

local function ResetHitbox(player)
    if player.Character and OriginalHitbox[player] then
        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Size = OriginalHitbox[player]
            hrp.Transparency = 1
            hrp.Material = Enum.Material.Plastic
        end
    end
end

----------------------------------------------------------------
-- PLAYERS
----------------------------------------------------------------
for _,p in pairs(Players:GetPlayers()) do
    CreateESP(p)
    CreateTracer(p)
end

Players.PlayerAdded:Connect(function(p)
    CreateESP(p)
    CreateTracer(p)
end)

----------------------------------------------------------------
-- JUMPDUO
----------------------------------------------------------------
UIS.JumpRequest:Connect(function()
    if JumpDuo and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

----------------------------------------------------------------
-- UI
----------------------------------------------------------------
Tab:CreateToggle({
    Name = "ESP Box",
    Callback = function(v) ESPEnabled = v end
})

Tab:CreateToggle({
    Name = "Tracer",
    Callback = function(v) TracerEnabled = v end
})

Tab:CreateToggle({
    Name = "Aimbot",
    Callback = function(v) AimbotEnabled = v end
})

Tab:CreateSlider({
    Name = "Aimbot FOV",
    Range = {50,500},
    Increment = 10,
    CurrentValue = 150,
    Callback = function(v) FOVSize = v end
})

Tab:CreateToggle({
    Name = "Hitbox Expander",
    Callback = function(v)
        HitboxEnabled = v
        if not v then
            for _,p in pairs(Players:GetPlayers()) do
                ResetHitbox(p)
            end
        end
    end
})

Tab:CreateSlider({
    Name = "Hitbox Size",
    Range = {2,20},
    Increment = 1,
    CurrentValue = 5,
    Callback = function(v) HitboxSize = v end
})

Tab:CreateToggle({
    Name = "JumpDuo (Pulo infinito)",
    Callback = function(v) JumpDuo = v end
})

----------------------------------------------------------------
-- MAIN LOOP
----------------------------------------------------------------
RunService.RenderStepped:Connect(function()
    -- ESP
    for p,box in pairs(ESPObjects) do
        if ESPEnabled and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local pos, vis = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if vis then
                box.Size = Vector2.new(50,75)
                box.Position = Vector2.new(pos.X-25, pos.Y-37)
                box.Visible = true
            else box.Visible = false end
        else box.Visible = false end
    end

    -- Tracer
    for p,line in pairs(Tracers) do
        if TracerEnabled and p.Character and p.Character:FindFirstChild("Head")
        and LocalPlayer.Character then
            local head, v1 = Camera:WorldToViewportPoint(p.Character.Head.Position)
            local foot, v2 = Camera:WorldToViewportPoint(
                LocalPlayer.Character.HumanoidRootPart.Position
            )
            if v1 and v2 then
                line.From = Vector2.new(foot.X, foot.Y)
                line.To = Vector2.new(head.X, head.Y)
                line.Visible = true
            else line.Visible = false end
        else line.Visible = false end
    end

    -- Aimbot
    if AimbotEnabled then
        local target = GetClosestPlayer()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end

    -- Hitbox
    if HitboxEnabled then
        for _,p in pairs(Players:GetPlayers()) do
            ApplyHitbox(p)
        end
    end
end)
