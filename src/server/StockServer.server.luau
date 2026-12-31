-- ServerScriptService / StockServer
local Players=game:GetService("Players")
local R=game:GetService("ReplicatedStorage")
local K=require(script.Parent.Config.CareerConfig)
local J=require(script.Parent.Config.JobConfig)
local Data=require(script.Parent.Services.PlayerData)
local Floor=require(script.Parent.Services.StockFloor)
local event=R:WaitForChild("ShiftEvent")
local active,offers,throttle,connections={},{},{},{}
local cafe=workspace:WaitForChild("SunriseCafe")
local bar=require(script.Parent.Services.CafeService)(cafe,active,event)
local grove=workspace:WaitForChild("GroveWork")
local remote=R:WaitForChild("GroveShop")
local shelf=require(remote.Shelf)
local newer=grove:WaitForChild("Stations")
local serviceV=require(script.Parent.Services.GroveCustomers)(grove,active,event,newer)
local function handler() return serviceV end
local function point(p)
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and not h.SeatPart and r then return remote.Origin.Value:PointToObjectSpace(r.Position),r end
end
local function atDesk(p)
 return not p:GetAttribute("GroveCart") and shelf.desk(point(p))
end
local serial=0
local studio=game:GetService("RunService"):IsStudio()
local function now() return workspace:GetServerTimeNow() end
local function allow(p,key)
    if p:GetAttribute("GroveCashier") or p:GetAttribute("LaneBuyer") then return false end
    if p.Parent~=Players then return false end
    local times=throttle[p] or {}
    throttle[p]=times
    local t=now()
    if t<(times[key] or 0) then return false end
    times[key]=t+0.18
    return true
end
-- Only off-duty players may change employment. Each resignation needs a
-- fresh career-screen token, independent of the single-use board offer.
local profiles={}
local function showCareer(p)
    if active[p] then return end
    local info=Data.Career(p)
    if not info then event:FireClient(p,"Error","Career unavailable. Try again.") return end
    serial=serial+1
    profiles[p]={id=serial,expires=now()+60}
    event:FireClient(p,"Career",serial,info)
end
local function resign(p,id)
    local request=profiles[p]
    if active[p] or not request or request.id~=id then return end
    profiles[p]=nil
    if now()>=request.expires then event:FireClient(p,"Error","Reopen Career to resign.") return end
    if not Data.Resign(p) then event:FireClient(p,"Error","Save paused. Try later.") return end
    offers[p]=nil
    showCareer(p)
end

local function near(p,part)
    local c=p.Character
    local root=c and c:FindFirstChild("HumanoidRootPart")
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if not root or not h or h.Health<=0 or not part.Anchored or not part:IsDescendantOf(workspace)
        or not part.WorkPrompt.Enabled or not ((root.Position-part.Position).Magnitude<=J.Range+0.4) then return nil end
    if part.Parent==newer then
        local v=point(p)
        if v and math.abs(v.X)<29.7 and v.Y>0 and v.Y<11 and v.Z<0 and v.Z> -38 then return root end
        return nil
    end
    return nil
end
local function clearBox(s)
    if s.box then s.box:Destroy() s.box=nil end
