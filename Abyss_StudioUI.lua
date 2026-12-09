-- ABYSS HUB | v0.1.2 | Studio diagnostics UI
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end
local Players = game:GetService("Players")
local Tags = game:GetService("CollectionService")
local player = Players.LocalPlayer
if not player then return end
local pg = player:WaitForChild("PlayerGui", 10)
if not pg then return end
local old = pg:FindFirstChild("AbyssStudioUI")
if old then old:Destroy() end
local C = {bg=Color3.fromRGB(8,12,9), panel=Color3.fromRGB(16,26,20), green=Color3.fromRGB(0,255,119), muted=Color3.fromRGB(135,160,145), text=Color3.fromRGB(230,245,235)}
local function make(class, parent, props)
    local o = Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local gui = make("ScreenGui",pg,{Name="AbyssStudioUI",ResetOnSpawn=false})
local window = make("Frame",gui,{Size=UDim2.fromOffset(440,360),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true})
make("UICorner",window,{CornerRadius=UDim.new(0,10)})
make("UIStroke",window,{Color=C.green,Transparency=0.65})
local scale = make("UIScale",window,{Scale=1})
local function fit()
    local camera=workspace.CurrentCamera
    if camera then local v=camera.ViewportSize; scale.Scale=math.min(1, v.X/460, v.Y/380) end
end
fit()
local function label(parent, text, x,y,w,h,color,size)
    return make("TextLabel",parent,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,TextColor3=color,TextSize=size,Font=Enum.Font.Code,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(text,x,y,w,h)
    local b=make("TextButton",window,{Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.panel,TextColor3=C.green,Font=Enum.Font.Code,TextSize=14,BorderSizePixel=0})
    make("UICorner",b,{CornerRadius=UDim.new(0,5)})
    return b
end
label(window,"ABYSS HUB // v0.1.2",16,8,350,30,C.green,20)
label(window,"STUDIO DIAGNOSTICS",16,38,360,22,C.muted,12)
local mini=button("-",392,12,32,28)
local status=label(window,"STATUS: READY",16,70,408,26,C.green,14)
local scan=button("SCAN TEST NPCs",16,108,408,36)
local output=make("TextLabel",window,{Position=UDim2.fromOffset(16,156),Size=UDim2.fromOffset(408,188),BackgroundColor3=C.panel,BorderSizePixel=0,Text="Awaiting scan...",TextColor3=C.text,Font=Enum.Font.Code,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true})
make("UIPadding",output,{PaddingTop=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
local function scanTestNPCs()
    local count=0
    for _,model in ipairs(Tags:GetTagged("AbyssTestNPC")) do
        if model:IsA("Model") and model:IsDescendantOf(workspace) and not Players:GetPlayerFromCharacter(model) then
            local humanoid=model:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health>0 then count=count+1 end
        end
    end
    return count
end
scan.Activated:Connect(function()
    local ok,result=pcall(scanTestNPCs)
    if ok then
        status.Text="STATUS: COMPLETE"
        output.Text=string.format("[OK] Scan complete\n[INFO] Active test NPCs: %d\n[INFO] Read-only diagnostics",result)
    else
        status.Text="STATUS: ERROR"
        output.Text="[ERROR] "..tostring(result)
        warn("[ABYSS] "..tostring(result))
    end
end)
local collapsed=false
mini.Activated:Connect(function()
    collapsed=not collapsed
    window.Size=UDim2.fromOffset(440,collapsed and 64 or 360)
    mini.Text=collapsed and "+" or "-"
end)
