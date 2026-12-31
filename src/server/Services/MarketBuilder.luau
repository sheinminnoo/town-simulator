-- ServerScriptService > Services > MarketBuilder (ModuleScript)
-- Local axes: entrance faces +Z. Static, anchored scenery. No frame loops.
local Theme = require(game:GetService("ReplicatedStorage"):WaitForChild("UITheme"))
local function build()
    local existing = workspace:FindFirstChild("SunriseMarket")
    if existing then
        assert(existing:FindFirstChild("Checkout") and existing.Checkout:FindFirstChild("ShopPrompt"),
            "SunriseMarket needs Checkout > ShopPrompt")
        return existing
    end
    local spawn = assert(workspace:FindFirstChildWhichIsA("SpawnLocation", true), "Missing spawn")
    local origin = spawn.CFrame * CFrame.new(0, -spawn.Size.Y / 2, -18)
    local model = Instance.new("Model")
    model.Name = "SunriseMarket"
    local C = Theme.Colours
    local rgb = Color3.fromRGB
    local white, navy, orange = C.Paper, C.Navy, C.Primary
    local cream, pale, teak, green = rgb(255,243,218),rgb(179,220,225),rgb(173,104,65),C.Money
    local red, blue, lime = rgb(231,84,68),rgb(85,152,217),rgb(128,197,89)
    local function block(name,x,y,z,w,h,d,color,solid,round,angle)
        local p = Instance.new("Part")
        p.Name = name
        p.Anchored = true
        p.CanCollide = solid == true
        p.CanTouch = false
        p.CanQuery = p.CanCollide
        p.CastShadow = p.CanCollide
        p.Size = Vector3.new(w,h,d)
        p.Color = color
        p.Material = Enum.Material.SmoothPlastic
        p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
        if round then p.Shape = Enum.PartType.Ball end
        p.CFrame = origin * CFrame.new(x,y,z) * CFrame.Angles(0,0,math.rad(angle or 0))
        p.Parent = model
        return p
    end
    local function label(part,text,color,scale)
        local surface = Instance.new("SurfaceGui")
        surface.Face = Enum.NormalId.Back
        surface.CanvasSize = Vector2.new(800, 800 * part.Size.Y / part.Size.X)
        surface.LightInfluence = 0
        surface.Parent = part
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Size = UDim2.fromScale(0.95,scale or 0.78)
        t.AnchorPoint = Vector2.new(0.5,0.5)
        t.Position = UDim2.fromScale(0.5,0.5)
        t.TextScaled, t.Font, t.TextColor3, t.Text = true, Theme.Strong, color, text
        t.Parent = surface
    end
    block("Footpath",0,0.045,9,8,0.09,18,cream,true)
    for _,side in ipairs({-1,1}) do
        block("Trim",4*side,0.07,9,0.16,0.14,18,orange)
    end
    block("Tile",0,0.1,-11,36,0.2,23,cream,true)
    block("Back",0,6,-22,36,12,0.6,white,true)
    block("Ceiling",0,12,-11,37,0.6,23,navy,true)
    for _,s in ipairs({-1,1}) do
        block("Wall",s*17.7,6,-11,0.6,12,22,white,true)
        block("Apron",s*11.75,1.1,0,12.5,2.2,0.6,navy,true)
        local glass = block("Window",s*11.75,5.4,0,12.5,6.4,0.25,pale,true)
        glass.Transparency = 0.68
        glass.Material = Enum.Material.Glass
        for _,x in ipairs({5.5,11.7,17.7}) do
            block("Post",s*x,5,0,0.4,10,0.65,navy,true)
        end
        block("Planter",s*6.8,0.96,2,2.15,1.92,2.15,teak,true)
        block("Rim",s*6.8,1.83,2,2.35,0.32,2.35,cream)
        block("Shrub",s*6.8,2.7,2,2.7,2.5,2.7,green,false,true)
        block("Shrub",s*6.8,3.56,2,1.95,2.1,1.95,lime,false,true)
        local light = block("Strip",s*8,11.55,-11,1.4,0.16,17,white)
        light.Material = Enum.Material.Neon
        local lamp = Instance.new("SurfaceLight")
        lamp.Face = Enum.NormalId.Bottom
        lamp.Angle, lamp.Range, lamp.Brightness = 150, 22, 1.1
        lamp.Parent = light
    end
    block("Fascia",0,10.45,0,36.5,3.75,0.9,navy,true)
    label(block("Sign",0,10.65,0.51,23,3.1,0.22,navy),"SUNRISE  MARKET",white,0.8)
    for _,s in ipairs({-1,1}) do
        block("Sun",s*13.2,10.65,0.57,2.05,2.05,0.5,orange,false,true)
    end
    for i=-8,8 do
        local color = i%2 == 0 and orange or cream
        block("Canopy",i*2.15,8.65,1.3,2.15,0.32,3.5,color)
        block("Valance",i*2.15,8.33,2.92,2.15,0.8,0.26,color)
    end
    for col, group in ipairs({"FOOD","DRINKS","CLOTHES"}) do
        local x = (col-2)*11
        block("Rack",x,3.5,-20.8,10,6.6,1.5,pale,true)
        label(block("Category",x,7.75,-20,10,1.75,0.2,navy),group,white)
        if col == 3 then
            for i=-1,1 do
                local color = ({red,blue,orange})[i+2]
                block("Tee",x+i*3,4,-19.79,1.95,2.8,0.35,color)
                block("Sleeves",x+i*3,4.87,-19.79,2.78,1.06,0.38,color)
                block("Collar",x+i*3,5.33,-19.56,0.89,0.56,0.1,white,false,true)
            end
        else
            for row=0,2 do
                local y = 1+row*1.94
                block("Shelf",x,y,-19.64,10,0.22,1.9,teak,true)
                for i=-3,3 do
                    local bx = x + i*1.3
                    if col == 1 then
                        local color = ({orange,lime,red})[row+1]
                        block("Produce",bx,y+0.65,-19.48,1.04,1.08,1.04,color,false,true)
                        block("Leaf",bx+0.13,y+1.19,-19.46,0.42,0.18,0.3,green,false,false,28)
                    else
                        local color = ({blue,white,orange})[row+1]
                        block("Drink",bx,y+0.75,-19.5,0.85,1.28,0.8,color)
                        block("Lid",bx,y+1.46,-19.5,0.51,0.2,0.56,navy)
                        block("Band",bx,y+0.77,-19.08,0.85,0.38,0.05,row == 1 and blue or white)
                    end
                end
            end
        end
    end
    local checkout = block("Checkout",0,1.8,-9,8,3.2,3.4,navy,true)
    block("Worktop",0,3.52,-9,8.45,0.29,3.8,teak,true)
    block("Till",2.5,4.16,-9,1.8,1.12,0.96,navy,true)
    label(block("Display",2.5,4.22,-8.49,1.53,0.83,0.1,green),"B$",white)
    label(block("Shop",0,1.87,-7.22,6.8,1.7,0.18,orange),"SHOP",navy)
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "ShopPrompt"
    prompt.ActionText = "Shop"
    prompt.ObjectText = "Sunrise Market"
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.RequiresLineOfSight = false
    prompt.MaxActivationDistance = 8
    prompt.HoldDuration = 0.15
    prompt.Parent = checkout
    model.Parent = workspace
    return model
end
return table.freeze({Build=build})
