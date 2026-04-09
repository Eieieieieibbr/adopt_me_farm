if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
if not lp then
    warn("Player not found")
    return
end

local PlayerGui = lp:WaitForChild("PlayerGui")

local Config = {
    autoBuyEggs = false,
    eggType = "Cracked Egg",
    activeAntiAFK = true,
    autoHatch = true,
    autoTasks = true,
    candyFarm = true,
    autoRedeem = true,
    cocoaRiverFarm = true,
    gameBoardFarm = true,
}

local CODES_TO_REDEEM = {
    "EASTERBUNNY", "EASTERBASKET", "EASTEREGG", "HOPPY", "SUGARCANE",
    "2xCOPPERKEY", "ADOPTME", "NEON", "DRAGON", "FOSSIL", "MYTHIC",
}

local State = {
    toggle = false,
    uiVisible = false,
    running = {},
    ui = {},
    redeemedCodes = {},
    candyEggsCollected = 0,
}

local Utils = {}

function Utils.createFrame(parent, name, size, position, bgColor)
    local success, result = pcall(function()
        local frame = Instance.new("Frame")
        frame.Name = name
        frame.Size = size
        frame.Position = position
        frame.BackgroundColor3 = bgColor
        frame.BorderSizePixel = 0
        frame.Parent = parent
        return frame
    end)
    if not success then warn("Error creating frame: ", result) end
    return result
end

function Utils.createButton(parent, name, text, callback, size, position, bgColor, textSize)
    local success, result = pcall(function()
        local button = Instance.new("TextButton")
        button.Name = name
        button.Text = text
        button.Size = size
        button.Position = position
        button.BackgroundColor3 = bgColor
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.Font = Enum.Font.SourceSansBold
        button.TextSize = textSize or 16
        button.BorderSizePixel = 0
        button.Parent = parent
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = button
        button.MouseButton1Click:Connect(function()
            local cbSuccess, cbResult = pcall(callback)
            if not cbSuccess then warn("Error in button callback: ", cbResult) end
        end)
        return button
    end)
    if not success then warn("Error creating button: ", result) end
    return result
end

function Utils.createLabel(parent, name, text, size, position, textColor, textSize)
    local success, result = pcall(function()
        local label = Instance.new("TextLabel")
        label.Name = name
        label.Text = text
        label.Size = size
        label.Position = position
        label.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
        label.Font = Enum.Font.SourceSans
        label.TextSize = textSize or 14
        label.BackgroundTransparency = 1
        label.TextWrapped = true
        label.Parent = parent
        return label
    end)
    if not success then warn("Error creating label: ", result) end
    return result
end

function Utils.addUICorner(guiObject, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = radius or UDim.new(0, 10)
    corner.Parent = guiObject
end

function Utils.addUIPadding(guiObject, padding)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, padding or 10)
    p.PaddingBottom = UDim.new(0, padding or 10)
    p.PaddingLeft = UDim.new(0, padding or 10)
    p.PaddingRight = UDim.new(0, padding or 10)
    p.Parent = guiObject
end

function Utils.addUIShadow(guiObject)
    local shadow = Instance.new("UIStroke")
    shadow.Thickness = 2
    shadow.Color = Color3.fromRGB(0, 0, 0)
    shadow.Transparency = 0.5
    shadow.Parent = guiObject
end

local CodeRedeemer = {}

function CodeRedeemer.redeemCode(code)
    if State.redeemedCodes[code] then return false end
    local codeKiosk = workspace:FindFirstChild("CodeKiosk") or workspace:FindFirstChild("SafetyHub")
    if codeKiosk then
        local remoteEvent = ReplicatedStorage:FindFirstChild("RedeemCode") or
                            ReplicatedStorage:FindFirstChild("CodeRedeemed") or
                            codeKiosk:FindFirstChildWhichIsA("RemoteEvent") or
                            codeKiosk:FindFirstChildWhichIsA("RemoteFunction")
        if remoteEvent then
            if remoteEvent:IsA("RemoteEvent") then
                remoteEvent:FireServer(code)
            else
                remoteEvent:InvokeServer(code)
            end
            State.redeemedCodes[code] = true
            return true
        end
    end
    return false
end

function CodeRedeemer.startAutoRedeem()
    if State.running.autoRedeem then return end
    State.running.autoRedeem = true
    task.spawn(function()
        while State.toggle and State.running.autoRedeem and Config.autoRedeem do
            local redeemed = 0
            for _, code in ipairs(CODES_TO_REDEEM) do
                if CodeRedeemer.redeemCode(code) then redeemed = redeemed + 1 end
                task.wait(0.5)
            end
            task.wait(300)
        end
        State.running.autoRedeem = false
    end)
