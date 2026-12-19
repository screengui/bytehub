
local KillAura = {}
local running = false

local Attack = game.ReplicatedStorage.GameRemotes.Attack
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Essentials = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/screengui/bytehub/refs/heads/main/Byte%20Hub/minerscave/modules/Essentials.lua"
))()


local function getBots()
    local bots = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "FightBot" and obj:IsA("Model") then
            table.insert(bots, obj)
        end
    end

    return bots
end


local function getTarget(hrp)
    local candidates = {}

    -- Players
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and player.Character then
            table.insert(candidates, player.Character)
        end
    end

    -- FightBots (optional)
    for _, bot in ipairs(getBots()) do
        table.insert(candidates, bot)
    end

    local bestTarget
    local bestValue

    for _, model in ipairs(candidates) do
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local targetHRP = model:FindFirstChild("HumanoidRootPart")

        if humanoid and humanoid.Health > 0 and targetHRP then
            local d = hrp.Position - targetHRP.Position
            local distanceSq = d.X*d.X + d.Z*d.Z

            if distanceSq <= _G.RANGE_SQ then
                local value

                if _G.selectedTargeting == "lowest" then
                    value = humanoid.Health
                else
                    value = distanceSq
                end

                if not bestValue or value < bestValue then
                    bestValue = value
                    bestTarget = model
                end
            end
        end
    end

    return bestTarget
end

local function loop()
    while running do
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")

        if hrp then
            local target = getTarget(hrp)

            if target then
                Attack:InvokeServer(target)
            end
        end

        task.wait(_G.delay)
    end
end

function KillAura.start()
    if running then return end
    running = true
    task.spawn(loop)
end

function KillAura.stop()
    running = false
end

return KillAura
