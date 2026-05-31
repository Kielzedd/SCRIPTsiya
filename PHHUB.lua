local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local Remotes = RS:WaitForChild("Remotes", 5)
local SpinEvent = Remotes and Remotes:FindFirstChild("SpinEventWheel")
local AddSpinEvent = Remotes and Remotes:FindFirstChild("AddSpin")
local ChangeWorldRemote = RS:FindFirstChild("ChangeWorldRemote")
local UpdateCollectEvent, RebirthEvent, UpgradeEvent

pcall(function()
    local Net = RS.Packages.Net
    UpdateCollectEvent = Net["RE/UpdateCollect"]
    RebirthEvent = Net["RE/RequestRebirth"]
    UpgradeEvent = Net["RE/UpgradeBase"]
end)

if CoreGui:FindFirstChild("PHHubUI") then CoreGui:FindFirstChild("PHHubUI"):Destroy() end

local spinning, farmingTickets, autoCollecting, noclipActive, autoRebirth, autoUpgrade = false, false, false, false, false, false
local selectedWheelID = 1
local wheels = {{id=1, name="Money 20K"}, {id=2, name="Money 50K"}, {id=3, name="Scream 10"}, {id=4, name="OG Lucky"}, {id=5, name="Mut. Sleepy"}}

local gui = Instance.new("ScreenGui", CoreGui)
gui.Name = "PHHubUI"; gui.ResetOnSpawn = false

-- LOADING SCREEN
local loadFrame = Instance.new("Frame", gui)
loadFrame.Size = UDim2.new(0, 320, 0, 140)
loadFrame.Position = UDim2.new(0.5, -160, 0.5, -70)
loadFrame.BackgroundColor3 = Color3.fromRGB(11, 14, 22)
Instance.new("UICorner", loadFrame).CornerRadius = UDim.new(0, 12)

local loadStroke = Instance.new("UIStroke", loadFrame)
loadStroke.Color = Color3.fromRGB(0, 180, 255)
loadStroke.Thickness = 1.5

local loadText = Instance.new("TextLabel", loadFrame)
loadText.Size = UDim2.new(1, 0, 0, 40)
loadText.Position = UDim2.new(0, 0, 0, 25)
loadText.BackgroundTransparency = 1
loadText.Text = "PH HUB | INITIALIZING"
loadText.TextColor3 = Color3.fromRGB(255, 255, 255)
loadText.Font = Enum.Font.GothamBlack
loadText.TextSize = 18

local barBackground = Instance.new("Frame", loadFrame)
barBackground.Size = UDim2.new(0.85, 0, 0, 8)
barBackground.Position = UDim2.new(0.075, 0, 0, 75)
barBackground.BackgroundColor3 = Color3.fromRGB(25, 30, 45)
Instance.new("UICorner", barBackground).CornerRadius = UDim.new(0, 4)

local barFill = Instance.new("Frame", barBackground)
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(0, 180, 255)
Instance.new("UICorner", barFill).CornerRadius = UDim.new(0, 4)

local loadStatus = Instance.new("TextLabel", loadFrame)
loadStatus.Size = UDim2.new(1, 0, 0, 20)
loadStatus.Position = UDim2.new(0, 0, 0, 95)
loadStatus.BackgroundTransparency = 1
loadStatus.Text = "Checking assets..."
loadStatus.TextColor3 = Color3.fromRGB(120, 130, 150)
loadStatus.Font = Enum.Font.GothamSemibold
loadStatus.TextSize = 11

-- MAIN UI CANVAS
local canvas = Instance.new("Frame", gui)
canvas.Size = UDim2.new(0, 500, 0, 340)
canvas.Position = UDim2.new(0.5, -250, 0.5, -170)
canvas.BackgroundColor3 = Color3.fromRGB(11, 14, 22)
canvas.Visible = false
Instance.new("UICorner", canvas).CornerRadius = UDim.new(0, 12)

local canvasStroke = Instance.new("UIStroke", canvas)
canvasStroke.Color = Color3.fromRGB(35, 40, 55)
canvasStroke.Thickness = 1.5

