local players=game:GetService("Players")
local data=require(script.Parent.Services.PlayerData)
local market=game:GetService("MarketplaceService")
local phone=script.Parent.SunrisePhone10
local event=game:GetService("ReplicatedStorage").SunriseHomes104
local names={[0]="Guest studio","Willow","Cedar","Solstice"}
local active,slots,last,busy={},{},{},{}
local paths,tickets={},{}
local V=Vector3.new
local function path(n,pos,dir,offset)
 local start=pos+dir*offset
 paths[n]={pos=pos,arrive=CFrame.lookAt(start,start-dir),out=CFrame.lookAt(start,start+dir)}
end
local cedar=workspace:FindFirstChild("SunriseCedar107")
local fit=cedar and cedar:FindFirstChild("CedarFit")
if fit and fit:FindFirstChild("Welcome") then
 path(2,fit.Welcome.Position,V(0,0,1),7)
end
local district=workspace:FindFirstChild("SunriseDistrict108")
local codes={B2=3,B3=1,G2=0}
for _,site in ipairs(district and district:GetChildren() or {}) do
 local i=codes[site.Name:match("^(%w+) ")]
 local pos=site:GetAttribute("DoorPoint")
 if i and pos and site:FindFirstChild("Ground") then
  path(i,pos+V(0,.8,0),-site.Ground.CFrame.LookVector,6)
 end
end
local function clearPath(p)
 tickets[p]=nil p:SetAttribute("Path1091",nil)
end
local function near(p,n)
 local t=tickets[p]
 local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 return t and t.ch==p.Character and t.n==n and os.clock()<t.untilTime and r and (r.Position-paths[n].pos).Magnitude<12
end

local seen1093={[0]={},{},{},{}}
local function countVisit(p,n)
 local people=seen1093[n]
 if people[p.UserId] then return end
 people[p.UserId]=true
 local key="Visitors1093_"..n
 event:SetAttribute(key,(event:GetAttribute(key) or 0)+1)
end
local function vacant()
 local count=2
 for _,s in pairs(active) do if s.n==0 and not s.host then count=count-1 end end
 event:SetAttribute("Vacant",count)
 return count
end
local function sync(p)
 local level=data.Home104(p)
 p:SetAttribute("Keys104",level)
 return level
end
local function reply(p,t)
 if p.Parent==players then event:FireClient(p,"status",t) end
end
local invites, cooldown = {}, {}
local function cancel(s)
 local target=s.pending
 if target and invites[target]==s then
  invites[target]=nil
  target:SetAttribute("Invite109",nil)
 end
 s.pending=nil
end
local resting={}
local function stand98(p,moveBack)
 local t=resting[p]
 if not t then return end
 resting[p]=nil
 t.bed.player=nil
 if t.anim then t.anim:Cancel() end
 if t.death then t.death:Disconnect() end
 if t.prompt.Parent then
  t.prompt.ActionText="Lie down"
  t.prompt.ObjectText="Bed"
  t.prompt.Enabled=true t.make.Enabled=true
 end
 if t.root.Parent then
  if moveBack and p.Character==t.ch and t.h.Health>0 then
   t.root.CFrame=t.returnTo
   t.root.AssemblyLinearVelocity=Vector3.zero
   t.root.AssemblyAngularVelocity=Vector3.zero
  end
  t.root.Anchored=false
 end
 if t.h.Parent then t.h.AutoRotate=t.rotate end
 p:SetAttribute("Rest98",nil)
end
local function rest98(p,bed,q,make,cf)
 if resting[p] then
  if resting[p].bed==bed then stand98(p,true) end
  return
 end
 if bed.player then return reply(p,"This bed is occupied.") end
 local ch=p.Character
 local r=ch and ch:FindFirstChild("HumanoidRootPart")
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 if not h or not r or h.Health<=0 or h.SeatPart or h.Sit or r.Anchored or p:GetAttribute("DrivingId") then return end
 local t={root=r,h=h,ch=ch,rotate=h.AutoRotate,returnTo=r.CFrame,bed=bed,prompt=q,make=make}
 local pose=cf*CFrame.new(0,2.79+math.clamp(r.Size.Z*.52,.48,1.45),-.55)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(math.pi/2,0,0)
 t.anim=game:GetService("TweenService"):Create(r,TweenInfo.new(.43,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=pose})
 resting[p]=t bed.player=p make.Enabled=false
 t.death=h.Died:Connect(function()stand98(p,false)end)
 q.Enabled=false
 p:SetAttribute("Rest98",true)
 h.AutoRotate=false r.AssemblyLinearVelocity=Vector3.zero r.AssemblyAngularVelocity=Vector3.zero r.Anchored=true
 t.anim:Play()
end

local function leave(p,back)
 local s=active[p]
 if not s then return end
 stand98(p,true)
 active[p]=nil
 cancel(s)
 if s.host then
  s.host.guest=nil
  s.owner:SetAttribute("Guest109",nil)
 else
  if s.guest then leave(s.guest,true) end
  slots[s.id]=nil
 end
 vacant()
 p:SetAttribute("Mode109",nil)
 p:SetAttribute("Locked109",nil)
 p:SetAttribute("Inside104",nil)
 if back and s.char==p.Character and s.char.Parent then
  local h=s.char:FindFirstChildOfClass("Humanoid")
  if h and h.SeatPart then
   h.Sit=false
   local weld=h.SeatPart and h.SeatPart:FindFirstChild("SeatWeld")
   if weld and weld.Part1 and weld.Part1:IsDescendantOf(s.char) then weld:Destroy() end
  end
  s.char:PivotTo(s.back)
  if p.Parent==players then event:FireClient(p,"close") end
 end
 if s.model then s.model:Destroy() end
end
local F=CFrame.new
local C=Color3.fromHex
local lots={}
local pending98,access98={},{ {},{} }
-- Door and interior permission comes from the server profile or a current guest pass.
local function permitted110(p,s)
 if p.Parent~=players then return false end
 local level=data.Home104(p)
 if not level then return false end
 if data.Owns1101(level,s.n) then return true end
 local pass=access98[s.n][p]
 return pass~=nil and pass.limit>os.clock() and pass.owner.Parent==players and data.Owns1101(data.Home104(pass.owner),s.n)
end
local function release110(s,p)
 local record=s.allowed110[p]
 if record then
  record.folder:Destroy()
  s.allowed110[p]=nil
 end
