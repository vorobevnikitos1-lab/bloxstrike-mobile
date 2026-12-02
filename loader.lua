-- BloxStrike Mobile v2. Standard APIs; custom game internals unverified.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local me = Players.LocalPlayer
assert(me, "BloxStrike: run on the client")
local playerGui = me:WaitForChild("PlayerGui", 20)
assert(playerGui, "BloxStrike: PlayerGui unavailable")
local NAME, BIND = "BloxStrikeMobileTools", "BloxStrikeMobileAim"
local old = playerGui:FindFirstChild(NAME)
if old then old:Destroy() end
Run:UnbindFromRenderStep(BIND)
local cfg = {esp=true, aim=false, teams=true, visible=true, radius=180, speed=20}
local connections, visuals, targets = {}, {}, {}
local stopped, targetName, lastError = false, "--", nil
local stats = {players=0, models=0, enemies=0, screen=0}
local function make(class, properties, parent)
    local o = Instance.new(class)
    for k,v in pairs(properties) do o[k] = v end
    o.Parent = parent
    return o
end
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end
local gui = make("ScreenGui", {
    Name=NAME, ResetOnSpawn=false, IgnoreGuiInset=true, DisplayOrder=10000,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
}, playerGui)
local function rounded(o, radius)
    make("UICorner", {CornerRadius=UDim.new(0,radius or 12)}, o)
end
local colors = {
    bg=Color3.fromRGB(17,21,30), row=Color3.fromRGB(29,35,48),
    text=Color3.fromRGB(237,242,252), muted=Color3.fromRGB(148,162,183),
    accent=Color3.fromRGB(89,214,178), off=Color3.fromRGB(65,74,92),
}
local panel = make("Frame", {
    Name="Menu", Position=UDim2.fromOffset(18,55), Size=UDim2.fromOffset(304,430),
    BackgroundColor3=colors.bg, BorderSizePixel=0,
}, gui)
rounded(panel,16)
make("UIStroke", {Color=Color3.fromRGB(56,70,91), Thickness=1}, panel)
local scale = make("UIScale", {Scale=1}, panel)
local header = make("Frame", {Name="DragHandle", Active=true,
    BackgroundTransparency=1, Size=UDim2.new(1,-90,0,58)}, panel)
local function label(parent,text,x,y,w,h,size,color)
    return make("TextLabel", {BackgroundTransparency=1,Text=text,
        Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h),
        Font=Enum.Font.Gotham, TextSize=size or 13, TextColor3=color or colors.text,
        TextXAlignment=Enum.TextXAlignment.Left, TextWrapped=true}, parent)
end
label(header,"BLOXSTRIKE",16,7,190,27,19,colors.text).Font=Enum.Font.GothamBold
label(header,"MOBILE  /  v2",16,33,190,18,10,colors.accent)
local function button(parent,name,text,x,y,w,h,callback)
    local b = make("TextButton", {Name=name,Text=text,Position=UDim2.fromOffset(x,y),
        Size=UDim2.fromOffset(w,h), BackgroundColor3=colors.row, BorderSizePixel=0,
        TextColor3=colors.text, Font=Enum.Font.GothamBold, TextSize=13}, parent)
    rounded(b,9)
    connect(b.Activated,callback)
    return b
end
local launcher
local function hide()
    panel.Visible=false
    launcher.Visible=true
end
button(panel,"Minimize","-",222,15,32,30,hide)
button(panel,"Close","X",260,15,30,30,hide)
launcher = button(gui,"OpenMenu","BS",18,95,48,48,function()
    panel.Visible=true
    launcher.Visible=false
end)
launcher.BackgroundColor3=colors.bg
launcher.TextColor3=colors.accent
launcher.Visible=false
local ring = make("Frame", {Name="FOV",AnchorPoint=Vector2.new(0.5,0.5),
    Position=UDim2.fromScale(0.5,0.5), BackgroundTransparency=1,
    Size=UDim2.fromOffset(360,360), Visible=false}, gui)
