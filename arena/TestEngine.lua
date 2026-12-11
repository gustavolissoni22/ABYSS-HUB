local E=dofile('AbyssArenaEngine.lua')
local s=E.new(); assert(s.weapon=='Sword'); assert(E.damage(s,0)==25)
s.autoSkills=true; local d,k=E.damage(s,0);assert(d==37 and k=='Z');d,k=E.damage(s,1);assert(d==43 and k=='X');s.autoSkills=false
for i=1,3 do E.kill(s) end;assert(s.completed==1 and s.level==2 and s.xp==0)
for i=1,3 do E.kill(s) end;assert(s.level==3 and s.quest.name=='Arena Guard')
s.autoNext=false;s.running=true;for i=1,4 do E.kill(s) end;assert(not s.running and s.completed==3)
print('PASS: weapon, skills, cooldown, quest completion, XP, level, next quest, stop')

local function reachGuardLevel(autoNext)
 local session=E.new()
 session.autoNext=autoNext
 for _=1,6 do E.kill(session) end
 assert(session.level==3)
 return session
end

local stopped=reachGuardLevel(false)
assert(stopped.quest.name=='Arena Recruit' and stopped.phase=='Stopped')
stopped.autoNext=true
assert(E.start(stopped) and stopped.quest.name=='Arena Guard')
assert(stopped.phase=='Active' and stopped.running)

local partial=reachGuardLevel(false)
E.start(partial)
E.damage(partial,0)
E.setPhase(partial,'Stopped')
partial.autoNext=true
assert(not E.start(partial) and partial.quest.name=='Arena Recruit')
partial.resume=true
assert(not E.updatePresence(partial,false) and partial.phase=='Paused')
assert(partial.running)
assert(E.updatePresence(partial,true) and partial.phase=='Active')
partial.resume=false
assert(not E.updatePresence(partial,false) and partial.phase=='Stopped')
assert(not partial.running and not E.updatePresence(partial,true))
print('PASS: next quest on restart, partially damaged target preserved, pause, resume, stop')
