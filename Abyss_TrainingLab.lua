-- ABYSS HUB v0.1.5 | LocalScript in StarterPlayerScripts, Studio only.
-- Install Abyss_TrainingEngine as a ModuleScript in ReplicatedStorage.
-- This laboratory uses simulated HP and XP, not actual game entities.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
if not player then return end
local pg = player:WaitForChild("PlayerGui", 10)
local module = Storage:WaitForChild("Abyss_TrainingEngine", 10)
if not pg or not module or not module:IsA("ModuleScript") then
    warn("[ABYSS] Missing PlayerGui or Abyss_TrainingEngine ModuleScript")
    return
end
local ok, Engine = pcall(require, module)
if not ok then warn("[ABYSS] " .. tostring(Engine)); return end
for _,name in ipairs({"AbyssStudioUI", "AbyssStudioMonitor", "AbyssStudioInspector", "AbyssTrainingLab"}) do
    local old=pg:FindFirstChild(name)
    if old then old:Destroy() end
end
local C={bg=Color3.fromRGB(8,12,9),panel=Color3.fromRGB(16,26,20),green=Color3.fromRGB(0,255,119),muted=Color3.fromRGB(135,160,145),text=Color3.fromRGB(230,245,235)}
local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local gui=make("ScreenGui",pg,{Name="AbyssTrainingLab",ResetOnSpawn=false})
local win=make("Frame",gui,{Size=UDim2.fromOffset(460,310),Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true})
make("UICorner",win,{CornerRadius=UDim.new(0,10)})
make("UIStroke",win,{Color=C.green,Transparency=.65})
local scale=make("UIScale",win,{Scale=1})
local function control(class,text,x,y,w,h,color,size)
    return make(class,win,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.panel,BackgroundTransparency=class=="TextLabel" and 1 or 0,BorderSizePixel=0,TextColor3=color,Font=Enum.Font.Code,TextSize=size})
end
local function label(text,x,y,w,h,color,size) return control("TextLabel",text,x,y,w,h,color,size) end
local function button(text,x,y,w,h) return control("TextButton",text,x,y,w,h,C.green,14) end
label("ABYSS HUB // v0.1.5",12,8,380,30,C.green,20)
label("STUDIO TRAINING LAB | SIMULATION",12,38,380,20,C.muted,12)
local mini=button("-",412,12,32,28)
local toggle=button("START TRAINING",16,70,282,36)
local reset=button("RESET",310,70,134,36)
local stats=label("",16,120,428,26,C.green,16)
local hp=label("",16,154,428,24,C.text,14)
local track=make("Frame",win,{Position=UDim2.fromOffset(16,182),Size=UDim2.fromOffset(428,12),BackgroundColor3=C.panel,BorderSizePixel=0})
local fill=make("Frame",track,{Size=UDim2.fromScale(1,1),BackgroundColor3=C.green,BorderSizePixel=0})
local xp=label("",16,208,428,24,C.text,14)
local status=label("",16,252,428,24,C.muted,14)
local s=Engine.new()
local elapsed,collapsed=0,false
local function render()
    toggle.Text=s.running and "STOP TRAINING" or "START TRAINING"
    stats.Text=string.format("LEVEL %d | WINS %d",s.level,s.wins)
    hp.Text=string.format("TRAINING DUMMY | HP %d / 100",s.hp)
    fill.Size=UDim2.fromScale(s.hp/100,1)
    xp.Text=string.format("XP %d / 100",s.xp)
    status.Text=s.running and (s.hp==0 and "RESPAWNING" or "SIMULATION RUNNING") or "STANDBY"
end
toggle.Activated:Connect(function() Engine.setRunning(s,not s.running); elapsed=0; render() end)
reset.Activated:Connect(function() Engine.reset(s); elapsed=0; render() end)
mini.Activated:Connect(function() collapsed=not collapsed; win.Size=UDim2.fromOffset(460,collapsed and 64 or 310); mini.Text=collapsed and "+" or "-" end)
local heartbeat=RunService.Heartbeat:Connect(function(dt)
    local camera=workspace.CurrentCamera
    if camera then local v=camera.ViewportSize; scale.Scale=math.min(1,v.X/480,v.Y/330) end
    if not s.running then return end
    elapsed=elapsed+dt
    if elapsed>=0.5 then elapsed=0; Engine.step(s); render() end
end)
gui.Destroying:Connect(function() Engine.setRunning(s,false); heartbeat:Disconnect() end)
render()
