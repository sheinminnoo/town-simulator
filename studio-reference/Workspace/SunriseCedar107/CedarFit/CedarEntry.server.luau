local folder=script.Parent
local lighting=game:GetService("Lighting")
local rs=game:GetService("ReplicatedStorage")
local prompt=folder.Welcome.ProximityPrompt
local function ready()
 local e=rs:FindFirstChild("SunriseHomes104")
 if e and e:IsA("RemoteEvent") and game:GetService("ServerScriptService"):FindFirstChild("SunriseHomes104") then return e end
end
prompt.Enabled=ready()~=nil
prompt.Triggered:Connect(function(player)
 local e=ready()
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if e and root and (root.Position-folder.Welcome.Position).Magnitude<=12 then e:FireClient(player,"show") end
end)
local last
local function update()
 local night=lighting.ClockTime>=18 or lighting.ClockTime<6
 if night==last then return end
 last=night
 for _,q in ipairs(folder:GetDescendants()) do if q:IsA("PointLight") then q.Enabled=night end end
end
lighting:GetPropertyChangedSignal("ClockTime"):Connect(update)
update()
