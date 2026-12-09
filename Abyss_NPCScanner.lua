-- ABYSS HUB | V0.1.0 | NPC Scanner
-- Read-only prototype for authorized Roblox Studio testing.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
local function log(category, message)
    print(string.format("[ABYSS][%s] %s", category, tostring(message)))
end
log("SYSTEM", "ABYSS HUB V0.1.0")
if not player then
    log("ERROR", "LocalPlayer unavailable")
    return
end
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart", 10)
if not root then
    log("ERROR", "HumanoidRootPart unavailable")
    return
end
local results = {}
for _, object in ipairs(Workspace:GetDescendants()) do
    if object:IsA("Humanoid") and object.Health > 0 then
        local model = object.Parent
        if model and model:IsA("Model") and not Players:GetPlayerFromCharacter(model) then
            local npcRoot = model:FindFirstChild("HumanoidRootPart")
            if npcRoot and npcRoot:IsA("BasePart") then
                local distance = (root.Position - npcRoot.Position).Magnitude
                if distance <= 500 then
                    table.insert(results, {name = model.Name, health = object.Health, maxHealth = object.MaxHealth, distance = distance})
                end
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
