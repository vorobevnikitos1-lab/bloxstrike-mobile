-- Keep a clickable title strip next to the original Shitaro title.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local me=Players.LocalPlayer
assert(me,"Shitaro: client required")
local playerGui=me:WaitForChild("PlayerGui",20)
assert(playerGui,"Shitaro: PlayerGui unavailable")
local env=type(getgenv)=="function" and getgenv() or _G
local previous=rawget(env,"ShitaroHeaderBridge")
if type(previous)=="table" and type(previous.cleanup)=="function" then previous.cleanup() end
local old=playerGui:FindFirstChild("ShitaroPersistentMenuButton")
if old then old:Destroy() end
local function currentLibrary()
    local lib=rawget(env,"polar_lib")
    if type(lib)=="table" and lib.dir=="shitaroblox" and type(lib.toggle)=="function" then return lib end
end
local lib=currentLibrary()
if not lib then
    local url="https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/f582752d6e9e6a19a685b6017f872c59d6325abf/shitaro-mobile.lua"
    local source=game:HttpGet(url)
    local start,err=loadstring(source,"@shitaro-mobile")
    assert(start,err)
    assert(start()~=nil,"Shitaro startup failed; check the error dialog")
    lib=currentLibrary()
end
assert(lib,"Shitaro menu library unavailable")
local hosts={playerGui}
if type(gethui)=="function" then
    local ok,host=pcall(gethui)
    if ok and host then table.insert(hosts,1,host) end
end
local ok,core=pcall(game.GetService,game,"CoreGui")
if ok and core then table.insert(hosts,core) end
local function locateTitle()
    for _,host in ipairs(hosts) do
        local readable,descendants=pcall(host.GetDescendants,host)
        if readable then
            for _,item in ipairs(descendants) do
                if item:IsA("TextLabel") and string.lower(item.Text)=="shitaro"
                    and item.Parent and item.Parent:FindFirstChildOfClass("UIListLayout") then
                    local titleRow=item.Parent
                    local top=titleRow.Parent
                    local root=top and top.Parent
                    local screen=item:FindFirstAncestorOfClass("ScreenGui")
                    if root and screen then return item,root,screen end
                end
            end
        end
    end
end
local title,root,screen=locateTitle()
for _=1,30 do
    if title then break end
    task.wait(0.1)
    title,root,screen=locateTitle()
end
assert(title,"Shitaro title not found in the original GUI")
local saved={Size=title.Size,AutomaticSize=title.AutomaticSize,TextTransparency=title.TextTransparency}
title.AutomaticSize=Enum.AutomaticSize.None
title.Size=UDim2.fromOffset(156,40)
title.TextTransparency=1
local strip=Instance.new("Frame")
strip.Name="ShitaroHeaderToggle"
strip.Size=UDim2.fromOffset(156,40)
strip.BackgroundColor3=Color3.fromRGB(17,14,23)
strip.BackgroundTransparency=0.05
strip.BorderSizePixel=0
strip.ZIndex=1000
strip.Parent=screen
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,7)
corner.Parent=strip
local scale=Instance.new("UIScale")
scale.Scale=1
scale.Parent=strip
local name=Instance.new("TextLabel")
name.Name="LuaTitle"
name.Text="shitaro"
name.Size=UDim2.fromOffset(78,40)
name.Position=UDim2.fromOffset(6,0)
name.BackgroundTransparency=1
name.TextColor3=Color3.fromRGB(235,225,245)
name.Font=Enum.Font.GothamBold
name.TextSize=15
name.ZIndex=1001
name.Parent=strip
local button=Instance.new("TextButton")
button.Name="HeaderMenuButton"
button.Text="MENU"
button.Size=UDim2.fromOffset(66,30)
button.Position=UDim2.fromOffset(86,5)
button.BackgroundColor3=Color3.fromRGB(90,52,124)
button.BorderSizePixel=0
button.TextColor3=Color3.fromRGB(255,245,255)
button.Font=Enum.Font.GothamBold
button.TextSize=12
button.Active=true
button.ZIndex=1001
button.Parent=strip
local round=Instance.new("UICorner")
round.CornerRadius=UDim.new(0,6)
round.Parent=button
local dead=false
local connections={}
local bridge={}
local function cleanup()
    if dead then return end
    dead=true
    for _,c in ipairs(connections) do c:Disconnect() end
    if title.Parent then
        title.Size=saved.Size
        title.AutomaticSize=saved.AutomaticSize
        title.TextTransparency=saved.TextTransparency
    end
    strip:Destroy()
    if rawget(env,"ShitaroHeaderBridge")==bridge then rawset(env,"ShitaroHeaderBridge",nil) end
end
bridge.cleanup=cleanup
rawset(env,"ShitaroHeaderBridge",bridge)
local function sourceVisible()
    local ancestor=root
    while ancestor and ancestor~=screen do
        if ancestor:IsA("GuiObject") and not ancestor.Visible then return false end
        ancestor=ancestor.Parent
    end
    return true
end
local lastX,lastY=24,60
local function position()
    if dead then return end
    if not title.Parent or not screen.Parent then cleanup();return end
    if sourceVisible() then
        scale.Scale=math.clamp(title.AbsoluteSize.Y/40,0.25,2)
        lastX,lastY=title.AbsolutePosition.X,title.AbsolutePosition.Y
    end
    local viewport=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if viewport then
        lastX=math.clamp(lastX,0,math.max(0,viewport.X-156*scale.Scale))
        lastY=math.clamp(lastY,0,math.max(0,viewport.Y-40*scale.Scale))
    end
    strip.Position=UDim2.fromOffset(lastX,lastY)
    strip.Visible=true
end
table.insert(connections,button.Activated:Connect(function()
    local success,message=pcall(lib.toggle,lib)
    if not success then button.Text="ERROR";warn("Shitaro header: "..tostring(message)) end
end))
table.insert(connections,Run.Heartbeat:Connect(position))
table.insert(connections,screen.Destroying:Connect(cleanup))
if type(lib.onunload)=="function" then lib:onunload(cleanup) end
position()
lib:toggle(true)
return true
