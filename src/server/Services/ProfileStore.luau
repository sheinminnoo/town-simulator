-- ServerScriptService > Services > ProfileStore  |  ModuleScript
-- Only the per-player worker in PlayerData calls Open and Save.
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Config = require(script.Parent.Parent.Config.EconomyConfig)
local studio = RunService:IsStudio()
local preview = studio and Config.StudioMode == "Preview"
local publicBeta99 = not studio and game.PlaceId == 91033345099002 and game.PrivateServerId == ""
local storeName = publicBeta99 and "SunriseBeta99_91033345099002" or (studio and Config.StudioStore or Config.LiveStore)
assert(not publicBeta99 or (storeName~=Config.LiveStore and storeName~=Config.StudioStore),"Beta save conflict")
local store
local memory = {}
local Store = { Preview = preview, PublicBeta99 = publicBeta99 }

local function whole(n, maximum)
    return type(n) == "number" and n >= 0 and n <= maximum and n % 1 == 0
end

assert(not studio or preview or Config.StudioMode == "DataStore", "Unknown StudioMode")
assert(Config.LiveStore ~= Config.StudioStore, "Use distinct stores")
assert(whole(Config.StartingMoney, Config.MaximumMoney), "Invalid starting money")
assert(Config.AutosaveSeconds + Config.SafetySeconds + 15 < Config.LeaseSeconds)

local function newProfile()
    return {
        SchemaVersion = 1,
        Money = Config.StartingMoney,
        Inventory = {},
        JobProgress = { CurrentJob = "", Employment = "", CompletedShifts = {} },
    }
end

-- Profiles are plain data tables. A write uses a snapshot, never a live reference.
function Store.Copy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for k, v in pairs(value) do
        copy[k] = Store.Copy(v)
    end
    return copy
end

local function valid(p)
    if type(p) ~= "table" or p.SchemaVersion ~= 1 then return false end
    if not whole(p.Money, Config.MaximumMoney) or type(p.Inventory) ~= "table" then
        return false
    end
    local job = p.JobProgress
    if type(job) ~= "table" or type(job.CurrentJob) ~= "string"
        or type(job.Employment) ~= "string" or type(job.CompletedShifts) ~= "table" then
        return false
    end
    local lease = p.Session
    return lease == nil or (type(lease) == "table" and type(lease.Owner) == "string"
        and lease.Owner ~= "" and whole(lease.ExpiresAt, 9007199254740991))
end

local function update(key, transform)
    if preview then
        local value = transform(Store.Copy(memory[key]), nil)
        if value ~= nil then memory[key] = Store.Copy(value) end
        return value
    end
    if studio and game.GameId == 0 then
        error("Publish a separate test experience before using DataStore mode")
    end
    store = store or DataStoreService:GetDataStore(storeName)
    return store:UpdateAsync(key, transform)
end

-- A callback can run more than once. It must never yield or award money.
local function commit(session, snapshot, release)
    local opening = snapshot == nil
    local key = "user_" .. tostring(session.userId)
    local users = session.userId > 0 and {session.userId} or {}
    for attempt = 1, Config.MaxAttempts do
        local refused
        local ok, result = pcall(update, key, function(old, info)
            refused = nil
            if old == nil and opening then old = newProfile() end
            if not valid(old) then
                refused = "invalid"
                return nil
            end

            local now = os.time()
            local lease = old.Session
            if opening then
                if lease and lease.Owner ~= session.token and lease.ExpiresAt > now then
                    refused = "busy"
                    return nil
                end
            elseif not lease or lease.Owner ~= session.token then
                refused = "lost"
                return nil
            end

            local nextValue = Store.Copy(snapshot or old)
            if release then
                nextValue.Session = nil
            else
                nextValue.Session = { Owner = session.token, ExpiresAt = now + Config.LeaseSeconds }
            end
            local metadata = info and info:GetMetadata() or {}
            return nextValue, users, metadata
        end)

        if ok and refused == nil and result ~= nil then
            result = Store.Copy(result)
            session.expiresAt = result.Session and result.Session.ExpiresAt or 0
            result.Session = nil
            return result
        end
        if ok and refused ~= "busy" then return nil, refused or "cancelled" end
        if not ok then
            warn("[Town] Store request failed", key, attempt, tostring(result))
        end
        if attempt == Config.MaxAttempts then
            return nil, ok and "busy" or "network"
        end
        task.wait(2 ^ (attempt - 1) + math.random() * 0.4)
    end
    return nil, "network"
end

function Store.Open(userId)
    local session = { userId = userId, token = HttpService:GenerateGUID(false), expiresAt = 0 }
    local profile, reason = commit(session, nil, false)
    if not profile then return nil, reason end
    session.data = profile
    return session
end

function Store.Save(session, release)
    if not valid(session.data) then return false, "invalid" end
    local result, reason = commit(session, Store.Copy(session.data), release)
    return result ~= nil, reason
end

return table.freeze(Store)
