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

-- StarterPlayer > StarterPlayerScripts > MarketHUD. No client-side money writes.
local P=game:GetService("Players").LocalPlayer
local R=game:GetService("ReplicatedStorage")
local TS=game:GetService("TweenService")
local Input=game:GetService("UserInputService")
local T=require(R:WaitForChild("UITheme"))
local C,M=T.Colours,T.Market
local D=require(R:WaitForChild("ItemConfig"))
local remote=R:WaitForChild("MarketEvent")
local gui=P:WaitForChild("PlayerGui")
local off=UDim2.fromOffset
local money=T.Money
local floor=math.floor
local function node(class,parent,name,props)
    local a=Instance.new(class)
    a.Name=name
    for k,v in pairs(props or {}) do a[k]=v end
    a.Parent=parent
    return a
end
local function move(a,x,y,w,h)
    a.Position=off(x,y)
    a.Size=off(w,h)
    return a
end
local function box(p,n,x,y,w,h,color,r,k)
    local a=move(node(k or "Frame",p,n,{BorderSizePixel=0}),x,y,w,h)
    if color then a.BackgroundColor3=color else a.BackgroundTransparency=1 end
    if r then T.Round(a,r) end
    return a
end
local function txt(p,n,s,x,y,w,h,size,col,left)
    local a=move(T.Text(p,n,s,size,col or M.Ink),x,y,w,h)
    a.TextWrapped=false
    a.Font=T.Strong
    if left then a.TextXAlignment=Enum.TextXAlignment.Left end
    return a
end
local function tween(a,info,props)
    TS:Create(a,info,props):Play()
