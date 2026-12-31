-- Visual sway only. The server owns the stationary collision shapes.
local run=game:GetService("RunService")
local items={}
local folder
local refresh,elapsed=0,0
local function sync()
 local town=workspace:FindFirstChild("SunriseTown")
 local plot=town and town:FindFirstChild("Planting")
 folder=plot and plot:FindFirstChild("SunriseCanopy")
 for p in pairs(items) do
  if not folder or p.Parent~=folder then items[p]=nil end
 end
 if not folder then return end
 for _,p in ipairs(folder:GetChildren()) do
  if p:IsA("MeshPart") and not items[p] and p:GetAttribute("Rest853") then
   local rest=p:GetAttribute("Rest853")
   local h=p.Size.Y/2
   items[p]={base=rest*CFrame.new(0,-h,0),offset=CFrame.new(0,h,0),rest=rest,
    phase=rest.Position.X*.079+rest.Position.Z*.047,active=false}
  end
 end
end
run.Heartbeat:Connect(function(dt)
 refresh=refresh-dt
 if refresh<=0 then refresh=1 sync() end
 elapsed=elapsed+dt
 if elapsed<1/24 then return end
 elapsed=0
 local cam=workspace.CurrentCamera
 if not cam then return end
 local t=os.clock()
 for p,v in pairs(items) do
  if p.Parent==folder and folder then
   local d=(cam.CFrame.Position-v.rest.Position).Magnitude
   if d<110 then
    local strength=math.min(1,(110-d)/35)
    local a=t*1.35+v.phase
    local tilt=(math.sin(a)*.006+math.sin(a*1.89)*.002)*strength
    p.CFrame=v.base*CFrame.Angles(tilt,0,math.cos(a*.81)*.004*strength)*v.offset
    v.active=true
   elseif v.active then
    p.CFrame=v.rest
    v.active=false
   end
  end
 end
end)
