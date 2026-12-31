-- ServerScriptService > MarketServer (Script)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Data = require(script.Parent.Services.PlayerData)
local remote = RS:WaitForChild("MarketEvent")
local tickets, nextCall, nextPrompt = {}, {}, {}
local serial = 0

local cafe=workspace:WaitForChild("SunriseCafe")
local function near(player,counter)
    local prompt=counter.ShopPrompt
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if (counter==cafe.Checkout or counter==cafe.BakeryTill) and root then
        local v=counter.CFrame:PointToObjectSpace(root.Position)
        if not (v.Z>1.65 and v.Z<7 and math.abs(v.X)<5.5 and v.Y> -1.7 and v.Y<6.8) or player:GetAttribute('StockTarget') then return false end
    end
    return player.Parent == Players and root and humanoid and humanoid.Health > 0
        and counter:IsDescendantOf(workspace) and counter.Anchored and prompt.Parent == counter
        and prompt.Enabled and (root.Position - counter.Position).Magnitude <= prompt.MaxActivationDistance + 0.5
end

local function deny(player, message)
    tickets[player] = nil
    remote:FireClient(player, "Error", message)
end

local function issue(player, action, message, counter)
    local bag = Data.GetInventory(player)
    if not bag then return deny(player, "Bag unavailable. Try again shortly.") end
    serial = serial + 1
    local shop=(counter==cafe.Checkout or counter==cafe.BakeryTill) and "Cafe" or "Market"
    tickets[player] = {counter=counter,shop=shop,number = serial, expiry = os.clock() + 120}
    remote:FireClient(player, action, message, bag, serial, Data.GetBalance(player), counter.Position, shop)
end

local function connect(till)
    till.ShopPrompt.Triggered:Connect(function(player)
        local now = os.clock()
        if now < (nextPrompt[player] or 0) or not near(player,till) then return end
        nextPrompt[player] = now + 0.5
        issue(player,"Open","",till)
    end)
end

connect(cafe.Checkout)
connect(cafe.BakeryTill)

remote.OnServerEvent:Connect(function(player, action, ...)
    if player.Parent ~= Players then return end
    local now = os.clock()
    if now < (nextCall[player] or 0) then return end
    nextCall[player] = now + 0.16
    local argc = select("#", ...)
    if action == "Bag" and argc == 0 then
        tickets[player] = nil
        local bag = Data.GetInventory(player)
        if not bag then return deny(player, "Bag unavailable. Try again shortly.") end
        remote:FireClient(player, "Bag", "", bag, nil, Data.GetBalance(player))
        return
    end
    if action ~= "Checkout" or argc ~= 2 then return end
    local entries, token = ...
    if type(entries) ~= "table" or type(token) ~= "number" then return end
    local ticket = tickets[player]
    if not ticket or ticket.number ~= token then return end
    tickets[player] = nil
    if now > ticket.expiry or not near(player,ticket.counter) then
        return deny(player, "Reopen the shop at the till.")
    end
    local ok, result = Data.BuyCart(player, entries,ticket.shop)
    if ok then
        if game:GetService("RunService"):IsStudio() then
            print("[Town] Bought", player.UserId, "cart", result)
        end
        issue(player, "Bought", "Payment confirmed",ticket.counter)
    else
        issue(player, "Rejected", result,ticket.counter)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    tickets[player], nextCall[player], nextPrompt[player] = nil, nil, nil
end)