local P=game.Players.LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local api=RS:WaitForChild("GroveShop")
local net=api:WaitForChild("Order")
local D=require(api:WaitForChild("Products"))
local theme=require(RS:WaitForChild("UITheme"))
local C=theme.Colours
local white,navy,orange,green,mute=C.Paper,C.Navy,C.Primary,C.Money,C.Muted
local mist=Color3.fromRGB(240,244,248)
local U=UDim2.fromOffset
local function make(t,parent,v)
 local o=Instance.new(t)
 for k,x in pairs(v) do o[k]=x end
 o.Parent=parent return o
end
local function box(parent,x,y,w,h,color,r)
 local o=make("Frame",parent,{Position=U(x,y),Size=U(w,h),BackgroundColor3=color,BorderSizePixel=0})
 theme.Round(o,r or 12)
 return o
end
local function text(parent,title,x,y,w,h,size,color,align)
 local o=make("TextLabel",parent,{Text=title,Position=U(x,y),Size=U(w,h),Font=theme.Font,TextSize=size,BackgroundTransparency=1,TextColor3=color or navy,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=align or Enum.TextXAlignment.Left})
 return o
end
local function button(parent,title,x,y,w,h,c,ink,fn)
 local o=make("TextButton",parent,{Position=U(x,y),Size=U(w,h),Text=title,Font=theme.Font,TextSize=15,BackgroundColor3=c,TextColor3=ink,BorderSizePixel=0})
 theme.Round(o,12) o.Activated:Connect(fn)
 return o
