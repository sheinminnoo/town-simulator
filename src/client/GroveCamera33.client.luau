local player = game.Players.LocalPlayer

local origin = game.ReplicatedStorage
    :WaitForChild("GroveShop")
    :WaitForChild("Origin")

local run = game:GetService("RunService")

run:BindToRenderStep(
    "GroveCamera33",
    Enum.RenderPriority.Camera.Value + 1,
    function()

    local cam = workspace.CurrentCamera
    local char = player.Character

    local root = char and
        char:FindFirstChild("HumanoidRootPart")

    local hum = char and
        char:FindFirstChildOfClass("Humanoid")

    if not cam or not root or not hum then
        return
    end

    if hum.SeatPart or hum.Health <= 0 then
        return
    end

    if cam.CameraType ~= Enum.CameraType.Custom
        or cam.CameraSubject ~= hum then
        return
    end

    local f = origin.Value

    local p = f:PointToObjectSpace(root.Position)

    -- Only activate inside the supermarket

    if math.abs(p.X) > 29.5
        or p.Z > 0
        or p.Z < -38
        or p.Y < 0
        or p.Y > 13 then
        return
    end

    local a = f:PointToObjectSpace(
        cam.Focus.Position
    )

    local b = f:PointToObjectSpace(
        cam.CFrame.Position
    )

    local t = 1

    local function cap(x, y, limit)
        if y > limit and y > x then
            t = math.min(
                t,
                math.max(0, (limit-x)/(y-x))
            )
        end
    end

    -- Rear shelves
    cap(-a.Z, -b.Z, 37.5)

    -- Side walls
    cap(a.X, b.X, 28.9)
    cap(-a.X, -b.X, 28.9)

    -- Ceiling
    cap(a.Y, b.Y, 12.8)

    if t < 1 then
        local pos = f:PointToWorldSpace(
            a:Lerp(b, t)
        )

        cam.CFrame =
            CFrame.new(pos) * cam.CFrame.Rotation
    end
end)