end
local function gate110(s,p,ch,allow)
 local record=s.allowed110[p]
 if record and (not allow or record.ch~=ch) then release110(s,p) record=nil end
 if not allow then return end
 if not record then
  local f=Instance.new("Folder") f.Name="Pass"..p.UserId f.Parent=s.gate110
  record={folder=f,ch=ch,parts={}} s.allowed110[p]=record
 end
 for part,link in pairs(record.parts) do
  if not part:IsDescendantOf(ch) then link:Destroy() record.parts[part]=nil end
 end
 for _,part in ipairs(ch:GetDescendants()) do
  if part:IsA("BasePart") and not record.parts[part] then
   local link=Instance.new("NoCollisionConstraint")
   link.Part0=s.gate110 link.Part1=part link.Parent=record.folder
   record.parts[part]=link
  end
 end
end
local function outside(s,box,decor,w,d)
 local cedarLot=s.n==2
 local dark,oak,stone="202B33",cedarLot and "895538" or "AD7548","D6C7AE"
 local function trim(x,y,z,a,b,c,t)
  return decor("Cladding",x,y,z,a,b,c,t or oak,t==dark and "Metal" or "Wood")
 end
 local function pane(x,z,width,angle)
  local function bar(ix,y,iz,a,b,depth,col)
   local p=trim(0,0,0,a,b,depth,col)
   p.CFrame=s.cf*F(x,y,z)*CFrame.Angles(0,angle,0)*F(ix,0,iz)
  end
  bar(0,6.6,0,width,6.9,.22,dark)
  for i=-1,1 do bar(i*width/3,6.6,.14,width/3-.23,6.44,.11,"345265") end
  bar(0,8,.24,width,.13,.12,dark)
  bar(0,3.15,.12,width+.45,.23,.6,stone)
 end
 for _,side in ipairs({-1,1}) do
  local width=w-3.1
  box("Facade",side*(3.1+width/2),7,d,width,14,.6,"B3A48D")
  trim(side*3.21,4.73,d,.25,9.46,1.1,dark)
  for k=1,6 do trim(side*(3.3+k*.52),6.8,d+.47,.28,13.6,.26,oak) end
  trim(side*7.63,5.55,d+4.53,.54,11.1,.54,dark)
  trim(side*5.1,6.35,d+.71,.64,2.8,.33,dark)
  decor("Porch lamp",side*5.1,6.35,d+.92,.33,2.22,.12,"FBD699","Neon")
 end
 box("Transom",0,11.72,d,6.2,4.56,.6,"B3A48D")
 trim(0,9.54,d,6.7,.24,1.1,dark)
 trim(0,11.2,d+2.68,17,.55,6.6,dark)
 trim(0,10.88,d+2.68,16.66,.11,6.5,oak)
 trim(0,14.34,0,w*2+2.3,.78,d*2+2.3,dark)
 if cedarLot then
  box("Landing",0,-.32,d+3.5,16.28,.64,6.4,stone,"Concrete")
  box("Entry step",0,-.52,d+7.12,13.8,.45,1.1,stone,"Concrete")
  trim(19,14.96,16,28,.7,24,dark)
  trim(-21,14.9,18,23,.6,20,oak)
  pane(19,d+.42,17,0)
  trim(-24,5,d+.4,19,10,.23,dark)
  for i=1,12 do trim(-24,i*.77,d+.61,18.35,.7,.18,oak) end
  for i=1,4 do trim(-35+4.4*i,8.1,d+.76,4,1.3,.15,"2D4653")end
  for _,side in ipairs({-1,1})do
   for _,k in ipairs({-18,0,18})do pane(side*(w+.42),k,9,side*math.pi/2)end
   pane(side*20,-d-.42,12,math.pi)
  end
  box("Lawn",0,-1.09,13.05,96,.77,91.3,"51754C","Grass")
  box("Walkway",0,-.77,d+14.1,7.25,.56,20,"B6B2A6","Concrete")
  box("Driveway",-21.65,-.81,d+13.3,19.2,.6,26.6,"ACA89F","Concrete")
  for _,i in ipairs({-1,1}) do
   trim(i*44,1.22,3,.6,3.7,54,oak)
   trim(i*44,3.17,3,.68,.21,54,dark)
  end
 else
  box("Landing",0,-.28,d+2.7,16,.56,5.4,stone,"Concrete")
  box("Entry walk",0,-.44,d+5.68,8.85,.34,.62,"BFBAAF","Concrete")
  box("Lawn",0,-.84,3,74,.54,50,"54754D","Grass")
  for _,i in ipairs({-1,1}) do
   pane(i*12.5,d+.4,9,0) pane(i*11,-d-.4,9,math.pi)
   for _,j in ipairs({-1,1})do pane(i*(w+.4),j*8,8,i*math.pi/2)end
   trim(i*18.8,7,d+.48,1.4,14,.45,stone)
   trim(i*13,1,d+2,10,2,2,"436749")
   trim(i*27,4,7,1.4,9,1.4,oak)
   for j=-1,1 do
    local tree=decor("Oak",i*27+j*2,9+math.abs(j)*-1,7+j*2,9,9,9,j==0 and "436B54" or "587854","Grass")
    tree.Shape=Enum.PartType.Ball
   end
  end
  for k=1,11 do trim(0,14.9+k*.38,0,50-k*4,.4,44,"524542")end
 end
 local door=Instance.new("Model") door.Name="Swing" door.Parent=s.model
 local hinge=s.cf*F(-3.1,0,d)
 door.WorldPivot=hinge
 local function slab(x,y,z,a,b,c,t)
  local p=trim(x,y,d+z,a,b,c,t) p.Parent=door return p
 end
 local leaf=slab(0,4.72,0,6.19,9.42,.34,"603B2C")
 leaf.CanCollide=true leaf.CanQuery=true
 for _,side in ipairs({-1,1})do
  for j=1,12 do slab(0,j*.77-.28,side*.19,6.12,.735,.07,oak) end
  slab(2.29,4.65,side*.33,.17,3.8,.22,dark)
  slab(2.29,4.65,side*.46,.095,3.3,.05,"CFAC74")
 end
 door.WorldPivot=hinge
 local anchor=decor("Door control",1.4,4,d,.15,.15,.15,dark) anchor.Transparency=1
 local prompt=Instance.new("ProximityPrompt") prompt.ObjectText=names[s.n] prompt.ActionText="Open door"
 prompt.MaxActivationDistance=9 prompt.RequiresLineOfSight=false prompt.HoldDuration=.15 prompt.Parent=anchor
 local progress=Instance.new("NumberValue") progress.Parent=anchor
 progress.Changed:Connect(function(angle)door:PivotTo(hinge*CFrame.Angles(0,angle,0))end)
 local moving,open,rev=false,false,0
 local function restore(id)
  if not s.model.Parent or id~=rev or moving or open then return end
  for _,pl in ipairs(players:GetPlayers())do
   local r=pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
   if r then
    local v=hinge:PointToObjectSpace(r.Position)
    if v.Y> -1 and v.Y<11 and v.X> -1.2 and v.X<7.4 and math.abs(v.Z)<1.7 then
     task.delay(.15,function()restore(id)end) return
    end
   end
  end
  leaf.CanCollide=true
 end
 prompt.Triggered:Connect(function(p)
  local ch=p.Character
  local r=ch and ch:FindFirstChild("HumanoidRootPart")
  local h=ch and ch:FindFirstChildOfClass("Humanoid")
  if moving or not r or not h or h.Health<=0 or h.SeatPart or (r.Position-anchor.Position).Magnitude>10 then return end
  local v=s.cf:PointToObjectSpace(r.Position)
  if not permitted110(p,s) then
   return reply(p,"Locked · Buy this home or accept an invitation.")
  end
  gate110(s,p,ch,true)
  moving=true prompt.Enabled=false leaf.CanCollide=false
  rev=rev+1 local id=rev
  open=not open
  local goal=open and math.rad(v.Z>=d and 94 or -94) or 0
  local t=game:GetService("TweenService"):Create(progress,TweenInfo.new(.58,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Value=goal})
  t.Completed:Once(function()
   moving=false prompt.ActionText=open and "Close door" or "Open door" prompt.Enabled=true
   if not open then restore(id) end
  end)
  t:Play()
 end)
