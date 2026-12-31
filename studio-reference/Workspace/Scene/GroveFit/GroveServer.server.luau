local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local api=RS:WaitForChild("GroveShop")
local net=api:WaitForChild("Order")
local catalog=require(api.Products)
local world=api:GetAttribute("Town")
local Data
if world then
 Data=require(game.ServerScriptService.Services.PlayerData)
 local prices=require(RS.ItemConfig)
 for _,item in ipairs(catalog.Items) do
  assert(prices.ById[item.Id] and prices.ById[item.Id].Price==item.Price,"Price mismatch for "..item.Id)
 end
end
local anchor=script.Parent.Datum
if api.Origin then api.Origin.Value=anchor.CFrame end
local shelves=require(api.Shelf)
local sessions={}
local function place(p)
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if not root or not h or h.Health<=0 or h.SeatPart then return "Outside" end
 return catalog.Zone(anchor.CFrame:PointToObjectSpace(root.Position))
end
local function clear(s)
 if s.owner then s.owner:SetAttribute("GroveCart",nil) end
 s.cart=nil s.rev=s.rev+1
end
local function send(p,s,page,message)
 local cash,history,bag
 if world then
  cash=Data.GetBalance(p)
  history=Data.GroveHistory(p)
  bag=Data.GetInventory(p)
 else
  cash,history,bag=s.cash,s.history,s.bag
 end
 net:FireClient(p,{page=page,info=message,cart=s.cart,rev=s.rev,cash=cash,history=history or {},bag=bag or {}})
end
local function collect(s)
 local lines,total={},0
 for _,item in ipairs(catalog.Items) do
  local n=s.cart[item.Id]
  if n then
   total=total+n*item.Price
   table.insert(lines,{name=item.Name,n=n,price=item.Price})
  end
 end
 return {at=os.time(),lines=lines,total=total}
end
local function buy(p,s)
 local receipt=collect(s)
 if receipt.total<=0 then return false,"Your cart is empty" end
 if world then return Data.GrovePurchase(p,s.cart,receipt) end
 if receipt.total>s.cash then return false,"Not enough B$" end
 for id,n in pairs(s.cart) do if (s.bag[id] or 0)+n>99 then return false,"Bag limit reached" end end
 for id,n in pairs(s.cart) do s.bag[id]=(s.bag[id] or 0)+n end
 s.cash=s.cash-receipt.total
 table.insert(s.history,1,receipt)
 if #s.history>20 then table.remove(s.history) end
 return true
end
net.OnServerEvent:Connect(function(p,action,rev,id,n,...)
 if p.Parent~=Players or type(action)~="string" or #action>12 or select("#",...)~=0 then return end
 local s=sessions[p]
 if not s then
  s={cash=2000,history={},bag={},rev=0,nextCall=0}
  sessions[p]=s
  p.CharacterRemoving:Connect(function() clear(s) end)
 end
 local now=os.clock()
 if now<s.nextCall then return end
 s.nextCall=now+.09
 local z=place(p)
 if s.cart and z=="Outside" then clear(s) end
 if action=="history" or action=="sync" then
  if rev==nil and id==nil and n==nil then send(p,s,action) end
  return
 end
 if z=="Outside" then return send(p,s,"close","Cart returned at exit") end
 if p:GetAttribute("LaneBuyer") then return end
 if p:GetAttribute("GroveCashier") or p:GetAttribute("StockTarget") then return send(p,s,"close","Finish your shift first") end
 if action=="pick" then
  if type(id)~="string" or #id>32 or not catalog.ById[id] or n~=nil or rev~=s.rev then return send(p,s,"sync") end
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not root or shelves.nearest(anchor.CFrame:PointToObjectSpace(root.Position))~=id then
   return send(p,s,"toast","Move closer to the product")
  end
  local item=catalog.ById[id]
  if s.cart then
   local q=(s.cart[id] or 0)+1
   if q>99 then return send(p,s,"toast","Cart limit reached") end
   s.cart[id]=q s.rev=s.rev+1
   return send(p,s,"toast",item.Name.."  × "..q.." in cart")
  end
  s.rev=s.rev+1
  local one={cart={[id]=1}}
  local receipt=collect(one)
  local ok,reason=Data.GrovePurchase(p,one.cart,receipt)
  return send(p,s,"toast",ok and (item.Name.."  •  −B$"..item.Price.."  •  Bag") or reason)
 end
 if action=="take" and not s.cart and rev==nil and id==nil and n==nil and z=="Carts" then
  s.owner=p p:SetAttribute("GroveCart",true) s.cart={} s.rev=s.rev+1
  return send(p,s,"toast","Cart ready  •  Pick any item")
 end
 if not s.cart or type(rev)~="number" or rev~=s.rev then return send(p,s,"sync") end
 if action=="set" then
  if type(id)~="string" or #id>32 or not catalog.ById[id] or type(n)~="number" or not (n>=0 and n<=99 and n%1==0) then return end
  if not s.cart[id] then return send(p,s,"sync") end
  s.cart[id]=n>0 and n or nil s.rev=s.rev+1
  send(p,s,"update")
 elseif action=="pay" and id==nil and n==nil then
  if z~="Checkout" then return send(p,s,"update","Visit either checkout to pay") end
  local ok,msg=buy(p,s)
  if ok then clear(s) send(p,s,"paid") else send(p,s,"update",msg) end
 elseif action=="return" and id==nil and n==nil then
  clear(s) send(p,s,"close","Cart returned")
 end
end)
Players.PlayerRemoving:Connect(function(p) sessions[p]=nil end)
local lane=api:WaitForChild("Lane")
local fixtures=script.Parent:WaitForChild("Sunrise36")
local Rig=require(game.ServerScriptService.Services.GroveRig)
local Tween=game:GetService("TweenService")
local function point(p)
 if not p or p.Parent~=Players then return end
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if r and h and h.Health>0 and not h.SeatPart then return anchor.CFrame:PointToObjectSpace(r.Position) end
end
local function inside(p,x,w)
 local q=point(p)
 return q and math.abs(q.X-x)<=w and math.abs(q.Z+7.4)<4.2 and q.Y>.5 and q.Y<6.7
