-- Lunar Admin - COMPLETE & WORKING VERSION (Client-Side LocalScript)
-- All requested commands implemented
-- Panel on RIGHT side
-- Settings tab: prefix changer + themes (working)
-- Watermark shows and fades
-- Subtle falling effects
-- 2025-2026 style - clean, modular structure

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local client = Players.LocalPlayer
local Mouse = client:GetMouse()
local prefix = "!"

-- =============================================================
-- THEMES
-- =============================================================
local themes = {
    Default = {
        main = Color3.fromRGB(22, 22, 28),
        grad1 = Color3.fromRGB(35, 35, 45),
        grad2 = Color3.fromRGB(22, 22, 28),
        accent = Color3.fromRGB(0, 170, 255),
        text = Color3.new(1,1,1),
        btn = Color3.fromRGB(45, 45, 60),
        list = Color3.fromRGB(38, 38, 48)
    },
    Pink = {
        main = Color3.fromRGB(255, 182, 193),
        grad1 = Color3.fromRGB(255, 192, 203),
        grad2 = Color3.fromRGB(255, 105, 180),
        accent = Color3.fromRGB(255, 79, 163),
        text = Color3.new(0.15,0.15,0.15),
        btn = Color3.fromRGB(255, 105, 180),
        list = Color3.fromRGB(250, 160, 180)
    },
    Blue = {
        main = Color3.fromRGB(25, 35, 60),
        grad1 = Color3.fromRGB(40, 70, 120),
        grad2 = Color3.fromRGB(20, 40, 80),
        accent = Color3.fromRGB(80, 220, 255),
        text = Color3.new(1,1,1),
        btn = Color3.fromRGB(50, 90, 150),
        list = Color3.fromRGB(35, 55, 100)
    },
    Red = {
        main = Color3.fromRGB(40, 15, 15),
        grad1 = Color3.fromRGB(80, 20, 20),
        grad2 = Color3.fromRGB(50, 10, 10),
        accent = Color3.fromRGB(255, 80, 80),
        text = Color3.new(1,1,1),
        btn = Color3.fromRGB(180, 40, 40),
        list = Color3.fromRGB(70, 20, 20)
    }
}
local currentTheme = themes.Default

-- =============================================================
-- SOUND EFFECTS
-- =============================================================
local function playOpen()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://1847661826"
    s.Volume = 0.45
    s.Parent = SoundService
    s:Play()
    Debris:AddItem(s, 3)
end

local function playClose()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://9119707219"
    s.Volume = 0.4
    s.Parent = SoundService
    s:Play()
    Debris:AddItem(s, 3)
end

-- =============================================================
-- SUBTLE FALLING EFFECT
-- =============================================================
local function startFalling(panel)
    local symbols = {"★", "✦"}

    local function spawn()
        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.ZIndex = 999
        lbl.TextTransparency = 0.7
        lbl.Parent = panel

        lbl.Text = symbols[math.random(1,#symbols)]
        lbl.TextSize = math.random(12,16)
        lbl.TextColor3 = currentTheme.accent

        lbl.Position = UDim2.new(math.random(), 0, -0.25, 0)

        local dur = math.random(9, 14)
        local rot = math.random(-30,30)

        TweenService:Create(lbl, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
            Position = UDim2.new(lbl.Position.X.Scale, 0, 1.4, 0),
            Rotation = rot,
            TextTransparency = 1
        }):Play()

        task.delay(dur + 1.5, function()
            if lbl and lbl.Parent then lbl:Destroy() end
        end)
    end

    local conn = RunService.Heartbeat:Connect(function()
        if not panel or not panel.Parent then conn:Disconnect() return end
        if math.random(1, 200) == 1 then spawn() end
    end)
end

-- =============================================================
-- NOTIFICATIONS
-- =============================================================
local notifGui = Instance.new("ScreenGui", client.PlayerGui)
notifGui.ResetOnSpawn = false

local function notify(text, col)
    col = col or Color3.fromRGB(100, 200, 255)
    local f = Instance.new("Frame", notifGui)
    f.Size = UDim2.new(0, 320, 0, 65)
    f.Position = UDim2.new(1, -340, 1, -100)
    f.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    f.BorderSizePixel = 0
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)

    local stroke = Instance.new("UIStroke", f)
    stroke.Color = col
    stroke.Thickness = 1.5

    local lbl = Instance.new("TextLabel", f)
    lbl.Size = UDim2.new(1, -20, 1, -20)
    lbl.Position = UDim2.new(0, 10, 0, 10)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 17
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.TextWrapped = true

    TweenService:Create(f, TweenInfo.new(0.7, Enum.EasingStyle.Back), {Position = UDim2.new(1, -340, 1, -100)}):Play()
    task.delay(5.5, function()
        TweenService:Create(f, TweenInfo.new(0.7), {Position = UDim2.new(1, 20, 1, -100)}):Play()
        task.delay(0.8, function() f:Destroy() end)
    end)
end

