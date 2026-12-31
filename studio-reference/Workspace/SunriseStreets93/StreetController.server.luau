local root=script.Parent
local lighting=game:GetService("Lighting")
local function night()
 local on=lighting.ClockTime>=18 or lighting.ClockTime<6.25
 for _,p in ipairs(root.Lanterns:GetChildren())do
  if p.Name=="Lantern" then
   p.Material=on and Enum.Material.Neon or Enum.Material.Glass
   p.PointLight.Enabled=on
  end
 end
end
night()
local last=lighting.ClockTime>=18 or lighting.ClockTime<6.25
lighting:GetPropertyChangedSignal("ClockTime"):Connect(function()
 local now=lighting.ClockTime>=18 or lighting.ClockTime<6.25
 if now~=last then last=now night() end
end)
local colors={Red=Color3.fromRGB(255,66,42),Amber=Color3.fromRGB(255,181,36),Green=Color3.fromRGB(59,237,131)}
local function phase(ns,ew,seconds)
 for _,p in ipairs(root.Signals:GetChildren())do
  local axis=p:GetAttribute("Axis")
  if axis then
   local on=p.Name==(axis=="NS" and ns or ew)
   p.Material=on and Enum.Material.Neon or Enum.Material.Glass
   p.Color=on and colors[p.Name] or Color3.fromRGB(47,59,60)
  end
 end
 task.wait(seconds)
end
while root.Parent do
 phase("Green","Red",15) phase("Amber","Red",3) phase("Red","Red",1)
 phase("Red","Green",15) phase("Red","Amber",3) phase("Red","Red",1)
end
