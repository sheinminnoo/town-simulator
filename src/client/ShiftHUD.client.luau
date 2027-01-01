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

-- StarterPlayer / StarterPlayerScripts / ShiftHUD
local P=game:GetService("Players").LocalPlayer
local R=game:GetService("ReplicatedStorage")
local TS=game:GetService("TweenService")
local T=require(R:WaitForChild("UITheme"))
local C,M=T.Colours,T.Market
local event=R:WaitForChild("ShiftEvent")
local gui=P:WaitForChild("PlayerGui")
local shopping=gui:WaitForChild("MarketUI"):WaitForChild("Safe"):WaitForChild("Shade")
local off=UDim2.fromOffset
local function node(k,p,n,props)
    local a=Instance.new(k)
    a.Name=n
    for key,v in pairs(props or {}) do a[key]=v end
    a.Parent=p
    return a
end
local function box(p,n,x,y,w,h,color,r)
    local f=node("Frame",p,n,{BorderSizePixel=0,BackgroundColor3=color,Position=off(x,y),Size=off(w,h)})
    T.Round(f,r or 14)
    return f
end
local function text(p,n,label,x,y,w,h,size,color,left)
    local t=T.Text(p,n,label,size,color)
    t.Position,t.Size=off(x,y),off(w,h)
    t.Font=T.Strong
    if left then t.TextXAlignment=Enum.TextXAlignment.Left end
    return t
end
local function tween(a,info,props) TS:Create(a,info,props):Play() end
local function button(p,n,s,x,y,w,h,bg,fg,fn)
    local b=T.Button(p,n,s)
    b.Position,b.Size=off(x,y),off(w,h)
    b.BackgroundColor3,b.TextColor3=bg,fg
    b.TextScaled=true
    node("UITextSizeConstraint",b,"Limit",{MaxTextSize=16,MinTextSize=11})
    b.Activated:Connect(fn)
    return b
end
local function count(n,one,many)
    return n.." "..(n==1 and one or many)
end
local function clock(seconds)
    local s=math.max(0,math.ceil(seconds))
    return string.format("%d:%02d",math.floor(s/60),s%60)