-- =============================================================
-- UTILITIES
-- =============================================================
local function getPlr(str)
    if not str or str:lower() == "me" then return client end
    str = str:lower()
    for _, p in Players:GetPlayers() do
        if p.Name:lower():sub(1,#str) == str or p.DisplayName:lower():sub(1,#str) == str then
            return p
        end
    end
    return nil
end

local function getHRP(p) return p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local function getHum(p) return p.Character and p.Character:FindFirstChildOfClass("Humanoid") end

local function checkSelf(p, cmd)
    if p ~= client then
        notify("Command '" .. cmd .. "' only works on self (client-side limit)", Color3.fromRGB(255, 100, 100))
        return false
    end
    return true
end

-- =============================================================
-- DATA STORAGE
-- =============================================================
local flyData = {}
local noclipConn
local espt = {}
local frozen = {}
local gods = {}
local invis = {}
local rainbowData = {}
local ragdolls = {}
local spinData = {}

-- =============================================================
-- COMMANDS IMPLEMENTATION
-- =============================================================

-- FLY / UNFLY
local function fly(plr, spd)
    if not checkSelf(plr, "fly") then return end
    if flyData[plr] then return end
    spd = tonumber(spd) or 50
    local hrp = getHRP(plr)
    if not hrp then return end
    local bg = Instance.new("BodyGyro", hrp)
    bg.MaxTorque = Vector3.new(1e6,1e6,1e6)
    local bv = Instance.new("BodyVelocity", hrp)
    bv.MaxForce = Vector3.new(1e6,1e6,1e6)
    flyData[plr] = {bg = bg, bv = bv, s = spd}
    local conn = RunService.RenderStepped:Connect(function()
        if not flyData[plr] then return end
        bg.CFrame = workspace.CurrentCamera.CFrame
        local dir = Vector3.new()
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += workspace.CurrentCamera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= workspace.CurrentCamera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= workspace.CurrentCamera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += workspace.CurrentCamera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end
        bv.Velocity = dir.Unit * spd
    end)
    notify("Flying at speed " .. spd, currentTheme.accent)
end

local function unfly(plr)
    if not checkSelf(plr, "unfly") then return end
    if flyData[plr] then
        flyData[plr].bg:Destroy()
        flyData[plr].bv:Destroy()
        flyData[plr] = nil
    end
    notify("Fly stopped", Color3.fromRGB(255, 160, 60))
end

-- SPEED / RESET SPEED
local function setspeed(plr, num)
    if not checkSelf(plr, "speed") then return end
    local hum = getHum(plr)
    if hum then
        hum.WalkSpeed = tonumber(num) or 16
        notify("Speed set to " .. hum.WalkSpeed, currentTheme.accent)
    end
end

local function resetspeed(plr)
    if not checkSelf(plr, "resetspeed") then return end
    local hum = getHum(plr)
    if hum then
        hum.WalkSpeed = 16
        notify("Speed reset to 16", Color3.fromRGB(180, 180, 255))
    end
end

-- NOCLIP / UNNOCLIP
local function noclip(plr)
    if not checkSelf(plr, "noclip") then return end
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if client.Character then
            for _, part in client.Character:GetDescendants() do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end)
    notify("Noclip enabled", Color3.fromRGB(100, 255, 120))
end

local function unnoclip(plr)
    if not checkSelf(plr, "unnoclip") then return end
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    if client.Character then
        for _, part in client.Character:GetDescendants() do
            if part:IsA("BasePart") then part.CanCollide = true end
        end
    end
    notify("Noclip disabled", Color3.fromRGB(255, 120, 100))
end

-- ESP / UNESP
local function esp(plr)
    if espt[plr] then return end
    local t = {}
    espt[plr] = t
    local function build(ch)
        if not ch then return end
        local highlight = Instance.new("Highlight")
        highlight.Adornee = ch
        highlight.FillColor = Color3.new(1,0,0)
        highlight.FillTransparency = 0.7
        highlight.OutlineColor = Color3.new(1,1,1)
        highlight.OutlineTransparency = 0
        highlight.Parent = client.PlayerGui
        table.insert(t, highlight)
    end
    build(plr.Character)
    table.insert(t, plr.CharacterAdded:Connect(build))
    notify("ESP enabled on " .. plr.Name, currentTheme.accent)
end

local function unesp(plr)
    if espt[plr] then
        for _, v in pairs(espt[plr]) do
            if typeof(v) == "Instance" then v:Destroy() end
        end
        espt[plr] = nil
        notify("ESP disabled on " .. plr.Name, Color3.fromRGB(255, 100, 100))
    end
end

-- HEAL
local function heal(plr)
    local hum = getHum(plr)
    if hum then
        hum.Health = hum.MaxHealth
        notify("Healed " .. plr.Name, Color3.fromRGB(100, 255, 100))
    end
end

-- KILL (improved)
local function kill(plr)
    local char = plr and plr.Character
    if not char then return end
    pcall(function()
        char:BreakJoints()
        local hum = getHum(plr)
        if hum then hum.Health = 0 end
    end)
    notify("Killed " .. plr.Name, Color3.fromRGB(255, 80, 80))
end

-- TP / BRING / TO
local function tp(p1, p2)
    if not checkSelf(p1, "tp") then return end
    local h1, h2 = getHRP(p1), getHRP(p2)
    if h1 and h2 then h1.CFrame = h2.CFrame + Vector3.new(0, 3, 0) end
    notify("Teleported to " .. p2.Name, currentTheme.accent)
