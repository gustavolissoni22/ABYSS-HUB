-- ABYSS HUB v0.3.1 | First Sea reference and server-controlled training arena
local Catalog = {
 FightingStyle = {"Combat","Dark Leg","Cyborg","Water Style","Dragon Claw","Electro","Trickster","Striker","Justice Fist","Gale Fist"},
 Fruit = {"Pteranodon","Dragon","Phoenix","Toy","Demon","Dough","Melody","Tree","Gate","Magnet","Spirit","Gold","Quake","Rumble","Snow","Gas","Light","Magma","Flame","Ice","Buddha","Dark","Venom","Leopard","Sand","Mammoth","Allo","Brachio","Spino","Rubber","Control","Gravity","Palm","Smoke","Love","String","Wolf","Barrier","Giraffe","Telekinesis","Shadow","Bomb","Spike","Spin"},
 Sword = {"Abyssal Crab Axe","Acrodagger","Acroscyth","Acrospear","Adventure Knife","Ancient Sword","Anubis Axe","Apollos","Aquatic Anchor","Authentic Mace","Authentic Triple Katana","Avalon","Barbaric Axe","Bloodmoon Twins","Bloodshell Edge","Bone Scythe","Cerulean Blossom","Cookie Sword","Dawnbreaker","Daybreak Cleaver","Demon Trident","Dragons Standard","Draken Fangs","Ethereal","Gold Spear","Hell Sword","Hunter Blade","Jitter","Katana","Kioru","Kioru v2","Longaevus","Metal Trident","Mini Mace","Mom Blade","Muramasa","Night Blade","Night Blade v2","Noirceur","Phoenix Blade","Phoenix Blade v2","Pipe","Pole","Pondere Blade","Pumpkin Smasher","Pyreblade","Quake Spear","Riptide Slayer","Saber","Scepters of Flame","Shark Blade","Shellreaper","Sonata","Soul Cane","Sunken Blade","Sweet Lozenge","Tashi Blade","Triple Katana","Xmas Blade"}
}
local Keys={"FightingStyle","Fruit","Sword"}
local Titles={FightingStyle="FIGHTING STYLE",Fruit="DEVIL FRUIT",Sword="SWORD"}
local function clean(value)
 if type(value)~="string" then return nil end
 local s=value:match("^%s*(.-)%s*$")
 if s=="" or #s>100 then return nil end
 return s
end
local function norm(s) return (s:lower():gsub("%s+"," ")) end
local index={}
for _,key in ipairs(Keys) do
 index[key]={}
 for _,name in ipairs(Catalog[key]) do index[key][norm(name)]=name end
end
for _,name in ipairs({"Dark Leg","Cyborg","Water Style","Dragon Claw","Electro"}) do
 for _,version in ipairs({"V1","V2"}) do index.FightingStyle[norm(name.." "..version)]=name.." "..version end
end
local function classify(key,value)
 local raw=clean(value)
 if not raw then return "Not Detected","Unavailable" end
 local name=index[key][norm(raw)]
 if not name and key=="Fruit" then name=index[key][(norm(raw):gsub(" fruit$",""))] end
 if name then return name,"Catalog match" end
 return raw,"Not in catalog (unverified)"
