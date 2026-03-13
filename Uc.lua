-- ==========================================
-- الخدمات الأساسية
-- ==========================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- 1. إنشاء الواجهة الأساسية (ScreenGui)
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ProPlayerGUI_V3"
screenGui.ResetOnSpawn = false 
screenGui.IgnoreGuiInset = true -- مهم جداً لضبط دقة الماوس والـ ESP مع الشاشة
screenGui.Parent = playerGui

local espContainer = Instance.new("Folder")
espContainer.Name = "ESP_Elements"
espContainer.Parent = screenGui

-- ==========================================
-- 2. إطار القائمة الرئيسية (Main Frame)
-- ==========================================
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 260, 0, 365) -- زيادة الطول للزر الجديد
mainFrame.Position = UDim2.new(0.05, 0, 0.35, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 12)
frameCorner.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ لوحة التحكم VIP"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 18
titleLabel.Parent = mainFrame

-- دالة إنشاء الأزرار
local function createButton(name, text, yPos, color)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0, 220, 0, 45)
    btn.Position = UDim2.new(0.5, -110, 0, yPos)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 15
    btn.AutoButtonColor = false
    btn.Parent = mainFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    return btn
end

-- الأزرار
local speedButton = createButton("SpeedBtn", "تفعيل السرعة (2x)", 50, Color3.fromRGB(0, 170, 255))
local tpModeButton = createButton("TpModeBtn", "إظهار زر الانتقال", 105, Color3.fromRGB(40, 40, 50))
local espButton = createButton("ESPBtn", "تفعيل ESP والخطوط", 160, Color3.fromRGB(40, 40, 50))
local aimbotButton = createButton("AimbotBtn", "تفعيل Aimbot", 215, Color3.fromRGB(40, 40, 50))
local fovButton = createButton("FovBtn", "إظهار دائرة التصويب FOV", 270, Color3.fromRGB(40, 40, 50))

local hintLabel = Instance.new("TextLabel")
hintLabel.Size = UDim2.new(1, 0, 0, 30)
hintLabel.Position = UDim2.new(0, 0, 1, -35)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "Aimbot = اضغط باستمرار كليك يمين"
hintLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
hintLabel.Font = Enum.Font.Gotham
hintLabel.TextSize = 12
hintLabel.Parent = mainFrame

-- زر الانتقال
local executeTpButton = Instance.new("TextButton")
executeTpButton.Size = UDim2.new(0, 200, 0, 55)
executeTpButton.Position = UDim2.new(0.5, -100, 0.5, -27)
executeTpButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
executeTpButton.Text = "🎯 انتقال خلف الأقرب!"
executeTpButton.TextColor3 = Color3.fromRGB(255, 255, 255)
executeTpButton.Font = Enum.Font.GothamBold
executeTpButton.TextSize = 18
executeTpButton.Visible = false
executeTpButton.Active = true
executeTpButton.Parent = screenGui

local executeTpCorner = Instance.new("UICorner")
executeTpCorner.CornerRadius = UDim.new(0, 27)
executeTpCorner.Parent = executeTpButton

-- ==========================================
-- 3. دائرة الـ FOV (تتبع الماوس)
-- ==========================================
local aimbotFOV = 150 -- حجم دائرة التصويب

local fovCircle = Instance.new("Frame")
fovCircle.Size = UDim2.new(0, aimbotFOV * 2, 0, aimbotFOV * 2)
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = screenGui

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0) -- يجعله دائرة مثالية
fovCorner.Parent = fovCircle

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(255, 255, 255)
fovStroke.Thickness = 1.5
fovStroke.Parent = fovCircle

-- تحديث مكان الدائرة باستمرار
RunService.RenderStepped:Connect(function()
    local mousePos = UserInputService:GetMouseLocation()
    fovCircle.Position = UDim2.new(0, mousePos.X, 0, mousePos.Y)
end)

-- ==========================================
-- 4. نظام السحب للأزرار
-- ==========================================
local function makeDraggable(guiObject)
    local dragging, dragInput, dragStart, startPos
    guiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = guiObject.Position
        end
    end)
    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            guiObject.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

