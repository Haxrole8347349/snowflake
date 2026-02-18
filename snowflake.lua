-- Snowflake Detector & Tween Script (Multi-Name Search)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local collecting = false

local TWEEN_SPEED = 8
local DETECT_RADIUS = 500
local CHECK_INTERVAL = 0.5

-- All possible names it might be called
local SNOWFLAKE_NAMES = {
    "Snowflake",
    "Snow_Flake",
    "SnowFlake",
    "snowflake",
    "Snow Flake",
    "Snowflake_Token",
    "SnowflakeToken",
}

local function getCharacterRoot()
    local char = player.Character or player.CharacterAdded:Wait()
    return char:WaitForChild("HumanoidRootPart")
end

local function isSnowflake(obj)
    if not obj:IsA("BasePart") then return false end
    for _, name in ipairs(SNOWFLAKE_NAMES) do
        if obj.Name == name then return true end
    end
    return false
end

local function findNearestSnowflake()
    local hrp = getCharacterRoot()
    if not hrp then return nil end

    local nearest = nil
    local nearestDist = DETECT_RADIUS

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if isSnowflake(obj) then
            local dist = (hrp.Position - obj.Position).Magnitude
            if dist < nearestDist then
                nearestDist = dist
                nearest = obj
            end
        end
    end

    return nearest, nearestDist
end

local function tweenToSnowflake(target)
    local hrp = getCharacterRoot()
    if not hrp or not target or not target.Parent then return end

    local distance = (hrp.Position - target.Position).Magnitude
    local duration = distance / TWEEN_SPEED

    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    local tween = TweenService:Create(hrp, tweenInfo, {
        CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
    })

    tween:Play()
    print(string.format("❄️ Tweening to '%s' | %.1f studs | %.1fs", target.Name, distance, duration))
    tween.Completed:Wait()
end

-- Debug: print ALL object names nearby so you can find the real name
local function debugPrintNearby()
    local hrp = getCharacterRoot()
    if not hrp then return end
    local found = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local dist = (hrp.Position - obj.Position).Magnitude
            if dist < 100 and string.find(obj.Name:lower(), "snow") then
                if not found[obj.Name] then
                    found[obj.Name] = true
                    print("🔍 Nearby snow object: '" .. obj.Name .. "'")
                end
            end
        end
    end
end

task.spawn(function()
    print("❄️ Snowflake Detector started!")
    task.wait(3)
    debugPrintNearby() -- prints any nearby "snow" objects on startup to output

    while task.wait(CHECK_INTERVAL) do
        if collecting then continue end

        local snowflake, dist = findNearestSnowflake()

        if snowflake then
            collecting = true
            tweenToSnowflake(snowflake)
            task.wait(1)
            collecting = false
        end
    end
end)
