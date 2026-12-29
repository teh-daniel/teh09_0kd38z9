local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "TeungHeui chưa init")

local Player = TH.Player
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke

local OpPage = TH.CreatePage("Op")
local tOp = Themes[TH.currentTheme]

local OpHeader = Instance.new("TextLabel")
OpHeader.Size = UDim2.new(1, 0, 0, 20)
OpHeader.BackgroundTransparency = 1
OpHeader.Text = "💎  OP"
OpHeader.TextColor3 = tOp.accent
OpHeader.Font = Enum.Font.GothamBold
OpHeader.TextSize = 12
OpHeader.TextXAlignment = Enum.TextXAlignment.Left
OpHeader.ZIndex = 5
OpHeader.Parent = OpPage
OpHeader.LayoutOrder = 1

local OpStatus = Instance.new("TextLabel")
OpStatus.Name = "OpStatus"
OpStatus.Size = UDim2.new(1, 0, 0, 16)
OpStatus.BackgroundTransparency = 1
OpStatus.Text = ""
OpStatus.TextColor3 = tOp.subText or Color3.fromRGB(180,180,180)
OpStatus.Font = Enum.Font.Gotham
OpStatus.TextSize = 10
OpStatus.TextXAlignment = Enum.TextXAlignment.Left
OpStatus.ZIndex = 5
OpStatus.Parent = OpPage
OpStatus.LayoutOrder = 4

local OpLoveRow = Instance.new("Frame")
OpLoveRow.Size = UDim2.new(1, 0, 0, 34)
OpLoveRow.BackgroundColor3 = tOp.elementBackground
OpLoveRow.BackgroundTransparency = 0.3
OpLoveRow.BorderSizePixel = 0
OpLoveRow.ZIndex = 5
OpLoveRow.Parent = OpPage
OpLoveRow.LayoutOrder = 3
addCorner(OpLoveRow, 6)
local OpLoveStroke = addStroke(OpLoveRow, tOp.elementStroke, 1, 0.4)

local OpLoveBtn = Instance.new("TextButton")
OpLoveBtn.Size = UDim2.new(1, 0, 1, 0)
OpLoveBtn.BackgroundTransparency = 1
OpLoveBtn.Text = ""
OpLoveBtn.TextColor3 = tOp.accent
OpLoveBtn.Font = Enum.Font.GothamBold
OpLoveBtn.TextSize = 11
OpLoveBtn.BorderSizePixel = 0
OpLoveBtn.AutoButtonColor = false
OpLoveBtn.Active = true
OpLoveBtn.ZIndex = 6
OpLoveBtn.Parent = OpLoveRow

local OpLoveContent = Instance.new("Frame")
OpLoveContent.Size = UDim2.new(0, 0, 1, 0)
OpLoveContent.Position = UDim2.new(0.5, 0, 0, 0)
OpLoveContent.AnchorPoint = Vector2.new(0.5, 0)
OpLoveContent.BackgroundTransparency = 1
OpLoveContent.ZIndex = 7
OpLoveContent.Parent = OpLoveBtn

local OpLoveIcon = Instance.new("ImageLabel")
OpLoveIcon.Size = UDim2.new(0, 24, 0, 24)
OpLoveIcon.Position = UDim2.new(0, 0, 0.5, 0)
OpLoveIcon.AnchorPoint = Vector2.new(0, 0.5)
OpLoveIcon.BackgroundTransparency = 1
OpLoveIcon.Image = "rbxassetid://18208773981"
OpLoveIcon.ZIndex = 8
OpLoveIcon.Parent = OpLoveContent

local OpLoveText = Instance.new("TextLabel")
OpLoveText.Size = UDim2.new(0, 0, 1, 0)
OpLoveText.Position = UDim2.new(0, 28, 0, 0)
OpLoveText.BackgroundTransparency = 1
OpLoveText.Text = "Get Loveboard"
OpLoveText.TextColor3 = tOp.accent
OpLoveText.Font = Enum.Font.GothamBold
OpLoveText.TextSize = 11
OpLoveText.TextXAlignment = Enum.TextXAlignment.Left
OpLoveText.ZIndex = 8
OpLoveText.Parent = OpLoveContent

local function UpdateContentSize()
    OpLoveText.Size = UDim2.new(0, OpLoveText.TextBounds.X, 1, 0)
    OpLoveContent.Size = UDim2.new(0, 28 + OpLoveText.TextBounds.X, 1, 0)
end
UpdateContentSize()
OpLoveText:GetPropertyChangedSignal("TextBounds"):Connect(UpdateContentSize)