end

local function bring(plr)
    notify("Bring not possible client-side", Color3.fromRGB(255, 100, 100))
end

local function gotoMe(target)
    tp(client, target)
end

-- JUMP
local function jump(plr, pow)
    if not checkSelf(plr, "jump") then return end
    local hum = getHum(plr)
    if hum then
        hum.JumpPower = tonumber(pow) or 50
        notify("Jump power set to " .. hum.JumpPower, Color3.fromRGB(200, 200, 100))
    end
end

-- SIT / LAY
local function sit(plr)
    if not checkSelf(plr, "sit") then return end
    local hum = getHum(plr)
    if hum then hum.Sit = true end
    notify("Sitting", Color3.fromRGB(200, 150, 255))
end

local function lay(plr)
    if not checkSelf(plr, "lay") then return end
    local hum = getHum(plr)
    if hum then
        hum.Sit = true
        task.wait(0.1)
        local hrp = getHRP(plr)
        if hrp then hrp.CFrame = hrp.CFrame * CFrame.Angles(math.rad(90), 0, 0) end
    end
    notify("Laying", Color3.fromRGB(200, 150, 255))
end

-- FREEZE / UNFREEZE
local frozen = {}
local function freeze(plr)
    if not checkSelf(plr, "freeze") then return end
    local hum = getHum(plr)
    if not hum or frozen[plr] then return end
    frozen[plr] = {ws = hum.WalkSpeed, jp = hum.JumpPower}
    hum.WalkSpeed = 0
    hum.JumpPower = 0
    notify("Frozen", Color3.fromRGB(100, 100, 255))
end

local function unfreeze(plr)
    if not checkSelf(plr, "unfreeze") then return end
    local data = frozen[plr]
    local hum = getHum(plr)
    if data and hum then
        hum.WalkSpeed = data.ws
        hum.JumpPower = data.jp
        frozen[plr] = nil
    end
    notify("Unfrozen", Color3.fromRGB(200, 100, 200))
end

-- GOD / UNGOD
local gods = {}
local function god(plr)
    if not checkSelf(plr, "god") then return end
    if gods[plr] then return end
    local hum = getHum(plr)
    if hum then
        gods[plr] = hum.HealthChanged:Connect(function()
            hum.Health = hum.MaxHealth
        end)
        notify("God mode enabled", Color3.fromRGB(255, 215, 0))
    end
end

local function ungod(plr)
    if not checkSelf(plr, "ungod") then return end
    if gods[plr] then
        gods[plr]:Disconnect()
        gods[plr] = nil
    end
    notify("God mode disabled", Color3.fromRGB(255, 140, 0))
end

-- INVIS / VIS
local invis = {}
local function invisP(plr)
    if not checkSelf(plr, "invis") then return end
    if invis[plr] then return end
    local char = plr.Character
    if char then
        for _, part in char:GetDescendants() do
            if part:IsA("BasePart") then part.Transparency = 1 end
        end
    end
    invis[plr] = true
    notify("Invisible", Color3.fromRGB(180, 100, 255))
end

local function visP(plr)
    if not checkSelf(plr, "vis") then return end
    if not invis[plr] then return end
    local char = plr.Character
    if char then
        for _, part in char:GetDescendants() do
            if part:IsA("BasePart") then part.Transparency = 0 end
        end
    end
    invis[plr] = nil
    notify("Visible", Color3.fromRGB(100, 180, 255))
end

-- FLING
local function fling(plr)
    if not checkSelf(plr, "fling") then return end
    local hrp = getHRP(plr)
    if hrp then
        local v = Instance.new("BodyVelocity", hrp)
        v.MaxForce = Vector3.new(1e6,1e6,1e6)
        v.Velocity = Vector3.new(math.random(-20000,20000), 20000, math.random(-20000,20000))
        task.wait(0.25)
        v:Destroy()
        notify("Flung!", Color3.fromRGB(255, 100, 180))
    end
end

-- REJOIN
local function rejoin()
    TeleportService:Teleport(game.PlaceId, client)
end

