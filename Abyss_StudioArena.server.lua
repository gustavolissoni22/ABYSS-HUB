-- ABYSS HUB v0.1.6 | Physical training station in your own Studio place.
-- Script + Abyss_TrainingEngine ModuleScript in ServerScriptService.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players = game:GetService("Players")
local Storage = game:GetService("ServerScriptService")
local module = Storage:WaitForChild("Abyss_TrainingEngine", 10)
if not module or not module:IsA("ModuleScript") then
    warn("[ABYSS] Missing server training engine")
    return
end
local Engine = require(module)
local C = {green=Color3.fromRGB(0,255,119), dark=Color3.fromRGB(8,12,9), muted=Color3.fromRGB(110,140,120), red=Color3.fromRGB(255,100,100)}
local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local folder=make("Folder",workspace,{Name="AbyssTrainingStations"})
local sessions,slots={},{}
local function allocate()
    local i=1
    while slots[i] do i=i+1 end
    slots[i]=true
    return i
end
local function render(s)
    local state=s.state
    s.prompt.ActionText=state.running and "Stop training" or "Start training"
    s.body.Color=state.hp==0 and C.red or C.green
    s.bar.Size=UDim2.fromScale(state.hp/100,1)
    s.label.Text=string.format("ABYSS HUB | TRAINING\n%s | HP %d/100\nLEVEL %d | XP %d/100 | WINS %d",state.running and "ACTIVE" or "STANDBY",state.hp,state.level,state.xp,state.wins)
end
local function nearStation(player,s)
    local char=player.Character
    local root=char and char:FindFirstChild("HumanoidRootPart")
    local h=char and char:FindFirstChildOfClass("Humanoid")
    return root and root:IsA("BasePart") and h and h.Health>0 and (root.Position-s.console.Position).Magnitude<=14
end
local function remove(player)
    local s=sessions[player]
    if not s then return end
    Engine.setRunning(s.state,false)
    s.connection:Disconnect()
    s.model:Destroy()
    slots[s.slot]=nil
    sessions[player]=nil
end
local function add(player)
    if sessions[player] then return end
    local slot=allocate()
    local p=Vector3.new((slot-1)*24,0,-12)
    local model=make("Model",folder,{Name="Training_"..player.UserId})
    local function part(name,size,offset,color)
        return make("Part",model,{Name=name,Size=size,Position=p+offset,Anchored=true,Color=color,TopSurface=Enum.SurfaceType.Smooth,BottomSurface=Enum.SurfaceType.Smooth})
    end
    part("Platform",Vector3.new(16,1,16),Vector3.new(0,.5,0),C.dark)
    local body=part("TrainingDummy",Vector3.new(3,4,2),Vector3.new(0,3,0),C.green)
    part("Head",Vector3.new(2,2,2),Vector3.new(0,6,0),C.muted)
    local console=part("Console",Vector3.new(3,2,2),Vector3.new(0,2,6),C.muted)
    local prompt=make("ProximityPrompt",console,{ObjectText="ABYSS Training",ActionText="Start training",MaxActivationDistance=12,HoldDuration=.2,RequiresLineOfSight=false})
    local board=make("BillboardGui",body,{Size=UDim2.fromOffset(300,95),StudsOffset=Vector3.new(0,5,0),AlwaysOnTop=true,MaxDistance=60})
    local label=make("TextLabel",board,{Size=UDim2.fromScale(1,.8),BackgroundColor3=C.dark,TextColor3=C.green,Font=Enum.Font.Code,TextSize=15,TextWrapped=true})
    local track=make("Frame",board,{Position=UDim2.fromScale(0,.85),Size=UDim2.fromScale(1,.12),BackgroundColor3=C.muted,BorderSizePixel=0})
    local bar=make("Frame",track,{Size=UDim2.fromScale(1,1),BackgroundColor3=C.green,BorderSizePixel=0})
    local s={slot=slot,model=model,body=body,console=console,prompt=prompt,label=label,bar=bar,state=Engine.new(),elapsed=0}
    sessions[player]=s
    s.connection=prompt.Triggered:Connect(function(actor)
        if actor~=player or not nearStation(actor,s) then return end
        Engine.setRunning(s.state,not s.state.running)
        s.elapsed=0
        render(s)
    end)
    render(s)
end
Players.PlayerAdded:Connect(add)
Players.PlayerRemoving:Connect(remove)
for _,player in ipairs(Players:GetPlayers()) do add(player) end
RunService.Heartbeat:Connect(function(dt)
    for player,s in pairs(sessions) do
        if s.state.running then
            if not nearStation(player,s) then
                Engine.setRunning(s.state,false); s.elapsed=0; render(s)
            else
                s.elapsed=s.elapsed+dt
                if s.elapsed>=.5 then
                    s.elapsed=0; Engine.step(s.state); render(s)
                end
            end
        end
    end
end)
