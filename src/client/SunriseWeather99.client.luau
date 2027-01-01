-- Local weather and audio. No interaction with the music volume.
local L=game:GetService("Lighting")
local R=game:GetService("RunService")
local P=game:GetService("Players").LocalPlayer
local SS=game:GetService("SoundService")
local state=game:GetService("ReplicatedStorage"):WaitForChild("SunriseWeather99",45)
if not state then warn("Missing SunriseWeather99 server") return end
local V,F,A,C=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local min,max,clamp=math.min,math.max,math.clamp
local lite=game:GetService("UserInputService").TouchEnabled or script:GetAttribute("LightMode")==true
local terrain=workspace.Terrain
local clouds=terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
clouds.Parent=terrain clouds.Enabled=true
local styles={Clear={0,0,0},Cloudy={.74,0,0},Snow={.87,.29,0},Rain={.85,.14,.72},Storm={1,.26,1}}
local typ="Clear"
local cover,mist,rain,wet,inside=0,0,0,0,0
local shelter=false
local roads={}
local function road(o)
 if not o:IsA("BasePart") or o.Material~=Enum.Material.Asphalt or not o.CanCollide then return end
 if o:FindFirstAncestor("SunriseRoads92") or o:FindFirstAncestor("SunriseParking95") then
  roads[o]={o.Color,o.Reflectance}
 end
end
workspace.DescendantAdded:Connect(road)
workspace.DescendantRemoving:Connect(function(o)roads[o]=nil end)
for _,name in ipairs({"SunriseRoads92","SunriseParking95"})do
 local root=workspace:FindFirstChild(name)
 if root then for _,o in ipairs(root:GetDescendants())do road(o) end end
end
local lastWet=-1
local function pavement()
 local level=math.floor(wet*15+.5)
 if lastWet==level then return end
 lastWet=level
 for o,base in pairs(roads)do
  o.Color=base[1]:Lerp(C(22,33,45),level*.031)
  o.Reflectance=base[2]+level*.005
 end
end
local label,muted=nil,false
local musicId=script:GetAttribute("AmbienceId") or ""
local parts={{64,84},{85,96}}
local sounds={}
if musicId:match("^%d+$") then
 for i,t in ipairs(parts)do
  local s=Instance.new("Sound")
  s.Name=({"Rain99","Thunder99"})[i]
  s.SoundId="rbxassetid://"..musicId
  s.Volume=0 s.Looped=i==1
  s.PlaybackRegionsEnabled=true
  s.PlaybackRegion=NumberRange.new(t[1],t[2])
  s.LoopRegion=s.PlaybackRegion
  s.Parent=SS
  sounds[i]=s
 end
end
if sounds[1] then
 task.spawn(function()
  local s=sounds[1]
  local ok=pcall(function()game:GetService("ContentProvider"):PreloadAsync({s})end)
  if ok and s.IsLoaded and s.TimeLength>=96 then print("[Weather] Audio loaded",s.TimeLength)
  else warn("[Weather] Check audio permissions and full 97-second track",musicId) end
 end)
end
local function play(i,volume)
 local s=sounds[i]
 if not s or not s.IsLoaded then return end
 if muted then volume=0 end
 if volume>.001 and not s.IsPlaying then s.TimePosition=parts[i][1] s:Play() end
 s.Volume=volume
 if volume<=.001 and s.IsPlaying then s:Stop() end
end
task.spawn(function()
 local hud=P:WaitForChild("PlayerGui"):WaitForChild("TownHUD",35)
 local wallet=hud and hud:WaitForChild("Wallet",15)
 if not wallet then return end
 local b=Instance.new("TextButton")
 b.Name="Weather99" b.ZIndex=5 b.Position=UDim2.new(0,98,1,43)
 b.Size=UDim2.new(1,-98,0,33) b.Text="Sky" b.TextColor3=C(251,246,228)
 b.TextSize=13 b.BackgroundColor3=C(22,50,60) b.Font=Enum.Font.GothamBold
 local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,12) corner.Parent=b
 b.Parent=wallet label=b
 local tip=Instance.new("TextLabel")
 tip.Name="Forecast" tip.Size=UDim2.new(1,0,0,32) tip.Position=UDim2.new(0,0,1,81)
 tip.ZIndex=6 tip.BackgroundColor3=b.BackgroundColor3 tip.TextColor3=b.TextColor3
 tip.Visible=false tip.TextSize=12 tip.Font=Enum.Font.GothamMedium tip.Parent=wallet
 corner:Clone().Parent=tip
 local seq=0
 b.Activated:Connect(function()
  seq=seq+1 local token=seq
  if sounds[1] then muted=not muted end
  local upcoming=state:GetAttribute("Next") or typ
  tip.Text="Next  "..upcoming..(sounds[1] and (muted and "   •   FX off" or "   •   FX on") or "")
  tip.Visible=true
  task.delay(2.6,function() if token==seq then tip.Visible=false end end)
 end)
