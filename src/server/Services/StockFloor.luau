-- ServerScriptService / Services / StockFloor
-- Relative to the existing till, so translating or rotating the whole store works.
local T = require(game:GetService("ReplicatedStorage"):WaitForChild("UITheme"))
local J = require(script.Parent.Parent.Config.JobConfig)
local C = T.Colours
local tan = Color3.fromRGB(208,145,80)
local function label(part, text, color)
    local s = Instance.new("SurfaceGui")
    s.Face = Enum.NormalId.Back
    s.LightInfluence = 0
    s.CanvasSize = Vector2.new(500,500*part.Size.Y/part.Size.X)
    s.Parent = part
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Size = UDim2.fromScale(0.9,0.8)
    t.Position = UDim2.fromScale(0.05,0.1)
    t.TextScaled, t.Font, t.TextColor3, t.Text = true,T.Strong,color,text
    t.Parent = s
end
local function make(p,n,cf,size,color,solid)
    local b=Instance.new("Part")
    b.Name,b.Anchored,b.CanCollide=n,true,solid==true
    b.CanTouch,b.CastShadow=false,false
    b.Size,b.CFrame,b.Color=size,cf,color
    b.Material=Enum.Material.SmoothPlastic
    b.TopSurface,b.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth
    b.Parent=p
    return b
end
local function prompt(part,action,object,hold)
    local q=Instance.new("ProximityPrompt")
    q.Name="WorkPrompt"
    q.ObjectText,q.ActionText=object,action
    q.RequiresLineOfSight=false
    q.KeyboardKeyCode=Enum.KeyCode.E
    q.MaxActivationDistance=J.Range
    q.HoldDuration=hold
    q.ClickablePrompt=true
    q.Parent=part
end
local function build(store)
    local origin=store:WaitForChild("Checkout").CFrame*CFrame.new(0,-1.8,9)
    local model=Instance.new("Model")
    model.Name="StockStations"
    local function block(n,x,y,z,w,h,d,color,solid)
        return make(model,n,origin*CFrame.new(x,y,z),Vector3.new(w,h,d),color,solid)
    end
    -- A double-sided clock-in sign to the right and a pallet to the left.
    block("Base",11,0.45,-5,5.8,0.5,2,C.Navy,true)
    block("Stand",11,2.5,-5,0.7,4.2,0.6,C.Navy,true)
    local board=block("Jobs",11,4.5,-5,6,2.6,0.55,C.Primary,true)
    label(board,"JOBS",C.Navy)
    local back=block("JobSign",11,4.5,-5.32,6,2.6,0.1,C.Primary)
    back.CFrame=back.CFrame*CFrame.Angles(0,math.pi,0)
    label(back,"JOBS",C.Navy)
    prompt(board,"View shift","Sunrise Market",0.2)
    block("Pallet",-11,0.5,-5,6,0.6,3.7,C.Navy,true)
    for i=-1,1,2 do
        block("Carton",-11+i*1.35,1.8,-5,2.6,2,3,tan,true)
        block("Tape",-11+i*1.35,1.83,-5,0.45,2.03,3.05,C.Peach)
    end
    local pickup=block("Pickup",-11,3.6,-5,4.9,1.6,2.6,C.Money,true)
    label(pickup,"STOCK",C.Paper)
    local other=block("StockSign",-11,3.6,-6.34,4.9,1.6,0.1,C.Money)
    other.CFrame=other.CFrame*CFrame.Angles(0,math.pi,0)
    label(other,"STOCK",C.Paper)
    prompt(pickup,"Collect box","Stock pallet",J.PickupHold)
    for i,n in ipairs({"Food","Drinks","Clothes"}) do
        local shelf=block(n,(i-2)*11,3.2,-18.55,4.4,0.42,0.14,C.Primary)
        prompt(shelf,"Restock",n,J.StockHold)
    end
    model.Parent=store
    return model
end

-- Cosmetic cargo carries no authority and never enters the player's inventory.
local function carry(root,category)
    local box=make(nil,"ShiftBox",root.CFrame*CFrame.new(0,0.15,-1.7),Vector3.new(2.2,1.55,1.45),tan)
    box.Anchored=false
    box.CanQuery=false
    box.Massless=true
    label(box,string.upper(category),C.Navy)
    local band=Instance.new("SurfaceGui")
    band.Face=Enum.NormalId.Top
    band.Parent=box
    local tape=Instance.new("Frame")
    tape.BorderSizePixel=0
    tape.BackgroundColor3=C.Peach
    tape.Position=UDim2.fromScale(0.4,0)
    tape.Size=UDim2.fromScale(0.2,1)
    tape.Parent=band
    local weld=Instance.new("WeldConstraint")
    weld.Part0,weld.Part1=root,box
    weld.Parent=box
    box.Parent=root.Parent
    return box
end
return table.freeze({Build=build, Carry=carry})
