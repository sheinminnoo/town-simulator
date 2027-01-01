-- StarterPlayer > StarterPlayerScripts > WalletHUD  |  LocalScript
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Theme = require(game:GetService("ReplicatedStorage"):WaitForChild("UITheme"))
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")
local C = Theme.Colours
local screen = Instance.new("ScreenGui")
screen.Name = "TownHUD"
screen.ResetOnSpawn = false
screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
screen.ClipToDeviceSafeArea = true
screen.DisplayOrder = 2
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function frame(parent, name, colour, size, position, z)
    local item = Instance.new("Frame")
    item.Name = name
    item.BackgroundColor3 = colour
    item.BorderSizePixel = 0
    item.Position = position
    item.Size = size
    item.ZIndex = z
    item.Parent = parent
    return item
end

local dock = frame(screen, "Wallet", C.Paper, UDim2.fromScale(0.46, 0.105),
    UDim2.fromOffset(Theme.Margin, Theme.Margin), 1)
dock.BackgroundTransparency = 1
local bounds = Instance.new("UISizeConstraint")
bounds.MinSize = Vector2.new(168, 58)
bounds.MaxSize = Vector2.new(222, 72)
bounds.Parent = dock

local shadow = frame(dock, "Shadow", C.Shadow, UDim2.fromScale(1, 1),
    UDim2.fromOffset(0, 4), 1)
shadow.BackgroundTransparency = 0.82
Theme.Round(shadow)
local card = frame(dock, "Panel", C.Paper, UDim2.fromScale(1, 1),
    UDim2.fromScale(0, 0), 2)
Theme.Round(card)
local icon = frame(card, "WalletIcon", C.Mint, UDim2.fromScale(0.22, 0.64),
    UDim2.fromScale(0.05, 0.18), 1)
local square = Instance.new("UIAspectRatioConstraint")
square.AspectRatio = 1
square.Parent = icon
Theme.Round(icon, 12)
local purse = frame(icon, "Purse", C.Money, UDim2.fromScale(0.64, 0.49),
    UDim2.fromScale(0.18, 0.27), 1)
Theme.Round(purse, 5)
local clasp = frame(icon, "Clasp", C.Primary, UDim2.fromScale(0.28, 0.23),
    UDim2.fromScale(0.58, 0.40), 2)
Theme.Round(clasp, 4)

local balance = Theme.Text(card, "Balance", "B$ —", 26, C.Money)
balance.Font = Theme.Strong
balance.TextXAlignment = Enum.TextXAlignment.Left
balance.Size = UDim2.fromScale(0.645, 0.49)
balance.Position = UDim2.fromScale(0.31, 0.07)
local status = Theme.Text(card, "Status", "Loading…", 14, C.Muted)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Size = UDim2.fromScale(0.645, 0.29)
status.Position = UDim2.fromScale(0.31, 0.565)

-- Only one change badge exists, including when updates arrive back-to-back.
local badge = frame(dock, "Change", C.Money, UDim2.fromScale(0.73, 0.48),
    UDim2.new(0, 0, 1, Theme.Gap), 3)
Theme.Round(badge, 12)
local changeText = Theme.Text(badge, "Amount", "", 17, C.Paper)
changeText.Size = UDim2.fromScale(0.90, 0.86)
changeText.Position = UDim2.fromScale(0.05, 0.07)
badge.Visible = false
local generation = 0
local motion, fade
local function popup(amount)
    generation = generation + 1
    local current = generation
    if motion then motion:Cancel() end
    if fade then fade:Cancel() end
    badge.BackgroundColor3 = amount > 0 and C.Money or C.Navy
    changeText.Text = (amount > 0 and "+" or "−") .. Theme.Money(math.abs(amount))
    badge.BackgroundTransparency = 0
    changeText.TextTransparency = 0
    badge.Position = UDim2.new(0, 0, 1, Theme.Gap + 9)
    badge.Visible = true
    motion = TweenService:Create(badge, Theme.Motion, {
        Position = UDim2.new(0, 0, 1, Theme.Gap),
    })
    motion:Play()
    task.delay(1.2, function()
        if generation ~= current then return end
        motion = TweenService:Create(badge, Theme.Fade, {BackgroundTransparency = 1})
        fade = TweenService:Create(changeText, Theme.Fade, {TextTransparency = 1})
        motion:Play()
        fade:Play()
        fade.Completed:Wait()
        if generation == current then badge.Visible = false end
    end)
end

local labels = {
    Loading = "Loading…", Preview = "Preview • resets", Ready = "Off duty",
    Pending = "Save pending", Saving = "Saving…", Saved = "Off duty • saved",
    Retrying = "Save paused", Unavailable = "Data unavailable",
}
local previous
local function render()
    local state = player:GetAttribute("ProfileState") or "Loading"
    local value = player:GetAttribute("Money")
    local warning = state == "Retrying" or state == "Unavailable"
    status.TextColor3 = warning and C.Warning or C.Muted
    status.Text = labels[state] or "Loading…"
    if player:GetAttribute("StockTarget") and (state == "Ready" or state == "Saved") then
        local target=player:GetAttribute("StockTarget")
        local job=target=="Cafe" and "Barista" or (target=="Service" and "Service" or "Stocking")
        status.Text = state=="Saved" and (job.." • saved") or job
    end
    if type(value) == "number" and state ~= "Loading" and state ~= "Unavailable" then
        balance.Text = player:GetAttribute("Unlimited1093") and "B$ ∞" or Theme.Money(value)
        if previous ~= nil and previous ~= value then popup(value - previous) end
        previous = value
    else
        balance.Text = "B$ —"
    end
end

player:GetAttributeChangedSignal("StockTarget"):Connect(render)
player:GetAttributeChangedSignal("Money"):Connect(render)
player:GetAttributeChangedSignal("Unlimited1093"):Connect(render)
player:GetAttributeChangedSignal("ProfileState"):Connect(render)
render()
screen.Parent = gui