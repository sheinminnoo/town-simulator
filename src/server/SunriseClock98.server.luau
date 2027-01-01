-- Sunrise 9.8. One shared game day per running server.
print("[Clock 9.8.1] Server started")
local DAY_MINUTES = 24
local START_HOUR = 0
local FAST_STUDIO = false
local SHOP_ON, SHOP_OFF = 17, 7
local Lighting = game:GetService("Lighting")
local rs = game:GetService("ReplicatedStorage")
local fast = game:GetService("RunService"):IsStudio() and FAST_STUDIO
local duration = fast and 60 or DAY_MINUTES*60
local start = fast and 17.5 or START_HOUR
assert(duration>0)
-- Global day boundary shared by all running servers
local now984=workspace:GetServerTimeNow()
local epoch=fast and now984 or math.floor(now984/duration)*duration
local state = Instance.new("Folder")
state.Name = "SunriseTime98"
state:SetAttribute("Epoch",epoch)
state:SetAttribute("Seconds",duration)
state:SetAttribute("Start",start)
assert(not rs:FindFirstChild(state.Name),"Duplicate Sunrise clock")
state.Parent=rs
local streets=workspace:FindFirstChild("SunriseStreets93")
local parking=workspace:FindFirstChild("SunriseParking95")
local cafe=workspace:FindFirstChild("SunriseCafe")
local market
for _,o in ipairs(workspace:GetChildren()) do
 if o.Name=="Scene" and o:FindFirstChild("GroveFit") then market=o.GroveFit break end
end
local function collect(root,name)
 local parts={}
 if root then
  for _,p in ipairs(root:GetDescendants()) do
   if p:IsA("BasePart") and p.Name==name then
    for _,l in ipairs(p:GetChildren()) do
     if l:IsA("Light") then table.insert(parts,{p,l}) end
    end
   end
  end
 end
 if #parts==0 then warn("Sunrise 9.8 missing fixtures",name) end
 return parts
end
local lamps=collect(streets and streets:FindFirstChild("Lanterns"),"Lantern")
local lots=collect(parking and parking:FindFirstChild("Details"),"Lamp")
local pendants=collect(cafe,"Opal")
local aisles=collect(market,"Downlight")
print("Sunrise 9.8 | street",#lamps,"parking",#lots,"cafe",#pendants,"market",#aisles,"day seconds",duration)
local function switch(list,on,offMaterial)
 for _,pair in ipairs(list) do
  local p,l=pair[1],pair[2]
  if l.Parent==p and p.Parent then
   if l.Enabled~=on then l.Enabled=on end
   if offMaterial then
    local target=on and Enum.Material.Neon or offMaterial
    if p.Material~=target then p.Material=target end
   end
  end
 end
end
local lastStreet,lastShop
local function tickClock(now)
 local hour=(start+(now-epoch)*24/duration)%24
 Lighting.ClockTime=hour
 local night=hour>=18 or hour<6.25
 local shop=hour>=SHOP_ON or hour<SHOP_OFF
 if night~=lastStreet then
  -- Same boundaries as StreetController. It retains all signal logic.
  switch(lamps,night,Enum.Material.Glass)
  switch(lots,night,Enum.Material.SmoothPlastic)
  lastStreet=night
 end
 if shop~=lastShop then
  switch(pendants,shop,Enum.Material.SmoothPlastic)
  switch(aisles,shop,nil)
  lastShop=shop
 end
end
while true do
 tickClock(workspace:GetServerTimeNow())
 task.wait(fast and .05 or .5)
end
