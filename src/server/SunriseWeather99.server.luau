-- Shared forecast follows UTC time. Every 1440 seconds is a Sunrise day.
local RS=game:GetService("ReplicatedStorage")
local studio=game:GetService("RunService"):IsStudio()
local epoch=workspace:GetServerTimeNow()
local state=Instance.new("Folder")
state.Name="SunriseWeather99"
assert(not RS:FindFirstChild(state.Name),"Weather already running")
local interval991=300
local cycle={"Clear","Cloudy","Rain","Storm","Snow"}
local live={"Clear","Cloudy","Rain","Cloudy","Clear","Snow","Clear","Cloudy","Rain","Storm","Rain","Cloudy","Clear","Snow","Cloudy","Clear","Cloudy","Rain","Cloudy","Clear","Snow","Clear","Cloudy","Clear","Cloudy"}
local function forecast(t)
 local choice=studio and script:GetAttribute("Preview") or "Live"
 if choice and table.find(cycle,choice) then return choice,0,choice,true end
 local tour=choice=="Tour"
 local base=tour and epoch or 0
 local list=tour and cycle or live
 local k=math.floor((t-base)/interval991)
 return list[k%#list+1],base+(k+1)*interval991,list[(k+1)%#list+1],false
end
local function refresh()
 local now,ending,nextType,preview=forecast(workspace:GetServerTimeNow())
 if now~=state:GetAttribute("Weather") or ending~=state:GetAttribute("Until") then
  state:SetAttribute("Preview",preview)
  state:SetAttribute("Next",nextType)
  state:SetAttribute("Until",ending)
  state:SetAttribute("Weather",now)
  print("[Sunrise 9.9]",now,"then",nextType)
 end
end
refresh()
state.Parent=RS
while state.Parent do task.wait(.5) refresh() end