make("UICorner",{CornerRadius=UDim.new(0.5,0)},ring)
make("UIStroke",{Color=colors.accent,Thickness=1,Transparency=0.35},ring)
local switches = {}
local refresh
local function toggle(key,title,description,y)
    local row = make("Frame", {BackgroundColor3=colors.row, BorderSizePixel=0,
        Position=UDim2.fromOffset(12,y),Size=UDim2.fromOffset(280,48)},panel)
    rounded(row,10)
    label(row,title,10,4,192,20,13)
    label(row,description,10,25,192,16,10,colors.muted)
    switches[key]=button(row,key,"",212,9,58,30,function()
        cfg[key]=not cfg[key]
        refresh()
    end)
end
toggle("esp","ESP","Outline + name + distance",66)
toggle("aim","AIM","Camera aim inside the circle",120)
toggle("teams","TEAM CHECK","Exclude known teammates",174)
toggle("visible","VISIBLE ONLY","Check walls before aiming",228)
local fovButton = button(panel,"Radius","",12,289,136,32,function()
    cfg.radius=cfg.radius==180 and 260 or cfg.radius==260 and 340 or 180
    refresh()
end)
local diagnostic = false
button(panel,"Diagnostics","DIAGNOSTICS",156,289,136,32,function()
    diagnostic=not diagnostic
end)
local status = label(panel,"Starting...",14,329,276,51,11,colors.muted)
button(panel,"Unload","UNLOAD / STOP",12,387,280,30,function() gui:Destroy() end)
refresh=function()
    for key,b in pairs(switches) do
        b.Text=cfg[key] and "ON" or "OFF"
        b.BackgroundColor3=cfg[key] and colors.accent or colors.off
        b.TextColor3=cfg[key] and colors.bg or colors.text
    end
    fovButton.Text="FOV  "..cfg.radius.." px"
    ring.Size=UDim2.fromOffset(cfg.radius*2,cfg.radius*2)
    ring.Visible=cfg.aim
    for _,v in pairs(visuals) do
        v.highlight.Enabled=cfg.esp
        v.billboard.Enabled=cfg.esp
    end
end
-- Drag only the title bar; touch scrolling/buttons remain independent.
local dragInput, dragStart, panelStart
connect(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.Touch
        or input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragInput=input
        dragStart=input.Position
        panelStart=panel.Position
    end
end)
local function fit()
    local camera=workspace.CurrentCamera
    if not camera then return end
    local size=camera.ViewportSize
    scale.Scale=math.clamp(math.min(1,(size.X-24)/304,(size.Y-30)/430),0.25,1)
    local x=math.clamp(panel.Position.X.Offset,4,math.max(4,size.X-304*scale.Scale-4))
    local y=math.clamp(panel.Position.Y.Offset,4,math.max(4,size.Y-430*scale.Scale-4))
    panel.Position=UDim2.fromOffset(x,y)
end
connect(Input.InputChanged,function(input)
    if dragInput and (input==dragInput or
        (dragInput.UserInputType==Enum.UserInputType.MouseButton1
        and input.UserInputType==Enum.UserInputType.MouseMovement)) then
        local delta=input.Position-dragStart
        panel.Position=UDim2.fromOffset(panelStart.X.Offset+delta.X,panelStart.Y.Offset+delta.Y)
        fit()
    end
end)
connect(Input.InputEnded,function(input)
    if input==dragInput then dragInput=nil end
end)
local function valid(model)
    return model and model:IsA("Model") and model:IsDescendantOf(workspace)
end
local function alive(model)
    local h=model:FindFirstChildWhichIsA("Humanoid",true)
    if h and h.Health<=0 then return false end
    local health=model:GetAttribute("Health")
    return model:GetAttribute("Dead")~=true and (type(health)~="number" or health>0)
end
local function aimPart(model)
    for _,name in ipairs({"Head","head","HeadHitbox","HumanoidRootPart","UpperTorso","Torso"}) do
        local p=model:FindFirstChild(name,true)
        if p and p:IsA("BasePart") then return p end
    end
    return model.PrimaryPart
