-- Sunrise 10.3 | shared visual language
local Lux=(function()
 local c=Color3.fromHex
 local a={night=c("0D1929"),base=c("122338"),tile=c("1A3147"),lineColor=c("45647B"),white=c("F4F8FF"),dim=c("B1C8DA"),ice=c("73E6CE"),gold=c("FFBC65"),rose=c("FFADAB"),red=c("49283A")}
 function a.round(o,r)
  local k=o:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
  k.CornerRadius=UDim.new(0,r) k.Parent=o
 end
 function a.edge(o,col,fade)
  local k=o:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
  k.Color=col k.Transparency=fade or .55 k.Thickness=1 k.ApplyStrokeMode=Enum.ApplyStrokeMode.Border k.Parent=o
  return k
 end
 function a.tint(o,x,y,r)
  local g=o:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
  g.Color=ColorSequence.new(x,y) g.Rotation=r or 42 g.Parent=o
  o.BackgroundTransparency=0 o.BackgroundColor3=Color3.new(1,1,1)
 end
 function a.frame(p,n,x,y,w,h,col,r)
  local o=Instance.new("Frame") o.Name=n o.BorderSizePixel=0 o.Position=UDim2.fromOffset(x,y) o.Size=UDim2.fromOffset(w,h)
  o.BackgroundColor3=col or a.night o.BackgroundTransparency=col and 0 or 1
  if r then a.round(o,r) end
  o.Parent=p return o
 end
 function a.text(p,n,t,x,y,w,h,size,col,align,weight)
  local o=Instance.new("TextLabel") o.Name=n o.Position=UDim2.fromOffset(x,y) o.Size=UDim2.fromOffset(w,h)
  o.BackgroundTransparency=1 o.Font=weight or Enum.Font.GothamBold o.TextColor3=col o.TextScaled=true
  o.TextXAlignment=align or Enum.TextXAlignment.Left o.Text=t
  local fit=Instance.new("UITextSizeConstraint") fit.MinTextSize=8 fit.MaxTextSize=size fit.Parent=o
  o.Parent=p return o
 end
 function a.line(p,x,y,u,v,w,col)
  local dx,dy=u-x,v-y
  local o=a.frame(p,"Stroke",(x+u)/2,(y+v)/2,math.sqrt(dx*dx+dy*dy)+w*.55,w,col,w)
  o.AnchorPoint=Vector2.new(.5,.5) o.Rotation=math.deg(math.atan2(dy,dx)) return o
 end
 function a.cross(b)
  b.Text="" b.BackgroundColor3=a.tile a.round(b,14) a.edge(b,a.dim,.8)
  a.line(b,16,16,28,28,2,a.white) a.line(b,28,16,16,28,2,a.white)
 end
 function a.interact(b)
  local stroke=a.edge(b,a.dim,.79)
  local function show(on)
   stroke.Transparency=on and .06 or .79
   stroke.Color=on and a.ice or a.dim
  end
  b.MouseEnter:Connect(function()show(true)end) b.MouseLeave:Connect(function()show(false)end)
  b.SelectionGained:Connect(function()show(true)end) b.SelectionLost:Connect(function()show(false)end)
 end
 function a.shell(o)
  a.round(o,23) a.tint(o,c("192E45"),c("0B1524"),62) a.edge(o,c("8BAEC7"),.59)
 end
 function a.action(b,primary)
  b.Font=Enum.Font.GothamBold a.round(b,13)
  if primary then a.tint(b,a.ice,c("46CFB8"),12) else b.BackgroundColor3=a.tile end
  a.interact(b)
 end
 return a
end)()

-- StarterPlayer / StarterPlayerScripts / VehicleHUD
local P=game:GetService("Players").LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local UI=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local CAS=game:GetService("ContextActionService")
local Prompts=game:GetService("ProximityPromptService")
local Run=game:GetService("RunService")
local TS=game:GetService("TweenService")
local event=RS:WaitForChild("VehicleEvent")
local T=require(RS:WaitForChild("UITheme"))
local M,C=T.Market,T.Colours
local gui=P:WaitForChild("PlayerGui")
local shop=gui:WaitForChild("MarketUI"):WaitForChild("Safe"):WaitForChild("Shade")
local shift=gui:WaitForChild("ShiftUI"):WaitForChild("Safe"):WaitForChild("Shade")
local cars=workspace:WaitForChild("TownVehicles")
local off=UDim2.fromOffset
local function put(o,x,y,w,h)
	o.Position,o.Size=off(x,y),off(w,h)
	return o
end
local function box(parent,name,x,y,w,h,bg,r)
	local f=Instance.new("Frame")
	f.Name,f.BorderSizePixel=name,0
	if bg then f.BackgroundColor3=bg else f.BackgroundTransparency=1 end
	put(f,x,y,w,h)
	if r then T.Round(f,r) end
	f.Parent=parent
	return f
end
local function label(p,n,s,x,y,w,h,size,color)
	local t=T.Text(p,n,s,size,color)
	t.Font=T.Strong
	return put(t,x,y,w,h)
end
local function button(p,n,text,x,y,w,h,bg,fg,fn)
	local b=T.Button(p,n,text)
	b.BackgroundColor3,b.TextColor3=bg,fg
	b.TextSize=16
	if fn then b.Activated:Connect(fn) end
	return put(b,x,y,w,h)
end
local screen=Instance.new("ScreenGui")
screen.Name,screen.DisplayOrder,screen.ResetOnSpawn="VehicleUI",12,false
screen.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
screen.Parent=gui
local safe=box(screen,"Safe",0,0,0,0)
safe.Size=UDim2.fromScale(1,1)
local shade=box(safe,"Shade",0,0,0,0,M.Ink)
shade.Size=UDim2.fromScale(1,1)
shade.Active,shade.Visible,shade.BackgroundTransparency=true,false,0.35
local card=box(shade,"Garage",0,0,354,258,C.Paper,21)
local scale=Instance.new("UIScale")
scale.Parent=card
local driving=box(safe,"Driving",0,0,0,0)
driving.Visible=false
driving.Size=UDim2.fromScale(1,1)
local notice=label(safe,"Notice","",0,0,292,45,15,C.Paper)
notice.BackgroundTransparency,notice.BackgroundColor3,notice.Visible=0,M.Ink,false
notice.ZIndex=9
T.Round(notice,13)
local messageId=0
local function toast(s)
	messageId=messageId+1
	local id=messageId
	notice.Text,notice.Visible=s,true
	task.delay(2.8,function() if id==messageId then notice.Visible=false end end)
