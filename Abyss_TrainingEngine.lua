-- ABYSS HUB v0.1.5 | Standalone training simulation for your own Studio place.
local Engine = {}
local MAX_HP, DAMAGE, XP_PER_WIN, XP_PER_LEVEL = 100, 25, 20, 100
function Engine.new()
    return {running=false, hp=MAX_HP, wins=0, xp=0, level=1, ticks=0}
end
function Engine.setRunning(s, enabled)
    s.running = enabled == true
end
function Engine.step(s)
    if not s.running then return false end
    s.ticks = s.ticks + 1
    if s.hp == 0 then
        s.hp = MAX_HP
        return false
    end
    s.hp = math.max(0, s.hp - DAMAGE)
    if s.hp == 0 then
        s.wins = s.wins + 1
        s.xp = s.xp + XP_PER_WIN
        while s.xp >= XP_PER_LEVEL do
            s.xp = s.xp - XP_PER_LEVEL
            s.level = s.level + 1
        end
        return true
    end
    return false
end
function Engine.reset(s)
    local fresh = Engine.new()
    for k,v in pairs(fresh) do s[k]=v end
end
return Engine