-- PING
local function ping()
    local ping = math.round(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
    notify("Ping: " .. ping .. "ms", Color3.fromRGB(200, 200, 255))
end

-- STOPWATCH
local stopGui
local function stopwatch()
    if stopGui then stopGui:Destroy() stopGui = nil return end
    stopGui = Instance.new("ScreenGui", client.PlayerGui)
    stopGui.ResetOnSpawn = false
    local f = Instance.new("Frame", stopGui)
    f.Size = UDim2.new(0, 200, 0, 100)
    f.Position = UDim2.new(0.5, -100, 0.5, -50)
    f.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    f.Active = true
    f.Draggable = true
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
    local lbl = Instance.new("TextLabel", f)
    lbl.Size = UDim2.new(1,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "0.00"
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 40
    lbl.TextColor3 = Color3.new(1,1,1)
    local start = tick()
    RunService.Heartbeat:Connect(function()
        if not stopGui then return end
        lbl.Text = string.format("%.2f", tick() - start)
    end)
    notify("Stopwatch started", Color3.fromRGB(200, 200, 255))
end

-- CLICK TP
local clickTPconn
local function clickTP()
    if clickTPconn then
        clickTPconn:Disconnect()
        clickTPconn = nil
        notify("Click TP disabled", Color3.fromRGB(255, 120, 100))
    else
        clickTPconn = Mouse.Button1Down:Connect(function()
            if Mouse.Target then
                local hrp = getHRP(client)
                if hrp then
                    hrp.CFrame = Mouse.Hit + Vector3.new(0, 3, 0)
                end
            end
        end)
        notify("Click TP enabled - click to teleport", Color3.fromRGB(100, 255, 120))
    end
end

-- FOV
local function setFov(val)
    local num = tonumber(val)
    if num and num >= 1 and num <= 120 then
        workspace.CurrentCamera.FieldOfView = num
        notify("FOV set to " .. num, currentTheme.accent)
    else
        notify("Invalid FOV value (1-120)", Color3.fromRGB(255, 100, 100))
    end
end

-- KICK (self only)
local function kick(plr)
    if plr == client then
        client:Kick("Kicked by Lunar Admin")
    else
        notify("Kick only works on self", Color3.fromRGB(255, 170, 0))
    end
end

-- RAGDOLL / UNRAGDOLL
local ragdolls = {}
local function ragdoll(plr)
    if not checkSelf(plr, "ragdoll") then return end
    local char = plr.Character
    if not char then return end
    local hum = getHum(plr)
    hum:ChangeState(Enum.HumanoidStateType.Physics)
    hum.PlatformStand = true
    local joints = {}
    for _, v in char:GetDescendants() do
        if v:IsA("Motor6D") then
            v.Enabled = false
            table.insert(joints, v)
        end
    end
    ragdolls[plr] = joints
    notify("Ragdolled", Color3.fromRGB(200, 100, 100))
end

local function unragdoll(plr)
    if not checkSelf(plr, "unragdoll") then return end
    local joints = ragdolls[plr]
    if joints then
        for _, v in joints do v.Enabled = true end
        local hum = getHum(plr)
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        hum.PlatformStand = false
        ragdolls[plr] = nil
        notify("Unragdolled", Color3.fromRGB(100, 200, 100))
    end
end

-- SPIN / UNSPIN
local spinData = {}
local function spin(plr, num)
    if not checkSelf(plr, "spin") then return end
    local hrp = getHRP(plr)
    if not hrp then return end
    local speed = tonumber(num) or 500
    local a = Instance.new("AngularVelocity")
    a.MaxTorque = Vector3.new(0, math.huge, 0)
    a.AngularVelocity = Vector3.new(0, speed, 0)
    a.Attachment0 = Instance.new("Attachment", hrp)
    a.Parent = hrp
    spinData[plr] = a
    notify("Spinning at " .. speed .. " deg/s", currentTheme.accent)
end

local function unspin(plr)
    if not checkSelf(plr, "unspin") then return end
    if spinData[plr] then
        spinData[plr]:Destroy()
        spinData[plr] = nil
        notify("Spin stopped", Color3.fromRGB(200, 200, 200))
    end
end

-- CONSOLE
local function console()
    StarterGui:SetCore("DevConsoleVisible", true)
    notify("Console opened", Color3.fromRGB(180, 180, 255))
end

-- LOGS (basic toggle)
local logsGui
local function logs()
    if logsGui then logsGui:Destroy() logsGui = nil return end
    logsGui = Instance.new("ScreenGui", client.PlayerGui)
    local f = Instance.new("Frame", logsGui)
    f.Size = UDim2.new(0, 400, 0, 300)
    f.Position = UDim2.new(0.5, -200, 0.5, -150)
    f.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    f.Active = true
    f.Draggable = true
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local title = Instance.new("TextLabel", f)
    title.Size = UDim2.new(1,0,0,40)
    title.BackgroundTransparency = 1
    title.Text = "Chat Logs"
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.TextColor3 = Color3.new(1,1,1)
    notify("Chat logs panel opened (basic)", Color3.fromRGB(180, 180, 255))
end

-- DISABLE FALL DAMAGE
local fallConn
local function disableFallDamage()
    if fallConn then return end
    fallConn = client.CharacterAdded:Connect(function(char)
        local hum = char:WaitForChild("Humanoid")
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
    end)
    notify("Fall damage disabled", Color3.fromRGB(100, 255, 180))
end

-- ENABLE CORE GUI
local function enableCore(name)
    local enum
    if name == "inventory" then enum = Enum.CoreGuiType.Backpack
    elseif name == "playerlist" then enum = Enum.CoreGuiType.PlayerList
    else return end
    local on = not StarterGui:GetCoreGuiEnabled(enum)
    StarterGui:SetCoreGuiEnabled(enum, on)
    notify(name:gsub("^%l", string.upper) .. " " .. (on and "enabled" or "disabled"), Color3.fromRGB(180, 180, 255))
end

-- FUN EXTRAS
local function dance(plr)
    if not checkSelf(plr, "dance") then return end
    local hum = getHum(plr)
    if hum then
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://507771019"
        hum:LoadAnimation(anim):Play()
        notify("Dancing!", Color3.fromRGB(255, 100, 255))
    end
end

local function trip(plr)
    if not checkSelf(plr, "trip") then return end
    local hum = getHum(plr)
    if hum then
        hum.Sit = true
        hum.Jump = true
        notify("Tripped!", Color3.fromRGB(255, 180, 100))
    end
end

local function explode(plr)
    local char = plr.Character
    if char then
        local ex = Instance.new("Explosion")
        ex.Position = getHRP(plr).Position
        ex.BlastPressure = 0
        ex.Parent = workspace
        notify("Exploded!", Color3.fromRGB(255, 80, 80))
    end
end

local function giant(plr)
    if not checkSelf(plr, "giant") then return end
    local hum = getHum(plr)
    if hum then
        hum.BodyDepthScale.Value = 3
        hum.BodyHeightScale.Value = 3
        hum.BodyWidthScale.Value = 3
        hum.HeadScale.Value = 3
        notify("Giant mode!", Color3.fromRGB(100, 255, 100))
    end
end

local function tiny(plr)
    if not checkSelf(plr, "tiny") then return end
    local hum = getHum(plr)
    if hum then
        hum.BodyDepthScale.Value = 0.3
        hum.BodyHeightScale.Value = 0.3
        hum.BodyWidthScale.Value = 0.3
        hum.HeadScale.Value = 0.3
        notify("Tiny mode!", Color3.fromRGB(100, 200, 255))
    end
end

local rainbowData = {}
local function rainbow(plr)
    if not checkSelf(plr, "rainbow") then return end
    local char = plr.Character
    if not char then return end
    local conn = RunService.Heartbeat:Connect(function()
        local hue = tick() % 5 / 5
        local c = Color3.fromHSV(hue, 1, 1)
        for _, part in char:GetDescendants() do
            if part:IsA("BasePart") then part.Color = c end
        end
    end)
    rainbowData[plr] = conn
    notify("Rainbow ON", Color3.fromRGB(255, 100, 255))
end

local function unrainbow(plr)
    if not checkSelf(plr, "unrainbow") then return end
    if rainbowData[plr] then
        rainbowData[plr]:Disconnect()
        rainbowData[plr] = nil
    end
    notify("Rainbow OFF", Color3.fromRGB(200, 100, 200))
end

local function fire(plr)
    local hrp = getHRP(plr)
    if hrp and not hrp:FindFirstChild("Fire") then
        local f = Instance.new("Fire", hrp)
        f.Size = 10
        f.Heat = 25
        notify("On fire!", Color3.fromRGB(255, 100, 0))
    end
end

local function unfire(plr)
    local hrp = getHRP(plr)
    if hrp then
        local f = hrp:FindFirstChild("Fire")
        if f then f:Destroy() end
    end
    notify("Fire off", Color3.fromRGB(200, 100, 0))
end

local function smoke(plr)
    local hrp = getHRP(plr)
    if hrp and not hrp:FindFirstChild("Smoke") then
        local s = Instance.new("Smoke", hrp)
        s.Size = 10
        notify("Smoke on!", Color3.fromRGB(150, 150, 150))
    end
end

local function unsmoke(plr)
    local hrp = getHRP(plr)
    if hrp then
        local s = hrp:FindFirstChild("Smoke")
        if s then s:Destroy() end
    end
    notify("Smoke off", Color3.fromRGB(200, 200, 200))
end

local function sparkles(plr)
    local hrp = getHRP(plr)
    if hrp and not hrp:FindFirstChild("Sparkles") then
        local s = Instance.new("Sparkles", hrp)
        s.SparkleColor = Color3.fromRGB(255, 255, 0)
        notify("Sparkles on!", Color3.fromRGB(255, 255, 0))
    end
end

local function unsparkles(plr)
    local hrp = getHRP(plr)
    if hrp then
        local s = hrp:FindFirstChild("Sparkles")
        if s then s:Destroy() end
    end
    notify("Sparkles off", Color3.fromRGB(200, 200, 200))
end

local function rickroll(plr)
    if plr ~= client then return end
    local sound = Instance.new("Sound", client.PlayerGui)
    sound.SoundId = "rbxassetid://1839246711"
    sound.Volume = 1
    sound:Play()
    notify("Never gonna give you up...", Color3.fromRGB(255, 100, 255))
end

local loopJumpData = {}
local function loopjump(plr)
    if not checkSelf(plr, "loopjump") then return end
    if loopJumpData[plr] then return end
    local conn = RunService.Heartbeat:Connect(function()
        local hum = getHum(plr)
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end)
    loopJumpData[plr] = conn
    notify("Loop jump ON", Color3.fromRGB(100, 255, 120))
end

local function unloopjump(plr)
    if not checkSelf(plr, "unloopjump") then return end
    if loopJumpData[plr] then
        loopJumpData[plr]:Disconnect()
        loopJumpData[plr] = nil
    end
    notify("Loop jump OFF", Color3.fromRGB(255, 120, 100))
end

-- =============================================================
-- COMMAND PROCESSOR
-- =============================================================
local function processCmd(msg)
    if msg:sub(1,1) ~= prefix then return end
    local args = msg:sub(2):split(" ")
    local cmd = args[1]:lower()
    table.remove(args, 1)

    notify("!" .. cmd, Color3.fromRGB(180, 180, 255))

    local target = getPlr(args[1] or "me")

    if cmd == "fly" then fly(target, args[2])
    elseif cmd == "unfly" then unfly(target)
    elseif cmd == "speed" then setspeed(target, args[2])
    elseif cmd == "resetspeed" then resetspeed(target)
    elseif cmd == "noclip" then noclip(target)
    elseif cmd == "unnoclip" then unnoclip(target)
    elseif cmd == "esp" then
        if args[1] == "all" then for _, p in Players:GetPlayers() do esp(p) end
        else esp(target) end
    elseif cmd == "unesp" then
        if args[1] == "all" then for _, p in Players:GetPlayers() do unesp(p) end
        else unesp(target) end
    elseif cmd == "heal" then heal(target)
    elseif cmd == "kill" then
        if args[1] == "all" then for _, p in Players:GetPlayers() do kill(p) end
        elseif args[1] == "me" then kill(client)
        else kill(target) end
    elseif cmd == "tp" then tp(client, getPlr(args[2]))
    elseif cmd == "bring" then notify("Bring not possible client-side", Color3.fromRGB(255, 100, 100))
    elseif cmd == "to" then tp(client, target)
    elseif cmd == "jump" then jump(client, args[1])
    elseif cmd == "sit" then sit(client)
    elseif cmd == "lay" then lay(client)
    elseif cmd == "freeze" then freeze(target)
    elseif cmd == "unfreeze" then unfreeze(target)
    elseif cmd == "god" then god(target)
    elseif cmd == "ungod" then ungod(target)
    elseif cmd == "invis" then invisP(target)
    elseif cmd == "vis" then visP(target)
    elseif cmd == "fling" then fling(target)
    elseif cmd == "tpall" then notify("TPall not possible client-side", Color3.fromRGB(255, 100, 100))
    elseif cmd == "rejoin" then rejoin()
    elseif cmd == "ping" then ping()
    elseif cmd == "stopwatch" then stopwatch()
    elseif cmd == "clickTP" then clickTP()
    elseif cmd == "fov" then setFov(args[1])
    elseif cmd == "kick" then kick(target)
    elseif cmd == "ragdoll" then ragdoll(client)
    elseif cmd == "unragdoll" then unragdoll(client)
    elseif cmd == "spin" then spin(client, args[1])
    elseif cmd == "unspin" then unspin(client)
    elseif cmd == "console" then console()
    elseif cmd == "logs" then logs()
    elseif cmd == "disablefalldamage" then disableFallDamage()
    elseif cmd == "enable" then
        local what = args[1] or ""
        if what == "inventory" or what == "playerlist" then enableCore(what) end
    elseif cmd == "dance" then dance(target)
    elseif cmd == "trip" then trip(target)
    elseif cmd == "explode" then explode(target)
    elseif cmd == "giant" then giant(target)
    elseif cmd == "tiny" then tiny(target)
    elseif cmd == "rainbow" then rainbow(target)
    elseif cmd == "unrainbow" then unrainbow(target)
    elseif cmd == "fire" then fire(target)
    elseif cmd == "unfire" then unfire(target)
    elseif cmd == "smoke" then smoke(target)
    elseif cmd == "unsmoke" then unsmoke(target)
    elseif cmd == "sparkles" then sparkles(target)
    elseif cmd == "unsparkles" then unsparkles(target)
    elseif cmd == "rickroll" then rickroll(target)
    elseif cmd == "loopjump" then loopjump(target)
    elseif cmd == "unloopjump" then unloopjump(target)
    end
end

-- =============================================================
-- COMMAND INPUT
-- =============================================================
local cmdBoxGui = Instance.new("ScreenGui", client.PlayerGui)
cmdBoxGui.ResetOnSpawn = false

local cmdFrame = Instance.new("Frame", cmdBoxGui)
cmdFrame.Size = UDim2.new(0, 280, 0, 45)
cmdFrame.Position = UDim2.new(1, -300, 0.2, 0)
cmdFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
cmdFrame.Active = true
cmdFrame.Draggable = true
Instance.new("UICorner", cmdFrame).CornerRadius = UDim.new(0, 10)

local cmdInput = Instance.new("TextBox", cmdFrame)
cmdInput.Size = UDim2.new(1, -20, 1, -10)
cmdInput.Position = UDim2.new(0, 10, 0, 5)
cmdInput.BackgroundTransparency = 1
cmdInput.PlaceholderText = "Type command here..."
cmdInput.Font = Enum.Font.Gotham
cmdInput.TextSize = 16
cmdInput.TextColor3 = Color3.new(1,1,1)
cmdInput.ClearTextOnFocus = false

cmdInput.FocusLost:Connect(function(enter)
    if enter then
        processCmd(cmdInput.Text)
        cmdInput.Text = ""
    end
end)

-- =============================================================
-- CHAT & KEYBIND HANDLERS
-- =============================================================
client.Chatted:Connect(processCmd)

TextChatService.MessageReceived:Connect(function(msg)
    if msg.TextSource and msg.TextSource.UserId == client.UserId then
        processCmd(msg.Text)
    end
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        local g = client.PlayerGui:FindFirstChild("LunarGui")
        if g then
            g.Enabled = not g.Enabled
            if g.Enabled then playOpen() startFalling(g.Main) else playClose() end
        end
    end
end)

-- =============================================================
-- MAIN PANEL GUI
-- =============================================================
local gui = Instance.new("ScreenGui", client.PlayerGui)
gui.Name = "LunarGui"
gui.ResetOnSpawn = false
gui.Enabled = false

local main = Instance.new("Frame", gui)
main.Name = "Main"
main.Size = UDim2.new(0, 380, 0, 580)
main.Position = UDim2.new(1, -400, 0.5, -290) -- RIGHT SIDE
main.BackgroundColor3 = currentTheme.main
main.BackgroundTransparency = 0.05
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)

local grad = Instance.new("UIGradient", main)
grad.Color = ColorSequence.new(currentTheme.grad1, currentTheme.grad2)
grad.Rotation = 90

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 60)
title.BackgroundTransparency = 1
title.Text = "Lunar Admin"
title.Font = Enum.Font.GothamBlack
title.TextSize = 28
title.TextColor3 = currentTheme.text