end
local function ping(b,speed)
 local sound=Instance.new("Sound")
 sound.SoundId="rbxasset://sounds/electronicpingshort.wav" sound.PlaybackSpeed=speed
 sound.Volume=.33 sound.RollOffMaxDistance=29 sound.RollOffMinDistance=7
 sound.Parent=b sound:Play() game:GetService("Debris"):AddItem(sound,3)
end
local guests=Instance.new("Folder") guests.Name="LaneGuests" guests.Parent=fixtures
for _,door in ipairs({fixtures.Entry,fixtures.Exit}) do
 local x=door.Name=="Entry" and -16 or 14
 local closed,seen={},{}
 for _,b in ipairs(door:GetChildren()) do if b:GetAttribute("Slide") then closed[b]=b.CFrame end end
 task.spawn(function()
  local opened,untilTime=false,0
  while task.wait(.1) do
   local now=os.clock()
   local function sense(r)
    if not r then return end
    local v=anchor.CFrame:PointToObjectSpace(r.Position)
    if math.abs(v.X-x)>6 or math.abs(v.Z)>8 or math.abs(v.Y-3)>4 then return end
    untilTime=now+.85
    local a=seen[r] or {last=0}
    seen[r]=a a.time=now
    if math.abs(v.Z)>.32 then
     local side=v.Z<0 and -1 or 1
     if a.side and a.side~=side and math.abs(v.X-x)<5 and math.abs(v.Z)<3.8 and now-a.last>1.3 then
      a.last=now
      ping(door.Sensor,side<0 and 1 or 1.38)
      task.delay(.18,ping,door.Sensor,side<0 and 1.55 or .88)
     end
     a.side=side
    end
   end
   for _,p in ipairs(Players:GetPlayers()) do sense(p.Character and p.Character:FindFirstChild("HumanoidRootPart")) end
   for _,folder in ipairs({guests,workspace.GroveWork:FindFirstChild("Customers")}) do
    for _,m in ipairs(folder:GetChildren()) do sense(m:FindFirstChild("Buyer")) end
   end
   for r,a in pairs(seen) do if now-a.time>.3 then seen[r]=nil end end
   if opened~=(now<untilTime) then
    opened=not opened
    for b,home in pairs(closed) do
     Tween:Create(b,TweenInfo.new(opened and .36 or .53,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=home*CFrame.new(opened and b:GetAttribute("Slide")*4.88 or 0,0,0)}):Play()
    end
   end
  end
 end)