end
local mode,offer,selected,session
local car,drivePrompt,oldTouches,oldPrompts
local held,keys={},{}
local marker=Instance.new("BillboardGui")
marker.Name,marker.AlwaysOnTop,marker.Size="MyRide",true,off(126,32)
marker.StudsOffsetWorldSpace=Vector3.new(0,5.8,0)
marker.Enabled=false
marker.Parent=gui
local tag=box(marker,"Tag",0,0,126,32,M.Ink,11)
local where=label(tag,"Name","MY CAR",3,0,120,32,14,C.Paper)
local function available()
	return not session and not P:GetAttribute("StockTarget") and not shop.Visible and not shift.Visible
end
local function open()
	if available() and not shade.Visible then event:FireServer("Open") end
end
local dock=button(safe,"Cars","Cars",0,0,108,45,M.Accent,M.Ink,open)
do
 local phoneButton=dock
 local gui10=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
 local event10=Instance.new("BindableEvent")
 event10.Name="Phone10_Cars"
 local function sync10() event10:SetAttribute("Available",phoneButton.Visible) end
 sync10() phoneButton:GetPropertyChangedSignal("Visible"):Connect(sync10)
 event10.Event:Connect(function()
  if not phoneButton.Visible then return end
  open()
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

local function sync()
	local show=available() and not shade.Visible
	dock.Visible=show
	dock.Text=P:GetAttribute("CarId") and "My ride" or "Cars"
	marker.Enabled=show and car~=nil
	if drivePrompt then drivePrompt.Enabled=show end
	local lock=session or shade.Visible
	if lock and oldPrompts==nil then oldPrompts=Prompts.Enabled Prompts.Enabled=false end
	if not lock and oldPrompts~=nil then Prompts.Enabled=oldPrompts oldPrompts=nil end
end
local function close()
	mode,offer,selected=nil,nil,nil
	shade.Visible=false
	sync()
end
local function icon(p,taxi)
	local paint=taxi and Color3.fromRGB(255,182,43) or Color3.fromRGB(245,120,26)
	box(p,"Cab",16,11,38,20,paint,8)
	box(p,"Glass",20,14,30,13,M.Ink,5)
	box(p,"Pillar",32,13,4,15,paint)
	box(p,"Body",5,23,62,16,paint,7)
	box(p,"Lamp",59,26,7,5,C.Paper,2)
	if taxi then box(p,"Sign",28,6,14,6,M.Ink,2) end
	for _,x in ipairs({13,46}) do
		box(p,"Tyre",x,32,13,13,M.Ink,7)
		box(p,"Hub",x+4,36,5,5,C.Paper,3)
	end
end
local function choose(kind)
	local id=offer.id
	close()
	event:FireServer("Choose",id,kind)
end
local function draw(view)
 mode=view
 for _,v in ipairs(card:GetChildren())do if v:IsA("GuiObject") then v:Destroy() end end
 local l=Lux
 local t,f=l.text,l.frame
 local center=Enum.TextXAlignment.Center
 local o=offer
 l.shell(card)
 local function carArt(p,taxi)
  local paint=taxi and l.gold or Color3.fromHex("FF7951")
  local trim=taxi and Color3.fromHex("DC8D30") or Color3.fromHex("D94C39")
  for i=0,3 do
   local lane=l.line(p,6+i*13,39,30+i*13,7,6,l.white)
   lane.BackgroundTransparency=.94
  end
  f(p,"Shadow",4,43,79,5,l.night,4)
  local roof=f(p,"Roof",16,11,48,23,paint,9)
  l.tint(roof,l.white,paint,83)
  f(p,"Glass",19,14,42,19,l.night,7)
  f(p,"Pillar",38,13,3,14,paint,2)
  l.line(p,24,22,30,16,2,l.dim).BackgroundTransparency=.48
  local body=f(p,"Body",4,24,76,17,paint,7) l.tint(body,paint,trim,86)
  f(p,"Trim",7,26,67,2,l.white,1).BackgroundTransparency=.47
  f(p,"Lamp",71,29,9,5,l.white,3)
  f(p,"Handle",41,30,6,2,l.night,1)
  if taxi then
   f(p,"Sign",31,5,17,6,l.gold,2)
   for i=0,4 do f(p,"Check",32+4*i,33+i%2*3,4,3,l.night) end
  end
  for _,x in ipairs({14,54})do
   f(p,"Tyre",x,33,15,15,l.night,8)
   f(p,"Rim",x+3,36,9,9,l.dim,5)
   f(p,"Hub",x+6,39,3,3,l.tile,2)
  end
 end
 t(card,"Section","SUNRISE   /   GARAGE",18,7,154,15,10,l.ice)
 t(card,"Title",view=="Menu" and "Choose a ride" or view=="Own" and "My vehicle" or "Confirm ride",17,21,171,30,22,l.white)
 t(card,"Cash",T.Money(o.cash),184,13,106,34,16,l.ice,Enum.TextXAlignment.Right)
 l.cross(button(card,"Close","",301,7,44,44,l.tile,l.white,close))
 if view=="Menu" then
  local function row(k,y)
   local taxi=k=="Taxi"
   local cost=o[k] local allowed=o.cash>=cost
   local b=button(card,k,"",13,y,328,74,l.tile,l.white,function()
    if not allowed then toast("Not enough B$") return end
    selected=k draw("Confirm")
   end)
   l.round(b,16) l.interact(b)
   l.tint(b,taxi and Color3.fromHex("433846") or Color3.fromHex("1B4350"),l.tile,15)
   carArt(f(b,"Art",7,9,84,54),taxi)
   t(b,"Type",taxi and "Town taxi" or "Aster Velo",101,13,117,25,18,l.white)
   t(b,"Detail","Self-drive",101,38,110,20,13,l.dim,nil,Enum.Font.GothamMedium)
   local chip=f(b,"Price",222,16,95,42,allowed and (taxi and l.gold or l.ice) or l.red,13)
   t(chip,"Cost",T.Money(cost),4,0,87,42,16,allowed and l.night or l.rose,center)
  end
  row("Car",60) row("Taxi",142)
  t(card,"Hint","One vehicle at a time  •  Nearest open road",9,220,336,32,12,l.dim,center,Enum.Font.GothamMedium)
 else
  local own=view=="Own" local k=own and o.kind or selected
  carArt(f(card,"Art",135,54,84,53),k=="Taxi")
  local name=k=="Taxi" and "Town taxi" or "Aster Velo"
  if own then
   t(card,"Heading",name,10,107,334,28,21,l.white,center)
   local recall=button(card,"Recall","Recall to nearest road  ·  Free",14,143,326,46,l.ice,l.night,function()choose("Recall")end)
   l.action(recall,true)
   l.action(button(card,"Keep","Keep",14,197,144,47,l.tile,l.white,close),false)
   l.action(button(card,"Store","Store",167,197,173,47,l.rose,l.red,function()choose("Store")end),false)
   return
  end
  t(card,"Heading",own and "Store "..name.."?" or name.."  •  "..T.Money(o[k]),10,107,334,28,21,l.white,center)
  t(card,"Sub",own and "Keep driving at no extra cost." or T.Money(o.cash-o[k]).." remaining",9,136,336,25,16,l.ice,center)
  t(card,"Terms","Each new spawn costs B$. No refunds.",10,162,334,22,13,l.dim,center)
  l.action(button(card,"Back",own and "Keep" or "Back",14,197,144,47,l.tile,l.white,function()if own then close()else draw("Menu")end end),false)
  local ok=button(card,"Confirm",own and "Store" or "Spawn",167,197,173,47,l.ice,l.night,function()choose(own and "Store" or k)end)
  l.action(ok,true)
 end
end

local function updateRide()
	local id=P:GetAttribute("CarId")
	local model=id and cars:FindFirstChild("Ride"..id)
	local root=model and model:FindFirstChild("Chassis")
	if root==car then sync() return end
	if drivePrompt then drivePrompt:Destroy() drivePrompt=nil end
	car=root
	marker.Adornee=root
	if root then
		where.Text="MY "..string.upper(P:GetAttribute("CarKind") or "CAR")
		local q=Instance.new("ProximityPrompt")
		q.Name,q.ActionText,q.ObjectText="EnterRide","Enter",P:GetAttribute("CarKind") or "Car"
		q.MaxActivationDistance,q.HoldDuration,q.RequiresLineOfSight,q.ClickablePrompt=9,0.25,false,true
		q.KeyboardKeyCode=Enum.KeyCode.F
		q.Triggered:Connect(function() if available() then event:FireServer("Enter",id) end end)
		q.Parent=root
		drivePrompt=q
	end
	sync()
end
local function exit()
	if session then event:FireServer("Exit",session) end
end
local Cabin=require(RS:WaitForChild("VeloCabin"))
local rgb=Color3.fromRGB
local ink,ash,amber,white,mint=rgb(14,22,34),rgb(41,57,77),M.Accent,C.Paper,rgb(99,239,192)
local modeIndex,angle,handBrake=1,0,false
local cabin,hiddenCar,lastCam,boom,savedFov
local hidden,extras={},{}
local inputs={}
local honking,hornClock=false,0
local function hide(model)
    for _,d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") then
            if hidden[d]==nil then hidden[d]=d.LocalTransparencyModifier end
            d.LocalTransparencyModifier=1
        elseif d:IsA("SurfaceGui") then
            extras[d]=d.Enabled
            d.Enabled=false
        end
    end
end
local function unhide()
    if cabin then cabin.Frame.Enabled=false end
    for d,value in pairs(hidden) do if d.Parent then d.LocalTransparencyModifier=value end end
    for d,value in pairs(extras) do if d.Parent then d.Enabled=value end end
    hidden,extras,hiddenCar={},{},nil
end
local function camera()
    local cam=workspace.CurrentCamera
    lastCam,boom=nil,nil
    if not cam then return end
    if session and not savedFov then savedFov=cam.FieldOfView end
    local free=not session or (modeIndex==3 and not inputs.Rear)
    cam.CameraType=free and Enum.CameraType.Custom or Enum.CameraType.Scriptable
    if free then
        cam.FieldOfView=savedFov or 70
        local h=P.Character and P.Character:FindFirstChildOfClass("Humanoid")
        if h then cam.CameraSubject=h end
    end
    if not session then savedFov=nil end
end
local openTools,layout=false,nil
local parked,manual=false,false
local function wipe() manual=not manual end
local function wet() return manual or workspace:GetAttribute("Raining")==true end
local function cycle()
    openTools=false
    modeIndex=modeIndex%3+1
    camera()
end
local function motor()
    if session then event:FireServer("Ignition",session) end
end
local function lights()
    if session then event:FireServer("Lights",session) end
end
local function park()
    if session then parked=not parked end
end
local function tile(name,text,col,fg,fn)
    local b=button(driving,name,text,0,0,60,46,col,fg,fn)
    b.Font=T.Strong
    b.TextSize=13
    b.AutoButtonColor=false
    b.BackgroundTransparency=col==ink and 0.29 or 0.09
    local corner=b:FindFirstChild("UICorner")
    if corner then corner.CornerRadius=UDim.new(0.5,0) end
    local stroke=Instance.new("UIStroke")
    stroke.Color=white
    stroke.Transparency=0.73
    stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    stroke.Parent=b
    return b
end
local wipeButton=tile("Wipe","WIPE",ink,white,wipe)
local power=tile("Ignition","START",mint,ink,motor)
local view=tile("View","VIEW",ink,white,cycle)
local light=tile("Lights","LIGHTS",ink,white,lights)
local leave=tile("Exit","EXIT",M.Rose,C.Warning,exit)
local hold=tile("Park","P",ink,white,park)
local more=tile("Options","",ink,white,function()
    openTools=not openTools
    layout()
end)
local folded103=Lux.frame(more,"Controls",0,0,44,44)
for i,x in ipairs({17,27,19}) do
 local y=6+i*8
 Lux.line(folded103,11,y,33,y,2,Lux.ice)
 Lux.frame(folded103,"Knob",x-3,y-3,6,6,Lux.white,3)
end
local expanded103=Lux.frame(more,"Dismiss",0,0,44,44)
Lux.line(expanded103,14,14,30,30,2,Lux.white)
Lux.line(expanded103,14,30,30,14,2,Lux.white)
local pads={}
local function pad(n,text,col,fg,size)
    local b=tile(n,text,col,fg)
    b.TextSize=size or 14
    pads[n]={b,col}
    b.InputBegan:Connect(function(input)
        local kind=input.UserInputType
        if session and (kind==Enum.UserInputType.Touch or kind==Enum.UserInputType.MouseButton1) then
            held[input]=n
        end
    end)
    return b
end
local left=pad("Left","",ink,white)
local right=pad("Right","",ink,white)
for i,b in ipairs({left,right}) do
    for _,sign in ipairs({-1,1}) do
        local l=box(b,"Arrow",0,0,19,5,white,3)
        l.AnchorPoint=Vector2.new(0.5,0.5)
        l.Position=UDim2.new(0.5,0,0.5,sign*5)
        l.Rotation=(i==1 and 1 or -1)*sign*38
    end
end
pad("Go","GO",amber,ink,16)
pad("Stop","BRAKE",ink,rgb(255,159,153),11)
pad("Back","REV",ink,white,13)
pad("Horn","HORN",ink,white,11)
pad("Rear","REAR",ink,white,12)
local cluster=box(driving,"Instruments",0,0,202,68,Lux.night,19)
local dashScale=Instance.new("UIScale")
dashScale.Parent=cluster
Lux.shell(cluster)
Lux.round(cluster,18)
local digits=Lux.text(cluster,"Speed","0",8,3,76,47,40,Lux.white,Enum.TextXAlignment.Right,Enum.Font.GothamBlack)
local unit=Lux.text(cluster,"Unit","KM/H",91,19,48,23,13,Lux.ice)
local gear=Lux.text(cluster,"Gear","N",151,9,39,36,20,Lux.night,Enum.TextXAlignment.Center)
gear.BackgroundColor3=Lux.gold gear.BackgroundTransparency=0 Lux.round(gear,11)
Lux.frame(cluster,"Rule",139,12,1,30,Lux.lineColor)
local dots={}
for i=1,15 do
 local d=box(cluster,"Rev",12+(i-1)*12,53,10,6,ash,3)
 d.Rotation=-12 dots[i]=d
end
local function tools103()
 local l=Lux
 local defs={
  Horn={{5,12,11,12,21,5,21,25,11,18,5,18,5,12},{25,10,28,15,25,20}},
  Rear={{5,8,25,8,28,19,2,19,5,8},{15,20,15,25},{10,25,20,25}},
  Wipe={{3,11,10,7,20,7,27,11,23,22,7,22,3,11},{15,22,23,11}},
  Ignition={{15,3,15,15},{9,7,5,12,5,19,10,25,20,25,25,19,25,12,21,7}},
  Lights={{13,6,21,6,26,10,26,20,21,24,13,24,13,6},{3,9,9,9},{3,15,9,15},{3,21,9,21}},
  View={{4,9,11,9,13,6,19,6,21,9,27,9,27,24,4,24,4,9},{11,16,15,12,19,16,15,20,11,16}},
  Exit={{16,7,5,7,5,24,16,24},{12,15,27,15},{21,9,27,15,21,21}},
  Park={{11,23,11,7,19,7,22,10,22,14,19,17,11,17},{6,6,3,12,3,19,6,24},{25,6,28,12,28,19,25,24}}
 }
 for _,b in ipairs(driving:GetChildren())do
  if b:IsA("TextButton") then
   l.round(b,13)
   if b.Name=="Options" then
    b.BackgroundColor3=l.night
    for _,v in ipairs(b:GetChildren())do if v.Name=="Dot" then v.BackgroundColor3=l.ice end end
   end
   local paths=defs[b.Name]
   if paths then
    local sign=l.frame(b,"Symbol",0,0,30,30)
    sign.AnchorPoint=Vector2.new(.5,0) sign.Position=UDim2.new(.5,0,0,1)
    local stripes={}
    for _,path in ipairs(paths)do
     for i=1,#path-3,2 do stripes[#stripes+1]=l.line(sign,path[i],path[i+1],path[i+2],path[i+3],2,b.TextColor3) end
    end
    local title=l.text(b,"Caption",b.Text,0,0,1,14,10,b.TextColor3,Enum.TextXAlignment.Center)
    title.Size=UDim2.new(1,-2,0,14) title.Position=UDim2.new(0,1,1,-16)
    b.TextTransparency=1
    local function sync103()
     title.Text=b.Text title.TextColor3=b.TextColor3
     for _,v in ipairs(stripes)do v.BackgroundColor3=b.TextColor3 end
    end
    b:GetPropertyChangedSignal("Text"):Connect(sync103)
    b:GetPropertyChangedSignal("TextColor3"):Connect(sync103)
   end
  end
 end
end
tools103()

local status=label(driving,"Status","",0,0,142,28,13,white)
status.BackgroundTransparency=0.06
status.BackgroundColor3=ink
T.Round(status,10)
local shortcuts=label(driving,"Keys","WASD  Drive   Space  Brake   Shift  Handbrake   P  Park   H  Horn   X  Rear   E  Engine   B  Wipe   L  Lights   V  View   F  Exit",0,0,695,25,11,white)
shortcuts.BackgroundTransparency=0.12
shortcuts.BackgroundColor3=ink
T.Round(shortcuts,9)
local function inside() return modeIndex==2 and not inputs.Rear end
layout=function()
    local w,h=safe.AbsoluteSize.X,safe.AbsoluteSize.Y
    local k=math.clamp(math.min((w-18)/354,(h-16)/258),.35,1.18)
    scale.Scale=k
    card.Position=off((w-354*k)/2,(h-258*k)/2)
    dock.Position=off((w-108)/2,h-57)
    notice.Position=off((w-292)/2,session and 59 or 12)
    local touch=UI.TouchEnabled and (not UI.KeyboardEnabled or UI:GetLastInputType()==Enum.UserInputType.Touch)
    local wide=w>=495
    local d=math.clamp(math.floor((w-194)/4),48,68)
    local y=h-d-12
    if touch and w<495 and h>390 and inside() then y=h-math.floor(w*0.30)-d-12 end
    put(more,w-54,8,44,44)
    more.BackgroundTransparency=.05
    more.BackgroundColor3=openTools and Lux.tile or Lux.night
    folded103.Visible=not openTools expanded103.Visible=openTools
    if openTools then status.Visible=false end
    for _,t in pairs(pads) do t[1].Visible=touch end
    put(left,10,y,d,d)
    put(right,d+18,y,d,d)
    put(pads.Stop[1],w-2*d-18,y,d,d)
    put(pads.Go[1],w-d-10,y,d,d)
    put(pads.Back[1],w-d-10,y-52,d,44)
    put(pads.Horn[1],10,y-52,d,44)
    put(pads.Rear[1],d+18,y-52,d,44)
    put(hold,w-2*d-18,y-52,d,44)
    put(view,w-121,8,60,44)
    hold.Visible=touch or openTools
    view.Visible=touch or openTools
    local tools=touch and {leave,light,power,wipeButton} or {leave,view,light,power,wipeButton,hold,pads.Rear[1],pads.Horn[1]}
        local cols=math.max(2,math.min(4,math.floor((w-16)/69)))
    local first=touch and ((w>=422) and 130 or 10) or 62
    if w-first-8<cols*69 then first=10 end
    local y0=first==10 and 60 or 8
    local wh=h<330 and 47 or 53
    for i,b in ipairs(tools) do
     b.Visible=openTools
     put(b,w-first-63-((i-1)%cols)*69,y0+math.floor((i-1)/cols)*(wh+6),63,wh)
    end
    shortcuts.Visible=not touch and openTools and w>725 and h>=420
    shortcuts.Position=off((w-695)/2,h-31)
        local sc=math.clamp(math.min(w/710,h/465),.73,1.16)
    if touch and wide then sc=math.min(sc,(w-4*d-54)/202) end
    dashScale.Scale=sc
    local dy=h-68*sc-(shortcuts.Visible and 42 or 12)
    if touch and not wide then dy=h-d-75-68*sc end
    cluster.Visible=not inside() and not (openTools and w<415 and h<365)
    cluster.Position=off((w-202*sc)/2,dy)
    status.Position=off(10,openTools and (touch and 61 or 110) or 12)
end
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
if UI.TouchEnabled and UI.KeyboardEnabled then UI.LastInputTypeChanged:Connect(layout) end
local function readout(speed,top,running)
    local km=math.floor(math.abs(speed)*1.008+0.5)
    digits.Text=tostring(km)
    gear.Text=handBrake and km<=1 and "P" or speed< -0.5 and "R" or speed>0.5 and "D" or "N"
    local lit=running and math.min(15,1+math.floor(math.abs(speed)/top*14)) or 0
    for i,b in ipairs(dots) do b.BackgroundColor3=i>lit and ash or (i>12 and amber or mint) end
    wipeButton.BackgroundColor3=wet() and Lux.tile or ink wipeButton.TextColor3=wet() and Lux.ice or white
    wipeButton.Text=wet() and "WIPING" or "WIPE"
    wipeButton.TextSize=11
    local on=car and car:GetAttribute("Headlights")
    light.BackgroundColor3=on and M.Lemon or ink
    light.TextColor3=on and ink or white
    power.TextSize=11
    power.Text=running and "ENGINE" or "START"
    power.BackgroundColor3=running and ash or mint
    power.TextColor3=running and white or ink
    hold.Text=handBrake and "P ON" or "P"
    hold.BackgroundColor3=handBrake and C.Warning or ink
    status.Text=inputs.Rear and "REAR VIEW" or not running and (UI.TouchEnabled and "…   /   START" or (UI:GetLastInputType().Name:sub(1,7)=="Gamepad" and "Y   START ENGINE" or "E   START ENGINE")) or handBrake and "PARK BRAKE" or ""
    status.Visible=status.Text~="" and not openTools
    for n,t in pairs(pads) do
        t[1].BackgroundColor3=inputs[n] and (t[2]==ink and ash or mint) or t[2]
    end
end
local function horn(on,refresh)
    if session and (honking~=on or refresh) then
        event:FireServer("Horn",session,on)
        honking=on
        hornClock=0
    end
end
local function refreshKeys()
    table.clear(inputs)
    for _,n in pairs(keys) do inputs[n]=true end
    for _,n in pairs(held) do inputs[n]=true end
    handBrake=parked or inputs.Hand==true
end
local function axis(a,b)
    return (inputs[a] and 1 or 0)-(inputs[b] and 1 or 0)
end
local function resetKeys()
    held,keys={},{}
    refreshKeys()
    horn(false)
    if session then event:FireServer("Drive",session,0,0,true) end
end
UI.InputEnded:Connect(function(i)
    held[i]=nil
    if i.UserInputType==Enum.UserInputType.MouseButton1 then
        for t in pairs(held) do if t.UserInputType==i.UserInputType then held[t]=nil end end
    end
end)
UI.WindowFocusReleased:Connect(resetKeys)
UI.TextBoxFocused:Connect(resetKeys)
Gui.MenuOpened:Connect(resetKeys)
local K=Enum.KeyCode
local map={[K.LeftShift]="Hand",[K.RightShift]="Hand",[K.W]="Go",[K.Up]="Go",[K.S]="Back",[K.Down]="Back",[K.A]="Left",[K.Left]="Left",
    [K.D]="Right",[K.Right]="Right",[K.Space]="Stop",[K.H]="Horn",[K.X]="Rear"}
local target
local previousReading
local function removeTarget()
    previousReading=nil
    if target then target:Destroy() target=nil end
end
local function testTarget()
    if not Run:IsStudio() or not session or not car or not car.Parent then return end
    if target then removeTarget() toast("Test panel removed") return end
    if math.abs(car.AssemblyLinearVelocity:Dot(car.CFrame.LookVector))>1 then toast("Stop before placing the test panel") return end
    target=Instance.new("Part")
    target.Name="VeloSensorTest"
    target.Size=Vector3.new(6,3.2,1)
    target.Anchored=true
    target.CanCollide=false
    target.CanTouch=false
    target.CanQuery=true
    target.Color=rgb(255,138,43)
    target.Transparency=0.12
    target.CFrame=car.CFrame*CFrame.new(0,0,16.46)
    target.Parent=workspace
    print("[Velo 1.0.3] Test panel placed. Expected 2.8 m on clear level road.")
end
local act={[K.B]=wipe,[K.F]=exit,[K.E]=motor,[K.V]=cycle,[K.L]=lights,[K.P]=park}
if Run:IsStudio() then act[K.T]=testTarget end
-- Classic server accepts only -1, 0 and 1.
local padActs102={[K.ButtonY]=motor,[K.ButtonX]=exit,[K.ButtonR1]=cycle,[K.ButtonA]=park,[K.DPadUp]=lights,[K.DPadLeft]=act[K.B]}
local padKeys102={[K.ButtonB]="Stop",[K.ButtonL1]="Horn",[K.DPadDown]="Rear",[K.ButtonL3]="Hand"}
UI.GamepadDisconnected:Connect(function() if session then resetKeys() end end)
local function key(_,state,input)
    local k102=input.KeyCode
    if input.UserInputType.Name:sub(1,7)=="Gamepad" then
        if not session or Gui.MenuIsOpen or UI:GetFocusedTextBox() then keys[k102]=nil return Enum.ContextActionResult.Pass end
        local began=state==Enum.UserInputState.Begin
        local live102=began or state==Enum.UserInputState.Change
        if began and padActs102[k102] then padActs102[k102]() end
        local cmd=padKeys102[k102]
        if k102==K.Thumbstick1 then
            local x=input.Position.X
            cmd=x>.22 and "Right" or x<-.22 and "Left" or nil
        elseif k102==K.ButtonR2 or k102==K.ButtonL2 then
            cmd=(began or input.Position.Z>.14) and (k102==K.ButtonR2 and "Go" or "Back") or nil
        end
        keys[k102]=live102 and cmd or nil
        return Enum.ContextActionResult.Sink
    end
    local code=input.KeyCode
    if UI:GetFocusedTextBox() then keys[code]=nil return Enum.ContextActionResult.Pass end
    local down=state==Enum.UserInputState.Begin
    if code==K.T and not Run:IsStudio() then return Enum.ContextActionResult.Pass end
    if down and act[code] then act[code]() end
    keys[code]=down and map[code] or nil
    return Enum.ContextActionResult.Sink
end
local muted={}
local sensor=label(driving,"Parking","",0,0,158,32,14,white)
sensor.BackgroundColor3=ink
sensor.BackgroundTransparency=0.04
sensor.Visible=false
sensor.ZIndex=8
sensor.AnchorPoint=Vector2.new(0.5,0)
T.Round(sensor,14)
local beep=Instance.new("Sound")
beep.Name="ParkTone"
beep.SoundId="rbxassetid://12221990"
beep.Volume=0.46
beep.PlaybackSpeed=1.35
beep.Parent=screen
local sample,interval,linger=0,0,0
local scan=RaycastParams.new()
scan.FilterType=Enum.RaycastFilterType.Exclude
scan.RespectCanCollide=false
scan.IgnoreWater=true
local near=OverlapParams.new()
near.FilterType=Enum.RaycastFilterType.Exclude
near.RespectCanCollide=false
local function clearSensor()
    previousReading=nil
    sensor.Visible=false
    sample,interval,linger=0,0,0
    if beep.IsPlaying then beep:Stop() end
end
local function distanceBehind()
    local cf=car.CFrame
    local skip={car.Parent,P.Character}
    scan.FilterDescendantsInstances=skip
    near.FilterDescendantsInstances=skip
    -- The rear tip is at local +5.96. Cover existing overlaps before sweeping.
    local rear=cf*CFrame.new(0,-0.24,5.96)
    local touching=workspace:GetPartBoundsInBox(rear,Vector3.new(6.96,2.26,1.5),near)
    for _,p in ipairs(touching) do
        if p.CanCollide or p.Transparency<0.98 or p.Name=="HumanoidRootPart" then return 0 end
    end
    local best=math.huge
    for _,band in ipairs({{-0.72,1.04},{0.52,1.43}}) do
        local start=rear*CFrame.new(0,band[1],-0.60)
        local size=Vector3.new(6.96,band[2],0.2)
        local direction=-cf.LookVector*18.5
        for attempt=1,4 do
            local hit=workspace:Blockcast(start,size,direction,scan)
            if not hit then break end
            local obj=hit.Instance
            if obj:IsA("BasePart") and not obj.CanCollide and obj.Transparency>=0.98 and obj.Name~="HumanoidRootPart" then
                table.insert(skip,obj)
                scan.FilterDescendantsInstances=skip
            else
                if hit.Normal:Dot(cf.UpVector)<0.79 then
                    best=math.min(best,math.max(0,hit.Distance-0.50))
                end
                break
            end
        end
    end
    return best
end
local function reverseScan(dt,speed)
    local showDistance=target~=nil or inputs.Rear==true
    if not showDistance and sensor.Visible then sensor.Visible=false end
    if showDistance or speed< -0.12 or (inputs.Back and speed<0.5 and car:GetAttribute("Running")) then
        linger=0.55
    elseif speed>0.35 or inputs.Go or linger<=dt then
        if sensor.Visible or linger>0 or beep.IsPlaying then clearSensor() end
        return
    else
        linger=linger-dt
    end
    sample=sample-dt
    interval=interval-dt
    if sample>0 then return end
    sample=0.07
    local ok,dist=pcall(distanceBehind)
    if not ok then
        if previousReading~="fault" then warn("[Velo 1.0.3] Sensor error",dist) end
        previousReading="fault"
        sensor.Visible=showDistance
        sensor.Text="SENSOR ERROR"
        sensor.TextColor3=amber
        sensor.Position=UDim2.new(0.5,0,0,10)
        return
    end
    local reading=dist>18 and "clear" or dist<=1.5 and "stop" or "obstacle"
    if Run:IsStudio() and reading~=previousReading then
        print("[Velo 1.0.3] Rear",reading,dist<=18 and string.format("%.2f m",dist*0.28) or "> 5 m","audio loaded",beep.IsLoaded)
    end
    previousReading=reading
    sensor.Visible=showDistance
    sensor.Position=UDim2.new(0.5,0,0,openTools and 111 or (safe.AbsoluteSize.X<470 and 59 or 8))
    sensor.TextColor3=dist<=3 and rgb(255,123,121) or dist<8 and amber or mint
    if dist>18 then
        sensor.Visible=false
        sensor.Text=""
        sensor:SetAttribute("Urgent",false)
        if beep.IsPlaying then beep:Stop() end
        interval=0
        return
    end
    sensor.Text=dist<=1.5 and "STOP" or string.format("REAR   %.1f m",dist*0.28)
    local period=math.clamp(dist*0.043,0.15,0.76)
    interval=math.min(interval,period)
    if interval<=0 or (dist<=1.5 and sensor:GetAttribute("Urgent")~=true) then
        beep:Stop()
        beep:Play()
        interval=period
    end
    sensor:SetAttribute("Urgent",dist<=1.5)
end
local keyHelp102=shortcuts.Text
local function padHelp102()
 shortcuts.Text=UI:GetLastInputType().Name:sub(1,7)=="Gamepad" and "RT / LT  Drive   LS  Steer   B  Brake   A  Park   Y  Engine   RB  View   LB  Horn   X  Exit" or keyHelp102
end
UI.LastInputTypeChanged:Connect(padHelp102) padHelp102()
local function drive()
    removeTarget()
    clearSensor()
    local id=P:GetAttribute("DrivingId")
    if session==id then return end
    resetKeys()
    unhide()
    if cabin then cabin.Frame:Destroy() cabin=nil end
    openTools=false
    parked,manual=false,false
    session=id
    angle,handBrake,modeIndex=0,false,1
    driving.Visible=id~=nil
    if id then
        if Run:IsStudio() then print("[Velo 1.0.3] Driver ready. T = test panel, X = rear scan") end
        for _,n in ipairs({"TownHUD","MarketUI","ShiftUI","ShiftMarker"}) do
            local o=gui:FindFirstChild(n)
            if o then muted[o]=o.Enabled o.Enabled=false end
        end
        oldTouches=Gui.TouchControlsEnabled
        Gui.TouchControlsEnabled=false
        CAS:BindActionAtPriority("TownDrive",key,false,4000,K.Thumbstick1,K.ButtonL2,K.ButtonR2,K.ButtonX,K.ButtonY,K.ButtonA,K.ButtonB,K.ButtonL1,K.ButtonR1,K.ButtonL3,K.DPadDown,K.DPadUp,K.DPadLeft,K.W,K.S,K.A,K.D,K.Up,K.Down,K.Left,K.Right,K.Space,K.F,K.B,K.T,K.LeftShift,K.RightShift,K.E,K.H,K.X,K.V,K.P,K.L)
    else
        for o,enabled in pairs(muted) do if o.Parent then o.Enabled=enabled end end
        muted={}
        CAS:UnbindAction("TownDrive")
        if oldTouches~=nil then Gui.TouchControlsEnabled=oldTouches oldTouches=nil end
    end
    camera()
    close()
    layout()
end
UI.InputBegan:Connect(function(i,processed)
    if not session and not processed and i.KeyCode==K.V then
        if shade.Visible then close() else open() end
    end
end)
event.OnClientEvent:Connect(function(action,id,cash,carPrice,taxiPrice,kind)
	if action=="Notice" then toast(id) return end
	if action~="Menu" or not available() then return end
	offer={id=id,cash=cash,Car=carPrice,Taxi=taxiPrice,kind=kind}
	draw(kind and "Own" or "Menu")
	shade.Visible=true
	sync()
	layout()
	local dest=card.Position
	card.Position=off(dest.X.Offset,dest.Y.Offset+14)
	TS:Create(card,M.Lift,{Position=dest}):Play()
end)
local function changed()
	if not available() and shade.Visible then close() else sync() end
end
shop:GetPropertyChangedSignal("Visible"):Connect(changed)
shift:GetPropertyChangedSignal("Visible"):Connect(changed)
P:GetAttributeChangedSignal("StockTarget"):Connect(changed)
P:GetAttributeChangedSignal("CarId"):Connect(updateRide)
P:GetAttributeChangedSignal("DrivingId"):Connect(drive)
P.CharacterRemoving:Connect(function() unhide() close() resetKeys() end)
local elapsed,poll=0,0
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Exclude
ray.RespectCanCollide=true
local previousView,lastCar
local joints={}
local TOP,REVERSE,ACCEL,BRAKE=68,19,31,75
local spin=0
local function setup(root)
    lastCar=root
    if Run:IsStudio() then print("[Velo 1.0.3] VehicleBuilder",root:GetAttribute("VeloBuild") or "older version") end
    ray.FilterDescendantsInstances={root.Parent,P.Character}
    joints={}
    for _,j in ipairs(root.Parent:GetDescendants()) do
        if j.Name=="WheelWeld" and j:IsA("Weld") then
            table.insert(joints,{j,j.C0})
        end
    end
end
local function wheels(speed,lock,dt)
    spin=(spin-speed*dt/1.09)%(2*math.pi)
    for _,pair in ipairs(joints) do
        local base=pair[2]
        local yaw=base.Z<0 and -angle*lock or 0
        pair[1].C0=CFrame.new(base.Position)*CFrame.Angles(0,yaw,0)*CFrame.Angles(spin,0,0)*base.Rotation
    end
end
local function chase(dt,speed)
    local cam=workspace.CurrentCamera
    if not cam then return end
    local current=inputs.Rear and 4 or modeIndex
    if current~=previousView then
        previousView=current
        unhide()
        
        camera()
        layout()
    end
    if current==3 then return end
    if cam.CameraType~=Enum.CameraType.Scriptable then camera() end
    local cf=car.CFrame
    local f=cf.LookVector
    local flat=Vector3.new(f.X,0,f.Z)
    if flat.Magnitude<0.05 then return end
    local dir=CFrame.lookAt(Vector3.zero,flat)
    if current==2 then
        if not cabin then cabin=Cabin.New(gui,P.Character) end
        if hiddenCar~=car then
            unhide()
            hide(car.Parent)
            if P.Character then hide(P.Character) end
            hiddenCar=car
        end
        cabin.Frame.Enabled=true
        cabin.Draw(dt,angle,inputs.Horn,speed,handBrake,car:GetAttribute("Running"),inputs.Go or inputs.Back,wet())
        local head=cf:PointToWorldSpace(Vector3.new(-1.08,2.31,-0.46))
        local grade=math.asin(math.clamp(f.Y,-0.28,0.28))
        local size=cam.ViewportSize
        local wide=math.clamp((size.X/math.max(1,size.Y)-2.05)/0.38,0,1)
        local target=dir*CFrame.Angles(grade*0.6-0.25-wide*0.085,0,0)
        lastCam=lastCam and lastCam:Lerp(target,1-math.exp(-24*dt)) or target
        cam.CFrame=CFrame.new(head)*lastCam
        cam.Focus=cam.CFrame*CFrame.new(0,0,-20)
        cam.FieldOfView=74-wide*10
        return
    end
    local rear=current==4
    if rear then dir=dir*CFrame.Angles(0,math.pi,0) end
    lastCam=lastCam and lastCam:Lerp(dir,1-math.exp(-11*dt)) or dir
    local anchor=CFrame.new(cf.Position)*lastCam
    local aim=(anchor*CFrame.new(0,1.56,-1.8)).Position
    local endPos=(anchor*CFrame.new(0,7.8,18.5)).Position
    local offset=endPos-aim
    local hit=workspace:Raycast(aim,offset,ray)
    local reach=hit and math.max(1,hit.Distance-0.42) or offset.Magnitude
    boom=boom and math.min(reach,boom+dt*18) or reach
    cam.CFrame=CFrame.lookAt(aim+offset.Unit*boom,aim)
    cam.Focus=CFrame.new(aim)
    cam.FieldOfView=cam.FieldOfView+(65+math.min(1,math.abs(speed)/TOP)*7-cam.FieldOfView)*(1-math.exp(-5*dt))
end
Run.PreSimulation:Connect(function(dt)
    local body=car
    if not session or not body or not body.Parent or body.Anchored then return end
    if lastCar~=body then setup(body) end
    refreshKeys()
    local cf=body.CFrame
    local up=cf.UpVector
    local com=body.AssemblyCenterOfMass
    local quarter=body.AssemblyMass*0.25
    if quarter==math.huge or quarter<=0 then return end
    local spring=quarter*workspace.Gravity/0.8
    local damper=1.64*math.sqrt(spring*quarter)
    local linear,angular=body.AssemblyLinearVelocity,body.AssemblyAngularVelocity
    local speed=linear:Dot(cf.LookVector)
    local gas=body:GetAttribute("Running") and axis("Go","Back") or 0
    local turn=axis("Right","Left")
    dt=math.clamp(dt,0.001,1/20)
    angle=angle+(turn-angle)*(1-math.exp(-(turn==0 and 13 or 7)*dt))
    local lock=math.rad(31-21*math.min(1,math.abs(speed)/TOP))
        -- RidgeAssist941: collect only supporting tyre contacts on Ridge Drive.
    local map941=workspace:FindFirstChild("SunriseRoads92")
    local hill941=map941 and map941:FindFirstChild("Ridge Drive")
    local supported941=0
    local normal941=Vector3.zero
    local contacts=0
    for x=-3,3,6 do
        for z=-3.62,3.62,7.24 do
            local point=cf:PointToWorldSpace(Vector3.new(x,0,z))
            local hit=workspace:Raycast(point,-up*2.66,ray)
            if hit and hit.Normal:Dot(up)>0.42 then
                                if hill941 and hit.Instance.Parent==hill941 and hit.Normal.Y>.90 then
                    normal941=normal941+hit.Normal
                    supported941=supported941+1
                end
                contacts=contacts+1
                local rotational=angular:Cross(point-com)
                local vel=linear+rotational
                local vertical=linear:Dot(up)+rotational:Dot(up)*math.min(0.61,0.013/dt)
                local push=spring*(2.66-hit.Distance)-damper*vertical
                body:ApplyImpulseAtPosition(up*math.clamp(push,0,quarter*workspace.Gravity*3.4)*dt,point)
                local forward=cf.LookVector
                if z<0 then forward=CFrame.fromAxisAngle(up,-angle*lock)*forward end
                local right=forward:Cross(up)
                local rolling=vel:Dot(forward)
                local accel=0
                if handBrake or inputs.Stop or gas*speed<-1 or (gas==0 and math.abs(speed)<0.8) then
                    local max=(handBrake and 94 or BRAKE)*dt
                    accel=-math.clamp(rolling*math.min(0.85,dt*32),-max,max)
                elseif gas==0 then
                    accel=-rolling*math.min(1,dt*0.65)
                elseif gas>0 and speed<TOP or gas<0 and speed>-REVERSE then
                    accel=gas*ACCEL*dt*math.max(0.28,1-math.abs(speed)/TOP)
                end
                local slide=-vel:Dot(right)*(1-math.exp(-dt*(handBrake and 10 or 14)))
                local low=point+up*(com-point):Dot(up)
                body:ApplyImpulseAtPosition((forward*accel+right*slide)*quarter,low)
            end
        end
    end
        -- Cancel the component of gravity parallel to the road at the centre of mass.
    -- Preserve the existing motor, steering, speed caps, suspension and brakes.
    if supported941>=2 and up.Y>.86 and (body:GetAttribute("Running") or handBrake or inputs.Stop) then
        local n941=normal941.Unit
        local rise941=Vector3.new(0,1,0)-n941*n941.Y
        if rise941.Magnitude>.001 then
            local factor941=math.min(1,supported941/3)
            if gas*cf.LookVector.Y>0 and not handBrake and not inputs.Stop and gas*speed>=-1 then
                factor941=factor941*.88
            elseif gas==0 and not handBrake and not inputs.Stop and math.abs(speed)>.75 then
                factor941=factor941*.65
            end
            body:ApplyImpulse(rise941*(quarter*4*workspace.Gravity*dt*factor941))
        end
    end
    if contacts>=3 then
        local rot=body.AssemblyAngularVelocity
        local yaw=math.clamp(rot:Dot(up),-1.95,1.95)
        local lean=rot-up*rot:Dot(up)
        body.AssemblyAngularVelocity=up*yaw+lean*math.exp(-dt*3.2)
    end
    wheels(speed,lock,dt)
end)
Run.RenderStepped:Connect(function(dt)
    poll=poll+dt
    if poll>=0.3 then
        poll=0
        if P:GetAttribute("CarId") and (not car or not car.Parent) then updateRide() end
    end
    if not session or not car or not car.Parent then
        if lastCar then clearSensor() unhide() lastCar=nil joints={} previousView=nil end
        return
    end
    if lastCar~=car then setup(car) end
    refreshKeys()
    hornClock=hornClock+dt
    local down=inputs.Horn==true
    horn(down,down and hornClock>=0.25)
    local speed=car.AssemblyLinearVelocity:Dot(car.CFrame.LookVector)
    chase(dt,speed)
    reverseScan(dt,speed)
    elapsed=elapsed+dt
    if elapsed>=0.065 then
        elapsed=0
        local running=car:GetAttribute("Running")==true
        event:FireServer("Drive",session,running and axis("Go","Back") or 0,axis("Right","Left"),handBrake or inputs.Stop==true,handBrake==true)
        readout(speed,TOP,running)
    end
end)
layout()
updateRide()
drive()