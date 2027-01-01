local players=game:GetService("Players")
local me=players.LocalPlayer
local gui=me:WaitForChild("PlayerGui")
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local tween=game:GetService("TweenService")
local event=game:GetService("ReplicatedStorage"):WaitForChild("TownEmotes86")
local actions={"Backflip","SpinKick","Boxing","PowerUp","Hero","Dab","Robot","Shuffle"}
local names={"Wave","Cheer","Point","Shrug","Bow","Laugh","Groove","Flex"}
local times={Wave=2.6,Cheer=3.4,Point=2.8,Shrug=2.5,Bow=2.5,Laugh=3.2,Groove=12,Flex=4,Backflip=2.05,SpinKick=2.1,Boxing=5.7,PowerUp=3.6,Hero=2.95,Dab=2.74,Robot=8,Shuffle=9}
local function active()
 local ch=me.Character
 return ch and ch:GetAttribute("TownGesture")
end
local sin,cos,rad=math.sin,math.cos,math.rad
local function rot(x,y,z)
 return CFrame.Angles(rad(x or 0),rad(y or 0),rad(z or 0))
end
local function pose(key,t,r6)
 local p={}
 local s=sin(t*6)
 local function arms(rx,rz,lx,lz,re,le)
  p.RightShoulder=rot(rx,0,rz)
  p.LeftShoulder=rot(lx,0,lz)
  p.RightElbow=rot(re)
  p.LeftElbow=rot(le)
 end
 local function smooth(u)
  u=math.clamp(u,0,1)
  return u*u*(3-2*u)
 end
 local function bumpAt(v,peak,width)
  return smooth(1-math.abs(v-peak)/width)
 end
 local function bump(peak,width) return bumpAt(t,peak,width) end
 local function root(x,y,z,rx,ry,rz)
  p.RootJoint=CFrame.new(x,y,z)*rot(rx,ry,rz)
 end
 local function legs(right,left,rk,lk)
  p.RightHip=rot(right) p.LeftHip=rot(left)
  p.RightKnee=rot(-rk) p.LeftKnee=rot(-lk)
 end
 if key=="Wave" then
  arms(10,138+sin(t*10)*19,0,-5,18,0)
  p.RightWrist=rot(0,0,22*sin(t*10))
  p.Neck=rot(2,-8,-7)
 elseif key=="Cheer" then
  arms(12,132+19*s,12,-132-19*s,18,18)
  p.Neck=rot(12+4*s) p.Waist=rot(3*s,0,6*cos(t*6))
 elseif key=="Point" then
  arms(91+3*sin(t*3),3,0,-8,0,4)
  p.Waist=rot(0,14) p.Neck=rot(-3,-14)
 elseif key=="Shrug" then
  arms(r6 and 40 or 10,r6 and 74 or 47,r6 and 40 or 10,r6 and -74 or -47,84,84)
  p.Neck=rot(-5,12*sin(t*3),11)
  p.RightWrist=rot(-22,0,20) p.LeftWrist=rot(-22,0,-20)
 elseif key=="Bow" then
  local u=math.min(1,t/.76,(times.Bow-t)/.76)
  local a=u*u*(3-2*u)
  p.Waist=rot(-36*a) p.Neck=rot(-17*a)
  arms(12*a,4,12*a,-4)
 elseif key=="Laugh" then
  arms(r6 and 63 or 24,-14,25,15,108,64)
  p.Neck=rot(13+8*sin(t*14),-6,6)
  p.Waist=rot(-9+5*sin(t*14),0,5*s)
 elseif key=="Groove" then
  local b=sin(t*5.2)
  arms(44+38*b,48+23*b,44-38*b,-48+23*b,60-36*b,60+36*b)
  p.Waist=rot(-6,19*b,10*b) p.Neck=rot(6*cos(t*10.4),-13*b,-7*b)
  p.RightHip=rot(7*math.max(b,0),0,3*b)
  p.LeftHip=rot(7*math.max(-b,0),0,3*b)
 elseif key=="Flex" then
  arms(0,r6 and 113 or 86,0,r6 and -113 or -86,103+6*s,103+6*s)
  p.RightShoulder=p.RightShoulder*rot(0,74)
  p.LeftShoulder=p.LeftShoulder*rot(0,-74)
  p.Neck=rot(9,18*sin(t*2.1))
 elseif key=="Backflip" then
  local u=math.clamp((t-.42)/.99,0,1)
  local tuck=math.sin(math.pi*u)^2
  local prep=bump(.29,.25)+bump(1.53,.21)
  local up=4*u*(1-u)
  root(0,2.45*up-.27*prep,0,360*smooth(u)-12*prep,0,0)
  arms(120*up-46*prep-68*tuck,13,120*up-46*prep-68*tuck,-13,58*tuck,58*tuck)
  legs(98*tuck+29*prep,98*tuck+29*prep,112*tuck+48*prep,112*tuck+48*prep)
  p.Neck=rot(-24*tuck)
 elseif key=="SpinKick" then
  local u=smooth((t-.36)/1.18)
  local hit=bump(1.01,.43)
  local wind=bump(.36,.34)
  root(0,.28*hit,0,0,360*u-24*wind,14*hit)
  legs(100*hit+36*wind,0,65*bump(.72,.24),0)
  p.RightHip=p.RightHip*rot(0,-18*hit,0)
  arms(42,-14,18,-30-48*hit,65,16)
  p.Neck=rot(0,-20*hit)
 elseif key=="Boxing" then
  local cycle=t%1.86
  local jab=bumpAt(cycle,.39,.24)+bumpAt(cycle,1.04,.23)
  local cross=bumpAt(cycle,.72,.23)+bumpAt(cycle,1.48,.28)
  local bob=.5+.5*sin(t*10)
  root(0,-.11*bob,0,-4,23*(cross-jab),4*s)
  local guard=r6 and 64 or 29
  arms(guard+(90-guard)*cross,-10+10*cross,guard+(90-guard)*jab,10-10*jab,109*(1-cross),109*(1-jab))
  p.Neck=rot(-5,-18*(cross-jab))
  legs(14,8,24*bob,15*bob)
 elseif key=="PowerUp" then
  local burst=smooth((t-1.48)/.39)
  local shake=sin(38*t)*3
  local charge=1-burst
  root(0,-.32*charge+.06*s*burst,0,-14*charge+5*burst,0,0)
  arms(45*charge,17+27*burst+shake,45*charge,-17-27*burst-shake,100*charge+17,100*charge+17)
  legs(26*charge,26*charge,51*charge,51*charge)
  p.Neck=rot(-17*charge+17*burst)
 elseif key=="Hero" then
  local jump=bump(.57,.44)
  local land=smooth((t-.73)/.31)*(1-smooth((t-2.03)/.61))
  root(0,1.8*jump-(r6 and .42 or .81)*land,0,-29*land,10*land,0)
  arms(160*jump+26*land,9,-49*land,-30,9,30)
  legs(58*jump+82*land,18*jump-9*land,80*jump+95*land,27*jump+72*land)
  p.Neck=rot(22*land)
 elseif key=="Dab" then
  local side=1-2*smooth((t-1.09)/.35)
  local hit=math.abs(side)
  local up=side>0
  root(0,-.08*hit,0,0,7*side,-16*side)
  arms(up and 4 or 85,up and 112 or -33,up and 85 or 4,up and 33 or -112,up and 0 or 50,up and 50 or 0)
  p.Neck=rot(-27,22*side,12*side)
 elseif key=="Robot" then
  local beat=t*2.55
  local phase=math.floor(beat)+smooth((beat%1-.66)/.34)
  local v=sin(phase*math.pi/2)
  local w=cos(phase*math.pi/2)
  root(.12*w,0,0,19*v,6*w)
  arms(40+39*v,23,40-39*v,-23,72+18*w,72-18*w)
  p.RightWrist=rot(-42*w) p.LeftWrist=rot(42*w)
  p.Neck=rot(8*v,-36*v,12*w)
 elseif key=="Shuffle" then
  local step=sin(t*8.5)
  local a,b=math.max(0,step),math.max(0,-step)
  root(.24*step,.12*math.abs(step),0,-6,14*step,-6*step)
  legs(36*a-13*b,36*b-13*a,52*a,52*b)
  arms(22-32*step,23,22+32*step,-23,43,43)
  p.Neck=rot(5,-14*step)
 end
 if r6 and p.Waist then
  p.RootJoint=CFrame.new():Lerp(p.Waist,.57)
 end
 return p