local topBar = Instance.new("Frame", canvas)
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(0.7, 0, 1, 0)
title.Position = UDim2.new(0, 15, 0, 0)
title.Text = "⚡ PH HUB"
title.TextColor3 = Color3.fromRGB(0, 180, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 16
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(1, -38, 0, 7)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.BackgroundColor3 = Color3.fromRGB(28, 33, 48)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local floatBtn = Instance.new("TextButton", gui)
floatBtn.Size = UDim2.new(0, 50, 0, 50)
floatBtn.Position = UDim2.new(0, 15, 0, 120)
floatBtn.Text = "PH"
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.BackgroundColor3 = Color3.fromRGB(11, 14, 22)
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.TextSize = 15
floatBtn.Visible = false
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(0, 25)
local floatStroke = Instance.new("UIStroke", floatBtn)
floatStroke.Color = Color3.fromRGB(0, 180, 255)
floatStroke.Thickness = 2

minBtn.MouseButton1Click:Connect(function() canvas.Visible = false; floatBtn.Visible = true end)
floatBtn.MouseButton1Click:Connect(function() floatBtn.Visible = false; canvas.Visible = true end)

local leftPnl = Instance.new("ScrollingFrame", canvas)
leftPnl.Size = UDim2.new(0.48, -10, 1, -65)
leftPnl.Position = UDim2.new(0, 12, 0, 52)
leftPnl.BackgroundTransparency = 1
leftPnl.ScrollBarThickness = 2
leftPnl.ScrollBarImageColor3 = Color3.fromRGB(0, 180, 255)

local rightPnl = Instance.new("ScrollingFrame", canvas)
rightPnl.Size = UDim2.new(0.48, -10, 1, -65)
rightPnl.Position = UDim2.new(0.52, 4, 0, 52)
rightPnl.BackgroundTransparency = 1
rightPnl.ScrollBarThickness = 2
rightPnl.ScrollBarImageColor3 = Color3.fromRGB(0, 180, 255)
rightPnl.CanvasSize = UDim2.new(0, 0, 0, 540)

local layoutL = Instance.new("UIListLayout", leftPnl); layoutL.Padding = UDim.new(0, 8)
local layoutR = Instance.new("UIListLayout", rightPnl); layoutR.Padding = UDim.new(0, 8)

local function makeBtn(txt, pnl, bg, textColor, strokeColor)
    local b = Instance.new("TextButton", pnl)
    b.Size = UDim2.new(1, -6, 0, 34)
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = textColor or Color3.fromRGB(230, 235, 245)
    b.BackgroundColor3 = bg or Color3.fromRGB(20, 24, 35)
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    
    local str = Instance.new("UIStroke", b)
    str.Color = strokeColor or Color3.fromRGB(32, 38, 55)
    str.Thickness = 1
    
    return b
end

-- AUTOMATION PANEL (LEFT)
local statLbl = Instance.new("TextLabel", leftPnl)
statLbl.Size = UDim2.new(1, 0, 0, 18)
statLbl.Text = "Status: Ready"
statLbl.TextColor3 = Color3.fromRGB(150, 160, 180)
statLbl.BackgroundTransparency = 1
statLbl.Font = Enum.Font.GothamSemibold
statLbl.TextSize = 11

local wDropBtn = makeBtn("TARGET: " .. wheels[1].name, leftPnl, Color3.fromRGB(24, 30, 48), Color3.fromRGB(0, 180, 255), Color3.fromRGB(0, 120, 200))
local wScroll = Instance.new("ScrollingFrame", leftPnl)
wScroll.Size = UDim2.new(1, -6, 0, 110)
wScroll.BackgroundTransparency = 0.1
wScroll.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
wScroll.ScrollBarThickness = 2
wScroll.CanvasSize = UDim2.new(0, 0, 0, #wheels * 30)
wScroll.Visible = false
local wLayout = Instance.new("UIListLayout", wScroll); wLayout.Padding = UDim.new(0, 4)
Instance.new("UICorner", wScroll).CornerRadius = UDim.new(0, 6)

wDropBtn.MouseButton1Click:Connect(function() wScroll.Visible = not wScroll.Visible end)

local wBtns = {}
for _, w in ipairs(wheels) do
    local wb = makeBtn(w.name, wScroll, Color3.fromRGB(22, 28, 42), Color3.fromRGB(255, 255, 255), Color3.fromRGB(40, 48, 68))
    wb.Size = UDim2.new(1, -6, 0, 26)
    table.insert(wBtns, {btn = wb, id = w.id})
    wb.MouseButton1Click:Connect(function()
        selectedWheelID = w.id
        wDropBtn.Text = "TARGET: " .. w.name
        wScroll.Visible = false
    end)
end

local farmBtn = makeBtn("FREE SPIN: OFF", leftPnl)
local spinBtn = makeBtn("START SPIN", leftPnl, Color3.fromRGB(0, 110, 220), nil, Color3.fromRGB(0, 150, 255))
local colBtn = makeBtn("AUTO COLLECT: OFF", leftPnl)
local rbBtn = makeBtn("AUTO REBIRTH: OFF", leftPnl)
local upBtn = makeBtn("AUTO UPGRADE: OFF", leftPnl)

-- TELEPORTS PANEL (RIGHT)
local baseLbl = Instance.new("TextLabel", rightPnl)
baseLbl.Size = UDim2.new(1, 0, 0, 18)
baseLbl.Text = "Loc: Unknown"
baseLbl.TextColor3 = Color3.fromRGB(0, 180, 255)
baseLbl.BackgroundTransparency = 1
baseLbl.Font = Enum.Font.GothamSemibold
baseLbl.TextSize = 11

local tpBaseBtn = makeBtn("TP TO MY BASE", rightPnl, Color3.fromRGB(0, 110, 220), nil, Color3.fromRGB(0, 150, 255))
local ncBtn = makeBtn("NOCLIP: OFF", rightPnl, Color3.fromRGB(60, 25, 30), Color3.fromRGB(200, 50, 60))

local divLbl = Instance.new("TextLabel", rightPnl)
divLbl.Size = UDim2.new(1, 0, 0, 18)
divLbl.Text = "MAP TELEPORTS"
divLbl.TextColor3 = Color3.fromRGB(100, 115, 140)
divLbl.BackgroundTransparency = 1
divLbl.Font = Enum.Font.GothamBlack
divLbl.TextSize = 10

-- DRAGGING FUNCTIONALITY
local function drag(f, t)
    local d, s, p
    f.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            d = true; s = i.Position; p = t.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then d = false end end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if d and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local del = i.Position - s
            t.Position = UDim2.new(p.X.Scale, p.X.Offset + del.X, p.Y.Scale, p.Y.Offset + del.Y)
        end
    end)
end
drag(topBar, canvas); drag(floatBtn, floatBtn)

-- BUTTON INTERACTIONS
ncBtn.MouseButton1Click:Connect(function() 
    noclipActive = not noclipActive
    ncBtn.Text = noclipActive and "NOCLIP: ON" or "NOCLIP: OFF"
    ncBtn.BackgroundColor3 = noclipActive and Color3.fromRGB(120, 30, 40) or Color3.fromRGB(60, 25, 30)
end)

farmBtn.MouseButton1Click:Connect(function() 
    farmingTickets = not farmingTickets
    farmBtn.Text = farmingTickets and "FREE SPIN: ON" or "FREE SPIN: OFF"
    farmBtn.TextColor3 = farmingTickets and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(230, 235, 245)
end)

colBtn.MouseButton1Click:Connect(function() 
    autoCollecting = not autoCollecting
    colBtn.Text = autoCollecting and "AUTO COLLECT: ON" or "AUTO COLLECT: OFF"
    colBtn.TextColor3 = autoCollecting and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(230, 235, 245)
end)

rbBtn.MouseButton1Click:Connect(function() 
    autoRebirth = not autoRebirth
    rbBtn.Text = autoRebirth and "AUTO REBIRTH: ON" or "AUTO REBIRTH: OFF"
    rbBtn.TextColor3 = autoRebirth and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(230, 235, 245)
end)

upBtn.MouseButton1Click:Connect(function() 
    autoUpgrade = not autoUpgrade
    upBtn.Text = autoUpgrade and "AUTO UPGRADE: ON" or "AUTO UPGRADE: OFF"
    upBtn.TextColor3 = autoUpgrade and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(230, 235, 245)
end)

spinBtn.MouseButton1Click:Connect(function()
    spinning = not spinning
    spinBtn.Text = spinning and "STOP SPIN" or "START SPIN"
    spinBtn.BackgroundColor3 = spinning and Color3.fromRGB(180, 40, 50) or Color3.fromRGB(0, 110, 220)
    if spinning then
        task.spawn(function()
            local c = 0
            while spinning do
                c = c + 1; statLbl.Text = "Spinning... ("..c..")"
                if SpinEvent then pcall(function() SpinEvent:FireServer(selectedWheelID) end) end
                task.wait(0.55)
            end
            statLbl.Text = "Status: Ready"
        end)
    end
end)

RunService.Stepped:Connect(function()
    if noclipActive and player.Character then
        for _, v in ipairs(player.Character:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end
end)

local function runNet(ev, arg)
    if ev then pcall(function() if ev:IsA("RemoteEvent") then ev:FireServer(arg) else ev:InvokeServer(arg) end end) end
end

task.spawn(function()
    while true do
        if farmingTickets and AddSpinEvent then pcall(function() AddSpinEvent:FireServer() end) end
        if autoRebirth then runNet(RebirthEvent) end
        if autoUpgrade then runNet(UpgradeEvent) end
        task.wait(0.5)
    end
end)

local function getBase()
    local fol = workspace:FindFirstChild("Bases")
    if not fol then return nil end
    for b = 1, 6 do
        local obj = fol:FindFirstChild("Base"..b)
        if obj then
            for _, v in ipairs(obj:GetChildren()) do
                if v:IsA("ValueBase") and (v.Value == player or tostring(v.Value) == player.Name) then return obj end
            end
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("TextLabel") and string.find(string.lower(d.Text), string.lower(player.Name)) then return obj end
            end
        end
    end
    return nil
end

-- COLLECT LOOP
task.spawn(function()
    while true do
        if autoCollecting then
            local mb = getBase()
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if mb and hrp then
                local sl = mb:FindFirstChild("Slots")
                if sl then
                    local orig = hrp.CFrame
                    for s = 1, 60 do
                        if not autoCollecting then break end
                        local so = sl:FindFirstChild("Slot"..s)
                        if so then
                            local cp = so:FindFirstChild("Collect")
                            if cp and cp:IsA("BasePart") then
                                pcall(function() 
                                    hrp.CFrame = cp.CFrame + Vector3.new(0, 2, 0)
                                    task.wait(0.05)
                                    runNet(UpdateCollectEvent, so.Collect) 
                                end)
                            end
                        end
                    end
                    hrp.CFrame = orig
                end
            end
            task.wait(0.5)
        else
            task.wait(1)
        end
    end
end)

-- BASE TELEPORT
tpBaseBtn.MouseButton1Click:Connect(function()
    local mb = getBase()
    local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if mb and hrp then
        local t = mb:FindFirstChild("Spawn") or mb:FindFirstChild("Essentials") or mb:FindFirstChildWhichIsA("BasePart", true)
        if t and (t:IsA("Folder") or t:IsA("Model")) then t = t:FindFirstChildWhichIsA("BasePart", true) or t end
        if t and t:IsA("BasePart") then
            hrp.CFrame = t.CFrame + Vector3.new(0,5,0); hrp.AssemblyLinearVelocity = Vector3.new(0,0,0); baseLbl.Text = "TP to " .. mb.Name
        end
    else
        baseLbl.Text = "Error: Base missing"
    end
end)

-- DYNAMIC HEIGHT SMART TELEPORT SYSTEM (FIXED FOR THICK FLOORS)
local function safeTp(z)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local locs = workspace:FindFirstChild("BrainrotSpawns2") and workspace.BrainrotSpawns2:FindFirstChild("Locations")
    
    if hrp and locs then
        local f = locs:FindFirstChild(z)
        local t = f and (f:FindFirstChild(z .. "FloorBest") or f:FindFirstChildWhichIsA("BasePart", true))
        if t then
            pcall(function() player:RequestStreamAroundAsync(t.Position) end)
            
            -- Kinakalkula natin ang kalahating kapal ng platform para laging sa itaas ang bagsak
            local calculatedHeight = (t.Size.Y / 2) + 5
            
            -- Dahil alam nating napakapal ng Admin Area block, itataas pa natin nang +40 studs para sa ligtas na sky-drop landing
            if z == "Admin" then
                calculatedHeight = calculatedHeight + 40
            end
            
            local targetPos = t.CFrame + Vector3.new(0, calculatedHeight, 0)
            
            -- I-reset ang bagsak at i-teleport
            hrp.AssemblyLinearVelocity = Vector3.new(0,0,0)
            hrp.CFrame = targetPos
            baseLbl.Text = "At " .. z
        else
            baseLbl.Text = "Error: Area error"
        end
    end
end

local tpAreas = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Celestial", "Secret", "OG", "Admin"}
for _, areaName in ipairs(tpAreas) do
    local b = makeBtn("TP TO " .. string.upper(areaName), rightPnl)
    b.MouseButton1Click:Connect(function() safeTp(areaName) end)
end

-- LOADING ANIMATION
task.spawn(function()
    local stages = {
        {percent = 15, status = "Connecting to Game Remotes..."},
        {percent = 40, status = "Injecting PH UI System..."},
        {percent = 65, status = "Indexing Map Components..."},
        {percent = 85, status = "Optimizing Networking..."},
        {percent = 100, status = "Done! Welcome to PH Hub."}
    }
    for _, stage in ipairs(stages) do
        loadStatus.Text = stage.status
        local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local tween = TweenService:Create(barFill, tweenInfo, {Size = UDim2.new(stage.percent / 100, 0, 1, 0)})
        tween:Play()
        task.wait(0.45)
    end
    loadText.TextColor3 = Color3.fromRGB(0, 255, 150)
    task.wait(0.3)
    loadFrame:Destroy()
    canvas.Visible = true
end)