end
local function attr(key) return P:GetAttribute("Stock"..key) end
local screen=node("ScreenGui",gui,"ShiftUI",{DisplayOrder=10,ResetOnSpawn=false,
    ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local safe=node("Frame",screen,"Safe",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local sound=node("Sound",screen,"Success",{SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=0.23})
local panel=box(safe,"Shift",0,0,260,77,C.Paper,16)
panel.Visible=false
node("UIStroke",panel,"Border",{Thickness=1.5,Color=M.Line})
local title=text(panel,"Role","STOCK CLERK",11,6,111,20,12,M.Slate,true)
local time=text(panel,"Clock","3:00",129,5,59,22,16,C.Money)
local taskText=text(panel,"Instruction","",11,26,181,26,16,M.Ink,true)
local track=box(panel,"Track",11,59,123,8,M.Mist,4)
local fill=box(track,"Progress",0,0,0,8,C.Primary,4)
local tally=text(panel,"Tally","0 / 3",138,52,51,21,13,M.Slate)
local shade=node("Frame",safe,"Shade",{Size=UDim2.fromScale(1,1),BorderSizePixel=0,
    BackgroundColor3=C.Shadow,BackgroundTransparency=0.34,Active=true,Visible=false,ZIndex=5})
local card=box(shade,"Card",0,0,350,238,C.Paper,21)
local modal,token,redraw,summaryFull,summaryCafe
local function layout()
    local size=safe.AbsoluteSize
    local width=size.X
    local x,y
    if width>=636 then
        x=math.floor((width-260+116)/2)
        y=10
    elseif width>=452 then
        x=width-272
        y=77
    else
        x=math.floor((width-260)/2)
        y=size.Y>400 and 124 or 86
    end
    panel.Position=off(x,y)
    local w=math.max(270,math.min(374,width-24))
    card.Size=off(w,238)
    card.Position=off(math.floor((width-w)/2),math.floor((size.Y-238)/2))
    if card:FindFirstChild("Scale") then
        local k=math.min(1,(size.Y-8)/238)
        card.Scale.Scale=k
        card.Position=off(math.floor((width-w*k)/2),math.floor((size.Y-238*k)/2))
    end
end
node("UIScale",card,"Scale",{Scale=1})
local function dismiss()
    shade.Visible=false
    modal,token=nil,nil
end
local function dialog(kind,id,heading,subtitle,body,detail,action)
    modal,token=kind,id
    for _,v in ipairs(card:GetChildren()) do
        if v:IsA("GuiObject") then v:Destroy() end
    end
    layout()
    local w=card.Size.X.Offset
    local quit=kind=="Quit" or kind=="Resign"
    local color=quit and C.Warning or C.Money
    local tag=box(card,"Tag",16,13,w-32,28,quit and M.Rose or C.Mint,10)
    local full=kind=="CafeFull" or kind=="StartFull" or kind=="ServeFull" or (kind=="Quit" and attr("Full")) or (kind=="Summary" and summaryFull)
    local tagName=kind=="Resign" and "CAREER" or (full and "FULL-TIME" or "PART-TIME")
    local bar=kind=="CafeFull" or kind=="CafePart" or (kind=="Summary" and summaryCafe) or (kind=="Quit" and attr("Target")=="Cafe")
    text(tag,"Shop",(bar and "SUNRISE CAFÉ   /   " or "SUNRISE MARKET   /   ")..tagName,5,0,w-42,28,13,color)
    text(card,"Title",heading,12,48,w-24,31,24,M.Ink)
    text(card,"Subtitle",subtitle,12,81,w-24,25,16,M.Slate)
    local band=box(card,"Pay",15,110,w-30,36,M.Mist,12)
    text(band,"Value",body,5,0,w-40,36,17,quit and M.Ink or C.Money)
    text(card,"Note",detail,10,149,w-20,22,13,M.Slate)
    local pair=kind~="Summary"
    local half=math.floor((w-39)/2)
    if pair then
        button(card,"Cancel",quit and "Cancel" or "Back",15,178,half,46,M.Mist,M.Slate,function()
            if kind=="Resign" then redraw("Career")
            elseif kind=="Quit" then dismiss()
            elseif kind=="CafePart" or kind=="CafeFull" then redraw("CafePlan")
            else redraw("Plan") end
        end)
    end
    button(card,"Confirm",action,pair and half+24 or 15,178,pair and half or w-30,46,
        quit and C.Warning or M.Accent,quit and C.Paper or M.Ink,function()
            if modal~=kind or token~=id then return end
            dismiss()
            if pair then event:FireServer(kind,id) end
        end)
    shade.Visible=true
    local dst=card.Position
    card.Position=off(dst.X.Offset,dst.Y.Offset+12)
    tween(card,M.Lift,{Position=dst})
end
-- Career card and contract selection. Only the server can authorise a shift.
local account,role,offer,showCareer
local function hasFull(info)
    return info.shifts>=info.threshold
end
local function progress(info)
    if hasFull(info) then return "Full-time unlocked" end
    return count(info.threshold-info.shifts,"shift","shifts").." to full-time"
end
local function clearCard(kind)
    modal=kind
    for _,v in ipairs(card:GetChildren()) do
        if v:IsA("GuiObject") then v:Destroy() end
    end
    layout()
    shade.Visible=true
    local w=card.Size.X.Offset
    button(card,"Close","X",w-51,6,44,44,M.Rose,C.Warning,dismiss)
    return w
end
local function meter(info,w,y)
    local rail=box(card,"Meter",16,y,w-32,8,M.Mist,4)
    local bar=box(rail,"Fill",0,0,0,8,hasFull(info) and C.Money or M.Accent,4)
    tween(bar,M.Lift,{Size=off((w-32)*math.min(1,info.shifts/info.threshold),8)})
end
local function openCareer()
    if not attr("Target") and not shade.Visible and not shopping.Visible then event:FireServer("Career",0) end
end
local careerButton=button(safe,"Career","Career",0,0,96,45,M.Ink,C.Paper,openCareer)
do
 local phoneButton=careerButton
 local gui10=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
 local event10=Instance.new("BindableEvent")
 event10.Name="Phone10_Career"
 local function sync10() event10:SetAttribute("Available",phoneButton.Visible) end
 sync10() phoneButton:GetPropertyChangedSignal("Visible"):Connect(sync10)
 event10.Event:Connect(function()
  if not phoneButton.Visible then return end
  openCareer()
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

careerButton.Position=UDim2.new(1,-108,0,72)
game:GetService("UserInputService").InputBegan:Connect(function(input,processed)
    if not processed and input.KeyCode==Enum.KeyCode.C then
        if modal=="Career" then dismiss() else openCareer() end
    end
end)
showCareer=function()
 local info=account
 local w=clearCard("Career")
 local hired=info.role~=""
 local l=Lux local t,f=l.text,l.frame
 local bg=f(card,"Backdrop103",0,0,w,238,l.night,21)
 l.tint(bg,Color3.fromHex("1A374B"),l.night,45)
 l.edge(bg,l.dim,.62)
 local quit=card:FindFirstChild("Close")
 if quit then quit.ZIndex=4 l.cross(quit) end
 local icon=f(card,"Badge103",14,12,42,42,l.tile,13)
 l.edge(icon,l.ice,.62)
 l.edge(f(icon,"Handle",16,10,10,8,nil,3),l.ice,0).Thickness=2
 f(icon,"Case",8,15,26,17,l.ice,4)
 f(icon,"Seam",8,21,26,2,l.tile) f(icon,"Lock",19,20,4,5,l.night,1)
 t(card,"Title","My career",66,9,w-124,27,21,l.white)
 t(card,"RoleName",hired and (info.mode.."  /  "..info.role) or "No role selected",66,35,w-123,20,14,l.dim,nil,Enum.Font.GothamMedium)
 local full=hasFull(info)
 t(card,"Level",full and "Full-time unlocked" or "Full-time progress",15,63,w-135,22,14,l.ice)
 t(card,"Shifts",full and info.shifts.." shifts" or info.shifts.." / "..info.threshold.." shifts",w-125,63,110,22,14,l.white,Enum.TextXAlignment.Right)
 local rail=f(card,"Meter",15,91,w-30,7,l.tile,4)
 local bar=f(rail,"Fill",0,0,0,7,l.ice,4)
 local target=off((w-30)*math.clamp(info.shifts/math.max(1,info.threshold),0,1),7)
 if P:GetAttribute("Reduced102") then bar.Size=target else tween(bar,M.Lift,{Size=target}) end
 local fields={{"Market",info.market},{"Café",info.cafe},{"Shelves",info.shelves},{"Served",info.served+info.cafeServed},{"Happy",info.happy+info.cafeHappy}}
 local stats=f(card,"Stats",13,110,w-26,55,l.tile,13)
 local step=(w-26)/5
 for i,v in ipairs(fields) do
  local x=(i-1)*step
  if i>1 then f(stats,"Divider",x,12,1,31,l.dim).BackgroundTransparency=.78 end
  t(stats,"Count",tostring(v[2]),x+2,4,step-4,26,19,i==5 and l.gold or l.white,Enum.TextXAlignment.Center)
  t(stats,"Caption",v[1],x+2,29,step-4,20,12,l.dim,Enum.TextXAlignment.Center)
 end
 if hired then
  local resign=button(card,"Resign","Resign",14,178,(w-36)/2,46,l.red,l.rose,function()redraw("Resign")end)
  l.interact(resign)
 end
 local x=hired and (w+8)/2 or 14
 l.action(button(card,"Done","Done",x,178,w-14-x,46,l.ice,l.night,dismiss),true)
end

local function choice()
    local w=clearCard("Pick")
    local info=offer.info
    text(card,"Title","Sunrise Market",16,10,w-74,33,23,M.Ink,true)
    text(card,"Count",count(info.shifts,"completed shift","completed shifts"),16,49,w-32,26,17,M.Slate,true)
    meter(info,w,82)
    text(card,"Level",progress(info),12,96,w-24,30,18,C.Money)
    text(card,"Note","Select a role to compare contracts",10,137,w-20,24,14,M.Slate)
    local half=math.floor((w-39)/2)
    button(card,"Stocking","Stocking",15,178,half,46,M.Mist,M.Ink,function()
        role="Stocking" redraw("Plan")
    end)
    button(card,"Customers","Customers",24+half,178,half,46,M.Accent,M.Ink,function()
        role="Customers" redraw("Plan")
    end)
end
local function plan()
    local w=clearCard("Plan")
    local info=offer.info
    local stock=role=="Stocking"
    local unlocked=hasFull(info)
    text(card,"Title",stock and "Shelf stocking" or "Customer service",16,8,w-70,36,22,M.Ink,true)
    local function option(full,y)
        local locked=full and not unlocked
        local pay=stock and (full and info.stockPay or offer.stockPay) or (full and info.servicePay or offer.service.pay)
        local num=stock and (full and info.stockTasks or offer.stockTasks) or (full and info.serviceTasks or offer.service.total)
        local seconds=full and info.seconds or (stock and offer.duration or offer.service.duration)
        local name=full and "Full-time" or "Part-time"
        local id=full and "Full" or "Part"
        local b=button(card,id,"",14,y,w-28,62,locked and M.Mist or (full and C.Mint or M.Blue),M.Ink,function()
            if locked then return end
            local kind=(stock and "Start" or "Serve")..(full and "Full" or "")
            local detail=stock and "Collect one box per shelf" or ("+"..T.Money(offer.service.bonus).." within "..offer.service.quick.."s per customer")
            dialog(kind,offer.id,role,num..(stock and " shelves" or " customers").."  /  "..clock(seconds).."  /  "..T.Money(pay).." each",
                T.Money(pay*num).." base pay",detail,"Start shift")
        end)
        b.Active=not locked
        b.AutoButtonColor=not locked
        text(b,"Mode",name,10,5,90,24,16,M.Ink,true)
        text(b,"Rate",T.Money(pay)..(stock and " / shelf" or " / customer"),102,5,w-141,24,15,locked and M.Slate or C.Money)
        local note=locked and ("Locked  /  "..progress(info)) or (num.." tasks  /  "..clock(seconds).."  /  "..T.Money(num*pay).." base")
        text(b,"Details",note,10,30,w-48,25,14,M.Slate,true)
    end
    option(false,52)
    option(true,121)
    button(card,"Back","Back",14,188,w-28,44,M.Mist,M.Ink,choice)
end
local cafeOffer
local function cafePlan()
    local w=clearCard("CafePlan")
    local o=cafeOffer
    text(card,"Title","Café barista",16,8,w-70,36,22,M.Ink,true)
    local function option(full,y)
        local blocked=full and not hasFull(o.info)
        local plan=full and o.full or o.part
        local mode=full and "Full-time" or "Part-time"
        local pay=plan.tasks*plan.pay
        local b=button(card,full and "Full" or "Part","",14,y,w-28,62,
            blocked and M.Mist or (full and C.Mint or M.Blue),M.Ink,function()
                if blocked then return end
                dialog(full and "CafeFull" or "CafePart",o.id,"Café barista",
                    count(plan.rounds,"order","orders").." + cleanup  /  "..clock(plan.seconds),
                    T.Money(pay).." base pay","+"..T.Money(o.bonus).." per order served within "..o.quick.."s","Start shift")
            end)
        b.Active=not blocked
        text(b,"Mode",mode,10,5,90,24,16,M.Ink,true)
        text(b,"Rate",T.Money(plan.pay).." per task",102,5,w-141,24,15,blocked and M.Slate or C.Money)
        local note=blocked and ("Locked  /  "..progress(o.info)) or
            (plan.tasks.." tasks  /  "..clock(plan.seconds).."  /  "..T.Money(pay).." base")
        text(b,"Details",note,10,30,w-48,25,14,M.Slate,true)
    end
    option(false,52)
    option(true,121)
    text(card,"Foot",count(o.info.cafe,"café shift","café shifts").."  /  "..progress(o.info),10,191,w-20,34,15,M.Slate)
end
redraw=function(kind)
    if kind=="CafePlan" then cafePlan()
    elseif kind=="Pick" then choice()
    elseif kind=="Plan" then plan()
    elseif kind=="Career" then showCareer()
    elseif kind=="Resign" then
        dialog("Resign",account.token,"Leave this job?",account.mode.."  /  "..account.role,
            "Keep your pay and progress","You can take a job again at JOBS.","Resign")
    end
end

local function quit()
    if attr("Target") then
        dialog("Quit",attr("Id"),"End this shift?","You keep the pay you earned.",
            T.Money(attr("Earned") or 0).." earned","An unfinished shift does not count.","End shift")
    end
end
button(panel,"Quit","Quit",196,14,54,48,M.Rose,C.Warning,quit)
local alert=box(safe,"Alert",0,0,276,42,C.Warning,14)
alert.Visible=false
alert.ZIndex=9
local reason=text(alert,"Reason","",8,0,260,42,15,C.Paper)
local messageId=0
local function errorMessage(s)
    messageId=messageId+1
    local i=messageId
    reason.Text=s
    alert.Position=UDim2.new(0.5,-138,0,10)
    alert.Visible=true
    task.delay(2.4,function() if i==messageId then alert.Visible=false end end)
end

-- Prompts and missing goods are per-player visuals. The server validates the actual task.
local marker=node("BillboardGui",gui,"ShiftMarker",{Size=off(122,32),AlwaysOnTop=true,
    LightInfluence=0,MaxDistance=54,StudsOffsetWorldSpace=Vector3.new(0,2.6,0)})
local pill=box(marker,"Pill",0,0,122,32,M.Accent,12)
local label=text(pill,"Text","JOBS",4,0,114,32,14,M.Ink)
local grove=workspace:WaitForChild("GroveWork")
local gStations=grove:WaitForChild("Stations")
local gClients=grove:WaitForChild("Customers")
local gn={}
for _,n in ipairs({"Pickup","Food","Drinks","Meat"}) do
 local part=gStations:WaitForChild(n)
 gn[n]={part=part,prompt=part:WaitForChild("WorkPrompt")}
end

local serviceHint=box(panel,"Extra",0,77,260,31,C.Paper,10)
serviceHint.Visible=false
local status=text(serviceHint,"Patience","",10,0,240,28,14,C.Money)
local bubble=node("BillboardGui",gui,"CustomerSpeech",{Enabled=false,AlwaysOnTop=true,
    Size=off(212,44),StudsOffsetWorldSpace=Vector3.new(0,3.5,0),LightInfluence=0,MaxDistance=46})
local bubbleBg=box(bubble,"Bubble",0,0,212,44,C.Paper,14)
local chat=text(bubbleBg,"Words","",7,2,198,40,14,M.Ink)
local promptPart,localPrompt,nonce
local function clearPrompt()
    if localPrompt then localPrompt:Destroy() end
    localPrompt,promptPart,nonce=nil,nil,nil
end
local cafe=workspace:WaitForChild("SunriseCafe")
local cafeBoard=cafe:WaitForChild("Jobs"):WaitForChild("WorkPrompt")
local cafeShop=cafe:WaitForChild("Checkout"):WaitForChild("ShopPrompt")
local function updateCafe()
    local dest=cafe:FindFirstChild(attr("Group") or "")
    local step=attr("Step")
    local show=not shopping.Visible and not shade.Visible
    marker.Adornee=dest
    marker.Enabled=show and dest~=nil
    label.Text=attr("CafeLabel") or "CAFÉ"
    local guest=cafe:FindFirstChild("Diners")
    guest=guest and guest:FindFirstChild("Guest"..tostring(attr("CafeLane")))
    local who=guest and guest:FindFirstChild("Buyer")
    local k=attr("Stage")
    bubble.Adornee=who
    bubble.Enabled=show and who~=nil and (k=="Brew" or k=="Clear")
    chat.Text=k=="Brew" and ((attr("OrderName") or "Coffee")..", please!") or "Thank you!"
    serviceHint.Visible=true
    local left=math.ceil((attr("Fast") or 0)-workspace:GetServerTimeNow())
    status.TextColor3=left>0 and C.Money or M.Slate
    status.Text=left>0 and ("+"..T.Money(attr("CafeBonus") or 0).." quick service  /  "..left.."s")
        or ((k=="Brew" or k=="Serve") and "Regular pay" or "Follow the orange marker")
    if dest~=promptPart or nonce~=step or not show then clearPrompt() end
    if show and dest and step and not localPrompt then
        promptPart,nonce=dest,step
        localPrompt=node("ProximityPrompt",dest,"CafeTask",{
            RequiresLineOfSight=false,HoldDuration=attr("CafeHold") or 1,ClickablePrompt=true,
            KeyboardKeyCode=Enum.KeyCode.E,MaxActivationDistance=attr("Reach") or 6,
            ActionText=attr("CafeAction") or "Work",ObjectText=attr("Hint") or "Café",
        })
        localPrompt.Triggered:Connect(function()
            if attr("Step")==step and attr("Target")=="Cafe" then event:FireServer("CafeTask",step) end
        end)
    end
    if localPrompt then
        localPrompt.ActionText=attr("CafeAction") or "Work"
        localPrompt.ObjectText=attr("Hint") or "Café"
        localPrompt.HoldDuration=attr("CafeHold") or 1
    end
end
local function updateCustomer()
    if attr("Target")=="Cafe" then updateCafe() return end
    local enabled=attr("Target")=="Service" and not shopping.Visible and not shade.Visible
    serviceHint.Visible=attr("Target")=="Service"
    bubble.Enabled=false
    if not enabled then
        if localPrompt then clearPrompt() end
        return
    end
    local step,stage=attr("Step"),attr("Stage")
    local guest=gClients:FindFirstChild("Guest"..tostring(attr("Id")))
    local dest=guest and guest:FindFirstChild("Buyer")
    if dest and attr("Speech") then
        bubble.Adornee=dest
        bubble.Enabled=true
        chat.Text=attr("Speech")
    end
    local name=attr("Hint") or "Customer"
    local action="Talk"
    local duration=0.32
    local tag="CUSTOMER"
    if stage=="Fetch" then
        tag=string.upper(attr("Group") or "")
        dest=gStations:FindFirstChild(attr("Group") or "")
        action="Collect"
    elseif stage=="Clean" then
        dest=guest and guest:FindFirstChild("Spill")
        action,tag,duration="Mop","SPILL",1.15
    elseif stage=="Give" then
        action="Complete"
    end
    local show=stage=="Meet" or stage=="Give" or stage=="Clean" or stage=="Fetch"
    marker.Enabled=dest~=nil and (stage=="Fetch" or stage=="Clean" or stage=="Walk")
    marker.Adornee=dest
    label.Text=tag
    if dest~=promptPart or nonce~=step or not show then clearPrompt() end
    if dest and show and step and not localPrompt then
        promptPart,nonce=dest,step
        localPrompt=node("ProximityPrompt",dest,"HelpCustomer",{
            RequiresLineOfSight=false,HoldDuration=duration,ClickablePrompt=true,
            KeyboardKeyCode=Enum.KeyCode.E,MaxActivationDistance=attr("Reach") or 5.8,
            ActionText=action,ObjectText=name,
        })
        localPrompt.Triggered:Connect(function()
            if attr("Step")==step then event:FireServer("Assist",step) end
        end)
    end
    local t=workspace:GetServerTimeNow()
    local waitTime=math.ceil((attr("Wait") or 0)-t)
    local fast=math.ceil((attr("Fast") or 0)-t)
    status.TextColor3=fast>0 and C.Money or M.Slate
    if stage=="Walk" then status.Text="Meet the customer at the till"
    elseif stage=="Exit" then status.Text=name=="Customer left" and "No pay. Another customer is coming" or "Thanks for helping!"
    elseif waitTime>0 then
        status.Text=(fast>0 and ("Bonus "..fast.."s   /   ") or "Regular pay   /   ").."Leaves in "..waitTime.."s"
        if waitTime<=8 then status.TextColor3=C.Warning end
    else status.Text="Please wait…" end
end

local function prompts()
    local target=attr("Target")
    local key=target or "Jobs"
    local visible=not shopping.Visible and not shade.Visible
    local new=target and attr("Grove")
    for n,v in pairs(gn) do v.prompt.Enabled=visible and new==true and n==key end
    
    cafeShop.Enabled=visible and not target
    cafe.BakeryTill.ShopPrompt.Enabled=visible and not target
        local r=P.Character and P.Character:FindFirstChild("HumanoidRootPart")
    cafeBoard.Enabled=visible and not target and r~=nil and cafe.Jobs.CFrame:PointToObjectSpace(r.Position).Z< -1.2
    local current=new and gn[key] or nil
    marker.Adornee=current and current.part
    marker.Enabled=visible and current~=nil
    label.Text=key=="Pickup" and "STOCK" or string.upper(key)
    careerButton.Visible=not target and visible
    panel.Visible=target~=nil and not shopping.Visible
    updateCustomer()
end
local function updateClock()
    local remaining=(attr("Deadline") or 0)-workspace:GetServerTimeNow()
    if attr("Target")=="Service" or attr("Target")=="Cafe" then updateCustomer() end
    time.Text=clock(remaining)
    time.TextColor3=remaining<=30 and C.Warning or C.Money
end
local previous,paid
local function refresh()
    local target=attr("Target")
    prompts()
    if not target then paid=nil return end
    local group=attr("Group") or ""
    local count,total=attr("Done") or 0,attr("Total") or 3
    if paid and count>paid then sound:Play() end
    paid=count
    taskText.Text=target=="Pickup" and ("Collect "..group.." box") or ("Restock "..target)
    if target=="Service" or target=="Cafe" then taskText.Text=attr("Hint") or "Serving" end
    title.Text=(attr("Full") and "FT  " or "PT  ")..T.Money(attr("Earned") or 0)
    tally.Text=count.." / "..total
    tween(fill,M.Lift,{Size=off(123*count/total,8)})
    updateClock()
end
for _,key in ipairs({"OrderName","Grove","CafeAction","CafeHold","CafeLabel","CafeLane","CafeBonus","Target","Full","Group","Done","Total","Deadline","Earned","Step","Hint","Stage","Wait","Fast"}) do
    P:GetAttributeChangedSignal("Stock"..key):Connect(refresh)
end
shopping:GetPropertyChangedSignal("Visible"):Connect(function()
    if shopping.Visible and modal then dismiss() end
    prompts()
end)
shade:GetPropertyChangedSignal("Visible"):Connect(prompts)
P.CharacterRemoving:Connect(dismiss)
safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    layout()
    -- Rebuild a visible card so all touch targets follow a rotation.
    if modal=="CafePlan" or modal=="Plan" or modal=="Pick" or modal=="Career" then redraw(modal)
    elseif modal and card:FindFirstChild("Title") then
        dialog(modal,token,card.Title.Text,card.Subtitle.Text,card.Pay.Value.Text,card.Note.Text,card.Confirm.Text)
    end
end)
event.OnClientEvent:Connect(function(kind,a,b,c,d,e,f,service,info)
    if kind=="Career" and not shopping.Visible and not attr("Target") then
        account=b
        account.token=a
        showCareer()
    elseif kind=="CafeOffer" and not shopping.Visible and not attr("Target") then
        cafeOffer={id=a,info=b,part=c,full=d,bonus=e,quick=f}
        cafePlan()
    elseif kind=="Offer" and not shopping.Visible and info then
        offer={id=a,duration=b,stockTasks=c,stockPay=d,info=info,service=service}
        choice()
    elseif kind=="End" or kind=="ServiceEnd" or kind=="CafeEnd" then
        summaryCafe=kind=="CafeEnd"
        local help=kind=="ServiceEnd" or summaryCafe
        local limit=help and service or f
        summaryFull=(help and f==true) or (not help and e==true)
        local unlocked=a=="Shift complete" and d==limit
        local result=help and (b.." served  /  "..e.." happy") or count(b,"shelf","shelves").." stocked"
        if summaryCafe then result=count(b,"task","tasks").."  /  "..count(e,"quick order","quick orders") end
        if a=="Shift complete" then sound:Play() end
        dialog("Summary",nil,unlocked and "Full-time unlocked!" or a,result,T.Money(c).." earned",
            unlocked and "Full-time unlocked at the service desk" or count(d,"completed shift","completed shifts"),"Done")
    elseif kind=="Error" then errorMessage(a) end
end)
layout()
refresh()
task.spawn(function()
    while screen.Parent do
                local r=P.Character and P.Character:FindFirstChild("HumanoidRootPart")
        cafeBoard.Enabled=r~=nil and not shopping.Visible and not shade.Visible and not attr("Target")
            and cafe.Jobs.CFrame:PointToObjectSpace(r.Position).Z< -1.2
        if panel.Visible then updateClock() end
        task.wait(0.5)
    end
end)