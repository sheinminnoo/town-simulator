local m=script.Parent
local base=m.CafeOrigin.CFrame*CFrame.new(9,-1.8,19)
local seats={}
local pending={}
local last=setmetatable({},{__mode="k"})
local lift={Roof=true,Ceiling=true,Joist=true,Cornice=true,Cap=true,Cord=true,["Brass socket"]=true,Shade=true,Opal=true,Hanger=true,Pot=true,Vine=true,Trail=true,Cable=true,["Service centre"]=true}
local extend={Side=true,Back=true,Pier=true,Fascia=true,StaffGate=true,["Service glass"]=true,["Bar post"]=true,["Wall batten"]=true}
local function raise(p,h)
 local f=base:ToObjectSpace(p.CFrame)
 p.CFrame=base*CFrame.new(0,h,0)*f
end
for _,p in ipairs(m:GetChildren()) do
 if p:IsA("Seat") then
  seats[p]=true
  p.CanTouch=false
  p.Disabled=true
  p:SetAttribute("Taken",false)
  p:GetPropertyChangedSignal("Occupant"):Connect(function()
   if not p.Occupant and not pending[p] then p.Disabled=true end
   p:SetAttribute("Taken",p.Occupant~=nil or pending[p]~=nil)
  end)
 elseif p:IsA("BasePart") then
  local n=p.Name
  local pos=base:PointToObjectSpace(p.Position)
  if extend[n] then
   p.Size=p.Size+Vector3.new(0,6,0)
   raise(p,3)
  elseif lift[n] or (n=="Brass" and math.abs(pos.Z+5.52)<.1) then
   raise(p,6)
   if n=="Opal" then
    local lamp=p:FindFirstChildOfClass("PointLight")
    if lamp then lamp.Range=20 lamp.Brightness=.68 end
   end
  end
 end
end
local function trim(x,y,z,w,h,d,hex)
 local b=Instance.new("Part")
 b.Name="Upper trim"
 b.Anchored=true b.CanCollide=false b.CanTouch=false b.CanQuery=false
 b.Size=Vector3.new(w,h,d) b.CFrame=base*CFrame.new(x,y,z)
 b.Color=Color3.fromHex(hex) b.Material=Enum.Material.Wood b.Parent=m
end
for i=-27,27 do trim(i*.63,16.14,.6,.28,4.88,.19,"A76A42") end
for _,y in ipairs({13.52,18.76}) do trim(0,y,.64,35,.14,.23,"E5AE58") end
for _,x in ipairs({-18.44,18.44}) do trim(x,13.2,-21,.21,.24,41.7,"6E412E") end
trim(0,13.2,-41.65,37,.24,.21,"6E412E")
local remote=m:WaitForChild("CafeSit84")
remote.OnServerEvent:Connect(function(player,seat)
 if not seats[seat] or seat.Parent~=m or pending[seat] or seat.Occupant then return end
 local now=os.clock()
 if last[player] and now-last[player]<.45 then return end
 last[player]=now
 local ch=player.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 local r=ch and ch:FindFirstChild("HumanoidRootPart")
 if not r or not h or h.Health<=0 or h.Sit or h.SeatPart or h.PlatformStand then return end
 local v=base:PointToObjectSpace(r.Position)
 if v.Y<.5 or v.Y>6 or math.abs(v.X)>18.55 or v.Z< -29.9 then return end
 if (seat.Name=="PatioSeat")~=(v.Z>0) or (r.Position-seat.Position).Magnitude>5.3 then return end
 pending[seat]=true
 seat:SetAttribute("Taken",true)
 seat.Disabled=false
 local ok,err=pcall(function() seat:Sit(h) end)
 if not ok then warn(err) end
 task.delay(.35,function()
  pending[seat]=nil
  if seat.Parent~=m then return end
  if not seat.Occupant then seat.Disabled=true end
  seat:SetAttribute("Taken",seat.Occupant~=nil)
 end)
end)