end
local function parcel(item)
 local p=Instance.new("Part")
 p.Name=item.Name p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
 p.Color=Color3.fromHex(item.Tint)
 p.Size=Vector3.new(.87,.85,.76)
 if item.Section=="Fruit" then p.Shape=Enum.PartType.Ball p.Size=Vector3.new(.85,.85,.85)
 elseif item.Group=="Drinks" or item.Id=="beans" then p.Shape=Enum.PartType.Cylinder p.Size=Vector3.new(1.24,.85,.85)
 elseif item.Section=="Meat" then p.Size=Vector3.new(1.3,.42,.96) end
 for _,face in ipairs({Enum.NormalId.Right,Enum.NormalId.Left,Enum.NormalId.Top}) do
  local g=Instance.new("SurfaceGui") g.Face=face g.CanvasSize=Vector2.new(300,170) g.Parent=p
  local t=Instance.new("TextLabel") t.BackgroundColor3=Color3.fromHex("FFF2D4") t.Size=UDim2.fromScale(.86,.48)
  t.Position=UDim2.fromScale(.07,.26) t.Font=Enum.Font.GothamBold t.TextScaled=true t.Text=item.Name t.Parent=g
 end
 local function at(z,a) return anchor.CFrame*CFrame.new(20.7,3.09+p.Size.Y/2,z)*CFrame.Angles(a,0,0) end
 p.CFrame=at(-10.7,0) p.Parent=fixtures
 local roll=p.Shape~=Enum.PartType.Block
 task.spawn(function()
  for i=1,5 do
   if not p.Parent then return end
   local t=Tween:Create(p,TweenInfo.new(.14,Enum.EasingStyle.Linear),{CFrame=at(-10.7+i*1.054,roll and i*2.51 or 0)})
   t:Play() t.Completed:Wait()
  end
  if p.Parent then ping(p,1.91) end
 end)
 return p
end
local worker,order,waiting,done,away,nextGuest
local token=0
local rates={}
local function emit(p,...)
 if p and p.Parent==Players then lane:FireClient(p,...) end
end
local function buyerSpot(p) return inside(p,16.15,2.35) end
local function staffSpot() return inside(worker,25.45,2.65) end
local function good(o)
 return not o.p or (buyerSpot(o.p) and sessions[o.p]==o.s and o.s.rev==o.rev and o.s.cart and not o.p:GetAttribute("StockTarget"))
end
local function release(o,msg)
 if not o then return end
 if o.box then o.box:Destroy() end
 if o.g then
  local g=o.g
  if o.arrived then task.spawn(function() pcall(Rig.walk,g,true) Rig.remove(g) end) else Rig.remove(g) end
 end
 if o.p then o.p:SetAttribute("LaneBuyer",nil) emit(o.p,"End",msg) end
end
local browsing
local function stop(msg)
 if browsing then local g=browsing.g browsing=nil Rig.remove(g) end
 release(order,"Lane closed • cart kept") release(waiting,"Lane closed • cart kept")
 order,waiting=nil,nil
 if worker then worker:SetAttribute("GroveCashier",nil) emit(worker,"End",msg) end
 worker=nil api:SetAttribute("Staffed",false)
end
local function reset(msg)
 release(order,msg) order=nil nextGuest=os.clock()+1.5
 emit(worker,"Idle",msg,done)
