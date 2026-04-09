if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer
if not lp then return end
local PlayerGui = lp:WaitForChild("PlayerGui")

local Config = {
    antiAFK = true, autoRedeem = true,
    autoCollect = false, cocoaFarm = false, boardFarm = false,
}
local CODES = {
    "EASTERBUNNY","EASTERBASKET","EASTEREGG","HOPPY","SUGARCANE",
    "2xCOPPERKEY","ADOPTME","NEON","DRAGON","FOSSIL","MYTHIC",
}
local State = { active = false, running = {}, redeemed = {} }
local COCOA_CYCLE = 11 * 60

local function skipChar(obj)
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character and obj:IsDescendantOf(p.Character) then return true end
    end
    return false
end
local function getHRP()
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function teleportTo(pos)
    local hrp = getHRP()
    if hrp then hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0)) end
end

local COLLECT_KEYWORDS = {
    "candyegg","candy egg","easteregg","easter egg",
    "sugaregg","chocolateegg","goldegg","speckledegg","sugarcandy","lollipop",
}
local function isEgg(obj)
    local n = obj.Name:lower()
    for _, kw in ipairs(COLLECT_KEYWORDS) do
        if n:find(kw, 1, true) then return true end
    end
    return n == "egg" and obj:IsA("BasePart")
end

local function collectLoop()
    if State.running.collect then return end
    State.running.collect = true
    task.spawn(function()
        while State.active and State.running.collect and Config.autoCollect do
            pcall(function()
                local hrp = getHRP()
                if not hrp then return end
                for _, obj in pairs(workspace:GetDescendants()) do
                    if not (State.active and State.running.collect) then break end
                    if skipChar(obj) then continue end
                    if isEgg(obj) then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
                        if part and (hrp.Position - part.Position).Magnitude < 500 then
                            teleportTo(part.Position)
                            task.wait(0.15)
                        end
                    end
                end
            end)
            task.wait(1)
        end
        State.running.collect = false
    end)
end

local function findRiverEggs()
    local eggs = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if skipChar(obj) then continue end
        local n = obj.Name:lower()
        local match = n:find("candyegg") or n:find("candy_egg") or n == "candyegg"
            or n:find("floatingegg") or n:find("riveregg") or n:find("eastercandy")
            or n:find("chocolateegg") or n:find("sugaregg")
            or (n:find("candy") and (obj:IsA("BasePart") or obj:IsA("Model")))
            or (n == "egg" and obj:IsA("BasePart"))
        if match then
            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
            if part then table.insert(eggs, part) end
        end
    end
    return eggs
end

local function goRedeemWagon()
    for _, obj in pairs(workspace:GetDescendants()) do
        local n = obj.Name:lower()
        if n:find("wagon") or n:find("eventshop") or n:find("candyshop")
            or n:find("amanda") or n:find("mayor") or n:find("sugarfest") then
            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
            if part then teleportTo(part.Position) task.wait(0.5) return end
        end
    end
end

local function cocoaLoop()
    if State.running.cocoa then return end
    State.running.cocoa = true
    task.spawn(function()
        while State.active and State.running.cocoa and Config.cocoaFarm do
            pcall(function()
                local hrp = getHRP()
                if not hrp then return end
                local eggs = findRiverEggs()
                if #eggs > 0 then
                    for _, part in ipairs(eggs) do
                        if not (State.active and State.running.cocoa and Config.cocoaFarm) then break end
                        teleportTo(part.Position)
                        task.wait(0.12)
                    end
                    task.wait(0.3)
                    goRedeemWagon()
                    local waited = 0
                    while State.active and State.running.cocoa and Config.cocoaFarm and waited < COCOA_CYCLE do
                        task.wait(5) waited += 5
                        if #findRiverEggs() > 0 then break end
                    end
                else
                    task.wait(5)
                end
            end)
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
                local board = workspace:FindFirstChild("GameOfSweets")
                    or workspace:FindFirstChild("SugarfestBoard")
                    or workspace:FindFirstChild("BoardGame")
                    or workspace:FindFirstChild("Board")
                if board then
                    local part = board:IsA("BasePart") and board or board:FindFirstChildWhichIsA("BasePart")
                    if part then teleportTo(part.Position) task.wait(0.3) end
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
                local h = lp.Character and lp.Character:FindFirstChild("Humanoid")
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
                local remote = ReplicatedStorage:FindFirstChild("RedeemCode")
                    or ReplicatedStorage:FindFirstChild("CodeRedeemed")
                    or kiosk:FindFirstChildWhichIsA("RemoteEvent")
                    or kiosk:FindFirstChildWhichIsA("RemoteFunction")
                if not remote then return end
                for _, code in ipairs(CODES) do
                    if not State.redeemed[code] then
                        if remote:IsA("RemoteEvent") then remote:FireServer(code)
                        else remote:InvokeServer(code) end
                        State.redeemed[code] = true
                        task.wait(0.5)
                    end
                end
            end)
            task.wait(300)
        end
        State.running.redeem = false
    end)