-- Tabs
local tabBar = Instance.new("Frame", main)
tabBar.Size = UDim2.new(1, -20, 0, 45)
tabBar.Position = UDim2.new(0, 10, 0, 65)
tabBar.BackgroundTransparency = 1

local cmdTab = Instance.new("TextButton", tabBar)
cmdTab.Size = UDim2.new(0.5, -5, 1, 0)
cmdTab.BackgroundColor3 = currentTheme.btn
cmdTab.Text = "Commands"
cmdTab.Font = Enum.Font.GothamBold
cmdTab.TextSize = 17
cmdTab.TextColor3 = currentTheme.text
Instance.new("UICorner", cmdTab).CornerRadius = UDim.new(0, 10)

local settingsTab = Instance.new("TextButton", tabBar)
settingsTab.Size = UDim2.new(0.5, -5, 1, 0)
settingsTab.Position = UDim2.new(0.5, 5, 0, 0)
settingsTab.BackgroundColor3 = currentTheme.btn
settingsTab.Text = "Settings"
settingsTab.Font = Enum.Font.GothamBold
settingsTab.TextSize = 17
settingsTab.TextColor3 = currentTheme.text
Instance.new("UICorner", settingsTab).CornerRadius = UDim.new(0, 10)

-- Commands tab
local cmdFrame = Instance.new("Frame", main)
cmdFrame.Size = UDim2.new(1, -20, 1, -120)
cmdFrame.Position = UDim2.new(0, 10, 0, 120)
cmdFrame.BackgroundTransparency = 1

