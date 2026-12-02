-- MENU beside the visible shitaro.lol watermark, not the hidden window title.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local me=Players.LocalPlayer
assert(me,"Shitaro: client required")
local playerGui=me:WaitForChild("PlayerGui",20)
assert(playerGui,"Shitaro: PlayerGui unavailable")
local env=type(getgenv)=="function" and getgenv() or _G
for _,key in ipairs({"ShitaroHeaderBridge","ShitaroWatermarkBridge"}) do
    local old=rawget(env,key)
    if type(old)=="table" and type(old.cleanup)=="function" then old.cleanup() end
end
local oldButton=playerGui:FindFirstChild("ShitaroPersistentMenuButton")
if oldButton then oldButton:Destroy() end
local function currentLibrary()
    local lib=rawget(env,"polar_lib")
    if type(lib)=="table" and lib.dir=="shitaroblox" and type(lib.toggle)=="function" then return lib end
end
local lib=currentLibrary()
if not lib then
    local source=game:HttpGet("https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/f582752d6e9e6a19a685b6017f872c59d6325abf/shitaro-mobile.lua")
    local start,err=loadstring(source,"@shitaro-mobile")
    assert(start,err)
    assert(start()~=nil,"Shitaro startup failed; check the error dialog")
    lib=currentLibrary()
end
assert(lib,"Shitaro menu library unavailable")
local hosts={playerGui}
if type(gethui)=="function" then
    local success,host=pcall(gethui)
    if success and typeof(host)=="Instance" then table.insert(hosts,1,host) end
end
local success,core=pcall(game.GetService,game,"CoreGui")
if success and core then table.insert(hosts,core) end
local function findWatermark()
    for _,host in ipairs(hosts) do
        local readable,items=pcall(host.GetDescendants,host)
        if readable then
            for _,item in ipairs(items) do
                if item:IsA("TextLabel") and string.lower(item.Text)=="shitaro.lol"
                    and item.Parent and item.Parent:FindFirstChildOfClass("UIListLayout") then
                    local screen=item:FindFirstAncestorOfClass("ScreenGui")
                    if screen then return item,screen end
                end
            end
        end
    end
end
local title,screen=findWatermark()
for _=1,50 do
    if title then break end
    task.wait(0.1)
    title,screen=findWatermark()
end
assert(title,"Visible shitaro.lol watermark not found; enable Watermark in settings")

-- Reserve real space in the watermark layout, so the button does not cover stats.
local slot=Instance.new("Frame")
slot.Name="ShitaroMenuSpace"
slot.Size=UDim2.fromOffset(82,36)
slot.BackgroundTransparency=1
slot.BorderSizePixel=0
slot.LayoutOrder=title.LayoutOrder+1
slot.Parent=title.Parent
-- A direct ScreenGui child stays above the watermark's drag hitbox.
local button=Instance.new("TextButton")
button.Name="ShitaroWatermarkMenu"
button.Text="MENU"
button.BackgroundColor3=Color3.fromRGB(105,56,145)
button.BorderSizePixel=0
button.TextColor3=Color3.fromRGB(255,245,255)
button.Font=Enum.Font.GothamBold
button.TextSize=13
button.Active=true
button.ZIndex=1000
button.Visible=false
button.Parent=screen
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,7)
corner.Parent=button
local dead=false
local connections={}
local bridge={}
local function cleanup()
    if dead then return end
    dead=true
    for _,c in ipairs(connections) do c:Disconnect() end
    slot:Destroy()
    button:Destroy()
    if rawget(env,"ShitaroWatermarkBridge")==bridge then rawset(env,"ShitaroWatermarkBridge",nil) end
end
bridge.cleanup=cleanup
rawset(env,"ShitaroWatermarkBridge",bridge)
local function watermarkVisible()
    local ancestor=slot.Parent
    while ancestor and ancestor~=screen do
        if ancestor:IsA("GuiObject") and not ancestor.Visible then return false end
        ancestor=ancestor.Parent
    end
    return true
end
local hasPosition=false
local function position()
    if dead then return end
    if not slot.Parent or not title.Parent or not screen.Parent then cleanup();return end
    if watermarkVisible() and slot.AbsoluteSize.X>0 and slot.AbsoluteSize.Y>0 then
        local scale=slot.AbsoluteSize.Y/36
        local point=slot.AbsolutePosition
        local width,height=slot.AbsoluteSize.X-8*scale,slot.AbsoluteSize.Y-6*scale
        button.Size=UDim2.fromOffset(width,height)
        button.Position=UDim2.fromOffset(point.X+4*scale,point.Y+3*scale)
        button.TextSize=math.clamp(13*scale,10,24)
        hasPosition=true
    end
    button.Visible=hasPosition
end
table.insert(connections,button.Activated:Connect(function()
    local ok,message=pcall(lib.toggle,lib)
    if not ok then button.Text="ERROR";warn("Shitaro watermark MENU: "..tostring(message)) end
end))
table.insert(connections,Run.Heartbeat:Connect(position))
table.insert(connections,screen.Destroying:Connect(cleanup))
if type(lib.onunload)=="function" then lib:onunload(cleanup) end
position()
return true
