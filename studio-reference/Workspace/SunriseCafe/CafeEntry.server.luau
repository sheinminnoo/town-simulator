local m=script.Parent
local players=game:GetService("Players")
local ts=game:GetService("TweenService")
local base=m.CafeOrigin.CFrame*CFrame.new(9,-1.8,19)
local panels={}
for _,p in ipairs(m:GetChildren()) do
 if p:IsA("BasePart") and p:GetAttribute("Slide") then
  panels[p]={p.CFrame,p.CFrame*CFrame.new(4.58*p:GetAttribute("Slide"),0,0)}
 end
end
local opened,untilTime=false,0
local function detect(root)
 if root then
  local v=base:PointToObjectSpace(root.Position)
  if math.abs(v.X)<5.2 and math.abs(v.Z+.28)<7.5 and v.Y>0 and v.Y<9 then untilTime=os.clock()+.78 end
 end
end
while m.Parent and task.wait(.09) do
 for _,p in ipairs(players:GetPlayers()) do detect(p.Character and p.Character:FindFirstChild("HumanoidRootPart")) end
 local diners=m:FindFirstChild("Diners")
 if diners then
  for _,guest in ipairs(diners:GetChildren()) do detect(guest:FindFirstChild("Buyer")) end
 end
 local want=os.clock()<untilTime
 if want~=opened then
  opened=want
  local info=TweenInfo.new(opened and .32 or .54,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
  for p,v in pairs(panels) do ts:Create(p,info,{CFrame=v[opened and 2 or 1]}):Play() end
 end
end