end
local gui=make("ScreenGui",P:WaitForChild("PlayerGui"),{Name="SunriseGroceries",ResetOnSpawn=false,DisplayOrder=85,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets})
local safe=make("Frame",gui,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local cart,rev,history,bag,cash=nil,0,{},{},nil
local page,section,index="","All",1
local lane=api:WaitForChild("Lane")
local staffed=false
local zone="Outside"
local pending,serial=false,0
local draw,open,update
local function send(...)
 if pending then return end
 pending=true serial=serial+1
 local nonce=serial
 net:FireServer(...)
 task.delay(1.4,function()
  if serial==nonce and pending then pending=false net:FireServer("sync") end
 end)
end
local function totals()
 local n,c=0,0
 for id,q in pairs(cart or {}) do n=n+q c=c+q*D.ById[id].Price end
 return n,c
end
local function money(v) return v and ("B$"..v) or "Loading" end
local function close() page="" draw() end
local shelves=require(api:WaitForChild("Shelf"))
local nearId,atDesk
local deskEvent=api:WaitForChild("DeskJobs")
local function busy()
 for _,name in ipairs({"MarketUI","ShiftUI"}) do
  local gui=P.PlayerGui:FindFirstChild(name)
  local safe=gui and gui:FindFirstChild("Safe")
  local layer=safe and safe:FindFirstChild("Shade")
  if layer and layer.Visible then return true end
 end
 return false
end
local function action(allowShelf)
 if busy() then return end
 if pending or page~="" or P:GetAttribute("StockTarget") or zone=="Outside" then return end
 if atDesk then cash=P:GetAttribute("Money") open("Desk")
 elseif nearId then if allowShelf==true then send("pick",rev,nearId) end
 elseif zone=="Carts" and not cart then send("take")
 elseif cart then open("Review")
 else send("history") end
end
local chip=button(safe,"",0,0,246,46,navy,white,action)
chip.AnchorPoint=Vector2.new(.5,1) chip.Position=UDim2.new(.5,0,1,-12)
local badge=box(chip,5,5,36,36,orange,10)
local glyph=text(badge,"E",0,0,36,36,18,navy,Enum.TextXAlignment.Center)
local caption=text(chip,"",49,0,189,46,15,white,Enum.TextXAlignment.Center)
local edge=make("UIStroke",chip,{Color=white,Transparency=.6,Thickness=1.2})
chip.TextSize=1
local sum=button(safe,"",0,0,176,37,white,navy,function() if cart and page=="" then open("Review") end end)
sum.AnchorPoint=Vector2.new(.5,1) sum.Position=UDim2.new(.5,0,1,-64)
chip.Visible=false sum.Visible=false
local note=box(safe,0,0,278,38,C.Mint)
note.AnchorPoint=Vector2.new(.5,1) note.Position=UDim2.new(.5,0,1,-106) note.Visible=false
local msg=text(note,"",6,0,266,38,14,green,Enum.TextXAlignment.Center)
local count=0
local function notify(s)
 count=count+1 local v=count
 msg.Text=s note.Visible=true task.delay(2,function() if v==count then note.Visible=false end end)
end
local shade=make("TextButton",safe,{Text="",AutoButtonColor=false,BackgroundColor3=navy,BackgroundTransparency=.44,Size=UDim2.fromScale(1,1),Visible=false})
local modal=box(shade,0,0,400,320,white,20)
modal.AnchorPoint=Vector2.new(.5,.5) modal.Position=UDim2.fromScale(.5,.5)
local scroll=0
local status=""
local right=Enum.TextXAlignment.Right
local center=Enum.TextXAlignment.Center
local function step(row,id,q,x)
 local function set(n)
  if not pending and n>=0 and n<=99 and n~=q then send("set",rev,id,n) end
 end
 button(row,"−",x,9,40,42,white,navy,function() set(q-1) end)
 local field=make("TextBox",row,{Position=U(x+41,8),Size=U(42,44),Text=tostring(q),Font=theme.Strong,TextSize=17,TextColor3=navy,BackgroundTransparency=1,ClearTextOnFocus=true})
 field.FocusLost:Connect(function()
  local n=tonumber(field.Text)
  field.Text=tostring(q)
  if n and n%1==0 and n>=0 and n<=99 then set(n) end
 end)
 button(row,"+",x+84,9,40,42,orange,navy,function() set(q+1) end)
end
local function icon(row,item)
 local ink=Color3.fromHex(item.Tint)
 local tile=box(row,8,9,42,42,white,11)
 if item.Section=="Drinks" then
  box(tile,16,5,10,9,navy,3) box(tile,11,11,20,26,ink,6) box(tile,11,19,20,9,C.Peach,2)
 elseif item.Section=="Fruit" then
  box(tile,8,12,26,24,ink,12) box(tile,20,5,12,7,green,5).Rotation=-25
 elseif item.Section=="Meat" then
  box(tile,6,10,30,22,navy,6).Rotation=-10 box(tile,9,13,24,16,ink,8).Rotation=-10
  for i=0,2 do box(tile,14+6*i,17,2,8,C.Peach,1).Rotation=18 end
 else box(tile,5,11,32,20,ink,9) for i=0,2 do box(tile,12+7*i,12,3,9,white,2).Rotation=24 end end
end
open=function(kind)
 page=kind scroll=0 status="" draw()
 local scale=make("UIScale",modal,{Scale=.96})
 game:GetService("TweenService"):Create(scale,theme.Motion,{Scale=1}):Play()
end
draw=function()
 shade.Visible=page~=""
 modal:ClearAllChildren()
 if not shade.Visible then return end
 local w=math.min(535,safe.AbsoluteSize.X-14)
 local h=math.min(510,safe.AbsoluteSize.Y-14)
 modal.Size=U(w,h)
 local buying=page=="Shop" or page=="Review"
 local title=({Desk="Customer care",Guide="Store guide",Shop="Sunrise Market",Review="Check your cart",History="My receipts",Receipt="Receipt",Bag="My groceries"})[page]
 text(modal,title,16,4,w-162,43,18,navy)
 text(modal,money(cash),w-155,4,97,43,15,green,right)
 button(modal,"×",w-49,5,41,40,mist,navy,close)
 local y=50
 if page=="Shop" then
  local tabs={"All","Fruit","Meat","Drinks","Bakery"}
  local width=(w-24)/5
  for j,t in ipairs(tabs) do
   local b=button(modal,t,12+(j-1)*width,50,width-3,37,t==section and navy or mist,t==section and white or navy,function() section=t open("Review") end)
   b.TextSize=w<380 and 12 or 14
  end
  y=92
 end
 local list=make("ScrollingFrame",modal,{Position=U(10,y),Size=U(w-20,h-y-78),BorderSizePixel=0,BackgroundTransparency=1,ScrollBarThickness=3,ScrollBarImageColor3=mute,CanvasSize=U(0,0),ScrollingDirection=Enum.ScrollingDirection.Y})
 local width=w-26
 local pos=0
 local function row()
  local r=box(list,2,pos,width,60,mist)
  pos=pos+66 return r
 end
 local n,cost=totals()
 local foot=h-53
 if page=="Desk" or page=="Guide" then
  local function line(s,hue)
   local t=text(list,s,10,pos,width-20,46,15,hue or navy)
   t.TextWrapped=true t.TextTruncate=Enum.TextTruncate.None
   pos=pos+47
  end
  if page=="Desk" then
   line("Hi, I’m Mia. How can I help you today?",green)
   button(list,"Cashier  •  Part time  •  B$15/order",3,pos,width-6,46,C.Mint,green,function()
    if cart then status="Return or pay for your cart first" draw() return end
    close() lane:FireServer("Apply")
   end)
   pos=pos+52
   button(list,"Supermarket guide   ›",3,pos,width-6,46,mist,navy,function() open("Guide") end)
   pos=pos+52
   button(list,"Receipts and groceries   ›",3,pos,width-6,46,mist,navy,function() close() send("history") end)
   pos=pos+52
  else
   line("Look for the item name and price. Press E or tap to buy one immediately.")
   line("Prefer one payment? Take a cart near ENTRY. Each tap adds one item.")
   line("Fruit is on the left, meat in the middle and drinks on the right.")
   line("Rear wall • Bakery, Pantry, Chilled and Home. Look for the shelf price.")
   line("Use 01 for self-checkout. Stand between the tills beside 02 for cashier service.")
   line("Stocking starts at the crates. Customer service starts near the tills.")
  end
  button(modal,"Apply for work   •   PT / FT",12,foot,w-24,42,orange,navy,function()
   if not shelves.desk(api.Origin.Value:PointToObjectSpace(P.Character and P.Character:FindFirstChild("HumanoidRootPart") and P.Character.HumanoidRootPart.Position or api.Origin.Value.Position)) then close() notify("Come back to Mia") return end
   if cart then notify("Return your cart or pay first") status="Pay or return your cart first" draw() return end
   close() deskEvent:FireServer()
  end)
 elseif buying or page=="Bag" then
  for _,item in ipairs(D.Items) do
   local id=item.Id
   local quantity=(page=="Bag" and bag[id]) or (cart or {})[id] or 0
   if page=="Bag" then quantity=bag[id] or 0 end
   if (page=="Shop" and (section=="All" or section==item.Section)) or (page~="Shop" and quantity>0) then
    local r=row()
    local x=10
    if width>=340 then icon(r,item) x=58 end
    text(r,item.Name,x,4,width-x-137,25,15,navy)
    text(r,money(item.Price)..(quantity>0 and ("  × "..quantity.."   "..money(quantity*item.Price)) or " each"),x,29,width-x-131,26,13,green)
    if buying then step(r,id,quantity,width-131) else text(r,"× "..quantity,width-107,0,90,60,17,green,right) end
   end
  end
  if buying then
   if page=="Shop" then
    button(modal,"Return cart",12,foot,111,42,mist,C.Warning,function() open("Return") end)
    button(modal,"Cart ("..n..")   "..money(cost),130,foot,w-142,42,orange,navy,function() open("Review") end)
   else
    button(modal,"Return",12,foot,78,42,mist,C.Warning,function() open("Return") end)
    local pay=zone=="Checkout" and cost>0 and cash and cash>=cost
    button(modal,(staffed and "Join 02   " or "Pay   ")..money(cost),97,foot,w-109,42,pay and orange or mist,navy,function()
     if pay and staffed then close() lane:FireServer("Join",rev) elseif pay then send("pay",rev) else status=cost==0 and "Cart empty" or zone~="Checkout" and "Stand at Pay Here" or "Check balance" draw() end
    end)
   end
  else button(modal,"View receipts",12,foot,w-24,42,orange,navy,function() open("History") end) end
 elseif page=="History" then
  for j,receipt in ipairs(history) do
   local b=button(list,os.date("!%d %b   %H:%M UTC",receipt.at).."     "..money(receipt.total).."   ›",2,pos,width,48,mist,navy,function() index=j open("Receipt") end)
   pos=pos+54
  end
  button(modal,"My groceries",12,foot,w-24,42,C.Mint,green,function() open("Bag") end)
 elseif page=="Receipt" and history[index] then
  local rec=history[index]
  text(list,"SUNRISE  /  "..os.date("!%d %b %Y   %H:%M UTC",rec.at),8,0,width-16,28,14,mute) pos=32
  for _,line in ipairs(rec.lines) do
   text(list,line.name.." × "..line.n.." @ "..money(line.price),8,pos,width-102,34,14,navy)
   text(list,money(line.price*line.n),width-91,pos,82,34,15,green,right) pos=pos+36
  end
  button(modal,"Paid "..money(rec.total).."    •    All receipts",12,foot,w-24,42,C.Mint,green,function() open("History") end)
 elseif page=="Return" then
  text(list,"Return cart and clear unpaid items?",2,0,width,55,15,navy,center) pos=60
  button(modal,"Keep",12,foot,96,42,mist,navy,function() open("Review") end)
  button(modal,"Return",116,foot,w-128,42,C.Warning,white,function() send("return",rev) end)
 end
 if pos==0 then text(list,"Nothing here yet",0,0,width,50,15,mute,center) end
 list.CanvasSize=U(0,pos)
 list.CanvasPosition=Vector2.new(0,math.clamp(scroll,0,math.max(0,pos-(h-y-78))))
 list:GetPropertyChangedSignal("CanvasPosition"):Connect(function() scroll=list.CanvasPosition.Y end)
 local hint=status~="" and status or (buying and (page=="Review" and zone~="Checkout" and "Visit Pay Here to pay" or "Tap a quantity to type 0–99") or (api:GetAttribute("Town") and "Sunrise Market" or "Practice • resets when you leave"))
 text(modal,hint,8,h-77,w-16,22,13,status~="" and C.Warning or mute,center)
end
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
net.OnClientEvent:Connect(function(t)
 pending=false serial=serial+1
 cart,rev,history,bag,cash=t.cart,t.rev,t.history,t.bag,t.cash
 status=t.info or ""
 if t.page=="toast" then notify(t.info or "Updated")
 elseif t.page=="paid" then index=1 open("Receipt")
 elseif t.page=="history" then open("History")
 elseif t.page=="browse" then section="All" open("Review")
 elseif t.page=="close" then close() notify(t.info)
 elseif not cart and (page=="Shop" or page=="Review" or page=="Return") then close()
 else draw() end
end)
api:WaitForChild("ShowReceipts").Event:Connect(function() send("history") end)
local input=game:GetService("UserInputService")
local origin=api:WaitForChild("Origin")
local locate=shelves.locate
-- One projected button shared by all products.
local floatGui=make("ScreenGui",P.PlayerGui,{Name="GroveShelfTag",DisplayOrder=86,ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local pointer=box(floatGui,0,0,7,7,orange,4)
pointer.AnchorPoint=Vector2.new(.5,.5)
pointer.Visible=false
make("UIStroke",pointer,{Color=white,Thickness=1.5})
local tag=box(floatGui,0,0,164,48,navy,13)
tag.Visible=false
tag.AnchorPoint=Vector2.new(.5,1)
tag.BackgroundTransparency=.04
make("UIStroke",tag,{Color=white,Thickness=1,Transparency=.64})
local stem=box(tag,0,0,10,10,navy,2)
stem.AnchorPoint=Vector2.new(.5,.5)
stem.Rotation=45
local key=box(tag,7,7,34,34,orange,10)
local k=text(key,"E",0,0,34,34,18,navy,Enum.TextXAlignment.Center)
local name=text(tag,"",49,3,110,22,14,white)
local detail=text(tag,"",49,23,110,21,13,C.Mint)
local tap=make("TextButton",tag,{Size=UDim2.fromScale(1,1),Text="",BackgroundTransparency=1,AutoButtonColor=false,ZIndex=4})
local shown,pressed,wasCart
local function clearTag()
 shown=nil
 tag.Visible=false
 pointer.Visible=false
end
local function tagAction()
 if not shown or shown~=nearId or wasCart~=(cart~=nil) or atDesk or pending or page~="" or busy() or P:GetAttribute("StockTarget") then return end
 local c=P.Character
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if not root or shelves.nearest(origin.Value:PointToObjectSpace(root.Position))~=shown then return end
 action(true)
end
tap.InputBegan:Connect(function(inp)
 if inp.UserInputType==Enum.UserInputType.Touch or inp.UserInputType==Enum.UserInputType.MouseButton1 then pressed=shown end
end)
tap.Activated:Connect(function()
 if pressed==shown then tagAction() end
 pressed=nil
end)
local function shelfRender()
 if not nearId or atDesk or page~="" or zone=="Outside" or busy() or P:GetAttribute("StockTarget") then clearTag() return end
 local cam=workspace.CurrentCamera
 local root=P.Character and P.Character:FindFirstChild("HumanoidRootPart")
 if not cam or not root then clearTag() return end
 local frame=origin.Value
 local localPos=frame:PointToObjectSpace(root.Position)
 local slot=locate(localPos)
 if not slot or slot.id~=nearId then clearTag() return end
 local item=D.ById[nearId]
 local y=slot.z< -37 and 4.55 or ({Fruit=3.75,Meat=2.91,Drinks=4.14,Bakery=4.47})[item.Section] or 3
 local pos=frame:PointToWorldSpace(Vector3.new(slot.x,y,slot.z))
 local pt,visible=cam:WorldToViewportPoint(pos)
 if not visible or pt.Z<=0 then clearTag() return end
 local vp=cam.ViewportSize
 local x=math.clamp(pt.X,math.min(91,vp.X*.5),math.max(vp.X-91,vp.X*.5))
 local below=pt.Y<96
 tag.Position=U(x,below and pt.Y+64 or pt.Y-16)
 stem.Position=U(82+math.clamp(pt.X-x,-65,65),below and 1 or 47)
 pointer.Position=U(pt.X,pt.Y)
 if shown~=nearId or wasCart~=(cart~=nil) then
  shown=nearId
  wasCart=cart~=nil
  name.Text=item.Name
  detail.Text=(cart and "Add" or "Buy").."   ·   "..money(item.Price)
  k.Text=input.TouchEnabled and "Tap" or "E"
  k.TextSize=input.TouchEnabled and 13 or 18
  key.BackgroundColor3=cart and C.Mint or orange
  pointer.BackgroundColor3=key.BackgroundColor3
 end
 tag.Visible=true pointer.Visible=true
end
game:GetService("RunService").RenderStepped:Connect(shelfRender)

input.InputBegan:Connect(function(k,used)
 if used then return end
 if k.KeyCode==Enum.KeyCode.E then
  if nearId and not atDesk then tagAction() elseif chip.Visible then action() end elseif k.KeyCode==Enum.KeyCode.X and page~="" then close() end
end)
do
 local card=box(safe,0,0,334,137,navy,17)
 card.AnchorPoint=Vector2.new(.5,1) card.Position=UDim2.new(.5,0,1,-10) card.Visible=false
 local scale=make("UIScale",card,{Scale=1})
 local function size() scale.Scale=math.min(1,(safe.AbsoluteSize.X-10)/334) end
 safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(size) size()
 local head=text(card,"",15,5,304,25,13,orange)
 local body=text(card,"",15,30,304,27,17,white)
 local sub=text(card,"",15,57,304,22,13,C.Mint)
 local buttons=make("Frame",card,{Position=U(10,85),Size=U(314,43),BackgroundTransparency=1})
 local scan
 input.InputBegan:Connect(function(k,used)
  if not used and k.KeyCode==Enum.KeyCode.E and scan and card.Visible and page=="" then scan() end
 end)
 lane.OnClientEvent:Connect(function(role,d,n)
  if role=="Note" then
   if card.Visible then sub.Text=d else notify(d) end
   return
  end
  scan=nil buttons:ClearAllChildren()
  if role=="End" then card.Visible=false if page=="" and d then notify(d) end return end
  close() card.Visible=true note.Visible=false
  local id=type(d)=="table" and d.id
  local function add(i,num,title,act,val)
   local w=318/num
   local function fire() lane:FireServer(act,id,val) end
   local b=button(buttons,title,(i-1)*w,0,w-5,42,(act=="Cancel" or act=="Quit") and mist or orange,navy,fire)
   b.TextSize=14
   return fire,b
  end
  head.Text="SUNRISE   /   LANE 02"
  if role=="Idle" then
   body.Text=d sub.Text=n.." / 5 complete     •     B$15 per order"
   add(1,1,"End shift","Quit") return
  elseif role=="Wait" then
   body.Text="In line   •   "..money(d) sub.Text="Stay beside the belt until your turn"
   add(1,1,"Cancel","Cancel") return
  end
  local staff=role=="Staff"
  head.Text=staff and ("02   /   "..d.name.."     •     "..d.done.."/5 served") or "YOUR ORDER   /   LANE 02"
  body.Text="Total   "..money(d.amount)
  sub.Text="Waiting for payment"
  if d.stage=="Scan" then
   body.Text=d.desc sub.Text="Line "..d.index.." of "..d.count.."    •    Total "..money(d.amount)
   if staff then
    local fire,b=add(1,2,"Rolling…","Scan")
    b.Active=false b.BackgroundColor3=mist
    task.delay(.76,function()
     if b.Parent then b.Text="E    Scan" b.Active=true b.BackgroundColor3=orange scan=fire end
    end)
   end
  elseif d.stage=="Tender" then
   if not staff then
    sub.Text="Choose payment to authorise this total"
    add(1,3,"Card","Card") add(2,3,"Cash","Cash")
   else sub.Text="Customer choosing card or cash" end
  elseif d.stage=="Card" then
   sub.Text="Card presented • awaiting approval"
   if staff then add(1,2,"Accept card","Accept") end
  else
   sub.Text="Cash received   "..money(d.paid).."    •    Return change"
   if staff then
    for j,v in ipairs(d.choices) do add(j,4,money(v),"Give",v) end
   else sub.Text="Tendered "..money(d.paid).."   •   Change due "..money(d.paid-d.amount) end
  end
  local num=staff and (d.stage=="Change" and 4 or d.stage=="Tender" and 1 or 2) or (d.stage=="Tender" and 3 or 1)
  add(num,num,staff and "Quit" or "Cancel",staff and "Quit" or "Cancel")
 end)
end

local visual,shownRev
local function loadBasket()
 if not visual or shownRev==rev then return end
 shownRev=rev
 for _,part in ipairs(visual:GetChildren()) do if part.Name=="Groceries" then part:Destroy() end end
 local slot=0
 for _,item in ipairs(D.Items) do
  local q=(cart or {})[item.Id] or 0
  for j=1,math.min(q,2) do
   if slot>=9 then return end
   local p=make("Part",visual,{Name="Groceries",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Color=Color3.fromHex(item.Tint),Material=Enum.Material.SmoothPlastic})
   local height=item.Section=="Drinks" and 1.6 or item.Section=="Meat" and .42 or .74
   if item.Section=="Fruit" then p.Shape=Enum.PartType.Ball end
   p.Size=Vector3.new(.74,height,.74)
   p:SetAttribute("Slot",Vector3.new((slot%3-1)*.8,height/2-.18,(math.floor(slot/3)-1)*.91))
   slot=slot+1
  end
 end
end
local template=api:WaitForChild("Cart")
local function hide()
 if visual then visual:Destroy() visual=nil shownRev=nil end
end
-- origin declared above the shelf projection
local elapsed=0
game:GetService("RunService").Heartbeat:Connect(function(dt)
 elapsed=elapsed+dt
 if elapsed<.04 then return end
 elapsed=0
 local c=P.Character
 local root=c and c:FindFirstChild("HumanoidRootPart")
 local f=origin.Value
 local p=root and f:PointToObjectSpace(root.Position)
 local use=p and api:GetAttribute("Staffed")==true and math.abs(p.X-16.15)<=2.35 and math.abs(p.Z+7.4)<4.2 or false
 if use~=staffed then staffed=use if page=="Review" then draw() end end
 local newZone=p and D.Zone(p) or "Outside"
 if zone~=newZone then zone=newZone if page=="Review" then draw() end end
 chip.Visible=zone~="Outside" and page==""
 if zone=="Outside" then hide() sum.Visible=false nearId=nil atDesk=false if page=="Desk" or page=="Guide" then close() end return end
 local parked=false
 if cart then
  local look=f:VectorToObjectSpace(root.CFrame.LookVector)*Vector3.new(1,0,1)
  
if look.Magnitude<.01 then look=Vector3.new(0,0,-1) end
local x,y,best
local old=visual and f:PointToObjectSpace(visual.Position)
local function free(u,v,r)
 if math.abs(u)>29-r or v<.5+r or v>37.9-r then return false end
 local function hits(cx,cy,w,h)
  return math.abs(u-cx)<w+r and math.abs(v-cy)<h+r
 end
 return not (hits(-2,4.3,4.8,2.2) or hits(26.4,25,2,2) or hits(-24.8,5.5,4,2.8)
  or hits(6.4,7.4,2.2,4.25) or hits(20.7,7.4,2.2,4.25)
  or hits(-15,23.6,2.9,7.5) or hits(0,23.6,2.9,7.5)
  or hits(15,23.6,2.9,7.5))
end
for i=0,15 do
 local dir=CFrame.Angles(0,i*math.pi/8,0)*look.Unit
 local q=p+dir*3.55
 local mid=p+dir*1.775
 if free(q.X,-q.Z,2.45) and free(mid.X,-mid.Z,.35) then
  local score=dir:Dot(look)
  if old then score=score-.045*(q-old).Magnitude end
  if not best or score>best then
   best,x,y=score,q.X,-q.Z
  end
 end
end
if not best then
 parked=true
 if old then x,y=old.X,-old.Z else x,y=-16,6 end
end
do
if not visual then visual=template:Clone() visual.Parent=workspace end
   local center=Vector3.new(x,template.Size.Y*.5+.03,-y)
   visual.CFrame=f*CFrame.lookAt(center,center+look)
   loadBasket()
   for _,part in ipairs(visual:GetChildren()) do
    if part.Name=="Groceries" then part.CFrame=visual.CFrame*CFrame.new(part:GetAttribute("Slot")) end
   end
  end
 else hide() end
 local n,cost=totals()
 local prefix=""
 local active=P:GetAttribute("StockTarget") or P:GetAttribute("GroveCashier") or P:GetAttribute("LaneBuyer")
 local ready=zone~="Outside" and page=="" and not active and not busy()
 nearId=ready and shelves.nearest(p) or nil
 atDesk=ready and shelves.desk(p) or false
 local item=nearId and D.ById[nearId]
 chip.Visible=ready and (atDesk or (not item and (zone=="Carts" or cart~=nil)))
 sum.Visible=ready and cart~=nil
 sum.Position=UDim2.new(.5,0,1,chip.Visible and -64 or -12)
 sum.Text="Cart  "..n.."   •   "..money(cost).."   ›"
 if atDesk then chip.Text=prefix.."Mia  •  Customer service"
 elseif item then chip.Text=prefix..(cart and "Add " or "Buy ")..item.Name.."   "..money(item.Price)
 elseif zone=="Carts" and not cart then chip.Text=prefix.."Take cart"
 elseif zone=="Checkout" then chip.Text=prefix.."Pay here   "..money(cost)
 else chip.Text=prefix..(parked and "Cart parked" or "Review cart") end
 caption.Text=chip.Text
 chip.Text=""
 chip.BackgroundColor3=cart and item and green or navy
 badge.BackgroundColor3=item and C.Peach or orange
 glyph.Text=input.TouchEnabled and "+" or "E"
 if input.TouchEnabled and not item then glyph.Text="›" end
end)