end
local tracked={}
local previous={}
local function reset()
 for joint,value in pairs(previous) do
  if joint.Parent then joint.Transform=value end
  previous[joint]=nil
 end
end
local function joints(ch)
 local list={}
 for _,j in ipairs(ch:GetDescendants()) do
  local basis
  if j:IsA("Motor6D") then basis=j.C0
  elseif j.ClassName=="AnimationConstraint" and j.Attachment0 then basis=j.Attachment0.CFrame end
  if basis then
   local name=j.Name:gsub("%s","")
   if name=="Root" then name="RootJoint" end
   list[name]={j,basis.Rotation,basis.Rotation:Inverse()}
  end
 end
 return list
end
local function watch(ch)
 local function update()
  local raw=ch:GetAttribute("TownGesture") or ""
  local key,start=raw:match("^(%a+)|([%d%.]+)$")
  start=tonumber(start)
  if key and times[key] and start then
   tracked[ch]={key=key,start=start,refresh=0}
  elseif tracked[ch] then tracked[ch].stop=workspace:GetServerTimeNow() end
 end
 ch:GetAttributeChangedSignal("TownGesture"):Connect(update)
 update()
end
local function bind(p)
 p.CharacterAdded:Connect(watch)
 p.CharacterRemoving:Connect(function(ch) tracked[ch]=nil end)
 if p.Character then watch(p.Character) end
