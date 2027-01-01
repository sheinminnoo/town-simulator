-- Sunrise Town • local join screen, once per connection
local RF=game:GetService("ReplicatedFirst")
local RS=game:GetService("RunService")
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local prompts=game:GetService("ProximityPromptService")
local TS=game:GetService("TweenService")
local player=game:GetService("Players").LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local auto=script:GetAttribute("Automatic")==true
local name="SunriseWelcome985"
local connections,hidden={},{}
local layer,cam,oldType,oldSubject,oldFocus,oldPose,oldFov,oldPrompt,rendered
local ready,go,closed=false,false,false
local function listen(event,fn)
 table.insert(connections,event:Connect(fn))
end
local function release()
 if closed then return end
 closed=true
 for _,link in ipairs(connections)do link:Disconnect() end
 if rendered then RS:UnbindFromRenderStep(name) end
 CAS:UnbindAction(name)
 if oldPrompt~=nil then prompts.Enabled=oldPrompt end
 for screen in pairs(hidden)do if screen.Parent then screen.Enabled=true end end
 if cam and oldType and workspace.CurrentCamera==cam and cam.CameraType==Enum.CameraType.Scriptable then
  cam.FieldOfView=oldFov cam.CFrame=oldPose cam.Focus=oldFocus
  local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
  if hum then cam.CameraSubject=hum elseif oldSubject and oldSubject.Parent then cam.CameraSubject=oldSubject end
  cam.CameraType=oldType
 end
end
local C,D,U=Color3.fromRGB,UDim2.fromScale,UDim2.fromOffset
local ink,paper,amber=C(10,28,41),C(255,251,236),C(255,185,83)
local function add(kind,parent,t)
 local o=Instance.new(kind)
 for k,v in pairs(t)do o[k]=v end
 o.Parent=parent return o
end
local function animate(o,d,values)
 TS:Create(o,TweenInfo.new(d,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),values):Play()
end
local function frame(parent,color,pos,size)
 return add("Frame",parent,{BorderSizePixel=0,BackgroundColor3=color,Position=pos,Size=size})
end
local function round(parent,r)add("UICorner",parent,{CornerRadius=UDim.new(0,r)})end
local function text(parent,label,pos,size,font,color)
 return add("TextLabel",parent,{BackgroundTransparency=1,Text=label,TextScaled=true,TextColor3=color,Font=font,Size=size,Position=pos})
