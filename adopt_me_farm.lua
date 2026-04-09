if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local lp = Players.LocalPlayer
if not lp then warn("Player not found") return end
local PlayerGui = lp:WaitForChild("PlayerGui")

local Config = {
    activeAntiAFK = true,
    autoRedeem = true,
    cocoaRiverFarm = false,
    gameBoardFarm = false,
    autoCollect = true,
}

local CODES = {
    "EASTERBUNNY","EASTERBASKET","EASTEREGG","HOPPY","SUGARCANE",
    "2xCOPPERKEY","ADOPTME","NEON","DRAGON","FOSSIL","MYTHIC",
}

local State = {
    active = false,
    running = {},
    ui = {},
    redeemedCodes = {},
}

local function makeFrame(parent, size, pos, color, name)
    local f = Instance.new("Frame")
    f.Name = name or "Frame"
    f.Size = size
    f.Position = pos
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = f
    return f
end

local function makeLabel(parent, text, color, size, order)
    local l = Instance.new("TextLabel")
    l.Text = text
    l.TextColor3 = color or Color3.fromRGB(255,255,255)
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, -20, 0, size or 20)
    l.Font = Enum.Font.GothamBold
    l.TextSize = size or 14
    l.TextXAlignment = Enum.TextXAlignment.Center
    l.LayoutOrder = order or 0
    l.Parent = parent
    return l
end

local function makeButton(parent, text, color, order, cb)
    local b = Instance.new("TextButton")
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.BackgroundColor3 = color
    b.Size = UDim2.new(1, -20, 0, 38)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.BorderSizePixel = 0
    b.LayoutOrder = order
    b.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    b.MouseButton1Click:Connect(function()
        pcall(cb)
    end)
    return b
end

local function collectNearby()
    local char = lp.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, obj in pairs(workspace:GetDescendants()) do
        if not State.active then break end
        local isEgg = obj.Name:lower():find("candy") or obj.Name:lower():find("egg") or obj.Name:lower():find("sweet")
        if isEgg then
            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
            if part then
                local dist = (hrp.Position - part.Position).Magnitude
                if dist < 300 then
                    hrp.CFrame = part.CFrame * CFrame.new(0, 2, 0)
                    task.wait(0.1)
                    local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt") or part:FindFirstChildWhichIsA("ProximityPrompt")
                    if prompt then pcall(function() fireproximityprompt(prompt) end) end
                    task.wait(0.05)
                end
            end
        end
    end
end

local function startCollectLoop()
    if State.running.collect then return end
    State.running.collect = true
    task.spawn(function()
        while State.active and State.running.collect do
            pcall(collectNearby)
            task.wait(1)
        end
        State.running.collect = false
    end)
end

local function startCocoaRiver()
    if State.running.cocoa then return end
    State.running.cocoa = true
    task.spawn(function()
        while State.active and State.running.cocoa and Config.cocoaRiverFarm do
            pcall(function()
                local char = lp.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                for _, item in pairs(workspace:GetDescendants()) do
                    if not (State.active and Config.cocoaRiverFarm) then break end
                    if item.Name:lower():find("candy") or item.Name:lower():find("cocoa") then
                        local part = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart")
                        if part then
                            hrp.CFrame = part.CFrame * CFrame.new(0, 2, 0)
                            task.wait(0.1)
                            local prompt = part:FindFirstChildWhichIsA("ProximityPrompt")
                            if prompt then pcall(function() fireproximityprompt(prompt) end) end
                        end
                    end
                end
            end)
            task.wait(1)
        end
        State.running.cocoa = false
    end)
end

local function startGameBoard()
    if State.running.board then return end
    State.running.board = true
    task.spawn(function()
        while State.active and State.running.board and Config.gameBoardFarm do
            pcall(function()
                local char = lp.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local board = workspace:FindFirstChild("GameOfSweets") or workspace:FindFirstChild("Board") or workspace:FindFirstChild("GameBoard")
                if board then
                    local part = board:IsA("BasePart") and board or board:FindFirstChildWhichIsA("BasePart")
                    if part then
                        hrp.CFrame = part.CFrame * CFrame.new(0, 3, 0)
                        local prompt = part:FindFirstChildWhichIsA("ProximityPrompt")
                        if prompt then pcall(function() fireproximityprompt(prompt) end) end
                    end
                end
            end)
            task.wait(2)
        end
        State.running.board = false
    end)
end

local function startAntiAFK()
    if State.running.afk then return end
    State.running.afk = true
    task.spawn(function()
        while State.active and State.running.afk and Config.activeAntiAFK do
            pcall(function()
                local char = lp.Character
                if char then
                    local h = char:FindFirstChild("Humanoid")
                    if h then h.Jump = true end
                end
            end)
            task.wait(math.random(55, 100))
        end
        State.running.afk = false
    end)
end

