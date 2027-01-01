-- ServerScriptService > Services > PlayerData  |  ModuleScript
-- One worker per player serialises opening, periodic saves and the final write.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(script.Parent.Parent.Config.EconomyConfig)
local Store = require(script.Parent.ProfileStore)
local studio = RunService:IsStudio()
local unlimited1093 = Store.PublicBeta99==true or (studio and Store.Preview==true and Config.StudioMode=="Preview")
local records = {}
local shuttingDown = false
local started = false
local Data = {}

local function state(player, label)
    if player.Parent == Players then player:SetAttribute("ProfileState", label) end
end

local function unavailable(player, reason)
    warn("[Town] Profile unavailable", player.UserId, reason)
    if player.Parent ~= Players then return end
    state(player, "Unavailable")
    local message = "Your data is unavailable. Please rejoin in a few minutes."
    if reason == "busy" then
        message = "Your previous session is still closing. Please try again shortly."
    elseif studio and reason == "network" then
        message = "Studio storage unavailable. Check Output and API access in your test experience."
    end
    player:Kick(message)
end

local function closing(player, r)
    return shuttingDown or r.closing or player.Parent ~= Players
end

local function run(player, r)
    local session, reason = Store.Open(player.UserId)
    if not session then
        if not closing(player, r) then unavailable(player, reason) end
        return
    end
    r.session = session
    r.nextSave = os.clock() + Config.AutosaveSeconds + math.random(0, 8)
    if not closing(player, r) then
        if unlimited1093 then
            session.data.Money=math.min(9999999,Config.MaximumMoney)
            player:SetAttribute("PublicBeta99",Store.PublicBeta99==true)
            player:SetAttribute("Unlimited1093",true)
        end
        player:SetAttribute("Money", session.data.Money)
        state(player, Store.Preview and "Preview" or "Ready")
        if studio then print("[Town] Loaded", player.UserId, session.data.Money, Config.StudioMode) end
    end

    while not closing(player, r) do
        if os.time() >= session.expiresAt - Config.SafetySeconds then
            r.closing = true
            unavailable(player, "lease timeout")
            break
        end
        if os.clock() >= r.nextSave then
            local version = r.version
            if not Store.Preview then state(player, "Saving") end
            local ok, why = Store.Save(session, false)
            if ok then
                r.paused = false
                local changed = version ~= r.version
                local delaySeconds = Config.AutosaveSeconds + math.random(0, 8)
                if changed and studio then delaySeconds = 8 end
                r.nextSave = os.clock() + delaySeconds
                if not closing(player, r) then
                    state(player, Store.Preview and "Preview" or (changed and "Pending" or "Saved"))
                end
                if studio and not Store.Preview and not changed then
                    print("[Town] Saved", player.UserId, session.data.Money)
                end
            elseif why == "network" then
                r.paused = true
                state(player, "Retrying")
                r.nextSave = os.clock() + 8
            else
                r.closing = true
                unavailable(player, why)
                return -- never retry over a different owner's record
            end
        end
        if not closing(player, r) then task.wait(0.5) end
    end

    -- Includes leaving while Open or an autosave was yielding.
    r.closing = true
    local ok, why = Store.Save(session, true)
    if not ok then
        warn("[Town] Final save unconfirmed", player.UserId, why)
    elseif studio and not Store.Preview then
        print("[Town] Saved and released", player.UserId, session.data.Money)
    end
end

local function join(player)
    if shuttingDown or records[player] or player.Parent ~= Players then return end
    local r = { closing = false, paused = false, version = 0 }
    records[player] = r
    state(player, "Loading")
    task.spawn(function()
        local ok, err = pcall(run, player, r)
        records[player] = nil
        if not ok then
            warn("[Town] Worker error", tostring(err))
            unavailable(player, "worker error")
        end
    end)
end

function Data.Start()
    assert(not started, "PlayerData.Start must run once")
    started = true
    Players.PlayerRemoving:Connect(function(player)
        local r = records[player]
        if r then r.closing = true end
    end)
    game:BindToClose(function()
        shuttingDown = true
        local deadline = os.clock() + 26
        while next(records) and os.clock() < deadline do task.wait(0.1) end
        if next(records) then warn("[Town] Shutdown ended with unconfirmed saves") end
    end)
    Players.PlayerAdded:Connect(join)
    for _, player in ipairs(Players:GetPlayers()) do join(player) end