end
local function start()
 layer=add("ScreenGui",gui,{Name=name,DisplayOrder=10000,ResetOnSpawn=false,IgnoreGuiInset=true,ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
 local background=frame(layer,ink,D(0,0),D(1,1))
 background.Active=true
 local shade=frame(background,ink,D(0,0),D(1,1))
 add("UIGradient",shade,{Rotation=90,Transparency=NumberSequence.new({
  NumberSequenceKeypoint.new(0,.24),NumberSequenceKeypoint.new(.32,.45),NumberSequenceKeypoint.new(.57,.89),NumberSequenceKeypoint.new(1,.10)})})
 local brand=frame(background,ink,D(.5,.32),U(560,182))
 brand.BackgroundTransparency=1 brand.AnchorPoint=Vector2.new(.5,.5)
 local bs=add("UIScale",brand,{Scale=1})
 local mark=frame(brand,ink,U(243,0),U(74,33))
 mark.BackgroundTransparency=1 mark.ClipsDescendants=true
 round(frame(mark,amber,U(7,3),U(60,60)),30)
 round(frame(brand,amber,U(241,37),U(78,3)),2)
 round(frame(brand,amber,U(255,45),U(50,2)),1)
 local title=text(brand,"SUNRISE",U(0,50),U(560,92),Enum.Font.GothamBlack,paper)
 title.TextStrokeTransparency=.84
 text(brand,"T O W N    S I M U L A T O R",U(30,150),U(500,23),Enum.Font.GothamBold,amber)
 local play=add("TextButton",background,{Name="Play",Text="PLAY    ›",TextSize=21,Font=Enum.Font.GothamBold,TextColor3=ink,BackgroundColor3=amber,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=D(.5,.78),Size=U(214,56),Visible=false,AutoButtonColor=false,Modal=true})
 round(play,28)
 local credits=frame(background,ink,UDim2.new(1,-26,1,-24),U(202,94))
 credits.Name="CornerCredits992"
 credits.AnchorPoint=Vector2.new(1,1)
 credits.BackgroundTransparency=1
 local creditScale=add("UIScale",credits,{Scale=1})
 local line=frame(credits,amber,U(199,3),U(3,87))
 round(line,2)
 for i,row in ipairs({{"DEVELOPED BY","kurtxtempest"},{"MAP DESIGN","Temett"}}) do
  local top=(i-1)*48
  for j,value in ipairs(row) do
   local role=j==1
   local label=text(credits,value,U(0,top+(role and 0 or 16)),U(186,role and 14 or 25),role and Enum.Font.GothamBold or Enum.Font.GothamMedium,role and amber or paper)
   label.TextXAlignment=Enum.TextXAlignment.Right
   label.TextStrokeColor3=ink label.TextStrokeTransparency=.24
  end
 end
 local stroke=add("UIStroke",play,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Thickness=2,Color=paper,Transparency=.72})
 local status=text(background,"Getting town ready",D(.12,.78),D(.76,.042),Enum.Font.GothamMedium,paper)
 add("UITextSizeConstraint",status,{MinTextSize=11,MaxTextSize=16})
 local rail=frame(background,C(66,86,94),D(.5,.85),U(164,3))
 rail.AnchorPoint=Vector2.new(.5,.5) rail.ClipsDescendants=true
 local sweep=frame(rail,amber,D(-.35,0),D(.35,1))
 TS:Create(sweep,TweenInfo.new(1.18,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=D(1,0)}):Play()
 local curtain=frame(layer,ink,D(0,0),D(1,1)) curtain.BackgroundTransparency=1 curtain.ZIndex=8
 local function resize()
  local size=background.AbsoluteSize
  local portrait=size.X<580
  creditScale.Scale=math.clamp(math.min(size.X/900,size.Y/630),.66,1)
  credits.Position=UDim2.new(1,portrait and -14 or -26,1,portrait and -14 or -22)
  if portrait and size.Y<540 then credits.Position=UDim2.new(1,-12,.68,0) end
  play.Position=D(.5,portrait and size.Y>=540 and .715 or .78)
  if play.Visible then status.Position=D(.12,portrait and size.Y>=540 and .795 or .91) end


  bs.Scale=math.clamp(math.min(size.X/660,size.Y/515),.42,1.15)
 end
 resize() listen(background:GetPropertyChangedSignal("AbsoluteSize"),resize)
 local function hide(o)
  if o==layer or not o:IsA("ScreenGui") then return end
  local function suppress()
   if not closed and o.Enabled then hidden[o]=true o.Enabled=false end
  end
  listen(o:GetPropertyChangedSignal("Enabled"),suppress)
  suppress()
 end
 listen(gui.ChildAdded,hide)
 for _,g in ipairs(gui:GetChildren())do hide(g)end
 oldPrompt=prompts.Enabled prompts.Enabled=false
 CAS:BindActionAtPriority(name,function() return Enum.ContextActionResult.Sink end,false,5000,unpack(Enum.PlayerActions:GetEnumItems()))
 RF:RemoveDefaultLoadingScreen()
 animate(brand,.85,{Position=D(.5,.29)})
 local function begin()
  if ready and not go then go=true end
 end
 listen(play.Activated,begin)
 listen(play.MouseEnter,function() animate(play,.16,{BackgroundColor3=C(255,210,130)}) end)
 listen(play.MouseLeave,function() animate(play,.16,{BackgroundColor3=amber}) end)
 listen(UIS.InputBegan,function(k,processed)
  if not processed and not UIS:GetFocusedTextBox() and (k.KeyCode==Enum.KeyCode.Return or k.KeyCode==Enum.KeyCode.ButtonA) then begin() end
 end)
 local t0=os.clock()
 local function alive()
  local ch=player.Character
  local hum=ch and ch:FindFirstChildOfClass("Humanoid")
  return hum and hum.Health>0 and ch:FindFirstChild("HumanoidRootPart")
 end
 while not (game:IsLoaded() and alive() and workspace.CurrentCamera) do
  if os.clock()-t0>45 then error("Join timed out, returning control") end
  task.wait(.08)
 end
 local roads=workspace:FindFirstChild("SunriseRoads92")
 local h=roads and roads:GetAttribute("RoadHeight")
 cam=workspace.CurrentCamera
 local V,F=Vector3.new,CFrame.new
 local fly=h and cam.CameraType~=Enum.CameraType.Scriptable and (alive().Position-V(218,h,118)).Magnitude<130
 if fly then
  oldType,oldSubject,oldFov,oldPose,oldFocus=cam.CameraType,cam.CameraSubject,cam.FieldOfView,cam.CFrame,cam.Focus
  cam.CameraType=Enum.CameraType.Scriptable
  local elapsed=0
  RS:BindToRenderStep(name,Enum.RenderPriority.Camera.Value+10,function(dt)
   if workspace.CurrentCamera~=cam then return end
   elapsed=elapsed+math.min(dt,.05)
   local u=1-math.exp(-elapsed*.52)
   local eye=V(182+26*u+13*math.sin(elapsed*.092),h+40-16*u+1.2*math.sin(elapsed*.16),196-31*u)
   local target=V(218,h+12,108)
   cam.CFrame=CFrame.lookAt(eye,target) cam.Focus=F(target) cam.FieldOfView=63-8*u
  end)
  rendered=true
 end
 animate(background,.98,{BackgroundTransparency=fly and 1 or .32})
 task.wait(1.05)
 rail.Visible=false
 if auto then
  status.Text="Welcome to town"
  task.wait(1.35) go=true
 else
  status.Position=D(.12,.91)
  status.Text=UIS.TouchEnabled and "Tap Play to enter" or (UIS.GamepadEnabled and "Press A to enter" or "Press Enter to play")
  play.BackgroundTransparency=1 play.TextTransparency=1 play.Visible=true
  resize()
  animate(play,.32,{BackgroundTransparency=0,TextTransparency=0})
  ready=true
 end
 while not go do task.wait(.04) end
 curtain.Active=true
 animate(curtain,.38,{BackgroundTransparency=0})
 task.wait(.42)
 background.Visible=false
 release()
 RS.RenderStepped:Wait() RS.RenderStepped:Wait()
 animate(curtain,.55,{BackgroundTransparency=1})
 task.wait(.58)
end
local ok,problem=pcall(start)
if layer then layer:Destroy() end
release()
if not ok then warn("[Sunrise 9.8.5]",problem) end
