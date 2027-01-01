-- Sunrise 9.8.2 | Local visual layer. The existing clock owns time and switches.
local L=game:GetService("Lighting")
local touch=game:GetService("UserInputService").TouchEnabled
local light=touch or script:GetAttribute("LightMode")==true
local C=Color3.fromRGB
local function effect(class)
 local item=L:FindFirstChildOfClass(class)
 if not item then
  item=Instance.new(class)
  item.Name="Sunrise982_"..class
  item.Parent=L
 end
 return item
end
local air=effect("Atmosphere")
local grade=effect("ColorCorrectionEffect")
local glow=effect("BloomEffect")
grade.Enabled=true
glow.Enabled=true
glow.Size=light and 12 or 19
glow.Threshold=1.25
L.GlobalShadows=true
L.ShadowSoftness=.42
-- Hour, sky brightness, exposure, indoor ambient, outdoor ambient,
-- atmosphere colour, decay, tint, density, haze, glare, bloom, saturation, contrast
local midnight={0,1.18,.08,C(51,56,79),C(86,97,128),C(147,170,209),C(65,78,116),C(232,240,255),.245,1.04,0,.19,-.06,.055}
local dawn={6,1.8,.05,C(87,76,91),C(151,139,148),C(255,210,183),C(153,127,154),C(255,239,231),.275,1.45,.16,.12,.025,.035}
local day={9,2.42,-.09,C(92,92,99),C(157,164,175),C(207,228,250),C(133,166,201),C(255,253,249),.205,.72,.065,.075,.035,.04}
local evening={17.75,2.06,-.04,C(94,76,78),C(168,135,122),C(255,198,146),C(181,110,104),C(255,232,210),.26,1.52,.22,.15,.07,.055}
local dusk={18.65,1.52,.07,C(75,65,86),C(117,114,147),C(228,177,174),C(113,93,145),C(255,236,239),.265,1.24,.045,.18,.015,.06}
local function at(hour,base)
 local row=table.clone(base) row[1]=hour return row
end
local keys={midnight,at(4.7,midnight),dawn,day,at(15.8,day),evening,dusk,at(20,midnight),at(24,midnight)}
local function sky(h)
 local i=2
 while i<#keys and h>keys[i][1] do i=i+1 end
 local a,b=keys[i-1],keys[i]
 local t=(h-a[1])/(b[1]-a[1])
 t=t*t*(3-2*t)
 local function mix(j) return a[j]+(b[j]-a[j])*t end
 local function rgb(j) return a[j]:Lerp(b[j],t) end
 L.Brightness=mix(2) L.ExposureCompensation=mix(3)
 L.Ambient=rgb(4) L.OutdoorAmbient=rgb(5)
 air.Color=rgb(6) air.Decay=rgb(7) grade.TintColor=rgb(8)
 air.Density=mix(9) air.Haze=mix(10) air.Glare=light and 0 or mix(11)
 glow.Intensity=mix(12)*(light and .55 or 1)
 grade.Saturation=mix(13) grade.Contrast=mix(14)
 -- Sunrise weather 9.9. Apply once after the day/night baseline.
 local cloud=L:GetAttribute("Cloud99") or 0
 local fog=L:GetAttribute("Mist99") or 0
 local rain=L:GetAttribute("Rain99") or 0
 local flash=L:GetAttribute("Flash99") or 0
 L.Brightness=L.Brightness*(1-.29*cloud-.12*rain)
 L.ExposureCompensation=L.ExposureCompensation-.14*rain+.21*flash
 L.OutdoorAmbient=L.OutdoorAmbient:Lerp(C(132,146,168),cloud*.21)
 air.Density=math.min(.545,air.Density+.063*cloud+.225*fog+.044*rain)
 air.Haze=air.Haze+1.15*cloud+2.2*fog
 air.Glare=air.Glare*(1-cloud)
 air.Color=air.Color:Lerp(C(173,192,208),.55*cloud+.25*fog)
 grade.Saturation=grade.Saturation-.115*cloud
 grade.TintColor=grade.TintColor:Lerp(C(215,231,251),rain*.48)

end
local styles={
 Lantern={"SunriseStreets93","Lanterns",C(255,209,151),1.65,35},
 Lamp={"SunriseParking95","Details",C(255,227,187),1.38,30},
 Opal={"SunriseCafe",nil,C(255,210,159),.86,21},
 Downlight={"Scene","GroveFit",C(255,239,211),.54,17}
}
local outdoor={}
local function fixture(o)
 if not o:IsA("PointLight") then return end
 local p=o.Parent
 if not p then return end
 local spec=styles[p.Name]
 if not spec then return end
 local parent=p.Parent
 if spec[2] then
  if not parent or parent.Name~=spec[2] then return end
  parent=parent.Parent
 end
 if not parent or parent.Name~=spec[1] or parent.Parent~=workspace then return end
 o.Color=spec[3] o.Brightness=spec[4] o.Range=spec[5] o.Shadows=false
 if p.Name=="Lantern" or p.Name=="Lamp" then
  p.Color=spec[3]
  outdoor[o]=p
 end
end
workspace.DescendantAdded:Connect(fixture)
workspace.DescendantRemoving:Connect(function(o) outdoor[o]=nil end)
for _,root in ipairs(workspace:GetChildren())do
 if root.Name=="SunriseStreets93" or root.Name=="SunriseParking95" or root.Name=="SunriseCafe" or root.Name=="Scene" then
  for _,o in ipairs(root:GetDescendants())do fixture(o) end
 end
end
local player102=game:GetService("Players").LocalPlayer
local function shadows()
 local camera=workspace.CurrentCamera
  if not camera then return end
 if light or not L.GlobalShadows then
  for lamp in pairs(outdoor) do if lamp.Shadows then lamp.Shadows=false end end
  return
 end
 local pos=camera.CFrame.Position
 local first,second,d1,d2=nil,nil,65,65
 for lamp,p in pairs(outdoor)do
  if lamp.Enabled then
   local d=(p.Position-pos).Magnitude-(lamp.Shadows and 4 or 0)
   if d<d1 then second,d2=first,d1 first,d1=lamp,d
   elseif d<d2 then second,d2=lamp,d end
  end
 end
 for lamp in pairs(outdoor)do
  local cast=lamp==first or lamp==second
  if lamp.Shadows~=cast then lamp.Shadows=cast end
 end
end
local state=game:GetService("ReplicatedStorage"):WaitForChild("SunriseTime98",30)
if not state then warn("[9.8.2] Clock 9.8.1 missing") return end
local fast=state:GetAttribute("Seconds")==60
print("[9.8.2] Lighting ready",light and "Light" or "Full",fast and "Studio preview" or "Normal")
local n=0
while state.Parent do
 local quality=player102:GetAttribute("VisualTier102") or (touch and 1 or 2)
 light=quality==1
 glow.Enabled=not light
 glow.Size=quality==3 and 24 or 17
 sky(L.ClockTime%24)
 if quality==3 then
  grade.Contrast=grade.Contrast+.018
  grade.Saturation=grade.Saturation+.024
  glow.Intensity=glow.Intensity*1.07
 end
 if n%3==0 then shadows() end
 n=n+1
 task.wait(fast and .08 or .25)
end
