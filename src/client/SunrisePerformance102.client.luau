-- All changes run per player. No graphics setting is written to Roblox preferences.
local P=game:GetService("Players").LocalPlayer
local ui=P:WaitForChild("PlayerGui")
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local gui=game:GetService("GuiService")
local L=game:GetService("Lighting")
local rs=game:GetService("ReplicatedStorage")
local C,U,D=Color3.fromHex,UDim2.fromOffset,UDim2.fromScale
local navy,white,mint,gold,muted=C("101D32"),C("F6FAFF"),C("7BE5C2"),C("FFBD61"),C("B8CCDE")
local function new(t,p,a)
 local o=Instance.new(t)
 for k,v in pairs(a)do o[k]=v end
 o.Parent=p return o
end
local function edge(o,c,fade)
 if o:FindFirstChildOfClass("UIStroke") then return end
 new("UIStroke",o,{Color=c,Thickness=1,Transparency=fade,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function blend(o,c,d)
 if o:FindFirstChildOfClass("UIGradient") then return end
 o.BackgroundColor3=Color3.new(1,1,1)
 new("UIGradient",o,{Color=ColorSequence.new(c,d),Rotation=38})
end
local function round(o,r)
 local k=o:FindFirstChildOfClass("UICorner") or new("UICorner",o,{})
 k.CornerRadius=UDim.new(0,r)
end
local function text(p,n,t,size,col)
 return new("TextLabel",p,{Name=n,Text=t,TextColor3=col,Font=Enum.Font.GothamBold,TextSize=size,BackgroundTransparency=1,BorderSizePixel=0,Size=U(100,24),ZIndex=5})
end
local function pad() return input:GetLastInputType().Name:sub(1,7)=="Gamepad" end
local function mode()return P:GetAttribute("VisualMode102") or "Auto" end
local level=input.TouchEnabled and 1 or 2
local names={"Performance","Balanced","Ultra"}
local rates={Performance=1,Balanced=2,Ultra=3}
local rays=new("SunRaysEffect",L,{Name="SunriseRays102",Intensity=0,Spread=.79,Enabled=false})
local function apply(k)
 level=k P:SetAttribute("VisualTier102",level)
 local shadow=P:GetAttribute("Shadow102")
 L.GlobalShadows=(shadow==true or (shadow==nil and k>1))
 L.ShadowSoftness=k==3 and .34 or .48
 if k==3 then
  L.EnvironmentDiffuseScale=.45 L.EnvironmentSpecularScale=.68
 elseif k==2 then
  L.EnvironmentDiffuseScale=.33 L.EnvironmentSpecularScale=.46
 else
  L.EnvironmentDiffuseScale=.22 L.EnvironmentSpecularScale=.24
 end
end
local low,high,lock=0,0,0
local function adjust(fps)
 if mode()~="Auto" then return end
 if lock>0 then lock=lock-1 return end
 low=fps<(level==3 and 43 or 29) and low+1 or 0
 high=fps>=(level==1 and 43 or 56) and high+1 or 0
 if low>=3 and level>1 then apply(level-1) lock=5 low=0 high=0
 elseif high>=10 and level<3 then apply(level+1) lock=10 high=0 low=0 end
end
local function reset()
 low,high,lock=0,0,0
 apply(rates[mode()] or (input.TouchEnabled and 1 or 2))
end
P:GetAttributeChangedSignal("VisualMode102"):Connect(reset)
P:GetAttributeChangedSignal("Shadow102"):Connect(function()apply(level)end)
reset()
local fps,frames,seconds=0,0,0
local meter=new("ScreenGui",ui,{Name="SunriseTelemetry102",ResetOnSpawn=false,DisplayOrder=22,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets})
local readout=text(meter,"Performance","Measuring…",12,mint)
readout.AnchorPoint=Vector2.new(.5,0) readout.Position=UDim2.new(.5,0,0,4)
readout.Size=U(196,27) readout.BackgroundTransparency=.1 readout.BackgroundColor3=navy round(readout,10)
local function stats() readout.Visible=P:GetAttribute("Meter102")==true end
stats() P:GetAttributeChangedSignal("Meter102"):Connect(stats)
local focused=true
input.WindowFocusReleased:Connect(function()focused=false frames=0 seconds=0 end)
input.WindowFocused:Connect(function()focused=true frames=0 seconds=0 end)
run.RenderStepped:Connect(function(dt)
 if not focused then return end
 frames=frames+1 seconds=seconds+dt
 if seconds<1 then return end
 fps=math.floor(frames/seconds+.5) frames=0 seconds=0
 if not ui:FindFirstChild("SunriseWelcome985") and not gui.MenuIsOpen then adjust(fps) end
 if readout.Visible then
  readout.Text=string.format("%d FPS   /   %s",fps,names[level])
  readout.TextColor3=fps>=45 and mint or fps>=30 and gold or C("FF988B")
 end
end)
task.spawn(function()
 while script.Parent do
  local sun=L:GetSunDirection().Y
  local cloud=L:GetAttribute("Cloud99") or 0
  rays.Enabled=level==3 and sun>.01 and cloud<.8
  if rays.Enabled then rays.Intensity=.038*math.clamp(sun*6,0,1)*(1-cloud) end
  task.wait(.5)
 end
end)
local supported={MarketUI=true,ShiftUI=true,TownEmotes=true,VehicleUI=true,SunriseGroceries=true,Parking95=true,SunrisePhone10=true,TownHUD=true,SunriseWelcome985=true}
local cards={Garage=true,Panel=true,Card=true,Shift=true}
local function dress(o,screen)
 if not o.Parent or not o:IsA("GuiObject") then return end
 local n=o.Name
 if screen=="TownHUD" then
  if n=="Panel" and o.Parent.Name=="Wallet" then
   blend(o,C("17394A"),navy) edge(o,mint,.72) round(o,17)
  elseif n=="Balance" and o:IsA("TextLabel") then o.TextColor3=white
  elseif n=="Status" and o:IsA("TextLabel") then
   local function recolor()
    local color=o.TextColor3
    if color~=muted and color.R<.52 and color.B<.62 then o.TextColor3=muted
    elseif color.R>.6 and color.G<.42 and color~=C("FFAC96") then o.TextColor3=C("FFAC96") end
   end
   recolor() o:GetPropertyChangedSignal("TextColor3"):Connect(recolor)
  elseif n=="WalletIcon" then o.BackgroundColor3=mint
  elseif n=="Shadow" then o.BackgroundTransparency=.9
  elseif n=="TownTime98" then
   o.TextSize=13 edge(o,C("6B92AD"),.65) round(o,12)
  end
  return
 end
 if screen=="SunrisePhone10" then
  if n=="Phone" then
   local hot=text(o,"Shortcut","P",11,navy)
   hot.Position=U(39,41) hot.Size=U(21,19) hot.BackgroundColor3=gold hot.BackgroundTransparency=0 round(hot,7)
   local function tip()
    hot.Text=pad() and "Y" or "P"
    hot.Visible=pad() or (input.KeyboardEnabled and input:GetLastInputType()~=Enum.UserInputType.Touch)
   end
   tip() input.LastInputTypeChanged:Connect(tip)
  end
  return
 end
 if screen=="Parking95" and (o:IsA("TextLabel") or o:IsA("TextButton")) then
  edge(o,mint,.58) round(o,14) o.BackgroundColor3=navy
  if o:IsA("TextLabel") then o.Size=UDim2.new(.92,0,0,38) new("UISizeConstraint",o,{MaxSize=Vector2.new(335,38)}) o.TextScaled=true new("UITextSizeConstraint",o,{MinTextSize=10,MaxTextSize=14}) end
 elseif screen=="ShiftUI" and n=="Progress" then
  blend(o,C("26B091"),C("78D8AE"))
 elseif screen=="TownEmotes" and o:IsA("Frame") and o.Size.X.Offset==378 and o.Size.Y.Offset==378 then
  blend(o,C("194057"),navy) edge(o,mint,.5)
 elseif screen=="SunriseGroceries" and o:IsA("Frame") and o.Parent:IsA("TextButton") and o.Parent.Size.X.Scale==1 then
  o.BackgroundColor3=C("F4F8FC")
 elseif n=="Instruments" and screen=="VehicleUI" then blend(o,C("143B48"),navy) edge(o,mint,.59)
 elseif n=="Keys" or n=="Notice" or n=="Toast" or n=="Alert" or n=="Parking" then edge(o,white,.73)
 elseif n=="Shade" or n=="Backdrop" then
  o.BackgroundColor3=C("081121") o.BackgroundTransparency=.39
  if o:IsA("GuiButton") then o.Selectable=false end
 elseif cards[n] and o:IsA("Frame") and o.BackgroundTransparency<.3 and o.BackgroundColor3.R>.8 then
  blend(o,C("FFFFFF"),C("E6F0F6")) edge(o,C("A5C4D5"),.55)
 elseif o:IsA("GuiButton") then
  if o.Size.X.Scale>=.98 and o.Size.Y.Scale>=.98 and o:IsA("TextButton") and o.Text=="" then o.Selectable=false return end
  if o.BackgroundTransparency<.35 and o.Size.Y.Offset>=30 then
   edge(o,o.BackgroundColor3.R>.8 and C("203C54") or white,.84)
   if o:IsA("TextButton") and o.TextSize>=12 then o.Font=Enum.Font.GothamBold end
  end
 end
end
local function watch(s)
 if not s:IsA("ScreenGui") or not supported[s.Name] then return end
 s.DescendantAdded:Connect(function(o)
  if o:IsA("GuiObject") then task.defer(dress,o,s.Name) end
 end)
 for _,o in ipairs(s:GetDescendants()) do dress(o,s.Name) end
end
ui.ChildAdded:Connect(watch)
for _,s in ipairs(ui:GetChildren()) do watch(s) end
task.spawn(function()
 local hud=ui:WaitForChild("TownHUD",35)
 local wallet=hud and hud:WaitForChild("Wallet",25)
 if not wallet then return end
 local badge=wallet:WaitForChild("Change",8)
 local clock=wallet:WaitForChild("TownTime98",30)
 if not clock then return end
 local fit=new("UIScale",wallet,{Name="HUDScale102",Scale=1})
 local function layout()
  local v=hud.AbsoluteSize
  local small=v.Y<430 or v.X<550
  local factor=({Compact=.88,Large=1.16})[P:GetAttribute("HUD102")] or 1
  fit.Scale=math.clamp((small and .88 or 1)*factor,.79,math.min(1.16,math.max(.8,(v.X-96)/190)))
  wallet.Position=U(small and 8 or 14,small and 8 or 14)
  wallet.Size=U(small and 184 or 212,small and 57 or 65)
  clock.Position=UDim2.new(0,0,1,7) clock.Size=U(small and 103 or 113,28)
 end
 layout() hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 P:GetAttributeChangedSignal("HUD102"):Connect(layout)
 local weather=text(wallet,"Forecast102","",12,white)
 weather.BackgroundColor3=navy weather.BackgroundTransparency=.06 round(weather,12)
 local state=rs:WaitForChild("SunriseWeather99",30)
 local function update()
  local kind=state and state:GetAttribute("Weather") or ""
  weather.Visible=kind~="" and not (badge and badge.Visible)
  weather.Position=UDim2.new(0,clock.Size.X.Offset+5,1,7)
  weather.Size=UDim2.new(1,-clock.Size.X.Offset-5,0,28)
  weather.Text=kind weather.TextColor3=kind=="Clear" and gold or kind=="Snow" and white or C("A9E0FF")
 end
 if state then state:GetAttributeChangedSignal("Weather"):Connect(update) end
 if badge then badge:GetPropertyChangedSignal("Visible"):Connect(update) end
 clock:GetPropertyChangedSignal("Size"):Connect(update)
 update()
end)
-- Restrict focus to visible dialogs. Never move focus while typing or using the Roblox menu.
local lastDialog,lastButton
P:GetAttributeChangedSignal("DrivingId"):Connect(function()
 if P:GetAttribute("DrivingId") and gui.SelectedObject and gui.SelectedObject:IsDescendantOf(ui) then gui.SelectedObject=nil end
end)
local function eligible(o,root)
 if not o or not o:IsDescendantOf(root) or not o.Selectable or not o.Active then return false end
 local n=o
 while n and n~=root do
  if n:IsA("GuiObject") and not n.Visible then return false end
  n=n.Parent
 end
 return n==root
end
local function dialog()
 for _,pair in ipairs({{"SunriseGroceries","TextButton"},{"TownEmotes","Backdrop"},{"VehicleUI","Shade"},{"ShiftUI","Shade"},{"MarketUI","Shade"},{"SunrisePhone10","Portrait102"}}) do
  local s=ui:FindFirstChild(pair[1])
  if s and s.Enabled then
   local o=s:FindFirstChild(pair[2],true)
   if pair[1]=="SunriseGroceries" then
    o=nil
    for _,item in ipairs(s:GetDescendants())do
     if item:IsA("TextButton") and item.Size.X.Scale==1 and item.Size.Y.Scale==1 and item.Visible then o=item break end
    end
   end
   if o and o.Visible then return o end
  end
 end
end
task.spawn(function()
 while script.Parent do
  if pad() and not P:GetAttribute("DrivingId") and not gui.MenuIsOpen and not input:GetFocusedTextBox() then
   local active=dialog()
   if active and not eligible(gui.SelectedObject,active) then
    local best,score=nil,math.huge
    for _,o in ipairs(active:GetDescendants()) do
     if o:IsA("GuiButton") and eligible(o,active) then
      local p=o.AbsolutePosition
      local rank=p.Y*10000+p.X
      if o.Name=="Profile" then rank=-1e9 end
      if o.Name=="Harbour" or o.Name=="HomeIndicator" then rank=rank+1e8 end
      if o.Name=="Focus102" then rank=-1e8 end
      if rank<score then score=rank best=o end
     end
    end
    if best then gui.SelectedObject=best end
   elseif not active and lastDialog and gui.SelectedObject==lastButton then
    gui.SelectedObject=nil
   end
   lastDialog,lastButton=active,gui.SelectedObject
  end
  task.wait(.16)
 end
end)
print("[Sunrise 10.2] Adaptive graphics and HUD ready")

