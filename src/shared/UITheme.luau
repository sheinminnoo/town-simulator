-- ReplicatedStorage > UITheme  |  ModuleScript
local rgb = Color3.fromRGB
local Theme = {
    Colours = table.freeze({
        Paper = rgb(255, 255, 255),
        Navy = rgb(25, 39, 67),
        Muted = rgb(73, 90, 116),
        Money = rgb(12, 126, 82),
        Mint = rgb(221, 247, 231),
        Primary = rgb(255, 155, 60),
        Warning = rgb(187, 49, 61),
        Shadow = rgb(21, 39, 67),
        Peach = rgb(255, 237, 216),
    }),
    Font = Enum.Font.GothamBold,
    Strong = Enum.Font.GothamBlack,
    Gap = 8,
    Margin = 12,
    Radius = 16,
    ButtonHeight = 48,
    Motion = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Fade = TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
}

function Theme.Round(object, radius)
    local round = Instance.new("UICorner")
    round.CornerRadius = UDim.new(0, radius or Theme.Radius)
    round.Parent = object
    return round
end

function Theme.Text(parent, name, text, size, colour)
    local item = Instance.new("TextLabel")
    item.Name = name
    item.Size = UDim2.fromScale(1, 1)
    item.BackgroundTransparency = 1
    item.Text = text
    item.TextColor3 = colour or Theme.Colours.Navy
    item.Font = Theme.Font
    item.TextScaled = true
    item.ZIndex = parent.ZIndex + 1
    local limit = Instance.new("UITextSizeConstraint")
    limit.MinTextSize = 10
    limit.MaxTextSize = size
    limit.Parent = item
    item.Parent = parent
    return item
end

-- Shared style for future menu buttons. Native prompts use Roblox touch handling.
function Theme.Button(parent, name, title)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Text = title
    button.Font = Theme.Font
    button.TextSize = 18
    button.TextColor3 = Theme.Colours.Navy
    button.BackgroundColor3 = Theme.Colours.Primary
    button.Size = UDim2.new(1, 0, 0, Theme.ButtonHeight)
    button.BorderSizePixel = 0
    Theme.Round(button)
    button.Parent = parent
    return button
end

function Theme.Money(value)
    local digits = tostring(value)
    local first = (#digits - 1) % 3 + 1
    local groups = {digits:sub(1, first)}
    for start = first + 1, #digits, 3 do
        table.insert(groups, digits:sub(start, start + 2))
    end
    return "B$" .. table.concat(groups, ",")
end

-- Sunrise shopping panel. Shared by the shop, bag, receipt and checkout.
Theme.Market = table.freeze({
    Ink=rgb(28,42,73), Slate=rgb(77,94,127), Mist=rgb(241,245,251),
    Line=rgb(216,226,240), Rose=rgb(255,233,230), Blue=rgb(223,242,255),
    Accent=rgb(255,171,68), Lemon=rgb(255,242,199), Lilac=rgb(238,232,255),
    Lift=TweenInfo.new(0.19,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),
    Snap=TweenInfo.new(0.11,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
    Bounce=TweenInfo.new(0.26,Enum.EasingStyle.Back,Enum.EasingDirection.Out),
})

return table.freeze(Theme)