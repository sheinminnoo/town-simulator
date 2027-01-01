local Players=game:GetService("Players")
local me=Players.LocalPlayer
local gui=me:WaitForChild("PlayerGui")
local input=game:GetService("UserInputService")
local market=game:GetService("MarketplaceService")
local sound=game:GetService("SoundService")
local run=game:GetService("RunService")
local lighting=game:GetService("Lighting")
local tween=game:GetService("TweenService")
local hub=game:GetService("ReplicatedStorage"):WaitForChild("SunrisePhone10")
local request=hub:WaitForChild("Request")
local looks=require(hub:WaitForChild("Looks"))
local U,D,V,F,A=UDim2.fromOffset,UDim2.fromScale,Vector3.new,CFrame.new,CFrame.Angles
local C=Color3.fromHex
local white,muted,ink,gold,card=C("F6F9FF"),C("BBCBDD"),C("0D1729"),C("FFC269"),C("21344D")
local function make(t,p,props)
 local o=Instance.new(t)
 for k,v in pairs(props or {}) do o[k]=v end
 o.Parent=p return o
end
local function round(o,r) make("UICorner",o,{CornerRadius=UDim.new(0,r)}) end
local function box(p,x,y,w,h,c,r,click)
 local o=make(click and "TextButton" or "Frame",nil,{BorderSizePixel=0,Position=U(x,y),Size=U(w,h),BackgroundColor3=c or ink,BackgroundTransparency=c and 0 or 1})
 if click then o.Text="" o.Activated:Connect(click) end
 if r then round(o,r) end
 o.Parent=p return o