end

local function build(s)
 local n=s.n
 local big=n>=2
 local vip=n==3
 local w,d=big and 38 or (n==1 and 25 or 21),big and 32 or (n==1 and 22 or 18)
 s.halfWidth=w s.halfDepth=d
 local m=s.model
 local cream,wood,dark,linen,accent,metal="A39584",vip and "77442E" or "825A42","202E39","CCBBA6",vip and "315073" or "34766D",vip and "E3B468" or "AFB9B9"
 local function box(name,x,y,z,a,b,c,color,mat,kind)
  local q=Instance.new(kind or "Part")
  q.Anchored=true q.Size=Vector3.new(a,b,c)
  q.CFrame=(s.cf or F(s.origin))*F(x,y,z)
  q.Material=Enum.Material[mat or "SmoothPlastic"] q.Color=Color3.fromHex(color)
  q.Name=name q.Parent=m return q
 end
 local tween=game:GetService("TweenService")
 local function move(part,goal,seconds)
  tween:Create(part,TweenInfo.new(seconds,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),goal):Play()
 end
 local function use(part,title,action,range,fn)
  local q=Instance.new("ProximityPrompt")
  q.ActionText=action q.ObjectText=title q.RequiresLineOfSight=false
  q.MaxActivationDistance=range q.HoldDuration=.18 q.Parent=part
  local nextUse=0
  q.Triggered:Connect(function(p)
   if s.cf and not permitted110(p,s) then return reply(p,"This home is locked.") end
   local a=active[p]
   local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if (not s.cf and (not a or a.loading or (a~=s and a.host~=s))) or not r or not q.Enabled or os.clock()<nextUse or (r.Position-part.Position).Magnitude>range+1.5 then return end
   if resting[p] then return end
   nextUse=os.clock()+.65
   fn(p,q)
  end)
  return q
 end
 local function decor(...)
  local q=box(...) q.CanCollide=false q.CanTouch=false return q
 end
 local function plant(x,y,z)
  decor("Clay",x,y+.72,z,1.65,1.44,1.65,"976B52","Concrete")
  for i=-1,1 do
   local leaf=decor("Leaf",x+i*.55,y+2.2,z,1.02,2.55,.76,i==0 and "395D4D" or "547661","Grass")
   leaf.Shape=Enum.PartType.Ball leaf.CFrame=leaf.CFrame*CFrame.Angles(0,i*.68,-i*.57)
  end
 end
 local lamps={}
 local function scene(index)
  for _,l in ipairs(lamps) do
   move(l,{Brightness=({.70,.32,.92,0})[index],Color=Color3.fromHex(({"FFDCB4","FFA76B","FFF2D9","FFDCB4"})[index])},.45)
   move(l.Parent,{Color=Color3.fromHex(({"B59C7B","936346","D1C2AD","494443"})[index])},.45)
  end
 end
 local function pocket(x,z)
  local pieces={}
  for _,side in ipairs({-1,1}) do
   local function panel(o)
    table.insert(pieces,{o,o.CFrame,side})
   end
   panel(box("Pocket door",x,4.26,z+side*1.5,.24,8.5,3,"684635","Wood"))
   if side==1 then
    panel(decor("Meeting strip",x,4.24,z,.28,8.46,.065,"362820"))
   end
   for _,face in ipairs({-1,1}) do
    panel(decor("Brass pull",x+face*.15,4,z+side*.42,.052,1.72,.15,"C69B61","Metal"))
   end
   decor("Jamb",x,4.25,z+side*3.03,.55,8.5,.17,dark)
  end
  local sensor=decor("Latch",x,4,z,.1,.1,.1,dark) sensor.Transparency=1
  local open=false
  local rev=0
  local function solid(value)
   for _,piece in ipairs(pieces) do
    if piece[1].Name=="Pocket door" then piece[1].CanCollide=value end
   end
  end
  local function settle(id)
   if not m.Parent or open or rev~=id then return end
   for _,player in ipairs(players:GetPlayers()) do
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then
     local delta=root.Position-sensor.Position
     if math.abs(delta.X)<1.8 and math.abs(delta.Z)<4 and math.abs(delta.Y)<6 then
      task.delay(.35,function()settle(id)end)
      return
     end
    end
   end
   solid(true)
  end
  use(sensor,(big and z==0 or not big and z<0) and "Bathroom" or (big and x<0 and z>0 and (vip and "Cinema" or "Garage") or "Bedroom"),"Slide open",5.7,function(p,q)
   open=not open
   rev=rev+1 local id=rev
   solid(false)
   if not open then task.delay(.47,function()settle(id)end)end
   for _,v in ipairs(pieces) do
    move(v[1],{CFrame=v[2]*CFrame.new(0,0,open and v[3]*3.05 or 0)},.43)
   end
   q.ActionText=open and "Slide shut" or "Slide open"
  end)
 end

 local function wall(x,z,a,c)
  return box("Wall",x,7,z,a,14,c,cream)
 end
 local function divider(x,z1,z2)
  local z=(z1+z2)/2
  wall(x,(z1+z-3)/2,.44,z-3-z1)
  wall(x,(z+3+z2)/2,.44,z2-z-3)
  pocket(x,z)
  box("Lintel",x,11.25,z,.44,5.5,6,cream)
  decor("Pocket track",x,8.51,z,.59,.37,6.24,dark)
 end
 local function lamp(x,z)
  local bulb=decor("Downlight",x,13.72,z,2.7,.19,1.3,"B59C7B")
  decor("Recess",x,13.88,z,3,.14,1.56,dark)
  local l=Instance.new("SpotLight") l.Face=Enum.NormalId.Bottom l.Angle=124
  l.Range=23 l.Brightness=.70 l.Color=Color3.fromHex("FFDCB4") l.Parent=bulb lamps[#lamps+1]=l
 end
 local function bed(x,z)
  local throw=decor("Runner",x,2.69,z+3.1,8.12,.11,1.9,"C18A58","Fabric")
  local tidy=true
  local linenPrompt=use(throw,"Bedroom","Fold duvet",6,function(p,q)
   tidy=not tidy
   move(throw,{Size=Vector3.new(8.12,.11,tidy and 1.9 or 4.5),CFrame=(s.cf or F(s.origin))*F(x,2.69,z+(tidy and 3.1 or 1.8))},.45)
   q.ActionText=tidy and "Fold duvet" or "Make bed"
  end)
  local bedState={}
  local point=decor("Rest",x,3.22,z-2,.24,.24,.24,dark)
  point.Transparency=1
  local cf=(s.cf or F(s.origin))*F(x,0,z)
  local sleep=use(point,"Bed","Lie down",7,function(p,q)
   rest98(p,bedState,q,linenPrompt,cf)
  end)
  sleep.KeyboardKeyCode=Enum.KeyCode.E
  sleep.GamepadKeyCode=Enum.KeyCode.ButtonX
  linenPrompt.KeyboardKeyCode=Enum.KeyCode.F
  linenPrompt.GamepadKeyCode=Enum.KeyCode.ButtonY
  sleep.Name="BedRest99" linenPrompt.Name="BedLinen99"
  for _,q in ipairs({sleep,linenPrompt}) do
   q.Style=Enum.ProximityPromptStyle.Custom
   q.HoldDuration=0
   q.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton
   q.MaxActivationDistance=7
  end

  decor("Art frame",x,7,z-5.13,6,3.5,.18,dark)
  decor("Canvas",x,7,z-5,5.7,3.2,.1,"BD956C","Fabric")
  decor("Horizon",x,6.5,z-4.91,5.7,1.25,.1,"47635F")
  local sun=decor("Sun",x+1.2,7.6,z-4.88,1.18,1.18,.12,"DBB772")
  sun.Shape=Enum.PartType.Ball

  box("Frame",x,.68,z,8.4,1.36,10,wood,"Wood")
  box("Headboard",x,2.4,z-5,8.6,4.8,.45,accent,"Fabric")
  box("Mattress",x,1.88,z,8,1.05,9.8,linen,"Fabric")
  box("Duvet",x,2.49,z+1.6,8.1,.3,6.6,accent,"Fabric")
  for _,i in ipairs({-2,2}) do box("Pillow",x+i,2.69,z-3.1,3.45,.56,2,linen,"Fabric") end
 end
 local function bath(x,z)
  box("Vanity",x,1.6,z,5,3.2,2.6,wood,"Wood")
  box("Basin",x,3.42,z,5.2,.44,2.8,linen,"Marble")
  box("Mirror",x,6.3,z-1.18,4.6,4,.15,"ADC5CD","Glass")
  local sign=x>0 and 1 or -1
  box("Shower tray",x+sign*6,.18,z+1.8,5,.36,6,linen,"Marble")
  local glass=box("Shower",x+sign*3.5,4,z+1.8,.14,8,6,"B2D8E1","Glass") glass.Transparency=.55
  local head=box("Rain shower",x+sign*6,7.6,z,1.6,.3,2.8,metal,"Metal")
  local dial=box("Mixer",x+sign*6,4,z-1.18,.64,.64,.34,dark,"Metal")
  local drops={}
  for i=-2,2 do
   local jet=decor("Water",x+sign*6+i*.32,3.92,z+.63*(i%2),.06,7,.06,"7ABACB","Glass")
   jet.Transparency=1 drops[#drops+1]=jet
  end
  local running=false
  local version=0
  use(dial,"Rain shower","Start",6,function(p,q)
   version=version+1 local id=version
   local function set(on)
    running=on q.ActionText=on and "Stop" or "Start"
    for _,v in ipairs(drops) do move(v,{Transparency=on and .46 or 1},.25) end
   end
   set(not running)
   if running then task.delay(18,function() if m.Parent and version==id then set(false) end end) end
  end)

  box("WC",x,1,z+6,2.4,2,3,linen)
  box("Tank",x,2,z+7.4,2.5,4,.86,linen)
 end
 local function kitchen(x,z)
  box("Cabinets",x,1.72,z,12,3.44,3.6,wood,"Wood")
  box("Stone",x,3.62,z,12.2,.36,3.8,linen,"Marble")
  for i=-2,2 do
   decor("Walnut door",x+i*2.36,7.95,z+.12,2.26,2.87,.18,"78523D","Wood")
   decor("Pull",x+i*2.36,6.8,z+.25,1.1,.07,.08,"C89B65","Metal")
  end
  local hob=box("Hob",x-3,3.85,z,4,.1,2.6,dark)
  local function round(name,y,width,height,color)
   local a=decor(name,x-3,y,z,height,width,width,color)
   a.Shape=Enum.PartType.Cylinder a.CFrame=a.CFrame*CFrame.Angles(0,0,math.pi/2)
   return a
  end
  local ring=round("Burner",3.936,2.27,.05,"534E4B")
  local pan=round("Skillet",4.08,2.03,.23,"303336")
  decor("Pan handle",x-1.67,4.15,z,1.22,.18,.28,dark)
  local stack={}
  for i=1,3 do
   stack[i]=round("Pancake",4.14+.16*i,1.68,.155,"D69853") stack[i].Transparency=1
  end
  local butter=decor("Butter",x-3,4.81,z,.44,.19,.4,"F4C95E") butter.Transparency=1
  local cooked=false
  use(pan,"Kitchen","Cook pancakes",6.5,function(p,q)
   if cooked then
    for _,v in ipairs(stack) do v.Transparency=1 end
    butter.Transparency=1 cooked=false q.ActionText="Cook pancakes"
    reply(p,"Breakfast finished!") return
   end
   q.Enabled=false ring.Color=Color3.fromHex("C24A27")
   for i=1,3 do
    task.wait(1)
    if not m.Parent then return end
    stack[i].Transparency=0
   end
   butter.Transparency=0 ring.Color=Color3.fromHex("534E4B")
   cooked=true q.ActionText="Eat pancakes" q.Enabled=true
  end)

  box("Sink",x+3,3.86,z,3.3,.12,2.4,metal,"Metal")
  box("Tap",x+3,4.45,z-1,.3,1.3,.45,dark)
  box("Upper",x,8,z-.85,12,3,1.8,accent)
  box("Fridge",x+8.3,4,z,4,8,4,metal,"Metal")
  box("Handle",x+7,4,z+2,.2,3,.4,dark)
 end
 local function lounge(x,z)
  box("Rug",x,.045,z,16,.09,14,"897463","Fabric").CanCollide=false
  box("Sofa",x-5,.85,z,4,1.7,10,accent,"Fabric")
  box("Back",x-6.8,2,z,.75,4,10,accent,"Fabric")
  for _,i in ipairs({-3,0,3}) do
   local chair=box("Cushion",x-4.8,1.94,z+i,3,.48,2.9,accent,"Fabric","Seat")
   chair.CFrame=chair.CFrame*CFrame.Angles(0,-math.pi/2,0)
  end
  box("Low table",x+.8,.94,z,2.5,1.8,5,wood,"Wood")
  box("Console",x+7,1.2,z,2,2.4,10,wood,"Wood")
  box("TV",x+7.5,5.2,z,.35,5.5,9.6,dark)
  local screen=box("Screen",x+7.28,5.2,z,.08,5.1,9.2,"152539","Glass")
  local gui=Instance.new("SurfaceGui") gui.Face=Enum.NormalId.Left gui.CanvasSize=Vector2.new(720,400)
  gui.LightInfluence=.12 gui.Enabled=false gui.Parent=screen
  local label=Instance.new("TextLabel") label.Size=UDim2.fromScale(1,1)
  label.Font=Enum.Font.GothamBold label.TextSize=39 label.TextColor3=Color3.fromHex("FFE2AF")
  label.BorderSizePixel=0 label.Parent=gui
  local channel,revision=0,0
  local remote=decor("Remote",x+.8,1.94,z,.7,.12,1.5,dark)
  use(remote,"Sunrise TV","Power on",7,function(p,q)
   channel=(channel+1)%3 revision=revision+1 local token=revision
   gui.Enabled=channel~=0
   q.ActionText=({"Next channel","Power off"})[channel] or "Power on"
   if channel==1 then
    label.BackgroundColor3=Color3.fromHex("153744")
    task.spawn(function()
     while revision==token and channel==1 and m.Parent do
      label.Text="SUNRISE   /   LOCAL\n\n"..game:GetService("Lighting").TimeOfDay:sub(1,5).."    •    "..#players:GetPlayers().." in town"
      task.wait(2)
     end
    end)
   elseif channel==2 then
    label.BackgroundColor3=Color3.fromHex("613C37")
    label.Text="CEDAR   /   KITCHEN\n\nBreakfast special\nHoney butter pancakes"
   end
  end)

 end
 box("Parquet",0,-.5,0,w*2,1,d*2,wood,"WoodPlanks")
 box("Roof",0,14.5,0,w*2+1,1,d*2+1,cream)
 if s.cf then outside(s,box,decor,w,d) else wall(0,d,2*w,.6) end wall(0,-d,2*w,.6)
 for _,i in ipairs({-1,1}) do wall(i*w,0,.6,2*d) end
 if not s.cf then
 local threshold=decor("Threshold",0,4.4,d-.33,5.65,8.8,.045,"121C23")
 local door=decor("Front door",0,4.4,d-.52,5.5,8.8,.29,"553725","Wood")
 local panels={door,decor("Pull",2,4,d-.81,.18,2,.4,"B69361","Metal")}
 for i=1,4 do
  panels[#panels+1]=decor("Inlay",-2.55+i*.33,4.4,d-.68,.085,8.55,.05,"B69361")
 end
 local closed={}
 for i,o in ipairs(panels) do closed[i]=o.CFrame end
 local function slide(open)
  for i,o in ipairs(panels) do move(o,{CFrame=closed[i]*CFrame.new(open and 5.48 or 0,0,open and .6 or 0)},.36) end
 end
 s.arrival=function()
  for i,o in ipairs(panels) do o.CFrame=closed[i]*CFrame.new(5.48,0,.6) end
  task.delay(.22,function()if m.Parent then slide(false) end end)
 end
 use(threshold,names[n],"Step outside",8,function(p,q)
  local t=active[p]
  q.Enabled=false slide(true)
  task.delay(.38,function()
   if active[p]==t then leave(p,true) end
   if m.Parent then slide(false) q.Enabled=true end
  end)
 end)
 end
 if big then
  for _,i in ipairs({-1,1}) do
   for _,z in ipairs({-7,7}) do wall(i*29,z,18,.45) end
   divider(i*20,-d,-7) divider(i*20,-7,7) divider(i*20,7,d)
   bed(i*29,-24) bath(i*26,-5.35)
   for _,z in ipairs({-21,0,21}) do lamp(i*29,z) end
  end
  bed(29,18)
  kitchen(-2,-29.7)
  box("Island",4,1.7,-13,5,3.4,7,accent)
  box("Island top",4,3.53,-13,5.3,.26,7.3,linen,"Marble")
  box("Dining table",-6,3,-9,6,.4,9,wood,"Wood")
  for _,i in ipairs({-1,1}) do
   box("Pedestal",-6,1.42,-9+i*3,2,2.84,1,dark)
   for _,j in ipairs({-1,1}) do
    local seat=box("Dining seat",-6+i*4.5,1.7,-9+j*2,2.2,.6,2.2,accent,"Fabric","Seat")
    seat.CFrame=seat.CFrame*CFrame.Angles(0,i*math.pi/2,0)
   end
  end
  lounge(8,12)
  lamp(11,12) lamp(-11,12)
  plant(-16,0,26)
  if vip then
   box("Cinema wall",-29,5,7.5,16,9,.42,dark)
   box("Projection",-29,5.3,7.77,14,7,.16,"8F9CA4","SmoothPlastic")
   for _,z in ipairs({16,22}) do
    box("Bench back",-29,2,z+1.8,13,4,.6,accent,"Fabric")
    for _,x in ipairs({-33,-29,-25}) do box("Cinema seat",x,1.2,z,3.9,2.4,3.4,accent,"Fabric","Seat") end
   end
  else
   box("Garage slab",-29,.09,19.5,17,.18,24,"889094","Concrete")
   for i=1,6 do box("Garage panel",-29,i*1.45-.64,31.5,15,1.4,.3,metal,"Metal") end
   for _,x in ipairs({-35,-23}) do box("Bay line",x,.195,16,.17,.03,14,linen) end
  end
  lamp(0,-22) lamp(0,-5) lamp(0,24)
 else
  wall(-w+6.5,0,13,.4) divider(-w+13,-d,0)
  bath(-w+9,-d+1.7)
  bed(-w+6,6)
  if n==1 then divider(-w+13,0,d) end
  kitchen(w-11,-d+2.4) lounge(w-9,4)
  lamp(0,7)
  lamp(-w+6,-6) lamp(-w+6,6) lamp(w-8,-d+6) lamp(w-8,6)
 end
 if not big then lamp(0,-9) lamp(w-8,d-5) end
 local sw=box("Dimmer",-4.2,4,d-.43,.87,1.44,.24,dark,"Metal")
 decor("Indicator",-4.2,4.25,d-.575,.45,.12,.06,"E9B674")
 local mode=1
 use(sw,"House lights","Evening",5.5,function(p,q)
  mode=mode%4+1 scene(mode)
  q.ActionText=({"Evening","Reading","Off","Warm"})[mode]
 end)
 for _,i in ipairs({-1,1}) do
  decor("Entrance trim",i*2.94,4.4,d-.43,.28,8.93,.45,wood,"Wood")
  decor("Skirting",i*(w+3)/2,.24,d-.38,w-3,.48,.17,dark)
  decor("Skirting",i*(w-.38),.24,0,.17,.48,2*d,dark)
 end
 decor("Header",0,8.94,d-.43,6.16,.25,.45,wood,"Wood")
 decor("Doormat",0,.045,d-2.3,6,.09,3,"735E4B","Fabric")
 if big then
  plant(15,0,27)
  plant(-15,0,-24)
  for i=0,8 do decor("Oak fin",5.2+i*.72,6.9,d-.48,.38,13.8,.36,"79543D","Wood") end
  decor("Entry shelf",7.9,3.2,d-1.15,6.2,.32,1.5,dark)
  for _,x in ipairs({-8,-4}) do
   decor("Pendant cable",x,11.45,-9,.07,5.1,.07,dark)
   decor("Brass pendant",x,8.8,-9,2.15,.78,2.15,"B0834B","Metal")
   decor("Diffuser",x,8.36,-9,1.8,.12,1.8,"D3B28B")
  end
 end

 m.Parent=workspace
end

local function ready(p,ch)
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 return not resting[p] and p.Parent==players and ch==p.Character and h and h.Health>0 and ch:FindFirstChild("HumanoidRootPart") and not h.SeatPart and not p:GetAttribute("DrivingId") and not p:GetAttribute("StockTarget") and not p:GetAttribute("GroveCart")
end
local folder=Instance.new("Folder") folder.Name="Walk1094" folder.Parent=event
local function installLot(n,cf,site)
 local s={n=n,cf=cf,model=Instance.new("Model")}
 s.model.Name=names[n].."Walk97"
 s.model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 build(s)
 local replica=Instance.new("Model") replica.Name=tostring(n)
 local function copy(p)
  if p:IsA("BasePart") and p.Transparency<.99 then
   local q=p:Clone()
   for _,o in ipairs(q:GetChildren())do if not o:IsA("SurfaceAppearance") and not o:IsA("Texture") then o:Destroy()end end
   q.CFrame=cf:ToObjectSpace(p.CFrame) q.Parent=replica
  end
 end
 for _,p in ipairs(s.model:GetDescendants()) do copy(p) end
 for _,p in ipairs(site:GetDescendants())do
  if p:IsA("MeshPart") then
   if n==2 and p.Name:find("CedarTree",1,true) then copy(p) else p.Transparency=1 end
  end
  if p:IsA("BasePart") and p.Name~="Ground" and p.Name~="Footpath" and p.Name~="Drive apron" and p.Name~="Door path" and p.Name~="Garden border" then
   p.CanCollide=false p.CanQuery=false
  end
  if p:IsA("ProximityPrompt") then p.MaxActivationDistance=0 p.Enabled=false end
  if p.Name=="CedarHUD" then p.Enabled=false end
 end
 -- Keep the barrier independent of the moving door and out of the phone preview.
 local gate=Instance.new("Part")
 gate.Name="AccessBarrier110" gate.Size=V(6.6,10,.45)
 gate.Anchored=true gate.Transparency=1 gate.CanTouch=false gate.CanCollide=true
 gate.CastShadow=false gate.CFrame=cf*F(0,5,s.halfDepth) gate.Parent=s.model
 s.gate110=gate s.allowed110={}
 replica.Parent=folder lots[n]=s
end
installLot(2,F(fit.Welcome.Position-V(0,3.965,31.42)),cedar)
local willow=district:FindFirstChild("B3 Willow")
installLot(1,willow.Ground.CFrame*F(0,3.58,-3),willow)
local function track97(p,root)
 local id
 local ch=p.Character
 for n,s in pairs(lots)do
  if root and ch then
   local v=s.cf:PointToObjectSpace(root.Position)
   local inside=math.abs(v.X)<s.halfWidth and math.abs(v.Z)<s.halfDepth and v.Y>0 and v.Y<14
   local near=math.abs(v.X)<18 and math.abs(v.Z-s.halfDepth)<18 and v.Y> -4 and v.Y<18
   local allowed=(inside or near) and permitted110(p,s)
   gate110(s,p,ch,near and allowed)
   if inside and allowed then id=n
   elseif inside then
    local h=ch:FindFirstChildOfClass("Humanoid")
    if h and h.Health>0 then
     stand98(p,false)
     if h.SeatPart then
      local weld=h.SeatPart:FindFirstChild("SeatWeld")
      h.Sit=false
      if weld and weld.Part1 and weld.Part1:IsDescendantOf(ch) then weld:Destroy() end
     end
     ch:PivotTo(s.cf*F(0,3.8,s.halfDepth+6))
     root.AssemblyLinearVelocity=Vector3.zero root.AssemblyAngularVelocity=Vector3.zero
     reply(p,"Access required · You are outside "..names[n]..".")
    end
   end
  else release110(s,p) end
 end
 if p:GetAttribute("Walk97")~=id then
  p:SetAttribute("Walk97",id)
  if id then countVisit(p,id)end
 end
end
local function exteriorVisit(p,op,n,level)
 local s=lots[n]
 if op~="enter" and op~="tour" then return end
 if op=="enter" and not data.Owns1101(level,n) then return reply(p,"Buy this house or accept an invitation.") end
 local ch=p.Character
 if not ready(p,ch) then return reply(p,"Stand up and return your cart first.")end
 local cf=s.cf*F(0,3.8,s.halfDepth+(n==2 and 12 or 6))
 if workspace.StreamingEnabled then pcall(function()p:RequestStreamAroundAsync(cf.Position,4)end)end
 if not ready(p,ch) or active[p] then return end
 if resting[p] then return end
 -- Preview only places the visitor outside.
 clearPath(p)
 ch:PivotTo(cf) ch.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
 event:FireClient(p,"close",op=="tour" and "Exterior preview · A key or invitation is required" or "Open the door and walk inside")
end
players.PlayerRemoving:Connect(function(p)for _,s in pairs(lots)do release110(s,p) end end)

local function drop98(target)
 local item=pending98[target]
 if not item then return end
 pending98[target]=nil
 target:SetAttribute("HouseInvite98",nil)
 target:SetAttribute("Inviter98",nil)
end
local function endAccess98(p,n)
 for target,item in pairs(pending98) do
  if item.owner==p and item.n==n then drop98(target) end
 end
 for target,item in pairs(access98[n])do
  if item.owner==p then access98[n][target]=nil end
 end
end
players.PlayerRemoving:Connect(function(p)
 stand98(p,false) drop98(p)
 for n=1,2 do endAccess98(p,n) access98[n][p]=nil end
end)
local function social98(p,op,n,id)
 if op=="decline98" then
  local item=pending98[p]
  if item then drop98(p) reply(item.owner,p.Name.." declined.") end
  return
 end
 if active[p] or resting[p] or (n~=1 and n~=2) then return reply(p,"Stand up and leave the private room first.") end
 if op=="accept98" then
  local item=pending98[p]
  if not item or item.n~=n or item.owner.Name~=id or item.limit<=os.clock() then return reply(p,"Invitation no longer available.") end
  local ch=p.Character
  if not ready(p,ch) then return reply(p,"Stand up and return your cart first.") end
  local s=lots[n]
  local cf=s.cf*F(0,3.8,s.halfDepth+(n==2 and 12 or 6))
  if workspace.StreamingEnabled then pcall(function()p:RequestStreamAroundAsync(cf.Position,4)end)end
  if not ready(p,ch) or resting[p] or active[p] or pending98[p]~=item or item.limit<=os.clock() or item.owner.Parent~=players or not data.Owns1101(data.Home104(item.owner),n) then return reply(p,"Visit unavailable.")end
  drop98(p) clearPath(p)
  access98[n][p]={owner=item.owner,limit=os.clock()+600}
  ch:PivotTo(cf) ch.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
  event:FireClient(p,"close","Open the front door · 10 minutes of access")
  reply(item.owner,p.Name.." accepted your invitation.")
  return
 end
 if not data.Owns1101(data.Home104(p),n) then return reply(p,"A house key is required.") end
 if op=="cancel98" then endAccess98(p,n) return reply(p,"Your invitations and door passes were cancelled.") end
 if type(id)~="number" or id==p.UserId then return end
 local target
 for _,other in ipairs(players:GetPlayers())do if other.UserId==id then target=other break end end
 if not target or active[target] or invites[target] or pending98[target] then return reply(p,"Player unavailable or already invited.") end
 if (cooldown[p] or 0)>os.clock() then return reply(p,"Please wait a few seconds.") end
 cooldown[p]=os.clock()+4
 local item={owner=p,n=n,limit=os.clock()+60}
 pending98[target]=item
 target:SetAttribute("HouseInvite98",n)
 target:SetAttribute("Inviter98",p.Name)
 reply(target,p.Name.." invited you to "..names[n].." · Houses")
 reply(p,"Invitation sent to "..target.Name)
 task.delay(60,function()if pending98[target]==item then drop98(target) end end)
end

local function handle(p,op,n,quote)
 if op=="wake98" then stand98(p,true) return end
 if resting[p] and op~="exit" then return reply(p,"Get up first.") end
 if op=="invite98" or op=="cancel98" or op=="accept98" or op=="decline98" then return social98(p,op,n,quote) end
 if op=="exit" then leave(p,true) return end
 if op=="door" and (n==1 or n==2) then return end
 local entering=op=="door"
 if entering then
  if type(n)~="number" or not paths[n] or active[p] then return end
  if not near(p,n) then
   local ch=p.Character
   local r=ch and ch:FindFirstChild("HumanoidRootPart")
   if not r or (r.Position-paths[n].pos).Magnitude>=12 then return end
   clearPath(p)
   tickets[p]={ch=ch,n=n,op="enter",arg=n,untilTime=os.clock()+15}
  end
  local t=tickets[p]
  op=t.op n=t.arg
 end
 local home=active[p]
 if op=="decline" then
  local a=invites[p]
  if a then cancel(a) reply(a.owner,"Invitation declined.") end
  return
 end
 if home and not home.host and not home.tour and home.n>0 and not home.loading then
  if op=="lock" then
   home.locked=not home.locked
   if home.locked then cancel(home) end
   p:SetAttribute("Locked109",home.locked)
   return reply(p,home.locked and "Invitations disabled." or "Invite one player below.")
  elseif op=="remove" then
   cancel(home)
   if home.guest then leave(home.guest,true) end
   return reply(p,"Guest access cleared.")
  elseif op=="invite" then
   if home.locked or home.guest or home.pending or type(n)~="number" then return reply(p,"Check guest access.") end
   local target
   for _,q in ipairs(players:GetPlayers()) do if q.UserId==n then target=q end end
   if not target or pending98[target] or active[target] or invites[target] or target==p then return reply(p,"Player unavailable.") end
   if (cooldown[p] or 0)>os.clock() then return reply(p,"Wait before inviting again.") end
   cooldown[p]=os.clock()+10
   home.pending=target invites[target]=home
   target:SetAttribute("Invite109",p.Name)
   reply(target,"Home invite from "..p.Name.." · Phone > Houses")
   local expiry109={} home.expires=expiry109
   task.delay(60,function()
    if invites[target]==home and home.expires==expiry109 then cancel(home) end
   end)
   return reply(p,"Invite sent for 60 seconds.")
  end
 end
 local level=sync(p)
 if not level then return reply(p,"Profile unavailable. Try again shortly.") end
 if op=="sync" then return reply(p) end
 local host=invites[p]
 if op=="visit" then
  if not host or host.owner.Name~=n or host.locked or host.guest or active[host.owner]~=host then return reply(p,"Invitation expired.") end
  n=host.n
 else host=nil end
 if active[p] or type(n)~="number" or not names[n] then return end
 if op=="buy" then
  local ok,msg=data.BuyHome104(p,n,quote)
  sync(p) return reply(p,msg)
 end
 if n==1 or n==2 then return exteriorVisit(p,op,n,level) end
 local tour=false
 if op~="enter" and not tour and not host then return end
 local ch=p.Character
 if not ready(p,ch) then return reply(p,"Finish work, return carts and stand on foot first.") end
 if host or tour then -- Invitation or temporary viewing
 elseif n==3 then
  local id=tonumber(phone:GetAttribute("VIPPassId")) or 0
  if id<=0 then return reply(p,"VIP pass is not configured yet.") end
  local ok,owns=pcall(function()return market:UserOwnsGamePassAsync(p.UserId,id)end)
  if not ok or not owns then return reply(p,"VIP ownership could not be confirmed.") end
 elseif n==0 then
  if (data.StockStats(p) or 0)<1 then return reply(p,"Complete one market or café shift first.") end
  if vacant()<=0 then return reply(p,"Both studios are occupied. Try again later.") end
 else return reply(p,"Invalid residence.") end
 if not ready(p,ch) or active[p] then return end
 local destination=paths[n]
 if not destination then return reply(p,"Entrance not found. Check the exterior model.") end
 if not entering then
  if workspace.StreamingEnabled then pcall(function()p:RequestStreamAroundAsync(destination.pos,4)end) end
  if not ready(p,ch) or active[p] or (host and invites[p]~=host) then return reply(p,"Travel cancelled.") end
  local t={ch=ch,n=n,op=op,arg=host and host.owner.Name or n,untilTime=os.clock()+120}
  tickets[p]=t p:SetAttribute("Path1091",n)
  ch:PivotTo(destination.arrive)
  ch.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
  ch.HumanoidRootPart.AssemblyAngularVelocity=Vector3.zero
  event:FireClient(p,"close",names[n].." · Use the front door")
  task.delay(120,function() if tickets[p]==t then clearPath(p) end end)
  return
 end
 if not near(p,n) or tickets[p].op~=op then return reply(p,"Walk closer to the front door.") end
 clearPath(p)

 if invites[p] then cancel(invites[p]) end
 local id=1
 while slots[id] do id=id+1 end
 local origin=Vector3.new(4000+((id-1)%12)*256,220,math.floor((id-1)/12)*256)
 local s={char=ch,back=destination.out,id=id,n=n,origin=origin,model=Instance.new("Model"),loading=true}
 s.owner=p s.tour=tour
 if host then
  s.host=host s.owner=host.owner s.origin=host.origin origin=s.origin
  s.model:Destroy() s.model=nil
  host.guest=p active[p]=s
  host.owner:SetAttribute("Guest109",p.Name)
 else
 s.model.Name="Residence104_"..p.UserId
 s.model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 active[p]=s slots[id]=s vacant()
 build(s)
 end
 if workspace.StreamingEnabled then pcall(function()p:RequestStreamAroundAsync(origin,5)end) end
 if active[p]~=s then return end
 if not ready(p,ch) then leave(p,false) return end
 ch:PivotTo(CFrame.new(origin+Vector3.new(host and 3 or (n>=2 and -4 or 0),3.6,(host or s).halfDepth-5)))
 ch.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
 if s.arrival then s.arrival() end
 s.loading=false
 p:SetAttribute("Mode109",host and "Guest" or (tour and "Tour" or (n==0 and "Studio" or "Resident")))
 if not host and not tour and n>0 then s.locked=true p:SetAttribute("Locked109",true) end
 if tour then task.delay(60,function() if active[p]==s then leave(p,true) reply(p,"Tour finished.") end end) end
 countVisit(p,n) p:SetAttribute("Inside104",names[n])
 event:FireClient(p,"close",tour and "60 second tour · No charge" or "Welcome to "..names[n])
end
event.OnServerEvent:Connect(function(p,op,n,quote)
 local now=os.clock()
 if op=="wake98" then stand98(p,true) return end
 if busy[p] then return end
 if now-(last[p] or -10)<((op=="exit" or op=="door") and .12 or .55) then return end
 busy[p]=true last[p]=now
 local ok,err=pcall(handle,p,op,n,quote)
 busy[p]=nil
 if not ok then
  warn("[Homes]",err)
  if active[p] and active[p].loading then leave(p,false) end
  reply(p,"Could not finish. Check your keys.")
 end
end)
local function join(p)
 p.CharacterRemoving:Connect(function(ch) stand98(p,false) clearPath(p) if active[p] and active[p].char==ch then leave(p,false) end end)
 task.spawn(function()
  while p.Parent==players and sync(p)==nil do task.wait(1) end
 end)
end
players.PlayerAdded:Connect(join)
players.PlayerRemoving:Connect(function(p) tickets[p]=nil if invites[p] then cancel(invites[p]) end cooldown[p]=nil leave(p,false) last[p]=nil busy[p]=nil end)
for _,p in ipairs(players:GetPlayers()) do join(p) end
vacant()
local doors={B2=3,G2=0}
for _,site in ipairs(district and district:GetChildren() or {}) do
 local id=doors[site.Name:match("^(%w+) ")]
 local pos=site:GetAttribute("DoorPoint")
 if id and pos then
  local marker=Instance.new("Part")
  marker.Name="Homes109" marker.Anchored=true marker.Transparency=1
  marker.CanCollide=false marker.CanTouch=false marker.CanQuery=false
  marker.Size=Vector3.new(.3,.3,.3) marker.Position=pos marker.Parent=site
  local door=Instance.new("ProximityPrompt")
  door.ActionText="Front door" door.ObjectText=names[id] door.RequiresLineOfSight=false
  door.MaxActivationDistance=10 door.Parent=marker
  door.Triggered:Connect(function(p)
   local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if r and (r.Position-pos).Magnitude<=13 then event:FireClient(p,"show",nil,id) end
  end)
 end
end
local safe={}
players.PlayerRemoving:Connect(function(p)safe[p]=nil end)
while task.wait(.18) do
 for _,p in ipairs(players:GetPlayers()) do
  local ch=p.Character
  local root=ch and ch:FindFirstChild("HumanoidRootPart")
  local h=ch and ch:FindFirstChildOfClass("Humanoid")
  track97(p,root)
  local s=active[p]
  if s and (not root or not h or h.Health<=0 or ch~=s.char) then leave(p,false)
  elseif s and not s.loading then
   local v=root.Position-s.origin
   if math.abs(v.X)>(s.host or s).halfWidth+2 or math.abs(v.Z)>(s.host or s).halfDepth+2 or v.Y< -3 or v.Y>14 then leave(p,true) end
  elseif root and h and h.Health>0 and not s then
   local a=root.Position
   if a.X<3800 then safe[p]=ch:GetPivot()
   elseif a.X<7000 and a.Y>190 and a.Y<255 and a.Z> -100 then
    if safe[p] then ch:PivotTo(safe[p]) end
   end
  end
 end
end
