-- ABYSS HUB | v0.1.4 | Studio-only entity inspector
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players = game:GetService("Players")
local Tags = game:GetService("CollectionService")
local player = Players.LocalPlayer
if not player then return end
local pg = player:WaitForChild("PlayerGui", 10)
if not pg then return end
for _, name in ipairs({"AbyssStudioUI", "AbyssStudioMonitor", "AbyssStudioInspector"}) do
    local old = pg:FindFirstChild(name)
    if old then old:Destroy() end
end
local C = {bg=Color3.fromRGB(8,12,9), panel=Color3.fromRGB(16,26,20), green=Color3.fromRGB(0,255,119), muted=Color3.fromRGB(135,160,145), text=Color3.fromRGB(230,245,235)}
local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local gui=make("ScreenGui",pg,{Name="AbyssStudioInspector",ResetOnSpawn=false})
local win=make("Frame",gui,{Size=UDim2.fromOffset(460,330),Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true})
make("UICorner",win,{CornerRadius=UDim.new(0,10)})
make("UIStroke",win,{Color=C.green,Transparency=.65})
local scale=make("UIScale",win,{Scale=1})
local function control(class,name,text,x,y,w,h,color,size)
    return make(class,win,{Name=name,Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.panel,BackgroundTransparency=class=="TextLabel" and 1 or 0,BorderSizePixel=0,TextColor3=color,TextSize=size,Font=Enum.Font.Code,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function label(name,text,x,y,w,h,color,size)
    return control("TextLabel",name,text,x,y,w,h,color,size)
end
local function button(name,text,x,y,w,h)
    return control("TextButton",name,text,x,y,w,h,C.green,14)
end
label("Title","ABYSS HUB // v0.1.4",16,8,370,28,C.green,20)
label("Subtitle","STUDIO ENTITY INSPECTOR",16,38,370,20,C.muted,12)
local mini=button("Minimize","-",412,12,32,28)
local status=label("Status","STANDBY",16,68,428,24,C.muted,14)
local toggle=button("Toggle","START MONITOR",16,100,428,34)
local prev=button("Previous","< PREV",16,148,96,32)
local index=label("Index","0 / 0",116,148,228,32,C.text,14)
local nextButton=button("Next","NEXT >",348,148,96,32)
local title=label("Entity","No test NPC selected",16,192,428,26,C.green,17)
local hp=label("Health","HP: --",16,226,428,22,C.text,14)
local track=make("Frame",win,{Position=UDim2.fromOffset(16,256),Size=UDim2.fromOffset(428,10),BackgroundColor3=C.panel,BorderSizePixel=0})
local fill=make("Frame",track,{Size=UDim2.fromScale(0,1),BackgroundColor3=C.green,BorderSizePixel=0})
label("Footer","READ-ONLY / TAG: AbyssTestNPC",16,286,428,24,C.muted,12)
local rows,selected={},nil
local running,elapsed,collapsed=false,0,false
local function snapshot()
    local list={}
    for _,model in ipairs(Tags:GetTagged("AbyssTestNPC")) do
        if model:IsA("Model") and model:IsDescendantOf(workspace) and not Players:GetPlayerFromCharacter(model) then
            local h=model:FindFirstChildOfClass("Humanoid")
            if h and h.MaxHealth>0 then
                list[#list+1]={model=model,name=model.Name,hp=math.max(0,math.min(h.Health,h.MaxHealth)),max=h.MaxHealth}
            end
        end
    end
    table.sort(list,function(a,b) return a.name<b.name end)
    return list
end
local function selectedIndex()
    for i,r in ipairs(rows) do if r.model==selected then return i end end
    return 0
end
local function render()
    local i=selectedIndex()
    index.Text=string.format("%d / %d",i,#rows)
    local r=rows[i]
    title.Text=r and r.name or "No test NPC selected"
    hp.Text=r and string.format("HP: %.0f / %.0f | %s",r.hp,r.max,r.hp>0 and "ALIVE" or "DEAD") or "HP: --"
    fill.Size=UDim2.fromScale(r and r.hp/r.max or 0,1)
end
local function stop(message)
    running=false; elapsed=0; status.Text=message; toggle.Text="START MONITOR"
end
local function refresh()
    local ok,result=pcall(snapshot)
    if not ok then
        stop("ERROR: scan failed"); rows={}; selected=nil; render(); warn(tostring(result)); return
    end
    rows=result
    if selectedIndex()==0 then selected=nil end
    render()
end
local function step(delta)
    if not running or #rows==0 then return end
    local i=selectedIndex()
    if i==0 then i=delta>0 and 1 or #rows else i=((i-1+delta)%#rows)+1 end
    selected=rows[i].model
    render()
end
prev.Activated:Connect(function() step(-1) end)
nextButton.Activated:Connect(function() step(1) end)
toggle.Activated:Connect(function()
    if running then stop("STOPPED"); return end
    running=true; status.Text="LIVE"; toggle.Text="STOP MONITOR"; refresh()
end)
mini.Activated:Connect(function()
    collapsed=not collapsed; win.Size=UDim2.fromOffset(460,collapsed and 64 or 330); mini.Text=collapsed and "+" or "-"
end)
local heartbeat=RunService.Heartbeat:Connect(function(dt)
    local camera=workspace.CurrentCamera
    if camera then local v=camera.ViewportSize; scale.Scale=math.min(1,v.X/480,v.Y/350) end
    if not running then return end
    elapsed=elapsed+dt
    if elapsed>=.5 then elapsed=0; refresh() end
end)
gui.Destroying:Connect(function() running=false; heartbeat:Disconnect() end)