end
-- Associate fallback models only with an actual player identity.
local fallback, lastIndex = {}, -math.huge
local modelPool={}
for _,item in ipairs(workspace:GetDescendants()) do
    if item:IsA("Model") then modelPool[item]=true end
end
connect(workspace.DescendantAdded,function(item)
    if item:IsA("Model") then modelPool[item]=true;lastIndex=-math.huge end
end)
connect(workspace.DescendantRemoving,function(item) modelPool[item]=nil end)
local function indexModels(roster)
    local names, ids, found, scores = {}, {}, {}, {}
    for _,p in ipairs(roster) do names[p.Name]=p; ids[tostring(p.UserId)]=p end
    for m in pairs(modelPool) do
        if valid(m) then
            local owner,score=nil,0
            for _,key in ipairs({"UserId","PlayerUserId","OwnerUserId","PlayerId"}) do
                local value=m:GetAttribute(key)
                if value~=nil and ids[tostring(value)] then owner=ids[tostring(value)];score=3;break end
            end
            if not owner then owner=names[m.Name] or ids[m.Name];score=1 end
            if not owner then
                local link=m:FindFirstChild("Player") or m:FindFirstChild("Owner")
                if link and link:IsA("ObjectValue") and link.Value and link.Value:IsA("Player") then
                    owner=link.Value;score=4
                end
            end
            if owner and alive(m) and aimPart(m) and score>(scores[owner] or 0) then
                found[owner]=m;scores[owner]=score
            end
        end
    end
    return found
end
local function resolve(p)
    if valid(p.Character) and alive(p.Character) and aimPart(p.Character) then return p.Character end
    local c=fallback[p]
    if valid(c) and alive(c) and aimPart(c) then return c end
end
local function teamKey(p,c)
    -- Explicit attributes take precedence over a lobby Team shared by everyone.
    for _,key in ipairs({"TeamId","TeamID","Team","Side","Faction"}) do
        local value=p:GetAttribute(key)
        if value==nil and c then value=c:GetAttribute(key) end
        if value~=nil and tostring(value)~="" then return key..":"..tostring(value) end
    end
    if p.Team and not p.Neutral then return "Team:"..p.Team.Name end
end
local function remove(p)
    local v=visuals[p]
    if v then v.highlight:Destroy();v.billboard:Destroy();visuals[p]=nil end
end
local function showError(area,err)
    local message=area..": "..tostring(err)
    if lastError~=message then warn("BloxStrike v2 | "..message) end
    lastError=message
end
local function rebuild()
    local roster=Players:GetPlayers()
    if os.clock()-lastIndex>=2 then
        fallback=indexModels(roster)
        lastIndex=os.clock()
    end
    local localModel=resolve(me)
    local ownTeam=teamKey(me,localModel)
    local nextTargets,keep={},{}
    stats.players,stats.models,stats.enemies=#roster-1,0,0
    for _,p in ipairs(roster) do
        if p~=me then
            local model=resolve(p)
            if model then
                stats.models=stats.models+1
                local theirTeam=teamKey(p,model)
                local teammate=ownTeam and theirTeam and ownTeam==theirTeam
                if not cfg.teams or not teammate then
                    local part=aimPart(model)
                    table.insert(nextTargets,{player=p,model=model,part=part})
                    keep[p]=true
                    local v=visuals[p]
                    if v and v.model~=model then remove(p);v=nil end
                    if cfg.esp and not v then
                        local h=make("Highlight",{Name="BS_ESP",Adornee=model,
                            DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,
                            FillColor=Color3.fromRGB(255,83,117),FillTransparency=0.7,
                            OutlineColor=Color3.fromRGB(255,185,201),OutlineTransparency=0},model)
                        local b=make("BillboardGui",{Name="BS_Label",Adornee=part,
                            AlwaysOnTop=true,Size=UDim2.fromOffset(180,28),
                            StudsOffset=Vector3.new(0,2,0)},gui)
                        local t=label(b,"",0,0,180,28,12,colors.text)
                        t.TextXAlignment=Enum.TextXAlignment.Center
                        t.TextStrokeTransparency=0.25
                        v={model=model,highlight=h,billboard=b,text=t};visuals[p]=v
                    end
                    if v then
                        v.highlight.Enabled=cfg.esp;v.billboard.Enabled=cfg.esp
                        v.billboard.Adornee=part
                        local camera=workspace.CurrentCamera
                        local distance=camera and math.floor((camera.CFrame.Position-part.Position).Magnitude) or 0
                        v.text.Text=p.DisplayName.."  |  "..distance.." st"
                    end
                end
            end
        end
    end
    for p in pairs(visuals) do if not keep[p] then remove(p) end end
    targets=nextTargets
    stats.enemies=#targets