end
local function publish(p,s)
    p:SetAttribute("StockFull",s.full)
    p:SetAttribute("StockId",s.id)
    p:SetAttribute("StockDeadline",s.deadline)
    p:SetAttribute("StockTotal",#s.route)
    p:SetAttribute("StockDone",s.done)
    p:SetAttribute("StockEarned",s.done*s.pay)
    p:SetAttribute("StockGroup",s.route[s.done+1])
    p:SetAttribute("StockTarget",s.target)
end
local function finish(p,s,message)
    if not s or active[p]~=s then return end
    active[p]=nil
    clearBox(s)
    if p.Parent==Players then
        p:SetAttribute("StockTarget",nil)
        for _,key in ipairs({"Full","Id","Deadline","Total","Done","Earned","Group"}) do p:SetAttribute("Stock"..key,nil) end
        event:FireClient(p,"End",message,s.done,s.done*s.pay,s.shifts,s.full,K.UnlockShifts)
        if studio then print("[Town] Shift ended",p.UserId,message,s.done,s.shifts) end
    end
end
local function expire(p,s)
    if active[p]~=s then return end
    local dt=s.deadline-now()
    if dt>0 then task.delay(dt,function() expire(p,s) end)
    else finish(p,s,"Time up") end
end
local function reset(p)
    offers[p]=nil
    local s=active[p]
    if s and s.cafe then bar.finish(s,"Clocked out") return end
    if s and s.service then handler(s).reset(s) return end
    if s then
        clearBox(s)
        s.target="Pickup"
        s.ready=now()+J.PickupHold
        publish(p,s)
    end
end
local function connect(p)
    if not connections[p] then connections[p]=p.CharacterRemoving:Connect(function() reset(p) end) end
end
Players.PlayerAdded:Connect(connect)
for _,p in ipairs(Players:GetPlayers()) do connect(p) end
Players.PlayerRemoving:Connect(function(p)
    profiles[p]=nil
    if active[p] and active[p].cafe then bar.finish(active[p],"Left",true)
    elseif active[p] and active[p].service then handler(active[p]).finish(active[p],"Left",true)
    elseif active[p] then clearBox(active[p]) end
    if connections[p] then connections[p]:Disconnect() end
    connections[p],offers[p],active[p],throttle[p]=nil,nil,nil,nil
end)

cafe.Jobs.WorkPrompt.Triggered:Connect(function(p)
    if not allow(p,"Board") or active[p] or not bar.atBoard(p) then return end
    local info=Data.Career(p)
    if not info then event:FireClient(p,"Error","Career unavailable.") return end
    serial=serial+1
    offers[p]={id=serial,cafe=true,expires=bar.offer(p,serial,info)}
end)

remote.DeskJobs.OnServerEvent:Connect(function(p,...)
 if select("#",...)~=0 or not allow(p,"Board") or active[p] or not atDesk(p) then return end
 local info=Data.Career(p)
 if not info then event:FireClient(p,"Error","Profile unavailable") return end
 serial=serial+1
 offers[p]={id=serial,grove=true,expires=now()+J.OfferSeconds}
 event:FireClient(p,"Offer",serial,J.ShiftSeconds,#J.Route,J.PayPerShelf,info.shifts,info.shelves,serviceV.info(p),info)
end)
-- No task, target, time, wage or balance values are accepted from the client.
event.OnServerEvent:Connect(function(p,action,id,...)
    if not allow(p,"Remote") or select("#",...)~=0 or type(id)~="number" or id%1~=0 then return end
    if action=="Career" and id==0 then showCareer(p) return end
    if action=="Resign" then resign(p,id) return end
    if action=="CafeTask" then bar.act(p,id) return end
    if action=="CafePart" or action=="CafeFull" then
        local offer=offers[p]
        if active[p] or not offer or not offer.cafe or id~=offer.id then return end
        offers[p]=nil
        if now()>=offer.expires or not bar.atBoard(p) then
            event:FireClient(p,"Error","Reopen the cafe JOBS board.") return
        end
        profiles[p]=nil
        bar.start(p,id,action=="CafeFull")
        return
    end
    if action=="Assist" then handler(active[p]).assist(p,id) return end
    if action=="Quit" then
        local s=active[p]
        if s and s.id==id then
            if s.cafe then bar.finish(s,"Clocked out")
            elseif s.service then handler(s).finish(s,"Clocked out") else finish(p,s,"Clocked out") end
        end
        return
    end
    local full=action=="StartFull" or action=="ServeFull"
    if (not full and action~="Start" and action~="Serve") or active[p] then return end
    local offer=offers[p]
    if not offer or offer.cafe or id~=offer.id then return end
    offers[p]=nil
    local shifts=Data.StockStats(p)
    local inRange
    inRange=offer.grove and atDesk(p)
    if not shifts or now()>=offer.expires or not inRange then
        event:FireClient(p,"Error","Reopen the Jobs board to start.")
        return
    end
    if full and shifts<K.UnlockShifts then
        event:FireClient(p,"Error","Full-time requires "..K.UnlockShifts.." shifts.")
        return
    end
    profiles[p]=nil
    p:SetAttribute("StockGrove",offer.grove==true)
    if action=="Serve" or action=="ServeFull" then handler(offer).start(p,id,shifts,full) return end
    if not Data.TakeJob(p,"Stocking",full) then event:FireClient(p,"Error","Profile unavailable.") return end
    local s={grove=offer.grove==true,id=id,done=0,target="Pickup",shifts=shifts,ready=now()+J.PickupHold,
        full=full,route=full and K.StockRoute or J.Route,pay=full and K.StockPay or J.PayPerShelf,
        deadline=now()+(full and K.ShiftSeconds or J.ShiftSeconds)}
    if s.grove then
        local route={}
        for i,v in ipairs(s.route) do route[i]=v=="Clothes" and "Meat" or v end
        s.route=route
    end
    active[p]=s
    publish(p,s)
    task.delay(full and K.ShiftSeconds or J.ShiftSeconds,function() expire(p,s) end)
end)

local function act(p,part)
    if not allow(p,"Action") then return end
    local s=active[p]
    if not s or s.busy or s.target~=part.Name then return end
    local t=now()
    if t>=s.deadline then finish(p,s,"Time up") return end
    if t<s.ready then return end
    local root=near(p,part)
    if not root then return end
    if part.Parent~=newer then return end
    local category=s.route[s.done+1]
    if part.Name=='Pickup' then
        if s.box or not Data.GetBalance(p) then
            event:FireClient(p,"Error","Wallet unavailable. Try again.") return
        end
        s.box=Floor.Carry(root,category)
        s.target=category
        s.ready=t+J.StockHold
        publish(p,s)
        return
    end
    if category~=part.Name or not s.box or s.box.Parent~=p.Character then reset(p) return end
    s.busy=true
    local final=s.done+1==#s.route
    local ok,shifts,shelves=Data.PayShelf(p,final)
    if not ok then
        s.busy=false
        event:FireClient(p,"Error",shifts)
        return
    end
    clearBox(s)
    s.done,s.shifts=s.done+1,shifts
    if studio then print("[Town] Restocked",p.UserId,category,s.pay,"shelves",shelves,"shifts",shifts) end
    if final then finish(p,s,"Shift complete") return end
    s.target,s.ready,s.busy="Pickup",t+J.PickupHold,false
    publish(p,s)
end
for _,part in ipairs(newer:GetChildren()) do
 local q=part:FindFirstChild("WorkPrompt")
 if q then q.Triggered:Connect(function(p) act(p,part) end) end
end