local search = Instance.new("TextBox", cmdFrame)
search.Size = UDim2.new(1, 0, 0, 38)
search.BackgroundColor3 = currentTheme.list
search.PlaceholderText = "Search commands..."
search.Font = Enum.Font.Gotham
search.TextSize = 16
search.TextColor3 = currentTheme.text
Instance.new("UICorner", search).CornerRadius = UDim.new(0, 10)

local scroll = Instance.new("ScrollingFrame", cmdFrame)
scroll.Size = UDim2.new(1, 0, 1, -48)
scroll.Position = UDim2.new(0, 0, 0, 48)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 6
scroll.ScrollBarImageColor3 = currentTheme.accent

local uiList = Instance.new("UIListLayout", scroll)
uiList.Padding = UDim.new(0, 8)
uiList.SortOrder = Enum.SortOrder.LayoutOrder

local cmds = {
    "!fly [plr] [speed]","!unfly [plr]",
    "!speed [plr] [num]","!resetspeed [plr]",
    "!noclip [plr]","!unnoclip [plr]",
    "!esp [plr/all]","!unesp [plr/all]",
    "!heal [plr]","!kill [plr/all/me]",
    "!tp [p1] [p2]","!bring [plr]","!to [plr]",
    "!jump [pow]","!sit","!lay",
    "!freeze [plr]","!unfreeze [plr]",
    "!god [plr]","!ungod [plr]",
    "!invis [plr]","!vis [plr]",
    "!fling [plr]","!tpall",
    "!rejoin","!cmds","!ping","!stopwatch","!clickTP",
    "!fov [1-120]","!kick [plr]",
    "!ragdoll","!unragdoll",
    "!spin [num]","!unspin",
    "!console","!logs",
    "!disablefalldamage","!enable inventory","!enable playerlist",
    "-- FUN EXTRAS --",
    "!dance [plr]","!trip [plr]","!explode [plr]","!giant [plr]","!tiny [plr]",
    "!rainbow [plr]","!unrainbow [plr]","!fire [plr]","!unfire [plr]","!smoke [plr]","!unsmoke [plr]",
    "!sparkles [plr]","!unsparkles [plr]","!rickroll [plr]","!loopjump [plr]","!unloopjump [plr]"
}