makeDraggable(mainFrame)
makeDraggable(executeTpButton)

-- ==========================================
-- 5. المتغيرات والدوال المساعدة
-- ==========================================
local isSpeedBoosted = false
local isTpModeActive = false
local isESPActive = false
local isAimbotActive = false
local isAimingRightClick = false

local function tweenColor(guiObject, color)
    TweenService:Create(guiObject, TweenInfo.new(0.3), {BackgroundColor3 = color}):Play()
end

-- ==========================================
-- 6. أزرار التحكم
-- ==========================================
speedButton.MouseButton1Click:Connect(function()
    isSpeedBoosted = not isSpeedBoosted
    local char = player.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = isSpeedBoosted and 32 or 16
        speedButton.Text = isSpeedBoosted and "إلغاء السرعة (1x)" or "تفعيل السرعة (2x)"
        tweenColor(speedButton, isSpeedBoosted and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(0, 170, 255))
    end
end)

tpModeButton.MouseButton1Click:Connect(function()
    isTpModeActive = not isTpModeActive
    executeTpButton.Visible = isTpModeActive
    tpModeButton.Text = isTpModeActive and "إخفاء زر الانتقال" or "إظهار زر الانتقال"
    tweenColor(tpModeButton, isTpModeActive and Color3.fromRGB(80, 200, 80) or Color3.fromRGB(40, 40, 50))
end)

espButton.MouseButton1Click:Connect(function()
    isESPActive = not isESPActive
    espButton.Text = isESPActive and "تعطيل ESP" or "تفعيل ESP والخطوط"
    tweenColor(espButton, isESPActive and Color3.fromRGB(150, 50, 200) or Color3.fromRGB(40, 40, 50))
    if not isESPActive then espContainer:ClearAllChildren() end
end)

aimbotButton.MouseButton1Click:Connect(function()
    isAimbotActive = not isAimbotActive
    aimbotButton.Text = isAimbotActive and "تعطيل Aimbot" or "تفعيل Aimbot"
    tweenColor(aimbotButton, isAimbotActive and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(40, 40, 50))
end)

fovButton.MouseButton1Click:Connect(function()
    fovCircle.Visible = not fovCircle.Visible
    fovButton.Text = fovCircle.Visible and "إخفاء دائرة التصويب" or "إظهار دائرة التصويب FOV"
    tweenColor(fovButton, fovCircle.Visible and Color3.fromRGB(80, 200, 80) or Color3.fromRGB(40, 40, 50))
end)

