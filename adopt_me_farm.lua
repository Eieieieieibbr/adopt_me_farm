txt
-- ============================================================
-- Blix Hub | VLib UI | LT2 + Dark X Features
-- MODIFIED: Added Key System with Discord Bot Integration
-- ============================================================

-- [[ CONFIGURATION ]]
local KEY_SYSTEM_ENABLED = true
local KEY_URL = "https://discord.gg/YOUR_INVITE_LINK" -- Link to your Discord server
local VALIDATION_URL = "https://your-api-proxy.com/validate" -- Your bot's validation endpoint
local NOTIFICATION_WEBHOOK_URL = "YOUR_DISCORD_WEBHOOK_URL" -- Discord webhook for notifications

-- [[ VLIB SOURCE ]]
-- Replace this URL with the raw URL to your VLib source file (e.g. a raw GitHub link)
local VLIB_URL = "https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/VLib.lua"

-- ============================================================
-- KEY SYSTEM UI
-- ============================================================
local function CreateKeySystem(onSuccess)
    local LP = game:GetService("Players").LocalPlayer
    local sg = Instance.new("ScreenGui")
    sg.Name = "BlixKeySystem"
    sg.ResetOnSpawn = false
    pcall(function() sg.Parent = game.CoreGui end)
    if sg.Parent ~= game.CoreGui then sg.Parent = LP.PlayerGui end

    local main = Instance.new("Frame", sg)
    main.Size = UDim2.new(0, 400, 0, 250)
    main.Position = UDim2.new(0.5, -200, 0.5, -125)
    main.BackgroundColor3 = Color3.fromRGB(14, 3, 30)
    main.BorderSizePixel = 0
    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new("UIStroke", main)
    stroke.Color = Color3.fromRGB(130, 0, 210)
    stroke.Thickness = 2

    local title = Instance.new("TextLabel", main)
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundTransparency = 1
    title.Text = "Blix Hub | Key System"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 20
    title.Font = Enum.Font.GothamBold

    local info = Instance.new("TextLabel", main)
    info.Size = UDim2.new(1, -40, 0, 40)
    info.Position = UDim2.new(0, 20, 0, 60)
    info.BackgroundTransparency = 1
    info.Text = "Please enter your key below. You can get a key from our Discord server."
    info.TextColor3 = Color3.fromRGB(200, 200, 200)
    info.TextSize = 14
    info.Font = Enum.Font.Gotham
    info.TextWrapped = true

    local box = Instance.new("TextBox", main)
    box.Size = UDim2.new(1, -40, 0, 40)
    box.Position = UDim2.new(0, 20, 0, 110)
    box.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    box.BorderSizePixel = 0
    box.Text = ""
    box.PlaceholderText = "Enter Key Here..."
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.Font = Enum.Font.Gotham
    box.TextSize = 16
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)

    local btn = Instance.new("TextButton", main)
    btn.Size = UDim2.new(0.45, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, 170)
    btn.BackgroundColor3 = Color3.fromRGB(130, 0, 210)
    btn.Text = "Check Key"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

    local getBtn = Instance.new("TextButton", main)
    getBtn.Size = UDim2.new(0.45, 0, 0, 40)
    getBtn.Position = UDim2.new(0.5, 0, 0, 170)
    getBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    getBtn.Text = "Get Key"
    getBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    getBtn.Font = Enum.Font.GothamBold
    getBtn.TextSize = 16
    Instance.new("UICorner", getBtn).CornerRadius = UDim.new(0, 4)

    getBtn.MouseButton1Click:Connect(function()
        setclipboard(KEY_URL)
        getBtn.Text = "Link Copied!"
        wait(2)
        getBtn.Text = "Get Key"
    end)

    btn.MouseButton1Click:Connect(function()
        local key = box.Text
        if key == "" then return end

        btn.Text = "Checking..."
        btn.Active = false

        -- [[ VALIDATION LOGIC ]]
        -- Replace the condition below with your actual API validation:
        --   local response = game:GetService("HttpService"):GetAsync(VALIDATION_URL .. "?key=" .. key)
        --   return response == "valid"  -- adjust to match your API's response format

        local success, result = pcall(function()
            wait(1)
            -- Placeholder: treats any key starting with "BLIX-" as valid
            -- Swap this out for a real HTTP call to your validation endpoint
            return string.sub(key, 1, 5) == "BLIX-"
        end)

        if success and result then
            btn.Text = "Success!"
            btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
            wait(1)
            sg:Destroy()

            -- Notify Discord webhook
            local HttpService = game:GetService("HttpService")
            local player_name = LP.Name
            local message = "User **" .. player_name .. "** has successfully executed the Blix Hub script!"
            local data = HttpService:JSONEncode({content = message})
      ...