end)
local fx=Instance.new("Folder") fx.Name="LocalRain99" fx.Parent=workspace
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
params.RespectCanCollide=true
local function exclude(character)
 params.FilterDescendantsInstances=character and {fx,character} or {fx}
end
exclude(P.Character)
P.CharacterAdded:Connect(exclude)
local function indoors(pos)
 return workspace:Raycast(pos,V(0,90,0),params)~=nil
end
local random=Random.new()
local function tier102()
 return P:GetAttribute("VisualTier102") or (lite and 1 or 2)
end
local rows=8
local pool={}
local function init(count)
 for i=#pool+1,math.min(count,#pool+12) do
  local o=Instance.new("Part")
  o.Name="Drop" o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false
  o.CastShadow=false o.Size=V(.043,1.55,.043) o.Color=C(187,220,244)
  o.Material=Enum.Material.SmoothPlastic o.Transparency=1 o.Parent=fx
  local splash
  if i%4==0 then
   splash=o:Clone() splash.Name="Ripple" splash.Shape=Enum.PartType.Cylinder
   splash.Size=V(.025,.35,.35) splash.Parent=fx
  end
  pool[i]={o=o,s=splash}
 end
end
local function hide(d)
 d.o.Transparency=1 d.top=nil d.wait=nil
 if d.s then d.s.Transparency=1 d.time=nil end
end
local dtSum=0
local active=0
local function drops(dt)
 dtSum=dtSum+dt
 if dtSum<(({.05,.033,.024})[tier102()]) then return end
 dt=math.min(.085,dtSum) dtSum=0
 local camera=workspace.CurrentCamera
 local count=camera and not P:GetAttribute('HidePrecip10') and rain>.04 and not shelter and math.floor(({32,72,128})[tier102()]*rain) or 0
 if active==0 and count==0 then return end
 if #pool<count then init(count) count=math.min(count,#pool) end
 for j=count+1,active do hide(pool[j]) end
 local first=active==0 active=count
 if count==0 then return end
 local eye=camera.CFrame.Position
 local centre=eye+camera.CFrame.LookVector*12
 for i=1,count do
  local d=pool[i]
  if d.time then
   d.time=d.time+dt
   if d.time>.14 then d.s.Transparency=1 d.time=nil
   else
    local w=.14+d.time*3.4
    d.s.Size=V(.024,w,w) d.s.Transparency=.45+d.time*3.6
   end
  end
  if not d.top or (d.top-eye).Magnitude>55 then
   local x,z=random:NextNumber(-19,19),random:NextNumber(-19,19)
   local p=V(centre.X+x,eye.Y+55,centre.Z+z)
   local hit=workspace:Raycast(p,V(0,-87,0),params)
   local bottom=hit and hit.Position.Y or eye.Y-32
   d.top=V(p.X,eye.Y+16,p.Z)
   d.floor=bottom d.valid=hit and hit.Normal.Y>.8
   d.y=eye.Y+16-random:NextNumber(0,first and 24 or 4)
   if bottom>eye.Y+14 then d.y=eye.Y+16 d.wait=.32 end
  end
  if d.wait then
   d.wait=d.wait-dt d.o.Transparency=1
   if d.wait<=0 then d.wait=nil d.top=nil end
  else
   d.y=d.y-dt*49
   if d.y<d.floor+.85 then
    if d.s and d.valid and d.floor<eye.Y+4 then
     d.time=0 d.s.CFrame=F(d.top.X,d.floor+.06,d.top.Z)*A(0,0,math.pi/2)
    end
    d.top=nil d.o.Transparency=1
   else
    d.o.CFrame=F(d.top.X,d.y,d.top.Z)*A(0,0,.095)
    d.o.Transparency=.73-rain*.22
   end
  end
 end