end
local function advance(o,stage)
 token=token+1 o.id=token o.stage=stage o.limit=os.clock()+45
 local line=o.lines[o.index]
 local desc=line and (line.item.Name.."  ×"..line.q.."   /   B$"..line.item.Price*line.q) or ""
 local info={id=o.id,stage=stage,name=o.p and o.p.DisplayName or "Shopper",amount=o.total,
  count=#o.lines,index=o.index,desc=desc,paid=o.paid,done=done,choices=o.choices,method=o.method}
 if stage=="Scan" then
  o.ready=os.clock()+.73 o.box=parcel(line.item)
 end
 emit(worker,"Staff",info) emit(o.p,"Buyer",info)
end
local function tender(o,m)
 o.method=m
 if m=="Card" then advance(o,"Card") return end
 o.paid=(math.floor(o.total/10)+1)*10
 if o.p and (Data.GetBalance(o.p) or 0)<o.paid then o.paid=o.total end
 local c=o.paid-o.total
 o.choices={c,c+2,c>=3 and c-3 or c+5}
 for i=3,2,-1 do local k=math.random(i) o.choices[i],o.choices[k]=o.choices[k],o.choices[i] end
 advance(o,"Change")
end
local function complete(o)
 if not good(o) then return reset("Order expired") end
 if o.p then
  local ok,why=buy(o.p,o.s)
  if not ok then return reset(why or "Sale declined") end
  clear(o.s) send(o.p,o.s,"paid")
 end
 local paid,why=Data.Credit(worker,15)
 done=done+1
 local msg=paid and "Sale complete   +B$15" or ("Pay failed • "..tostring(why))
 reset(msg)
 if done>=5 then stop(paid and "Shift complete • 5 orders" or msg) end
end
local function build(p,s)
 local o={p=p,s=s,rev=s.rev,index=1,lines={},total=0,limit=os.clock()+65}
 for _,v in ipairs(catalog.Items) do
  local q=s.cart[v.Id]
  if q then table.insert(o.lines,{item=v,q=q}) o.total=o.total+q*v.Price end
 end
 return o
end
-- Sunrise 3.6.1 • shoppers are independent of the register until called
local function itinerary()
 local stops={}
 local function go(x,z,id,dx,dz)
  table.insert(stops,{x=x,z=z,id=id,dx=dx,dz=dz})
 end
 local function aisle(j,side)
  local x=(j-1)*15+side*5.1
  local k=math.random(0,3)
  go(x,-18.2-3.6*k,1+j*4+k,-side,0)
 end
 local first=math.random(0,1)
 local side=math.random(2)==1 and -1 or 1
 local x=(first-1)*15+side*5.1
 go(-16,-13.85)
 go(x,-13.85)
 aisle(first,side)
 go(x,-34.4)
 local rear=math.random(13,24)
 go(rear==13 and -16 or catalog.Wall[rear-13],-34.4,rear,0,-1)
 local last=math.random(first+1,2)
 local edge=last==2 and -1 or 1
 local y=(last-1)*15+edge*5.1
 go(y,-34.4)
 aisle(last,edge)
 go(y,-13.85)
 go(12.4,-13.85)
 return stops
end
local function carry(g,name,color,x,y,z,w,h,d)
 local b=Instance.new("Part")
 b.Name=name b.Color=Color3.fromHex(color) b.Size=Vector3.new(w,h,d)
 b.CanCollide=false b.CanTouch=false b.CanQuery=false b.Massless=true
 local offset=CFrame.new(x,y,z)
 b.CFrame=g.root.CFrame*offset
 local joint=Instance.new("Weld")
 joint.Part0=g.root joint.Part1=b joint.C0=offset joint.Parent=b
 b.Parent=g.model
 return joint
end
local function move(g,target)
 if g.removed then return false end
 local p=g.root.Position
 local dist=(target-p).Magnitude
 if dist<.05 then return true end
 local aim=CFrame.lookAt(p,target)
 for _,j in ipairs(g.joints) do
  j[4]=Tween:Create(j[1],TweenInfo.new(.28,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),
   {C0=j[2]*CFrame.Angles(.33*j[3],0,0)})
  j[1].C0=j[2]*CFrame.Angles(-.33*j[3],0,0)
  j[4]:Play()
 end
 g.root.CFrame=aim
 g.move=Tween:Create(g.root,TweenInfo.new(dist/7,Enum.EasingStyle.Linear),{CFrame=CFrame.lookAt(target,target+target-p)})
 g.move:Play()
 g.move.Completed:Wait()
 if g.removed then return false end
 for _,j in ipairs(g.joints) do j[4]:Cancel() j[4]=nil j[1].C0=j[2] end
 return true
end
local function npc()
 local f=anchor.CFrame
 local function pos(x,z) return (f*CFrame.new(x,2.63,z)).Position end
 local start=pos(-16,-4)
 local g=Rig.new(guests,"Shopper",{CFrame=CFrame.new(start)*CFrame.new(-1.25,-.94,-14)},1,math.random(100))
 g.root.CFrame=CFrame.lookAt(start,pos(-16,-10))
 local b={g=g,cart={},status="Shopping in the aisles"}
 browsing=b
 if not order then emit(worker,"Idle",b.status,done) end
 task.spawn(function()
  local ok,why=pcall(function()
   carry(g,"Basket","136256",0,-.63,-1.08,1.85,.46,.98)
   carry(g,"Rim","FFAD40",0,-.37,-1.08,1.91,.08,1.04)
   for _,side in ipairs({-1,1}) do carry(g,"Handle","152C3D",side*.88,-.25,-1.08,.08,.34,.1) end
   local n=0
   for _,v in ipairs(itinerary()) do
    if browsing~=b or not move(g,pos(v.x,v.z)) then return end
    if v.id then
     local a=catalog.Items[v.id]
     n=n+1
     g.root.CFrame=CFrame.lookAt(g.root.Position,pos(v.x+v.dx,v.z+v.dz))
     b.status="Picking "..a.Name.."  •  "..n.."/3"
     if not order then emit(worker,"Idle",b.status,done) end
     task.wait(.35)
     if browsing~=b then return end
     local j=carry(g,a.Name,a.Tint,0,.48,-2.42,.47,.62,.51)
     if a.Section=="Fruit" then j.Part1.Shape=Enum.PartType.Ball end
     Tween:Create(j,TweenInfo.new(.42,Enum.EasingStyle.Sine),{C0=CFrame.new((n-2)*.56,-.13,-1.08)}):Play()
     task.wait(.55)
     if browsing~=b then return end
     b.cart[a.Id]=1
    end
   end
   if browsing~=b then return end
   b.ready=true b.status="Ready at the end of the aisle"
   g.root.CFrame=CFrame.lookAt(g.root.Position,pos(16.6,-7.5))
  end)
  if not ok and browsing==b then
   warn("Shopping route",why) browsing=nil Rig.remove(g) nextGuest=os.clock()+3
  end
 end)
end
local function callShopper()
 local b=browsing
 local g=b.g
 browsing=nil
 local o=build(nil,b)
 o.g=g order=o
 local f=anchor.CFrame
 local function pos(x,z) return (f*CFrame.new(x,2.63,z)).Position end
 g.route={pos(14,6),pos(14,-2),pos(16.6,-7.5)}
 emit(worker,"Idle","Coming to the till",done)
 task.spawn(function()
  if not move(g,pos(16.6,-13.85)) or not move(g,g.route[3]) or order~=o then return end
  g.root.CFrame=CFrame.lookAt(g.route[3],pos(20.7,-7.5))
  o.arrived=true
  advance(o,"Scan")
 end)
end
lane.OnServerEvent:Connect(function(p,act,id,value)
 local now=os.clock()
 if p.Parent~=Players or now<(rates[p] or 0) then return end
 rates[p]=now+.12
 if act=="Apply" then
  if p==worker then return end
  if worker or p:GetAttribute("StockTarget") or p:GetAttribute("GroveCart") or not shelves.desk(point(p)) or not Data.GetBalance(p) then
   return emit(p,"Note","Lane occupied or unavailable • finish shopping and shifts first")
  end
  worker=p done=0 away=now+45 nextGuest=now
  p:SetAttribute("GroveCashier",true) api:SetAttribute("Staffed",true)
  return emit(p,"Idle","Stand on the green mat at till 02",0)
 end
 if p==worker and act=="Quit" then return stop("Shift ended") end
 if act=="Join" then
  local s=sessions[p]
  if waiting and waiting.p==p or order and order.p==p or p==worker then return end
  if not worker or not s or not s.cart or s.rev~=id or not next(s.cart) or not buyerSpot(p) or waiting or p:GetAttribute("StockTarget") then
   return emit(p,"Note","Stand beside till 02 or use self-checkout at 01")
  end
  waiting=build(p,s) p:SetAttribute("LaneBuyer",true)
  return emit(p,"Wait",waiting.total)
 end
 if act=="Cancel" and waiting and waiting.p==p then release(waiting,"Order cancelled") waiting=nil return end
 local o=order
 if not o then return end
 if act=="Cancel" and o.p==p then return reset("Order cancelled") end
 if not o.stage or o.id~=id or not staffSpot() or not good(o) or now>o.limit then return end
 if p==worker then
  if act=="Scan" and o.stage=="Scan" and now>=o.ready then
   o.box:Destroy() o.box=nil
   if o.index<#o.lines then o.index=o.index+1 advance(o,"Scan")
   elseif o.p then advance(o,"Tender")
   else tender(o,math.random(2)==1 and "Card" or "Cash") end
  elseif act=="Accept" and o.stage=="Card" then complete(o)
  elseif act=="Give" and o.stage=="Change" then
   if value==o.paid-o.total then complete(o) else emit(p,"Note","Check the change again") end
  end
 elseif o.p==p and o.stage=="Tender" and (act=="Cash" or act=="Card") then tender(o,act) end
end)
Players.PlayerRemoving:Connect(function(p)
 rates[p]=nil
 if p==worker then stop("Shift ended") end
end)
task.spawn(function()
 while task.wait(.22) do
  local now=os.clock()
  if waiting and (not good(waiting) or now>waiting.limit) then release(waiting,"Queue cancelled") waiting=nil end
  if worker then
   if not point(worker) or worker:GetAttribute("StockTarget") or now>away then stop("Shift ended • left lane")
   elseif order and (not good(order) or now>order.limit) then reset("Order expired")
   elseif staffSpot() then
    away=now+14
    if not order then
     if waiting then order=waiting waiting=nil advance(order,"Scan")
     elseif browsing and browsing.ready then callShopper() end
    end
    if not browsing and now>nextGuest and done+(order and 1 or 0)<5 then npc() end
   end
  end
 end
end)

while task.wait(.15) do
 for p,s in pairs(sessions) do
  if s.cart and (place(p)=="Outside" or p:GetAttribute("StockTarget")) then clear(s) send(p,s,"close","Cart returned at exit") end
 end
end

