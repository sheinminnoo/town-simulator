-- ServerScriptService > StudioWalletTest  |  Script
-- No test stations or handlers exist in a live game.
if not game:GetService("RunService"):IsStudio() then return end
local Players = game:GetService("Players")
local Config = require(script.Parent.Config.EconomyConfig)
if not Config.StudioTestStations then return end
local Data = require(script.Parent.Services.PlayerData)
local Theme = require(game:GetService("ReplicatedStorage"):WaitForChild("UITheme"))
local spawnPoint = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
if not spawnPoint then
    warn("[Town] Add a SpawnLocation to use the Studio test stations")
    return
end

local stations = Instance.new("Folder")
stations.Name = "StudioWalletTests"
stations.Parent = workspace
local cooldown = {}
Players.PlayerRemoving:Connect(function(player) cooldown[player] = nil end)

local function station(name, x, colour, amount, operation, sign)
    local part = Instance.new("Part")
    part.Name = name
    part.Anchored = true
    part.Size = Vector3.new(4, 3, 2)
    part.Material = Enum.Material.SmoothPlastic
    part.Color = colour
    part.CFrame = spawnPoint.CFrame * CFrame.new(x, 1.5 - spawnPoint.Size.Y / 2, -9)
    part.Parent = stations

    local face = Instance.new("SurfaceGui")
    face.Name = "Sign"
    face.Face = Enum.NormalId.Back
    face.CanvasSize = Vector2.new(400, 300)
    face.Parent = part
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Font = Theme.Strong
    text.TextSize = 72
    text.TextColor3 = x < 0 and Theme.Colours.Paper or Theme.Colours.Navy
    text.Text = sign .. Theme.Money(amount)
    text.Parent = face

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = "TestBalance"
    prompt.ActionText = sign .. Theme.Money(amount)
    prompt.ObjectText = "Studio test"
    prompt.MaxActivationDistance = 6
    prompt.HoldDuration = 0.25
    prompt.RequiresLineOfSight = false
    prompt.Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally
    prompt.KeyboardKeyCode = Enum.KeyCode.E
    prompt.Parent = part

    prompt.Triggered:Connect(function(player)
        if player.Parent ~= Players or not prompt.Enabled or not part:IsDescendantOf(workspace) then return end
        local now = os.clock()
        if now < (cooldown[player] or 0) then return end
        cooldown[player] = now + 1
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or humanoid.Health <= 0 then return end
        if (root.Position - part.Position).Magnitude > prompt.MaxActivationDistance + 0.5 then return end
        local success, result = operation(player, amount)
        if success then
            print("[Town] Test balance", player.UserId, result)
        else
            warn("[Town] Test rejected", result)
        end
    end)
end

station("Credit", -6, Theme.Colours.Money, Config.TestCredit, Data.Credit, "+")
station("Debit", 6, Theme.Colours.Primary, Config.TestDebit, Data.TryDebit, "−")
