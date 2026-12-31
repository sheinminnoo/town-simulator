-- Aster Velo / original procedural sport coupe. Front is local -Z.
local V,F,A,rgb=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local ink=rgb(17,22,31)
local carbon=rgb(33,40,53)
local alloy=rgb(177,194,208)
local tint=rgb(27,47,65)
local function make(id,kind,config,origin)
    local taxi=kind=="Taxi"
    local paint=taxi and config.Color or rgb(245,120,26)
    local deep=taxi and rgb(198,114,14) or rgb(169,54,13)
    local model=Instance.new("Model")
    model.Name="Ride"..id
    model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    local root
    local function part(n,x,y,z,w,h,d,c,rot,class,parent)
        local b=Instance.new(class or "Part")
        b.Name=n
        b.Size=V(w,h,d)
        b.Color=c
        b.Material=Enum.Material.SmoothPlastic
        b.Anchored=root==nil
        b.Massless=root~=nil
        b.CanCollide=root==nil
        b.CanTouch=false
        b.CanQuery=root==nil
        b.CastShadow=(root==nil or n=="Canopy")
        b.CFrame=origin*F(x,y,z)*(rot or F())
        if root then
            local door=x<0 and (n=="Door" or n=="Vent" or n=="Cut" or n=="Mirror" or n=="Quarter" and z<0 or n=="Glass" and x< -2)
            local wheel=n=="Tyre" or door
            local joint=Instance.new(wheel and "Weld" or "WeldConstraint")
            if wheel then
                joint.Name=door and "Hinge" or "WheelWeld"
                joint.C0=root.CFrame:ToObjectSpace(b.CFrame)
            end
            joint.Part0=parent or root
            joint.Part1=b
            joint.Parent=b
        end
        b.Parent=model
        return b
    end
    root=part("Chassis",0,1.86,0,5.52,1.46,10.6,paint)
    model.PrimaryPart=root
    root:SetAttribute("VeloBuild","1.0.2")
    root.RootPriority=127
    root.Transparency=1
    part("Front",0,1.86,-3.79,5.52,1.46,3.02,paint)
    part("Rear",0,1.86,3.79,5.52,1.46,3.02,paint)
    part("Floor",0,1.13,0,5.51,0.28,4.58,carbon)
    part("Console",0,1.72,0,0.55,1.1,4.58,ink)
    for _,s in ipairs({-1,1}) do
        part("Cushion",1.13*s,1.05,0.62,1.94,0.27,1.79,carbon)
        part("Backrest",1.13*s,2.21,1.49,1.92,1.83,0.25,ink,A(0.11,0,0))
        part("Pad",1.13*s,3.32,1.63,1.1,0.64,0.26,carbon)
    end
    local seat=part("Driver",-1.08,0.82,0.52,2,0.25,2,ink,nil,"Seat")
    seat.Transparency=1
    part("Sill",0,1.03,0,5.76,0.43,10.85,ink)
    part("Splitter",0,0.85,-5.46,6.31,0.21,0.98,ink)
    part("Nose",0,1.59,-5.42,5.8,1.24,0.78,paint)
    part("Intake",0,1.39,-5.83,3.11,0.75,0.12,ink)
    part("Bonnet",0,2.62,-3.92,5.76,0.25,3.63,paint,A(-0.24,0,0))
    for _,side in ipairs({-1,1}) do
        part("HoodLine",side*1.57,2.75,-3.99,0.11,0.045,3.36,deep,A(-0.24,-side*0.18,0))
        part("Aero",side*2.08,2.84,-3.68,0.47,0.057,0.91,ink,A(-0.24,-side*0.18,0))
        part("Lip",side*2.86,1.19,-5.53,0.24,0.54,0.74,deep)
        for i=-1,1 do
            part("IntakeSlat",side*2.22,1.41+i*0.16,-5.91,0.94,0.043,0.07,ink)
        end
    end
    part("Waist",0,2.62,3.77,5.86,0.55,3.0,paint)
    part("Dash",0,2.62,-1.85,5.58,0.55,1.1,ink)
    part("Glass",0,3.99,-1.81,5.24,3.15,0.14,tint,A(0.807,0,0)).Transparency=0.79
    part("Canopy",0,5.10,0.55,5.12,0.19,2.56,ink)
    part("RearGlass",0,4.02,2.95,5.19,3.16,0.16,tint,A(-0.831,0,0)).Transparency=0.76
    part("Deck",0,2.93,4.6,6.06,0.36,1.75,paint)
    part("Tail",0,2.45,5.32,6.28,0.81,0.38,carbon)
    part("Blade",0,2.65,5.55,5.82,0.085,0.08,rgb(156,31,31))
    part("Valance",0,1.58,5.29,6.04,0.94,0.48,paint)
    part("Diffuser",0,1.08,5.44,6.05,0.42,0.42,ink)
    part("Tag",0,1.78,5.56,1.78,0.52,0.08,alloy)
    for _,s in ipairs({-1,1}) do
        part("Glass",s*2.65,4.00,0.55,0.13,2.20,2.57,tint,A(0,0,s*0.09)).Transparency=0.84
        part("A",s*2.62,3.99,-1.81,0.16,3.22,0.17,paint,A(0.807,0,0))
        part("C",s*2.6,4.02,2.95,0.25,3.19,0.19,paint,A(-0.831,0,0))
        for _,z in ipairs({-1,1}) do
            part("Quarter",s*2.655,4.00,0.55+2.43*z,0.13,2.16,2.33,tint,z>0 and A(0,math.pi,0) or F(),"WedgePart").Transparency=0.75
            part("Flare",s*2.84,2.57,z*3.63,0.84,0.49,2.73,paint,A(0.105*z,0,-s*0.12))
            local tyre=part("Tyre",3.04*s,1.09,3.62*z,0.89,2.18,2.18,ink)
            tyre.Shape=Enum.PartType.Cylinder
            local function disc(n,x,r,c)
                part(n,x*s,1.09,3.62*z,0.09,r,r,c,nil,nil,tyre).Shape=Enum.PartType.Cylinder
            end
            disc("Alloy",3.49,1.66,alloy)
            disc("WheelWell",3.54,1.51,carbon)
            for j=0,2 do
                part("Spoke",3.59*s,1.09,3.62*z,0.07,0.13,1.5,ink,A(j*math.pi/3,0,0),nil,tyre)
            end
            disc("Cap",3.63,0.34,paint)
        end
        part("Door",s*2.89,2.02,0,0.5,1.83,4.58,paint)
        part("Vent",s*3.158,1.95,1.53,0.05,1.25,1.14,ink,A(0.19,0,0),"WedgePart")
        part("Cut",s*3.17,1.42,-0.27,0.08,0.12,4.2,deep,A(0.13,0,0))
        part("Skirt",s*3.08,0.98,0,0.46,0.28,5.16,carbon)
        part("Mirror",s*3.17,3.35,-1.52,0.86,0.35,0.54,ink,A(0,s*0.22,0))
        part("Blade",s*2.22,1.43,-5.82,1.03,0.69,0.12,carbon)
        part("Lens",s*2.14,2.055,-5.81,1.55,0.32,0.21,ink,A(0,0,s*0.16))
        local lamp=part("Headlight_"..s,s*2.14,2.1,-5.94,1.36,0.095,0.065,rgb(208,245,255),A(0,0,s*0.13))
        local beam=Instance.new("SpotLight")
        beam.Name,beam.Enabled,beam.Angle,beam.Range,beam.Brightness="HeadBeam",false,67,48,2
        beam.Face,beam.Parent=Enum.NormalId.Front,lamp
        part("BrakeLight_"..s,s*2.09,2.53,5.6,1.77,0.19,0.11,rgb(244,44,47))
        part("Reverse_"..s,s*1.36,2.27,5.58,0.36,0.11,0.08,alloy)
        part("Pipe",s*2.18,1.19,5.68,0.42,0.45,0.45,alloy,A(0,math.pi/2,0)).Shape=Enum.PartType.Cylinder
        part("Pipe",s*2.18,1.19,5.91,0.06,0.33,0.33,ink,A(0,math.pi/2,0)).Shape=Enum.PartType.Cylinder
        if not taxi then part("Fin",s*1.99,3.31,4.88,0.14,0.6,0.52,carbon) end
    end
    if taxi then
        local sign=part("Taxi",0,5.62,0.42,2.6,0.92,1.05,paint)
        for _,side in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
            local g=Instance.new("SurfaceGui")
            g.Face,g.CanvasSize,g.Parent=side,Vector2.new(240,80),sign
            local t=Instance.new("TextLabel")
            t.Size,t.BackgroundTransparency,t.Font=UDim2.fromScale(1,1),1,Enum.Font.GothamBlack
            t.Text,t.TextScaled,t.TextColor3,t.Parent="TAXI",true,ink,g
        end
    else
        part("Wing",0,3.65,4.96,6.54,0.16,0.88,ink,A(0.09,0,0))
    end
    return model,root,seat
end
return table.freeze({Make=make})