end

local function writable(player)
    local r = records[player]
    if not r or not r.session or r.paused or closing(player, r) then return nil end
    if os.time() >= r.session.expiresAt - Config.SafetySeconds then return nil end
    return r
end

function Data.GetBalance(player)
    local r = writable(player)
    if not r then return nil end
    return r.session.data.Money
end

-- Neither operation yields. Only other server scripts choose an amount.
local function change(player, amount, direction)
    if type(amount) ~= "number" or not (amount > 0 and amount <= Config.MaximumMoney)
        or amount % 1 ~= 0 then return false, "Invalid amount" end
    local r = writable(player)
    if not r then return false, "Profile unavailable" end
    if Store.PublicBeta99 then amount=0 elseif unlimited1093 and direction==-1 then return true,r.session.data.Money end
    local balance = r.session.data.Money + direction * amount
    if balance < 0 then return false, "Insufficient funds" end
    if balance > Config.MaximumMoney then return false, "Balance limit" end
    r.session.data.Money = balance
    r.version = r.version + 1
    player:SetAttribute("Money", balance)
    if not Store.Preview then
        state(player, "Pending")
        if studio then r.nextSave = math.min(r.nextSave, os.clock() + 8) end
    end
    return true, balance
end

function Data.Credit(player, amount)
    return change(player, amount, 1)
end

function Data.TryDebit(player, amount)
    return change(player, amount, -1)
end

-- Town Phase 2. Keep wallet and item mutations within one non-yielding operation.
local Catalog = require(game:GetService("ReplicatedStorage"):WaitForChild("ItemConfig"))

function Data.GetInventory(player)
    local r = writable(player)
    if not r then return nil end
    local contents = {}
    for _, item in ipairs(Catalog.Items) do
        local amount = r.session.data.Inventory[item.Id]
        if amount ~= nil then
            if type(amount) ~= "number" or amount < 0 or amount % 1 ~= 0 or amount > 999999999 then
                return nil
            end
            contents[item.Id] = amount
        end
    end
    return contents
end

-- One validation pass, then one non-yielding wallet and inventory update.
function Data.BuyCart(player, entries, shop)
    local r = writable(player)
    if not r then return false, "Wallet unavailable" end
    local contents = Data.GetInventory(player)
    if not contents or type(entries) ~= "table" then return false, "Invalid cart" end
    local profile = r.session.data
    local updated = {}
    for k,v in pairs(profile.Inventory) do updated[k] = v end
    local total, lines = 0, 0
    for id, qty in pairs(entries) do
        lines = lines + 1
        local item = type(id) == "string" and #id <= 32 and Catalog.ById[id]
        if lines > #Catalog.Items or not item or (item.Shop or "Market")~=(shop or "Market") or type(qty) ~= "number"
            or not (qty >= 1 and qty <= Catalog.StackLimit and qty % 1 == 0) then
            return false, "Invalid cart"
        end
        local count = (contents[id] or 0) + qty
        if count > Catalog.StackLimit then return false, "Item limit reached" end
        updated[id] = count
        total = total + item.Price * qty
    end
    if lines == 0 then return false, "Cart is empty" end
    if not unlimited1093 and total > profile.Money then return false, "Not enough B$" end
    local old = profile.Inventory
    profile.Inventory = updated
    local ok, balance = change(player, total, -1)
    if not ok then profile.Inventory = old end
    return ok, balance
end

function Data.BuyOne(player, id)
    local item = type(id) == "string" and Catalog.ById[id]
    if not item then return false, "Unknown item" end
    local r = writable(player)
    if not r then return false, "Wallet unavailable" end
    local profile = r.session.data
    local contents = Data.GetInventory(player)
    if not contents then return false, "Bag unavailable" end
    local count = contents[id] or 0
    if count >= Catalog.StackLimit then return false, "Item limit reached" end
    if not unlimited1093 and profile.Money < item.Price then return false, "Not enough B$" end

    -- The existing change() handles dirty state, save scheduling and the HUD.
    -- The inventory write precedes any possible Money change signal.
    local old = profile.Inventory[id]
    profile.Inventory[id] = count + 1
    local ok, result = change(player, item.Price, -1)
    if not ok then
        profile.Inventory[id] = old
        return false, result
    end
    return true, result
