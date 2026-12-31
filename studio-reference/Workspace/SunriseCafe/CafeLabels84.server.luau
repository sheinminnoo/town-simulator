local m=script.Parent
local player=game:GetService("Players").LocalPlayer
local remote=m:WaitForChild("CafeSit84")
local base=m:WaitForChild("CafeOrigin").CFrame*CFrame.new(9,-1.8,19)
local names={Solo="Solo table",FourTop="Table for four",Pair="Table for two",DiningSeat="Booth",PatioSeat="Patio"}
local chairs={}
for _,s in ipairs(m:GetChildren()) do
 if s:IsA("Seat") and names[s.Name] then table.insert(chairs,s) end
end
local pin=Instance.new("Attachment")
pin.Name="Chair label"
pin.Position=Vector3.new(0,1.22,0)
local prompt=Instance.new("ProximityPrompt")
prompt.ActionText="Sit"
prompt.KeyboardKeyCode=Enum.KeyCode.E
prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
prompt.ClickablePrompt=true
prompt.RequiresLineOfSight=false
prompt.HoldDuration=0
prompt.MaxActivationDistance=5.4
prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton
prompt.Parent=pin
local pause=0
local function nearest()
 local ch=player.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 local r=ch and ch:FindFirstChild("HumanoidRootPart")
 if not r or not h or h.Health<=0 or h.Sit or h.SeatPart or h.PlatformStand or os.clock()<pause then return nil end
 local v=base:PointToObjectSpace(r.Position)
 if v.Y<.5 or v.Y>6 or math.abs(v.X)>18.55 or v.Z< -29.9 then return nil end
 local camera=workspace.CurrentCamera
 local best,score=nil,math.huge
 for _,s in ipairs(chairs) do
  if s.Parent==m and s:GetAttribute("Taken")==false and (s.Name=="PatioSeat")==(v.Z>0) then
   local d=(s.Position-r.Position).Magnitude
   if d<=4.8 and camera then
    local pt,visible=camera:WorldToViewportPoint(s.Position+Vector3.new(0,1.22,0))
    local rank=d+math.abs(pt.X/camera.ViewportSize.X-.5)*2
    if visible and rank<score then best,score=s,rank end
   end
  end
 end
 return best
end
prompt.Triggered:Connect(function()
 local s=pin.Parent
 if s and s==nearest() then
  pause=os.clock()+.65
  pin.Parent=nil
  remote:FireServer(s)
 end
end)
while m.Parent do
 local s=nearest()
 if s~=pin.Parent then
  pin.Parent=nil
  if s then prompt.ObjectText=names[s.Name] pin.Parent=s end
 end
 task.wait(.09)
end
pin:Destroy()
