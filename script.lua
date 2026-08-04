-- Khởi tạo thư viện Fluent UI
local success, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)

if not success or not Fluent then
    Fluent = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/main/main.lua"))()
end

local Window = Fluent:CreateWindow({
    Title = "⚡ AT Menu (Fix Lag, ESP, Fly & Fixed Aim)",
    SubTitle = "Tối ưu Blox Fruits Mobile",
    TabWidth = 150,
    Size = UDim2.fromOffset(500, 380),
    Acrylic = false,
    Theme = "Dark"
})

-- Tạo các Tab riêng biệt
local Tabs = {
    FixLag = Window:AddTab({ Title = "Fix Lag", Icon = "zap" }),
    ESP = Window:AddTab({ Title = "ESP Name", Icon = "eye" }),
    Move = Window:AddTab({ Title = "Movement", Icon = "move" }),
    Aim = Window:AddTab({ Title = "AimBot", Icon = "target" })
}

-- ==========================================
-- NÚT NỔI CHỮ "AT" (BẬT/TẮT MENU)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
local ToggleButton = Instance.new("TextButton")
local UICorner = Instance.new("UICorner")

ScreenGui.Name = "AT_CleanMenuGui"
ScreenGui.Parent = game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

ToggleButton.Name = "AT_LogoButton"
ToggleButton.Parent = ScreenGui
ToggleButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ToggleButton.Position = UDim2.new(0.02, 0, 0.2, 0)
ToggleButton.Size = UDim2.new(0, 50, 0, 50)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "AT"
ToggleButton.TextColor3 = Color3.fromRGB(0, 255, 255)
ToggleButton.TextSize = 20
ToggleButton.Active = true
ToggleButton.Draggable = true

UICorner.CornerRadius = UDim.new(1, 0)
UICorner.Parent = ToggleButton

ToggleButton.MouseButton1Click:Connect(function()
    if Window then Window:Minimize() end
end)

