-- ABYSS HUB | v0.1.3 | Studio-only live diagnostics
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players = game:GetService("Players")
local Tags = game:GetService("CollectionService")
local player = Players.LocalPlayer
if not player then return end
local pg = player:WaitForChild("PlayerGui", 10)
if not pg then return end
for _, name in ipairs({"AbyssStudioUI", "AbyssStudioMonitor"}) do
    local old = pg:FindFirstChild(name)
    if old then old:Destroy() end
end
local C = {bg=Color3.fromRGB(8,12,9), panel=Color3.fromRGB(16,26,20), green=Color3.fromRGB(0,255,119), muted=Color3.fromRGB(135,160,145), text=Color3.fromRGB(230,245,235), error=Color3.fromRGB(255,120,120)}
local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local gui=make("ScreenGui",pg,{Name="AbyssStudioMonitor",ResetOnSpawn=false})
local win=make("Frame",gui,{Size=UDim2.fromOffset(440,360),Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true})
make("UICorner",win,{CornerRadius=UDim.new(0,10)})
make("UIStroke",win,{Color=C.green,Transparency=.65})
local scale=make("UIScale",win,{Scale=1})
local function label(name,text,x,y,w,h,color,size)
    return make("TextLabel",win,{Name=name,Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,TextColor3=color,TextSize=size,Font=Enum.Font.Code,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(name,text,x,y,w,h)
    local b=make("TextButton",win,{Name=name,Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.panel,TextColor3=C.green,Font=Enum.Font.Code,TextSize=14,BorderSizePixel=0})
    make("UICorner",b,{CornerRadius=UDim.new(0,5)})
    return b
end
label("Title","ABYSS HUB // v0.1.3",16,8,350,30,C.green,20)
label("Subtitle","STUDIO LIVE MONITOR",16,38,360,20,C.muted,12)
local mini=button("Minimize","-",392,12,32,28)
local status=label("Status","STATUS: STANDBY",16,66,408,24,C.muted,14)
local toggle=button("Toggle","START MONITOR",16,98,408,34)
local stats=label("Stats","NPCs: -- | HP: --",16,142,408,24,C.green,14)
local output=make("TextLabel",win,{Name="Output",Text="Awaiting start...",Position=UDim2.fromOffset(16,174),Size=UDim2.fromOffset(408,170),BackgroundColor3=C.panel,BorderSizePixel=0,TextColor3=C.text,Font=Enum.Font.Code,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true})
make("UIPadding",output,{PaddingTop=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
local function snapshot()
    local rows,total,maxTotal={},0,0
    for _,model in ipairs(Tags:GetTagged("AbyssTestNPC")) do
        if model:IsA("Model") and model:IsDescendantOf(workspace) and not Players:GetPlayerFromCharacter(model) then
            local h=model:FindFirstChildOfClass("Humanoid")
            if h and h.MaxHealth>0 then
                local hp=math.max(0,math.min(h.Health,h.MaxHealth))
                total=total+hp
                maxTotal=maxTotal+h.MaxHealth
                rows[#rows+1]={name=model.Name,hp=hp,max=h.MaxHealth}
            end
        end
    end
    table.sort(rows,function(a,b) return a.name<b.name end)
    local lines={"[INFO] Tagged test NPCs only"}
    for i=1,math.min(#rows,5) do
        local r=rows[i]
        lines[#lines+1]=string.format("%s | %.0f/%.0f HP",r.name,r.hp,r.max)
    end
    if #rows>5 then lines[#lines+1]=string.format("... +%d more",#rows-5) end
    return string.format("NPCs: %d | HP: %s",#rows,maxTotal>0 and string.format("%.0f%%",100*total/maxTotal) or "--"),table.concat(lines,"\n")
end
local running,elapsed,collapsed=false,0,false
local function stop(message,color)
    running=false
    elapsed=0
    status.Text=message
    status.TextColor3=color
    toggle.Text="START MONITOR"
end
local function refresh()
    local ok,summary,details=pcall(snapshot)
    if not ok then
        stop("STATUS: ERROR",C.error)
        output.Text="[ERROR] "..tostring(summary)
        return
    end
    stats.Text=summary
    output.Text=details
end
toggle.Activated:Connect(function()
    if running then stop("STATUS: STOPPED",C.muted); return end
    running=true
    status.Text="STATUS: LIVE"
    status.TextColor3=C.green
    toggle.Text="STOP MONITOR"
    refresh()
end)
mini.Activated:Connect(function()
    collapsed=not collapsed
    win.Size=UDim2.fromOffset(440,collapsed and 64 or 360)
    mini.Text=collapsed and "+" or "-"
end)
local heartbeat=RunService.Heartbeat:Connect(function(dt)
    local camera=workspace.CurrentCamera
    if camera then
        local v=camera.ViewportSize
        scale.Scale=math.min(1,v.X/460,v.Y/380)
    end
    if not running then return end
    elapsed=elapsed+dt
    if elapsed>=0.5 then elapsed=0; refresh() end
end)
gui.Destroying:Connect(function() heartbeat:Disconnect(); running=false end)
