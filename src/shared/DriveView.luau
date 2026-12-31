-- ReplicatedStorage / DriveView. Only the driver gets this cosmetic model.
-- The server keeps the real chassis, driver seat and collisions.
local F,A=CFrame.new,CFrame.Angles
local View={}
View.__index=View
local function hide(self,obj)
    if self.hidden[obj]==nil then self.hidden[obj]=obj.LocalTransparencyModifier end
    obj.LocalTransparencyModifier=1
end
function View.new(root,character)
    local self=setmetatable({root=root,hidden={},wheels={},lamps={},spin=0,pose=root.CFrame},View)
    local proxy=Instance.new("Model")
    proxy.Name="LocalRide"
    self.model=proxy
    for _,v in ipairs(root.Parent:GetChildren()) do
        if v:IsA("Part") and not v:IsA("Seat") then
            local copy=v:Clone()
            for _,child in ipairs(copy:GetChildren()) do
                if not child:IsA("SurfaceGui") then child:Destroy() end
            end
            copy.Anchored,copy.CanCollide,copy.CanTouch,copy.CanQuery=true,false,false,false
            copy.LocalTransparencyModifier=0
            local n=v.Name
            if n=="Screen" or n=="SideGlass" then copy.Transparency=0.06 end
            if n=="Cab" then
                for _,face in ipairs(v:GetChildren()) do
                    if face:IsA("SurfaceGui") then self.hidden[face]=face.Enabled face.Enabled=false end
                end
            end
            if n=="Spoke" or n=="Tyre" or n=="Hub" or n=="Rim" then
                local localCF=root.CFrame:ToObjectSpace(v.CFrame)
                local q=localCF.Position
                local pivot=F(q.X>0 and 3.19 or -3.19,q.Y,q.Z)
                table.insert(self.wheels,{copy,pivot,pivot:ToObjectSpace(localCF),q.Z<0})
            elseif n=="Left" or n=="Right" or n=="Headlamp" or n=="Reverse" then
                table.insert(self.lamps,{copy,v})
            end
            copy.Parent=proxy
            if v==root then proxy.PrimaryPart=copy end
            hide(self,v)
        end
    end
    if character then
        for _,v in ipairs(character:GetDescendants()) do
            if v:IsA("BasePart") or v:IsA("Decal") then hide(self,v) end
        end
    end
    proxy.Parent=workspace
    return self
end
function View:destroy()
    self.model:Destroy()
    for v,old in pairs(self.hidden) do
        if v.Parent then
            if v:IsA("SurfaceGui") then v.Enabled=old else v.LocalTransparencyModifier=old end
        end
    end
end
function View:render(dt,sample,now)
    local speed,yaw=0,0
    local target=self.root.CFrame
    if sample and now-sample.t<0.24 then
        speed,yaw=sample.speed,sample.yaw
        -- Short dead reckoning covers the interval between two server updates.
        local age=math.clamp(now-sample.t,0,0.125)
        local rot=A(0,yaw*age/2,0)
        target=sample.cf*rot*F(0,0,-age*speed)*rot
    end
    local rot=A(0,yaw*dt/2,0)
    local predicted=self.pose*rot*F(0,0,-speed*dt)*rot
    local blend=1-math.exp(-16*dt)
    if (target.Position-predicted.Position).Magnitude>5 or dt>0.15 then blend=1 end
    self.pose=predicted:Lerp(target,blend)
    if speed~=0 or not self.lastPose or self.pose~=self.lastPose then
        self.lastPose=self.pose
        self.model:PivotTo(self.pose)
        self.spin=(self.spin-speed*dt/1.08)%(2*math.pi)
        local steer=math.abs(speed)>0.4 and math.atan(7*yaw/speed) or 0
        local roll=A(self.spin,0,0)
        local front=A(0,steer,0)*roll
        for _,w in ipairs(self.wheels) do
            w[1].CFrame=self.pose*w[2]*(w[4] and front or roll)*w[3]
        end
    end
    for _,pair in ipairs(self.lamps) do
        if pair[1].Material~=pair[2].Material or pair[1].Color~=pair[2].Color then
            pair[1].Material,pair[1].Color=pair[2].Material,pair[2].Color
        end
    end
    return self.pose
end
return View
