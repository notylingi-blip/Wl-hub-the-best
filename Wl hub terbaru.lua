-- [[ WL HUB V20: STEALTH & ALL-IN-ONE EDITION ]] --
-- Bypass Anti-Cheat & Stealth Initialization
local mt = getrawmetatable(game)
local old = mt.__index
setreadonly(mt, false)
mt.__index = newcclosure(function(t, k)
    if not checkcaller() and t:IsA("Humanoid") and (k == "WalkSpeed" or k == "JumpPower") then
        return k == "WalkSpeed" and 16 or 50
    end
    return old(t, k)
end)
setreadonly(mt, true)

local player = game.Players.LocalPlayer
local camera = workspace.CurrentCamera
local char = player.Character or player.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")

-- GLOBAL SETTINGS
_G.GrabRadius = 50
_G.AutoGrab = false
_G.Aimlock = false
_G.AutoHit = false
_G.AntiRagdoll = false
_G.ESP = false

-- [[ MAIN UI DESIGN (ELITE GLASS) ]] --
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 400, 0, 320)
Main.Position = UDim2.new(0.5, -200, 0.5, -160)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
Main.Active = true; Main.Draggable = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local Border = Instance.new("UIStroke", Main)
Border.Thickness = 2; Border.Color = Color3.fromRGB(255, 0, 127)

-- Header
local Title = Instance.new("TextLabel", Main)
Title.Text = "WL HUB V20 - STEALTH"; Title.Size = UDim2.new(1, 0, 0, 50)
Title.TextColor3 = Color3.fromRGB(255, 255, 255); Title.Font = Enum.Font.GothamBold; Title.TextSize = 18

-- Scroll Container
local Scroll = Instance.new("ScrollingFrame", Main)
Scroll.Size = UDim2.new(1, -20, 1, -70); Scroll.Position = UDim2.new(0, 10, 0, 60)
Scroll.BackgroundTransparency = 1; Scroll.CanvasSize = UDim2.new(0, 0, 2.5, 0)
local Layout = Instance.new("UIListLayout", Scroll); Layout.Padding = UDim.new(0, 10)

-- RADIUS VISUAL (RED RING)
local RadiusPart = Instance.new("Part", workspace)
RadiusPart.Shape = Enum.PartType.Cylinder; RadiusPart.Material = Enum.Material.ForceField
RadiusPart.Color = Color3.fromRGB(255, 0, 0); RadiusPart.CanCollide = false
RadiusPart.Anchored = true; RadiusPart.Transparency = 1

-- [[ COMPONENT FACTORY ]] --
local function NewToggle(name, callback)
    local Btn = Instance.new("TextButton", Scroll)
    Btn.Size = UDim2.new(0.95, 0, 0, 40); Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    Btn.Text = name; Btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    Btn.Font = Enum.Font.GothamSemibold; Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
    local state = false
    Btn.MouseButton1Click:Connect(function()
        state = not state
        Btn.BackgroundColor3 = state and Color3.fromRGB(255, 0, 127) or Color3.fromRGB(30, 30, 40)
        callback(state)
    end)
end

local function NewInput(placeholder, callback)
    local Box = Instance.new("TextBox", Scroll)
    Box.Size = UDim2.new(0.95, 0, 0, 40); Box.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    Box.PlaceholderText = placeholder; Box.Text = ""; Box.TextColor3 = Color3.fromRGB(255, 255, 255)
    Box.Font = Enum.Font.GothamBold; Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 8)
    Box.FocusLost:Connect(function() callback(Box.Text) end)
end

-- [[ INTEGRATING FEATURES ]] --
NewToggle("AUTO GRAB", function(s) _G.AutoGrab = s; RadiusPart.Transparency = s and 0.5 or 1 end)
NewToggle("AIMLOCK TRACK", function(s) _G.Aimlock = s end)
NewToggle("AUTO HIT", function(s) _G.AutoHit = s end)
NewToggle("ANTI RAGDOLL", function(s) _G.AntiRagdoll = s end)
NewToggle("ESP PLAYER", function(s) _G.ESP = s end)
NewInput("SET SPEED", function(t) hum.WalkSpeed = tonumber(t) or 16 end)
NewInput("SET RADIUS", function(t) _G.GrabRadius = tonumber(t) or 50 end)

-- [[ CORE LOOPS (STEALTH) ]] --
game:GetService("RunService").RenderStepped:Connect(function()
    if _G.AutoGrab then
        RadiusPart.CFrame = hrp.CFrame * CFrame.new(0, -3, 0) * CFrame.Angles(0, 0, math.rad(90))
        RadiusPart.Size = Vector3.new(0.2, _G.GrabRadius*2, _G.GrabRadius*2)
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("TouchTransmitter") and (hrp.Position - v.Parent.Position).Magnitude <= _G.GrabRadius then
                pcall(function() firetouchinterest(hrp, v.Parent, 0); firetouchinterest(hrp, v.Parent, 1) end)
            end
        end
    end
    
    if _G.Aimlock or _G.AutoHit then
        local target = nil; local dist = math.huge
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
                local d = (hrp.Position - p.Character.Head.Position).Magnitude
                if d < dist then dist = d; target = p.Character end
            end
        end
        if target then
            if _G.Aimlock then camera.CFrame = CFrame.new(camera.CFrame.Position, target.Head.Position) end
            if _G.AutoHit and dist <= 15 then 
                local tool = char:FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
            end
        end
    end
end)

hum.StateChanged:Connect(function(_, s)
    if _G.AntiRagdoll and (s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.FallingDown) then
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end
end)