end

-- Phase 3. Preserve the existing profile, store names, inventory and other jobs.
local JobConfig = require(script.Parent.Parent.Config.JobConfig)
local function counter(n)
    if n == nil then return 0 end
    if type(n)=="number" and n>=0 and n%1==0 and n<9007199254740991 then return n end
    return nil
end

function Data.StockStats(player)
    local r = writable(player)
    if not r then return nil end
    local j = r.session.data.JobProgress
    local shifts = counter(j.CompletedShifts.Supermarket)
    local shelves = counter(j.ShelvesStocked)
    local cafe=counter(j.CompletedShifts.Cafe)
    if shifts and shelves and cafe then return shifts+cafe, shelves, shifts, cafe end
    return nil
end

-- Employment is a saved choice. Only completed shifts determine eligibility.
local Cafe=require(script.Parent.Parent.Config.CafeConfig)
local Career=require(script.Parent.Parent.Config.CareerConfig)
local function assign(p,role,mode)
    local r=writable(p)
    if not r then return false end
    local j=r.session.data.JobProgress
    if j.CurrentJob==role and j.Employment==mode then return true end
    j.CurrentJob,j.Employment=role,mode
    r.version=r.version+1
    if not Store.Preview then
        state(p,"Pending")
        if studio then r.nextSave=math.min(r.nextSave,os.clock()+8) end
    end
    return true
end

function Data.TakeJob(p,role,full)
    local shifts=Data.StockStats(p)
    if not shifts or type(full)~="boolean" or (role~="Stocking" and role~="Customers" and role~="Barista") then return false end
    if full and shifts<Career.UnlockShifts then return false end
    return assign(p,role,full and "Full-time" or "Part-time")
end

function Data.Resign(p)
    return assign(p,"","")
end