end
local crowns={
SummitFir={{-0.019,0.430,-0.033},{0.043,0.321,-0.140},{0.031,0.307,0.083},{-0.131,0.270,-0.094},{0.135,0.264,-0.051},{-0.112,0.172,0.072},{-0.070,0.057,-0.234},{0.200,0.044,0.076},{0.121,0.026,-0.251},{-0.067,0.025,0.224}},
SilverBirch={{-0.016,0.432,-0.004},{-0.097,0.405,0.177},{-0.270,0.394,0.110},{0.150,0.393,-0.101},{0.189,0.375,0.087},{-0.006,0.368,-0.176},{-0.170,0.372,-0.076},{-0.070,0.370,0.347},{0.069,0.356,0.222},{-0.101,0.322,-0.301}},
AvenuePear={{-0.183,0.435,-0.090},{0.116,0.414,0.023},{-0.363,0.405,-0.087},{-0.139,0.382,0.134},{-0.232,0.384,0.273},{0.020,0.365,0.164},{0.037,0.360,-0.211},{0.160,0.356,0.269},{-0.298,0.382,-0.219},{0.264,0.330,0.101}},
HeritageOak={{0.091,0.448,-0.033},{0.242,0.424,-0.034},{-0.076,0.397,0.005},{0.076,0.364,0.132},{0.130,0.363,-0.223},{-0.079,0.330,-0.196},{-0.216,0.347,0.060},{0.174,0.268,0.221},{-0.275,0.253,-0.143},{0.314,0.286,-0.169}},
HoneyMaple={{0.026,0.430,-0.052},{-0.214,0.405,-0.111},{0.052,0.406,0.126},{0.192,0.377,-0.126},{-0.047,0.392,-0.228},{-0.131,0.373,0.192},{0.224,0.356,0.124},{-0.061,0.364,0.323},{-0.257,0.359,-0.252},{0.151,0.344,0.285}},
SakuraBloom={{0.076,0.437,0.076},{-0.104,0.362,0.056},{0.249,0.356,-0.144},{-0.016,0.343,-0.178},{-0.255,0.343,-0.064},{0.239,0.328,0.097},{-0.187,0.297,-0.267},{-0.065,0.282,0.197},{-0.253,0.240,0.193},{-0.046,0.241,-0.365}},
}
local snowDepth,fall=0,0
local snowColor=C(232,242,251)
local layers,flakes,ground={},{},{}
local rng=Random.new()
local function powder(cf,size,color)
 local p=Instance.new("Part")
 p.Name="Powder992"
 p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CastShadow=false
 p.Material=Enum.Material.Snow p.Color=color p.Size=size p.CFrame=cf p.Transparency=1
 p.Parent=fx
 return p
end
local function drifts993(o,cf,d,kind)
 local list={}
 layers[o]=list
 local function band(x,width,opacity,tint,top,depth,length)
  local height=depth or .025
  local p=powder(cf*F(x,d.Y*.5+top-height*.5,0),V(width,height,length or d.Z),tint)
  p.Name="Winter "..kind
  table.insert(list,{p,opacity})
  return p
 end
 if kind=="bay" then
  local special=o:GetAttribute("Kind")~="CAR"
  band(0,d.X,special and .33 or .66,snowColor,.011,.02)
  return
 end
 if kind=="furniture" then
  band(0,d.X+.025,.98,snowColor,.105,.12,d.Z+.025)
  return
 end
 if kind=="walk" then
  band(0,d.X,.88,snowColor,.021)
  if o.Name=="Promenade" and d.X>=5 and d.X<=10 and not lite then
   for _,s in ipairs({-1,1}) do
    band(s*(d.X/2-.24),.48,.91,snowColor,.092,.09)
   end
  end
  return
 end
 if kind=="disc" then
  local p=band(0,d.X,.7,C(215,227,239),.024)
  p.Shape=Enum.PartType.Cylinder
  p.Size=V(.025,d.X,d.Z)
  p.CFrame=p.CFrame*A(0,0,math.pi/2)
  return
 end
 local hill=kind=="hill"
 local opacity=hill and .90 or (kind=="lot" and .64 or .70)
 local tint=hill and C(233,241,248) or C(214,227,239)
 if (lite and hill) or kind=="junction" or kind=="lot" or d.X<18 then
  band(0,d.X,opacity,tint,.024)
  return
 end
 -- Keep every strip below the raised paint. Shorter inside strips follow the bend.
 local bend=hill and d.Z<6
 local function length(x)
  if not bend then return d.Z end
  return math.max(.2,(d.Z-(d.X>=23 and 1.34 or 1.22))*(1+x/65)+.045)
 end
 local track=hill and 1.13 or 1.32
 local lane=kind=="drive" and 0 or d.X*.245
 local axle=math.min(2.65,d.X*.108)
 local cuts=kind=="drive" and {-2.5,2.5} or {-lane-axle,-lane+axle,lane-axle,lane+axle}
 local left=-d.X*.5
 local function snowTo(right)
  local mid=(left+right)*.5
  if right>left then band(mid,right-left,opacity,tint,.029,.032,length(mid)) end
 end
 for _,x in ipairs(cuts) do
  snowTo(x-track*.5)
  band(x,track,hill and .81 or .60,tint,.015,.021,length(x))
  left=x+track*.5
 end
 snowTo(d.X*.5)
 if not lite and kind~="drive" then
  for _,s in ipairs({-1,1}) do
   local width=hill and .72 or 1.05
   local x=s*(d.X-width)*.5
   band(x,width,.95,snowColor,hill and .114 or .078,.115,length(x))
  end
 end
