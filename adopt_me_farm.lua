if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer
if not lp then return end
local PlayerGui = lp:WaitForChild("PlayerGui")

local Config = {
    antiAFK = true,
    autoRedeem = true,
    autoCollect = false,
    cocoaFarm = false,
    boardFarm = false,
}

local CODES = {
    "EASTERBUNNY","EASTERBASKET","EASTEREGG","HOPPY","SUGARCANE",
    "2xCOPPERKEY","ADOPTME","NEON","DRAGON","FOSSIL","MYTHIC",
}

local State = { active = false, running = {}, redeemed = {} }

local COLLECT_NAMES = {
    "candyegg","candy egg","easteregg","easter egg",
    "sugaregg","chocolateegg","goldegg","speckledegg",
    "collectible","pickup","sugarcandy","lollipop",
}

local function isCollectible(obj)
    local n = obj.Name:lower()
    for _, keyword in ipairs(COLLECT_NAMES) do
        if n:find(keyword) then return true end
    end
    if n == "egg" and obj:IsA("BasePart") then return true end
    return false
end

local function collectLoop()
    if State.running.collect then return end
    State.running.collect = true
    task.spawn(function()
        while State.active and State.running.collect and Config.autoCollect do
            pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                for _, obj in pairs(workspace:GetDescendants()) do
                    if not (State.active and State.running.collect) then break end
                    local inChar = false
                    for _, p in pairs(Players:GetPlayers()) do
                        if p.Character and obj:IsDescendantOf(p.Character) then inChar = true break end
                    end
                    if inChar then continue end
                    if isCollectible(obj) then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
                        if part and (hrp.Position - part.Position).Magnitude < 500 then
                            hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
                            task.wait(0.12)
                            local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt") or part:FindFirstChildWhichIsA("ProximityPrompt")
                            if prompt then pcall(function() fireproximityprompt(prompt) end) end
                        end
                    end
                end
            end)
            task.wait(0.8)
        end
        State.running.collect = false
    end)
end

local function findCandyEggs()
    local eggs = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        local n = obj.Name:lower()
        local isCandyEgg = n:find("candyegg") or n:find("candy_egg") or n == "candyegg"
            or n:find("sugaregg") or n:find("chocolateegg") or n:find("eastercandy")
            or (n:find("candy") and obj:IsA("BasePart"))
            or (n:find("egg") and obj:IsA("BasePart"))
        if isCandyEgg then
            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
            if part then
                local skip = false
                for _, p in pairs(Players:GetPlayers()) do
                    if p.Character and obj:IsDescendantOf(p.Character) then skip = true break end
                end
                if not skip then table.insert(eggs, part) end
            end
        end
    end
    return eggs
end

