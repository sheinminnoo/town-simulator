local players=game:GetService("Players")
local event=game:GetService("ReplicatedStorage"):WaitForChild("TownEmotes86")
local times={Wave=2.6,Cheer=3.4,Point=2.8,Shrug=2.5,Bow=2.5,Laugh=3.2,Groove=12,Flex=4,Backflip=2.05,SpinKick=2.1,Boxing=5.7,PowerUp=3.6,Hero=2.95,Dab=2.74,Robot=8,Shuffle=9}
local sessions,last={},{}
local function stop(p)
 local s=sessions[p]
 if s then
  sessions[p]=nil
  if s.ch.Parent then s.ch:SetAttribute("TownGesture",nil) end
 end
end
local function valid(h,r)
 if not h or not r or h.Health<=0 or h.Sit or h.SeatPart or h.PlatformStand or h.Jump then return false end
 local state=h:GetState()
 return (state==Enum.HumanoidStateType.Running or state==Enum.HumanoidStateType.Landed)
  and r.AssemblyLinearVelocity.Magnitude<2.5
end
event.OnServerEvent:Connect(function(p,key)
 if key=="Stop" then stop(p) return end
 if type(key)~="string" or not times[key] then return end
 local t=workspace:GetServerTimeNow()
 if last[p] and t-last[p]<.35 then return end
 last[p]=t
 local ch=p.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 local r=ch and ch:FindFirstChild("HumanoidRootPart")
 if not valid(h,r) or ch:FindFirstChildOfClass("Tool") then event:FireClient(p,"Stand still to emote") return end
 sessions[p]={ch=ch,h=h,r=r,at=r.Position,expires=t+times[key]}
 ch:SetAttribute("TownGesture",key.."|"..string.format("%.4f",t))
end)
players.PlayerRemoving:Connect(function(p) stop(p) last[p]=nil end)
while task.wait(.1) do
 local now=workspace:GetServerTimeNow()
 for p,s in pairs(sessions) do
  if now>=s.expires or p.Character~=s.ch or not s.ch.Parent or not s.r.Parent or not s.h.Parent
   or not valid(s.h,s.r) or (s.r.Position-s.at).Magnitude>.65 or s.ch:FindFirstChildOfClass("Tool") then stop(p) end
 end
end
