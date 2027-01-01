-- Sunrise 9.8.4 • runs once per join
local P=game:GetService("Players").LocalPlayer
local gui=P:WaitForChild("PlayerGui")
local R=game:GetService("RunService")
local T=game:GetService("TweenService")
local S=game:GetService("SoundService")
local input=game:GetService("UserInputService")
local V,F,A=Vector3.new,CFrame.new,CFrame.Angles
local C=Color3.fromRGB
local paper,gold,ink=C(255,247,225),C(255,187,83),C(13,34,40)
local function ui(kind,parent,props)
 local a=Instance.new(kind)
 for k,v in pairs(props)do a[k]=v end
 a.Parent=parent return a
end
local function tween(o,sec,props)
 local t=T:Create(o,TweenInfo.new(sec,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),props)
 t:Play()
end
local id=script:GetAttribute("MusicId")
if id and id:match("^%d+$") then
 local snd=ui("Sound",S,{Name="HarbourAfterHours",SoundId="rbxassetid://"..id,Volume=0,Looped=true})
 local on=true
 snd:Play() tween(snd,3,{Volume=.18})
 task.spawn(function()
  local screen=ui("ScreenGui",gui,{Name="SunriseAudio984",ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,DisplayOrder=3})
  local b=ui("TextButton",screen,{Size=UDim2.fromOffset(92,33),AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-12,1,-12),Text="Music  ON",TextSize=13,Font=Enum.Font.GothamBold,TextColor3=paper,BackgroundColor3=ink})
  ui("UICorner",b,{CornerRadius=UDim.new(0,12)})
  local hud=gui:WaitForChild("TownHUD",8)
  local wallet=hud and hud:WaitForChild("Wallet",4)
  if wallet then
   b.Parent=wallet b.AnchorPoint=Vector2.new(0,0)
   b.Position=UDim2.new(0,0,1,43)
   b.ZIndex=4
  end
  b.Activated:Connect(function()
   on=not on
   b.Text=on and "Music  ON" or "Music  OFF"
   b.TextColor3=on and paper or gold
   tween(snd,.4,{Volume=on and .18 or 0})
  end)
 end)
end
-- Animate only nearby extractor blades. Server never replicates spinning parts.
task.spawn(function()
 local root=workspace:WaitForChild("SunriseArrival984",25)
 if not root then return end
 local blades={}
 local function register(o)
  if o.Name=="Rotor984" and o:IsA("BasePart") then blades[o]=o.CFrame end
 end
 root.DescendantAdded:Connect(register)
 root.DescendantRemoving:Connect(function(o) blades[o]=nil end)
 for _,o in ipairs(root:GetDescendants())do register(o) end
 while root.Parent do
  local cam=workspace.CurrentCamera
  local active=false
  if cam then
   for o,cf in pairs(blades)do
    if (cam.CFrame.Position-cf.Position).Magnitude<86 then
     o.CFrame=cf*A(0,0,os.clock()*2.4)
     active=true
    end
   end
  end
  task.wait(active and .045 or .55)
 end
end)
local function intro()
 local character=P.Character or P.CharacterAdded:Wait()
 local humanoid=character:WaitForChild("Humanoid",8)
 local hrp=character:WaitForChild("HumanoidRootPart",8)
 if not humanoid or not hrp or humanoid.Health<=0 then return end
 local cam=workspace.CurrentCamera
 local roads=workspace:WaitForChild("SunriseRoads92",4)
 local h=roads and roads:GetAttribute("RoadHeight")
 if not h or not cam or cam.CameraType==Enum.CameraType.Scriptable then return end
 if (hrp.Position-V(218,h,118)).Magnitude>125 then return end
 local previous,subject,fov,pose,focus=cam.CameraType,cam.CameraSubject,cam.FieldOfView,cam.CFrame,cam.Focus
 local layer=ui("ScreenGui",gui,{Name="SunriseArrival",DisplayOrder=950,ResetOnSpawn=false,IgnoreGuiInset=true})
 local skip=false
 local key
 local ok,err=pcall(function()
  local veil=ui("Frame",layer,{Size=UDim2.fromScale(1,1),Active=true,BorderSizePixel=0,BackgroundColor3=ink})
  local title=ui("TextLabel",veil,{Text="SUNRISE",Font=Enum.Font.GothamBold,TextColor3=paper,TextScaled=true,TextTransparency=1,BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.53),Size=UDim2.fromScale(.55,.115)})
  ui("UITextSizeConstraint",title,{MaxTextSize=88,MinTextSize=22})
  local caption=ui("TextLabel",veil,{Text="T O W N   S I M U L A T O R",TextScaled=true,Font=Enum.Font.GothamBold,TextColor3=gold,TextTransparency=1,BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.555),Size=UDim2.fromScale(.46,.037)})
  ui("UITextSizeConstraint",caption,{MaxTextSize=21,MinTextSize=10})
  local line=ui("Frame",veil,{BorderSizePixel=0,BackgroundColor3=gold,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.62),Size=UDim2.fromOffset(0,3)})
  local button=ui("TextButton",veil,{Text="Skip  ›",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=ink,BackgroundColor3=paper,AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-25),Size=UDim2.fromOffset(118,44)})
  ui("UICorner",button,{CornerRadius=UDim.new(1,0)})
  button.Activated:Connect(function()skip=true end)
  key=input.InputBegan:Connect(function(k,processed)
   if not processed and (k.KeyCode==Enum.KeyCode.Space or k.KeyCode==Enum.KeyCode.Return or k.KeyCode==Enum.KeyCode.ButtonA) then skip=true end
  end)
  cam.CameraType=Enum.CameraType.Scriptable
  tween(veil,.95,{BackgroundTransparency=.68})
  tween(title,1.2,{TextTransparency=0,Position=UDim2.fromScale(.5,.45)})
  tween(caption,1.4,{TextTransparency=0})
  tween(line,1.45,{Size=UDim2.fromOffset(112,3)})
  local start=os.clock()
  local fading=false
  while not skip and P.Character==character and humanoid.Health>0 and not humanoid.SeatPart and humanoid.MoveDirection.Magnitude<.1 and workspace.CurrentCamera==cam do
   local elapsed=os.clock()-start
   if elapsed>=5.4 then break end
   local t=elapsed/5.4
   local q=t*t*(3-2*t)
   local target=V(218,h+7,107)
   local eye=V(147+85*q,h+59-39*q,219-50*q)
   cam.CFrame=CFrame.lookAt(eye,target) cam.Focus=F(target) cam.FieldOfView=64-12*q
   if elapsed>4.72 and not fading then
    fading=true tween(veil,.55,{BackgroundTransparency=0})
    tween(title,.45,{TextTransparency=1}) tween(caption,.45,{TextTransparency=1})
   end
   R.RenderStepped:Wait()
  end
 end)
 if key then key:Disconnect() end
 layer:Destroy()
 if workspace.CurrentCamera==cam and cam.CameraType==Enum.CameraType.Scriptable then
  cam.CFrame=pose cam.Focus=focus cam.FieldOfView=fov
  if subject and subject.Parent then cam.CameraSubject=subject end
  cam.CameraType=previous
 end
 if not ok then warn("Arrival skipped",err) end
end
-- Intro handled by ReplicatedFirst.SunriseWelcome985
