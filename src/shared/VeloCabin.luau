-- Velo interior. The live road is visible through the transparent windscreen.
local F,A,V,C=CFrame.new,CFrame.Angles,Vector3.new,Color3.fromRGB
local pi=math.pi
local ball,tube=Enum.PartType.Ball,Enum.PartType.Cylinder
local black,coal,hide,grain=C(6,8,11),C(15,18,23),C(28,32,38),C(45,50,56)
local silver,steel,gray=C(198,204,211),C(129,139,149),C(76,82,93)
local fire,red,ice=C(242,109,24),C(227,39,35),C(241,247,255)
local function new(gui,driver)
    local frame=Instance.new("ScreenGui")
    frame.Name="VeloInterior"
    frame.IgnoreGuiInset=true
    frame.ScreenInsets=Enum.ScreenInsets.None
    frame.ClipToDeviceSafeArea=false
    frame.ResetOnSpawn=false
    frame.DisplayOrder=11
    frame.Enabled=false
    local vp=Instance.new("ViewportFrame")
    vp.Name="Cockpit"
    vp.AnchorPoint=Vector2.new(0.5,1)
    vp.Position=UDim2.fromScale(0.5,1)
    vp.BackgroundTransparency=1
    vp.Active=false
    vp.Ambient=C(148,153,166)
    vp.LightColor=C(251,243,229)
    vp.LightDirection=V(-0.35,-0.88,-0.5)
    local cam=Instance.new("Camera")
    cam.CFrame=F()
    cam.FieldOfView=53.13
    cam.Parent=vp
    vp.CurrentCamera=cam
    local function part(n,col,w,h,d,cf,shape)
        local b=Instance.new("Part")
        b.Name=n
        if shape==ball then
            local mesh=Instance.new("SpecialMesh")
            mesh.MeshType=Enum.MeshType.Sphere
            mesh.Parent=b
        elseif shape then b.Shape=shape end
        b.Size=V(w,h,d)
        b.Color=col
        b.Material=Enum.Material.SmoothPlastic
        b.Anchored=true
        b.CanCollide=false
        b.CastShadow=false
        b.CFrame=cf
        b.Parent=vp
        return b
    end
    local face=A(0,pi/2,0)
    local function disk(n,col,r,depth,cf)
        return part(n,col,depth,2*r,2*r,cf*face,tube)
    end
    local function bar(n,col,w,h,cf)
        return part(n,col,w,h,h,cf,tube)
    end
    -- Wraparound dash and deep cowl. Each section angles toward the driver.
    part("Footwell",black,46,7.4,1.4,F(0,-5.15,-14))
    part("Brow",hide,35,1.85,4.6,F(0,-1.64,-14.2),ball)
    part("Hood",coal,10.4,3.1,3.4,F(0,-1.65,-13.32),ball)
    part("Lip",gray,9.3,2.87,2.24,F(0,-1.72,-12.75),ball)
    part("Pod",black,9.17,2.84,2.25,F(0,-1.79,-12.64),ball)
    part("Lower",black,8,2.6,0.7,F(0,-3.52,-12.03))
    bar("Ledge",grain,6.95,0.13,F(0,-2.86,-11.5))
    local needles={}
    local function dial(x,y,r,count,main)
        local c=F(x,y,-11.27)
        disk("Bezel",coal,r+0.091,0.24,c)
        disk("Steel",steel,r+0.03,0.075,c*F(0,0,0.145))
        disk("Dial",black,r,0.06,c*F(0,0,0.205))
        disk("Face",hide,r*0.67,0.034,c*F(0,0,0.25))
        for j=0,count do
            local a=math.rad(220-260*j/count)
            local bold=j%4==0
            local len=r*(bold and 0.19 or 0.103)
            local tint=j>=count*0.8 and red or bold and ice or steel
            part("Index",tint,len,main and 0.029 or 0.021,0.02,c*A(0,0,a)*F(r*0.92-len/2,0,0.27))
        end
        local p=part("Pointer",fire,r*0.37,0.045,0.025,c)
        needles[#needles+1]={p,c*F(0,0,0.3),r}
    end
    dial(0,-1.73,0.82,28,true)
    dial(-1.54,-1.85,0.49,12)
    dial(1.54,-1.85,0.49,12)
    local trim={}
    for _,s in ipairs({-1,1}) do
        local cheek=F(6.76*s,-2.4,-11.76)*A(0,-s*0.24,-s*0.077)
        part("Bolster",coal,6.7,2.55,1.82,cheek)
        bar("Seam",grain,6.49,0.09,cheek*F(0,0.65,0.94))
        bar("Trim",steel,6.52,0.051,cheek*F(0,-0.89,0.94))
        part("Door",hide,9,4.37,1.63,F(10.1*s,-3.52,-10.86)*A(0,-0.34*s,0.27*s))
        part("Panel",coal,8,3.14,1.4,F(9.4*s,-4.29,-10.51)*A(0,-0.33*s,0.27*s))
        bar("Piping",gray,7.23,0.055,F(8.59*s,-3.42,-9.6)*A(0,-s*0.32,s*0.30))
        bar("Inlay",fire,5.2,0.037,F(7.72*s,-3.26,-9.51)*A(0,-s*0.32,s*0.30))
        local vent=F(5.11*s,-2.54,-10.26)*A(0,-s*0.28,-s*0.115)
        part("Housing",grain,2.24,0.96,0.35,vent)
        part("Louvre",black,2.14,0.84,0.32,vent*F(0,0,0.07))
        for j=-3,3 do
            part("Slat",hide,0.103,0.73,0.12,vent*F(j*0.265,0,0.24)*A(0,0,-s*0.23))
        end
        bar("Roller",silver,0.4,0.055,vent*F(0,-0.21,0.33))
        local bridge=F(3.28*s,-2.32,-10.85)*A(0,-s*0.11,s*0.24)
        bar("Bracket",steel,2.13,0.59,bridge*A(0,0,pi/2))
        for i=-1,1 do
            local knob=bridge*F(0,i*0.78,0.21)
            disk("Barrel",silver,0.292,0.63,knob)
            disk("Ring",gray,0.27,0.13,knob*F(0,0,0.34))
            disk("Key",coal,0.226,0.14,knob*F(0,0,0.407))
            bar("Tick",i==0 and fire or ice,0.105,0.029,knob*F(0,0.089,0.49))
        end
        local tab=F(2.66*s,-2.21,-10.16)*A(0,0,s*0.23)
        part("Paddle",gray,0.43,1.38,0.17,tab)
        bar("Minus",silver,0.21,0.033,tab*F(0,0.41,0.1))
        if s==1 then bar("Plus",silver,0.21,0.033,tab*F(0,0.41,0.1)*A(0,0,pi/2)) end
        local wing={}
        local function edge(n,col,w,h,d,shape)
            local b=part(n,col,w,h,d,F(),shape)
            wing[#wing+1]=b
        end
        edge("A-pillar",black,1.08,9,0.9)
        edge("Binding",hide,0.17,9,0.18)
        edge("SideMirror",coal,2.95,1.57,0.68,ball)
        edge("Glass",gray,2.68,1.26,0.55,ball)
        edge("MirrorTrim",fire,2.48,0.115,0.26,ball)
        edge("DoorRail",coal,9,0.57,1.25)
        trim[s]=wing
    end
    local roof=part("Roof",black,52,1.7,1.5,F())
    local headliner=part("Headliner",coal,52,0.18,0.46,F())
    local mirror=part("Mirror",black,3.85,1.05,0.27,F())
    local glass=part("SmokedGlass",gray,3.58,0.84,0.27,F())
    local stalk=part("Stem",coal,0.3,1.5,0.25,F())
    local wheel,badge={},{}
    local function mount(group,col,w,h,d,cf,shape)
        local b=part("Wheel",col,w,h,d,cf,shape)
        group[#group+1]={b,cf}
    end
    local R=3.03
    local center=F(0,-3.52,-9.42)
    local function ring(a,len,r,col,th)
        local m=F(R*math.cos(a),R*math.sin(a),0)*A(0,0,a+pi/2)
        mount(wheel,col,len,th,th,m,tube)
    end
    for i=0,47 do
        local a=i*pi/24
        local grip=math.abs(math.cos(a))>0.886
        ring(a,0.465,R,grip and fire or coal,grip and 0.53 or 0.49)
    end
    ring(pi/2,0.123,R,fire,0.506)
    for _,s in ipairs({-1,1}) do
        local spoke=F(s*1.83,0.07,0)*A(0,0,s*0.13)
        mount(wheel,silver,2.08,0.96,0.25,spoke)
        mount(wheel,coal,2.14,0.8,0.27,spoke*F(0,0,0.059))
        mount(wheel,black,1.45,0.51,0.14,spoke*F(0,0,0.178))
        for i=-1,1 do
            local at=spoke*F(i*0.338,0,0.25)
            mount(wheel,grain,0.276,0.31,0.091,at)
            mount(wheel,i==0 and fire or silver,0.109,0.027,0.026,at*F(0,0,0.052))
        end
        local thumb=F(1.59*s,-0.69,0.02)
        mount(wheel,grain,0.35,0.6,0.6,thumb*face,tube)
        mount(wheel,s==1 and red or gray,0.21,0.42,0.42,thumb*F(0,0,0.166)*face,tube)
        mount(wheel,steel,0.19,2.19,0.24,F(0.51*s,-1.83,0)*A(0,0,-s*0.16))
    end
    local function boss(group,col,z,d,r)
        mount(group,col,d,r*2,r*2,F(0,0,z)*face,tube)
    end
    boss(wheel,black,0.01,0.47,1.17)
    boss(wheel,grain,0.217,0.22,1.088)
    boss(badge,coal,0.333,0.24,1.02)
    boss(badge,silver,0.464,0.035,0.689)
    boss(badge,black,0.484,0.035,0.66)
    boss(badge,hide,0.51,0.027,0.576)
    for _,s in ipairs({-1,1}) do
        mount(badge,silver,0.085,0.47,0.037,F(s*0.126,0,0.53)*A(0,0,-s*0.55))
    end
    local hands={}
    for _,s in ipairs({-1,1}) do
        local g={}
        local limb=driver and (driver:FindFirstChild(s<0 and "LeftHand" or "RightHand") or driver:FindFirstChild(s<0 and "Left Arm" or "Right Arm"))
        local skin=limb and limb.Color or C(181,123,88)
        local arm=part("Arm",skin,0.79,2.38,0.79,F(),ball)
        hands[s]={group=g,arm=arm}
        mount(g,skin,0.71,1.05,0.49,F(0.109*s,-0.123,0.1)*A(0,0,0.11*s),ball)
        mount(g,skin,0.61,0.79,0.48,F(0.13*s,-0.44,0.048),ball)
        for j=0,3 do
            local kn=F(0.19*s,0.378-j*0.207,-0.12)*A(0,0,0.13*s)
            mount(g,skin,0.58,0.248,0.53,kn,ball)
            mount(g,skin,0.55,0.231,0.262,kn*F(-0.18*s,0.04,-0.225),ball)
        end
        mount(g,skin,0.35,0.72,0.323,F(-0.14*s,0.032,0.26)*A(0,0,s*0.56),ball)
        mount(g,skin,0.23,0.46,0.25,F(-0.35*s,0.356,0.25)*A(0,0,s*0.63),ball)
    end
    local function place(g,m)
        for _,a in ipairs(g)do a[1].CFrame=m*a[2] end
    end
    local function text(name,x,y,w,h,col)
        local t=Instance.new("TextLabel")
        t.Name=name
        t.AnchorPoint=Vector2.new(0.5,0.5)
        t.Font=Enum.Font.GothamBold
        t.TextScaled=true
        t.TextColor3=col
        t.BackgroundTransparency=1
        t.Text=""
        t.ZIndex=2
        t.Parent=frame
        return {t,x,y,w,h}
    end
    local speed=text("Speed",0,0.653,0.085,0.048,ice)
    local units=text("Units",0,0.686,0.066,0.018,steel)
    units[1].Text="KM/H"
    local gear=text("Gear",-0.1404,0.669,0.045,0.038,ice)
    local rpm=text("Load",0.1404,0.669,0.052,0.031,fire)
    local function layout()
        local w,h=frame.AbsoluteSize.X,frame.AbsoluteSize.Y
        if w<2 or h<2 then return end
        local span=math.min(math.max(h,w/2.05),h*1.18,w/1.56)
        vp.Size=UDim2.fromOffset(w,span)
        local half=w*5/span
        for _,t in ipairs({speed,units,gear,rpm}) do
            t[1].Position=UDim2.new(0.5,span*t[2],1,(t[3]-1)*span)
            t[1].Size=UDim2.fromOffset(t[4]*span,t[5]*span)
        end
        for s,e in pairs(trim) do
            local x=half*0.69
            e[1].CFrame=F(s*x,2.73,-10)*A(0,0,s*0.41)
            e[2].CFrame=F(s*(x-0.49),2.73,-9.64)*A(0,0,s*0.41)
            local m=F(s*half*0.907,0.14,-10.7)*A(0,-s*0.24,-s*0.095)
            e[3].CFrame=m
            e[4].CFrame=m*F(0,0.035,0.132)
            e[5].CFrame=m*F(0,0.59,0.058)
            e[6].CFrame=F(s*(half+1.9),-0.83,-10.76)*A(0,0,s*0.145)
        end
        local y=(h/span-0.5)*10
        roof.CFrame=F(0,y+0.45,-10)
        headliner.CFrame=F(0,y-0.49,-10)
        local m=F(half*0.498,y-1.05,-10)*A(0,-0.12,0.034)
        mirror.CFrame=m
        glass.CFrame=m*F(0,0,0.048)
        stalk.CFrame=m*F(0,0.74,-0.22)
    end
    local blades={}
    for i=1,2 do
        local base=F(i==1 and -1.48 or 3.88,-0.73,-12.25)
        blades[i]={base,part("WiperArm",coal,2.36,0.055,0.058,F()),part("Rubber",black,3.52,0.095,0.087,F())}
    end
    local phase=0
    local last,lastHand,reach=nil,nil,0
    local prevKm,prevGear,lastPower
    local function draw(dt,steer,horn,velocity,parked,running,gas,wet)
        if wet or phase>0 or not last then
            phase=phase+dt*5.25
            if phase>=2*pi then phase=phase%(2*pi) end
            if not wet and (phase<dt*5.25 or phase==dt*5.25) then phase=0 end
            for _,blade in ipairs(blades) do
                local swing=blade[1]*A(0,0,-0.095-0.63*(1-math.cos(phase)))
                blade[2].CFrame=swing*F(-1.18,0,0)
                blade[3].CFrame=swing*F(-3.1,0.068,0)
            end
        end
        local km=math.floor(math.abs(velocity)*1.008+0.5)
        local mode=parked and km<=1 and "P" or velocity< -0.5 and "R" or velocity>0.5 and "D" or "N"
        local load=running and math.min(1,0.12+km/96+(gas and 0.14 or 0)) or 0
        if km~=prevKm or mode~=prevGear or load~=lastPower then
            speed[1].Text=tostring(km)
            gear[1].Text=mode
            rpm[1].Text=running and string.format("%.1f",load*8) or "–"
            local pos={math.min(km/90,1),mode=="P" and 0 or mode=="R" and 0.19 or mode=="D" and 0.74 or 0.42,load}
            for i,k in ipairs(needles) do
                k[1].CFrame=k[2]*A(0,0,math.rad(220-pos[i]*260))*F(k[3]*0.775,0,0)
            end
            prevKm,prevGear,lastPower=km,mode,load
        end
        reach=math.clamp(reach+(horn and 7 or -6)*dt,0,1)
        local blend=reach*reach*(3-2*reach)
        local spin=-steer*0.59
        if last and math.abs(spin-last)<0.001 and lastHand==reach then return end
        last,lastHand=spin,reach
        local hub=center*A(0,0,spin)
        local push=0.092*math.clamp((blend-0.76)/0.24,0,1)
        place(wheel,hub)
        place(badge,hub*F(0,0,-push))
        for s,g in pairs(hands) do
            local grip=hub*F(s*3,0.293,0.243)*A(0,0,s*0.165)
            if s==1 then
                grip=grip:Lerp(center*F(0.09,0.02,0.83-push)*A(0,0,0.74),blend)*F(0,0,math.sin(blend*pi)*0.68)
            end
            place(g.group,grip)
            local wrist=(grip*F(0.112*s,-0.43,0.035)).Position
            local elbow=V(3.37*s,-6.79,-7.2)
            g.arm.Size=V(0.754,0.74,(wrist-elbow).Magnitude+0.63)
            g.arm.CFrame=CFrame.lookAt((wrist+elbow)*0.5,wrist)
        end
    end
    vp.Parent=frame
    frame.Parent=gui
    frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
    layout()
    draw(0,0,false,0,false,true,false)
    return {Frame=frame,Draw=draw}
end
return table.freeze({New=new})