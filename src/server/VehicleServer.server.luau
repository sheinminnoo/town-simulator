-- Town Drive - VehicleServer
-- Replace the existing ServerScriptService/VehicleServer script with this file.
-- Keeps your existing Config.VehicleConfig, Services.PlayerData and TestRoad modules.
-- Uses the new procedural VehicleBuilder; ServerStorage.CarModel is no longer needed.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(script.Parent.Config.VehicleConfig)
local Services = script.Parent.Services
local PlayerData = require(Services.PlayerData)
local VehicleBuilder = require(Services.VehicleBuilder)
local road = require(Services.TestRoad).Build()
local remote = ReplicatedStorage:WaitForChild("VehicleEvent")

local Vector3new = Vector3.new
local CFrameNew = CFrame.new

local fleet = workspace:FindFirstChild("TownVehicles")
if not fleet then
	fleet = Instance.new("Folder")
	fleet.Name = "TownVehicles"
	fleet.Parent = workspace
end

local cars = {}
local offers = {}
local delays = {}
local serial = 0

local SOUND_IDS=require(script.Parent.Config.VeloAudio)

local function nextId()
	serial = serial + 1
	return serial
end

local function alive(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and humanoid and humanoid.Health > 0 then
		return humanoid, root
	end
	return nil
end

local function message(player, text)
	remote:FireClient(player, "Notice", text)
end

local function makeOverlapParams(...)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local excluded = { road.model }
	for _, instance in ipairs({...}) do
		if instance then table.insert(excluded, instance) end
	end
	params.FilterDescendantsInstances = excluded
	return params
end

local function isFree(cf, size, params)
	for _, part in ipairs(workspace:GetPartBoundsInBox(cf, size, params)) do
		if part.CanCollide or part.Name == "HumanoidRootPart" then
			return false
		end
	end
	return true
end

local function nearestSpawn(position)
	local best, bestDistance = nil, math.huge
	local params = makeOverlapParams()
	for _, point in ipairs(road.slots) do
		local distance = (position - point.Position).Magnitude
		if distance < bestDistance and isFree(point * CFrameNew(0, 3.55, 0), Vector3new(9, 6.7, 13.5), params) then
			best, bestDistance = point, distance
		end
	end
	return best
end

local function placeBeside(vehicle, humanoid)
	local player = vehicle.player
	local currentHumanoid, characterRoot = alive(player)
	if humanoid ~= currentHumanoid or not characterRoot then return end

	local params = makeOverlapParams(vehicle.model, player.Character)
	local offsets = {
		{-6, 0}, {6, 0}, {0, 8}, {0, -8}, {-6, 5}, {6, -5},
	}
	for _, offset in ipairs(offsets) do
		local target = vehicle.pose * CFrameNew(offset[1], 3.3, offset[2])
		if isFree(target, Vector3new(3.5, 5.6, 3.5), params) then
			characterRoot.CFrame = target
			characterRoot.AssemblyLinearVelocity = Vector3new(0, 0, 0)
			return
		end
	end

	characterRoot.CFrame = vehicle.pose * CFrameNew(0, 9, 0)
	characterRoot.AssemblyLinearVelocity = Vector3new(0, 0, 0)
end

local function setHeadlights(v,on)
    v.headlights=on
    v.root:SetAttribute("Headlights",on)
    for _,b in ipairs(v.lamps.front) do
        b.Material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic
        b.HeadBeam.Enabled=on
    end
end
local function setBrakeLights(v,on)
    if v.braking==on then return end
    v.braking=on
    for _,b in ipairs(v.lamps.stop) do
        b.Material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic
    end
end
local function animate(v,opening)
    local pivot=CFrame.new(-2.92,0,-2.24)
    local move=pivot*CFrame.Angles(0,opening and -0.89 or 0,0)*pivot:Inverse()
    for _,d in ipairs(v.hinges) do
        game:GetService("TweenService"):Create(d[1],TweenInfo.new(0.32,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{C0=move*d[2]}):Play()
    end
end
local function addSounds(root)
    local horn=SOUND_IDS.Horn and SOUND_IDS.Horn>0 and SOUND_IDS.Horn or 138837778626202
    for name, id in pairs({Horn=horn,Harmony=horn,Drive=SOUND_IDS.Drive,Idle=SOUND_IDS.Idle,Start=SOUND_IDS.Start}) do
        if id>0 then
            local sound=Instance.new("Sound")
            sound.Name=name
            sound.SoundId="rbxassetid://"..id
            sound.Looped=name~="Start"
            sound.PlaybackSpeed=name=="Horn" and 0.87 or name=="Harmony" and 1.035 or 1
            sound.Volume=name=="Horn" and 0.43 or name=="Harmony" and 0.26 or name=="Start" and 0.49 or 0
            sound.RollOffMinDistance=9
            sound.RollOffMaxDistance=(name=="Horn" or name=="Harmony") and 115 or 74
            sound.Parent=root
        end
    end
end
local function playSound(root,name,on)
    if name=="Horn" then playSound(root,"Harmony",on) end
    local s=root:FindFirstChild(name)
    if not s then return end
    if on and not s.IsPlaying then s:Play()
    elseif not on and s.IsPlaying then s:Stop() end
end
local function mute(v)
    for _,n in ipairs({"Horn","Start","Idle","Drive"}) do playSound(v.root,n,false) end
    v.hornUntil=nil
end
local function ignition(v,on)
    mute(v)
    v.running=on
    v.root:SetAttribute("Running",on)
    if on then
        v.started=os.clock()
        playSound(v.root,"Start",true)
        playSound(v.root,"Idle",true)
        playSound(v.root,"Drive",true)
    end
end
local function mix(v,now,speed)
    if v.hornUntil and now>v.hornUntil then
        playSound(v.root,"Horn",false)
        v.hornUntil=nil
    end
    local backing=speed< -1
    if backing~=v.backing then
        v.backing=backing
        for _,b in ipairs(v.lamps.reverse) do
            b.Material=backing and Enum.Material.Neon or Enum.Material.SmoothPlastic
        end
    end
    local stale=now-(v.lastInput or 0)>0.45
    local power=not stale and v.gas or 0
    setBrakeLights(v,not stale and (v.brake or power*speed < -2))
    if not v.running then return end
    local fade=SOUND_IDS.Start==0 and 1 or math.clamp((now-v.started-0.46)*1.6,0,1)
    local load=math.clamp(math.abs(speed)/68+math.abs(power)*0.115,0,1)
    v.rev=v.rev+0.36*(load-v.rev)
    local idle,drive=v.root:FindFirstChild("Idle"),v.root:FindFirstChild("Drive")
    local cross=drive and math.clamp(v.rev*3.4,0,1) or 0
    if idle then
        idle.Volume=(0.34-0.27*cross)*fade
        idle.PlaybackSpeed=0.95+v.rev*1.02
    end
    if drive then
        drive.Volume=cross*fade*0.38
        drive.PlaybackSpeed=0.65+v.rev*0.86
    end
end
local function settle(vehicle)
	local root = vehicle.root
	root.AssemblyLinearVelocity = Vector3new(0, 0, 0)
	root.AssemblyAngularVelocity = Vector3new(0, 0, 0)
	root.Anchored = true

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { vehicle.model, vehicle.player.Character }
	params.RespectCanCollide = true

	local hit = workspace:Raycast(root.Position + Vector3new(0, 2, 0), Vector3new(0, -60, 0), params)
	local look = root.CFrame.LookVector * Vector3new(1, 0, 1)
	look = look.Magnitude > 0.1 and look.Unit or Vector3new(0, 0, -1)
	local ground = hit and hit.Position or vehicle.pose.Position
	vehicle.pose = CFrame.lookAt(ground, ground + look)
	root.CFrame = vehicle.pose * CFrameNew(0, 1.86, 0)
end

local function fitDriver(v,h)
    local session=v.session
    local lowered=0
    local function measure(final)
        if v.driver~=h or v.session~=session or v.seat.Occupant~=h or not h.Parent then return end
        local roof=v.model:FindFirstChild("Canopy")
        local head=h.Parent:FindFirstChild("Head")
        local joint=v.seat:FindFirstChild("SeatWeld")
        if not roof or not head or not joint or not joint:IsA("Weld") or joint.Part0~=v.seat then
            if final and RunService:IsStudio() then warn("[Velo 1.0.3] Could not measure Head, Canopy or SeatWeld") end
            return
        end
        local function top(part)
            local rel=roof.CFrame:ToObjectSpace(part.CFrame)
            local size=part.Size
            return rel.Y+0.5*(math.abs(rel.RightVector.Y)*size.X+math.abs(rel.UpVector.Y)*size.Y+math.abs(rel.LookVector.Y)*size.Z)
        end
        local ceiling=-roof.Size.Y/2-0.09
        local highest=top(head)
        for _,obj in ipairs(h.Parent:GetChildren()) do
            if obj:IsA("Accessory") then
                local handle=obj:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") and handle.Transparency<1 and top(handle)>top(head) then
                    highest=math.max(highest,top(handle))
                end
            end
        end
        local drop=math.clamp(highest-ceiling,0,math.max(0,0.44-lowered))
        if drop>0.005 then
            joint.C0=CFrame.new(0,-drop,0)*joint.C0
            lowered=lowered+drop
        end
        if final and RunService:IsStudio() then
            print(string.format("[Velo 1.0.3] seat lowered %.2f studs | avatar unchanged",lowered))
        end
    end
    task.delay(0.38,function() measure(false) end)
    task.delay(0.95,function() measure(false) end)
    task.delay(1.30,function() measure(true) end)
end

local function park(vehicle)
	local humanoid = vehicle.driver
	if not humanoid then return end

	
    vehicle.driver = nil
    vehicle.root.Anchored=true
    vehicle.exiting=nil
    vehicle.tipped=nil
    for piece,val in pairs(vehicle.mass or {}) do
        if piece.Parent then piece.Massless=val end
    end
    vehicle.mass=nil
	vehicle.player:SetAttribute("DrivingId", nil)
	vehicle.root:SetAttribute("DriveThrottle", 0)
	vehicle.root:SetAttribute("DriveBrake", false)
	setBrakeLights(vehicle, false)
	setHeadlights(vehicle, false)
	settle(vehicle)

	ignition(vehicle,false)
    vehicle.backing=false
    for _,b in ipairs(vehicle.lamps.reverse) do b.Material=Enum.Material.SmoothPlastic end

    if humanoid.Parent and vehicle.seat.Occupant == humanoid then
		humanoid.Sit = false
		local seatWeld = vehicle.seat:FindFirstChild("SeatWeld")
		if seatWeld and seatWeld.Part1 and seatWeld.Part1.Parent == humanoid.Parent then
			seatWeld:Destroy()
		end
	end

	local function dismount(retry)
		if vehicle.driver or not humanoid.Parent or cars[vehicle.player] ~= vehicle then return end
		if humanoid.SeatPart == vehicle.seat and retry < 4 then
			task.delay(0.08, function() dismount(retry + 1) end)
		elseif not humanoid.SeatPart then
			placeBeside(vehicle, humanoid)
		end
	end
	task.defer(function() dismount(0) end)
end

local function onOccupantChanged(vehicle)
	local humanoid = vehicle.seat.Occupant
	if not humanoid then
		if vehicle.driver then park(vehicle) end
		return
	end
	if humanoid == vehicle.driver then return end

	local expectedHumanoid = alive(vehicle.player)
	if cars[vehicle.player] ~= vehicle
		or humanoid ~= vehicle.attempt
		or humanoid ~= expectedHumanoid
		or vehicle.player:GetAttribute("StockTarget") then
		humanoid.Sit = false
		return
	end

	vehicle.attempt = nil
	vehicle.driver = humanoid
	vehicle.session = nextId()
    vehicle.mass={}
    for _,piece in ipairs(humanoid.Parent:GetDescendants()) do
        if piece:IsA("BasePart") then
            vehicle.mass[piece]=piece.Massless
            piece.Massless=true
        end
    end
	vehicle.root:SetAttribute("ParkingBrake95",false)
    vehicle.root.Anchored = false
	vehicle.root:SetNetworkOwner(vehicle.player)
	vehicle.root:SetAttribute("DriveThrottle", 0)
	vehicle.root:SetAttribute("DriveBrake", false)
	vehicle.gas,vehicle.brake,vehicle.rev=0,false,0
    ignition(vehicle,false)
	vehicle.player:SetAttribute("DrivingId", vehicle.session)
    fitDriver(vehicle,humanoid)
end

local function removeVehicle(player)
	local vehicle = cars[player]
	if not vehicle then return end
	cars[player] = nil
	if vehicle.occupantConnection then
		vehicle.occupantConnection:Disconnect()
	end
	if vehicle.driver then
		park(vehicle)
	end
	if vehicle.model and vehicle.model.Parent then
		vehicle.model:Destroy()
	end
	player:SetAttribute("CarKind", nil)
	player:SetAttribute("CarId", nil)
	player:SetAttribute("DrivingId", nil)
end

local function spawnVehicle(player, kind, characterRoot)
	if cars[player] then
		message(player, "Store your current vehicle first.")
		return
	end

	local vehicleConfig = Config[kind]
	if not vehicleConfig then
		message(player, "That vehicle is not available.")
		return
	end

	local spawnPoint = nearestSpawn(characterRoot.Position)
	if not spawnPoint then
		message(player, "No free road space. No charge.")
		return
	end

	local id = nextId()
	local model, root, seat = VehicleBuilder.Make(id, kind, vehicleConfig, spawnPoint)
	local vehicle = {
		player = player,
		id = id,
		kind = kind,
		model = model,
		root = root,
		seat = seat,
		pose = spawnPoint,
		config = vehicleConfig,
		headlights = false,
		braking = false,
	}

	-- Keep only the chassis as the physical mass/collision body.
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") and descendant ~= root then
			descendant.Massless = true
			descendant.CanCollide = false
			descendant.Anchored = false
		end
	end

	root.CustomPhysicalProperties = PhysicalProperties.new(2, 0.32, 0)
	root.Anchored = true
	vehicle.hinges={}
    for _,joint in ipairs(model:GetDescendants()) do
        if joint.Name=="Hinge" and joint:IsA("Weld") then table.insert(vehicle.hinges,{joint,joint.C0}) end
    end
    vehicle.lamps={front={},stop={},reverse={}}
    for _,b in ipairs(model:GetChildren()) do
        if b.Name:find("^Headlight_") then table.insert(vehicle.lamps.front,b)
        elseif b.Name:find("^BrakeLight_") then table.insert(vehicle.lamps.stop,b)
        elseif b.Name:find("^Reverse_") then table.insert(vehicle.lamps.reverse,b) end
    end
    addSounds(root)
    setHeadlights(vehicle, false)
	setBrakeLights(vehicle, false)

	vehicle.occupantConnection = seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		onOccupantChanged(vehicle)
	end)

	-- Parent only after all joints and sound objects have been built.
	model.Parent = fleet
	local success, debitResult = PlayerData.TryDebit(player, vehicleConfig.Price)
	if not success then
		vehicle.occupantConnection:Disconnect()
		model:Destroy()
		message(player, debitResult or "Payment failed.")
		return
	end

	cars[player] = vehicle
	player:SetAttribute("CarKind", kind)
	player:SetAttribute("CarId", id)
	message(player, kind .. " ready. Follow the marker.")
	if RunService:IsStudio() then
		print("[Town Drive] Spawned", kind, player.UserId, "price", vehicleConfig.Price, "balance", debitResult)
	end
end

local function validAxis(value)
	return value == -1 or value == 0 or value == 1
end

remote.OnServerEvent:Connect(function(player, action, ...)
	if player.Parent ~= Players or type(action) ~= "string" then return end

	local argumentCount = select("#", ...)
	local token, a, b, c, park95 = ...
	local now = os.clock()
	local playerDelays = delays[player]
	if not playerDelays then
		playerDelays = {}
		delays[player] = playerDelays
	end
	local vehicle = cars[player]
    if type(token)=="number" and (token~=token or math.abs(token)>9007199254740991) then return end

    if action == "Drive" then
		if now < (playerDelays.drive or 0) then return end
		playerDelays.drive = now + 0.025
		if (argumentCount ~= 4 and (argumentCount ~= 5 or type(park95) ~= "boolean"))
			or not vehicle
			or not vehicle.driver or vehicle.exiting or vehicle.driver~=alive(player)
			or token ~= vehicle.session
			or vehicle.seat.Occupant ~= vehicle.driver
			or not validAxis(a)
			or not validAxis(b)
			or type(c) ~= "boolean" then
			return
		end
		if not vehicle.running then a=0 end
        vehicle.root:SetAttribute("DriveThrottle", a)
		vehicle.root:SetAttribute("DriveBrake", c)
        vehicle.root:SetAttribute("ParkingBrake95", c and park95==true)
		vehicle.gas,vehicle.brake,vehicle.lastInput=a,c,now
		return
	end

	if action=="Horn" or action=="Lights" or action=="Ignition" or action=="Exit" then
        if not vehicle or not vehicle.driver or token~=vehicle.session
           or vehicle.driver~=alive(player) or vehicle.seat.Occupant~=vehicle.driver then return end
        if action=="Horn" then
            if argumentCount~=2 or type(a)~="boolean" then return end
            if a then
                if now<(playerDelays.horn or 0) then return end
                playerDelays.horn=now+0.08
                vehicle.hornUntil=now+0.68
            else
                if not vehicle.hornUntil then return end
                vehicle.hornUntil=nil
            end
            playSound(vehicle.root,"Horn",a)
        elseif argumentCount==1 then
            if action=="Exit" then
                if vehicle.exiting or now<(playerDelays.exit or 0) then return end
                playerDelays.exit=now+0.35
                if vehicle.root.AssemblyLinearVelocity.Magnitude>2 then message(player,"Brake before exiting") return end
                vehicle.exiting=true
                settle(vehicle)
                animate(vehicle,true)
                task.delay(0.34,function()
                    if cars[player]~=vehicle or vehicle.session~=token then return end
                    park(vehicle)
                    task.delay(0.32,function()
                        if cars[player]==vehicle and not vehicle.attempt then animate(vehicle,false) end
                    end)
                end)
            elseif action=="Ignition" and now>=(playerDelays.engine or 0) then
                playerDelays.engine=now+1
                if vehicle.root.AssemblyLinearVelocity.Magnitude>1.5 or vehicle.exiting then
                    message(player,"Stop before changing ignition")
                else ignition(vehicle,not vehicle.running) end
            elseif action=="Lights" and now>=(playerDelays.lamps or 0) then
                playerDelays.lamps=now+0.24
                setHeadlights(vehicle,not vehicle.headlights)
            end
        end
        return
    end

    local humanoid, characterRoot = alive(player)
	if not humanoid or humanoid.SeatPart or player:GetAttribute("StockTarget") then return end

	if action == "Open" and argumentCount == 0 then
		if now < (playerDelays.open or 0) then return end
		playerDelays.open = now + 0.35
		local cash = PlayerData.GetBalance(player)
		if cash == nil then
			message(player, "Wallet unavailable. Try again.")
			return
		end
		local offerId = nextId()
		offers[player] = { id = offerId, expiresAt = now + Config.OfferSeconds }
		remote:FireClient(
			player,
			"Menu",
			offerId,
			cash,
			Config.Car.Price,
			Config.Taxi.Price,
			vehicle and vehicle.kind or nil
		)
		return
	end

	if action == "Choose" and argumentCount == 2 then
		local offer = offers[player]
		if not offer or token ~= offer.id then return end
		offers[player] = nil
		if now >= offer.expiresAt then
			message(player, "Reopen Cars to try again.")
			return
		end

		if a=="Recall" then
 local car,who,body,times=vehicle,player,characterRoot,playerDelays
 if not car or car.driver or car.attempt or car.exiting or car.seat.Occupant or car.seat:FindFirstChild("SeatWeld") or not car.root.Parent then
  return message(who,"Park and exit the vehicle first.")
 end
 if who:GetAttribute("Inside104") or body.Position.X>3700 then return message(who,"Return to town before recalling your ride.") end
 if now<(times.recall97 or 0) then return message(who,"Please wait before recalling again.") end
 times.recall97=now+4
 local best,dist=nil,math.huge
 local cfg=road
 local check=makeOverlapParams(car.model)
 local function try(cf)
  local delta=(cf.Position-body.Position).Magnitude
  if delta>=dist or delta>600 then return end
  if isFree(cf*CFrame.new(0,3.55,0),Vector3.new(9.5,6.7,14),check) then best,dist=cf,delta end
 end
 for _,slot in ipairs(cfg.slots) do try(slot) end
 local streets=workspace:FindFirstChild("SunriseRoads92")
 local ridge=streets and streets:FindFirstChild("Ridge Drive")
 if ridge then
  for _,part in ipairs(ridge:GetChildren())do
   if part:IsA("BasePart") and part.Name=="Uphill lane" and part.Material==Enum.Material.Asphalt then
    local lane=part.CFrame
    local width=part.Size.X
    if width>=22 then
     for _,side in ipairs({-1,1})do try(lane*CFrame.new(side*5.8,part.Size.Y/2,0)*CFrame.Angles(0,side==1 and 0 or math.pi,0))end
    end
   end
  end
 end
 if not best then return message(who,"No clear road nearby. Your ride has not moved.") end
 car.root.Anchored=true
 car.root.AssemblyLinearVelocity=Vector3.zero car.root.AssemblyAngularVelocity=Vector3.zero
 car.pose=best car.speed=0 car.gas=0 car.steer=0 car.turn=0 car.pause=0
 car.root.CFrame=best*CFrame.new(0,1.86,0)
 return message(who,"Ride recalled to the nearest clear road. No charge.")
end

        if a == "Store" and vehicle and not vehicle.driver and not vehicle.attempt and not vehicle.seat.Occupant then
			removeVehicle(player)
			message(player, "Vehicle stored.")
		elseif (a == "Car" or a == "Taxi") and not vehicle then
			spawnVehicle(player, a, characterRoot)
		end
		return
	end

	if action == "Enter" and argumentCount == 1 and vehicle and token == vehicle.id then
        if vehicle.root:GetAttribute("ParkingLocked") then message(player,"Unlock your car first.") return end
		if now < (playerDelays.enter or 0)
			or vehicle.driver
			or vehicle.seat.Occupant
			or vehicle.attempt then
			return
		end
		playerDelays.enter = now + 0.8
		if (characterRoot.Position - vehicle.root.Position).Magnitude > (Config.Reach + 0.5) then
			return
		end
		offers[player] = nil
		local ticket={}
        vehicle.ticket=ticket
        vehicle.attempt = humanoid
		animate(vehicle,true)
        task.delay(0.35,function()
            if vehicle.ticket~=ticket or cars[player]~=vehicle or vehicle.attempt~=humanoid then return end
            local live,hrp=alive(player)
            if live~=humanoid or live.SeatPart or player:GetAttribute("StockTarget") or vehicle.seat.Occupant
                or (hrp.Position-vehicle.root.Position).Magnitude>Config.Reach+1 then
                vehicle.attempt=nil
                animate(vehicle,false)
                return
            end
            vehicle.seat:Sit(humanoid)
            task.delay(0.26,function()
                if vehicle.ticket==ticket and cars[player]==vehicle and not vehicle.exiting then animate(vehicle,false) end
            end)
		if vehicle.seat.Occupant == humanoid then
			onOccupantChanged(vehicle)
		end
		        end)
        task.delay(1.12, function()
			if vehicle.ticket==ticket and cars[player] == vehicle and vehicle.attempt == humanoid then
				vehicle.attempt = nil
				message(player, "Wait a moment, then enter again.")
			end
		end)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	removeVehicle(player)
	offers[player] = nil
	delays[player] = nil
end)

local elapsed=0
RunService.Heartbeat:Connect(function(dt)
    elapsed=elapsed+dt
    if elapsed<0.08 then return end
    elapsed=0
    local now=os.clock()
    for player,v in pairs(cars) do
        if v.driver then
            if v.root.CFrame.UpVector.Y<0.25 then v.tipped=v.tipped or now else v.tipped=nil end
            if v.seat.Occupant~=v.driver or v.driver~=alive(player) or player:GetAttribute("StockTarget") then
                park(v)
            elseif v.tipped and now-v.tipped>1.5 then
                park(v)
                message(player,"Car recovered. Press F to enter.")
            elseif v.root.Position.Y< -35 or v.root.AssemblyLinearVelocity.Magnitude>165 then
                v.root.Anchored=true
                v.root.CFrame=v.pose*CFrame.new(0,1.86,0)
                park(v)
            else
                mix(v,now,v.root.AssemblyLinearVelocity:Dot(v.root.CFrame.LookVector))
            end
        end
    end
end)