local shimmerConn
local function StartShimmer()
    if shimmerConn then shimmerConn:Disconnect() end
    local angle = 0
    local rotating = false
    local nextShimmer = os.clock() + math.random(2, 5)
    shimmerConn = game:GetService("RunService").RenderStepped:Connect(function()
        local now = os.clock()
        if now >= nextShimmer and not rotating then
            rotating = true
            angle = 0
            nextShimmer = now + math.random(2, 5)
        end
        if rotating then
            angle = angle + 0.15
            OpLoveIcon.Rotation = math.sin(angle * 2) * 14
            if angle > math.pi * 2 then
                angle = 0
                rotating = false
                OpLoveIcon.Rotation = 0
            end
        else
            OpLoveIcon.Rotation = 0
        end
    end)
end
StartShimmer()

local function InstallBoardSpy()
    if _G.__LBSpyActive then
        return
    end
    _G.__LBSpyActive = true

    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local UserInputService = game:GetService("UserInputService")
    local lp = Players.LocalPlayer

    local original
    local enabled = true
    local allowed = { GetBoard = true, SetBoard = true }
    local seen = {}
    local lastLog = 0

    local function logRemote(remote, method, args)
        if not enabled then return end
        local now = os.clock()
        if now - lastLog < 0.01 then return end
        lastLog = now
        local name = remote.Name
        if not allowed[name] then return end
        local info = {}
        pcall(function()
            for i, v in ipairs(args) do
                if typeof(v) == "Instance" then
                    info[i] = v:GetFullName()
                elseif typeof(v) == "string" or typeof(v) == "number" or typeof(v) == "boolean" then
                    info[i] = tostring(v)
                else
                    info[i] = typeof(v)
                end
            end
        end)
        local key = name .. ":" .. method
        seen[key] = (seen[key] or 0) + 1
        if seen[key] <= 5 then
            print(("[LBSpy] %s:%s(%s)"):format(name, method, table.concat(info, ", ")))
        end
    end

    local function hookNamecall(...)
        local remote = ...
        if typeof(remote) == "Instance" then
            local method = getnamecallmethod()
            if method == "FireServer" or method == "InvokeServer" then
                if allowed[remote.Name] then
                    local args = { select(2, ...) }
                    task.spawn(logRemote, remote, method, args)
                end
            end
        end
        return original(...)
    end

    local remoteEvent = Instance.new("RemoteEvent")
    local remoteFunction = Instance.new("RemoteFunction")
    local originalFire = remoteEvent.FireServer
    local originalInvoke = remoteFunction.InvokeServer

    local function hookFireServer(...)
        local remote = ...
        if typeof(remote) == "Instance" and allowed[remote.Name] then
            local args = { select(2, ...) }
            task.spawn(logRemote, remote, "FireServer", args)
        end
        return originalFire(...)
    end

    local function hookInvokeServer(...)
        local remote = ...
        if typeof(remote) == "Instance" and allowed[remote.Name] then
            local args = { select(2, ...) }
            task.spawn(logRemote, remote, "InvokeServer", args)
        end
        return originalInvoke(...)
    end

    if hookmetamethod then
        original = hookmetamethod(game, "__namecall", hookNamecall)
    else
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        original = mt.__namecall
        mt.__namecall = newcclosure(hookNamecall)
        setreadonly(mt, true)
    end

    hookfunction(remoteEvent.FireServer, newcclosure(hookFireServer))
    hookfunction(remoteFunction.InvokeServer, newcclosure(hookInvokeServer))

    UserInputService.InputBegan:Connect(function(ip, gp)
        if gp then return end
        if ip.KeyCode == Enum.KeyCode.F9 then
            enabled = not enabled
            print("[LBSpy] " .. (enabled and "ON" or "OFF"))
        end
    end)

    task.spawn(function()
        local Net = ReplicatedStorage:FindFirstChild("Modules")
        Net = Net and Net:FindFirstChild("Net")
        if not Net then return end
        local ok, net = pcall(require, Net)
        if not ok or type(net) ~= "table" then return end
        local ok2, ev = pcall(function()
            return net:RemoteEvent("SetBoard")
        end)
        if not ok2 or not ev then return end
        ev.OnClientEvent:Connect(function(board)
            if board then
                print("[LBSpy] SetBoard -> " .. (typeof(board) == "Instance" and board:GetFullName() or tostring(board)))
            else
                print("[LBSpy] SetBoard -> nil")
            end
        end)
    end)
end