end
players.PlayerAdded:Connect(bind)
for _,p in ipairs(players:GetPlayers()) do bind(p) end
run.PreAnimation:Connect(reset)
run.PreSimulation:Connect(function()
 if not next(tracked) then return end
 local now=workspace:GetServerTimeNow()
 for ch,a in pairs(tracked) do
  local t=math.max(0,now-a.start)
  local left=math.min(times[a.key]-t,a.stop and a.stop+.15-now or math.huge)
  if left<=0 or not ch.Parent then tracked[ch]=nil
  else
   if now>=a.refresh then a.list=joints(ch) a.refresh=now+.75 end
   local blend=math.min(1,t/.2,left/.18)
   blend=blend*blend*(3-2*blend)
   local h=ch:FindFirstChildOfClass("Humanoid")
   local moves=pose(a.key,t,h and h.RigType==Enum.HumanoidRigType.R6)
   for k,target in pairs(moves) do
    local data=a.list[k]
    if data and data[1].Parent then
     local joint=data[1]
     local original=joint.Transform
     previous[joint]=original
     joint.Transform=original:Lerp(data[3]*target*data[2],blend)
    end
   end
  end
 end
end)
local ink=Color3.fromRGB(26,39,66)
local gold=Color3.fromRGB(255,174,67)
local paper=Color3.fromRGB(255,251,242)
local mint=Color3.fromRGB(37,125,98)
local off=UDim2.fromOffset
local mid=Vector2.new(.5,.5)
local function ui(kind,parent,name,props)
 local o=Instance.new(kind)
 o.Name=name
 for k,v in pairs(props) do o[k]=v end
 o.Parent=parent
 return o
end
local function round(o,r)
 ui("UICorner",o,"Curve",{CornerRadius=UDim.new(0,r)})
 return o
end
local function block(parent,x,y,w,h,color,r)
 return round(ui("Frame",parent,"Art",{Size=off(w,h),Position=off(x,y),AnchorPoint=mid,BorderSizePixel=0,BackgroundColor3=color}),r or 50)
end
local function label(parent,text,x,y,w,h,size,color)
 return ui("TextLabel",parent,"Label",{Text=text,TextSize=size,TextColor3=color,Font=Enum.Font.GothamBold,
  Size=off(w,h),Position=off(x,y),AnchorPoint=mid,BackgroundTransparency=1})