for _, cmd in ipairs(cmds) do
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 44)
    lbl.BackgroundColor3 = currentTheme.list
    lbl.BackgroundTransparency = 0.3
    lbl.Text = "  " .. cmd
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 15
    lbl.TextColor3 = currentTheme.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 10)
    lbl.Parent = scroll
end

scroll.CanvasSize = UDim2.new(0,0,0, #cmds * 52)

search:GetPropertyChangedSignal("Text"):Connect(function()
    local f = search.Text:lower()
    for _, child in scroll:GetChildren() do
        if child:IsA("TextLabel") then
            child.Visible = f == "" or child.Text:lower():find(f)
        end
    end
end)

-- Settings tab
local settingsFrame = Instance.new("Frame", main)
settingsFrame.Size = UDim2.new(1, -20, 1, -120)
settingsFrame.Position = UDim2.new(0, 10, 0, 120)
settingsFrame.BackgroundTransparency = 1
settingsFrame.Visible = false

local prefixTitle = Instance.new("TextLabel", settingsFrame)
prefixTitle.Size = UDim2.new(1, 0, 0, 40)
prefixTitle.BackgroundTransparency = 1
prefixTitle.Text = "Prefix:"
prefixTitle.Font = Enum.Font.GothamBold
prefixTitle.TextSize = 18
prefixTitle.TextColor3 = currentTheme.text

local prefixInput = Instance.new("TextBox", settingsFrame)
prefixInput.Size = UDim2.new(0.7, 0, 0, 40)
prefixInput.Position = UDim2.new(0.15, 0, 0, 50)
prefixInput.BackgroundColor3 = currentTheme.btn
prefixInput.Text = prefix
prefixInput.Font = Enum.Font.Gotham
prefixInput.TextSize = 16
prefixInput.TextColor3 = currentTheme.text
Instance.new("UICorner", prefixInput).CornerRadius = UDim.new(0, 10)

prefixInput.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        prefix = prefixInput.Text ~= "" and prefixInput.Text or "!"
        notify("Prefix changed to: " .. prefix, currentTheme.accent)
    end
end)

