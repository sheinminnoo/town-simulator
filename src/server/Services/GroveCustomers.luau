-- Customer shifts share the stock controller's one-job-per-player registry.
local C=require(script.Parent.Parent.Config.CustomerConfig)
local K=require(script.Parent.Parent.Config.CareerConfig)
local Rig=require(script.Parent.GroveRig)
local Floor=require(script.Parent.StockFloor)
local Data=require(script.Parent.PlayerData)
local Catalog=require(game:GetService("ReplicatedStorage").GroveShop.Products)
local studio=game:GetService("RunService"):IsStudio()
local function now() return workspace:GetServerTimeNow() end
local function discard(s)
    if s.box then s.box:Destroy() s.box=nil end
    if s.spill then s.spill:Destroy() s.spill=nil end
end
local function make(market,states,event,stations)
    local till=market:WaitForChild("Checkout")
    local folder=Instance.new("Folder")
    folder.Name="Customers"
    folder.Parent=market
    local lanes={}
    local step=0
    local api={}
    function api.info(p)
        local helped,happy=Data.CustomerStats(p)
        return {pay=C.Pay,bonus=C.QuickBonus,quick=C.QuickSeconds,total=#C.Requests,
            duration=C.ShiftSeconds,served=helped or 0,happy=happy or 0}
    end
    local function live(s)
        return states[s.p]==s
    end
    local function set(s,kind,hint)
        local speech
        if kind=="Meet" then speech=s.name.."  /  Can you help me?"
        elseif kind=="Fetch" then speech=s.item.Name.." please!"
        elseif kind=="Clean" then speech="I spilled my drink! Can you help?"
        elseif kind=="Give" then speech=s.name.."  /  Over here!"
        elseif kind=="Exit" then
            speech=hint=="Customer left" and "I need to go." or (hint:sub(1,5)=="Happy" and "That was quick! Thank you!" or "Thanks!")
        end
        s.p:SetAttribute("StockSpeech",speech)
        step=step+1
        s.step,s.stage,s.ready=step,kind,now()+(kind=="Clean" and 0.85 or 0.23)
        local p=s.p
        p:SetAttribute("StockFull",s.full)
        p:SetAttribute("StockId",s.id)
        p:SetAttribute("StockReach",C.Reach)
        p:SetAttribute("StockDeadline",s.deadline)
        p:SetAttribute("StockTotal",#s.route)
        p:SetAttribute("StockDone",s.done)
        p:SetAttribute("StockEarned",s.earned)
        p:SetAttribute("StockGroup",s.group)
        p:SetAttribute("StockHint",hint)
        p:SetAttribute("StockStage",kind)
        p:SetAttribute("StockFast",s.fast)
        p:SetAttribute("StockWait",s.waitUntil)
        p:SetAttribute("StockStep",step)
        p:SetAttribute("StockTarget","Service")
    end
    function api.finish(s,reason,silent)
        if not live(s) then return end
        states[s.p]=nil
        lanes[s.side]=nil
        discard(s)
        Rig.remove(s.g)
        if silent then return end
        local p=s.p
        p:SetAttribute("StockTarget",nil)
        for _,n in ipairs({"Full","Id","Speech","Deadline","Total","Done","Earned","Group","Hint","Stage","Fast","Wait","Step","Reach"}) do
            p:SetAttribute("Stock"..n,nil)
        end
        if s.done==#s.route then reason="Shift complete" end
        event:FireClient(p,"ServiceEnd",reason,s.done,s.earned,s.shifts,s.happy,s.full,K.UnlockShifts)
    end
    local function expired(s)
        if not live(s) then return true end
        if now()>=s.deadline then api.finish(s,"Time up") return true end
        return false
    end
    local arrive,leave,spawnGuest
    local function walk(s,outgoing)
        local guest=s.g
        local finished=false
        local function done(failed)
            if finished or not live(s) or s.g~=guest then return end
            finished=true
            if failed and not outgoing then Rig.arrive(guest,false) end
            if expired(s) then return end
            if outgoing then
                Rig.remove(guest)
                s.g=nil
                if s.done>=#s.route then api.finish(s,"Shift complete") else spawnGuest(s) end
            else arrive(s) end
        end
        task.delay(10,function()
            if not finished and live(s) and s.g==guest then
                guest.halted=true
                done(true)
            end
        end)
        task.spawn(function()
            local ok,err=pcall(Rig.walk,guest,outgoing)
            if not ok then warn("[Town] Customer route",err) end
            done(not ok)
        end)
    end
    spawnGuest=function(s)
        if expired(s) then return end
        s.index=s.index+1
        s.name=C.Names[1+(s.index-1)%#C.Names]
        s.group=s.route[s.done+1]
        s.item=nil
        if s.group~="Spill" then
            local options={}
            for _,item in ipairs(Catalog.Items) do
                if (s.group=="Food" and item.Section=="Fruit") or item.Section==s.group then table.insert(options,item) end
            end
            if #options==0 then api.finish(s,"Missing product group") return end
            s.item=options[math.random(#options)]
        end
        s.g=Rig.new(folder,s.id,till,s.side,s.index)
        set(s,"Walk",s.name.." is coming in")
        walk(s,false)
    end
    arrive=function(s)
        local t=now()
        s.fast,s.waitUntil=t+C.QuickSeconds,t+C.Patience
        set(s,"Meet","Talk to "..s.name)
        local guest=s.g
        local function check()
            if not live(s) or s.g~=guest or not s.waitUntil then return end
            local left=s.waitUntil-now()
            if left>0 then task.delay(left,check) elseif not expired(s) then leave(s,"Customer left") end
        end
        task.delay(C.Patience,check)
    end
    leave=function(s,hint)
        discard(s)
        s.fast,s.waitUntil=nil,nil
        set(s,"Exit",hint)
        walk(s,true)
    end
    function api.start(p,id,shifts,full)
        local side
        for _,x in ipairs(C.Lanes) do if not lanes[x] then side=x break end end
        if not side then event:FireClient(p,"Error","Both service spots are busy.") return end
        if not Data.CustomerStats(p) then event:FireClient(p,"Error","Profile unavailable.") return end
        if not Data.TakeJob(p,"Customers",full) then event:FireClient(p,"Error","Contract unavailable.") return end
        local s={grove=true,service=true,p=p,id=id,side=side,index=math.random(#C.Names),done=0,
            full=full,route=full and K.Requests or C.Requests,
            earned=0,happy=0,shifts=shifts,deadline=now()+(full and K.ShiftSeconds or C.ShiftSeconds)}
        local route={}
        for i,v in ipairs(s.route) do route[i]=v=="Clothes" and "Meat" or v end
        s.route=route
        states[p]=s
        lanes[side]=s
        local function check()
            if not expired(s) then task.delay(math.max(0.1,s.deadline-now()),check) end
        end
        task.delay(full and K.ShiftSeconds or C.ShiftSeconds,check)
        spawnGuest(s)
    end
    function api.reset(s)
        if s.stage=="Give" and s.item then
            discard(s)
            set(s,"Fetch","Get "..s.item.Name)
        end
    end
    function api.assist(p,nonce)
        local s=states[p]
        if not s or not s.service or s.step~=nonce or expired(s) then return end
        local t=now()
        if not s.waitUntil or s.busy or t<s.ready then return end
        if t>=s.waitUntil then leave(s,"Customer left") return end
        local kind=s.stage
        local part=s.g.root
        if kind=="Fetch" then part=stations:FindFirstChild(s.group)
        elseif kind=="Clean" then part=s.spill end
        local char=p.Character
        local root=char and char:FindFirstChild("HumanoidRootPart")
        local hum=char and char:FindFirstChildOfClass("Humanoid")
        if not part or not part.Anchored or not part:IsDescendantOf(workspace) or not root or not hum or hum.Health<=0
            or not ((root.Position-part.Position).Magnitude<=C.Reach+0.4) then return end
        local pos=game:GetService("ReplicatedStorage").GroveShop.Origin.Value:PointToObjectSpace(root.Position)
        local area={HalfWidth=29.7,Front=0,Back=-38,Low=0,High=11}
        if not (math.abs(pos.X)<area.HalfWidth and pos.Z<area.Front and pos.Z>area.Back and pos.Y>area.Low and pos.Y<area.High) then return end
        if kind=="Meet" then
            if s.item then
                set(s,"Fetch","Get "..s.item.Name)
            else
                s.spill=Rig.spill(s.g)
                set(s,"Clean","Mop the spill")
            end
        elseif kind=="Fetch" and not s.box then
            s.box=Floor.Carry(root,s.item.Name)
            set(s,"Give","Deliver to "..s.name)
        elseif kind=="Clean" then
            discard(s)
            set(s,"Give","Report to "..s.name)
        elseif kind=="Give" then
            if s.item and (not s.box or s.box.Parent~=char) then api.reset(s) return end
            s.busy=true
            local quick=t<=s.fast
            local ok,pay,shifts=Data.PayCustomer(p,quick,s.done+1==#s.route)
            if not ok then s.busy=false event:FireClient(p,"Error",pay) return end
            s.done,s.earned,s.shifts=s.done+1,s.earned+pay,shifts
            if quick then s.happy=s.happy+1 end
            if studio then print("[Town] Served",p.UserId,s.name,pay,"happy",quick,"shifts",shifts) end
            leave(s,quick and ("Happy! +B$"..pay) or ("Served +B$"..pay))
            s.busy=false
        end
    end
    return api
end
return make