end
local function button(parent,name,x,y,w,h,c,r)
 return round(ui("TextButton",parent,name,{Text="",BackgroundColor3=c,Size=off(w,h),AnchorPoint=mid,
  Position=off(x,y),BorderSizePixel=0,AutoButtonColor=false}),r)
end
local screen=ui("ScreenGui",gui,"TownEmotes",{ResetOnSpawn=false,DisplayOrder=18,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local safe=ui("Frame",screen,"Safe",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local dock=button(safe,"Emotes",0,0,96,44,gold,15)
local face=block(dock,20,22,24,24,ink)
for _,x in ipairs({8,16}) do block(face,x,9,3,4,paper) end
block(face,12,15,12,6,paper)
block(face,12,13,14,4,ink)
local caption=label(dock,"Emotes",62,22,62,36,14,ink)
local shade=ui("TextButton",safe,"Backdrop",{Text="",AutoButtonColor=false,Size=UDim2.fromScale(1,1),
 BackgroundColor3=ink,BackgroundTransparency=.46,BorderSizePixel=0,Visible=false,ZIndex=4})
local wheel=block(shade,0,0,378,378,ink,200)
wheel.Position=UDim2.fromScale(.5,.5)
wheel.BackgroundTransparency=.12
local scale=ui("UIScale",wheel,"Fit",{Scale=1})
local ring=block(wheel,189,189,271,271,ink,180)
ring.BackgroundTransparency=1
ui("UIStroke",ring,"Orbit",{Color=paper,Transparency=.62,Thickness=2})
local page=2
local pages={names,actions}
local titles={"SOCIAL","ACTION"}
local hub=button(wheel,"Centre",189,176,134,68,gold,24)
local hubText=label(hub,"ACTION",67,24,130,25,19,ink)
local hint=label(hub,"Social  >",67,47,130,19,13,ink)
local dismiss=button(wheel,"Dismiss",189,235,94,40,mint,17)
label(dismiss,"Close",47,20,90,24,15,paper)
local function line(p,x,y,u,v,c,d)
 local a=block(p,(x+u)/2,(y+v)/2,math.sqrt((u-x)^2+(v-y)^2)+2,d or 4,c)
 a.Rotation=math.deg(math.atan2(v-y,u-x))
end
-- Elbows and hands for eight original gesture icons
local icons={
 {30,27,29,35,54,18,51,7},
 {29,17,25,8,55,17,59,8},
 {30,26,30,34,56,20,66,19},
 {28,26,22,19,56,26,62,19},
 {29,28,29,36,49,28,51,36},
 {30,28,42,31,55,24,47,15},
 {26,20,24,30,53,15,60,19},
 {26,20,27,11,58,20,57,11},
 {31,12,36,6,53,12,48,6},
 {28,23,18,18,54,24,64,27},
 {30,25,33,14,54,19,64,17},
 {27,27,25,17,57,27,59,17},
 {34,30,29,42,53,18,61,13},
 {26,14,16,8,51,20,37,12},
 {30,19,30,31,54,19,54,7},
 {28,21,25,30,54,25,58,17}
}
local function icon(b,i)
 local a=icons[i]
 local hip=(i==7 or i==16) and 37 or 42
 local neck=i==5 and 35 or 42
 local hx=i==5 and 29 or i==6 and 44 or 42
 block(b,hx,i==5 and 14 or 11,11,11,ink)
 line(b,neck,19,hip,32,ink,7)
 line(b,hip,32,hip-8,43,ink)
 line(b,hip,32,i==10 and 67 or hip+8,i==10 and 31 or i==16 and 38 or 43,ink)
 for j=1,5,4 do
  line(b,neck,20,a[j],a[j+1],ink)
  line(b,a[j],a[j+1],a[j+2],a[j+3],ink)
  block(b,a[j+2],a[j+3],6,6,mint)
 end
end
local tiles={}
local function close() shade.Visible=false end
local function choose(k)
 event:FireServer(k)
 close()
end
local function switch(which)
 page=which
 hubText.Text=titles[page]
 hint.Text=(page==1 and "Action" or "Social").."  >"
 for index,tile in ipairs(tiles) do
  tile.Visible=math.ceil(index/8)==page
  tile.BackgroundColor3=paper
 end
end
for group,keys in ipairs(pages) do
 for i,k in ipairs(keys) do
  local a=(i-1)*math.pi/4
  local b=button(wheel,k,189+136*sin(a),189-136*cos(a),84,75,paper,22)
  icon(b,i+8*(group-1))
  label(b,k=="SpinKick" and "Spin kick" or k=="PowerUp" and "Power up" or k,42,59,82,23,14,ink)
  b.MouseEnter:Connect(function() b.BackgroundColor3=gold end)
  b.MouseLeave:Connect(function() b.BackgroundColor3=paper end)
  b.Activated:Connect(function() if b.Visible then choose(k) end end)
  table.insert(tiles,b)
 end
end
switch(page)
local function blocked()
 for _,name in ipairs({"MarketUI","ShiftUI","VehicleUI"}) do
  local s=gui:FindFirstChild(name)
  local box=s and s:FindFirstChild("Safe")
  local layer=box and box:FindFirstChild("Shade")
  if layer and layer.Visible then return true end
 end
 local ch=me.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 return not h or h.Health<=0 or h.Sit or h.SeatPart~=nil or ch:FindFirstChildOfClass("Tool")~=nil
end
local function layout()
 local sz=safe.AbsoluteSize
 local small=sz.Y<340
 dock.Position=small and UDim2.new(1,-162,0,94) or UDim2.new(1,-60,0,147)
 scale.Scale=math.clamp((math.min(sz.X,sz.Y)-8)/378,.25,1.25)
end
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local function toggle()
 if shade.Visible then close() return end
 if blocked() then return end
 layout()
 shade.Visible=true
 local target=scale.Scale
 scale.Scale=target*.9
 tween:Create(scale,TweenInfo.new(.14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=target}):Play()
end

do
 local phoneButton=dock
 local gui10=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
 local event10=Instance.new("BindableEvent")
 event10.Name="Phone10_Emotes"
 local function sync10() event10:SetAttribute("Available",phoneButton.Visible) end
 sync10() phoneButton:GetPropertyChangedSignal("Visible"):Connect(sync10)
 event10.Event:Connect(function()
  if not phoneButton.Visible then return end
  if active() then choose('Stop') else toggle() end
 end)
 event10.Parent=script
 local function fold10()
  if not gui10:GetAttribute("SunrisePhoneReady10") then return end
  local holder=Instance.new("Frame")
  holder.Name="PhoneDock10" holder.Visible=false holder.Size=UDim2.fromScale(1,1)
  holder.Parent=phoneButton.Parent phoneButton.Parent=holder
 end
 if gui10:GetAttribute("SunrisePhoneReady10") then fold10() else gui10:GetAttributeChangedSignal("SunrisePhoneReady10"):Once(fold10) end
end
dock.Activated:Connect(function()
 if active() then choose("Stop") else toggle() end
end)
hub.Activated:Connect(function() switch(3-page) end)
dismiss.Activated:Connect(close)
shade.Activated:Connect(close)
input.InputBegan:Connect(function(key,used)
 if used or input:GetFocusedTextBox() then return end
 if key.KeyCode==Enum.KeyCode.G then
  if active() then choose("Stop") else toggle() end
 elseif shade.Visible and key.KeyCode==Enum.KeyCode.R then switch(3-page)
 elseif shade.Visible and key.KeyCode==Enum.KeyCode.Backspace then close() end
end)
local timer=0
run.Heartbeat:Connect(function(dt)
 timer=timer+dt
 if timer<.09 then return end
 timer=0
 local hidden=blocked()
 if hidden then close() end
 local playing=active()~=nil
 dock.Visible=not hidden and not shade.Visible
 caption.Text=playing and "Stop" or "Emotes"
 dock.BackgroundColor3=playing and paper or gold

end)
local notice=block(safe,0,0,210,39,ink,15)
notice.Position=UDim2.new(.5,0,1,-83)
notice.Visible=false
label(notice,"Stand still to emote",105,19,200,35,15,paper)
local serial=0
event.OnClientEvent:Connect(function()
 serial=serial+1
 local ticket=serial
 notice.Visible=true
 task.delay(1.6,function() if ticket==serial then notice.Visible=false end end)
end)
