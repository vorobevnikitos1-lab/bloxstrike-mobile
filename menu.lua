-- Persistent PlayerGui launcher for the preserved Shitaro BloxStrike UI.
local Players=game:GetService("Players")
local player=Players.LocalPlayer
assert(player,"Shitaro: run on the client")
local playerGui=player:WaitForChild("PlayerGui",20)
assert(playerGui,"Shitaro: PlayerGui unavailable")
local env=type(getgenv)=="function" and getgenv() or _G
local NAME="ShitaroPersistentMenuButton"
local PAYLOAD="https://raw.githubusercontent.com/vorobevnikitos1-lab/bloxstrike-mobile/f582752d6e9e6a19a685b6017f872c59d6325abf/shitaro-mobile.lua"
local old=playerGui:FindFirstChild(NAME)
if old then old:Destroy() end

local gui=Instance.new("ScreenGui")
gui.Name=NAME
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=false
gui.DisplayOrder=2147483647
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Enabled=true
gui.Parent=playerGui

local button=Instance.new("TextButton")
button.Name="OpenMenu"
button.AnchorPoint=Vector2.new(1,0.5)
button.Position=UDim2.new(1,-16,0.35,0)
button.Size=UDim2.fromOffset(76,50)
button.BackgroundColor3=Color3.fromRGB(29,23,39)
button.BorderSizePixel=0
button.Text="MENU"
button.TextSize=15
button.Font=Enum.Font.GothamBold
button.TextColor3=Color3.fromRGB(235,205,255)
button.Active=true
button.Selectable=true
button.Visible=true
button.ZIndex=10
button.Parent=gui
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,12)
corner.Parent=button
local stroke=Instance.new("UIStroke")
stroke.Color=Color3.fromRGB(185,125,235)
stroke.Thickness=2
stroke.Parent=button

local status=Instance.new("TextLabel")
status.Name="Status"
status.AnchorPoint=Vector2.new(1,0)
status.Position=UDim2.new(1,-16,0.35,30)
status.Size=UDim2.fromOffset(250,70)
status.Text=""
status.TextColor3=Color3.fromRGB(255,175,185)
status.TextStrokeTransparency=0.25
status.TextSize=11
status.TextWrapped=true
status.BackgroundTransparency=1
status.ZIndex=10
status.Parent=gui

local dead,busy=false,false
local attached
local connections={}
local function cleanup()
    if dead then return end
    dead=true
    for _,c in ipairs(connections) do c:Disconnect() end
end
table.insert(connections,gui.Destroying:Connect(cleanup))
local function library()
    local lib=rawget(env,"polar_lib")
    if type(lib)=="table" and lib.dir=="shitaroblox" and type(lib.toggle)=="function" then
        return lib
    end
end
local function attach(lib)
    if attached==lib then return end
    if type(lib.onunload)=="function" then
        lib:onunload(function()
            if not dead then gui:Destroy() end
        end)
    end
    attached=lib
end
local function report(message)
    if dead then return end
    button.Text="RETRY"
    status.Text=tostring(message):sub(1,240)
    warn("Shitaro MENU: "..tostring(message))
end
local function open()
    if dead or busy then return end
    local lib=library()
    if not lib then
        busy=true
        button.Text="LOAD..."
        status.Text="Loading Shitaro..."
        task.spawn(function()
            local ok,err=pcall(function()
                local source=game:HttpGet(PAYLOAD)
                if dead then return end
                local run,compileError=loadstring(source,"@shitaro-mobile")
                assert(run,compileError)
                local result=run()
                if dead then return end
                assert(result~=nil,"Source startup failed; check the error dialog")
                local loaded=library()
                assert(loaded,"Original menu library is unavailable")
                attach(loaded)
                loaded:toggle(true)
            end)
            busy=false
            if dead then return end
            if ok then button.Text="MENU";status.Text="" else report(err) end
        end)
        return
    end
    local ok,err=pcall(function() attach(lib);lib:toggle(true) end)
    if ok then button.Text="MENU";status.Text="" else report(err) end
end
table.insert(connections,button.Activated:Connect(open))
-- Uses the existing instance when already running, preserving current settings.
open()
