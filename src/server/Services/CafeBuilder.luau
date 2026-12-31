-- Local origin is the middle of the entrance. All stations follow Checkout.
local T=require(game:GetService("ReplicatedStorage"):WaitForChild("UITheme"))
local K=require(script.Parent.Parent.Config.CafeConfig)
local C=T.Colours
local cf,rgb=CFrame.new,Color3.fromRGB
local green,tan,cream,wood=rgb(20,103,93),rgb(244,177,110),rgb(255,244,218),rgb(157,87,55)
local function sign(b,s,c)
    local f=Instance.new("SurfaceGui")
    f.Face=Enum.NormalId.Back
    f.CanvasSize=Vector2.new(640,640*b.Size.Y/b.Size.X)
    f.LightInfluence=0
    f.Parent=b
    local a=Instance.new("TextLabel")
    a.BackgroundTransparency=1
    a.Position=UDim2.fromScale(0.04,0.08)
    a.Size=UDim2.fromScale(0.92,0.84)
    a.TextScaled,a.Text,a.Font,a.TextColor3=true,s,T.Strong,c
    a.Parent=f
end
local function prompt(b,n,a,d)
    local q=Instance.new("ProximityPrompt")
    q.Name,q.ActionText,q.ObjectText=n,a,"Sunrise Cafe"
    q.RequiresLineOfSight,q.ClickablePrompt=false,true
    q.MaxActivationDistance,q.HoldDuration=d,0.18
    q.Parent=b
end
local function build(till)
    local m=Instance.new("Model")
    m.Name="SunriseCafe"
    local origin=till.CFrame*cf(K.Offset,-1.8,9)
    local function b(n,x,y,z,w,h,d,color,solid)
        local p=Instance.new("Part")
        p.Name,p.Anchored,p.CanCollide=n,true,solid==true
        p.CanTouch,p.CanQuery,p.CastShadow=false,p.CanCollide,false
        p.Material=Enum.Material.SmoothPlastic
        p.Color,p.CFrame,p.Size=color,origin*cf(x,y,z),Vector3.new(w,h,d)
        p.Parent=m
        return p
    end
    b("Path",-K.Offset/2,0.05,10,K.Offset+8,0.1,7,cream,true)
    b("Step",0,0.07,3.3,8,0.14,7,tan,true)
    b("Floor",0,0.1,-14,38,0.2,28,cream,true)
    b("Back",0,6,-28,38,12,0.5,cream,true)
    b("Roof",0,12,-14,39,0.45,29,green,true)
    local front=b("Sign",0,10,0,38,3.6,0.8,green,true)
    sign(front,"SUNRISE   CAFÉ",cream)
    for i=-9,9 do
        b("Awning",i*2,8,1,2,0.65,3,i%2==0 and cream or tan)
    end
    local function counter(n,x,z,w,col,caption)
        local p=b(n,x,1.8,z,w,3.2,3.2,col,true)
        b("Oak",x,3.48,z,w+0.25,0.18,3.45,wood)
        sign(b("Label",x,1.92,z+1.63,w-0.25,1.5,0.1,col),caption,cream)
        return p
    end
    local shop=counter("Checkout",-9,-5,6,green,"MENU")
    b("Register",-10.5,4.1,-5,1.6,1,1.2,C.Navy)
    for i=0,2 do b("Bread",-8.7+i*0.85,3.85,-5,0.82,0.7,1.6,tan).Shape=Enum.PartType.Ball end
    prompt(shop,"ShopPrompt","Order",7)
    b("Stand",9,2,-5,0.6,4,0.6,green,true)
    local jobs=b("Jobs",9,4,-5,6,2.6,0.55,C.Primary,true)
    sign(jobs,"JOBS",C.Navy)
    prompt(jobs,"WorkPrompt","Barista shift",K.Range)
    counter("Wash",0,-25.6,5,green,"SINK")
    b("Basin",0,3.62,-25.6,3.4,0.15,2.4,rgb(117,193,218))
    b("Tap",0,4.2,-27,0.3,1.3,0.3,C.Navy)
    b("Spout",0,4.8,-26.5,0.3,0.3,1.3,C.Navy)
    for i,s in ipairs({-1,1}) do
        b("Wall",s*18.8,6,-14,0.4,12,28,cream,true)
        b("Trim",s*12,1,0,14,2,0.5,green,true)
        b("Window",s*12,5,0,14,6,0.35,rgb(178,226,226),true).Transparency=0.68
        for _,x in ipairs({5,12,18.75}) do b("Post",s*x,5,0,0.32,10,0.6,green,true) end
        b("Ledge",s*17.7,3.27,-6,1.9,0.3,7,wood,true)
        local lamp=b("Strip",s*9,11.65,-14,1,0.18,22,C.Paper)
        lamp.Material=Enum.Material.Neon
        local light=Instance.new("SurfaceLight")
        light.Face,light.Range,light.Angle,light.Brightness=Enum.NormalId.Bottom,21,140,0.75
        light.Parent=lamp
        local x=s*10
        b("Leg",x,1.7,-14,1.3,3,1.3,green,true)
        b("Table"..i,x,3.22,-14,5,0.38,3.6,tan,true)
        b("Plate"..i,x-0.7,3.47,-14,1.8,0.15,1.8,C.Paper).Shape=Enum.PartType.Ball
        b("Cup"..i,x+0.92,3.87,-14,0.84,0.94,0.84,green)
        b("Coffee"..i,x+0.92,4.35,-14,0.69,0.06,0.69,wood)
        b("Spill"..i,s*5,0.28,-16,3.4,0.14,2.7,rgb(122,177,208)).Shape=Enum.PartType.Ball
        b("Crumbs"..i,s*14,3.66,-25.5,2.7,0.16,1.9,tan).Shape=Enum.PartType.Ball
        for _,n in ipairs({"Plate","Cup","Coffee","Spill","Crumbs"}) do m[n..i].Transparency=1 end
        counter("Kitchen"..i,s*14,-25.6,6,green,"KITCHEN")
        counter("Brew"..i,s*6,-25.6,6,C.Navy,"COFFEE")
        b("Machine",s*6,4.96,-26,3.8,2.8,2.2,green)
        b("Panel",s*6,5.58,-24.87,3.2,0.85,0.2,C.Navy)
        b("Switch",s*6,5.58,-24.74,0.58,0.42,0.12,C.Primary)
        b("Mug",s*6,4.05,-24.48,0.85,0.98,0.85,C.Paper)
    end
    m.Parent=workspace
    return m
end
return table.freeze({Build=build})