end
local dirty102=true
local lastDepth102=-1
local function coat(o)
 if layers[o] or not o:IsA("BasePart") or not o.Anchored or o.Transparency>.95 or o:IsDescendantOf(fx) then return end
 local d=o.Size
 dirty102=true
 local points=crowns[o.Name]
 if points and o:IsA("MeshPart") and o:FindFirstAncestor("SunriseTrees96") then
  local list={}
  layers[o]=list
  for i=1,math.min(#points,lite and 2 or (tier102()==3 and 9 or 5)) do
   local q=points[i]
   local cf=o.CFrame*F(q[1]*d.X,(q[2]+.012)*d.Y,q[3]*d.Z)
   local w=(.13+.046*math.sin(i*4))*math.min(d.X,d.Z)
   local p=powder(cf,V(1,1,1),snowColor)
   local mesh=Instance.new("SpecialMesh")
   mesh.MeshType=Enum.MeshType.Sphere mesh.Scale=V(w*1.32,w*.43,w) mesh.Parent=p
   list[i]={p,.94}
  end
  return
 end
 local street=o.Material==Enum.Material.Asphalt and (o:FindFirstAncestor("SunriseRoads92") or o:FindFirstAncestor("SunriseParking95"))
 local path=(o.Name=="Promenade" or o.Name=="Driveway" or o.Name=="Apron" or o.Name=="Kerb") and o.Material==Enum.Material.Concrete
 local roof=o:GetAttribute("SnowRoof")==true or o.Name:lower():find("roof",1,true)
 local parking=o:FindFirstAncestor("SunriseParking95")
 local bay=parking and o.Parent.Name=="Bays" and o:GetAttribute("Kind")~=nil
 local detail=(o.Name=="Handrail" and o:FindFirstAncestor("SunriseRails932"))
  or (o.Name=="Cap" and o:FindFirstAncestor("SunriseStreets93"))
  or (parking and (o.Name=="Crown" or o.Name=="Header" or o.Name=="Cart return"))
  or (o.Name=="Curb cap" and o:FindFirstAncestor("SunriseKerb983"))
 local bench=o.Name:lower():find("bench",1,true) or o:GetAttribute("SnowBench")==true
 if bench and d.X>=1 and d.Y<=1 and d.Z>=.35 and math.abs(o.CFrame.UpVector.Y)>.93 then
  local sky=workspace:Raycast(o.Position+V(0,d.Y*.5+.12,0),V(0,90,0),params)
  detail=detail or not sky
 end
 if not (street or path or roof or bay or detail) then return end
 local cf=o.CFrame
 if math.abs(cf.RightVector.Y)>.9 then
  cf=cf*A(0,0,math.pi/2) d=V(d.Y,d.X,d.Z)
 elseif math.abs(cf.LookVector.Y)>.9 then
  cf=cf*A(math.pi/2,0,0) d=V(d.X,d.Z,d.Y)
 end
 if cf.UpVector.Y<0 then cf=cf*A(math.pi,0,0) end
 if cf.UpVector.Y<.85 or (roof and math.min(d.X,d.Z)<4) then return end
 if roof then
  local p=powder(cf*F(0,d.Y/2+.087,0),V(d.X,.19,d.Z),snowColor)
  layers[o]={{p,.98}}
  return
 end
 local kind="town"
 if detail or o.Name=="Kerb" then kind="furniture"
 elseif bay then kind="bay"
 elseif o:IsA("Part") and o.Shape==Enum.PartType.Cylinder then kind="disc"
 elseif path then kind=o.Name=="Driveway" and "drive" or "walk"
 elseif parking then kind=o.Name=="Cafe lane" and "drive" or "lot"
 elseif o.Name=="Junction" then kind="junction"
 elseif o.Name=="Uphill lane" or o:FindFirstAncestor("Ridge Drive") then kind="hill"
 end
 drifts993(o,cf,d,kind)
end
local function thaw(o)
 local list=layers[o]
 if list then
  layers[o]=nil
  for _,piece in ipairs(list) do piece[1]:Destroy() end
 end
end
local activeSnow=false
workspace.DescendantRemoving:Connect(thaw)
workspace.DescendantAdded:Connect(function(o)
 if activeSnow then coat(o) end
end)
local function blanket()
 if activeSnow then return end
 activeSnow=true lite=tier102()==1 dirty102=true
 for _,m in ipairs({Enum.Material.Grass,Enum.Material.LeafyGrass,Enum.Material.Ground,Enum.Material.Rock,Enum.Material.Slate}) do
  ground[m]=terrain:GetMaterialColor(m)
 end
 local objects=workspace:GetDescendants()
 task.spawn(function()
  for i,o in ipairs(objects) do
   if not activeSnow then return end
   if o:IsDescendantOf(workspace) then coat(o) end
   if i%90==0 then task.wait() end
  end
 end)
end
local coatTime=0
local function winter(dt)
 local snow=typ=="Snow"
 fall=clamp(fall+(snow and dt/6 or -dt/4),0,1)
 snowDepth=clamp(snowDepth+(snow and dt/28 or -dt/(rain>.15 and 15 or 44)),0,1)
 if snow then blanket() end
 if not activeSnow then return end
 coatTime=coatTime+dt
 if coatTime<.45 then return end
 coatTime=0
 if not dirty102 and lastDepth102==snowDepth then return end
 dirty102=false lastDepth102=snowDepth
 for m,base in pairs(ground) do
  local rock=m==Enum.Material.Rock or m==Enum.Material.Slate
  terrain:SetMaterialColor(m,base:Lerp(snowColor,snowDepth*(rock and .47 or .94)))
 end
 if snowDepth<=0 then
  activeSnow=false
  for o in pairs(layers) do thaw(o) end
  return
 end
 for _,list in pairs(layers) do
  for _,piece in ipairs(list) do
   local alpha=1-snowDepth*piece[2]
   if math.abs(piece[1].Transparency-alpha)>.001 then piece[1].Transparency=alpha end
  end
 end
end
local elapsed,spin=0,0
local function flurry(dt)
 if fall==0 and #flakes==0 then return end
 elapsed=elapsed+dt
 if elapsed<(({.05,.033,.016})[tier102()]) then return end
 dt=min(.1,elapsed) elapsed=0 spin=spin+dt
 local camera=workspace.CurrentCamera
 local count=camera and not P:GetAttribute('HidePrecip10') and not shelter and math.floor(({48,124,245})[tier102()]*fall) or 0
 if count==0 then
  for _,f in ipairs(flakes) do f.p:Destroy() end
  table.clear(flakes)
  return
 end
 local eye=camera.CFrame.Position
 local centre=eye+camera.CFrame.LookVector*11
  count=math.min(count,#flakes+10)
 for i=1,math.max(count,#flakes) do
  local f=flakes[i]
  if i>count then
   if f.pos then f.p.Transparency=1 f.pos=nil end
  else
   if not f then
    local r=rng:NextNumber(.065,.20)
    local p=powder(F(eye),V(r,r,r),snowColor)
    p.Shape=Enum.PartType.Ball p.Material=Enum.Material.SmoothPlastic
    f={p=p,speed=3.3+r*19,phase=i*2.4} flakes[i]=f
   end
   if not f.pos or (f.pos-centre).Magnitude>43 then
    f.pos=centre+V(rng:NextNumber(-23,23),rng:NextNumber(-9,21),rng:NextNumber(-23,23))
    f.check=0
   end
   f.check=f.check-dt
   if f.check<=0 then
    local origin=V(f.pos.X,eye.Y+60,f.pos.Z)
    local hit=workspace:Raycast(origin,V(0,-96,0),params)
    f.bottom=hit and hit.Position.Y or eye.Y-24
    f.check=rng:NextNumber(.58,1.12)
   end
   local wave=spin*1.6+f.phase
   f.pos=f.pos+V(1.45+math.sin(wave)*1.2,-f.speed,math.cos(wave*.73)*1.1)*dt
   if f.pos.Y<=math.max(f.bottom+.07,eye.Y-16) then
    f.p.Transparency=1
    f.pos=V(centre.X+rng:NextNumber(-23,23),eye.Y+21,centre.Z+rng:NextNumber(-23,23))
    f.check=0
    if f.bottom>eye.Y+20 then f.pos=nil end
   else
    f.p.Position=f.pos
    f.p.Transparency=.16+.78*clamp(((f.pos-eye).Magnitude-20)/22,0,1)
   end
  end
 end
end
local pulse,thunder,bolt=0,0,nil
local function tick(dt)
 local camera=workspace.CurrentCamera
 local ch=P.Character
 local head=ch and ch:FindFirstChild("Head")
 if not camera then return end
 local eye=camera.CFrame.Position
 local pos=head and head.Position or eye
 local sheltered=indoors(pos)
 shelter=indoors(eye) or (sheltered and (eye-pos).Magnitude<16)
 typ=state:GetAttribute("Weather") or "Clear"
 winter(dt)
 local target=styles[typ] or styles.Clear
 local fast=state:GetAttribute("Preview")
 local k=1-math.exp(-dt/(fast and 1.05 or 9))
 cover=cover+(target[1]-cover)*k
 mist=mist+(target[2]-mist)*k
 rain=rain+(target[3]-rain)*k
 inside=inside+((sheltered and 1 or 0)-inside)*(1-math.exp(-dt*3))
 local melt993=typ~="Snow" and math.min(.82,snowDepth*2.7) or 0
 local moisture=math.max(rain,melt993)
 wet=wet+(moisture-wet)*(1-math.exp(-dt/(fast and 2 or (moisture>wet and 6 or 42))))
 pavement()
 clouds.Cover=.16+.77*cover clouds.Density=.25+.69*cover
 clouds.Color=C(255,250,241):Lerp(C(99,113,139),cover)
 L:SetAttribute("Cloud99",cover) L:SetAttribute("Rain99",rain) L:SetAttribute("Mist99",mist)
 local now=workspace:GetServerTimeNow()
 local period=fast and 6 or 26
 local n=math.floor(now/period)
 if typ=="Storm" and n~=bolt and rain>.48 then
  bolt=n pulse=now thunder=now+1.65
 end
 local glow=P:GetAttribute("Reduced102") and 0 or clamp(1-(now-pulse)/.7,0,1)
 L:SetAttribute("Flash99",glow*(1-inside*.65))
 if thunder>0 and now>=thunder then
  thunder=0
  if typ=="Storm" and not muted and sounds[2] and sounds[2].IsLoaded then
   local s=sounds[2] s.Volume=.32*(1-inside*.65) s.TimePosition=85 s:Play()
  end
 end
 local wet991=typ=="Rain" or typ=="Storm"
 if typ~="Storm" or muted then
  thunder=0
  if sounds[2] and sounds[2].IsPlaying then sounds[2]:Stop() end
 end
 play(1,wet991 and .34*rain*(1-inside*.74) or 0)
 if label then
  local title=typ
  local str=title..(muted and " · ×" or "")
  if label.Text~=str then label.Text=str end
 end
end
local acc=0
R.Heartbeat:Connect(function(dt)
 acc=acc+dt
 if acc>=.2 then tick(acc) acc=0 end
 drops(dt)
 flurry(dt)
end)
print("[Sunrise 9.9] Local weather ready",lite and "Light" or "Full",sounds[1] and "audio linked" or "visuals only")
