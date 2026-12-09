-- ABYSS HUB | V0.1.1 | Studio NPC Scanner
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then
    warn("[ABYSS][ERROR] Studio test only")
    return
end
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local function log(category, message)
    print(string.format("[ABYSS][%s] %s", category, tostring(message)))
end
log("SYSTEM", "ABYSS HUB V0.1.1")
local player = Players.LocalPlayer
if not player then
    log("ERROR", "LocalPlayer unavailable")
    return
end
local character = player.Character
for i = 1, 40 do
    if character then break end
    task.wait(0.25)
    character = player.Character
end
if not character then
    log("ERROR", "Character timeout")
    return
end
local root = character:WaitForChild("HumanoidRootPart", 10)
if not root or not root:IsA("BasePart") then
    log("ERROR", "Invalid HumanoidRootPart")
    return
end
local results = {}
for _, model in ipairs(CollectionService:GetTagged("AbyssTestNPC")) do
    if model:IsA("Model") and model:IsDescendantOf(Workspace)
        and not Players:GetPlayerFromCharacter(model) then
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local npcRoot = model:FindFirstChild("HumanoidRootPart")
        if humanoid and humanoid.Health > 0 and npcRoot and npcRoot:IsA("BasePart") then
            local distance = (root.Position - npcRoot.Position).Magnitude
            if distance <= 500 then
                table.insert(results, {name = model.Name, health = humanoid.Health,
                    maxHealth = humanoid.MaxHealth, distance = distance})
            end
        end
    end
end
table.sort(results, function(a,b) return a.distance < b.distance end)
log("SCAN", "NPCs found: " .. #results)
for i = 1, math.min(#results, 10) do
    local npc = results[i]
    log("NPC", string.format("%s | HP: %.0f/%.0f | Distance: %.1f", npc.name, npc.health, npc.maxHealth, npc.distance))
end
log("SYSTEM", "Scan completed")