end
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
params.IgnoreWater=true
local function canSee(camera,target)
    local excluded={camera}
    local own=resolve(me)
    if own then table.insert(excluded,own) end
    params.FilterDescendantsInstances=excluded
    local pos=camera.CFrame.Position
    local hit=workspace:Raycast(pos,target.part.Position-pos,params)
    return not hit or hit.Instance:IsDescendantOf(target.model)
end
local function aim(dt)
    local camera=workspace.CurrentCamera
    if not camera then return end
    local best,distance=nil,cfg.radius
    local center=camera.ViewportSize*0.5
    stats.screen=0
    for _,t in ipairs(targets) do
        if valid(t.model) and t.part:IsDescendantOf(t.model) and alive(t.model) then
            local point,onScreen=camera:WorldToViewportPoint(t.part.Position)
            if onScreen and point.Z>0 then
                stats.screen=stats.screen+1
                local d=(Vector2.new(point.X,point.Y)-center).Magnitude
                if d<distance and (not cfg.visible or canSee(camera,t)) then best=t;distance=d end
            end
        end
    end
    targetName=best and best.player.DisplayName or "--"
    if cfg.aim and best then
        local pos=camera.CFrame.Position
        if (best.part.Position-pos).Magnitude>0.01 then
            camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(pos,best.part.Position),
                1-math.exp(-cfg.speed*math.min(dt,0.1)))
        end
    end
end
local function statusText()
    if lastError then return "ERROR: "..string.sub(lastError,1,160) end
    if diagnostic and stats.models==0 then
        local count=0
        for _ in pairs(modelPool) do count=count+1 end
        return "P:"..stats.players.." Models in world:"..count
            .."\nLocal Character: "..(me.Character and me.Character:GetFullName() or "nil")
    end
    if stats.models==0 then return "Players: "..stats.players.." | Models: 0\nNo linked character models. Open DIAGNOSTICS." end
    if cfg.teams and stats.enemies==0 then return "Models: "..stats.models.." | Targets: 0\nTry TEAM CHECK OFF (shared lobby team)." end
    if diagnostic then
        local sample=targets[1]
        return "P:"..stats.players.." M:"..stats.models.." E:"..stats.enemies.." Screen:"..stats.screen
            .."\n"..(sample and sample.model:GetFullName() or "No target")
    end
    return "Targets: "..stats.enemies.." | On screen: "..stats.screen.."\nAim: "..targetName
end
local function cleanup()
    if stopped then return end
    stopped=true
    Run:UnbindFromRenderStep(BIND)
    for _,c in ipairs(connections) do c:Disconnect() end
    for p in pairs(visuals) do remove(p) end
end
connect(gui.Destroying,cleanup)
local elapsed=0
connect(Run.Heartbeat,function(dt)
    if stopped then return end
    elapsed=elapsed+dt
    if elapsed<0.25 then return end
    elapsed=0
    local ok,err=pcall(rebuild)
    if not ok then showError("ESP",err) end
    fit()
    status.Text=statusText()
end)
Run:BindToRenderStep(BIND,Enum.RenderPriority.Last.Value+10,function(dt)
    if stopped then return end
    local ok,err=pcall(aim,dt)
    if not ok then cfg.aim=false;refresh();showError("AIM",err) end
end)
refresh()
fit()
print("BloxStrike Mobile v2 loaded. X hides; BS opens; UNLOAD stops.")
