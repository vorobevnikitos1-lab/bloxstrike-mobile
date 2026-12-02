-- BloxStrike Mobile: ESP and camera aim.
-- Compatibility with BloxStrike/Delta has not been runtime-tested.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local me = Players.LocalPlayer
assert(me, "Run this script inside the game")
local parent = me:WaitForChild("PlayerGui", 15)
assert(parent, "PlayerGui unavailable")
local NAME, BIND = "BloxStrikeMobileTools", "BloxStrikeMobileAim"
local old = parent:FindFirstChild(NAME)
if old then old:Destroy() end
RunService:UnbindFromRenderStep(BIND)
local cfg = {esp=true, aim=false, teams=true, walls=true, radius=130, speed=16}
local gui = Instance.new("ScreenGui")
gui.Name = NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = parent
local folder = Instance.new("Folder")
folder.Name = NAME .. "_Highlights"
folder.Parent = workspace
local records, connections = {}, {}
local stopped = false
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(205, 304)
panel.Position = UDim2.new(0, 12, 0.5, -152)
panel.BackgroundColor3 = Color3.fromRGB(23,25,32)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0,12)
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-12,0,32)
title.Position = UDim2.fromOffset(6,3)
title.BackgroundTransparency = 1
title.Text = "BloxStrike | Mobile"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = panel
local ring = Instance.new("Frame")
ring.AnchorPoint = Vector2.new(0.5,0.5)
ring.Position = UDim2.fromScale(0.5,0.5)
ring.BackgroundTransparency = 1
ring.Parent = gui
Instance.new("UICorner",ring).CornerRadius = UDim.new(0.5,0)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(110,200,255)
stroke.Transparency = 0.35
stroke.Thickness = 1
stroke.Parent = ring
local function button(y, callback)
    local b = Instance.new("TextButton")
    b.Position = UDim2.fromOffset(10,y)
    b.Size = UDim2.new(1,-20,0,32)
    b.BackgroundColor3 = Color3.fromRGB(42,46,58)
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 13
    b.Font = Enum.Font.Gotham
    b.BorderSizePixel = 0
    b.Parent = panel
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,7)
    table.insert(connections,b.Activated:Connect(callback))
    return b
end
local espButton, aimButton, teamButton, wallButton, radiusButton
local function refresh()
    espButton.Text = "ESP: " .. (cfg.esp and "ON" or "OFF")
    aimButton.Text = "AIM: " .. (cfg.aim and "ON" or "OFF")
    teamButton.Text = "TEAM CHECK: " .. (cfg.teams and "ON" or "OFF")
    wallButton.Text = "VISIBLE ONLY: " .. (cfg.walls and "ON" or "OFF")
    radiusButton.Text = "FOV: " .. cfg.radius .. " px"
    ring.Size = UDim2.fromOffset(cfg.radius*2,cfg.radius*2)
    ring.Visible = cfg.aim
end
espButton = button(38,function() cfg.esp = not cfg.esp; refresh() end)
aimButton = button(75,function() cfg.aim = not cfg.aim; refresh() end)
teamButton = button(112,function() cfg.teams = not cfg.teams; refresh() end)
wallButton = button(149,function() cfg.walls = not cfg.walls; refresh() end)
radiusButton = button(186,function()
    cfg.radius = cfg.radius == 130 and 200 or cfg.radius == 200 and 280 or 130
    refresh()
end)
local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(8,224)
status.Size = UDim2.new(1,-16,0,30)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(180,190,205)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextWrapped = true
status.Text = "Waiting for characters"
status.Parent = panel
local closeButton = button(261,function() gui:Destroy() end)
closeButton.Text = "CLOSE / STOP"
local function enemy(p)
    if p == me then return false end
    if cfg.teams and me.Team and p.Team and not me.Neutral
        and not p.Neutral and me.Team == p.Team then return false end
    return true
end
local function parts(p)
    local c = p.Character
    if not c or not c:IsDescendantOf(workspace) then return nil end
    local h, head = c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("Head")
    if not h or h.Health <= 0 or not head or not head:IsA("BasePart") then
        return nil
    end
    return c, head
end
local function remove(p)
    if records[p] then
        records[p].highlight:Destroy()
        records[p] = nil
    end
end
local function updateESP()
    local count = 0
    for p in pairs(records) do
        if p.Parent ~= Players then remove(p) end
    end
    for _,p in ipairs(Players:GetPlayers()) do
        local c = enemy(p) and parts(p) or nil
        if c then
            count = count + 1
            local r = records[p]
            if r and r.character ~= c then remove(p); r = nil end
            if cfg.esp and not r then
                local h = Instance.new("Highlight")
                h.Name = tostring(p.UserId)
                h.Adornee = c
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.FillColor = Color3.fromRGB(255,75,95)
                h.OutlineColor = Color3.fromRGB(255,220,225)
                h.FillTransparency = 0.65
                h.OutlineTransparency = 0
                h.Parent = folder
                records[p] = {character=c,highlight=h}
            elseif r then
                r.highlight.Enabled = cfg.esp
            end
        else
            remove(p)
        end
    end
    status.Text = "Standard character targets: " .. count
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.IgnoreWater = true
local function visible(camera,c,point)
    local excluded = {camera}
    if me.Character then table.insert(excluded,me.Character) end
    params.FilterDescendantsInstances = excluded
    local origin = camera.CFrame.Position
    local hit = workspace:Raycast(origin,point-origin,params)
    return not hit or hit.Instance:IsDescendantOf(c)
end
local function choose(camera)
    local center = camera.ViewportSize*0.5
    local best, distance = nil, cfg.radius
    for _,p in ipairs(Players:GetPlayers()) do
        if enemy(p) then
            local c,head = parts(p)
            if c then
                local point = head.Position
                local screen,onScreen = camera:WorldToViewportPoint(point)
                if onScreen and screen.Z > 0 then
                    local d = (Vector2.new(screen.X,screen.Y)-center).Magnitude
                    if d < distance and (not cfg.walls or visible(camera,c,point)) then
                        best, distance = point, d
                    end
                end
            end
        end
    end
    return best
end
local elapsed = 0
local function frame(dt)
    if stopped then return end
    elapsed = elapsed + dt
    if elapsed >= 0.15 then elapsed = 0; updateESP() end
    if not cfg.aim or not parts(me) then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local point = choose(camera)
    if not point then return end
    local pos = camera.CFrame.Position
    if (point-pos).Magnitude < 0.01 then return end
    local alpha = 1-math.exp(-cfg.speed*math.min(dt,0.1))
    camera.CFrame = camera.CFrame:Lerp(CFrame.lookAt(pos,point),alpha)
end
table.insert(connections,gui.Destroying:Connect(function()
    if stopped then return end
    stopped = true
    RunService:UnbindFromRenderStep(BIND)
    for _,c in ipairs(connections) do c:Disconnect() end
    folder:Destroy()
    table.clear(records)
end))
refresh()
RunService:BindToRenderStep(BIND,Enum.RenderPriority.Last.Value,function(dt)
    local ok,err = pcall(frame,dt)
    if not ok then
        warn("BloxStrike Mobile: " .. tostring(err))
        gui:Destroy()
    end
end)
