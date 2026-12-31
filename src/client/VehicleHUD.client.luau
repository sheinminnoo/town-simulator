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
local card=box(shade,"Garage",0,0,332,248,C.Paper,21)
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
	for _,v in ipairs(card:GetChildren()) do if v:IsA("GuiObject") then v:Destroy() end end
	local o=offer
	local heading=view=="Menu" and "Get a ride" or (view=="Own" and "My ride" or "Confirm")
	label(card,"Title",heading,12,9,136,36,22,M.Ink)
	label(card,"Cash",T.Money(o.cash),152,9,119,36,18,C.Money)
	button(card,"Close","X",281,5,44,44,M.Rose,C.Warning,close)
	if view=="Menu" then
		local function row(k,y,bg)
			local b=button(card,k,"",12,y,308,70,bg,M.Ink,function()
				if o.cash<o[k] then toast("Not enough B$") return end
				selected=k
				draw("Confirm")
			end)
			local f=box(b,"Art",6,9,72,50)
			icon(f,k=="Taxi")
			label(b,"Type",k=="Car" and "Aster Velo" or "Town taxi",80,8,115,29,18,M.Ink)
			label(b,"Detail","Self-drive",80,36,115,23,14,M.Slate)
			local price=box(b,"Price",202,13,96,44,o.cash>=o[k] and M.Accent or M.Rose,12)
			label(price,"Cost",T.Money(o[k]),3,0,90,44,17,M.Ink)
		end
		row("Car",56,M.Blue)
		row("Taxi",133,M.Lemon)
		label(card,"Hint","Nearest free road space  /  One vehicle",10,210,312,28,14,M.Slate)
	else
		local own=view=="Own"
		local k=own and o.kind or selected
		local f=box(card,"Art",130,47,72,49)
		icon(f,k=="Taxi")
		label(card,"Heading",own and ("Store your "..k:lower().."?") or ("Spawn "..k:lower().." for "..T.Money(o[k]).."?"),9,98,314,30,20,M.Ink)
		label(card,"Sub",own and "You can keep driving for free." or (T.Money(o.cash-o[k]).." left after spawning"),8,130,316,24,15,C.Money)
		label(card,"Terms","Each new spawn costs B$. No refund.",9,155,314,24,14,M.Slate)
		button(card,"Back",own and "Keep" or "Back",14,188,140,46,M.Mist,M.Ink,function()
			if own then close() else draw("Menu") end
		end)
		button(card,"Confirm",own and "Store" or "Spawn",163,188,155,46,own and M.Rose or M.Accent,
			own and C.Warning or M.Ink,function() choose(own and "Store" or k) end)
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
for i=-1,1 do
    local dot=box(more,"Dot",0,0,4,4,white,2)
    dot.Position=UDim2.new(0.5,i*7-2,0.5,-2)
end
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
local cluster=box(driving,"Instruments",0,0,174,54,ink,14)
local dashScale=Instance.new("UIScale")
dashScale.Parent=cluster
local digits=label(cluster,"Speed","0",4,1,62,37,32,white)
local unit=label(cluster,"Unit","KM/H",64,6,41,26,12,mint)
local gear=label(cluster,"Gear","N",133,4,34,30,17,ink)
gear.BackgroundColor3=amber
gear.BackgroundTransparency=0
T.Round(gear,8)
local dots={}
for i=1,15 do dots[i]=box(cluster,"Rev",11+(i-1)*10.2,40,8,4,ash,2) end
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
    local k=math.clamp(math.min((w-12)/332,(h-8)/248),0.5,1)
    scale.Scale=k
    card.Position=off((w-332*k)/2,(h-248*k)/2)
    dock.Position=off((w-108)/2,h-57)
    notice.Position=off((w-292)/2,session and 59 or 12)
    local touch=UI.TouchEnabled and (not UI.KeyboardEnabled or UI:GetLastInputType()==Enum.UserInputType.Touch)
    local wide=w>=495
    local d=math.clamp(math.floor((w-194)/4),48,68)
    local y=h-d-12
    if touch and w<495 and h>390 and inside() then y=h-math.floor(w*0.30)-d-12 end
    put(more,w-54,8,44,44)
    more.BackgroundTransparency=openTools and 0.04 or 0.35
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
    local start=touch and 128 or 61
    local cols=math.max(1,math.floor((w-start)/68))
    if touch and cols<4 then cols=math.max(1,math.min(4,math.floor((w-10)/68))) start=10 end
    for i,b in ipairs(tools) do
        b.Visible=openTools
        local row=math.floor((i-1)/cols)
        put(b,w-start-62-((i-1)%cols)*68,(start==10 and 58 or 8)+row*50,62,44)
    end
    shortcuts.Visible=not touch and openTools and w>725 and h>=420
    shortcuts.Position=off((w-695)/2,h-31)
    local sc=math.clamp(math.min(w/680,h/435),0.69,1.13)
    dashScale.Scale=sc
    local dy=h-54*sc-(shortcuts.Visible and 42 or 12)
    if touch and not wide then dy=h-135-54*sc end
    cluster.Visible=not inside()
    cluster.Position=off((w-174*sc)/2,dy)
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
    wipeButton.BackgroundColor3=wet() and ash or ink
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
    status.Text=inputs.Rear and "REAR VIEW" or not running and (UI.TouchEnabled and "…   /   START" or "E   START ENGINE") or handBrake and "PARK BRAKE" or ""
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
local function key(_,state,input)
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
        CAS:BindActionAtPriority("TownDrive",key,false,4000,K.W,K.S,K.A,K.D,K.Up,K.Down,K.Left,K.Right,K.Space,K.F,K.B,K.T,K.LeftShift,K.RightShift,K.E,K.H,K.X,K.V,K.P,K.L)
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