executeTpButton.MouseButton1Click:Connect(function()
    local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    
    local nearest, dist = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local d = (myRoot.Position - p.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then dist, nearest = d, p end
            end
        end
    end

    if nearest then
        local targetRoot = nearest.Character.HumanoidRootPart
        myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
    end
end)

-- ==========================================
-- 7. دقة الـ ESP والمربع (تم الإصلاح الجذري)
-- ==========================================
local espObjects = {}

RunService.RenderStepped:Connect(function()
    if not isESPActive then return end

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player then
            if not espObjects[p] then
                espObjects[p] = {
                    Box = Instance.new("Frame"),
                    HealthBG = Instance.new("Frame"),
                    HealthBar = Instance.new("Frame"),
                    Tracer = Instance.new("Frame")
                }
                
                espObjects[p].Box.BackgroundTransparency = 1
                espObjects[p].Box.BorderColor3 = Color3.fromRGB(255, 50, 50)
                espObjects[p].Box.BorderSizePixel = 2
                espObjects[p].Box.Parent = espContainer

                espObjects[p].HealthBG.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                espObjects[p].HealthBG.BorderSizePixel = 0
                espObjects[p].HealthBG.Parent = espContainer

                espObjects[p].HealthBar.BackgroundColor3 = Color3.fromRGB(50, 255, 50)
                espObjects[p].HealthBar.BorderSizePixel = 0
                espObjects[p].HealthBar.Parent = espObjects[p].HealthBG
                
                espObjects[p].Tracer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                espObjects[p].Tracer.BorderSizePixel = 0
                espObjects[p].Tracer.AnchorPoint = Vector2.new(0.5, 0.5)
                espObjects[p].Tracer.Parent = espContainer
            end

            local objs = espObjects[p]
            local char = p.Character
            local isValid = false

            if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Head") and char.Humanoid.Health > 0 then
                -- حساب أعلى نقطة (فوق الرأس) وأسفل نقطة (تحت القدم)
                local top3D = char.Head.Position + Vector3.new(0, 1, 0)
                local bottom3D = char.HumanoidRootPart.Position - Vector3.new(0, 3.2, 0)
                
                local top2D, onScreen1 = camera:WorldToViewportPoint(top3D)
                local bottom2D, onScreen2 = camera:WorldToViewportPoint(bottom3D)

                if onScreen1 or onScreen2 then
                    isValid = true
                    
                    -- حساب الطول والعرض بدقة عالية
                    local height = math.abs(bottom2D.Y - top2D.Y)
                    local width = height / 2 -- التناسب الطبيعي للشخصية

                    objs.Box.Size = UDim2.new(0, width, 0, height)
                    objs.Box.Position = UDim2.new(0, top2D.X - width/2, 0, top2D.Y)

                    local healthPct = char.Humanoid.Health / char.Humanoid.MaxHealth
                    objs.HealthBG.Size = UDim2.new(0, 4, 0, height)
                    objs.HealthBG.Position = UDim2.new(0, (top2D.X - width/2) - 8, 0, top2D.Y)
                    
                    objs.HealthBar.Size = UDim2.new(1, 0, healthPct, 0)
                    objs.HealthBar.Position = UDim2.new(0, 0, 1 - healthPct, 0)
                    objs.HealthBar.BackgroundColor3 = Color3.fromRGB(255 - (healthPct*255), healthPct*255, 50)

                    local startPos = Vector2.new(camera.ViewportSize.X / 2, 0)
                    local endPos = Vector2.new(top2D.X, top2D.Y)
                    local distance = (endPos - startPos).Magnitude

                    objs.Tracer.Size = UDim2.new(0, distance, 0, 1.5)
                    objs.Tracer.Position = UDim2.new(0, (startPos.X + endPos.X)/2, 0, (startPos.Y + endPos.Y)/2)
                    objs.Tracer.Rotation = math.deg(math.atan2(endPos.Y - startPos.Y, endPos.X - startPos.X))
                end
            end

            objs.Box.Visible = isValid
            objs.HealthBG.Visible = isValid
            objs.Tracer.Visible = isValid
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    if espObjects[p] then
        for _, v in pairs(espObjects[p]) do v:Destroy() end
        espObjects[p] = nil
    end
end)

-- ==========================================
-- 8. منطق الـ Aimbot الخارق (التثبيت الحديدي)
-- ==========================================
-- تتبع الضغط على الزر الأيمن بدقة
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        isAimingRightClick = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        isAimingRightClick = false
    end
end)

-- العثور على اللاعب داخل دائرة הـ FOV فقط
local function getClosestPlayerInFOV()
    local closestPlayer = nil
    local shortestDist = aimbotFOV -- اللاعب يجب أن يكون داخل الـ FOV كحد أقصى
    local mousePos = UserInputService:GetMouseLocation()

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
            local hum = p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then
                local pos, onScreen = camera:WorldToViewportPoint(p.Character.Head.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                    if dist <= shortestDist then
                        shortestDist = dist
                        closestPlayer = p
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- التثبيت الخارق: استخدام BindToRenderStep لكسر كاميرا اللعبة الأساسية
RunService:BindToRenderStep("SuperAimbotLock", Enum.RenderPriority.Camera.Value + 1, function()
    if isAimbotActive and isAimingRightClick then
        local target = getClosestPlayerInFOV()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            -- توجيه الكاميرا إجبارياً وبقوة نحو الهدف
            camera.CFrame = CFrame.lookAt(camera.CFrame.Position, target.Character.Head.Position)
        end
    end
end)
