-- Sunrise 9.4 • existing streets, no procedural town
local cached
local function build()
 if cached then return cached end
 local roads=workspace:WaitForChild("SunriseRoads92")
 local slots={}
 for _,p in ipairs(roads.Streets:GetChildren()) do
  if p.Name~="Junction" and p:IsA("BasePart") then
   for z=-p.Size.Z/2+32,p.Size.Z/2-32,24 do
    for _,side in ipairs({1,-1})do
     table.insert(slots,p.CFrame*CFrame.new(side*9,p.Size.Y/2,z)*CFrame.Angles(0,side==1 and 0 or math.pi,0))
    end
   end
  end
 end
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Include
 params.FilterDescendantsInstances={roads}
 local function sample(pos)
  local hit=workspace:Raycast(Vector3.new(pos.X,130,pos.Z),Vector3.new(0,-150,0),params)
  if hit and hit.Instance.Material==Enum.Material.Asphalt then return hit end
 end
 local function fit(cf)
  local hit=sample(cf.Position)
  if not hit then return cf end
  local normal=hit.Normal
  local f=cf.LookVector
  local dir=Vector3.new(f.X,0,f.Z)
  dir=dir-normal*dir:Dot(normal)
  if dir.Magnitude<.01 then return cf end
  return CFrame.lookAt(hit.Position,hit.Position+dir,normal)
 end
 cached={model=roads,slots=slots,inside=function(p)return sample(p)~=nil end,fit=fit}
 return cached
end
return table.freeze({Build=build})

