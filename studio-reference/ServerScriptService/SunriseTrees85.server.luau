local names={"WillowOak","LimeLinden","AmberMaple"}
local palettes={
 {"174942","236B53","398750","75AF4B"},
 {"285632","487E3B","83AF39","BBD14A"},
 {"903E27","C95B24","E18B24","F3B445"}
}
local function grow(town)
 if town.Name~="SunriseTown" then return end
 local plot=town:WaitForChild("Planting",15)
 if not plot or plot:FindFirstChild("SunriseCanopy") then return end
 local trees,old={},{}
 for _,p in ipairs(plot:GetChildren()) do
  if p:IsA("BasePart") then
   if p.Name=="Trunk" then table.insert(trees,p)
   elseif p.Name=="Crown" and p.Shape==Enum.PartType.Ball then table.insert(old,p) end
  end
 end
 local folder=Instance.new("Folder")
 folder.Name="SunriseCanopy"
 local count,hd=0,0
 local function detail(p)
  p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=true
  p.Parent=folder
 end
 local function native(f,r,palette)
  local function part(name,c,size,col,shape,mat)
   local p=Instance.new("Part")
   p.Name=name p.Size=size p.CFrame=f*c p.Shape=shape
   p.Color=Color3.fromHex(col) p.Material=mat
   detail(p)
  end
  local function limb(a,b,w)
   local d=b-a
   part("Bark",CFrame.lookAt((a+b)*.5,b)*CFrame.Angles(0,math.pi/2,0),
    Vector3.new(d.Magnitude,w,w),"764731",Enum.PartType.Cylinder,Enum.Material.Wood)
  end
  local function leaf(x,y,z,w,h,index)
   part("Leaves",CFrame.new(x*r,y*r,z*r),Vector3.new(w*r,h*r,w*r),
    palette[index],Enum.PartType.Ball,Enum.Material.Grass)
  end
  limb(Vector3.new(0,-.03,0),Vector3.new(0,2.22*r,0),math.clamp(.32*r,.61,1.48))
  for j=0,4 do
   local a=j*math.pi*.4
   local x,z=math.cos(a)*.59,math.sin(a)*.59
   if j%2==0 then limb(Vector3.new(0,1.01*r,0),Vector3.new(x,1.97,z)*r,.139*r) end
   leaf(x,1.96+.16*(j%2),z,1.05,1.02,1+j%2)
   if j%2==0 then leaf(x*.78,2.53,z*.78,1.22,1.13,2+j%3) end
  end
  leaf(.03,2.94,-.04,1.24,1.05,4)
 end
 for _,trunk in ipairs(trees) do
  local r=trunk.Size.Y/1.88
  local foot=trunk.CFrame*CFrame.new(0,-trunk.Size.Y*.5,0)
  local a,b
  for _,c in ipairs(old) do
   local q=foot:PointToObjectSpace(c.Position)
   if (q-Vector3.new(0,r*2.09,0)).Magnitude<.06 then a=c end
   if (q-Vector3.new(r*.52,r*2.77,-r*.14)).Magnitude<.06 then b=c end
  end
  if a and b then
   local pos=foot.Position
   local seed=math.floor(math.abs(pos.X*13.71+pos.Z*23.87)*10+.5)
   local id=({1,2,1,3,2,1,2})[seed%7+1]
   local f=foot*CFrame.Angles(0,math.rad(seed%360),0)
   local template=script:FindFirstChild(names[id])
   if template and template:IsA("MeshPart") then
    local mesh=template:Clone()
    local h=r*(3.35+.025*(seed%7))
    local w=r*(r<2 and 1.96 or 2.15)
    -- Sunrise canopy 8.5.2
    h=h*(r<2 and 1.20 or 1.50)
    w=w*(r<2 and 1.03 or 1.35)
    mesh.Size=Vector3.new(w,h,w)
    mesh.CFrame=f*CFrame.new(0,h/2-.035,0)
    mesh:SetAttribute("Rest853",mesh.CFrame)
    detail(mesh)
    hd=hd+1
   else
    native(f,r,palettes[id])
   end
   -- Sunrise 8.5.3 smooth trunk
   local height=math.max(30,5.35*r)
   local width=math.clamp(r*.38,.85,1.9)
   trunk.Shape=Enum.PartType.Cylinder
   trunk.Size=Vector3.new(height,width,width)
   trunk.CFrame=foot*CFrame.new(0,height/2,0)*CFrame.Angles(0,0,math.pi/2)
   trunk.Anchored=true
   trunk.CanCollide=true
   trunk.CanTouch=false
   trunk.CustomPhysicalProperties=PhysicalProperties.new(.7,0,0,100,100)
   trunk.Transparency=1 trunk.CastShadow=false
   a.Transparency=1 a.CastShadow=false
   b.Transparency=1 b.CastShadow=false
   count=count+1
  end
 end
 folder.Parent=plot
 print(("Sunrise Trees | %d trees | %d Blender meshes | %d native"):format(count,hd,count-hd))
end
workspace.ChildAdded:Connect(grow)
for _,town in ipairs(workspace:GetChildren()) do grow(town) end
