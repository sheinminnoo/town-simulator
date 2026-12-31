local Players=game:GetService("Players")
local root=script.Parent
local fleet=workspace:WaitForChild("TownVehicles")
local remote=game.ReplicatedStorage:WaitForChild("Parking95Event")
local bays=root.Bays:GetChildren()
local last,delayUntil,done,previous={},{},{},{}
local function own(p)
 local id=p:GetAttribute("CarId")
 local car=id and fleet:FindFirstChild("Ride"..id)
 return car and car:FindFirstChild("Chassis")
end
remote.OnServerEvent:Connect(function(p,action)
 if action~="Lock" or os.clock()<(delayUntil[p] or 0) then return end
 delayUntil[p]=os.clock()+.5
 local body=own(p)
 local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not body or not hr or p:GetAttribute("DrivingId") or not body.Anchored or (hr.Position-body.Position).Magnitude>13 then return end
 body:SetAttribute("ParkingLocked",not body:GetAttribute("ParkingLocked"))
end)
Players.PlayerRemoving:Connect(function(p)
 last[p]=nil delayUntil[p]=nil previous[p]=nil done[p]=nil
end)
local function send(p,text,state,bay)
 local code=text..state..(bay and bay.Name or "")
 if code~=last[p] then
  last[p]=code remote:FireClient(p,text,state,bay and bay.Name or "")
 end
end
local function overlap(b,c)
 local q=b.CFrame:PointToObjectSpace(c.Position)
 if math.abs(q.Y)>5 or math.abs(q.X)>14 or math.abs(q.Z)>17 then return false end
 local f=b.CFrame:VectorToObjectSpace(c.CFrame.LookVector)
 local a,s=math.abs(f.Z),math.abs(f.X)
 local w,d=5.25,8
 local dx,dz=math.abs(q.X),math.abs(q.Z)
 if dx>=w+3*a+5.8*s or dz>=d+5.8*a+3*s then return false end
 if math.abs(q.X*f.X+q.Z*f.Z)>=5.8+w*s+d*a or math.abs(q.X*f.Z-q.Z*f.X)>=3+w*a+d*s then return false end
 return true, a>=.975 and dx+3*a+5.8*s<=w+.06 and dz+5.8*a+3*s<=d+.06,dx*dx+dz*dz
end
local function inspect(p,body,near,used)
 local driving=p:GetAttribute("DrivingId")
 if not body then done[p]=nil previous[p]=nil send(p,"","") return end
 if not driving then
  if previous[p]==body and near and not done[p] then
   remote:FireClient(p,"Parking incomplete • check the lines and brake","warn","")
  end
  previous[p]=nil
  if not near or done[p]~=near.bay then done[p]=nil end
  send(p,"","") return
 end
 previous[p]=body
 if not near or near.dist>112 or body.AssemblyLinearVelocity.Magnitude>12 then
  done[p]=nil send(p,"","") return
 end
 local b=near.bay
 local msg,style="Centre the car inside the lines","adjust"
 local valid=false
 if used[b]>1 then msg="Bay occupied • choose another"
 elseif near.good then
  style="aligned"
  if body.AssemblyLinearVelocity.Magnitude>.65 then msg="Aligned • stop the car"
  elseif not body:GetAttribute("ParkingBrake95") then msg="Apply parking brake  [P]"
  elseif body:GetAttribute("Running") then msg="Switch engine off  [E]"
  else msg="Parked  •  FREE" valid=true end
 end
 done[p]=valid and b or nil
 send(p,b.Name.."   "..msg,style,b)
end
while root.Parent do
 local used,near={},{}
 local free={M=0,C=0}
 for _,model in ipairs(fleet:GetChildren())do
  local car=model:FindFirstChild("Chassis")
  if car and car:IsA("BasePart") then
   for _,b in ipairs(bays)do
    local touch,good,dist=overlap(b,car)
    if touch then
     used[b]=(used[b] or 0)+1
     if not near[car] or dist<near[car].dist then near[car]={bay=b,good=good,dist=dist} end
    end
   end
  end
 end
 for _,b in ipairs(bays)do
  if not used[b] then local k=b:GetAttribute("Lot") free[k]=free[k]+1 end
 end
 for _,board in ipairs(root.Boards:GetChildren())do
  local id=board:GetAttribute("Lot")
  if id then
   local str=board:GetAttribute("Title").."\n"..(free[id] and (free[id]==0 and "FULL" or free[id].." OPEN   •   FREE") or "ONE WAY")
   if board.SurfaceGui.Legend.Text~=str then board.SurfaceGui.Legend.Text=str end
  end
 end
 for _,p in ipairs(Players:GetPlayers())do local car=own(p) inspect(p,car,near[car],used) end
 task.wait(.2)
end

