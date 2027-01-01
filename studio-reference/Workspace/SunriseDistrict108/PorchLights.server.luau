local lighting=game:GetService("Lighting")
local state
local function update()
 local night=lighting.ClockTime>=18 or lighting.ClockTime<6
 if state==night then return end
 state=night
 for _,p in ipairs(script.Parent:GetDescendants())do if p:IsA("PointLight") then p.Enabled=night end end
end
lighting:GetPropertyChangedSignal("ClockTime"):Connect(update)
update()