local function cocoaLoop()
    if State.running.cocoa then return end
    State.running.cocoa = true
    task.spawn(function()
        while State.active and State.running.cocoa and Config.cocoaFarm do
            pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local eggs = findCandyEggs()
                if #eggs == 0 then task.wait(3) return end
                for _, part in ipairs(eggs) do
                    if not (State.active and State.running.cocoa and Config.cocoaFarm) then break end
                    hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
                    task.wait(0.1)
                    local prompt = part:FindFirstChildWhichIsA("ProximityPrompt") or part.Parent:FindFirstChildWhichIsA("ProximityPrompt")
                    if prompt then pcall(function() fireproximityprompt(prompt) end) end
                    task.wait(0.05)
                end
                for _, obj in pairs(workspace:GetDescendants()) do
                    local n = obj.Name:lower()
                    if n:find("score") or n:find("redeem") or n:find("submit") or n:find("exchange") or n:find("npc") then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
                        if part and (hrp.Position - part.Position).Magnitude < 100 then
                            hrp.CFrame = CFrame.new(part.Position + Vector3.new(0, 2, 0))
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

local function boardLoop()
    if State.running.board then return end
    State.running.board = true
    task.spawn(function()
        while State.active and State.running.board and Config.boardFarm do
            pcall(function()
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local board = workspace:FindFirstChild("GameOfSweets") or workspace:FindFirstChild("Board") or workspace:FindFirstChild("GameBoard")
                if board then
                    local part = board:IsA("BasePart") and board or board:FindFirstChildWhichIsA("BasePart")
                    if part then
                        hrp.CFrame = part.CFrame * CFrame.new(0, 3, 0)
                        local p = part:FindFirstChildWhichIsA("ProximityPrompt")
                        if p then pcall(function() fireproximityprompt(p) end) end
                    end
                end
            end)
            task.wait(2)
        end
        State.running.board = false
    end)
end

local function afkLoop()
    if State.running.afk then return end
    State.running.afk = true
    task.spawn(function()
        while State.active and State.running.afk and Config.antiAFK do
            pcall(function()
                local char = lp.Character
                local h = char and char:FindFirstChild("Humanoid")
                if h then h.Jump = true end
            end)
            task.wait(math.random(55, 100))
        end
        State.running.afk = false
    end)
end

local function redeemLoop()
    if State.running.redeem then return end
    State.running.redeem = true
    task.spawn(function()
        while State.active and State.running.redeem do
            pcall(function()
                local kiosk = workspace:FindFirstChild("CodeKiosk") or workspace:FindFirstChild("SafetyHub")
                if not kiosk then return end
                local remote = ReplicatedStorage:FindFirstChild("RedeemCode") or
                               ReplicatedStorage:FindFirstChild("CodeRedeemed") or
                               kiosk:FindFirstChildWhichIsA("RemoteEvent") or
                               kiosk:FindFirstChildWhichIsA("RemoteFunction")
                if not remote then return end
                for _, code in ipairs(CODES) do
                    if not State.redeemed[code] then
                        if remote:IsA("RemoteEvent") then remote:FireServer(code)
                        else remote:InvokeServer(code) end
                        State.redeemed[code] = true.5)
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
    afkLoop()
    if Config.autoCollect then collectLoop() end
    redeemLoop()
    if Config.cocoaFarm then cocoaLoop() end
    if Config.boardFarm then boardLoop() end
end

local function buildUI()
    local old = PlayerGui:FindFirstChild("AdoptMeUI")
    if old then old:Destroy() end
    local sg = Instance.new("ScreenGui")
    sg.Name = "AdoptMeUI"
    sg.ResetOnSpawn = false
    sg.Parent = PlayerGui

    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0, 260, 0, 0)
    panel.Position = UDim2.new(0.5, -130, 0.5, -170)
    panel.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    panel.BorderSizePixel = 0
    panel.AutomaticSize = Enum.AutomaticSize.Y
    panel.Parent = sg
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
    local stroke = Instance.new("UIStroke", panel)
    stroke.Color = Color3.fromRGB(70, 70, 110)
    stroke.Thickness = 1

    local list = Instance.new("UIListLayout", panel)
    list.FillDirection = Enum.FillDirection.Vertical
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center
    list.Padding = UDim.new(0, 0)
    list.SortOrder = Enum.SortOrder.LayoutOrder

    local header = Instance.new("Frame", panel)
    header.Size = UDim2.new(1, 0, 0, 44)
    header.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    header.BorderSizePixel = 0
    header.LayoutOrder = 1
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)
    local headerFix = Instance.new("Frame", header)
    headerFix.Size = UDim2.new(1, 0, 0.5, 0)
    headerFix.Position = UDim2.new(0, 0, 0.5, 0)
    headerFix.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    headerFix.BorderSizePixel = 0
    local title = Instance.new("TextLabel", header)
    title.Text = "Adopt Me Auto-Farm"
    title.Size = UDim2.new(1, 0, 1, 0)
    title.BackgroundTransparency = 1
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.ZIndex = 2

    local body = Instance.new("Frame", panel)
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.BackgroundTransparency = 1
    body.LayoutOrder = 2
    local bodyList = Instance.new("UIListLayout", body)
    bodyList.FillDirection = Enum.FillDirection.Vertical
    bodyList.HorizontalAlignment = Enum.HorizontalAlignment.Center
    bodyList.Padding = UDim.new(0, 8)
    bodyList.SortOrder = Enum.SortOrder.LayoutOrder
    local bodyPad = Instance.new("UIPadding", body)
    bodyPad.PaddingTop = UDim.new(0, 12)
    bodyPad.PaddingBottom = UDim.new(0, 14)
    bodyPad.PaddingLeft = UDim.new(0, 12)
    bodyPad.PaddingRight = UDim.new(0, 12)

    local function addLabel(text, color, order)
        local l = Instance.new("TextLabel", body)
        l.Text = text
        l.Size = UDim2.new(1, 0, 0, 18)
        l.BackgroundTransparency = 1
        l.TextColor3 = color
        l.Font = Enum.Font.Gotham
        l.TextSize = 13
        l.LayoutOrder = order
        return l
    end

    local function addBtn(text, color, order)
        local b = Instance.new("TextButton", body)
        b.Text = text
        b.Size = UDim2.new(1, 0, 0, 40)
        b.BackgroundColor3 = color
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.BorderSizePixel = 0
        b.LayoutOrder = order
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        return b
    end

    local statusLbl  = addLabel("Status: IDLE", Color3.fromRGB(100, 220, 100), 1)
    local activateBtn = addBtn("▶  ACTIVATE", Color3.fromRGB(40, 170, 70), 2)
    local div = Instance.new("Frame", body)
    div.Size = UDim2.new(1, 0, 0, 1)
    div.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    div.BorderSizePixel = 0
    div.LayoutOrder = 3
    local collectBtn = addBtn("Auto Collect Eggs: OFF", Color3.fromRGB(40, 90, 180), 4)
    local cocoaBtn   = addBtn("Cocoa River Farm: OFF",  Color3.fromRGB(40, 90, 180), 5)
    local boardBtn   = addBtn("Game Board Farm: OFF",   Color3.fromRGB(40, 90, 180), 6)
    local redeemBtn  = addBtn("Redeem Codes",           Color3.fromRGB(190, 110, 20), 7)
    addLabel("Delta Edition", Color3.fromRGB(70, 120, 200), 8)

    activateBtn.MouseButton1Click:Connect(function()
        State.active = not State.active
        if State.active then
            activateBtn.Text = "⏹  DEACTIVATE"
            activateBtn.BackgroundColor3 = Color3.fromRGB(190, 40, 40)
            statusLbl.Text = "Status: RUNNING"
            statusLbl.TextColor3 = Color3.fromRGB(80, 255, 120)
            startAll()
        else
            activateBtn.Text = "▶  ACTIVATE"
            activateBtn.BackgroundColor3 = Color3.fromRGB(40, 170, 70)
            statusLbl.Text = "Status: IDLE"
            statusLbl.TextColor3 = Color3.fromRGB(100, 220, 100)
            stopAll()
        end
    end)

    collectBtn.MouseButton1Click:Connect(function()
        Config.autoCollect = not Config.autoCollect
        if Config.autoCollect then
            collectBtn.Text = "Auto Collect Eggs: ON"
            collectBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 70)
            if State.active then collectLoop() end
        else
            collectBtn.Text = "Auto Collect Eggs: OFF"
            collectBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 180)
            State.running.collect = false
        end
    end)

    cocoaBtn.MouseButton1Click:Connect(function()
        Config.cocoaFarm = not Config.cocoaFarm
        if Config.cocoaFarm then
            cocoaBtn.Text = "Cocoa River Farm: ON"
            cocoaBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 70)
            if State.active then cocoaLoop() end
        else
            cocoaBtn.Text = "Cocoa River Farm: OFF"
            cocoaBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 180)
            State.running.cocoa = false
        end
    end)

    boardBtn.MouseButton1Click:Connect(function()
        Config.boardFarm = not Config.boardFarm
        if Config.boardFarm then
            boardBtn.Text = "Game Board Farm: ON"
            boardBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 70)
            if State.active then boardLoop() end
        else
            boardBtn.Text = "Game Board Farm: OFF"
            boardBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 180)
            State.running.board = false
        end
    end)

    redeemBtn.MouseButton1Click:Connect(function()
        if not State.active then
            statusLbl.Text = "Activate first!"
            statusLbl.TextColor3 = Color3.fromRGB(255, 80, 80)
            task.delay(2, function()
                statusLbl.Text = "Status: IDLE"
                statusLbl.TextColor3 = Color3.fromRGB(100, 220, 100)
            end)
            return
        end
        State.running.redeem = false
        task.wait(0.1)
        redeemLoop()
        statusLbl.Text = "Redeeming codes..."
    end)

    local dragging, dragStart, startPos
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true dragStart = i.Position startPos = panel.Position
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(i)
        if dragging then
            local d = i.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    game:GetService("UserInputService").InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

pcall(buildUI)
print("Adopt Me Auto-Farm loaded!")