-- ==========================================
-- PHẦN 1: TAB FIX LAG
-- ==========================================
Tabs.FixLag:AddButton({
    Title = "🔥 Bật Fix Lag (Giữ Nước)",
    Callback = function()
        game.Lighting.GlobalShadows = false
        for _, v in pairs(game.Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("BlurEffect") then v:Destroy() end
        end
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and not (v.Name:lower():find("water") or v.Material == Enum.Material.Water) then
                v.Material = Enum.Material.SmoothPlastic
                v.Reflectance = 0
                if v.CanCollide == false and v.Transparency >= 0.9 then v:Destroy() end
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v:Destroy()
            end
        end
        Fluent:Notify({ Title = "Thành công", Content = "Đã tối ưu và giữ nước!", Duration = 2 })
    end
})

-- ==========================================
-- PHẦN 2: TAB ESP NAME
-- ==========================================
local E, C = false, nil
Tabs.ESP:AddToggle("ESPT", { Title = "Bật Tên Xuyên Tường", Default = false }):OnChanged(function(v)
    E = v
    if E then
        C = game:GetService("RunService").RenderStepped:Connect(function()
            local lp = game.Players.LocalPlayer
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= lp and p.Character and p.Character:FindFirstChild("Head") then
                    local h = p.Character.Head
                    local b = h:FindFirstChild("AT_Tag") or Instance.new("BillboardGui", h)
                    b.Name, b.Size, b.AlwaysOnTop, b.StudsOffset = "AT_Tag", UDim2.new(0, 200, 0, 30), true, Vector3.new(0, 2, 0)
                    local t = b:FindFirstChild("Txt") or Instance.new("TextLabel", b)
                    t.Name, t.Size, t.BackgroundTransparency, t.TextColor3, t.TextStrokeTransparency = "Txt", UDim2.new(1, 0, 1, 0), 1, Color3.fromRGB(0, 255, 255), 0
                    t.Font, t.TextSize = Enum.Font.SourceSansBold, 14
                    local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    local dist = myRoot and math.floor((myRoot.Position - h.Position).Magnitude) or 0
                    t.Text = p.Name .. " [" .. dist .. "m]"
                end
            end
        end)
    else
        if C then C:Disconnect() end
        for _, p in pairs(game.Players:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("Head") and p.Character.Head:FindFirstChild("AT_Tag") then
                p.Character.Head.AT_Tag:Destroy()
            end
        end
    end
end)

-- ==========================================
-- PHẦN 3: TAB MOVEMENT (FLY V3 & NOCLIP)
-- ==========================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local noclipEnabled = false
local noclipConnection = nil

Tabs.Move:AddToggle("NoclipToggle", { Title = "Bật Xuyên Tường (Noclip)", Default = false }):OnChanged(function(Value)
    noclipEnabled = Value
    if noclipEnabled then
        noclipConnection = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
        Fluent:Notify({ Title = "Noclip", Content = "Đã BẬT xuyên tường!", Duration = 2 })
    else
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        Fluent:Notify({ Title = "Noclip", Content = "Đã TẮT xuyên tường.", Duration = 2 })
    end
end)

local flying = false
local flySpeed = 50
local flyConnection = nil
local flyToggleObj = nil
local bv, bg

local function getMobileMoveVector()
    local playerModule = LocalPlayer:FindFirstChild("PlayerScripts") and LocalPlayer.PlayerScripts:FindFirstChild("PlayerModule")
    if playerModule then
        local controls = require(playerModule):GetControls()
        if controls then
            return controls:GetMoveVector()
        end
    end
    return Vector3.zero
end

local function stopFly()
    flying = false
    if flyConnection then 
        flyConnection:Disconnect() 
        flyConnection = nil 
    end
    
    if bv then bv:Destroy() bv = nil end
    if bg then bg:Destroy() bg = nil end

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then 
            hum.PlatformStand = false 
        end
    end
end

local function startFly()
    stopFly()
    
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    flying = true
    hum.PlatformStand = true

    bg = Instance.new("BodyGyro")
    bg.Name = "FlyV3_Gyro"
    bg.Parent = root
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.P = 9e4
    bg.CFrame = root.CFrame

    bv = Instance.new("BodyVelocity")
    bv.Name = "FlyV3_Velocity"
    bv.Parent = root
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Velocity = Vector3.zero

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not char or not root or not bv.Parent or not bg.Parent then 
            stopFly()
            return 
        end
        
        local cam = workspace.CurrentCamera
        bg.CFrame = cam.CFrame
        
        local moveVec = getMobileMoveVector()
        if moveVec.Magnitude == 0 and hum.MoveDirection.Magnitude > 0 then
            moveVec = hum.MoveDirection
        end

        if moveVec.Magnitude > 0 then
            local camCF = cam.CFrame
            local direction = (camCF.LookVector * (-moveVec.Z)) + (camCF.RightVector * moveVec.X)
            bv.Velocity = direction.Unit * flySpeed
        else
            bv.Velocity = Vector3.zero
        end
    end)
end

LocalPlayer.CharacterAdded:Connect(function()
    stopFly()
    if flyToggleObj then pcall(function() flyToggleObj:SetValue(false) end) end
end)

flyToggleObj = Tabs.Move:AddToggle("FlyToggle", { Title = "Bật / Tắt Fly V3", Default = false })
flyToggleObj:OnChanged(function(Value)
    if Value then
        startFly()
        Fluent:Notify({ Title = "Fly V3", Content = "Đã BẬT Fly!", Duration = 2 })
    else
        stopFly()
        Fluent:Notify({ Title = "Fly V3", Content = "Đã TẮT Fly!", Duration = 2 })
    end
end)

Tabs.Move:AddSlider("FlySpeedSlider", {
    Title = "Tốc Độ Bay (V3)",
    Default = 50,
    Min = 10,
    Max = 300,
    Rounding = 0,
    Callback = function(Value)
        flySpeed = tonumber(Value) or 50
    end
})

-- ==========================================
-- PHẦN 4: TAB AIMBOT (ÉP CỨNG VỊ TRÍ BỤNG / THÂN DƯỚI)
-- ==========================================
local aimbotEnabled = false
local aimbotConnection = nil
local lockedTargetPart = nil
local aimPartOption = "Head"

-- Tính toán lại độ cao chính xác
local function getTargetPosition(char)
    if not char then return nil end
    
    if aimPartOption == "Head" then
        local head = char:FindFirstChild("Head")
        return head and head.Position
    else
        -- Lấy vị trí trung tâm cơ thể và ép hạ thấp hẳn chiều cao Y xuống 1.8 studs (Chính giữa bụng)
        local rootPart = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("LowerTorso")
        if rootPart then
            return rootPart.Position - Vector3.new(0, 1.8, 0)
        end
    end
    return nil
end

local function getPlayerClosestToCrosshair()
    local cam = workspace.CurrentCamera
    local centerScreen = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    
    local closestPart = nil
    local shortestDistanceToCenter = math.huge
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local targetPos = getTargetPosition(player.Character)
            if targetPos then
                local screenPos, onScreen = cam:WorldToViewportPoint(targetPos)
                if onScreen then
                    local screenPoint = Vector2.new(screenPos.X, screenPos.Y)
                    local distanceToCenter = (screenPoint - centerScreen).Magnitude
                    
                    if distanceToCenter < shortestDistanceToCenter then
                        shortestDistanceToCenter = distanceToCenter
                        closestPart = player.Character:FindFirstChild("HumanoidRootPart")
                    end
                end
            end
        end
    end
    
    return closestPart
end

local function stopAimBot()
    aimbotEnabled = false
    lockedTargetPart = nil
    if aimbotConnection then
        aimbotConnection:Disconnect()
        aimbotConnection = nil
    end
end

Tabs.Aim:AddToggle("AimBotToggle", { Title = "Khóa Aim (Người Ở Tâm Màn Hình)", Default = false }):OnChanged(function(Value)
    if Value then
        lockedTargetPart = getPlayerClosestToCrosshair()
        
        if lockedTargetPart and lockedTargetPart.Parent then
            aimbotEnabled = true
            
            aimbotConnection = RunService.RenderStepped:Connect(function()
                if aimbotEnabled and lockedTargetPart and lockedTargetPart.Parent and lockedTargetPart.Parent:FindFirstChild("Humanoid") and lockedTargetPart.Parent.Humanoid.Health > 0 then
                    local cam = workspace.CurrentCamera
                    local camPos = cam.CFrame.Position
                    
                    local targetPos = getTargetPosition(lockedTargetPart.Parent)
                    if targetPos then
                        cam.CFrame = CFrame.lookAt(camPos, targetPos)
                    end
                else
                    stopAimBot()
                end
            end)
            Fluent:Notify({ Title = "AimBot", Content = "Đã khóa vào: " .. lockedTargetPart.Parent.Name, Duration = 2 })
        else
            stopAimBot()
            Fluent:Notify({ Title = "AimBot", Content = "Không tìm thấy ai ở gần tâm màn hình!", Duration = 2 })
        end
    else
        stopAimBot()
        Fluent:Notify({ Title = "AimBot", Content = "Đã TẮT & Hủy khóa!", Duration = 2 })
    end
end)

Tabs.Aim:AddDropdown("AimPartDropdown", {
    Title = "Vị Trí Aim",
    Values = {"Head", "Thân (Chính Giữa Bụng)"},
    Default = "Head",
    Callback = function(Value)
        if Value == "Thân (Chính Giữa Bụng)" then
            aimPartOption = "Torso"
        else
            aimPartOption = "Head"
        end
    end
})

Window:SelectTab(1)