function Data.Career(p)
    local r=writable(p)
    local shifts,shelves,market,cafe=Data.StockStats(p)
    local served,happy=Data.CustomerStats(p)
    if not r or not shifts or not served then return nil end
    local j=r.session.data.JobProgress
    local cs,ch=counter(j.CafeServed),counter(j.CafeHappy)
    if not cs or not ch or ch>cs then return nil end
    return {market=market,cafe=cafe,cafeServed=cs,cafeHappy=ch,role=j.CurrentJob,mode=j.Employment,shifts=shifts,shelves=shelves,
        served=served,happy=happy,threshold=Career.UnlockShifts,
        stockPay=Career.StockPay,stockTasks=#Career.StockRoute,
        servicePay=Career.CustomerPay,serviceTasks=#Career.Requests,seconds=Career.ShiftSeconds}
end

-- Only the shift controller calls this after verifying the current delivery.
-- The existing change function marks both counters and the balance dirty together.
function Data.PayShelf(player, final)
    local r = writable(player)
    local shifts, shelves, market = Data.StockStats(player)
    if not r or not shifts then return false,"Saving unavailable. Try again." end
    local j = r.session.data.JobProgress
    local oldShelves, oldShifts = j.ShelvesStocked, j.CompletedShifts.Supermarket
    j.ShelvesStocked = shelves+1
    if final then j.CompletedShifts.Supermarket = market+1 end
    local pay=j.Employment=="Full-time" and Career.StockPay or JobConfig.PayPerShelf
    local ok, why = change(player, pay, 1)
    if not ok then
        j.ShelvesStocked, j.CompletedShifts.Supermarket = oldShelves, oldShifts
        return false, why
    end
    return true, shifts+(final and 1 or 0), shelves+1
end

-- Phase 4. Missing counters on pre-existing profiles start at zero.
local customer=require(script.Parent.Parent.Config.CustomerConfig)
function Data.CustomerStats(p)
    local r=writable(p)
    if not r then return nil end
    local j=r.session.data.JobProgress
    local served,happy=counter(j.CustomersServed),counter(j.HappyCustomers)
    if served and happy and happy<=served then return served,happy end
    return nil
end

function Data.PayCustomer(p,quick,final)
    local r=writable(p)
    local served,happy=Data.CustomerStats(p)
    local shifts,_,market=Data.StockStats(p)
    if not r or not served or not shifts then return false,"Profile unavailable. Retry." end
    local j=r.session.data.JobProgress
    local a,b,c=j.CustomersServed,j.HappyCustomers,j.CompletedShifts.Supermarket
    j.CustomersServed=served+1
    j.HappyCustomers=happy+(quick and 1 or 0)
    if final then j.CompletedShifts.Supermarket=market+1 end
    local pay=(j.Employment=="Full-time" and Career.CustomerPay or customer.Pay)+(quick and customer.QuickBonus or 0)
    local ok,why=change(p,pay,1)
    if not ok then
        j.CustomersServed,j.HappyCustomers,j.CompletedShifts.Supermarket=a,b,c
        return false,why
    end
    return true,pay,shifts+(final and 1 or 0)
end

-- Cafe statistics live alongside the market counters in the same save.
function Data.PayCafe(p,kind,quick,final)
    local r=writable(p)
    local info=Data.Career(p)
    if not r or not info or info.role~="Barista" or not Cafe.Tasks[kind] then
        return false,"Career unavailable. Try again."
    end
    local j=r.session.data.JobProgress
    local plan=info.mode=="Full-time" and Cafe.Full or Cafe.Part
    local serve=kind=="Serve"
    local tip=serve and quick
    local pay=plan.pay+(tip and Cafe.Bonus or 0)
    local a,b,c=j.CafeServed,j.CafeHappy,j.CompletedShifts.Cafe
    if serve then j.CafeServed=info.cafeServed+1 end
    if tip then j.CafeHappy=info.cafeHappy+1 end
    if final then j.CompletedShifts.Cafe=info.cafe+1 end
    local ok,why=change(p,pay,1)
    if not ok then
        j.CafeServed,j.CafeHappy,j.CompletedShifts.Cafe=a,b,c
        return false,why
    end
    return true,pay,info.shifts+(final and 1 or 0)
end

function Data.GroveHistory(player)
 local r=writable(player)
 if r then return r.session.data.GroveReceipts or {} end
end
function Data.GrovePurchase(player,entries,receipt)
 local r=writable(player)
 if not r then return false,"Wallet unavailable" end
 local profile=r.session.data
 local old=profile.GroveReceipts
 local nextList={receipt}
 if old then
  for i=1,math.min(19,#old) do table.insert(nextList,old[i]) end
 end
 profile.GroveReceipts=nextList
 local ok,balance=Data.BuyCart(player,entries,"Market")
 if not ok then profile.GroveReceipts=old end
 return ok,balance
end


local homeCost104={750,8500}
-- HomeKeys1101 uses 1 for Willow, 2 for Cedar and 3 for both.
-- Old levels are a single property. Keep the old value as historical data.
function Data.Home104(p)
 local r=writable(p)
 if not r then return nil end
 local d=r.session.data
 local keys=d.HomeKeys1101
 if keys==nil then
  keys=d.HomeLevel104 or 0
  if keys==3 then return nil end
 end
 if keys==0 or keys==1 or keys==2 or keys==3 then return keys end
end
function Data.Owns1101(keys,n)
 return (n==1 or n==2) and (keys==n or keys==3)
end
function Data.BuyHome104(p,n,quote)
 local r=writable(p)
 local keys=Data.Home104(p)
 if not r or keys==nil then return false,"Profile unavailable" end
 if n~=1 and n~=2 then return false,"Invalid house" end
 if Data.Owns1101(keys,n) then return false,"Already owned" end
 local cost=homeCost104[n]
 if quote~=cost then return false,"Price changed. Reopen Houses." end
 local d=r.session.data
 local previous=d.HomeKeys1101
 d.HomeKeys1101=keys+n
 local ok,reason=Data.TryDebit(p,cost)
 if not ok then d.HomeKeys1101=previous return false,reason end
 return true,(n==1 and "Willow" or "Cedar").." keys added to Houses"
end

return table.freeze(Data)