-- Evade runtime inspection. Does not move the character or send data anywhere.
local Players=game:GetService("Players")
local me=Players.LocalPlayer
assert(me,"Run inside Roblox")
local parent=me:WaitForChild("PlayerGui",15)
assert(parent,"PlayerGui unavailable")
local old=parent:FindFirstChild("EvadeRuntimeCheck")
if old then old:Destroy() end
local gui=Instance.new("ScreenGui")
gui.Name="EvadeRuntimeCheck"
gui.ResetOnSpawn=false
gui.DisplayOrder=100000
gui.Parent=parent
local panel=Instance.new("Frame")
panel.AnchorPoint=Vector2.new(0.5,0.5)
panel.Position=UDim2.fromScale(0.5,0.5)
panel.Size=UDim2.fromScale(0.9,0.8)
panel.BackgroundColor3=Color3.fromRGB(20,18,28)
panel.Parent=gui
local box=Instance.new("TextBox")
box.Size=UDim2.new(1,-24,1,-62)
box.Position=UDim2.fromOffset(12,12)
box.BackgroundTransparency=1
box.TextColor3=Color3.fromRGB(235,220,250)
box.Font=Enum.Font.Code
box.TextSize=12
box.TextWrapped=true
box.TextXAlignment=Enum.TextXAlignment.Left
box.TextYAlignment=Enum.TextYAlignment.Top
box.ClearTextOnFocus=false
box.TextEditable=false
box.MultiLine=true
box.Parent=panel
local close=Instance.new("TextButton")
close.Size=UDim2.new(1,-24,0,36)
close.Position=UDim2.new(0,12,1,-46)
close.Text="CLOSE"
close.Parent=panel
local connection
connection=close.Activated:Connect(function() connection:Disconnect();gui:Destroy() end)
local lines={"EVADE CHECK v1","Place: "..game.PlaceId}
local function add(text) table.insert(lines,text) end
local function attrs(instance)
    local keys={}
    for key,value in pairs(instance:GetAttributes()) do
        local lower=string.lower(key)
        if lower:find("round",1,true) or lower:find("state",1,true)
            or lower:find("down",1,true) or lower:find("dead",1,true)
            or lower:find("health",1,true) or lower:find("bot",1,true) then
            table.insert(keys,key.."="..string.sub(tostring(value),1,60))
        end
    end
    table.sort(keys)
    return table.concat(keys,"; ")
end
add("World: "..attrs(workspace))
add("Player: "..attrs(me))
local character=me.Character
if character then
    add("Character: "..character:GetFullName())
    add("Character state: "..attrs(character))
    local h=character:FindFirstChildWhichIsA("Humanoid",true)
    add("Humanoid: "..(h and tostring(h.Health) or "none"))
    local parts={}
    for _,child in ipairs(character:GetChildren()) do
        table.insert(parts,child.Name.." ["..child.ClassName.."]")
    end
    table.sort(parts)
    add("Parts: "..table.concat(parts,", "))
else add("Character: none — run during an active round") end
local folders,models={},{}
for _,item in ipairs(workspace:GetDescendants()) do
    local name=string.lower(item.Name)
    if item:IsA("Folder") and (name:find("bot",1,true) or name:find("npc",1,true)
        or name:find("round",1,true) or name=="game") then
        table.insert(folders,item:GetFullName())
    end
    if item:IsA("Model") and not Players:GetPlayerFromCharacter(item) then
        local ancestor=item
        local candidate=false
        while ancestor and ancestor~=workspace do
            local label=string.lower(ancestor.Name)
            if label:find("bot",1,true) or label=="npcs" or label=="enemies" then
                candidate=true;break
            end
            ancestor=ancestor.Parent
        end
        if candidate then
            local root=item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart",true)
            table.insert(models,item:GetFullName().." | root="..(root and root.Name or "none").." | "..attrs(item))
        end
    end
end
table.sort(folders);table.sort(models)
add("Folders: "..#folders.." | Bot candidates: "..#models)
for i=1,math.min(8,#folders) do add(folders[i]) end
for i=1,math.min(10,#models) do add(models[i]) end
local report=table.concat(lines,"\n")
box.Text=report
print(report)
return report