local function RunLoveboard()
    local rp = game:GetService("ReplicatedStorage")
    local cs = game:GetService("CollectionService")
    local pl = game:GetService("Players")
    local uis = game:GetService("UserInputService")
    local tws = game:GetService("TweenService")
    local rvs = game:GetService("RunService")
    local lp = pl.LocalPlayer

    local CFG = {
        nm = "Loveboard",
        mi = "rbxassetid://18184084442",
        ti = "rbxassetid://18184084505",
        ms = Vector3.new(1.270, 0.930, 1.310),
        bs = Vector3.new(1.270, 0.930, 1.310),
        mt = Enum.Material.Plastic,
        cl = Color3.fromRGB(163, 162, 165),
        hp = Vector3.new(0.1729, 0.1216, 0.0832),
        hr = Vector3.new(-89.65, 0.69, -92.42),
        sk = "Neon Heart Hoverboard",
        oy = -2.75,
        lx = 0,
        lz = -0.15,
        jm = 60,
        ry = math.rad(90),
        sd = "rbxassetid://9125986205",
    }

    local LoveboardRide = nil
    pcall(function()
        local shared = rp:FindFirstChild("Shared")
        local ride = shared and shared:FindFirstChild("LoveboardRide")
        if ride then
            LoveboardRide = require(ride)
        end
    end)

    if not workspace:FindFirstChild("Characters") then
        local f = Instance.new("Folder")
        f.Name = "Characters"
        f.Parent = workspace
    end

    if not workspace:FindFirstChild("Debris") then
        local f = Instance.new("Folder")
        f.Name = "Debris"
        f.Parent = workspace
    end

    local bmd = nil
    local cur = nil
    local htl = nil
    local snd = nil
    local trn = {}
    local realFx = nil
    local animatorRef = nil
    local idleTrack = nil
    local rideTrack = nil
    local animCheckNext = 0
    local Client = nil
    local rpd = false
    local wired = {}
    local gameBoard = nil
    local setBoardConn = nil
    local boardMounted = false

    local function NSQ(points)
        local kps = {}
        for _, p in ipairs(points) do
            table.insert(kps, NumberSequenceKeypoint.new(p[1], p[2]))
        end
        return NumberSequence.new(kps)
    end

    local function CSQ(r, g, b)
        return ColorSequence.new(Color3.fromRGB(r, g, b))
    end

    local function CLN(root)
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
                d:Destroy()
            elseif d:IsA("BodyMover") or d:IsA("AlignOrientation") or d:IsA("AlignPosition") or d:IsA("VectorForce") or d:IsA("LinearVelocity") or d:IsA("Torque") then
                d:Destroy()
            elseif d:IsA("WeldConstraint") or d:IsA("Weld") or d:IsA("Motor6D") or d:IsA("Snap") then
                local p0 = d.Part0
                local p1 = d.Part1
                if not (p0 and p1 and p0:IsDescendantOf(root) and p1:IsDescendantOf(root)) then
                    d:Destroy()
                end
            end
        end
    end

    local function MSH()
        local h = Instance.new("MeshPart")
        h.Name = "Base"
        h.Size = CFG.bs
        h.Material = CFG.mt
        h.Color = CFG.cl
        h.Anchored = false
        h.CanCollide = false
        h.Massless = true
        h.Transparency = 0
        local ok = pcall(function()
            h.MeshContent = Content.fromUri(CFG.mi)
            h.TextureContent = Content.fromUri(CFG.ti)
        end)
        if not ok then
            pcall(function()
                h.MeshId = CFG.mi
                h.TextureID = CFG.ti
            end)
        end
        pcall(function()
            h.MeshSize = CFG.ms
        end)
        return h
    end

    local function FBP()
        local exe = rp:FindFirstChild("exe_storage")
        local tools = exe and exe:FindFirstChild("tools")
        if tools then
            for _, c in ipairs(tools:GetChildren()) do
                if c:IsA("Tool") and ((c:GetAttribute("ToolName") == "Loveboard") or (c.Name:lower() == "loveboard")) then
                    local h = c:FindFirstChild("Handle")
                    if not (h and h:IsA("BasePart")) then
                        h = c:FindFirstChildWhichIsA("BasePart", true)
                    end
                    if h then
                        local ok, cl = pcall(function()
                            return h:Clone()
                        end)
                        if ok and cl then
                            CLN(cl)
                            cl.Anchored = false
                            cl.CanCollide = false
                            cl.Massless = true
                            return cl
                        end
                    end
                end
            end
        end
        return MSH()
    end

    local function GMD()
        local b = FBP()
        b.Name = "Base"
        b.Anchored = true
        b.CanCollide = false
        b.Massless = true
        if not b:GetAttribute("LoveboardSkin") then
            b:SetAttribute("LoveboardSkin", CFG.sk)
        end
        return b
    end

    local function EFX(part)
        local glow = Instance.new("ParticleEmitter")
        glow.Name = "Glow"
        glow.Texture = "rbxassetid://18189235524"
        glow.Color = CSQ(255, 143, 253)
        glow.Size = NSQ({ { 0, 1.8 }, { 1, 1.8 } })
        glow.Transparency = NSQ({ { 0, 1.0 }, { 0.3, 0.75 }, { 1, 1.0 } })
        glow.Lifetime = NumberRange.new(0.4, 0.4)
        glow.Rate = 8
        glow.Speed = NumberRange.new(0.001, 0.001)
        glow.SpreadAngle = Vector2.new(0, 0)
        glow.Rotation = NumberRange.new(0, 0)
        glow.RotSpeed = NumberRange.new(0, 0)
        glow.Acceleration = Vector3.new(0, 0, 0)
        glow.Drag = 0
        glow.EmissionDirection = Enum.NormalId.Top
        glow.LightEmission = 0.6
        glow.LightInfluence = 0
        glow.ZOffset = 0
        glow.LockedToPart = true
        glow.Orientation = Enum.ParticleOrientation.FacingCamera
        glow.Enabled = true
        glow.Parent = part

        local stars = Instance.new("ParticleEmitter")
        stars.Name = "Stars"
        stars.Texture = "rbxassetid://18189333367"
        stars.Color = CSQ(132, 70, 255)
        stars.Size = NSQ({ { 0, 0 }, { 0.5, 0.18 }, { 1, 0 } })
        stars.Transparency = NSQ({ { 0, 0 }, { 1, 0 } })
        stars.Lifetime = NumberRange.new(0.5, 0.7)
        stars.Rate = 5
        stars.Speed = NumberRange.new(0.8, 1.5)
        stars.SpreadAngle = Vector2.new(20, 20)
        stars.Rotation = NumberRange.new(0, 0)
        stars.RotSpeed = NumberRange.new(0, 0)
        stars.Acceleration = Vector3.new(0, 1.0, 0)
        stars.Drag = 1.0
        stars.EmissionDirection = Enum.NormalId.Top
        stars.LightEmission = 0.8
        stars.LightInfluence = 0
        stars.ZOffset = 1
        stars.LockedToPart = true
        stars.Orientation = Enum.ParticleOrientation.FacingCamera
        stars.Enabled = true
        stars.Parent = part

        local heartsMain = Instance.new("ParticleEmitter")
        heartsMain.Name = "Hearts"
        heartsMain.Texture = "rbxassetid://18189383435"
        heartsMain.Color = CSQ(255, 85, 238)
        heartsMain.Size = NSQ({ { 0, 0 }, { 0.501, 0.16 }, { 0.699, 0 }, { 1, 0.4 } })
        heartsMain.Transparency = NSQ({ { 0, 0 }, { 0.414, 0.65 }, { 0.699, 0 }, { 1, 1 } })
        heartsMain.Lifetime = NumberRange.new(0.6, 0.9)
        heartsMain.Rate = 10
        heartsMain.Speed = NumberRange.new(0.8, 1.6)
        heartsMain.SpreadAngle = Vector2.new(25, 25)
        heartsMain.Rotation = NumberRange.new(0, 0)
        heartsMain.RotSpeed = NumberRange.new(0, 0)
        heartsMain.Acceleration = Vector3.new(0, 1.5, 0)
        heartsMain.Drag = 1.0
        heartsMain.EmissionDirection = Enum.NormalId.Top
        heartsMain.LightEmission = 0.8
        heartsMain.LightInfluence = 0
        heartsMain.ZOffset = 1
        heartsMain.LockedToPart = true
        heartsMain.Orientation = Enum.ParticleOrientation.FacingCamera
        heartsMain.Enabled = true
        heartsMain.Parent = part

        local attL = Instance.new("Attachment")
        attL.Name = "HeartAttLeft"
        attL.Position = Vector3.new(-1.150, -0.200, 0.025)
        attL.Orientation = Vector3.new(0, 0, 0)
        attL.Parent = part

        local heartsL = Instance.new("ParticleEmitter")
        heartsL.Name = "Hearts"
        heartsL.Texture = "rbxassetid://18189383435"
        heartsL.Color = CSQ(255, 85, 238)
        heartsL.Size = NSQ({
            { 0.0, 0.0 }, { 0.1, 0.171 }, { 0.2, 0.308 }, { 0.3, 0.426 },
            { 0.4, 0.532 }, { 0.5, 0.628 }, { 0.6, 0.717 }, { 0.7, 0.799 },
            { 0.8, 0.875 }, { 0.9, 0.945 }, { 1.0, 1.0 }
        })
        heartsL.Transparency = NSQ({ { 0, 0 }, { 1, 1 } })
        heartsL.Lifetime = NumberRange.new(0.25, 0.25)
        heartsL.Rate = 20
        heartsL.Speed = NumberRange.new(5, 5)
        heartsL.SpreadAngle = Vector2.new(0, 0)
        heartsL.Rotation = NumberRange.new(-360, 360)
        heartsL.RotSpeed = NumberRange.new(0, 0)
        heartsL.Acceleration = Vector3.new(0, 0, 0)
        heartsL.Drag = 2
        heartsL.EmissionDirection = Enum.NormalId.Bottom
        heartsL.LightEmission = 1
        heartsL.LightInfluence = 0
        heartsL.ZOffset = 0
        heartsL.LockedToPart = true
        heartsL.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
        heartsL.Enabled = true
        heartsL.Parent = attL

        local attR = Instance.new("Attachment")
        attR.Name = "HeartAttRight"
        attR.Position = Vector3.new(1.350, -0.200, 0.025)
        attR.Orientation = Vector3.new(0, 0, 0)
        attR.Parent = part

        local heartsR = Instance.new("ParticleEmitter")
        heartsR.Name = "Hearts"
        heartsR.Texture = "rbxassetid://18189383435"
        heartsR.Color = CSQ(255, 85, 238)
        heartsR.Size = heartsL.Size
        heartsR.Transparency = heartsL.Transparency
        heartsR.Lifetime = NumberRange.new(0.25, 0.25)
        heartsR.Rate = 20
        heartsR.Speed = NumberRange.new(5, 5)
        heartsR.SpreadAngle = Vector2.new(0, 0)
        heartsR.Rotation = NumberRange.new(-360, 360)
        heartsR.RotSpeed = NumberRange.new(0, 0)
        heartsR.Acceleration = Vector3.new(0, 0, 0)
        heartsR.Drag = 2
        heartsR.EmissionDirection = Enum.NormalId.Bottom
        heartsR.LightEmission = 1
        heartsR.LightInfluence = 0
        heartsR.ZOffset = 0
        heartsR.LockedToPart = true
        heartsR.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
        heartsR.Enabled = true
        heartsR.Parent = attR

        local mid = Instance.new("Attachment")
        mid.Name = "Middle"
        mid.Position = Vector3.new(0, 0, 0)
        mid.Parent = part

        local lt = Instance.new("PointLight")
        lt.Name = "Light"
        lt.Color = Color3.fromRGB(255, 180, 254)
        lt.Brightness = 0.6
        lt.Range = 4
        lt.Enabled = true
        lt.Parent = mid
    end

    local function SND(ch)
        if snd and snd.Parent then
            return
        end
        local hrp = ch:FindFirstChild("HumanoidRootPart") or ch
        local s = Instance.new("Sound")
        s.Name = "LoveboardSoundPersistent"
        s.SoundId = CFG.sd
        s.Looped = true
        s.Volume = 0
        s.Parent = hrp
        snd = s
        if not snd.IsPlaying then
            snd.TimePosition = 0
            snd.Volume = 0
            snd:Play()
        end
        local tw = tws:Create(snd, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0.5 })
        tw:Play()
    end

    local function SOF()
        if not snd or not snd.Parent then
            return
        end
        local tw = tws:Create(snd, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Volume = 0 })
        tw:Play()
        task.delay(0.3, function()
            if snd and snd.Parent then
                pcall(function()
                    snd:Stop()
                    snd.TimePosition = 0
                    snd.Volume = 0
                end)
            end
        end)
    end

    local function StopBoardAnims()
        if rideTrack then
            pcall(function() rideTrack:Stop(0) end)
            pcall(function() rideTrack:Destroy() end)
        end
        if idleTrack then
            pcall(function() idleTrack:Stop(0) end)
            pcall(function() idleTrack:Destroy() end)
        end
        rideTrack = nil
        idleTrack = nil
        animatorRef = nil
    end

    local function SetupBoardAnims(board)
        StopBoardAnims()
        if not board then
            return
        end
        if not (LoveboardRide and type(LoveboardRide) == "table" and type(LoveboardRide.GetBoardAnimations) == "function") then
            return
        end
        local ok, animator, idleAnim, rideAnim = pcall(LoveboardRide.GetBoardAnimations, board, CFG.sk)
        if not (ok and animator) then
            return
        end
        animatorRef = animator
        if idleAnim and idleAnim.AnimationId ~= "" then
            local ok2, tr = pcall(function()
                return animator:LoadAnimation(idleAnim)
            end)
            if ok2 and tr then
                tr.Looped = true
                tr.Priority = Enum.AnimationPriority.Idle
                idleTrack = tr
            end
        end
        if rideAnim and rideAnim.AnimationId ~= "" then
            local ok3, tr = pcall(function()
                return animator:LoadAnimation(rideAnim)
            end)
            if ok3 and tr then
                tr.Looped = true
                tr.Priority = Enum.AnimationPriority.Movement
                rideTrack = tr
            end
        end
        if rideTrack then
            pcall(function() rideTrack:Play(0) end)
        end
        if idleTrack and (not rideTrack or not rideTrack.IsPlaying) then
            pcall(function() idleTrack:Play(0) end)
        end
    end

    local function EnsureBoardAnims()
        if not animatorRef then
            return
        end
        if rideTrack and not rideTrack.IsPlaying then
            pcall(function() rideTrack:Play(0) end)
        end
        if idleTrack and not idleTrack.IsPlaying and (not rideTrack or not rideTrack.IsPlaying) then
            pcall(function() idleTrack:Play(0) end)
        end
    end

    local function SetToolHidden(hidden)
        if not htl then
            return
        end
        if hidden then
            local h = htl:FindFirstChild("Handle")
            if h then
                trn = {}
                table.insert(trn, { h, h.Transparency })
                h.Transparency = 1
                for _, d in ipairs(h:GetDescendants()) do
                    if d:IsA("BasePart") then
                        table.insert(trn, { d, d.Transparency })
                        d.Transparency = 1
                    end
                end
            end
        else
            for _, o in ipairs(trn) do
                pcall(function()
                    o[1].Transparency = o[2]
                end)
            end
            trn = {}
        end
    end

    local function RevealBoard(board)
        if not board then
            return
        end
        if board:IsA("BasePart") then
            board.Transparency = 0
        end
        pcall(EFX, board)
        SetupBoardAnims(board)
        SetToolHidden(true)
        local ch = lp.Character
        if ch then
            SND(ch)
        end
    end

    local function ClearBoard()
        boardMounted = false
        StopBoardAnims()
        SetToolHidden(false)
        SOF()
        if realFx then
            for _, fx in ipairs(realFx) do
                pcall(function() fx:Destroy() end)
            end
            realFx = nil
        end
        if cur then
            pcall(function() cs:RemoveTag(cur, "LoveboardBoard") end)
            cur = nil
        end
        gameBoard = nil
    end

    local function HookSetBoard()
        if setBoardConn then
            setBoardConn:Disconnect()
            setBoardConn = nil
        end
        local Net = rp:FindFirstChild("Modules")
        Net = Net and Net:FindFirstChild("Net")
        if not Net then
            return
        end
        local ok, net = pcall(require, Net)
        if not ok or type(net) ~= "table" then
            return
        end
        local ok2, ev = pcall(function()
            return net:RemoteEvent("SetBoard")
        end)
        if not ok2 or not ev then
            return
        end
        setBoardConn = ev.OnClientEvent:Connect(function(board)
            if board then
                gameBoard = board
                cur = board
                boardMounted = true
                task.delay(0.05, function()
                    if gameBoard == board then
                        RevealBoard(board)
                    end
                end)
            else
                ClearBoard()
            end
        end)
    end

    local function GenerateRealisticId()
        local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
        local out = {}
        for i = 1, 16 do
            local idx = math.random(1, #chars)
            out[i] = chars:sub(idx, idx)
        end
        return table.concat(out)
    end

    local function AlreadyOwns(weaponName)
        if not Client then
            return false
        end
        local ok, data = pcall(function()
            return Client:GetReplion("Data")
        end)
        if not ok or not data then
            return false
        end
        local ok2, inv = pcall(function()
            return data:Get("NewInventory.Items")
        end)
        if not ok2 or not inv then
            return false
        end
        for _, list in pairs(inv) do
            for _, item in pairs(list) do
                if item and item.Name == weaponName then
                    return true
                end
            end
        end
        return false
    end

    local function AddWeaponTags(tool, weaponName, weaponInfo)
        local rawName = weaponName
        local toolName = weaponInfo.ToolName or weaponName
        local variants = {
            rawName, rawName:lower(), rawName:gsub("%s+", ""), rawName:gsub("%s+", ""):lower(),
            toolName, toolName:lower(), toolName:gsub("%s+", ""), toolName:gsub("%s+", ""):lower(),
        }
        for _, tag in ipairs(variants) do
            if tag ~= "" then
                pcall(function()
                    cs:AddTag(tool, tag)
                end)
            end
        end
    end

    local function IsLoveboardTool(tool)
        if not tool or not tool:IsA("Tool") then
            return false
        end
        local nm = tostring(tool.Name):lower()
        if nm == "loveboard" then
            return true
        end
        local orig = tool:GetAttribute("OriginalWeapon")
        if orig and tostring(orig):lower() == "loveboard" then
            return true
        end
        return false
    end

    local function FindLoveboardTool()
        local ch = lp.Character
        if ch then
            for _, c in ipairs(ch:GetChildren()) do
                if IsLoveboardTool(c) then
                    return c
                end
            end
        end
        local bp = lp:FindFirstChild("Backpack")
        if bp then
            for _, c in ipairs(bp:GetChildren()) do
                if IsLoveboardTool(c) then
                    return c
                end
            end
        end
        return nil
    end

    local function RPL()
        if rpd then
            return true
        end
        local Modules = rp:FindFirstChild("Modules")
        local rm = Modules and Modules:FindFirstChild("Replion")
        if not rm then
            return false
        end
        local ok, res = pcall(require, rm)
        if not ok or type(res) ~= "table" then
            return false
        end
        Client = res.Client
        if not Client then
            return false
        end
        local dt = nil
        pcall(function()
            if Client.WaitReplion then
                dt = Client:WaitReplion("Data")
            end
        end)
        if not dt then
            pcall(function()
                if Client.GetReplion then
                    dt = Client:GetReplion("Data")
                end
            end)
        end
        if not dt then
            return false
        end
        if not AlreadyOwns(CFG.nm) then
            local id = GenerateRealisticId()
            local ok3 = pcall(function()
                dt:_set("NewInventory.Items.Weapon." .. id, { Name = CFG.nm, Id = id, Equipped = false })
            end)
            if not ok3 then
                return false
            end
        end
        rpd = true
        return true
    end

    local function GiveWeapon(weaponName)
        if not Client then
            RPL()
        end
        if not Client then
            return nil
        end
        local Shared = rp:FindFirstChild("Shared")
        local WeaponsData = {}
        local w = Shared and Shared:FindFirstChild("Weapons")
        if w then
            local ok, res = pcall(require, w)
            if ok and type(res) == "table" then
                WeaponsData = res
            end
        end
        local weaponInfo = WeaponsData[weaponName]
        if not weaponInfo then
            return nil
        end
        local existing = FindLoveboardTool()
        if existing then
            return existing
        end
        local ok2, dataReplion = pcall(function()
            return Client:GetReplion("Data")
        end)
        if not ok2 or not dataReplion then
            return nil
        end
        local owns = AlreadyOwns(weaponName)
        if not owns then
            local newId = GenerateRealisticId()
            local newItem = { Name = weaponName, Id = newId, Equipped = false }
            local ok3 = pcall(function()
                dataReplion:_set("NewInventory.Items.Weapon." .. newId, newItem)
            end)
            if not ok3 then
                return nil
            end
        end
        local backpack = lp:FindFirstChildOfClass("Backpack")
        if not backpack then
            return nil
        end
        local toolName = weaponInfo.ToolName or weaponName
        local toolStorage = rp:FindFirstChild("exe_storage") and rp.exe_storage:FindFirstChild("tools")
        local realTool = nil
        if toolStorage then
            for _, child in pairs(toolStorage:GetChildren()) do
                if child:IsA("Tool") then
                    local ctn = child:GetAttribute("ToolName")
                    if ctn == toolName or child.Name == toolName or child.Name:lower() == toolName:lower() then
                        realTool = child
                        break
                    end
                end
            end
            if not realTool then
                for _, child in pairs(toolStorage:GetChildren()) do
                    if child:IsA("Tool") and child.Name:lower() == weaponName:lower() then
                        realTool = child
                        break
                    end
                end
            end
        end
        local tool
        if realTool then
            tool = realTool:Clone()
            tool.Parent = backpack
        else
            tool = Instance.new("Tool")
            tool.Name = weaponName
            tool.TextureId = weaponInfo.Icon or ""
            tool.RequiresHandle = true
            tool.Parent = backpack
            tool:SetAttribute("AdminTemp", true)
            tool:SetAttribute("OriginalWeapon", weaponName)
            AddWeaponTags(tool, weaponName, weaponInfo)
            local handle = Instance.new("MeshPart")
            handle.Name = "Handle"
            handle.Size = CFG.bs
            handle.Transparency = 0
            handle.CanCollide = false
            handle.Material = CFG.mt
            handle.Color = CFG.cl
            local ok = pcall(function()
                handle.MeshContent = Content.fromUri(CFG.mi)
                handle.TextureContent = Content.fromUri(CFG.ti)
            end)
            if not ok then
                handle.MeshId = CFG.mi
                handle.TextureID = CFG.ti
            end
            pcall(function()
                handle.MeshSize = CFG.ms
            end)
            handle.Parent = tool
        end
        AddWeaponTags(tool, weaponName, weaponInfo)
        if not tool:GetAttribute("AdminTemp") then
            tool:SetAttribute("AdminTemp", true)
        end
        if not tool:GetAttribute("OriginalWeapon") then
            tool:SetAttribute("OriginalWeapon", weaponName)
        end
        return tool
    end

    local function ApplyToolAppearance(t)
        if not t then
            return
        end
        local h = t:FindFirstChild("Handle")
        if not h then
            return
        end
        h.Anchored = false
        h.CanCollide = false
        h.Massless = true
        h.Transparency = 0
        h.Size = CFG.bs
        if h:IsA("MeshPart") then
            pcall(function()
                h.MeshSize = CFG.ms
            end)
        end
        local p, r = CFG.hp, CFG.hr
        t.Grip = CFrame.new(p.X, p.Y, p.Z) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
    end

    local function WireTool(tool)
        if not tool or wired[tool] then
            return
        end
        wired[tool] = true
        ApplyToolAppearance(tool)
        htl = tool
        pcall(function()
            tool.Equipped:Connect(function()
                ApplyToolAppearance(tool)
            end)
            tool.Activated:Connect(function()
                if not setBoardConn then
                    HookSetBoard()
                end
            end)
            tool.Unequipped:Connect(function()
                if not boardMounted then
                    ClearBoard()
                end
            end)
        end)
    end

    local function MKT()
        local bp = lp:FindFirstChildOfClass("Backpack")
        if not bp then
            return
        end
        local t = FindLoveboardTool()
        if not t then
            t = GiveWeapon(CFG.nm)
        end
        if not t then
            return
        end
        if t.Parent ~= bp then
            t.Parent = bp
        end
        WireTool(t)
    end

    local function TGL()
        if boardMounted then
            ClearBoard()
            local ch = lp.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local tool = FindLoveboardTool()
            if tool then
                pcall(function() tool:Deactivate() end)
                if hum then
                    pcall(function() hum:UnequipTools() end)
                end
            end
            return
        end
        local ch = lp.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local tool = FindLoveboardTool()
        if tool and hum then
            if tool.Parent ~= ch then
                pcall(function() hum:EquipTool(tool) end)
                task.wait(0.08)
            end
            pcall(function() tool:Activate() end)
            if not setBoardConn then
                HookSetBoard()
            end
        end
    end

    uis.InputBegan:Connect(function(ip, gp)
        if gp then
            return
        end
        if ip.KeyCode == Enum.KeyCode.G then
            TGL()
        end
    end)

    rvs.Stepped:Connect(function()
        if gameBoard then
            local now = os.clock()
            if now >= animCheckNext then
                animCheckNext = now + 0.25
                EnsureBoardAnims()
            end
        end
    end)

    local function ScanTools()
        local ch = lp.Character
        if ch then
            for _, c in ipairs(ch:GetChildren()) do
                if IsLoveboardTool(c) then
                    WireTool(c)
                end
            end
        end
        local bp = lp:FindFirstChild("Backpack")
        if bp then
            for _, c in ipairs(bp:GetChildren()) do
                if IsLoveboardTool(c) then
                    WireTool(c)
                end
            end
        end
        if not FindLoveboardTool() then
            if not Client then
                task.spawn(RPL)
            else
                GiveWeapon(CFG.nm)
            end
        end
    end

    task.spawn(function()
        while true do
            ScanTools()
            task.wait(0.25)
        end
    end)

    local function RST()
        ClearBoard()
        wired = {}
        task.wait(0.5)
        MKT()
        HookSetBoard()
        if not rpd then
            task.spawn(RPL)
        end
    end

    lp.CharacterAdded:Connect(RST)

    if lp.Character then
        task.spawn(RST)
    end

    lp.CharacterRemoving:Connect(function()
        ClearBoard()
    end)

    task.spawn(function()
        while task.wait(3) do
            if not htl or not htl.Parent then
                MKT()
            end
            if not rpd then
                task.spawn(RPL)
            end
        end
    end)

    _G.LoveboardCombo = {
        begin = function()
        end,
        ["end"] = function()
        end,
        isActive = function()
            return boardMounted
        end,
    }
end

local loveboardLoaded = false

OpLoveBtn.MouseButton1Click:Connect(function()
    if loveboardLoaded then
        OpStatus.Text = "Đã nhận Loveboard"
        OpStatus.TextColor3 = tOp.accent
        return
    end
    loveboardLoaded = true
    tween(OpLoveRow, 0.15, {BackgroundTransparency = 0.1})
    tween(OpLoveStroke, 0.15, {Color = tOp.accent, Transparency = 0})
    OpStatus.Text = "Đang nhận Loveboard..."
    OpStatus.TextColor3 = tOp.accent
    task.spawn(function()
        InstallBoardSpy()
        local ok, err = pcall(RunLoveboard)
        if ok then
            OpStatus.Text = "Đã nhận Loveboard"
            OpStatus.TextColor3 = tOp.accent
        else
            loveboardLoaded = false
            OpStatus.Text = "Không nhận được Loveboard"
            OpStatus.TextColor3 = Color3.fromRGB(255, 120, 120)
            tween(OpLoveRow, 0.15, {BackgroundTransparency = 0.3})
            tween(OpLoveStroke, 0.15, {Color = tOp.elementStroke, Transparency = 0.4})
        end
    end)
end)

table.insert(TH.themeRefreshers, function(t)
    OpHeader.TextColor3 = t.accent
    if OpStatus then OpStatus.TextColor3 = t.subText or Color3.fromRGB(180,180,180) end
    OpLoveRow.BackgroundColor3 = t.elementBackground
    OpLoveBtn.TextColor3 = t.accent
    if not loveboardLoaded then
        OpLoveStroke.Color = t.elementStroke
        if OpStatus then OpStatus.TextColor3 = t.subText or Color3.fromRGB(180,180,180) end
    end
end)
