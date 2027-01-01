-- Sunrise mobile | server owns outfit selection and pass checks
local Players=game:GetService("Players")
local Market=game:GetService("MarketplaceService")
local RS=game:GetService("ReplicatedStorage")
local hub=RS:WaitForChild("SunrisePhone10")
local event=hub:WaitForChild("Request")
local styles=require(hub:WaitForChild("Looks"))
local pass=script:GetAttribute("VIPPassId") or 0
hub:SetAttribute("Pass",pass)
local states={}
local function vip(p)
 if pass==0 then return false end
 local ok,v=pcall(Market.UserOwnsGamePassAsync,Market,p.UserId,pass)
 if ok and p.Parent then p:SetAttribute("SunriseVIP10",v) end
 return ok and v==true
end
local function notice(p,t) if p.Parent then event:FireClient(p,t) end end
local function join(p)
 if states[p] then return end
 local st={last=-100,pose=-100}
 states[p]=st
 p.CharacterAdded:Connect(function()
  st.base=nil st.char=nil
  p:SetAttribute("PhoneLook10",nil)
 end)
 task.spawn(vip,p)
end
Players.PlayerAdded:Connect(join)
for _,p in ipairs(Players:GetPlayers()) do join(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
Market.PromptGamePassPurchaseFinished:Connect(function(p,id,bought)
 if id==pass and pass>0 and bought and states[p] then
  if vip(p) then notice(p,"VIP unlocked. Choose your look.") else notice(p,"Purchase pending. Try Refresh in VIP.") end
 end
end)
local function strip(ch)
 local old=ch:FindFirstChild("SunriseTailor10")
 if old and old:GetAttribute("Tailored10") then old:Destroy() end
end
local function style(ch,s)
 local folder=Instance.new("Folder")
 folder.Name="SunriseTailor10" folder:SetAttribute("Tailored10",true)
 local V,F=Vector3.new,CFrame.new
 local function piece(body,size,pos,color,angle)
  local a=Instance.new("Part")
  a.Name="Fabric" a.Massless=true a.CanCollide=false a.CanQuery=false a.CanTouch=false a.CastShadow=false
  a.Material=Enum.Material.Fabric a.Color=Color3.fromHex(color)
  a.Size=body.Size*size
  local offset=F(body.Size*pos)*CFrame.Angles(0,0,angle or 0)
  a.CFrame=body.CFrame*offset
  local w=Instance.new("Weld") w.Part0=body w.Part1=a w.C0=offset w.Parent=a
  a.Parent=folder
 end
 local torso=ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
 if not torso then return false end
 local ink,trim,base=s[2],s[3],s[4]
 piece(torso,V(1.055,1.02,1.09),V(0,0,0),ink)
 piece(torso,V(.025,.98,.04),V(0,0,-.55),trim)
 piece(torso,V(.16,.075,.05),V(.265,.15,-.56),trim)
 piece(torso,V(1.07,.072,1.12),V(0,-.45,0),trim)
 if s[5] then
  for _,side in ipairs({-1,1}) do
   piece(torso,V(.087,.42,.055),V(.093*side,.316,-.565),trim,-side*.57)
   piece(torso,V(.185,.055,.04),V(.31*side,-.23,-.565),trim,side*.25)
  end
 else
  piece(torso,V(1.06,.07,1.105),V(0,.34,0),trim)
 end
 local low=ch:FindFirstChild("LowerTorso")
 if low then piece(low,V(1.04,1,1.07),V(0,0,0),base) end
 for _,side in ipairs({"Left","Right"}) do
  local arm=ch:FindFirstChild(side.."UpperArm") or ch:FindFirstChild(side.." Arm")
  if arm then
   local l=ch:FindFirstChild(side.."UpperArm") and .87 or .48
   piece(arm,V(1.075,l,1.08),V(0,.5-l/2,0),ink)
   piece(arm,V(1.096,.076,1.1),V(0,.54-l,0),trim)
  end
  for _,suffix in ipairs({"UpperLeg","LowerLeg"," Leg"}) do
   local leg=ch:FindFirstChild(side..suffix)
   if leg then piece(leg,V(1.025,.98,1.04),V(0,0,0),base) end
  end
 end
 strip(ch) folder.Parent=ch return true
end
local function dress(p,st,action,id)
 if action=="check" then return vip(p) and "VIP active" or "VIP not confirmed" end
 local ch=p.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 if not h or h.Health<=0 or h.SeatPart or p:GetAttribute("StockTarget") then return "Change clothes while off duty and on foot." end
 if not p:HasAppearanceLoaded() then return "Avatar still loading. Try again." end
 if st.char~=ch then st.base=h:GetAppliedDescription() st.char=ch end
 if action=="reset" then
  h:ApplyDescriptionAsync(st.base:Clone())
  strip(ch) p:SetAttribute("PhoneLook10",nil)
  return "Original avatar restored"
 end
 if type(id)~="number" or not (id>=1 and id<9e15 and id%1==0) then return end
 if action=="look" then
  local s=styles[id]
  if not s then return end
  if s[5] and not vip(p) then return "VIP required. Check the VIP app." end
  if ch~=p.Character or not style(ch,s) then return "Avatar unavailable" end
  p:SetAttribute("PhoneLook10",s[1])
  return s[1].." equipped"
 end
 local key=action=="Shirt" and 11 or action=="Pants" and 12
 if not key then return end
 local info=Market:GetProductInfoAsync(id,Enum.InfoType.Asset)
 if not info or info.AssetTypeId~=key or info.IsForSale~=true or info.PriceInRobux~=0 or info.IsLimited or info.IsLimitedUnique then
  return "Choose a free, on-sale classic "..action:lower().." item."
 end
 if ch~=p.Character then return end
 local desc=h:GetAppliedDescription()
 desc[action]=id
 h:ApplyDescriptionAsync(desc)
 strip(ch) p:SetAttribute("PhoneLook10","Custom")
 return "Equipped in Sunrise"
end
event.OnServerEvent:Connect(function(p,action,id)
 local st=states[p]
 if not st then return end
 local now=os.clock()
 if action=="hold" then
  local ch=p.Character
  if ch and type(id)=="boolean" and (not id or now-st.pose>.18) then
   if id then st.pose=now end
   ch:SetAttribute("PhoneHeld10",id)
  end
  return
 end
 if st.busy or now-st.last<1 or type(action)~="string" then return end
 st.busy=true st.last=now
 local ok,msg=pcall(dress,p,st,action,id)
 st.busy=false
 if not ok then warn("[Phone] Wardrobe",msg) notice(p,"Could not change outfit. Try again.")
 elseif msg then notice(p,msg) end
end)