end
local function label(p,t,x,y,w,h,size,c,bold,align)
 return make("TextLabel",p,{Text=t,Position=U(x,y),Size=U(w,h),BackgroundTransparency=1,TextColor3=c or white,TextSize=size,Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,TextXAlignment=align or Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end
local center,right=Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
local function gradient(o,a,b,angle)
 o.BackgroundColor3=Color3.new(1,1,1)
 make("UIGradient",o,{Color=ColorSequence.new(a,b),Rotation=angle or 60})
end
local function animate(o,props)
 if me:GetAttribute("Reduced102") then for k,v in pairs(props) do o[k]=v end return end
 local t=tween:Create(o,TweenInfo.new(.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props)
 t:Play() return t
end
local function outline(o,c,w)
 make("UIStroke",o,{Color=c,Thickness=w,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function glyph(p,name,x,y,scale,c)
 local q=box(p,x,y,48,48)
 make("UIScale",q,{Scale=scale or 1})
 c=c or white
 local function line(a,b,d,e,w)
  local dx,dy=d-a,e-b
  local s=box(q,(a+d)/2,(b+e)/2,math.sqrt(dx*dx+dy*dy)+(w or 3)*.55,w or 3,c,3)
  s.AnchorPoint=Vector2.new(.5,.5) s.Rotation=math.deg(math.atan2(dy,dx))
 end
 local function path(t) for i=1,#t-3,2 do line(t[i],t[i+1],t[i+2],t[i+3]) end end
 local function ring(a,b,w,h,r) outline(box(q,a,b,w,h,nil,r),c,2.8) end
 local function dot(a,b,w) box(q,a-w/2,b-w/2,w,w,c,w) end
 if name=="Cars" then
  ring(7,21,34,13,4) path{11,21,15,12,33,12,37,21} dot(14,27,4) dot(34,27,4) line(12,35,12,38,4) line(36,35,36,38,4)
 elseif name=="Houses" then
  path{4,22,24,5,44,22}
  path{10,19,10,40,20,40,20,28,28,28,28,40,38,40,38,19}
  line(35,14,35,9,4) dot(24,19,5)
 elseif name=="Bag" then ring(10,16,28,24,5) ring(18,8,12,14,6)
 elseif name=="Career" then ring(6,15,36,23,5) ring(18,9,12,6,2) line(6,24,42,24) line(24,23,24,28,4)
 elseif name=="Emotes" then ring(7,7,34,34,18) dot(18,20,4) dot(30,20,4) path{16,28,20,32,28,32,32,28}
 elseif name=="Outfits" then path{16,9,21,14,27,14,32,9,43,17,37,24,33,21,33,39,15,39,15,21,11,24,5,17,16,9}
 elseif name=="Profile" then ring(17,7,14,14,8) path{9,39,10,33,15,28,20,26,28,26,33,28,38,33,39,39,9,39}
 elseif name=="Weather" then ring(9,9,15,15,9) ring(11,23,30,15,9) path{19,23,24,17,31,17,36,23}
 elseif name=="Settings" then
  for i=1,3 do local b=4+10*i local a=({18,32,22})[i] line(8,b,a-4,b) ring(a-4,b-4,8,8,4) line(a+4,b,40,b) end
 elseif name=="VIP" then path{7,14,16,22,24,9,32,22,41,14,37,33,11,33,7,14} line(13,39,35,39)
 elseif name=="Close" then line(13,13,35,35) line(35,13,13,35)
 elseif name=="Back" then path{29,11,16,24,29,37}
 else ring(12,4,24,40,6) line(21,9,27,9) line(21,38,27,38) end
end
local screen=make("ScreenGui",gui,{Name="SunrisePhone10",ResetOnSpawn=false,DisplayOrder=7,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local root=box(screen,0,0,1,1) root.Size=D(1,1)
local opened=false
local current="Home"
local W,H,compact=338,650,false
local render,toggle
local launcher=box(root,0,0,60,60,ink,20,function()toggle()end)
launcher.Name="Phone" launcher.AnchorPoint=Vector2.new(1,0) launcher.Position=UDim2.new(1,-14,0,14)
gradient(launcher,C("234C62"),C("091627"))
outline(launcher,C("6C929D"),1)
glyph(launcher,"Phone",7,7,.96)
box(launcher,43,6,10,10,gold,8)
local shade=box(root,0,0,0,0,ink,nil,function()toggle(false)end)
shade.Size=D(1,1) shade.BackgroundTransparency=.67 shade.Visible=false
local shell=box(root,0,0,W,H,ink,41)
shell.AnchorPoint=Vector2.new(1,.5) shell.Visible=false shell.Active=true shell.Name="Portrait102" shade.Selectable=false
outline(shell,C("080C15"),6)
local scale=make("UIScale",shell,{Scale=1})
local function wash(o,stops,angle)
 local pts={}
 for _,v in ipairs(stops) do table.insert(pts,ColorSequenceKeypoint.new(v[1],C(v[2]))) end
 o.BackgroundColor3=white
 make("UIGradient",o,{Color=ColorSequence.new(pts),Rotation=angle})
end
wash(shell,{{0,"0D2148"},{.31,"40548E"},{.52,"865880"},{.8,"23385C"},{1,"071A31"}},63)
local edge=box(shell,0,0,W,H,nil,41) edge.Size=D(1,1)
make("UIStroke",edge,{Color=C("CEDCF6"),Transparency=.69,Thickness=1.35})
local body=box(shell,0,0,W,H)
local home=box(shell,0,0,148,29,nil,nil,function()
 if current=="Home" then toggle(false) else render("Home") end
end)
home.Name="HomeIndicator" home.AnchorPoint=Vector2.new(.5,1) home.Position=D(.5,1)
box(home,18,15,112,5,white,4)
local function glass(o,fade)
 o.BackgroundColor3=white o.BackgroundTransparency=fade
 make("UIStroke",o,{Color=white,Thickness=1,Transparency=.76,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local toast=box(root,0,0,300,42,ink,16) toast.AnchorPoint=Vector2.new(.5,0) toast.Position=UDim2.new(.5,0,0,9) toast.Visible=false
local message=label(toast,"",8,1,284,40,13,white,true,center) message.TextWrapped=true
local token=0
local function say(t)
 token=token+1 local n=token message.Text=t toast.Visible=true
 task.delay(3,function() if token==n then toast.Visible=false end end)
end
local function clock()
 local t=gui:FindFirstChild("TownTime98",true)
 return t and t.Text:match("^%s*(.-)%s*$") or lighting.TimeOfDay:sub(1,5)
end
local function weather(k)
 local s=hub.Parent:FindFirstChild("SunriseWeather99")
 return s and s:GetAttribute(k) or "—"
end
local function money()
 if me:GetAttribute("Unlimited1093") then return "B$ ∞" end
 local amount=tostring(math.floor(me:GetAttribute("Money") or 0))
 return "B$"..amount:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
end
local function vip() return me:GetAttribute("SunriseVIP10")==true end
local function bridge(name)
 return me:WaitForChild("PlayerScripts"):FindFirstChild("Phone10_"..name,true)
end
local function launch(name)
 local e=bridge(name)
 if not e or not e:IsA("BindableEvent") then say(name.." unavailable. Check Studio Output.") return end
 if not e:GetAttribute("Available") then say("Finish your current action first.") return end
 toggle(false) e:Fire()
end
local groups={}
for _,k in ipairs({"Music","Weather"}) do groups[k]=make("SoundGroup",sound,{Name="Phone10"..k}) end
local function mixer(o)
 if not o:IsA("Sound") then return end
 if o.Name=="HarbourAfterHours" then o.SoundGroup=groups.Music
 elseif o.Name=="Rain99" or o.Name=="Thunder99" then o.SoundGroup=groups.Weather end
end
sound.ChildAdded:Connect(mixer)
for _,o in ipairs(sound:GetChildren()) do mixer(o) end
local function shortcut(o)
 if o:IsA("TextButton") and (o.Name=="Weather99" or ((o.Text=="Music  ON" or o.Text=="Music  OFF") and o.Parent and (o.Parent.Name=="Wallet" or o.Parent.Name=="SunriseAudio984"))) then
  o.Visible=false
 end
end
gui.DescendantAdded:Connect(shortcut)
for _,o in ipairs(gui:GetDescendants()) do shortcut(o) end
local apps={
 {"Cars","55BFFF","2552BC"},{"Bag","FCB968","D65837"},{"Career","58DAB3","107865"},
 {"Emotes","FF97B2","BF3680"},{"Outfits","B49DFF","5942CB"},{"Profile","72D1E2","1C798F"},
 {"Weather","7EC8FF","4365BD"},{"Settings","93AABC","374D6C"},{"VIP","F9CE76","C77922"},{"Houses","45DDBE","086B76"}
}
local pageId=0
local timeLabel,skyLabel,forecastAt
forecastAt=0
local catKind="Shirt"
local cache={}
local function catalog(kind)
 if cache[kind] then return cache[kind] end
 local params=CatalogSearchParams.new()
 params.AssetTypes={Enum.AvatarAssetType[kind]}
 params.IncludeOffSale=false params.MaxPrice=1 params.SortType=Enum.CatalogSortType.PriceLowToHigh
 local pages=game:GetService("AvatarEditorService"):SearchCatalogAsync(params)
 local items={}
 for _,v in ipairs(pages:GetCurrentPage()) do
  if (v.Price==0 or v.PriceStatus=="Free") and tonumber(v.Id) then table.insert(items,{id=tonumber(v.Id),name=v.Name}) end
 end
 if #items>0 then cache[kind]=items end
 return items
end
local function sample(parent,s)
 local coat,trim,legs=C(s[2]),C(s[3]),C(s[4])
 local bg=box(parent,7,4,46,46,C("112237"),12)
 gradient(bg,C("39516B"),C("101C30"))
 for _,x in ipairs({14,24}) do box(bg,x,27,8,13,legs,2) end
 for _,x in ipairs({7,34}) do
  box(bg,x,11,5,15,coat,2) box(bg,x,22,5,3,trim,1)
 end
 box(bg,12,9,22,20,coat,3)
 box(bg,12,27,22,2,trim,1)
 box(bg,22,10,2,17,trim,1)
 if s[5] then
  for _,side in ipairs({-1,1}) do
   local lapel=box(bg,22+4*side,8,2,12,trim,1) lapel.Rotation=side*39
  end
 else box(bg,12,13,22,2,trim,1) end
 box(bg,26,18,5,2,trim,1)
end
local function choose(i)
 if looks[i][5] and not vip() then render("VIP") else request:FireServer("look",i) end
end
local shadows=lighting.GlobalShadows
local effects=true
local function browse(name)
 if name=="Cars" or name=="Bag" or name=="Career" or name=="Emotes" then launch(name) else render(name) end
end
local homes104=game:GetService("ReplicatedStorage"):WaitForChild("SunriseHomes104")
local offer104
local guestPage98
do
 local prompts=game:GetService("ProximityPromptService")
 local visible,connections={},{}
 local asleep=false
 local bar=box(screen,0,0,326,66,C("101F31"),20)
 bar.Name="BedControls99" bar.Visible=false
 bar.AnchorPoint=Vector2.new(.5,1) bar.Position=UDim2.new(.5,0,1,-42)
 outline(bar,C("496476"),1)
 local zoom=make("UIScale",bar,{Scale=1})
 local function fit()
  zoom.Scale=math.clamp((screen.AbsoluteSize.X-30)/326,.55,1)
 end
 screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
 fit()
 local chosen={}
 local function press(kind)
  if asleep then
   if kind=="Rest" then homes104:FireServer("wake98") end
   return
  end
  local q=chosen[kind]
  if q and q.Parent and q.Enabled then
   q:InputHoldBegin()
   task.defer(function()if q.Parent then q:InputHoldEnd()end end)
  end
 end
 local function action(kind,primary)
  local fg=primary and ink or white
  local b=box(bar,8,8,151,50,primary and C("8AE9CD") or C("263B52"),14,function()press(kind)end)
  b.Name=kind b.Selectable=false
  local key=label(b,"",6,10,30,30,14,fg,true,center)
  key.BackgroundColor3=primary and white or ink
  key.BackgroundTransparency=.55 round(key,9)
  local title=label(b,"",38,0,109,50,13,fg,true,center)
  return {b=b,key=key,title=title}
 end
 local rest,linen=action("Rest",true),action("Linen",false)
 local function refresh()
  asleep=me:GetAttribute("Rest98")==true
  chosen={}
  local rootPart=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
  local dist={}
  for q,kind in pairs(visible) do
   if q.Parent and q.Enabled and rootPart then
    local d=(q.Parent.Position-rootPart.Position).Magnitude
    if not dist[kind] or d<dist[kind] then chosen[kind]=q dist[kind]=d end
   end
  end
  local showA=asleep or chosen.Rest~=nil
  local showB=not asleep and chosen.Linen~=nil
  bar.Visible=showA or showB
  if not bar.Visible then return end
  local dual=showA and showB
  bar.Size=U(dual and 326 or 194,66)
  local last=input:GetLastInputType()
  local touch=last==Enum.UserInputType.Touch or (input.TouchEnabled and not input.KeyboardEnabled and not input.GamepadEnabled)
  local pad=last.Name:find("Gamepad",1,true)~=nil
  local function place(a,on,x,title,key)
   a.b.Visible=on
   if not on then return end
   local w=dual and 151 or 178
   a.b.Size=U(w,50) a.b.Position=U(x,8)
   a.key.Visible=not touch a.key.Text=key
   a.title.Text=title
   a.title.Position=U(touch and 0 or 36,0) a.title.Size=U(touch and w or w-39,50)
  end
  place(rest,showA,8,asleep and "Get up" or "Lie down",pad and "X" or "E")
  place(linen,showB,dual and 167 or 8,chosen.Linen and chosen.Linen.ActionText or "",pad and "Y" or "F")
 end
 local function forget(q)
  if not visible[q] then return end
  visible[q]=nil
  for _,cn in ipairs(connections[q])do cn:Disconnect() end
  connections[q]=nil refresh()
 end
 prompts.PromptShown:Connect(function(q)
  local k=q.Name=="BedRest99" and "Rest" or q.Name=="BedLinen99" and "Linen"
  if not k or visible[q] then return end
  visible[q]=k
  connections[q]={q:GetPropertyChangedSignal("ActionText"):Connect(refresh),q.Destroying:Connect(function()forget(q)end)}
  refresh()
 end)
 prompts.PromptHidden:Connect(forget)
 me:GetAttributeChangedSignal("Rest98"):Connect(refresh)
 input.LastInputTypeChanged:Connect(refresh)
 input.InputBegan:Connect(function(key,processed)
  if asleep and not processed and not input:GetFocusedTextBox() and (key.KeyCode==Enum.KeyCode.E or key.KeyCode==Enum.KeyCode.ButtonX) then press("Rest") end
 end)
 refresh()
end
local focus109=2
local doorChoice1096
local selected1093
do
 local grade=Instance.new("ColorCorrectionEffect")
 grade.Name="SunriseInterior1091" grade.Enabled=false grade.Brightness=.024
 grade.TintColor=Color3.fromRGB(244,239,233) grade.Saturation=-.06 grade.Parent=game:GetService("Lighting")
 local prior
 local jump=Enum.HumanoidStateType.Jumping
 local function release()
  local prev=prior prior=nil
  if not prev or not prev.h.Parent then return end
  if prev.h[prev.prop]==prev.value then prev.h[prev.prop]=prev.old end
  if not prev.allowed then prev.h:SetStateEnabled(jump,false) end
 end
 local function interior()
  local inside=me:GetAttribute("Inside104")~=nil or me:GetAttribute("Walk97")~=nil
  grade.Enabled=inside
  local ch=me.Character
  local h=ch and ch:FindFirstChildOfClass("Humanoid")
  if prior and (not inside or h~=prior.h) then release() end
  if inside and h and not prior and h.Health>0 then
   local prop=h.UseJumpPower and "JumpPower" or "JumpHeight"
   local value=h.UseJumpPower and math.sqrt(2*math.max(workspace.Gravity,1)*4.5) or 4.5
   prior={h=h,prop=prop,value=value,old=h[prop],allowed=h:GetStateEnabled(jump)}
   h:SetStateEnabled(jump,true)
   h[prop]=value prior.value=h[prop]
  end
 end
 me.CharacterRemoving:Connect(release)
 me:GetAttributeChangedSignal("Walk97"):Connect(interior)
 me:GetAttributeChangedSignal("Inside104"):Connect(interior)
 interior()
end
homes104.OnClientEvent:Connect(function(action,text,which)
 if action=="close" then toggle(false)
 elseif action=="show" then
  offer104=nil focus109=which or 2
  if focus109==1 or focus109==2 then return end
  if me:GetAttribute("Path1091")==focus109 or (focus109==3 and vip()) then
   if not opened then toggle(true) end
   if opened then
    doorChoice1096={n=focus109,at=os.clock(),character=me.Character}
    render("Front door")
   end
   return
  end
  if not opened then toggle(true) end
  if opened then selected1093=focus109 render("Houses") end
 elseif opened and current=="Houses" then render("Houses") end
 if text then say(text) end
end)
local function refresh104()
 if opened and current=="Houses" and not offer104 then render("Houses") end
end
homes104:GetAttributeChangedSignal("Vacant"):Connect(refresh104)
me:GetAttributeChangedSignal("Keys104"):Connect(refresh104)
me:GetAttributeChangedSignal("Inside104"):Connect(refresh104)

for _,k in ipairs({"Invite109","Locked109","Guest109","Mode109"}) do
 me:GetAttributeChangedSignal(k):Connect(refresh104)
end

for _,attr in ipairs({"Walk97","HouseInvite98","Inviter98"}) do
 me:GetAttributeChangedSignal(attr):Connect(refresh104)
end
Players.PlayerAdded:Connect(function()if guestPage98 then refresh104()end end)
Players.PlayerRemoving:Connect(function()if guestPage98 then task.defer(refresh104)end end)
render=function(page)
 if page~="Houses" or me:GetAttribute("Inside104") then guestPage98=nil end
 if page~="Front door" then doorChoice1096=nil end
 if page~="Houses" then offer104=nil selected1093=nil end
 if page=="Houses" and me:GetAttribute("Inside104") then selected1093=nil offer104=nil end
 current=page pageId=pageId+1 local id=pageId
 local service102=game:GetService("GuiService")
 local scroll102=body:FindFirstChildOfClass("ScrollingFrame")
 local section1093=page=="Houses" and (guestPage98 and "inviting" or offer104 and "confirm" or tostring(selected1093)) or ""
 local stay102=scroll102 and body:GetAttribute("Page102")==page and body:GetAttribute("Sub1093")==section1093
 body:SetAttribute("Sub1093",section1093)
 local position102=stay102 and scroll102.CanvasPosition
 local focus102=service102.SelectedObject
 local pos102=stay102 and focus102 and focus102.Parent==scroll102 and focus102.Position.Y.Offset
 body:SetAttribute("Page102",page)
 body:ClearAllChildren() skyLabel=nil
 if position102 then task.defer(function()
  if pageId~=id then return end
  local list102=body:FindFirstChildOfClass("ScrollingFrame")
  if not list102 then return end
  list102.CanvasPosition=position102
  if pos102 then
   for _,q in ipairs(list102:GetChildren()) do
    if q:IsA("GuiButton") and q.Position.Y.Offset==pos102 then service102.SelectedObject=q break end
   end
  end
 end) end
 local isHome=page=="Home"
 if not isHome then
  local panel=box(body,0,0,W,H,C("0B1427"),40)
  panel.BackgroundTransparency=.09
 end
 timeLabel=label(body,clock(),19,9,90,23,14,white,true,center)
 local island=box(body,W/2-43,9,86,23,C("05070E"),13)
 box(island,65,6,11,11,C("111929"),7)
 box(island,68,8,4,4,C("283651"),2)
 for i=1,4 do box(body,W-86+5*i,26-i*3,3.3,3*i,white,2) end
 outline(box(body,W-56,14,24,12,nil,4),white,1.3)
 box(body,W-54,16,18,8,C("7CE7B7"),2)
 box(body,W-30,17,2,6,white,2)
 local close=box(body,W-61,38,40,40,card,20,function()toggle(false)end)
 glass(close,.86) glyph(close,"Close",2,2,.75)
 if not isHome then
  local back=box(body,17,38,40,40,card,20,function()
   if page=="Houses" and guestPage98 then guestPage98=nil render("Houses")
   elseif page=="Houses" and offer104 then offer104=nil render("Houses")
   elseif page=="Houses" and selected1093~=nil then selected1093=nil render("Houses")
   else render(page=="Free catalog" and "Outfits" or "Home") end
  end)
  glass(back,.88) glyph(back,"Back",2,2,.75)
  label(body,page=="Houses" and (offer104 and "Confirm" or selected1093~=nil and "Property" or "Houses") or page,60,38,W-122,40,21,white,true,center)
 else
  label(body,"Sunrise",23,36,W-90,42,27,white,true)
  local tileH=compact and 84 or 122
  local tile=box(body,17,88,W-34,tileH,card,23,function()render("Weather")end)
  tile.Name="Harbour"
  wash(tile,{{0,"102948"},{.47,"255172"},{.75,"B66D77"},{1,"FFB06C"}},22)
  make("UIStroke",tile,{Thickness=1,Transparency=.71,Color=white,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
  local r=compact and 22 or 31
  local cx,cy=W-99,math.floor(tileH*.48)
  local halo=box(tile,cx-r-10,cy-r-10,r*2+20,r*2+20,C("FFE7A0"),60)
  halo.BackgroundTransparency=.86
  gradient(box(tile,cx-r,cy-r,r*2,r*2,C("FFF3BF"),50),C("FFFAE4"),C("FFB955"),90)
  local water=box(tile,cx-51,cy+6,102,r+4,C("265075"),7)
  gradient(water,C("714D69"),C("254364"),90)
  for i,w in ipairs({76,49,30,17})do
   local ray=box(water,51-w/2+(i%2)*3,2+(i-1)*5,w,2,C("FFD598"),2)
   ray.BackgroundTransparency=.09*i
  end
  skyLabel=label(tile,weather("Weather"),16,compact and 7 or 16,W-175,30,20,white,true)
  label(tile,money(),16,compact and 34 or 54,W-175,30,21,white,true)
  label(tile,vip() and "VIP WALLET" or "WALLET",17,compact and 60 or 83,W-180,17,11,C("C5E6FF"),true)
  local dockH=compact and 99 or 112
  local dockY=H-dockH-29
  local dock=box(body,12,dockY,W-24,dockH,white,29)
  dock.Name="Favourites" glass(dock,.82)
  local start=88+tileH+(compact and 12 or 20)
  local step=(dockY-start-5)/2
  local iconSize=compact and 60 or 68
  for pos,index in ipairs({6,3,7,5,4,9,1,10,2,8}) do
   local item=apps[index]
   local name=item[1]
   local pinned=pos>6
   local columns=pinned and 4 or 3
   local width=(W-24)/columns
   local iconSize=pinned and (compact and 53 or 61) or iconSize
   local height=pinned and dockH or step
   local y=pinned and 0 or start+math.floor((pos-1)/3)*step
   local btn=box(pinned and dock or body,(pinned and 0 or 12)+((pinned and pos-7 or pos-1)%columns)*width,y,width,height,nil,nil,function()browse(name)end)
   btn.Name=name
   local left=(width-iconSize)/2
   local top=math.floor((height-iconSize-24)/2)
   local icon=box(btn,left,top,iconSize,iconSize,card,iconSize*.245)
   gradient(icon,C(item[2]),C(item[3]),82)
   make("UIStroke",icon,{Color=white,Thickness=1,Transparency=.75})
   glyph(icon,name,iconSize*.115,iconSize*.115,iconSize*.77/48)
   local title=label(btn,name,0,top+iconSize+2,width,22,pinned and 14 or 15,white,true,center)
   title.TextStrokeColor3=ink title.TextStrokeTransparency=.68
   btn.MouseEnter:Connect(function()animate(icon,{Position=U(left,top-3)})end)
   btn.MouseLeave:Connect(function()animate(icon,{Position=U(left,top)})end)
   btn.MouseButton1Down:Connect(function()animate(icon,{Position=U(left,top+2)})end)
   btn.MouseButton1Up:Connect(function()animate(icon,{Position=U(left,top)})end)
  end
  return
 end
 local list=make("ScrollingFrame",body,{Size=U(W-28,H-110),Position=U(14,84),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=U(0,0),ScrollBarThickness=3,ScrollBarImageColor3=muted,ScrollingDirection=Enum.ScrollingDirection.Y})
 local width=W-34 local y=0
 local function advance(d) y=y+d list.CanvasSize=U(0,y+4) end
 local function note(s)
  local l=label(list,s,7,y,width-14,46,13,muted,false)
  l.TextWrapped=true advance(51)
 end
 local function row(t,value,fn,accent,pad)
  local tall=math.max(54,math.ceil(43/math.max(scale.Scale,.5))) local q=box(list,0,y,width,tall,card,15,fn)
  if fn and y==0 then q.Name="Focus102" end
  local x=pad or 14
  local rw=pad and 61 or math.min(138,width*.43)
  label(q,t,x,0,width-x-rw-4,54,14,white,true)
  label(q,value or "",width-rw-12,0,rw,54,13,accent or gold,true,right)
  for _,child in ipairs(q:GetChildren()) do if child:IsA('TextLabel') then child.Position=child.Position+U(0,(tall-54)/2) end end advance(tall+8) return q
 end
 if page=="Front door" then
  local choice=doorChoice1096
  if not choice then return end
  local title=({[0]="Harbour Flats","Willow","Cedar","Solstice"})[choice.n]
  local panel=box(list,0,y,width,114,card,19)
  gradient(panel,C("176960"),C("172D46"),30)
  glyph(panel,"Houses",16,15,.83,white)
  label(panel,title,14,61,width-28,38,23,white,true)
  advance(128)
  note("Would you like to go inside?")
  local function choose(yes)
   if choice~=doorChoice1096 or not opened or current~="Front door" then return end
   if yes and os.clock()-choice.at<.35 then return end
   doorChoice1096=nil
   toggle(false)
   if yes and choice.character==me.Character then
    homes104:FireServer("door",choice.n)
   end
  end
  local function button(text,yes)
   local b=box(list,0,y,width,56,yes and C("89ECD4") or card,16,function()choose(yes)end)
   b.Name=yes and "Enter1096" or "Focus102"
   label(b,text,0,0,width,56,16,yes and ink or white,true,center)
   advance(67)
  end
  button("Enter",true)
  button("Stay outside",false)
 elseif page=="Houses" then
  local level=me:GetAttribute("Keys104")
  local function owns1101(n)
   return (n==1 or n==2) and (level==n or level==3)
  end
  local ownedCount=(owns1101(1) and 1 or 0)+(owns1101(2) and 1 or 0)
  local inside=me:GetAttribute("Inside104")
  local address=me:GetAttribute("Walk97")
  local incoming=me:GetAttribute("HouseInvite98")
  local from=me:GetAttribute("Inviter98")
  local addressNames={"Willow","Cedar"}
  if not inside and not offer104 and incoming and from and addressNames[incoming] then
   row("Visit "..addressNames[incoming],"Accept",function()homes104:FireServer("accept98",incoming,from)end,C("80ECCC"))
   note("@"..from.." invited you. Accept to travel to the front path.")
   row("Stay here","Decline",function()homes104:FireServer("decline98")end)
  end
  if not inside and guestPage98 and level and owns1101(guestPage98) then
   local n=guestPage98
   row(addressNames[n].." guests","Back",function()guestPage98=nil render("Houses")end)
   note("Invite someone in this server. They have 60 seconds to accept and 10 minutes inside after accepting.")
   local count=0
   for _,other in ipairs(Players:GetPlayers()) do
    if other~=me then
     local id=other.UserId
     count=count+1
     row("@"..other.Name,"Invite",function()homes104:FireServer("invite98",n,id)end,C("8FE9D4"))
    end
   end
   if count==0 then note("You are alone in this server. Invite players when someone joins.") end
   row("End all passes","Revoke",function()homes104:FireServer("cancel98",n)end,C("FFAF98"))
   note("Revoking your passes leaves people already inside in place.")
  elseif inside then

   row("Front path","Exit  ›",function()homes104:FireServer("exit")end)
   row("Residence",inside)
   local mode=me:GetAttribute("Mode109")
   row("Access",mode)
   if mode=="Resident" then
    local locked=me:GetAttribute("Locked109")
    local guest=me:GetAttribute("Guest109")
    row("Invitations",locked and "Locked" or "Enabled",function()homes104:FireServer("lock")end)
    if guest then
     note("Visiting now  ·  @"..guest)
     row("End visit","Send home",function()homes104:FireServer("remove")end)
    elseif not locked then
     row("Cancel invite","Clear",function()homes104:FireServer("remove")end)
     note("Choose one guest. The invitation expires in 60 seconds.")
     for _,who in ipairs(Players:GetPlayers()) do
      if who~=me and not who:GetAttribute("Inside104") then
       row(who.Name:sub(1,17),"Invite",function()homes104:FireServer("invite",who.UserId)end)
      end
     end
    else note("Tap Locked to allow invitations. Only your chosen guest can enter.") end
   elseif mode=="Tour" then note("Free viewing for 60 seconds. Leave any time through the front door.") end

   note("Use the front door to leave. Temporary studios are released on exit.")
  elseif level==nil then
   row("Refresh keys","Retry",function()homes104:FireServer("sync")end)
   note("Waiting for your player profile.")
  elseif offer104 then
   local o=offer104
   row("Cancel","Back",function()offer104=nil render("Houses") end)
   row("Buy "..o[1],"B$"..o[3],function()
    if offer104~=o then return end
    offer104=nil homes104:FireServer("buy",o[2],o[3]) render("Houses")
   end)
   row("Wallet",money())
   note(o[2]==1 and "One bedroom, bathroom, lounge and kitchen. Pay once with B$." or "Three bedrooms, two baths and a display garage. This purchase unlocks Cedar only.")
   note("Tap Buy to confirm. Preview sessions reset when Studio stops.")
  else
   local inviter=me:GetAttribute("Invite109")
   if inviter then
    row("Visit home","Travel",function()homes104:FireServer("visit",inviter)end,C("75E3C3"))
    note("Invitation from @"..inviter)
    row("Stay in town","Decline",function()homes104:FireServer("decline")end)
   end
   local entries={
    [0]={"Harbour Flats","G2","Guest studio","Harbour district","86CFFF","203C67","Steel blue","Open studio with a sleeping nook, kitchen, lounge and separate bathroom.","Finish one market or café shift. Two temporary studios are shared by the server.",-93,73.5,"1 studio","1 bath","8 floors"},
    {"Willow","B3","Hill cottage","Ridge Drive","ACE8B7","1F5147","Natural oak","A private bedroom and bathroom beside a compact lounge and open kitchen.","This purchase unlocks Willow only.",112,496,"1 bed","1 bath","1 floor"},
    {"Cedar","B1","Modern residence","Central district","76E9D6","145163","Walnut & teal","Three bedrooms flank a central living space with a kitchen island, dining table and TV lounge.","Cedar has a display garage. Willow is sold separately.",-220,112.5,"3 beds","2 baths","Garage"},
    {"Solstice","B2","VIP villa","Ridge Drive","FFCC88","57375E","Dark wood & gold","Three bedrooms, a large kitchen and a private cinema room with two rows of seats.","Included with the Sunrise VIP pass. Access requires verified pass ownership.",-158,497,"3 beds","2 baths","Cinema"}
   }
   local function price(n)
    return n==1 and 750 or 8500
   end
   local function tag(n)
    if n==0 then return tostring(homes104:GetAttribute("Vacant") or 0).."/2 free" end
    if n==3 then return vip() and "VIP access" or "VIP only" end
    if owns1101(n) then return "Owned" end
    return n==1 and "B$750" or "B$8,500"
   end
   local function section(t)
    label(list,t,3,y,width-6,30,15,white,true) advance(34)
   end
   local function copy(t)
    local l=label(list,t,4,y,width-8,60,13,muted,false)
    l.TextWrapped=true l.TextTruncate=Enum.TextTruncate.None l.TextYAlignment=Enum.TextYAlignment.Top
    advance(63)
   end
   local function scene(p,n,x,y,scale)
    local a=entries[n]
    local f=box(p,x,y,120,85)
    make("UIScale",f,{Scale=scale})
    local function b(x,y,w,h,col,r) return box(f,x,y,w,h,C(col),r or 0) end
    b(77,4,31,31,"FFD697",16)
    b(1,33,40,41,"32675D",18)
    b(20,60,4,18,"503E3E")
    b(5,74,112,6,"0D2033",3)
    local floors=({[0]=4,1,1,2})[n]
    local ht=n==0 and 15 or 24
    for i=1,floors do
     local z=74-ht*i
     local left=(i>1 and 33 or 18)
     b(left,z,105-left,ht,"DFCBAD")
     b(left+5,z+3,98-left,ht-5,"22364A")
     for j=left+8,91,13 do b(j,z+4,8,ht-8,(i+j)%3==0 and "FFC67D" or "52808C") end
     b(left-5,z-3,114-left,4,"132437",1)
    end
    if n==1 then
     local roof=b(37,31,37,37,"99563A",2) roof.Rotation=45
     b(21,48,72,7,"99563A",2) b(32,55,46,19,"B5835F")
    end
    b(59,53,19,21,"915A39") b(63,56,11,18,"192D39")
    b(71,64,1,5,"FFC784")
    b(4,66,29,9,"4D916A",5) b(91,60,23,15,"397E63",8)
    b(56,75,25,4,"CDB996",1)
   end
   local function go(n)
    selected1093=n offer104=nil render("Houses")
   end
   local function map(n)
    local frame=box(list,0,y,width,169,C("142C3B"),17)
    local function X(z)return 9+(550-z)*(width-18)/1100 end
    local function Y(x)return 13+(x+340)*140/680 end
    local function rect(z,x,z2,x2,col,r)
     return box(frame,X(z),Y(x),X(z2)-X(z),Y(x2)-Y(x),C(col),r or 2)
    end
    rect(544,-327,-489,327,"24504D",10)
    rect(542,-315,425,311,"3B6455",8)
    rect(-488,-305,-541,302,"327093",5)
    rect(-78,150,-218,281,"448568",5)
    for _,z in ipairs({444,362,198,-51,-338,-485}) do
     box(frame,X(z)-2,Y(-308),4,Y(317)-Y(-308),C("112634"),2)
    end
    for _,x in ipairs({-310,-2,320}) do
     local z=x==-2 and 362 or 444
     box(frame,X(z),Y(x)-2,X(-485)-X(z),4,C("112634"),2)
    end
    local ring=box(frame,X(-338)-7,Y(-2)-7,14,14,C("367260"),7)
    outline(ring,C("112634"),3)
    local function dot(i)
     local a=entries[i] local x,z=Y(a[10]),X(a[11])
     local v=i==n and 17 or 7
     local pin=box(frame,z-v/2,x-v/2,v,v,i==n and C(a[5]) or C("9ABBBF"),10)
     outline(pin,ink,2)
     if i==n then
      box(pin,5,5,7,7,ink,5)
      local chip=box(frame,z+11,x-10,34,20,ink,7)
      label(chip,a[2],0,0,34,20,12,white,true,center)
     end
    end
    for i=0,3 do if n~=i then dot(i) end end dot(n)
    label(frame,"RIDGE",10,142,49,16,10,white,true)
    label(frame,"BEACH",width-67,142,54,16,10,white,true,right)
    advance(178)
   end
   local function stats(n)
    local tint=C(entries[n][5])
    local panel=box(list,0,y,width,75,C("162B42"),15)
    local caption=label(panel,"",13,6,width-26,25,14,white,true)
    local bar=box(panel,13,35,width-26,5,C("344761"),3)
    local fill=box(bar,0,0,0,5,tint,3)
    local foot=label(panel,"",13,43,width-26,24,12,muted)
    local function draw()
     local count,total=0,0
     for i=0,3 do
      local v=homes104:GetAttribute("Visitors1093_"..i) or 0
      total=total+v if i==n then count=v end
     end
     local pct=total>0 and count/total or 0
     caption.Text=count.." unique visitor"..(count==1 and "" or "s").."  ·  This server"
     fill.Size=U(math.floor((width-26)*pct),5)
     foot.Text=total>0 and (math.floor(pct*100+.5).."% of unique home visits") or "No visits yet"
    end
    draw()
    local connections={}
    for i=0,3 do connections[i]=homes104:GetAttributeChangedSignal("Visitors1093_"..i):Connect(draw) end
    panel.Destroying:Connect(function()for _,c in pairs(connections) do c:Disconnect() end end)
    advance(86)
   end
   if selected1093==nil then
    if address and addressNames[address] and owns1101(address) then
     row("Invite players",addressNames[address].."  ›",function()guestPage98=address render("Houses")end,C("8FE9D4"))
    end
    local tour=box(list,0,y,width,52,C("8CEED4"),15,function()go(2)end)
    tour.Name="Focus102"
    glyph(tour,"Houses",10,8,.73,ink)
    label(tour,"View homes in 3D   ›",52,0,width-60,52,16,ink,true,center)
    advance(62)
    local top=box(list,0,y,width,72,C("152A40"),16)
    label(top,"4 properties",13,5,width-130,32,19,white,true)
    label(top,money(),width-132,6,119,30,15,C("84ECD3"),true,right)
    label(top,(2-ownedCount).." to buy   ·   "..ownedCount.." owned   ·   1 guest   ·   1 VIP",13,36,width-24,26,12,muted,true)
    advance(83)
    for _,i in ipairs({2,1,0,3}) do
     local n=i local a=entries[n]
     local q=box(list,0,y,width,112,card,18,function()go(n)end)
     q.Name=a[1]
     gradient(q,C(a[6]),C("102035"),33)
     local tint=C(a[5])
     label(q,a[2].."   /   "..a[4],14,8,width-94,20,12,tint,true)
     label(q,a[1],14,28,width-113,29,19,white,true)
     label(q,a[3],14,55,width-107,19,13,white)
     local badge=box(q,14,79,94,24,tint,9)
     label(badge,tag(n),0,0,94,24,13,ink,true,center)
     scene(q,n,width-109,20,.82)
     label(q,"Details  ›",width-115,85,98,18,12,tint,true,right)
     advance(122)
    end
   else
    local n=selected1093 local a=entries[n] local tint=C(a[5])
    if n==1 or n==2 then
     local nav=box(list,0,y,width,46)
     local function changeLot(step)
      local order={2,1}
      local index=n==2 and 1 or 2
      go(order[((index-1+step)%2)+1])
     end
     for _,dir in ipairs({-1,1}) do
      local back=dir==-1
      local btn=box(nav,back and 0 or width-87,0,87,44,C("24435B"),14,function()changeLot(dir)end)
      btn.Name=back and "Back" or "Next"
      label(btn,back and "‹  Back" or "Next  ›",0,0,87,44,14,white,true,center)
     end
     label(nav,n==2 and "01  /  02" or "02  /  02",87,0,width-174,44,13,tint,true,center)
     advance(53)
     local hero=box(list,0,y,width,179,card,17)
     gradient(hero,C("6196AC"),C("F5CCA0"),90)
     local view=make("ViewportFrame",hero,{BackgroundTransparency=1,Size=D(1,1),Ambient=C("B8B5AD"),LightColor=C("FFF3D9"),LightDirection=V(.5,-1,-.7)})
     local cam=Instance.new("Camera") cam.FieldOfView=34 cam.Parent=view view.CurrentCamera=cam
     local function drawHouse()
      local models=homes104:WaitForChild("Walk1094",8)
      local template=models and models:WaitForChild(tostring(n),8)
      if not view.Parent then return end
      if not template then label(hero,"Preview unavailable",0,0,width,179,14,ink,true,center) return end
      template:Clone().Parent=view
      local distance=n==2 and 125 or 103
      local target=V(0,6,n==2 and 9 or 0)
      local goal=CFrame.lookAt(V(distance*.23,28,distance),target)
      cam.CFrame=CFrame.lookAt(V(-distance*.43,38,distance+15),target)
      if me:GetAttribute("Reduced102") then cam.CFrame=goal
      else tween:Create(cam,TweenInfo.new(.85,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{CFrame=goal}):Play() end
     end
     task.spawn(drawHouse)
     local tagBox=box(hero,10,10,96,25,ink,8)
     label(tagBox,a[2].."   /   "..(n==2 and "CEDAR" or "WILLOW"),0,0,96,25,11,white,true,center)
     advance(186)
     local identity=box(list,0,y,width,71,C(a[6]),15)
     label(identity,a[1],12,5,width-117,30,20,white,true)
     label(identity,tag(n),width-108,7,95,26,14,tint,true,right)
     label(identity,a[4].."   ·   "..a[3],12,34,width-20,28,12,white,true)
     advance(79)
    else
    local cover=box(list,0,y,width,120,card,19)
    gradient(cover,C(a[6]),C("142037"),25)
    label(cover,a[2].."   /   "..a[4],14,10,width-28,23,12,tint,true)
    label(cover,a[1],14,35,width-114,30,19,white,true)
    label(cover,a[3],14,65,width-111,22,13,white)
    label(cover,a[7],14,87,width-110,21,13,tint,true)
    scene(cover,n,width-111,27,.85)
    advance(131)
    end
    for i=1,3 do
     local w=(width-12)/3
     local chip=box(list,(i-1)*(w+6),y,w,37,C("20344A"),12)
     label(chip,a[11+i],0,0,w,37,13,white,true,center)
    end
    advance(49)
    local buy=(n==1 or n==2) and not owns1101(n)
    local function button(t,fn,primary)
     local q=box(list,0,y,width,52,primary and tint or C("213854"),15,fn)
     if primary then q.Name="Focus102" end
     label(q,t,0,0,width,52,15,primary and ink or white,true,center)
     advance(61)
    end
    if (n==1 or n==2) and owns1101(n) then
     button("Invite players",function()guestPage98=n render("Houses")end,false)
    end
    if buy then
     button("Buy for "..tag(n),function()offer104={a[1],n,price(n)} render("Houses")end,true)
     button("Preview exterior",function()homes104:FireServer("tour",n)end)
    elseif n==3 and not vip() then button("View VIP membership",function()render("VIP")end,true)
    else button(n==0 and ("Visit studio   ·   "..tag(0)) or "Travel to front door",function()homes104:FireServer("enter",n)end,true) end
    note((n==1 or n==2) and "Shared home. Only keyholders and invited guests can enter." or "Use the front door to enter your private interior.")
    section("Location   /   "..a[2])
    map(n)
    section("Popularity")
    stats(n)
    section("Inside "..a[1])
    note(a[7].."   ·   Expanded lounge")
    copy(a[8]) copy(a[9])
    button("All properties",function()go(nil)end)
   end
  end
 elseif page=="Profile" then


  local panel=box(list,0,0,width,88,card,19)
  local image=make("ImageLabel",panel,{Image="rbxthumb://type=AvatarHeadShot&id="..me.UserId.."&w=150&h=150",Position=U(10,10),Size=U(68,68),BackgroundColor3=ink})
  round(image,34)
  label(panel,me.DisplayName,91,14,width-99,34,18,white,true)
  label(panel,"@"..me.Name,91,47,width-99,22,13,muted)
  advance(96)
  row("Wallet",money()) row("Membership",vip() and "Sunrise VIP" or "Resident")
  row("Outfit",me:GetAttribute("PhoneLook10") or "Roblox avatar")
  row("Vehicle",me:GetAttribute("CarId") and "Active" or "Parked / none")
  row("Shift",tostring(me:GetAttribute("StockTarget") or "Off duty"))
 elseif page=="Settings" then
  local function volume(t,g)
   row(t,math.floor(g.Volume*100+.5).."%   ›",function()
    g.Volume=g.Volume<=.01 and 1 or math.max(0,g.Volume-.25) render(page)
   end)
  end
  local function cycle(key,choices)
   local i=table.find(choices,me:GetAttribute(key) or choices[1]) or 1
   me:SetAttribute(key,choices[i%#choices+1]) render(page)
  end
  local modes={"Auto","Performance","Balanced","Ultra"}
  local mode=me:GetAttribute("VisualMode102") or "Auto"
  local function setting(key,caption)
   row(caption,me:GetAttribute(key) and "On" or "Off",function()
    me:SetAttribute(key,not me:GetAttribute(key)) render(page)
   end)
  end
  row("Graphics",mode.."  ›",function()cycle("VisualMode102",modes)end)
  row("HUD size",(me:GetAttribute("HUD102") or "Default").."  ›",function()cycle("HUD102",{"Default","Compact","Large"})end)
  setting("Meter102","FPS monitor")
  setting("Reduced102","Reduce motion")
  note("Auto adjusts effects as frame rate changes. Ultra adds sunlight and stronger reflections.")
  volume("Music",groups.Music) volume("Weather audio",groups.Weather)
  row("Rain & snow FX",effects and "On" or "Off",function()
   effects=not effects me:SetAttribute("HidePrecip10",not effects) render(page)
  end)
  row("Shadows",lighting.GlobalShadows and "On" or "Off",function()me:SetAttribute("Shadow102",not lighting.GlobalShadows) render(page)end)
  row("Reset settings","Restore",function()
   effects=true me:SetAttribute("HidePrecip10",false)    for _,key in ipairs({"Meter102","Reduced102","HUD102","Shadow102","VisualMode102"}) do me:SetAttribute(key,nil) end
   groups.Music.Volume=1 groups.Weather.Volume=1 render(page)
  end)
  note("Tap volume to cycle in 25% steps. Settings last until you leave this server.")
 elseif page=="Weather" then
  forecastAt=os.clock()
  row("Outside",weather("Weather")) row("Next",weather("Next"))
  local ending=weather("Until")
  row("Changes in",type(ending)=="number" and ending>0 and math.ceil(math.max(0,ending-workspace:GetServerTimeNow())/60).." min" or "Preview")
  row("Weather options","Settings   ›",function()render("Settings")end)
 elseif page=="Outfits" then
  row("Roblox clothing","Free catalog  ›",function()render("Free catalog")end)
  row("Original avatar","Restore",function()request:FireServer("reset")end)
  note("Tap a look to wear it in town until respawn. VIP looks are exclusive to Sunrise.")
  for i,s in ipairs(looks) do
   local q=row(s[1],s[5] and (vip() and "Wear" or "VIP  ›") or "Free",function()choose(i)end,nil,60)
   sample(q,s)
  end
 elseif page=="Free catalog" then
  local kind=catKind
  row("Classic "..kind,"Switch to "..(kind=="Shirt" and "pants" or "shirts"),function()catKind=kind=="Shirt" and "Pants" or "Shirt" render(page)end)
  local field=make("TextBox",list,{Position=U(0,y),Size=U(width-85,48),BackgroundColor3=card,TextColor3=white,PlaceholderText="Free "..kind:lower().." asset ID",PlaceholderColor3=muted,Text="",Font=Enum.Font.GothamMedium,TextSize=14,ClearTextOnFocus=false})
  round(field,12)
  local wear=box(list,width-78,y,78,48,gold,13,function()
   if field.Text:match("^%d+$") then request:FireServer(kind,tonumber(field.Text)) else say("Enter a numeric clothing ID.") end
  end)
  label(wear,"Wear",0,0,78,48,15,ink,true,center) advance(56)
  note("Mix classic shirts and pants. Layered clothing may cover them. Your Roblox inventory stays unchanged.")
  local loading=label(list,"Checking free items…",8,y,width-12,35,14,white)
  task.spawn(function()
   local ok,items=pcall(catalog,kind)
   if pageId~=id then return end
   if not ok or #items==0 then loading.Text="No results. Try a free asset ID above." advance(40) return end
   loading:Destroy()
   for _,item in ipairs(items) do
    local q=row(item.name,"Wear",function()request:FireServer(kind,item.id)end,nil,58)
    make("ImageLabel",q,{Position=U(5,4),Size=U(46,46),BackgroundTransparency=1,Image="rbxthumb://type=Asset&id="..item.id.."&w=150&h=150"})
   end
  end)
 elseif page=="VIP" then
  local pass=hub:GetAttribute("Pass") or 0
  note("Sunrise VIP unlocks Solstice and four signature looks. One pass, no subscription.")
  if vip() then row("VIP active","Wardrobe  ›",function()render("Outfits")end)
  elseif pass>0 then
   row("Get Sunrise VIP","View price  ›",function()
    local ok=pcall(market.PromptGamePassPurchase,market,me,pass)
    if not ok then say("Purchase prompt unavailable.") end
   end)
   row("Already own it?","Refresh",function()request:FireServer("check")end)
  else row("VIP collection","Coming soon") end
  for i,s in ipairs(looks) do if s[5] then
   local q=row(s[1],vip() and "Wear" or "VIP",vip() and function()choose(i)end or nil,nil,60)
   sample(q,s)
  end end
 end
end
local function blocked()
 if me:GetAttribute("DrivingId") then return true end
 if not screen.Enabled or gui:FindFirstChild("SunriseWelcome985") then return true end
 for _,n in ipairs({"VehicleUI","ShiftUI","MarketUI","TownEmotes"}) do
  local g=gui:FindFirstChild(n)
  local m=g and g:FindFirstChild(n=="TownEmotes" and "Backdrop" or "Shade",true)
  if g and g.Enabled and m and m.Visible then return true end
 end
 local h=me.Character and me.Character:FindFirstChildOfClass("Humanoid")
 return not h or h.Health<=0
end
local function layout()
 local size=root.AbsoluteSize
 compact=size.Y<600
 W,H=compact and 310 or 338,compact and 520 or 650
 shell.Size=U(W,H) body.Size=U(W,H)
 scale.Scale=math.max(.01,math.min((size.Y-24)/H,(size.X-32)/W,1.12))
 if opened then render(current) end
end
local epoch=0
toggle=function(on)
 if on==nil then on=not opened end
 if on and blocked() then return end
 if on==opened then return end
 opened=on epoch=epoch+1 local stamp=epoch
 request:FireServer("hold",on)
 launcher.Visible=not on shade.Visible=on
 local away=UDim2.new(1,W*scale.Scale+40,.5,0)
 if on then
  shell.Position=away shell.Visible=true render("Home")
  animate(shell,{Position=UDim2.new(1,-14,.5,0)})
 else
  pageId=pageId+1
  animate(shell,{Position=away})
  task.delay(.26,function()if epoch==stamp then shell.Visible=false end end)
 end
end
layout()
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
input.InputBegan:Connect(function(k,used)
 if used or input:GetFocusedTextBox() then return end
 if k.KeyCode==Enum.KeyCode.P or k.KeyCode==Enum.KeyCode.ButtonY then toggle()
 elseif opened and (k.KeyCode==Enum.KeyCode.Backspace or k.KeyCode==Enum.KeyCode.ButtonB) then
  if current=="Home" then toggle(false) else render("Home") end
 end
end)
request.OnClientEvent:Connect(function(t)
 say(t)
 if opened and (current=="VIP" or current=="Profile") then render(current) end
end)
me.CharacterRemoving:Connect(function()toggle(false)end)
local old,holding={},{}
local function prop(ch,hand)
 local folder=make("Folder",ch,{Name="LocalPhone10"})
 local r6=hand.Name=="Right Arm"
 local base=F(-.11,r6 and -1.07 or -.29,-.14)*A(r6 and -1.19 or -1.85,.06,.12)
 local function part(size,offset,color)
  local rel=base*offset
  local p=make("Part",folder,{Name="Handset",CanCollide=false,CanTouch=false,CanQuery=false,Massless=true,CastShadow=false,Color=color,Size=size,Material=Enum.Material.SmoothPlastic,CFrame=hand.CFrame*rel})
  make("Weld",p,{Part0=hand,Part1=p,C0=rel})
 end
 part(V(.54,.98,.078),F(),C("16283A"))
 part(V(.48,.86,.012),F(0,0,.045),C("479DAF"))
 part(V(.19,.19,.032),F(.14,.34,-.05),C("455C6C"))
 part(V(.095,.095,.035),F(.14,.34,-.07),ink)
 local joints={}
 for _,j in ipairs(ch:GetDescendants()) do
  local name=j.Name:gsub("%s","")
  if name=="RightShoulder" or name=="RightElbow" or name=="Neck" then
   local basis
   if j:IsA("Motor6D") then basis=j.C0
   elseif j.ClassName=="AnimationConstraint" and j.Attachment0 then basis=j.Attachment0.CFrame end
   if basis then
    local rot=basis.Rotation
    local goal=name=="Neck" and A(-.21,-.12,0) or name=="RightElbow" and A(1.57,0,.16) or A(r6 and 1.34 or .59,.39,-.21)
    joints[j]=rot:Inverse()*goal*rot
   end
  end
 end
 return {folder=folder,joints=joints,k=0,hand=hand}
end
run.PreAnimation:Connect(function()
 for j,t in pairs(old) do if j.Parent then j.Transform=t end old[j]=nil end
end)
run.PreSimulation:Connect(function(dt)
 for ch,data in pairs(holding) do
  local h=ch:FindFirstChildOfClass("Humanoid")
  local on=ch.Parent and h and h.Health>0 and not h.SeatPart and data.hand.Parent and not ch:FindFirstChildOfClass("Tool") and not ch:GetAttribute("TownGesture") and ((ch==me.Character and opened) or (ch~=me.Character and ch:GetAttribute("PhoneHeld10")))
  data.k=math.clamp(data.k+dt*(on and 5 or -7),0,1)
  if data.k<=0 then
   data.folder:Destroy() holding[ch]=nil
  elseif not ch:GetAttribute("TownGesture") then
   for j,goal in pairs(data.joints) do
    if j.Parent then old[j]=j.Transform j.Transform=j.Transform:Lerp(goal,data.k*data.k*(3-2*data.k)) end
   end
  end
 end
end)
task.spawn(function()
 while screen.Parent do
  local busy=blocked()
  if busy and opened then toggle(false) end
  launcher.Visible=not busy and not opened
  if opened then
   if current=="Weather" and os.clock()-forecastAt>5 then render(current) end
   if timeLabel then timeLabel.Text=clock() end
   if skyLabel then skyLabel.Text=weather("Weather") end
  end
  for _,p in ipairs(Players:GetPlayers()) do
   local ch=p.Character
   if ch and not holding[ch] and ((p==me and opened) or (p~=me and ch:GetAttribute("PhoneHeld10"))) then
    local hand=ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
    local h=ch:FindFirstChildOfClass("Humanoid")
    if hand and h and h.Health>0 and (p==me or (workspace.CurrentCamera and (workspace.CurrentCamera.CFrame.Position-hand.Position).Magnitude<110)) and not h.SeatPart and not ch:GetAttribute("TownGesture") and not ch:FindFirstChildOfClass("Tool") then holding[ch]=prop(ch,hand) end
   end
  end
  task.wait(.15)
 end
end)
gui:SetAttribute("SunrisePhoneReady10",true)
print("[Phone 10.1] Portrait ready")