end
local function outline(a,col,width)
    return node("UIStroke",a,"Border",{Color=col,Thickness=width or 1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function scaleAt(a)
    a.AnchorPoint=Vector2.new(0.5,0.5)
    a.Position=off(a.Position.X.Offset+a.Size.X.Offset/2,a.Position.Y.Offset+a.Size.Y.Offset/2)
    return node("UIScale",a,"Pulse",{Scale=1})
end
local function button(p,n,s,x,y,w,h,bg,fg,fn,size)
    local b=box(p,n,x,y,w,h,bg,math.min(15,h/3),"TextButton")
    b.Text=""
    b.AutoButtonColor=false
    if s~="" then txt(b,"Label",s,3,0,w-6,h,size or 16,fg) end
    local pulse=scaleAt(b)
    local function zoom(v) tween(pulse,M.Snap,{Scale=v}) end
    b.MouseEnter:Connect(function() if Input.MouseEnabled then zoom(1.025) end end)
    b.MouseLeave:Connect(function() zoom(1) end)
    b.MouseButton1Down:Connect(function() zoom(0.94) end)
    b.MouseButton1Up:Connect(function() zoom(1) end)
    b.Activated:Connect(function() zoom(1) fn() end)
    return b
end

-- Original illustrations on a 64-unit grid, including a grounding shadow.
local hex=Color3.fromHex
local function icon(p,id,x,y,size)
    local item=D.ById[id]
    local tint=item and hex(item.Tint) or M.Accent
    local base=box(p,"Icon",x,y,64,64)
    node("UIScale",base,"DrawScale",{Scale=size/64})
    local function f(x1,y1,w,h,c,r,rot)
        local b=box(base,"Part",x1,y1,w,h,c,r or 4)
        b.Rotation=rot or 0
        return b
    end
    local white,navy,leaf,red=C.Paper,M.Ink,hex("37AD73"),hex("F45953")
    local crust=hex("BD632D")
    local gold=hex("FFBB55")
    local function shine(x1,y1) f(x1,y1,5,9,white,4,30).BackgroundTransparency=0.22 end
    if id=="bag" then
        f(19,6,26,26,navy,12) f(24,11,16,22,M.Accent,8)
        f(9,21,46,37,navy,11) f(14,23,36,28,white,8)
        f(21,34,22,5,navy,3) f(24,32,5,9,navy,2)
        return
    elseif id=="cart" then
        f(9,10,12,5,navy,3) f(16,12,6,30,navy,2,-12)
        f(19,19,38,19,navy,6) f(21,39,32,5,navy,3)
        for i=0,1 do f(22+i*21,47,9,9,navy,5) end
        f(26,25,24,4,M.Accent,2)
        return
    end
    f(11,53,42,7,M.Ink,4).BackgroundTransparency=0.88
    if id=="apple" then
        f(29,7,5,17,hex("715038"),3,-17) f(32,5,18,10,leaf,8,-29)
        f(11,19,42,37,hex("C33342"),18)
        f(9,16,28,36,red,15,-12) f(27,16,28,36,red,15,12)
        f(19,26,26,25,red,10) shine(16,22)
        elseif id=="suntart" then
        f(5,27,54,28,crust,11) f(6,18,52,27,gold,14)
        f(10,16,44,23,white,12)
        for i=0,2 do f(13+i*12,14+5*(i%2),13,13,tint,7) end
        f(30,8,16,7,leaf,5,-24)
    elseif id=="coffee" or id=="sunlatte" or id=="sunmocha" then
        f(36,23,23,22,tint,10) f(38,27,16,14,C.Paper,7)
        f(9,18,38,35,tint,12) f(9,16,38,11,navy,6)
        f(13,18,30,6,crust,3) f(18,32,19,7,white,5)
        for i=1,2 do f(9+i*12,4,4,10,M.Slate,3,20) end
    elseif id=="bread" or id=="bun" then
        f(5,17,54,35,crust,14,-9) f(6,13,51,33,gold,13,-9)
        f(6,19,29,31,hex("DC8439"),12) f(10,22,22,25,hex("FFF0BE"),10)
        for i=1,3 do f(20+i*8,18-i*2,5,13,crust,4,-25) end
    elseif id=="sandwich" or id=="toastie" then
        f(5,33,54,18,crust,10) f(5,32,54,15,gold,9)
        f(6,31,52,8,red,5) f(1,26,62,9,leaf,5,-5)
        f(6,14,53,16,gold,10,-3)
        for i=0,2 do f(16+i*12,17,5,3,white,2,-25) end
    elseif id=="milk" then
        f(16,13,32,42,hex("569CC5"),5) f(16,14,25,39,white,3)
        f(16,14,32,10,tint,3) f(17,8,30,7,M.Ink,2)
        f(16,41,25,12,tint,2) f(23,27,11,11,hex("4793D3"),6)
    elseif item and item.Art=="Bottle" then
        f(24,9,16,16,tint,5) f(17,16,30,40,tint,10)
        f(16,27,32,17,white,4) f(22,5,20,9,navy,3)
        f(26,30,12,12,tint,6)
        if id=="juice" then f(32,28,8,4,leaf,2,-25) end
        shine(22,18)
    elseif item and item.Art=="Fruit" then
 f(11,17,42,38,tint,19) f(30,7,18,9,leaf,5,-28)
elseif item and item.Art=="Meat" then
 f(5,14,54,38,navy,7) f(10,18,44,30,tint,12)
 for i=1,3 do f(11+9*i,25,3,16,white,2,15) end
elseif id=="cap" then

        f(9,13,43,34,tint,17) f(11,36,46,12,navy,6,5)
        f(26,11,9,6,navy,3) f(31,21,11,11,white,6)
        f(23,35,38,8,gold,5,6)
    else
        if id=="hoodie" then f(17,4,30,25,navy,16) end
        f(7,16,19,19,tint,5,30) f(38,16,19,19,tint,5,-30)
        f(17,14,30,41,tint,6) f(24,10,16,11,white,6)
        if id=="hoodie" then
            f(22,39,20,10,navy,4)
            for i=0,1 do f(26+9*i,18,3,14,white,2) end
        else
            f(33,26,9,8,C.Peach,3) f(18,48,28,3,C.Peach,2)
        end
    end
    return base
end
local screen=node("ScreenGui",gui,"MarketUI",{ResetOnSpawn=false,DisplayOrder=8,
    ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local sound=node("Sound",screen,"Receipt",{SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=0.23})
local safe=node("Frame",screen,"Safe",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local shade=node("Frame",safe,"Shade",{Size=UDim2.fromScale(1,1),BackgroundColor3=M.Ink,
    BackgroundTransparency=0.36,Active=true,Visible=false,BorderSizePixel=0,ZIndex=4})
local panel=box(shade,"Panel",0,0,500,300,C.Paper,23)
local shadow=box(shade,"Shadow",0,0,500,300,C.Shadow,23)
shadow.BackgroundTransparency=0.55
panel.ZIndex=2
local top=box(panel,"Header",0,0,1,1)
local middle=box(panel,"Content",0,0,1,1)
local bottom=box(panel,"Footer",0,0,1,1)
local cafe=false
local mode,group,sort="","All",1
local bag,cart,stars={}, {}, {}
local ticket,center,prompt,waiting,notice,oldWallet
local w,h,compact,shownMoney=0,0,false,0
local render,changeMode,changeQty,submit,close,openBag
local qtyMarks={}
local last,reviewAfter=-2,0
local function totals(map)
    local n,c=0,0
    for _,a in ipairs(D.Items) do
        local q=map[a.Id] or 0
        n,c=n+q,c+q*a.Price
    end
    return n,c
end
local function units(n) return n==1 and "1 item" or n.." items" end
local dock=button(safe,"Bag","",0,0,96,52,C.Paper,nil,function() openBag() end)
do
 local phoneButton=dock
 local gui10=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
 local event10=Instance.new("BindableEvent")
 event10.Name="Phone10_Bag"
 local function sync10() event10:SetAttribute("Available",phoneButton.Visible) end
 sync10() phoneButton:GetPropertyChangedSignal("Visible"):Connect(sync10)
 event10.Event:Connect(function()
  if not phoneButton.Visible then return end
  openBag()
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

dock.AnchorPoint=Vector2.new(1,0)
dock.Position=UDim2.new(1,-12,0,12)
outline(dock,M.Line)
local mark=box(dock,"Mark",7,7,38,38,M.Accent,12)
icon(mark,"bag",3,3,32)
txt(dock,"Caption","Bag",47,0,44,52,17)
local function toast(s,err)
    if notice then notice:Destroy() end
    local width=math.min(306,safe.AbsoluteSize.X-20)
    local a=box(safe,"Toast",0,0,width,44,err and C.Warning or C.Money,16)
    a.ZIndex=15
    a.AnchorPoint=Vector2.new(0.5,0)
    a.Position=UDim2.new(0.5,0,0,-50)
    txt(a,"Message",s,9,0,width-18,44,15,C.Paper)
    tween(a,M.Lift,{Position=UDim2.new(0.5,0,0,10)})
    notice=a
    task.delay(1.9,function()
        if notice==a then notice=nil a:Destroy() end
    end)
end
close=function()
    if prompt and prompt.Parent then prompt.Enabled=true end
    if oldWallet and oldWallet.Parent then oldWallet.Enabled=true end
    oldWallet,prompt,ticket,center,waiting=nil,nil,nil,nil,nil
    mode,cart="",{}
    shade.Visible=false
    dock.Visible=true
    if notice then notice:Destroy() notice=nil end
end
local function send(kind)
    if waiting or os.clock()-last<0.2 then return end
    local key={}
    waiting=key
    last=os.clock()
    if kind=="Bag" then remote:FireServer(kind) else
        remote:FireServer("Checkout",cart,ticket)
        render()
    end
    task.delay(6,function()
        if waiting==key then
            close()
            toast("No reply. Check your bag before retrying.",true)
        end
    end)
end
openBag=function() if mode=="" then send("Bag") end end
-- A single transient badge travels from the selected tile to the cart.
local flying
local function fly(source)
    if flying then flying:Destroy() end
    local a=source.AbsolutePosition
    local b=bottom.Cart.AbsolutePosition
    local o=shade.AbsolutePosition
    local token=box(shade,"AddOne",0,0,38,32,M.Accent,14)
    token.ZIndex=9
    token.AnchorPoint=Vector2.new(0.5,0.5)
    token.Position=off(a.X-o.X+source.AbsoluteSize.X/2,a.Y-o.Y+source.AbsoluteSize.Y/2)
    txt(token,"Plus","+1",0,0,38,32,15,M.Ink)
    flying=token
    tween(token,T.Motion,{Position=off(b.X-o.X+bottom.Cart.AbsoluteSize.X/2,b.Y-o.Y+21)})
    task.delay(0.21,function() if flying==token then flying=nil token:Destroy() end end)
end
local function fill(id)
    local q=cart[id] or 0
    local data=qtyMarks[id]
    if not data then return end
    data.bubble.Visible=q>0
    data.amount.Text="×"..q
    data.line.Color=q>0 and M.Accent or M.Line
    data.line.Thickness=q>0 and 2.5 or 1
end
local function drawFooter()
    bottom:ClearAllChildren()
    local n,total=totals(cart)
    local y=h-56
    local function foot(id,text,x,width,bg,fg,fn)
        return button(bottom,id,text,x,y,width,46,bg,fg,fn,16)
    end
    if mode=="Cart" then
        local left=floor((w-36)*0.35)
        foot("Back",w<398 and "Back" or "Back to shop",14,left,M.Mist,M.Ink,function() changeMode("Shop") end)
        local label=waiting and "Paying…" or ("Pay  "..money(total))
        local valid=total>0 and total<=shownMoney and not waiting
        if n==0 then label="Cart is empty" elseif total>shownMoney then label="Short by "..money(total-shownMoney) end
        foot("Pay",label,22+left,w-left-36,valid and M.Accent or M.Mist,valid and M.Ink or (total>shownMoney and C.Warning or M.Slate),
            function() if valid then submit() end end)
    elseif not ticket then
        local count=totals(bag)
        txt(bottom,"Count",units(count),18,y,w-162,46,16,M.Slate,true)
        foot("Receipts","Receipts",w-138,124,M.Accent,M.Ink,function()
 close()
 game:GetService("ReplicatedStorage").GroveShop.ShowReceipts:Fire()
end)

    else
        local left=floor((w-36)*0.34)
        local dest=mode=="Shop" and "Bag" or "Shop"
        foot("Switch",dest=="Bag" and "My bag" or "Shop",14,left,M.Mist,M.Ink,function() changeMode(dest) end)
        local width=w-36-left
        local b=foot("Cart","",22+left,width,M.Accent,M.Ink,function() changeMode("Cart") end)
        local ic=width>235
        if ic then icon(b,"cart",12,6,34) end
        local start=ic and 52 or 8
        local split=floor((width-start)*0.50)
        txt(b,"Count","Cart ("..n..")",start,0,split,46,17)
        txt(b,"Total",money(total),start+split,0,width-start-split-6,46,17)
        box(b,"Divider",start+split,12,2,22,M.Ink,1).BackgroundTransparency=0.78
    end
end
changeQty=function(a,d)
    if waiting then return end
    local id=a.Id
    local q=(cart[id] or 0)+d
    if q+(bag[id] or 0)>D.StackLimit then toast("Limit reached for "..a.Name,true) return end
    cart[id]=q>0 and q or nil
    if mode=="Cart" then render(true) return end
    fill(id)
    fly(qtyMarks[id].card)
    drawFooter()
    local s=bottom.Cart.Pulse
    s.Scale=0.95
    tween(s,M.Bounce,{Scale=1})
end
submit=function()
    if not waiting and ticket and mode=="Cart" and os.clock()>=reviewAfter then send("Checkout") end
end
local order={"Default","A-Z","Price","Owned"}
local function drawHeader()
    top:ClearAllChildren()
    local small=w<470
    local cartMode=mode=="Cart"
    local x=14
    if not small then
        local badge=box(top,"Badge",x,9,40,40,M.Accent,13)
        if mode=="Shop" then
            box(badge,"Shop",8,14,24,19,M.Ink,4)
            box(badge,"Door",13,19,8,13,C.Paper,2)
            for i=0,4 do box(badge,"Awning",5+6*i,8,6,10,i%2==0 and C.Paper or C.Warning,3) end
        else icon(badge,cartMode and "cart" or "bag",3,3,34) end
        x=x+51
    end
    local heading=mode=="Shop" and (cafe and (w<345 and "Café" or "Sunrise Café") or (w<345 and "Sunrise" or "Sunrise Market")) or (cartMode and "Your cart" or "My bag")
    local wallet=small and 94 or 132
    local px=w-62-wallet
    txt(top,"Heading",heading,x,1,px-x-5,54,small and 19 or 23,M.Ink,true)
    local balance=box(top,"Balance",px,10,wallet,38,C.Mint,14)
    txt(balance,"Cash",money(shownMoney),5,0,wallet-10,38,17,C.Money)
    local quit=button(top,"Close","",w-53,7,44,44,M.Rose,C.Warning,function() if not waiting then close() end end)
    for _,rot in ipairs({45,-45}) do box(quit,"Slash",12,20,20,4,C.Warning,2).Rotation=rot end
    if cartMode then
        local n,total=totals(cart)
        local after=shownMoney-total
        txt(top,"Summary",units(n).."   /   "..money(total),16,52,w/2-17,32,15,M.Ink,true)
        txt(top,"After",after>=0 and (money(after).." left") or "Not enough B$",w/2,52,w/2-16,32,15,after>=0 and C.Money or C.Warning)
        return
    end
    local size=small and 49 or 92
    local tabs=cafe and mode=="Shop" and {"All","Food","Drinks"} or {"All","Food","Drinks","Clothes","Home"}
    local step=(w-28-size-6)/#tabs
    for i,key in ipairs(tabs) do
        local active=key==group
        button(top,key,key,14+(i-1)*step,56,step-3,44,active and M.Ink or M.Mist,active and C.Paper or M.Slate,function()
            group=key
            render()
        end,15)
    end
    local label=order[sort]
    button(top,"Sort",label=="Default" and "Sort" or label,w-14-size,56,size,44,M.Lilac,M.Ink,function()
        sort=sort%#order+1
        render()
    end,14)
end
local function card(list,a,x,y,cw,ch)
    local id=a.Id
    local owned=bag[id] or 0
    local shop=mode=="Shop"
    local b=button(list,id,"",x,y,cw,ch,C.Paper,M.Ink,function()
        if shop then
            changeQty(a,1)
        else
            stars[id]=not stars[id]
            render(true)
            toast(stars[id] and "Pinned to the top for this session" or "Unpinned")
        end
    end)
    local line=outline(b,M.Line,1)
    local tint=({apple=M.Rose,bread=C.Peach,sandwich=M.Lemon,water=M.Blue,juice=M.Lemon,
        milk=M.Blue,tee=M.Rose,hoodie=M.Lilac,cap=C.Peach})[id] or M.Mist
    local landscape=cw>=182 and ch<=106
    local areaW=landscape and math.min(ch-12,math.floor(cw*0.29),76) or cw-12
    local areaH=landscape and ch-12 or ch-61
    local art=box(b,"Art",6,6,areaW,areaH,tint,12)
    local dim=math.min(areaW-4,areaH-3,90)
    icon(art,id,(areaW-dim)/2,(areaH-dim)/2,dim)
    local tx=landscape and areaW+14 or 10
    local ty=landscape and (ch-46)/2 or ch-53
    txt(b,"NameLabel",a.Name,tx,ty,cw-tx-(landscape and 50 or 7),23,landscape and (cw<226 and 13 or 15) or 16,M.Ink,true)
    txt(b,"Info",shop and money(a.Price) or a.Group,tx,ty+23,cw-tx-39,22,15,shop and C.Money or M.Slate,true)
    local plus=box(b,"Action",cw-33,ty+22,26,25,shop and M.Accent or (stars[id] and M.Lemon or M.Mist),9)
    if shop then
        box(plus,"Plus",6,11,14,3,M.Ink,2)
        box(plus,"Plus",11.5,5.5,3,14,M.Ink,2)
    else
        txt(plus,"Pin",stars[id] and "★" or "☆",0,0,26,25,18,M.Ink)
    end
    local badge=box(b,"Quantity",landscape and cw-40 or 7,landscape and ty or 7,34,21,shop and M.Ink or C.Money,9)
    local count=txt(badge,"Value","×"..owned,1,0,32,21,13,C.Paper)
    if shop then
        qtyMarks[id]={card=b,bubble=badge,amount=count,line=line}
        fill(id)
    elseif stars[id] then
        line.Color=M.Accent
        line.Thickness=2
    end
end
local function lineItem(list,a,y,width)
    local q=cart[a.Id]
    local row=box(list,a.Id,3,y,width,66,M.Mist,14)
    local x=12
    if width>=306 then icon(row,a.Id,5,7,52) x=61 end
    local pos=width-145
    txt(row,"Product",a.Name,x,8,pos-x-5,24,17,M.Ink,true)
    txt(row,"Subtotal",money(q*a.Price),x,33,pos-x-5,23,15,C.Money,true)
    button(row,"Less","−",pos,10,46,46,C.Paper,M.Ink,function() changeQty(a,-1) end,25)
    txt(row,"Count",tostring(q),pos+47,10,43,46,18,M.Ink)
    button(row,"More","+",pos+91,10,46,46,M.Accent,M.Ink,function() changeQty(a,1) end,24)
end
local savedY=0
local function drawContent(keep)
    local previous=middle:FindFirstChild("List")
    if previous and keep then savedY=previous.CanvasPosition.Y else savedY=0 end
    middle:ClearAllChildren()
    qtyMarks={}
    local isCart=mode=="Cart"
    local topY=isCart and 86 or 106
    local height=h-topY-62
    local width=w-24
    local list=box(middle,"List",12,topY,width,height,nil,nil,"ScrollingFrame")
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    list.ScrollBarThickness=4
    list.ScrollBarImageColor3=M.Slate
    local items={}
    for _,a in ipairs(D.Items) do
        if isCart and cart[a.Id] or not isCart and (group=="All" or group==a.Group)
            and ((mode=="Shop" and ((a.Shop=="Cafe")==cafe)) or (mode=="Bag" and (bag[a.Id] or 0)>0)) then table.insert(items,a) end
    end
    if not isCart and (sort~=1 or mode=="Bag") then
        table.sort(items,function(a,b)
            if mode=="Bag" and (stars[a.Id]==true)~=(stars[b.Id]==true) then return stars[a.Id]==true end
            if sort==3 and a.Price~=b.Price then return a.Price<b.Price end
            local ca,cb=bag[a.Id] or 0,bag[b.Id] or 0
            if sort==4 and ca~=cb then return ca>cb end
            if sort==1 and a.Group~=b.Group then return a.Group<b.Group end
            return a.Name<b.Name
        end)
    end
    local cols=(w>=625 and 3 or (w>=469 and not compact and 3 or 2))
    local gap=9
    local cw=floor((width-12-(cols-1)*gap)/cols)
    local rows=math.ceil(#items/cols)
    local ch=math.clamp(floor((height-10-gap*2)/3),116,151)
    if compact and cw>=182 then
        ch=math.clamp(floor((height-18)/2),63,96)
    elseif compact then
        ch=math.clamp(height-10,114,132)
    elseif cw>=182 and height<375 then
        ch=math.clamp(floor((height-26)/3),74,104)
    end
    local length=0
    if #items==0 then
        local hint=isCart and "Your cart is empty. Add an item in the shop." or
            (group=="All" and "Your bag is empty. Visit Sunrise Market." or "Nothing in this category yet.")
        txt(list,"Empty",hint,5,0,width-14,height,17,M.Slate)
    elseif isCart then
        for i,a in ipairs(items) do lineItem(list,a,4+(i-1)*74,width-10) end
        length=#items*74
    else
        for i,a in ipairs(items) do
            card(list,a,4+((i-1)%cols)*(cw+gap),4+floor((i-1)/cols)*(ch+gap),cw,ch)
        end
        length=rows*(ch+gap)-gap+9
    end
    list.CanvasSize=off(0,length)
    list.CanvasPosition=Vector2.new(0,math.clamp(savedY,0,math.max(0,length-height)))
end
local function bag103()
 local l=Lux
 local g=panel:FindFirstChildOfClass("UIGradient")
 if mode~="Bag" then
  if g then g.Enabled=true g.Color=ColorSequence.new(C.Paper,M.Mist) end
  panel.BackgroundColor3=C.Paper
  return
 end
 l.shell(panel)
 local heading=top:FindFirstChild("Heading")
 if heading then
  heading.TextColor3=l.white heading.Font=Enum.Font.GothamBold
  heading.TextScaled=false heading.TextSize=w<340 and 17 or 21
  heading.TextTruncate=Enum.TextTruncate.AtEnd
 end
 local badge=top:FindFirstChild("Badge")
 if badge then badge.BackgroundColor3=l.ice end
 local bal=top:FindFirstChild("Balance")
 if bal then
  bal.BackgroundColor3=Color3.fromHex("1B4146") l.edge(bal,l.ice,.76)
  local cash=bal:FindFirstChild("Cash")
  if cash then cash.TextColor3=l.ice cash.Font=Enum.Font.GothamBold end
 end
 for _,b in ipairs(top:GetChildren())do
  if b:IsA("TextButton") then
   local selected=b.Name==group
   local closeButton=b.Name=="Close"
   b.BackgroundColor3=selected and l.ice or l.tile
   l.round(b,12)
   if closeButton then
    for _,v in ipairs(b:GetChildren()) do
     if v.Name=="Slash" then v.BackgroundColor3=l.white v.Size=off(17,2) v.Position=off(13,21) end
    end
   else
    local label=b:FindFirstChild("Label")
    if label then
     label.TextColor3=selected and l.night or (b.Name=="Sort" and l.gold or l.dim)
     label.Font=Enum.Font.GothamBold
     label.TextScaled=true
     local bound=label:FindFirstChildOfClass("UITextSizeConstraint")
     if bound then bound.MinTextSize=8 bound.MaxTextSize=w<470 and 12 or 15 end
    end
   end
   l.interact(b)
  end
 end
 local list=middle:FindFirstChild("List")
 if list then
  list.ScrollBarImageColor3=l.ice
  local empty=list:FindFirstChild("Empty")
  if empty then
   local width,height=list.Size.X.Offset,list.Size.Y.Offset
   local mid=math.floor(width*.5)
   local tall=height>=138
   local topY=math.max(0,(height-(tall and 132 or 53))*.5)
   if tall then
    local art=l.frame(list,"Carry",mid-40,topY,80,76)
    l.frame(art,"Halo",4,1,72,72,l.tile,36)
    l.edge(l.frame(art,"Loop",29,14,22,25,nil,12),l.ice,0).Thickness=3
    l.tint(l.frame(art,"Tote",18,29,44,35,l.ice,9),l.ice,Color3.fromHex("399D9C"),76)
    l.frame(art,"Pocket",32,39,16,11,l.night,5)
    l.line(art,64,14,74,14,2,l.gold) l.line(art,69,9,69,19,2,l.gold)
    l.line(art,5,53,11,53,2,l.white) l.line(art,8,50,8,56,2,l.white)
    topY=topY+78
   end
   local all=group=="All"
   empty.Text=all and "Your bag is empty" or "Nothing in "..group
   empty.TextColor3=l.white empty.Font=Enum.Font.GothamBold
   move(empty,4,topY,width-8,26)
   local limit=empty:FindFirstChildOfClass("UITextSizeConstraint")
   if limit then limit.MaxTextSize=20 end
   l.text(list,"Hint",all and "Pick up your first item at Sunrise Market." or "Try another category or select All.",4,topY+27,width-8,20,14,l.dim,Enum.TextXAlignment.Center,Enum.Font.GothamMedium)
  else
   for _,item in ipairs(list:GetChildren())do
    if item:IsA("TextButton") then
     item.BackgroundColor3=l.tile
     local title=item:FindFirstChild("NameLabel")
     if title then title.Font=Enum.Font.GothamBold title.TextColor3=l.white end
     local desc=item:FindFirstChild("Info")
     if desc then desc.Font=Enum.Font.GothamMedium desc.TextColor3=l.dim end
     local num=item:FindFirstChild("Quantity")
     if num then num.BackgroundColor3=Color3.fromHex("126A62") end
     l.interact(item)
    end
   end
  end
 end
 for _,v in ipairs(bottom:GetChildren())do
  if v:IsA("TextButton") then
   v.BackgroundColor3=l.ice l.interact(v) l.round(v,13)
   local tag=v:FindFirstChild("Label")
   if tag then tag.TextColor3=l.night tag.Font=Enum.Font.GothamBold end
  elseif v:IsA("TextLabel") then v.TextColor3=l.dim v.Font=Enum.Font.GothamBold end
 end
end

render=function(keep)
    if mode=="" then return end
    local size=safe.AbsoluteSize
    if size.X<1 or size.Y<1 then return end
    w=math.min(824,math.max(282,floor(size.X-20)))
    h=math.min(630,math.max(235,floor(size.Y-14)))
        if mode=="Bag" then
     local n=totals(bag)
     w=math.min(w,n==0 and 540 or 752)
     h=math.min(h,n==0 and 352 or 536)
    end
    compact=h<414
    local x,y=floor((size.X-w)/2),floor((size.Y-h)/2)
    move(panel,x,y,w,h)
    move(shadow,x,y+5,w,h)
    move(top,0,0,w,h)
    move(middle,0,0,w,h)
    move(bottom,0,0,w,h)
    drawHeader()
    drawContent(keep)
    drawFooter()
    bag103()
    if not keep then
        middle.Position=off(0,7)
        tween(middle,M.Lift,{Position=off(0,0)})
    end
end
changeMode=function(nextMode)
    if waiting then return end
    mode=nextMode
    if mode=="Cart" then reviewAfter=os.clock()+0.4 end
    group="All"
    render()
end
Input.InputBegan:Connect(function(input,processed)
    if processed or waiting or input.KeyCode~=Enum.KeyCode.B then return end
    if mode=="" then openBag() else close() end
end)
P.CharacterRemoving:Connect(close)
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    if mode~="" then render() end
end)
remote.OnClientEvent:Connect(function(action,message,contents,number,balance,point,shop)
    if action~="Open" and not waiting then return end
    waiting=nil
    if action=="Error" then close() toast(message,true) return end
    local initial=action=="Open" or action=="Bag"
    bag,ticket,center,shownMoney=contents,number,point,balance
    if initial then
        cafe=shop=="Cafe"
        cart={}
        oldWallet=gui:FindFirstChild("TownHUD")
        if oldWallet and oldWallet.Enabled then oldWallet.Enabled=false else oldWallet=nil end
        dock.Visible=false
        shade.Visible=true
        shade.BackgroundTransparency=1
        tween(shade,M.Lift,{BackgroundTransparency=0.38})
        local market=workspace:FindFirstChild(cafe and "SunriseCafe" or "SunriseMarket")
        local till=market and market:FindFirstChild("Checkout")
        prompt=till and till:FindFirstChild("ShopPrompt")
        if prompt then prompt.Enabled=false end
        changeMode(number and "Shop" or "Bag")
        local dest=panel.Position
        panel.Position=off(dest.X.Offset,dest.Y.Offset+17)
        tween(panel,M.Lift,{Position=dest})
    elseif action=="Bought" then
        local n,cost=totals(cart)
        cart={}
        changeMode("Bag")
        sound:Play()
        toast("Paid "..money(cost).."   /   "..units(n).." added")
    elseif action=="Rejected" then
        render(true)
        toast(message,true)
    end
end)
task.spawn(function()
    while screen.Parent do
        task.wait(0.45)
        if ticket and center and not waiting then
            local char=P.Character
            local root=char and char:FindFirstChild("HumanoidRootPart")
            if not root or (root.Position-center).Magnitude>(cafe and 7.4 or 8.5) then close() end
        end
    end
end)