end
-- Previous First Sea draft, retained from v0.2.3; not a live game dataset.
local zones={
 {"Starter Island",{{0,"Soldier",4},{10,"Clown Pirate",5},{20,"Smoky",1},{30,"Tashi",1}}},
 {"Pirate Island",{{50,"Clown Swordman",4},{75,"The Clown",1}}},
 {"Soldier Island",{{100,"Commander",4},{120,"Captain",1},{145,"The Barbaric",1}}},
 {"Shark Island",{{180,"Fighter Fishman",4},{200,"Karate Fishman",1},{230,"Shark Man",1}}},
 {"Chef Ship",{{250,"Trainer Chef",4},{300,"Dark Leg",1},{350,"Dory",1}}},
 {"Snow Island",{{400,"Snow Soldier",5},{450,"King Snow",1},{500,"Little Dear",1}}},
 {"Desert Island",{{525,"Candle Man",1},{575,"Sand Bandit",4},{625,"Bomb Man",1},{675,"Desert Marauder",4},{725,"King of Sand",1}}},
 {"Sky Island",{{800,"Sky Soldier",4},{850,"Ball Man",1},{900,"Cloud Warrior",4},{950,"Rumble Man",1}}},
 {"Bubble Island",{{1000,"Elite Soldier",4},{1050,"High-class Soldier",4},{1100,"Leader",1},{1150,"Pasta",1}}},
 {"Lobby Island",{{1200,"Naval personnel",4},{1250,"Wolf",1},{1300,"Giraffe",1},{1350,"Nautical soldier",4},{1400,"Naval soldier",4},{1450,"Leo",1}}},
 {"Zombie Island",{{1500,"Zombie",5},{1550,"Elite Zombie",4},{1600,"Revenant",4},{1650,"Shadow Master",1}}},
 {"War Island",{{1700,"New World Pirate",4},{1750,"Cutlass Pirate",4},{1800,"Rear Admiral",4},{1850,"True Karate Fishman",1},{1925,"Quake Woman",1}}},
 {"Fishland",{{2000,"Fishman",4},{2050,"Combat Fishman",1},{2100,"Sword Fishman",1},{2150,"Soldier Fishman",4},{2200,"Seasoned Fishman",1}}}
}
local quests={}
for _,z in ipairs(zones) do for _,q in ipairs(z[2]) do quests[#quests+1]={level=q[1],name=q[2],count=q[3],island=z[1]} end end
local function chooseQuest(level,sea)
 if sea~=1 or type(level)~="number" or level~=level or level<0 or level>=2250 then return nil end
 local chosen
 for _,q in ipairs(quests) do if q.level<=level then chosen=q else break end end
 return chosen
end
-- END PURE LOGIC
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
if not player then warn("[ABYSS] Local player unavailable"); return end
local pg=player:WaitForChild("PlayerGui",10)
if not pg then warn("[ABYSS] PlayerGui unavailable"); return end
for _,name in ipairs({"AbyssTrainingLab","AbyssHubUI","AbyssHub025","AbyssHub030"}) do local old=pg:FindFirstChild(name); if old then old:Destroy() end end
local C={bg=Color3.fromRGB(8,9,16),panel=Color3.fromRGB(19,20,31),soft=Color3.fromRGB(41,28,69),accent=Color3.fromRGB(137,85,239),text=Color3.fromRGB(239,235,250),muted=Color3.fromRGB(165,160,180),green=Color3.fromRGB(74,222,128),warn=Color3.fromRGB(232,189,117),line=Color3.fromRGB(43,39,57)}
local function make(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=parent; return o
end
local function round(o,r) make("UICorner",o,{CornerRadius=UDim.new(0,r or 9)}) end
local function frame(parent,x,y,w,h,color)
 local o=make("Frame",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color or C.panel,BorderSizePixel=0}); round(o); return o
end
local function label(parent,text,x,y,w,h,size,color,bold)
 return make("TextLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Text=text,TextColor3=color or C.text,Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextSize=size or 14,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
end
local function button(parent,text,x,y,w,h,fn,color)
 local b=make("TextButton",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color or C.soft,BorderSizePixel=0,Text=text,TextColor3=C.text,Font=Enum.Font.GothamMedium,TextSize=14,TextWrapped=true}); round(b); b.Activated:Connect(fn); return b
end
local gui=make("ScreenGui",pg,{Name="AbyssHub030",ResetOnSpawn=false,DisplayOrder=20,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local win=frame(gui,0,0,720,500,C.bg); win.AnchorPoint=Vector2.new(.5,.5); win.Position=UDim2.fromScale(.5,.5); win.ClipsDescendants=true
make("UIStroke",win,{Color=C.line,Thickness=1})
local scale=make("UIScale",win,{Scale=1})
local top=frame(win,0,0,720,65,C.bg); top.Active=true
label(top,"A  /  ABYSS HUB",16,9,480,28,22,C.text,true)
label(top,"V0.3.1  /  OWNED ARENA TEST",17,36,470,20,11,C.muted)
local body=frame(win,0,65,720,435,C.bg)
local nav=frame(body,12,0,146,421,C.panel)
label(nav,"NAVIGATION",12,7,122,23,11,C.muted,true)
local content=make("ScrollingFrame",body,{Position=UDim2.fromOffset(172,0),Size=UDim2.fromOffset(536,421),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=4,ScrollBarImageColor3=C.accent,ScrollingDirection=Enum.ScrollingDirection.Y})
local tabs={"Dashboard","Auto Farm","Quests","Statistics","Misc","Settings","Logs"}
local active="Dashboard"; local navButtons={}; local page; local refs={}; local logList={}; local demo=false; local demoIndex=1; local demoLevel=20
local profile={level=nil,sea=nil,items={},source="Waiting for profile",available={}}
local sim={running=false,progress=0,completed=0,ticks=0,target=nil}
local logDirty=false
local RS=game:GetService("ReplicatedStorage")
local config={weapon="Sword",skills={Z=true,X=true,C=true,V=false,F=true},autoSkills=false,autoNext=true,resume=false}
local function arena()
 local a=player:FindFirstChild("AbyssProfile")
 local r=RS:FindFirstChild("AbyssArenaControl030")
 if not demo and a and a:GetAttribute("OwnedArena")==true and r and r:IsA("RemoteEvent") then return a,r end
end
local lastArenaRevision
local commandFeedback
local function command(action)
 local a,r=arena()
 if r then r:FireServer(action,action=="Start" and config or nil) end
end
local function log(msg)
 logList[#logList+1]=os.date("%H:%M:%S").."  "..msg
 if #logList>80 then table.remove(logList,1) end
 logDirty=true
end
local commandConnection
local connectedRemote
local function bindCommands()
 local _, remote=arena()
 if remote==connectedRemote then return end
 if commandConnection then commandConnection:Disconnect(); commandConnection=nil end
 connectedRemote=remote
 if remote then
  commandConnection=remote.OnClientEvent:Connect(function(action,message)
   commandFeedback=message
   log(action..": "..message)
   if refs.command then refs.command.Text=message end
  end)
 end
end
local function textOf(value) return value==nil and "Not Detected" or tostring(value) end
local function renderPage() end -- forward declaration
local function changeTab(t) active=t; renderPage() end
for i,t in ipairs(tabs) do navButtons[t]=button(nav,t,10,34+(i-1)*43,126,35,function() changeTab(t) end) end
label(nav,"OWNED ARENA\nREFERENCE CATALOG",10,350,126,58,11,C.muted)
local minimized=false
local mini
mini=button(top,"–",626,13,36,35,function()
 minimized=not minimized; body.Visible=not minimized; win.Size=UDim2.fromOffset(720,minimized and 65 or 500); mini.Text=minimized and "+" or "–"
end)
local closed=false
local function stopOnClose()
 if closed then return end
 closed=true
 command("Stop")
end
button(top,"X",669,13,36,35,function() stopOnClose(); gui:Destroy() end)
local dragging,dragStart,startPos,dragInput=false,nil,nil,nil
local connections={}
local function connect(signal,fn) local c=signal:Connect(fn); connections[#connections+1]=c; return c end
connect(top.InputBegan,function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
  dragging=true; dragStart=input.Position; startPos=win.Position; dragInput=input
 end
end)
connect(UIS.InputEnded,function(input) if input==dragInput then dragging=false; dragInput=nil end end)
connect(UIS.InputChanged,function(input)
 if not dragging then return end
 if (dragInput.UserInputType==Enum.UserInputType.Touch and input~=dragInput) or (dragInput.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.MouseMovement) then return end
 local d=input.Position-dragStart; win.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
end)
local demoProfiles={{FightingStyle="Combat",Fruit="Light",Sword="Katana"},{FightingStyle="Dark Leg",Fruit="Flame",Sword="Triple Katana"},{FightingStyle="Water Style",Fruit="Ice",Sword=nil}}
local function readProfile()
 if demo then return {level=demoLevel,sea=1,items=demoProfiles[demoIndex],source="DEMO — example data",available={"Katana","Triple Katana"}} end
 -- Explicitly opt-in, developer-owned data contract. No guesses about third-party internals.
 local p=player:FindFirstChild("AbyssPlayerProfile") or player:FindFirstChild("AbyssProfile")
 if not p or not p:IsA("Folder") or p:GetAttribute("SchemaVersion")~=1 then return {items={},available={},source="Authorized profile unavailable"} end
 local training=p:GetAttribute("OwnedArena")==true
 local level=p:GetAttribute(training and "ArenaLevel" or "Level"); local sea=p:GetAttribute("Sea")
 if type(level)~="number" or level~=level or level<0 or level%1~=0 then level=nil end
 if type(sea)~="number" or sea%1~=0 or sea<1 or sea>3 then sea=nil end
 local items={}; for _,key in ipairs(Keys) do items[key]=clean(p:GetAttribute(key)) end
 local available={}; local seen={}; local inv=p:FindFirstChild("AvailableSwords")
 if inv and inv:IsA("Folder") then
  for _,v in ipairs(inv:GetChildren()) do
   if v:IsA("StringValue") then local n=clean(v.Value); if n and not seen[n] then seen[n]=true; available[#available+1]=n end end
  end
  table.sort(available)
 end
 return {level=level,sea=sea,items=items,source=training and "Arena de teste • valores de treino" or "Perfil fornecido pelo projeto v1",available=available,referenceEligible=not training}
end
local function refreshLabels()
 if refs.source then refs.source.Text=profile.source end
 if refs.level then refs.level.Text=textOf(profile.level) end
 if refs.sea then refs.sea.Text=profile.sea==1 and "First Sea" or textOf(profile.sea) end
 for _,key in ipairs(Keys) do
  local n,status=classify(key,profile.items[key]); local r=refs[key]
  if r then r.name.Text=n; r.status.Text=status; r.status.TextColor3=status=="Catalog match" and C.green or C.warn end
 end
 if refs.available then refs.available.Text=#profile.available>0 and table.concat(profile.available,"  /  ") or "Not Detected" end
 local a=arena()
 if a then
  local revision=a:GetAttribute("ArenaRevision")
  local status=a:GetAttribute("ArenaStatus")
  if revision~=lastArenaRevision then
   lastArenaRevision=revision
   if status then log("Arena: "..status) end
  end
 end
 local q=demo and chooseQuest(profile.level,profile.sea) or nil
 if refs.recommendation then
  local reference=(demo or profile.referenceEligible) and chooseQuest(profile.level,profile.sea)
  refs.recommendation.Text=reference and ("Referência • "..reference.island.." / "..reference.name) or "Recomendação disponível para perfil First Sea ou demo"
 end
 if refs.command then refs.command.Text=a and (commandFeedback or "") or "" end
 if refs.statisticsSource then
  refs.statisticsSource.Text=a and "Arena de teste • progresso de treino" or (demo and "Demo local • valores simulados" or "Sessão indisponível")
 end
 if refs.target then refs.target.Text=q and q.name or "Not Detected"; refs.island.Text=q and (q.island.." | Quest level "..q.level) or "First Sea level and profile required" end
 if refs.progress then refs.progress.Text=q and string.format("Simulated quest: %d / %d",sim.progress,q.count) or "No quest available" end
 if refs.toggle then refs.toggle.Text=sim.running and "Stop Auto Farm (demo)" or "Start Auto Farm (demo)" end
 if refs.completed then refs.completed.Text=tostring(sim.completed) end
 if refs.ticks then refs.ticks.Text=tostring(sim.ticks) end
 if a then
  if refs.target then refs.target.Text=textOf(a:GetAttribute("ArenaTarget")); refs.island.Text="Owned test arena | "..textOf(a:GetAttribute("ArenaWeapon")); refs.progress.Text=string.format("HP %d/%d | Quest %d/%d",a:GetAttribute("ArenaHP") or 0,a:GetAttribute("ArenaMaxHP") or 0,a:GetAttribute("ArenaProgress") or 0,a:GetAttribute("ArenaGoal") or 0) end
  if refs.toggle then refs.toggle.Text=a:GetAttribute("ArenaRunning") and "Stop Auto Farm" or "Start Auto Farm" end
  if refs.arenaStatus then
   local phase=a:GetAttribute("ArenaPhase") or "Stopped"
   refs.arenaStatus.Text=phase.." • "..textOf(a:GetAttribute("ArenaStatus"))
  end
  if refs.target and refs.source then refs.source.Text="Arena de teste • progresso de treino" end
  if refs.completed then refs.completed.Text=tostring(a:GetAttribute("ArenaCompleted") or 0) end
  if refs.ticks then refs.ticks.Text=tostring(a:GetAttribute("ArenaAttacks") or 0) end
 elseif refs.arenaStatus then refs.arenaStatus.Text=demo and "Local demo only" or "Owned arena server unavailable" end
end
local function refreshProfile()
 bindCommands()
 local ok,new=pcall(readProfile)
 if not ok then new={items={},available={},source="Profile read error"} end
 if profile.source~=new.source then log(new.source) end
 if profile.level~=new.level then log("Level: "..textOf(new.level)) end
 for _,k in ipairs(Keys) do if profile.items[k]~=new.items[k] then local n,st=classify(k,new.items[k]); log(Titles[k]..": "..n.." ("..st..")") end end
 if table.concat(profile.available,"\n")~=table.concat(new.available,"\n") then log("Available swords updated") end
 profile=new
 local q=demo and chooseQuest(profile.level,profile.sea) or nil
 if sim.target~=q then sim.target=q; sim.progress=0; sim.running=false; if q then log("Quest recommendation: "..q.name) end end
 refreshLabels()
end
local function section(title,subtitle)
 label(page,title,0,0,515,31,23,C.text,true)
 label(page,subtitle,0,31,515,26,12,C.muted)
end
local function itemCard(key,y)
 local card=frame(page,0,y,516,80,C.panel)
 label(card,Titles[key],14,6,488,18,11,C.muted,true)
 refs[key]={name=label(card,"Not Detected",14,25,488,29,20,C.text,true),status=label(card,"Unavailable",14,54,488,18,11,C.warn)}
end
local function stat(title,y)
 local card=frame(page,0,y,516,68,C.panel); label(card,title,14,7,488,18,11,C.muted,true); return label(card,"0",14,27,488,32,22,C.text,true)
end
local function resetSim() sim.running=false; sim.progress=0; sim.completed=0; sim.ticks=0; log("Local simulation reset"); refreshLabels() end
renderPage=function()
 for t,b in pairs(navButtons) do b.BackgroundColor3=t==active and C.accent or C.soft end
 if page then page:Destroy() end
 refs={}; page=make("Frame",content,{Size=UDim2.fromOffset(526,420),BackgroundTransparency=1}); content.CanvasPosition=Vector2.new(0,0)
 local height=420
 if active=="Dashboard" then
  section("Overview","Player summary / read-only")
  local card=frame(page,0,62,516,88,C.panel)
  label(card,"PLAYER LEVEL",14,5,220,20,11,C.muted,true); refs.level=label(card,"",14,24,220,34,24,C.text,true)
  label(card,"REGION",260,5,242,20,11,C.muted,true); refs.sea=label(card,"",260,24,242,34,18,C.text,true)
  refs.source=label(card,"",14,60,488,20,11,C.warn)
  for i,key in ipairs(Keys) do itemCard(key,160+(i-1)*88) end
 elseif active=="Misc" then
  section("Miscellaneous","Fighting style / fruit / sword")
  refs.source=label(page,"",0,56,516,22,12,C.warn)
  for i,key in ipairs(Keys) do itemCard(key,84+(i-1)*88) end
  local card=frame(page,0,350,516,105,C.panel); label(card,"AVAILABLE SWORDS (NOT NECESSARILY EQUIPPED)",14,5,488,30,11,C.muted,true)
  refs.available=label(card,"",14,36,488,60,14,C.text)
  button(page,"Refresh profile",0,465,516,34,function() refreshProfile(); log("Manual refresh") end)
  height=510
 elseif active=="Auto Farm" then
  section("Auto Farm","Owned arena / server-controlled test")
  refs.source=label(page,"",0,56,516,23,12,C.warn)
  local card=frame(page,0,85,516,145,C.panel)
  label(card,"CURRENT TARGET",14,8,488,20,11,C.muted,true)
  refs.target=label(card,"",14,30,488,36,24,C.text,true); refs.island=label(card,"",14,68,488,30,13,C.muted); refs.progress=label(card,"",14,103,488,30,15,C.green,true)
  refs.toggle=button(page,"Start Auto Farm",0,242,516,42,function()
   local a=arena()
   if a then command(a:GetAttribute("ArenaRunning") and "Stop" or "Start")
   elseif demo and sim.target then sim.running=not sim.running; log(sim.running and "Local simulation started" or "Local simulation stopped"); refreshLabels()
   else log("Owned arena unavailable") end
  end,C.accent)
  button(page,"EMERGENCY STOP",0,292,252,38,function() command("Stop");sim.running=false;refreshLabels() end)
  button(page,"Reset session",264,292,252,38,function() command("Reset");resetSim() end)
  refs.arenaStatus=label(page,"",0,332,516,24,13,C.green)
  refs.command=label(page,"",0,354,516,20,12,C.warn)
  label(page,"WEAPON (applied on Start)",0,377,516,24,13,C.muted,true)
  for i,w in ipairs({"Melee","Fruit","Sword"}) do button(page,w, (i-1)*174,405,168,36,function() config.weapon=w;renderPage() end,config.weapon==w and C.accent or C.soft) end
  label(page,"SKILLS (arena mechanics only)",0,451,516,24,13,C.muted,true)
  for i,k in ipairs({"Z","X","C","V","F"}) do button(page,k,(i-1)*104,479,96,36,function() config.skills[k]=not config.skills[k];renderPage() end,config.skills[k] and C.accent or C.soft) end
  for i,t in ipairs({{"Auto Skills","autoSkills"},{"Auto Next Quest","autoNext"},{"Resume on return","resume"}}) do
   local key=t[2];button(page,t[1]..": "..(config[key] and "ON" or "OFF"),0,526+(i-1)*44,516,36,function() config[key]=not config[key];renderPage() end,config[key] and C.accent or C.soft)
  end
  label(page,"Stop and Start again to apply settings. No third-party game connection.",0,662,516,45,13,C.muted)
  height=715
 elseif active=="Quests" then
  section("First Sea quests","Previous reference catalog / not verified live")
  refs.recommendation=label(page,"",0,57,516,31,12,C.muted)
  local y=94
  for _,z in ipairs(zones) do
   label(page,z[1],0,y,516,25,15,C.accent,true); y=y+29
   for _,q in ipairs(z[2]) do label(page,string.format("Lv. %d  |  %s  |  %dx",q[1],q[2],q[3]),10,y,505,26,13,C.text); y=y+26 end
   y=y+10
  end
  height=y+8
 elseif active=="Statistics" then
  section("Session statistics","")
  refs.statisticsSource=label(page,"",0,31,515,26,12,C.muted)
  refs.completed=stat("QUESTS COMPLETED",65); refs.ticks=stat("ATTACKS / DEMO ACTIONS",145)
  button(page,"Reset session",0,230,516,40,function() command("Reset");resetSim() end)
 elseif active=="Settings" then
  section("Settings","Profile and demo controls")
  button(page,demo and "Demo mode: ON" or "Demo mode: OFF",0,65,516,42,function() command("Stop"); demo=not demo; commandFeedback=nil; resetSim(); refreshProfile(); renderPage() end,C.accent)
  button(page,"Switch example equipment",0,118,516,40,function() if demo then demoIndex=demoIndex%#demoProfiles+1; refreshProfile() else log("Enable demo mode first") end end)
  button(page,"Increase demo level +10",0,168,516,40,function() if demo then demoLevel=math.min(2249,demoLevel+10); refreshProfile() else log("Enable demo mode first") end end)
  label(page,"Demo mode uses fictional equipment and levels. Turn it off to read the developer-owned AbyssProfile folder.",0,222,516,62,14,C.muted)
  label(page,"Catalog: "..#Catalog.FightingStyle.." styles / "..#Catalog.Fruit.." fruits / "..#Catalog.Sword.." weapons",0,295,516,42,13,C.text)
 elseif active=="Logs" then
  section("System logs","Latest events / maximum 80 entries")
  button(page,"Clear logs",0,60,516,34,function() logList={}; renderPage() end)
  local y=103
  for i=#logList,1,-1 do label(page,logList[i],5,y,506,34,12,C.green); y=y+36 end
  height=math.max(420,y+10); logDirty=false
 end
 page.Size=UDim2.fromOffset(526,height); content.CanvasSize=UDim2.fromOffset(0,height); refreshLabels()
end
log("ABYSS v0.3.1 initialized")
refreshProfile(); renderPage()
local elapsed,simElapsed=0,0
connect(RunService.Heartbeat,function(dt)
 local cam=workspace.CurrentCamera
 if cam then local v=cam.ViewportSize; scale.Scale=math.min(1,v.X/740,v.Y/520) end
 elapsed=elapsed+dt
 if elapsed>=0.5 then elapsed=0; refreshProfile() end
 if demo and sim.running and sim.target then
  simElapsed=simElapsed+dt
  if simElapsed>=1 then
   simElapsed=0; sim.ticks=sim.ticks+1; sim.progress=sim.progress+1
   if sim.progress>=sim.target.count then sim.completed=sim.completed+1; log("Simulated quest complete: "..sim.target.name); sim.progress=0 end
   refreshLabels()
  end
 else simElapsed=0 end
 if active=="Logs" and logDirty then local y=content.CanvasPosition; renderPage(); content.CanvasPosition=y end
end)
gui.Destroying:Connect(function() stopOnClose(); if commandConnection then commandConnection:Disconnect() end; sim.running=false; for _,c in ipairs(connections) do c:Disconnect() end end)
