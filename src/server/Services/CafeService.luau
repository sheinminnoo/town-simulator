-- Shared registry prevents simultaneous market and cafe shifts.
local Players=game:GetService("Players")
local K=require(script.Parent.Parent.Config.CafeConfig)
local Career=require(script.Parent.Parent.Config.CareerConfig)
local Data=require(script.Parent.PlayerData)
local Rig=require(script.Parent.CustomerRig)
local studio=game:GetService("RunService"):IsStudio()
local function now() return workspace:GetServerTimeNow() end
local function make(m,active,event)
    local api,lanes,guests={},{},{}
    local serial,arrival=0,0
    local folder=Instance.new("Folder")
    folder.Name="Diners"
    folder.Parent=m
    -- An empty table waiting for cleanup must not refill on a population change.
    local vacant={}
    local function fill(count)
        local wanted=math.clamp(5-count,0,2)
        for i=1,4 do
            if not vacant[i] and (i<=wanted or lanes[i]) then
                if not guests[i] then
                    local side=i%2==1 and -1 or 1
                    arrival=arrival+1
                    local g=Rig.new(folder,i,m.CafeOrigin,side,arrival+1)
                    local dx=9.46
                    local z=i<=2 and -5.9 or -6
                    local turn=i<=2 and 0 or -side*math.pi/2
                    g.root.CFrame=m.CafeOrigin.CFrame*CFrame.new(9+side*dx,0.94,5+z)*CFrame.Angles(0,turn,0)
                                        for _,joint in ipairs(g.joints or {}) do
                        local limb=joint[1].Part1.Name
                        if limb=="Leg" or limb=="Shoe" then
                            joint[1].C0=joint[2]*CFrame.Angles(math.rad(86),0,0)
                        end
                    end
                    guests[i]=g
                end
            elseif guests[i] then
                Rig.remove(guests[i])
                guests[i]=nil
            end
        end
    end
    local function adjust() fill(#Players:GetPlayers()) end
    Players.PlayerAdded:Connect(adjust)
    Players.PlayerRemoving:Connect(function() task.defer(adjust) end)
    adjust()
        -- Only the server's active shift table grants kitchen access.
    local frame=m.CafeOrigin.CFrame*CFrame.new(9,-1.8,5)
    local gate=m.StaffGate
    local passes={}
    local function revoke(p)
        local pass=passes[p]
        if pass then
            pass.listener:Disconnect()
            pass.folder:Destroy()
            passes[p]=nil
        end
    end
    local function grant(p,ch)
        if passes[p] and passes[p].ch==ch then return end
        revoke(p)
        local folder=Instance.new("Folder")
        folder.Name="BaristaAccess"
        folder.Parent=ch
        local function attach(b)
            if not b:IsA("BasePart") then return end
            local joint=Instance.new("NoCollisionConstraint")
            joint.Part0=gate joint.Part1=b joint.Parent=folder
        end
        for _,b in ipairs(ch:GetDescendants()) do attach(b) end
        passes[p]={folder=folder,ch=ch,listener=ch.DescendantAdded:Connect(attach)}
    end
    local function staff(p)
        local s=active[p]
        return s and s.cafe and s.p==p and lanes[s.lane]==s and now()<s.deadline
    end
    local function protect(p)
        local ch=p.Character
        local h=ch and ch:FindFirstChildOfClass("Humanoid")
        local r=ch and ch:FindFirstChild("HumanoidRootPart")
        if not h or h.Health<=0 or not r then revoke(p) return end
        local v=frame:PointToObjectSpace(r.Position)
        if staff(p) then
            grant(p,ch)
            return math.abs(v.X-15.75)<4.6 and math.abs(v.Z+17.7)<5.8 and v.Y>0 and v.Y<11
        end
        revoke(p)
        if v.Y>.12 and v.Y<12.9 and math.abs(v.X)<18.75 and v.Z> -28 and v.Z< -16.65 then
            h.Sit=false
            local dest=frame*CFrame.new(15.55,3.5,-13.25)*CFrame.Angles(0,math.pi,0)
            ch:PivotTo(dest*r.CFrame:Inverse()*ch:GetPivot())
            r.AssemblyLinearVelocity=Vector3.zero r.AssemblyAngularVelocity=Vector3.zero
        end
    end
    Players.PlayerRemoving:Connect(revoke)
    local leaves={}
    for _,b in ipairs(m:GetChildren()) do
        local side=b:GetAttribute("StaffSlide")
        if side then
            local hinge=frame*CFrame.new(15.75+side*2.72,0,-17.68)
            table.insert(leaves,{part=b,side=side,hinge=hinge,rest=hinge:ToObjectSpace(b.CFrame)})
        end
    end
    local fraction,hold=0,0
    task.spawn(function()
        while m.Parent do
            local t=now()
            for _,p in ipairs(Players:GetPlayers()) do
                if protect(p) then hold=t+.65 end
            end
            local nextFraction=math.clamp(fraction+(t<hold and .23 or -.14),0,1)
            if nextFraction~=fraction then
                fraction=nextFraction
                for _,v in ipairs(leaves) do
                    v.part.CFrame=v.hinge*CFrame.Angles(0,-v.side*math.rad(88)*fraction,0)*v.rest
                end
            end
            task.wait(fraction>0 and fraction<1 and .04 or .12)
        end
        for p in pairs(passes) do revoke(p) end
    end)

    local function near(p,b,range)
        local ch=p.Character
        local h=ch and ch:FindFirstChildOfClass("Humanoid")
        local r=ch and ch:FindFirstChild("HumanoidRootPart")
        if p.Parent~=Players or not h or h.Health<=0 or not r or not b or not b.Anchored
            or not b:IsDescendantOf(m) or not ((r.Position-b.Position).Magnitude<=range+0.4) then return false end
        local v=m.CafeOrigin.CFrame:PointToObjectSpace(r.Position)
                if not (math.abs(v.X-9)<18.6 and v.Z<18.9 and v.Z> -22.6 and v.Y> -1.7 and v.Y<9.8) then return false end
        if b==m.Jobs then return v.Z<12.45 and v.Z>7.4 and v.Y<5.5 and not h.SeatPart end
        if h.SeatPart or not staff(p) then return false end
        if b==m.Wash or b==m.Brew1 or b==m.Brew2 or b==m.Kitchen1 or b==m.Kitchen2 then
            return v.Z< -14.25 and v.Z> -19.2 and v.Y<4.9
        end
        return v.Z> -11
    end
    function api.atBoard(p) return m.Jobs.WorkPrompt.Enabled and near(p,m.Jobs,K.Range) end
    local function describe(plan)
        return {tasks=#plan.route,seconds=plan.seconds,pay=plan.pay,rounds=plan.rounds}
    end
    function api.offer(p,id,info)
        event:FireClient(p,"CafeOffer",id,info,describe(K.Part),describe(K.Full),K.Bonus,K.QuickSeconds)
        return now()+K.OfferSeconds
    end
    local function mess(s)
        for _,n in ipairs({"Cup","Coffee","Plate","Crumbs","Spill"}) do
            local show=(n=="Spill" and s.kind=="Mop") or (n=="Crumbs" and s.kind=="Kitchen")
                or (s.kind=="Clear" and (n=="Cup" or n=="Plate" or n=="Coffee"))
            m[n..s.lane].Transparency=show and 0 or 1
        end
    end
    -- Cosmetic parts never authorise a reward or consume a player's inventory.
    local function tray(s)
        if s.tray then s.tray:Destroy() s.tray=nil end
        if s.kind~="Serve" and s.kind~="Wash" then return end
        local ch=s.p.Character
        local root=ch and ch:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local bin=Instance.new("Model")
        bin.Name="BaristaTray"
        local function add(n,x,y)
            local b=m[n..s.lane]:Clone()
            b.Anchored,b.Massless,b.Transparency=false,true,0
            b.CFrame=root.CFrame*CFrame.new(x,y,-1.75)
            local joint=Instance.new("WeldConstraint")
            joint.Part0,joint.Part1=root,b
            joint.Parent=b
            b.Parent=bin
        end
        if s.kind=="Wash" then
            add("Plate",0,0.04)
            add("Cup",0,0.58)
        else
            add("Cup",0,0.35)
            add("Coffee",0,0.83)
        end
        s.tray=bin
        bin.Parent=ch
    end
    -- The served guest and the dirty dishes have independent lifetimes.
    -- CustomerRig reverses this entrance-to-table route when outbound.
    local function depart(s)
        local i=s.lane
        local g=guests[i]
        guests[i]=nil
        vacant[i]=true
        if not g then return end
        local side=i==1 and -1 or 1
        local function point(x,z)
            return (m.CafeOrigin.CFrame*CFrame.new(9+side*x,0.94,5+z)).Position
        end
        g.route={point(2,24),point(2,14),point(2,-5.9),point(9.46,-5.9)}
        local function dispose()
            if not g.removed then Rig.remove(g) end
        end
        local function move()
            if g.removed then return end
            for _,j in ipairs(g.joints or {}) do j[1].C0=j[2] end
            g.model.Name="Leaving"..i
            local ok,err=pcall(Rig.walk,g,true)
            if not ok and studio then warn("[Town] Cafe exit",err) end
            dispose()
        end
        -- Keep the short thank-you visible. Never block Clear or the next order.
        task.delay(0.65,move)
        task.delay(8,dispose)
    end
    local nextRecipe=0
local menu={
 {"Oat latte","Steam oat milk","Pour espresso","D6AB7A"},
 {"Dark mocha","Mix cocoa","Extract shot","754231"},
 {"House coffee","Grind beans","Brew coffee","502917"}
}
local function publish(s)
        local p=s.p
        local k=s.plan.route[s.done+1]
        if k=="Brew" and not s.prepared then
            nextRecipe=nextRecipe%#menu+1 s.recipe=menu[nextRecipe]
            vacant[s.lane]=nil
            adjust()
        end
        local spec=K.Tasks[k]
        local suffix=tostring(s.lane)
        local name=k..suffix
        if k=="Serve" or k=="Clear" then name="Table"..suffix
        elseif k=="Mop" then name="Spill"..suffix
        elseif k=="Wash" then name="Wash" end
        if k=="Brew" then
            if s.prepared then
                spec={s.recipe[3],"Brew","ESPRESSO "..suffix,1.35}
            else
                name="Kitchen"..suffix
                spec={s.recipe[2],"Prepare","PREP "..suffix,.9}
            end
            p:SetAttribute("StockOrderName",s.recipe[1])
            m["Coffee"..suffix].Color=Color3.fromHex(s.recipe[4])
        elseif k=="Serve" then
            spec={"Serve "..s.recipe[1],"Serve","TABLE "..suffix,.55}
        end
        m["Pour"..suffix].Transparency=k=="Brew" and s.prepared and 0 or 1
        m["Foam"..suffix].Transparency=k=="Serve" and 0 or 1
        serial=serial+1
        s.step,s.kind,s.part=serial,k,m[name]
        local t=now()
        if k=="Brew" then if not s.prepared then s.fast=t+K.QuickSeconds end elseif k~="Serve" then s.fast=nil end
        s.ready=t+spec[4]
        mess(s)
        tray(s)
        local fields={Id=s.id,Full=s.full,Total=#s.plan.route,Deadline=s.deadline,Done=s.done,
            Earned=s.earned,Hint=spec[1],Stage=k,Step=s.step,Group=name,Reach=K.Range,
            CafeLabel=spec[3],CafeAction=spec[2],CafeHold=spec[4],CafeLane=s.lane,CafeBonus=K.Bonus}
        p:SetAttribute("StockFast",s.fast)
        for n,v in pairs(fields) do p:SetAttribute("Stock"..n,v) end
        p:SetAttribute("StockTarget","Cafe")
    end
    function api.finish(s,why,silent)
        if active[s.p]~=s then return end
        local p=s.p
        active[p],lanes[s.lane],s.kind=nil,nil,nil
        revoke(p)
        if not silent then protect(p) end
        m["Pour"..s.lane].Transparency=1
        m["Foam"..s.lane].Transparency=1
        p:SetAttribute("StockOrderName",nil)
        mess(s)
        tray(s)
        local i=s.lane
        if vacant[i] then
            -- Give the empty table a short break. A new order takes priority.
            local token={}
            vacant[i]=token
            task.delay(8,function()
                if vacant[i]~=token then return end
                vacant[i]=nil
                adjust()
            end)
        end
        adjust()
        if silent then return end
        p:SetAttribute("StockTarget",nil)
        for _,n in ipairs({"Id","Full","Total","Deadline","Done","Earned","Hint","Stage","Step",
            "Group","Fast","Reach","CafeLabel","CafeAction","CafeHold","CafeLane","CafeBonus"}) do
            p:SetAttribute("Stock"..n,nil)
        end
        event:FireClient(p,"CafeEnd",why,s.done,s.earned,s.shifts,s.happy,s.full,Career.UnlockShifts)
    end
    function api.start(p,id,full)
        local lane
        for i=1,2 do if not lanes[i] then lane=i break end end
        if not lane then event:FireClient(p,"Error","Both barista spots are busy.") return end
        local info=Data.Career(p)
        if not info or not Data.TakeJob(p,"Barista",full) then
            event:FireClient(p,"Error","Check your career progress.") return
        end
        local plan=full and K.Full or K.Part
        local s={cafe=true,p=p,id=id,full=full,lane=lane,plan=plan,shifts=info.shifts,
            done=0,earned=0,happy=0,deadline=now()+plan.seconds}
        lanes[lane],active[p]=s,s
        protect(p)
        publish(s)
        local function expire()
            if active[p]~=s then return end
            local left=s.deadline-now()
            if left>0 then task.delay(left,expire) else api.finish(s,"Time up") end
        end
        task.delay(plan.seconds,expire)
    end
    function api.act(p,id)
        local s=active[p]
        if not s or not s.cafe or s.step~=id or s.busy then return end
        local t=now()
        if t>=s.deadline then api.finish(s,"Time up") return end
        if t<s.ready or not near(p,s.part,K.Range) then return end
        s.busy=true
        if s.kind=="Brew" and not s.prepared then
            s.prepared=true
            publish(s)
            s.busy=false
            return
        end
        local quick=s.kind=="Serve" and t<=s.fast
        local final=s.done+1==#s.plan.route
        local ok,pay,total=Data.PayCafe(p,s.kind,quick,final)
        if not ok then s.busy=false event:FireClient(p,"Error",pay) return end
        s.prepared=nil
        s.done,s.earned,s.shifts=s.done+1,s.earned+pay,total
        if quick then s.happy=s.happy+1 end
        if s.kind=="Serve" then depart(s) end
        if studio then print("[Town] Cafe",p.UserId,s.kind,pay,"tasks",s.done,"shifts",total) end
        if final then api.finish(s,"Shift complete") else publish(s) end
        s.busy=false
    end
    return api
end
return make