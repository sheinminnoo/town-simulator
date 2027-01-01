local player=game.Players.LocalPlayer
local remote=game.ReplicatedStorage:WaitForChild("Parking95Event")
local fleet=workspace:WaitForChild("TownVehicles")
local gui=Instance.new("ScreenGui")
gui.Name="Parking95" gui.ResetOnSpawn=false gui.DisplayOrder=38 gui.Parent=player:WaitForChild("PlayerGui")
local function pill(kind,width)
 local p=Instance.new(kind)
 p.AnchorPoint=Vector2.new(.5,0) p.Size=UDim2.new(0,width,0,36)
 p.BackgroundColor3=Color3.fromRGB(21,39,54) p.TextColor3=Color3.fromRGB(255,248,223)
 p.Font=Enum.Font.GothamBold p.TextSize=13 p.Visible=false p.Parent=gui
 local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,12) corner.Parent=p
 return p
end
local card=pill("TextLabel",315)
card.Position=UDim2.new(.5,0,.28,0)
local lock=pill("TextButton",160)
lock.Position=UDim2.new(.5,0,1,-115)
local glow=Instance.new("Highlight")
glow.DepthMode=Enum.HighlightDepthMode.Occluded glow.Enabled=false glow.FillTransparency=.57 glow.OutlineTransparency=.06 glow.Parent=workspace
local warnUntil=0
remote.OnClientEvent:Connect(function(text,mode,id)
 if mode=="" and os.clock()<warnUntil then return end
 if mode=="warn" then warnUntil=os.clock()+3 else warnUntil=0 end
 local green=mode=="aligned"
 local color=green and Color3.fromRGB(70,243,169) or Color3.fromRGB(255,178,68)
 card.TextColor3=color card.Visible=text~="" card.Text=text
 local w=workspace:FindFirstChild("SunriseParking95")
 local bays=w and w:FindFirstChild("Bays")
 glow.Adornee=bays and bays:FindFirstChild(id) or nil
 glow.Enabled=glow.Adornee~=nil glow.FillColor=color glow.OutlineColor=color
end)
lock.Activated:Connect(function() remote:FireServer("Lock") end)
game:GetService("UserInputService").InputBegan:Connect(function(k,used)
 if not used and k.KeyCode==Enum.KeyCode.DPadLeft and lock.Visible and not player:GetAttribute("DrivingId") then remote:FireServer("Lock") end
end)
while gui.Parent do
 local id=player:GetAttribute("CarId")
 local car=id and fleet:FindFirstChild("Ride"..id)
 local c=car and car:FindFirstChild("Chassis")
 local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local near=c and r and not player:GetAttribute("DrivingId") and c.Anchored and (r.Position-c.Position).Magnitude<12
 lock.Visible=near==true
 if near then lock.Text=c:GetAttribute("ParkingLocked") and "Unlock my car" or "Lock my car" end
 if warnUntil>0 and os.clock()>=warnUntil then card.Visible=false warnUntil=0 end
 task.wait(.15)
end

