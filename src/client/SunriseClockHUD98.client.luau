local rs=game:GetService("ReplicatedStorage")
local lighting=game:GetService("Lighting")
local state=rs:WaitForChild("SunriseTime98",30)
if not state then warn("[Clock 9.8.1] No server time after 30 seconds") return end
local epoch,duration,start=state:GetAttribute("Epoch"),state:GetAttribute("Seconds"),state:GetAttribute("Start")
local gui=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local pill=Instance.new("TextLabel")
pill.Name="TownTime98"
pill.Size=UDim2.fromOffset(120,29)
pill.Position=UDim2.new(0,0,1,9)
pill.BorderSizePixel=0
pill.Font=Enum.Font.GothamBold
pill.TextSize=14
pill.Text=""
pill.ZIndex=2
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,12)
corner.Parent=pill
local dot=Instance.new("Frame")
dot.Size=UDim2.fromOffset(8,8)
dot.Position=UDim2.new(0,11,.5,-4)
dot.BorderSizePixel=0
dot.Parent=pill
local round=Instance.new("UICorner")
round.CornerRadius=UDim.new(1,0)
round.Parent=dot
local last=-1
local function render()
 local h=(start+(workspace:GetServerTimeNow()-epoch)*24/duration)%24
 lighting.ClockTime=h
 local minute=math.floor(h*60)
 if minute~=last then
  last=minute
  local night=h>=18 or h<6.25
  local navy,cream=Color3.fromRGB(26,41,67),Color3.fromRGB(255,252,242)
  pill.BackgroundColor3=night and navy or cream
  pill.TextColor3=night and cream or navy
  dot.BackgroundColor3=night and Color3.fromRGB(146,197,255) or Color3.fromRGB(255,168,56)
  pill.Text=string.format("    %02d:%02d  %s",math.floor(h)%12==0 and 12 or math.floor(h)%12,minute%60,h<12 and "AM" or "PM")
 end
end
render()
task.spawn(function()
 local hud=gui:WaitForChild("TownHUD",30)
 local wallet=hud and hud:WaitForChild("Wallet",15)
 if not wallet then warn("[Clock 9.8.1] Wallet missing") return end
 local badge=wallet:WaitForChild("Change",5)
 if badge then
  local function refresh() pill.Visible=not badge.Visible end
  badge:GetPropertyChangedSignal("Visible"):Connect(refresh)
  refresh()
 end
 pill.Parent=wallet
 print("[Clock 9.8.1] HUD ready",pill.Text)
end)
while state.Parent do task.wait(.1) render() end