end

local EasterFarm = {}

function EasterFarm.startCocoaRiverFarm()
    if State.running.cocoaRiver then return end
    State.running.cocoaRiver = true
    task.spawn(function()
        while State.toggle and State.running.cocoaRiver and Config.cocoaRiverFarm do
            local char = lp.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, item in pairs(workspace:GetDescendants()) do
                        if item.Name:match("CandyEgg") or item.Name:match("Candy") then
                            local itemPart = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart")
                            if itemPart and (hrp.Position - itemPart.Position).Magnitude < 200 then
                                hrp.CFrame = itemPart.CFrame
                                task.wait(0.15)
                                State.candyEggsCollected = State.candyEggsCollected + 1
                            end
                        end
                    end
                end
            end
            task.wait(1.5)
        end
        State.running.cocoaRiver = false
    end)
end

function EasterFarm.startGameBoardFarm()
    if State.running.gameBoard then return end
    State.running.gameBoard = true
    task.spawn(function()
        while State.toggle and State.running.gameBoard and Config.gameBoardFarm do
            local char = lp.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local gameBoard = workspace:FindFirstChild("GameOfSweets") or workspace:FindFirstChild("Board")
                    if gameBoard then
                        local boardPart = gameBoard:IsA("BasePart") and gameBoard or gameBoard:FindFirstChildWhichIsA("BasePart")
                        if boardPart then
                            hrp.CFrame = boardPart.CFrame + Vector3.new(0, 3, 0)
                            task.wait(0.3)
                        end
                    end
                end
            end
            task.wait(2)
        end
        State.running.gameBoard = false
    end)
end

function EasterFarm.autoCollectEggs()
    if State.running.autoCollectEggs then return end
    State.running.autoCollectEggs = true
    task.spawn(function()
        while State.toggle and State.running.autoCollectEggs and Config.autoTasks do
            local char = lp.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, egg in pairs(workspace:GetDescendants()) do
                        if (egg.Name == "Egg" or egg.Name == "GoldenEgg") and egg:IsA("Model") then
                            local eggPart = egg:FindFirstChild("Handle") or egg:FindFirstChildWhichIsA("BasePart")
                            if eggPart and (hrp.Position - eggPart.Position).Magnitude < 50 then
                                hrp.CFrame = eggPart.CFrame
                                task.wait(0.1)
                                State.candyEggsCollected = State.candyEggsCollected + 1
                            end
                        end
                    end
                end
            end
            task.wait(1)
        end
        State.running.autoCollectEggs = false
    end)
end

local AntiAFK = {}

function AntiAFK.start()
    if State.running.antiAFK then return end
    State.running.antiAFK = true
    task.spawn(function()
        while State.toggle and State.running.antiAFK and Config.activeAntiAFK do
            local char = lp.Character
            if char then
                local humanoid = char:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.Jump = true
                    task.wait(0.1)
                    humanoid:Move(Vector3.new(math.random(-1,1), 0, math.random(-1,1)))
                    task.wait(0.5)
                    humanoid:Move(Vector3.new(0,0,0))
                end
            end
            task.wait(math.random(60, 120))
        end
        State.running.antiAFK = false
    end)
end

local UI = {}

function UI.updateStatus(text)
    if State.ui.statusLabel then State.ui.statusLabel.Text = "Status: " .. text end
end

function UI.updateInfo(text)
    if State.ui.infoLabel then State.ui.infoLabel.Text = text end
end

function UI.updateCandyCounter()
    if State.ui.candyCounter then State.ui.candyCounter.Text = "Candy Eggs: " .. State.candyEggsCollected end
end

function UI.updateButtonState(button)
    if State.toggle then
        button.Text = "DEACTIVATE"
        button.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
    else
        button.Text = "ACTIVATE"
        button.BackgroundColor3 = Color3.fromRGB(76, 175, 80)
    end
end

function UI.togglePanel()
    if State.ui.mainFrame then
        State.ui.mainFrame.Visible = State.uiVisible
    end
end