local function startRedeem()
    if State.running.redeem then return end
    State.running.redeem = true
    task.spawn(function()
        while State.active and State.running.redeem and Config.autoRedeem do
            pcall(function()
                local kiosk = workspace:FindFirstChild("CodeKiosk") or workspace:FindFirstChild("SafetyHub")
                if kiosk then
                    local remote = ReplicatedStorage:FindFirstChild("RedeemCode") or
                                   ReplicatedStorage:FindFirstChild("CodeRedeemed") or
                                   kiosk:FindFirstChildWhichIsA("RemoteEvent") or
                                   kiosk:FindFirstChildWhichIsA("RemoteFunction")
                    if remote then
                        for _, code in ipairs(CODES) do
                            if not State.redeemedCodes[code] then
                                if remote:IsA("RemoteEvent") then
                                    remote:FireServer(code)
                                else
                                    remote:InvokeServer(code)
                                end
                                State.redeemedCodes[code] = true
                                task.wait(0.5)
                            end
                        end
                    end
                end
            end)
            task.wait(300)
        end
        State.running.redeem = false
    end)
end

local function stopAll()
    for k in pairs(State.running) do State.running[k] = false end
end

local function startAll()
    startAntiAFK()
    startCollectLoop()
    startRedeem()
    if Config.cocoaRiverFarm then startCocoaRiver() end
    if Config.gameBoardFarm then startGameBoard() end
end

local UI = {}

function UI.build()
    local old = PlayerGui:FindFirstChild("AdoptMeUI")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "AdoptMeUI"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = PlayerGui

    local panel = makeFrame(sg, UDim2.new(0, 280, 0, 360), UDim2.new(0.5, -140, 0.5, -180), Color3.fromRGB(18, 18, 24), "Panel")

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80, 80, 120)
    stroke.Thickness = 1.5
    stroke.Parent = panel

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Vertical
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.Padding = UDim.new(0, 8)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = panel

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 12)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = panel

    makeLabel(panel, "Adopt Me Auto-Farm", Color3.fromRGB(255,255,255), 18, 1)
    local statusLbl = makeLabel(panel, "Status: IDLE", Color3.fromRGB(120,220,120), 13, 2)

    local div = Instance.new("Frame")
    div.Size = UDim2.new(1, -20, 0, 1)
    div.BackgroundColor3 = Color3.fromRGB(60,60,80)
    div.BorderSizePixel = 0
    div.LayoutOrder = 3
    div.Parent = panel

    local activateBtn = makeButton(panel, "ACTIVATE", Color3.fromRGB(60,180,80), 4, function()
        State.active = not State.active
        if State.active then
            activateBtn.Text = "DEACTIVATE"
            activateBtn.BackgroundColor3 = Color3.fromRGB(210,50,50)
            statusLbl.Text = "Status: RUNNING"
            startAll()
        else
            activateBtn.Text = "ACTIVATE"
            activateBtn.BackgroundColor3 = Color3.fromRGB(60,180,80)
            statusLbl.Text = "Status: IDLE"
            stopAll()
        end
    end)

    local cocoaBtn = makeButton(panel, "Cocoa River Farm: OFF", Color3.fromRGB(30,100,200), 5, function()
        Config.cocoaRiverFarm = not Config.cocoaRiverFarm
        cocoaBtn.Text = "Cocoa River Farm: " .. (Config.cocoaRiverFarm and "ON" or "OFF")
        cocoaBtn.BackgroundColor3 = Config.cocoaRiverFarm and Color3.fromRGB(30,160,80) or Color3.fromRGB(30,100,200)
        if State.active and Config.cocoaRiverFarm then startCocoaRiver() end
    end)

    local boardBtn = makeButton(panel, "Game Board Farm: OFF", Color3.fromRGB(30,100,200), 6, function()
        Config.gameBoardFarm = not Config.gameBoardFarm
        boardBtn.Text = "Game Board Farm: " .. (Config.gameBoardFarm and "ON" or "OFF")
        boardBtn.BackgroundColor3 = Config.gameBoardFarm and Color3.fromRGB(30,160,80) or Color3.fromRGB(30,100,200)
        if State.active and Config.gameBoardFarm then startGameBoard() end
    end)

    makeButton(panel, "Redeem Codes Now", Color3.fromRGB(210,130,0), 7, function()
        if State.active then
            State.running.redeem = false
            task.wait(0.1)
            startRedeem()
        end
    end)

    makeLabel(panel, "Delta Edition", Color3.fromRGB(80,140,220), 11, 8)

    local dragging, dragStart, startPos
    panel.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = panel.Position
        end
    end)
    panel.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    panel.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    State.ui = {sg=sg, panel=panel, statusLbl=statusLbl, activateBtn=activateBtn}
end

local ok, err = pcall(function()
    UI.build()
    print("Adopt Me Auto-Farm loaded!")
end)
if not ok then warn("Load failed: ", err) end
