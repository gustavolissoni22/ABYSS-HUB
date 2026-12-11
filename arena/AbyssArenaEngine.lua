-- Pure rules for the developer-owned ABYSS arena, not King Legacy.
local E={}
E.quests={{level=1,name='Arena Recruit',count=3,hp=100},{level=3,name='Arena Guard',count=4,hp=140},{level=5,name='Arena Champion',count=2,hp=200}}
E.weapons={Melee=20,Fruit=24,Sword=25}
E.skills={Z={damage=12,cooldown=3},X={damage=18,cooldown=5},C={damage=22,cooldown=7},V={damage=30,cooldown=10},F={damage=10,cooldown=4}}
function E.quest(level)
 local q=E.quests[1]; for _,v in ipairs(E.quests) do if v.level<=level then q=v end end; return q
end
function E.new()
 return {level=1,xp=0,kills=0,completed=0,progress=0,attacks=0,quest=E.quests[1],running=false,phase='Stopped',questStarted=false,weapon='Sword',skills={Z=true,X=true,C=true,V=false,F=true},autoSkills=false,autoNext=true,resume=false,cooldowns={}}
end
function E.setPhase(s,phase)
 s.phase=phase
 s.running=phase~='Stopped'
end
function E.start(s)
 local previous=s.quest
 if s.autoNext and not s.questStarted then s.quest=E.quest(s.level) end
 E.setPhase(s,'Active')
 return previous~=s.quest
end
function E.updatePresence(s,near)
 if s.phase=='Stopped' then return false end
 if not near then
  E.setPhase(s,s.resume and 'Paused' or 'Stopped')
 else
  E.setPhase(s,'Active')
 end
 return s.phase=='Active'
end
function E.damage(s,now)
 local d=E.weapons[s.weapon]; local skill=nil
 if s.autoSkills then for _,key in ipairs({'Z','X','C','V','F'}) do local spec=E.skills[key]; if s.skills[key] and now>=(s.cooldowns[key] or 0) then d=d+spec.damage; s.cooldowns[key]=now+spec.cooldown; skill=key; break end end end
 s.questStarted=true; s.attacks=s.attacks+1; return d,skill
end
function E.kill(s)
 s.questStarted=true; s.kills=s.kills+1; s.progress=s.progress+1; s.xp=s.xp+20
 local complete=s.progress>=s.quest.count
 if complete then s.questStarted=false; s.completed=s.completed+1; s.progress=0; s.xp=s.xp+40 end
 while s.xp>=100 do s.xp=s.xp-100; s.level=s.level+1 end
 local changed=false
 if complete then if s.autoNext then local q=E.quest(s.level); changed=q~=s.quest; s.quest=q else E.setPhase(s,'Stopped') end end
 return complete,changed
end
return E
