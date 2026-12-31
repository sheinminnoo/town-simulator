-- Anchored server root, lightweight original shop customers and walk cycles.
local Paths=game:GetService("PathfindingService")
local TS=game:GetService("TweenService")
local C=require(script.Parent.Parent.Config.CustomerConfig)
local rgb,vec,cf=Color3.fromRGB,Vector3.new,CFrame.new
local navy=rgb(31,43,72)
local Rig={}
local function part(parent,name,size,frame,color)
    local p=Instance.new("Part")
    p.Name,p.Size,p.CFrame,p.Color=name,size,frame,color
    p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch=true,false,false,false
    p.CastShadow=false
    p.Material=Enum.Material.SmoothPlastic
    p.TopSurface,p.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end
function Rig.new(folder,id,till,side,index)
    local m=Instance.new("Model")
    m.Name="Guest"..id
    local route={}
    for _,pt in ipairs({{1.25,14},{1.25,7},{2,3},{2,0}}) do
        table.insert(route,(till.CFrame*cf(side*pt[1],0.94,pt[2])).Position)
    end
    local r=part(m,"Buyer",vec(1,1,1),cf(route[1]),navy)
    r.Transparency=1
    local skin=({rgb(225,174,126),rgb(154,96,67),rgb(253,207,162)})[1+index%3]
    local coat=({rgb(66,160,162),rgb(235,113,81),rgb(118,121,206),rgb(245,182,69)})[1+index%4]
    local hair=({navy,rgb(116,72,49),rgb(74,44,37)})[1+index%3]
    local joints={}
    local function attach(name,w,h,d,x,y,z,color,pivot,sign)
        local base=cf(x,y+pivot,z)
        local p=part(m,name,vec(w,h,d),r.CFrame*cf(x,y,z),color)
        p.Massless=true
        local joint=Instance.new("Weld")
        joint.Part0,joint.Part1=r,p
        joint.C0,joint.C1=base,cf(0,pivot,0)
        joint.Parent=p
        p.Anchored=false
        if sign then table.insert(joints,{joint,base,sign}) end
        return p
    end
    attach("Coat",1.65,1.78,0.94,0,0.02,0,coat,0)
    attach("Head",1.47,1.4,1.33,0,1.64,0,skin,0)
    attach("Hair",1.58,0.5,1.48,0,2.27,0,hair,0)
    attach("Fringe",0.62,0.37,0.2,-0.45,1.97,-0.64,hair,0)
    attach("Pocket",0.46,0.4,0.05,0.35,0.2,-0.49,navy,0)
    attach("Mouth",0.27,0.055,0.04,0,1.34,-0.675,navy,0)
    for _,sign in ipairs({-1,1}) do
        attach("Eye",0.12,0.19,0.055,sign*0.31,1.65,-0.68,navy,0)
        attach("Sleeve",0.58,1.38,0.76,sign*1.15,0.13,0,coat,0.58,-sign)
        attach("Hand",0.55,0.41,0.68,sign*1.15,-0.76,0,skin,1.47,-sign)
        attach("Leg",0.76,1.69,0.82,sign*0.425,-1.68,0,navy,0.81,sign)
        attach("Shoe",0.78,0.26,0.98,sign*0.425,-2.41,-0.06,coat,1.54,sign)
    end
    m.PrimaryPart=r
    m.Parent=folder
    return {model=m,root=r,route=route,till=till,joints=joints,side=side}
end
local function stop(g)
    if g.move then g.move:Cancel() g.move=nil end
    for _,j in ipairs(g.joints) do
        if j[4] then j[4]:Cancel() j[4]=nil end
        if j[1].Parent then j[1].C0=j[2] end
    end
end
function Rig.remove(g)
    if g then g.removed=true stop(g) g.model:Destroy() end
end
function Rig.spill(g)
    local f=g.till.CFrame*cf(2*g.side,-1.55,-3.5)
    local p=part(g.model,"Spill",vec(3.7,0.1,2.6),f,rgb(56,168,233))
    p.Shape=Enum.PartType.Ball
    p.Transparency=0.16
    local shine=part(p,"Glint",vec(1.1,0.05,0.38),f*cf(0.43,0.05,0.36),rgb(185,233,255))
    shine.Shape=Enum.PartType.Ball
    return p
end
local function routeFor(g,outbound)
    local guide={}
    for i=1,#g.route do guide[i]=g.route[outbound and (#g.route+1-i) or i] end
    local path=Paths:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false,WaypointSpacing=5})
    local points={}
    local ok=pcall(function()
        path:ComputeAsync(guide[1],guide[#guide])
        if path.Status==Enum.PathStatus.Success then
            for _,w in ipairs(path:GetWaypoints()) do
                local p=vec(w.Position.X,guide[1].Y,w.Position.Z)
                if (p-guide[1]).Magnitude>0.6 then table.insert(points,p) end
            end
        end
    end)
    path:Destroy()
    if ok and #points>0 and #points<20 and (points[#points]-guide[#guide]).Magnitude<2 then
        points[#points]=guide[#guide]
        return points
    end
    return guide
end
function Rig.walk(g,outbound)
    local run={}
    g.run=run
    g.halted=false
    local points=routeFor(g,outbound)
    if g.removed or g.halted or run~=g.run then return end
    local info=TweenInfo.new(0.32,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true)
    for _,j in ipairs(g.joints) do
        j[1].C0=j[2]*CFrame.Angles(-0.42*j[3],0,0)
        j[4]=TS:Create(j[1],info,{C0=j[2]*CFrame.Angles(0.42*j[3],0,0)})
        j[4]:Play()
    end
    for _,dst in ipairs(points) do
        if g.removed or g.halted or run~=g.run then return end
        local pos=g.root.Position
        local delta=dst-pos
        if delta.Magnitude>0.08 then
            g.root.CFrame=CFrame.lookAt(pos,dst)
            g.move=TS:Create(g.root,TweenInfo.new(delta.Magnitude/C.WalkSpeed,Enum.EasingStyle.Linear),
                {CFrame=CFrame.lookAt(dst,dst+delta)})
            g.move:Play()
            g.move.Completed:Wait()
        end
    end
    if g.removed or g.halted or run~=g.run then return end
    stop(g)
    Rig.arrive(g,outbound)
end
function Rig.arrive(g,outbound)
    if g.removed then return end
    stop(g)
    local pos=g.route[outbound and 1 or #g.route]
    g.root.CFrame=CFrame.lookAt(pos,pos+g.till.CFrame.ZVector)
end
return Rig