function UI.build()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AdoptMeFarmUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    local mainFrame = Utils.createFrame(screenGui, "MainFrame", UDim2.new(0, 300, 0, 420), UDim2.new(0.5, -150, 0.5, -210), Color3.fromRGB(30, 30, 30))
    Utils.addUICorner(mainFrame)
    Utils.addUIShadow(mainFrame)

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Vertical
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Padding = UDim.new(0, 8)
    layout.Parent = mainFrame
    Utils.addUIPadding(mainFrame, 12)

    local title = Utils.createLabel(mainFrame, "Title", "Adopt Me Auto-Farm", UDim2.new(1, 0, 0, 28), UDim2.new(0,0,0,0), Color3.fromRGB(255,255,255), 20)
    title.LayoutOrder = 1

    local statusLabel = Utils.createLabel(mainFrame, "StatusLabel", "Status: IDLE", UDim2.new(1,0,0,18), UDim2.new(0,0,0,0), Color3.fromRGB(100,255,100), 13)
    statusLabel.LayoutOrder = 2

    local candyCounter = Utils.createLabel(mainFrame, "CandyCounter", "Candy Eggs: 0", UDim2.new(1,0,0,18), UDim2.new(0,0,0,0), Color3.fromRGB(255,200,0), 13)
    candyCounter.LayoutOrder = 3

    local toggleBtn = Utils.createButton(mainFrame, "ToggleBtn", "ACTIVATE", function()
        State.toggle = not State.toggle
        UI.updateButtonState(State.ui.toggleBtn)
        if not State.toggle then
            for k in pairs(State.running) do State.running[k] = false end
        end
    end, UDim2.new(1,0,0,36), UDim2.new(0,0,0,0), Color3.fromRGB(76,175,80), 15)
    toggleBtn.LayoutOrder = 4

    local cocoaBtn = Utils.createButton(mainFrame, "CocoaBtn", "Cocoa River Farm: OFF", function()
        Config.cocoaRiverFarm = not Config.cocoaRiverFarm
        State.ui.cocoaBtn.Text = "Cocoa River Farm: " .. (Config.cocoaRiverFarm and "ON" or "OFF")
        if Config.cocoaRiverFarm then EasterFarm.startCocoaRiverFarm() end
    end, UDim2.new(1,0,0,36), UDim2.new(0,0,0,0), Color3.fromRGB(0,120,215), 13)
    cocoaBtn.LayoutOrder = 5

    local boardBtn = Utils.createButton(mainFrame, "BoardBtn", "Game Board Farm: OFF", function()
        Config.gameBoardFarm = not Config.gameBoardFarm
        State.ui.boardBtn.Text = "Game Board Farm: " .. (Config.gameBoardFarm and "ON" or "OFF")
        if Config.gameBoardFarm then EasterFarm.startGameBoardFarm() end
    end, UDim2.new(1,0,0,36), UDim2.new(0,0,0,0), Color3.fromRGB(0,120,215), 13)
    boardBtn.LayoutOrder = 6

    local redeemBtn = Utils.createButton(mainFrame, "RedeemBtn", "Redeem Codes", function()
        CodeRedeemer.startAutoRedeem()
    end, UDim2.new(1,0,0,36), UDim2.new(0,0,0,0), Color3.fromRGB(255,140,0), 13)
    redeemBtn.LayoutOrder = 7

    local infoLabel = Utils.createLabel(mainFrame, "Info", "Delta Edition", UDim2.new(1,0,0,18), UDim2.new(0,0,0,0), Color3.fromRGB(100,200,255), 11)
    infoLabel.LayoutOrder = 8

    State.ui = {
        screenGui = screenGui,
        mainFrame = mainFrame,
        toggleBtn = toggleBtn,
        statusLabel = statusLabel,
        candyCounter = candyCounter,
        infoLabel = infoLabel,
        cocoaBtn = cocoaBtn,
        boardBtn = boardBtn,
    }
end

local function main()
    UI.build()

    task.spawn(function()
        while true do
            UI.updateCandyCounter()
            task.wait(0.5)
        end
    end)

    task.spawn(function()
        while true do
            if State.toggle then
                UI.updateStatus("RUNNING")
                AntiAFK.start()
                EasterFarm.startCocoaRiverFarm()
                EasterFarm.startGameBoardFarm()
                EasterFarm.autoCollectEggs()
                CodeRedeemer.startAutoRedeem()
            else
                UI.updateStatus("IDLE")
                for k in pairs(State.running) do State.running[k] = false end
            end
            task.wait(1)
        end
    end)
end

local ok, err = pcall(main)
if not ok then warn("Script failed: ", err) end