end

local function stopAll() for k in pairs(State.running) do State.running[k] = false end end
local function startAll()
    afkLoop() redeemLoop()
    if Config.autoCollect then collectLoop() end
    if Config.cocoaFarm   then cocoaLoop()  end
    if Config.boardFarm   then boardLoop()  end
end

local function buildUI()
    local old = PlayerGui:FindFirstChild("AdoptMeUI")
    if old then old:Destroy() end
    local sg = Instance.new("ScreenGui")
    sg.Name = "AdoptMeUI" sg.ResetOnSpawn = false sg.Parent = PlayerGui

    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0, 262, 0, 0)
    panel.Position = UDim2.new(0.5, -131, 0.5, -180)
    panel.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
    panel.BorderSizePixel = 0 panel.AutomaticSize = Enum.AutomaticSize.Y panel.Parent = sg
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
    local ps = Instance.new("UIStroke", panel)
    ps.Color = Color3.fromRGB(65, 65, 105) ps.Thickness = 1
    local plist = Instance.new("UIListLayout", panel)
    plist.FillDirection = Enum.FillDirection.Vertical
    plist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    plist.Padding = UDim.new(0, 0) plist.SortOrder = Enum.SortOrder.LayoutOrder

    local header = Instance.new("Frame", panel)
    header.Name = "Header" header.Size = UDim2.new(1, 0, 0, 46)
    header.BackgroundColor3 = Color3.fromRGB(28, 28, 48)
    header.BorderSizePixel = 0 header.LayoutOrder = 1
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)
    local hfix = Instance.new("Frame", header)
    hfix.Size = UDim2.new(1, 0, 0.5, 0) hfix.Position = UDim2.new(0, 0, 0.5, 0)
    hfix.BackgroundColor3 = Color3.fromRGB(28, 28, 48) hfix.BorderSizePixel = 0
    local htitle = Instance.new("TextLabel", header)
    htitle.Text = "Adopt Me Auto-Farm" htitle.Size = UDim2.new(1, 0, 1, 0)
    htitle.BackgroundTransparency = 1 htitle.TextColor3 = Color3.fromRGB(240, 240, 255)
    htitle.Font = Enum.Font.GothamBold htitle.TextSize = 15 htitle.ZIndex = 3

    local body = Instance.new("Frame", panel)
    body.Size = UDim2.new(1, 0, 0, 0) body.AutomaticSize = Enum.AutomaticSize.Y
    body.BackgroundTransparency = 1 body.LayoutOrder = 2
    local blist = Instance.new("UIListLayout", body)
    blist.FillDirection = Enum.FillDirection.Vertical
    blist.HorizontalAlignment = Enum.HorizontalAlignment.Center
    blist.Padding = UDim.new(0, 7) blist.SortOrder = Enum.SortOrder.LayoutOrder
    local bpad = Instance.new("UIPadding", body)
    bpad.PaddingTop = UDim.new(0,12) bpad.PaddingBottom = UDim.new(0,14)
    bpad.PaddingLeft = UDim.new(0,12) bpad.PaddingRight = UDim.new(0,12)

    local function lbl(text, color, order)
        local l = Instance.new("TextLabel", body)
        l.Text = text l.Size = UDim2.new(1, 0, 0, 17) l.BackgroundTransparency = 1
        l.TextColor3 = color l.Font = Enum.Font.Gotham l.TextSize = 12
        l.TextXAlignment = Enum.TextXAlignment.Center l.LayoutOrder = order
        return l
    end
    local function btn(text, color, order)
        local b = Instance.new("TextButton", body)
        b.Text = text b.Size = UDim2.new(1, 0, 0, 38) b.BackgroundColor3 = color
        b.TextColor3 = Color3.fromRGB(255,255,255) b.Font = Enum.Font.GothamBold
        b.TextSize = 13 b.BorderSizePixel = 0 b.LayoutOrder = order
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        return b
    end
    local function divider(order)
        local d = Instance.new("Frame", body)
        d.Size = UDim2.new(1, 0, 0, 1) d.BackgroundColor3 = Color3.fromRGB(45,45,65)
        d.BorderSizePixel = 0 d.LayoutOrder = order
    end

    local statusLbl   = lbl("Status: IDLE", Color3.fromRGB(100,220,100), 1)
    local activateBtn = btn("▶  ACTIVATE", Color3.fromRGB(35,160,65), 2)
    divider(3)
    local collectBtn  = btn("Auto Collect Eggs: OFF", Color3.fromRGB(40,90,180), 4)
    local cocoaBtn    = btn("Cocoa River Farm: OFF",  Color3.fromRGB(40,90,180), 5)
    local boardBtn    = btn("Game Board Farm: OFF",   Color3.fromRGB(40,90,180), 6)
    divider(7)
    local redeemBtn   = btn("Redeem Codes", Color3.fromRGB(185,105,15), 8)
    lbl("Sugarfest 2025 | Delta Edition", Color3.fromRGB(65,115,195), 9)

    activateBtn.MouseButton1Click:Connect(function()
        State.active = not State.active
        if State.active then
            activateBtn.Text = "⏹  DEACTIVATE"
            activateBtn.BackgroundColor3 = Color3.fromRGB(185,35,35)
            statusLbl.Text = "Status: RUNNING"
            statusLbl.TextColor3 = Color3.fromRGB(80,255,120)
            startAll()
        else
            activateBtn.Text = "▶  ACTIVATE"
            activateBtn.BackgroundColor3 = Color3.fromRGB(35,160,65)
            statusLbl.Text = "Status: IDLE"
            statusLbl.TextColor3 = Color3.fromRGB(100,220,100)
            stopAll()
        end
    end)
    collectBtn.MouseButton1Click:Connect(function()
        Config.autoCollect = not Config.autoCollect
        collectBtn.Text = "Auto Collect Eggs: "..(Config.autoCollect and "ON" or "OFF")
        collectBtn.BackgroundColor3 = Config.autoCollect and Color3.fromRGB(28,145,65) or Color3.fromRGB(40,90,180)
        if Config.autoCollect and State.active then collectLoop() else State.running.collect = false end
    end)
    cocoaBtn.MouseButton1Click:Connect(function()
        Config.cocoaFarm = not Config.cocoaFarm
        cocoaBtn.Text = "Cocoa River Farm: "..(Config.cocoaFarm and "ON" or "OFF")
        cocoaBtn.BackgroundColor3 = Config.cocoaFarm and Color3.fromRGB(28,145,65) or Color3.fromRGB(40,90,180)
        if Config.cocoaFarm and State.active then cocoaLoop() else State.running.cocoa = false end
    end)
    boardBtn.MouseButton1Click:Connect(function()
        Config.boardFarm = not Config.boardFarm
        boardBtn.Text = "Game Board Farm: "..(Config.boardFarm and "ON" or "OFF")
        boardBtn.BackgroundColor3 = Config.boardFarm and Color3.fromRGB(28,145,65) or Color3.fromRGB(40,90,180)
        if Config.boardFarm and State.active then boardLoop() else State.running.board = false end
    end)
    redeemBtn.MouseButton1Click:Connect(function()
        if not State.active then
            statusLbl.Text = "Press ACTIVATE first!"
            statusLbl.TextColor3 = Color3.fromRGB(255,70,70)
            task.delay(2, function()
                statusLbl.Text = "Status: IDLE"
                statusLbl.TextColor3 = Color3.fromRGB(100,220,100)
            end)
            return
        end
        State.running.redeem = false task.wait(0.1) redeemLoop()
        statusLbl.Text = "Redeeming codes..."
    end)

    local dragging, ds, sp
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true ds = i.Position sp = panel.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging then
            local d = i.Position - ds
            panel.Position = UDim2.new(sp.X.Scale, sp.X.Offset+d.X, sp.Y.Scale, sp.Y.Offset+d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

pcall(buildUI)
print("Adopt Me Auto-Farm | Sugarfest Edition loaded!")