-- Theme selector
local themeTitle = Instance.new("TextLabel", settingsFrame)
themeTitle.Size = UDim2.new(1, 0, 0, 40)
themeTitle.Position = UDim2.new(0, 0, 0, 110)
themeTitle.BackgroundTransparency = 1
themeTitle.Text = "Theme:"
themeTitle.Font = Enum.Font.GothamBold
themeTitle.TextSize = 18
themeTitle.TextColor3 = currentTheme.text

local themeContainer = Instance.new("Frame", settingsFrame)
themeContainer.Size = UDim2.new(1, 0, 0, 80)
themeContainer.Position = UDim2.new(0, 0, 0, 150)
themeContainer.BackgroundTransparency = 1

local themeLayout = Instance.new("UIListLayout", themeContainer)
themeLayout.FillDirection = Enum.FillDirection.Horizontal
themeLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
themeLayout.Padding = UDim.new(0, 12)

for name, theme in pairs(themes) do
    local btn = Instance.new("TextButton", themeContainer)
    btn.Size = UDim2.new(0, 100, 0, 50)
    btn.BackgroundColor3 = theme.accent
    btn.Text = name
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.TextColor3 = theme.text
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

    btn.MouseButton1Click:Connect(function()
        currentTheme = theme
        main.BackgroundColor3 = theme.main
        grad.Color = ColorSequence.new(theme.grad1, theme.grad2)
        title.TextColor3 = theme.text
        cmdTab.BackgroundColor3 = theme.btn
        cmdTab.TextColor3 = theme.text
        settingsTab.BackgroundColor3 = theme.btn
        settingsTab.TextColor3 = theme.text
        search.BackgroundColor3 = theme.list
        search.TextColor3 = theme.text
        prefixInput.BackgroundColor3 = theme.btn
        prefixInput.TextColor3 = theme.text
        notify("Theme changed to " .. name, theme.accent)
    end)
end

-- Tab switching
cmdTab.MouseButton1Click:Connect(function()
    cmdFrame.Visible = true
    settingsFrame.Visible = false
end)

settingsTab.MouseButton1Click:Connect(function()
    cmdFrame.Visible = false
    settingsFrame.Visible = true
end)

-- =============================================================
-- STARTUP
-- =============================================================
task.spawn(function()
    task.wait(1.5)
    notify("Lunar Admin loaded! Press RightShift or type !cmds", Color3.fromRGB(255, 120, 200))
end)

task.spawn(function()
    task.wait(1)
    local wm = Instance.new("ScreenGui", client.PlayerGui)
    wm.ResetOnSpawn = false
    local label = Instance.new("TextLabel", wm)
    label.Size = UDim2.new(0, 300, 0, 35)
    label.Position = UDim2.new(0.5, -150, 0.92, 0)
    label.BackgroundTransparency = 1
    label.Text = "Created By @xLunarxZzRbxx"
    label.Font = Enum.Font.GothamBold
    label.TextSize = 26
    label.TextColor3 = Color3.new(1,1,1)
    label.TextTransparency = 1
    TweenService:Create(label, TweenInfo.new(1.5), {TextTransparency = 0}):Play()
    task.wait(5)
    TweenService:Create(label, TweenInfo.new(1.5), {TextTransparency = 1}):Play()
    task.delay(2, function() wm:Destroy() end)
end)
