-- Install only in your own dedicated Roblox test place, in ServerScriptService.
local Players=game:GetService('Players')
local RS=game:GetService('ReplicatedStorage')
local Engine=require(script.Parent:WaitForChild('AbyssArenaEngine'))
local function make(class,parent,props)
 local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o
end
if workspace:FindFirstChild('AbyssOwnedArena') or RS:FindFirstChild('AbyssArenaControl030') then
 warn('[ABYSS arena] Arena already installed; duplicate script stopped')
 return
end
local root=make('Folder',workspace,{Name='AbyssOwnedArena'})
local remote=make('RemoteEvent',RS,{Name='AbyssArenaControl030'})
local sessions,slots={},{}
local function publish(s,status)
 local a=s.profile
 if status then a:SetAttribute('ArenaStatus',status) end
 a:SetAttribute('ArenaLevel',s.level); a:SetAttribute('ArenaPhase',s.phase); a:SetAttribute('ArenaRunning',s.running)
 a:SetAttribute('ArenaTarget',s.quest.name); a:SetAttribute('ArenaHP',s.hum and math.max(0,s.hum.Health) or 0); a:SetAttribute('ArenaMaxHP',s.quest.hp)
 a:SetAttribute('ArenaProgress',s.progress); a:SetAttribute('ArenaGoal',s.quest.count); a:SetAttribute('ArenaKills',s.kills); a:SetAttribute('ArenaXP',s.xp); a:SetAttribute('ArenaCompleted',s.completed); a:SetAttribute('ArenaAttacks',s.attacks); a:SetAttribute('ArenaWeapon',s.weapon)
 s.revision=(s.revision or 0)+1; a:SetAttribute('ArenaRevision',s.revision)
end
local function spawnTarget(s)
 if s.npc then s.npc:Destroy() end
 local m=make('Model',s.model,{Name=s.quest.name}); s.npc=m
 local pos=s.origin+Vector3.new(0,3,-4)
 make('Part',m,{Name='HumanoidRootPart',Size=Vector3.new(2,2,1),Position=pos,Anchored=true,CanCollide=false,Transparency=1})
 make('Part',m,{Name='Torso',Size=Vector3.new(3,3,2),Position=pos,Anchored=true,CanCollide=false,Color=Color3.fromRGB(137,85,239)})
 make('Part',m,{Name='Head',Size=Vector3.new(2,1,1),Position=pos+Vector3.new(0,2,0),Anchored=true,CanCollide=false,Color=Color3.fromRGB(210,195,250)})
 local hum=Instance.new('Humanoid')
 hum.RequiresNeck=false
 hum.BreakJointsOnDeath=false
 hum.DisplayName=s.quest.name
 hum.MaxHealth=s.quest.hp
 hum.Health=hum.MaxHealth
 hum.Parent=m
 s.hum=hum
end
local function add(p)
 if sessions[p] then return end
 if p:FindFirstChild('AbyssProfile') then
  warn('[ABYSS arena] Existing AbyssProfile; arena session skipped for '..p.Name)
  return
 end
 local slot=1; while slots[slot] do slot=slot+1 end; slots[slot]=true
 local s=Engine.new(); sessions[p]=s; s.slot=slot; s.origin=Vector3.new((slot-1)*32,0,-32); s.last=-math.huge; s.nextAttack=0
 s.model=make('Model',root,{Name='Arena_'..p.UserId})
 make('Part',s.model,{Name='Platform',Size=Vector3.new(20,1,20),Position=s.origin+Vector3.new(0,.5,0),Anchored=true,Color=Color3.fromRGB(30,27,43)})
 local marker=make('Part',s.model,{Name='Station',Size=Vector3.new(4,1,4),Position=s.origin+Vector3.new(0,1,5),Anchored=true,Color=Color3.fromRGB(74,222,128)})
 local board=make('BillboardGui',marker,{Size=UDim2.fromOffset(220,45),StudsOffset=Vector3.new(0,3,0),AlwaysOnTop=true,MaxDistance=70})
 make('TextLabel',board,{Size=UDim2.fromScale(1,1),Text='ABYSS | '..p.Name,TextColor3=Color3.new(1,1,1),BackgroundTransparency=1,TextScaled=true})
 local a=make('Folder',p,{Name='AbyssProfile'}); s.profile=a
 a:SetAttribute('SchemaVersion',1); a:SetAttribute('DataOrigin','ArenaTest'); a:SetAttribute('Sea',1); a:SetAttribute('FightingStyle','Combat'); a:SetAttribute('Fruit','Light'); a:SetAttribute('Sword','Katana'); a:SetAttribute('OwnedArena',true)
 local inv=make('Folder',a,{Name='AvailableSwords'}); make('StringValue',inv,{Name='Katana',Value='Katana'})
 spawnTarget(s); publish(s,'Walk to your green arena station')
end
local function aliveNear(p,s)
 local c=p.Character; local h=c and c:FindFirstChildOfClass('Humanoid'); local r=c and c:FindFirstChild('HumanoidRootPart')
 return h and h.Health>0 and r and (r.Position-(s.origin+Vector3.new(0,2,0))).Magnitude<=13
end
remote.OnServerEvent:Connect(function(p,action,config)
 local s=sessions[p]; if not s then return end
 local function reply(result)
  remote:FireClient(p,action,result)
 end
 if action=='Stop' then
  Engine.setPhase(s,'Stopped')
  publish(s,'Stopped')
  reply('Stopped')
  return
 end
 if action~='Start' and action~='Reset' then return end
 local now=os.clock()
 if now-s.last<.35 then reply('Wait briefly and try again'); return end
 s.last=now
 if action=='Reset' then
  Engine.setPhase(s,'Stopped')
  s.level=1; s.xp=0; s.kills=0; s.completed=0; s.progress=0; s.attacks=0
  s.quest=Engine.quest(1); s.questStarted=false; s.cooldowns={}
  spawnTarget(s); publish(s,'Reset'); reply('Reset')
  return
 end
 if not aliveNear(p,s) then reply('Walk to your green arena station'); return end
 if s.phase~='Stopped' then reply('Stop the current session first'); return end
 if type(config)~='table' or type(config.weapon)~='string' or not Engine.weapons[config.weapon] then
  reply('Invalid weapon configuration')
  return
 end
 s.weapon=config.weapon
 s.autoSkills=config.autoSkills==true
 s.autoNext=config.autoNext==true
 s.resume=config.resume==true
 for k in pairs(Engine.skills) do s.skills[k]=type(config.skills)=='table' and config.skills[k]==true end
 if Engine.start(s) then spawnTarget(s) end
 s.nextAttack=math.max(s.nextAttack,now)
 publish(s,'Active'); reply('Started')

end)
Players.PlayerAdded:Connect(add)
Players.PlayerRemoving:Connect(function(p) local s=sessions[p];if s then s.running=false;s.model:Destroy();slots[s.slot]=nil;sessions[p]=nil end end)
for _,p in ipairs(Players:GetPlayers()) do add(p) end
while task.wait(.2) do
 local now=os.clock()
 for p,s in pairs(sessions) do
  if s.running then
   local ok,err=pcall(function()
    local previousPhase=s.phase
    local active=Engine.updatePresence(s,aliveNear(p,s))
    if not active then
     if previousPhase~=s.phase then
      publish(s,s.phase=='Paused' and 'Paused: return to station' or 'Stopped: outside station')
     end
     return
    end
    if previousPhase=='Paused' then publish(s,'Resumed') end
    if now<s.nextAttack then return end
    s.nextAttack=now+1
    if not s.hum or not s.hum.Parent then spawnTarget(s) end
    local damage,skill=Engine.damage(s,now)
    s.hum:TakeDamage(damage)
    if s.hum.Health<=0 then
     local complete,changed=Engine.kill(s);spawnTarget(s)
     publish(s,changed and 'New arena quest' or (complete and 'Quest completed' or 'Target defeated'))
    else publish(s,skill and ('Skill '..skill) or 'Basic attack') end
   end)
   if not ok then Engine.setPhase(s,'Stopped');publish(s,'Arena error — stopped');warn('[ABYSS arena] '..tostring(err)) end
  end
 end
end
