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

local GetBoardSignal = Instance.new("BindableEvent")
local spyInstalled = false

local function InstallGetBoardSpy()
    if spyInstalled then return end
    spyInstalled = true

    local original
    local active = true
    local function handle(remote, method, args)
        if not active then return end
        if not (remote and remote.Name == "GetBoard") then return end
        if method ~= "FireServer" and method ~= "InvokeServer" then return end
        local board = args and args[1]
        if board == true or board == nil then
            GetBoardSignal:Fire(true)
        end
    end

    local function hookNamecall(...)
        local remote = ...
        if typeof(remote) == "Instance" and remote.Name == "GetBoard" then
            local method = getnamecallmethod()
            if method == "FireServer" or method == "InvokeServer" then
                local args = { select(2, ...) }
                task.spawn(handle, remote, method, args)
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
        if typeof(remote) == "Instance" and remote.Name == "GetBoard" then
            local args = { select(2, ...) }
            task.spawn(handle, remote, "FireServer", args)
        end
        return originalFire(...)
    end

    local function hookInvokeServer(...)
        local remote = ...
        if typeof(remote) == "Instance" and remote.Name == "GetBoard" then
            local args = { select(2, ...) }
            task.spawn(handle, remote, "InvokeServer", args)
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
        mountDelay = 0.3,
    }

    local mod = rp:WaitForChild("Modules", 20)
    local hbc = nil
    if mod and mod:FindFirstChild("Flipper") then
        local hm = mod:FindFirstChild("HoverboardController")
        if hm then
            local ok, r = pcall(require, hm)
            if ok then
                hbc = r
            end
        end
    end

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
    local tpl = nil
    local tplIsModel = false
    local drv = nil
    local cur = nil
    local wld = nil
    local htl = nil
    local snd = nil
    local trn = {}
    local capc = nil
    local rpd = false
    local jumpHeld = false
    local jumpLatch = 0
    local jumpAt = 0
    local boostOn = false
    local carryOn = false
    local carryNext = 0
    local humConn = nil
    local realFx = nil
    local unableLock = false
    local animatorRef = nil
    local idleTrack = nil
    local rideTrack = nil
    local animCheckNext = 0
    local mounting = false
    local mountToken = 0
    local hideUntil = 0
    local revealed = false
    local Client = nil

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
        if tpl then
            local ok, c = pcall(function()
                return tpl:Clone()
            end)
            if ok and c then
                return c
            end
            tpl = nil
        end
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
                            tpl = cl
                            tplIsModel = false
                            break
                        end
                    end
                end
            end
        end
        if tpl then
            CLN(tpl)
            tpl.Anchored = false
            tpl.CanCollide = false
            tpl.Massless = true
            local ok, c = pcall(function()
                return tpl:Clone()
            end)
            if ok and c then
                return c
            end
            tpl = nil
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
        if snd and snd.Parent then return end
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
        tws:Create(snd, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0.5 }):Play()
    end

    local function SOF()
        if not snd or not snd.Parent then return end
        tws:Create(snd, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Volume = 0 }):Play()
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

    local function VCP()
        if not drv then return end
        local ch = lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local v = hrp.AssemblyLinearVelocity
        if v.Y > CFG.jm then
            hrp.AssemblyLinearVelocity = Vector3.new(v.X, CFG.jm, v.Z)
        end
    end

    local function NameLooksCarry(k)
        local s = string.lower(tostring(k))
        if s:find("egg") then return false end
        return s:find("carry") ~= nil or s:find("grab") ~= nil or s:find("drag") ~= nil or s:find("hold") ~= nil or s:find("pickup") ~= nil or s:find("picked") ~= nil
    end

    local function AttrSaysCarry()
        for _, inst in ipairs({ lp, lp.Character }) do
            if inst then
                local ok, at = pcall(function() return inst:GetAttributes() end)
                if ok and type(at) == "table" then
                    for k, v in pairs(at) do
                        if NameLooksCarry(k) and v ~= nil and v ~= false and v ~= 0 then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end

    local function NearChars(rad)
        local out = {}
        local ch = lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if not hrp then return out end
        for _, p in ipairs(pl:GetPlayers()) do
            if p ~= lp then
                local oc = p.Character
                local oh = oc and oc:FindFirstChild("HumanoidRootPart")
                if oh and (oh.Position - hrp.Position).Magnitude <= rad then
                    table.insert(out, oc)
                end
            end
        end
        return out
    end

    local function MassSaysCarry()
        local ch = lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local ok, asm = pcall(function() return hrp.AssemblyMass end)
        if not ok or type(asm) ~= "number" then return false end
        local own = 0
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") then
                local ok2, m = pcall(function() return d:GetMass() end)
                if ok2 and type(m) == "number" then own = own + m end
            end
        end
        if own < 1 then return false end
        return asm > own * 1.45
    end

    local function ConstraintSaysCarry(near)
        local ch = lp.Character
        if not ch then return false end
        local mine = {}
        for _, d in ipairs(ch:GetDescendants()) do mine[d] = true end
        if cur then mine[cur] = true end
        for _, oc in ipairs(near) do
            for _, d in ipairs(oc:GetDescendants()) do
                if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
                    local hit = false
                    pcall(function()
                        if d.Part0 and mine[d.Part0] then hit = true end
                        if d.Part1 and mine[d.Part1] then hit = true end
                    end)
                    if not hit then
                        pcall(function()
                            local a0 = d.Attachment0
                            local a1 = d.Attachment1
                            if a0 and mine[a0.Parent] then hit = true end
                            if a1 and mine[a1.Parent] then hit = true end
                        end)
                    end
                    if hit then return true end
                end
            end
        end
        return false
    end

    local carried = {}

    local function LinkedToMe(oc)
        local ch = lp.Character
        if not ch or not oc then return false end
        local myHrp = ch:FindFirstChild("HumanoidRootPart")
        local oh = oc:FindFirstChild("HumanoidRootPart")
        if not myHrp or not oh then return false end
        local pw = myHrp:FindFirstChild("PlayerWeldCarry")
        if pw and (pw:IsA("Weld") or pw:IsA("WeldConstraint") or pw:IsA("JointInstance")) then
            local p0, p1 = pw.Part0, pw.Part1
            local function isMe(x) return x == myHrp or x:IsDescendantOf(ch) end
            local function isOh(x) return x == oh or x:IsDescendantOf(oc) end
            if p0 and p1 then
                if (isMe(p0) and isOh(p1)) or (isMe(p1) and isOh(p0)) then
                    return true
                end
            end
        end
        local mine = {}
        for _, d in ipairs(ch:GetDescendants()) do mine[d] = true end
        if cur then mine[cur] = true end
        for _, root in ipairs({ ch, oc }) do
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") then
                    local p0, p1 = d.Part0, d.Part1
                    if p0 and p1 then
                        local p0Me = mine[p0] or p0 == myHrp
                        local p1Me = mine[p1] or p1 == myHrp
                        local p0Oh = p0 == oh or p0:IsDescendantOf(oc)
                        local p1Oh = p1 == oh or p1:IsDescendantOf(oc)
                        if (p0Me and p1Oh) or (p1Me and p0Oh) then return true end
                    end
                    local a0, a1 = d.Attachment0, d.Attachment1
                    if a0 and a1 then
                        local q0, q1 = a0.Parent, a1.Parent
                        local q0Me = mine[q0] or q0 == myHrp
                        local q1Me = mine[q1] or q1 == myHrp
                        local q0Oh = q0 == oh or q0:IsDescendantOf(oc)
                        local q1Oh = q1 == oh or q1:IsDescendantOf(oc)
                        if (q0Me and q1Oh) or (q1Me and q0Oh) then return true end
                    end
                end
            end
        end
        return false
    end

    local function AddToRaycastFilter(inst)
        if not (drv and drv.hoverboard and drv.hoverboard._raycastParams) then return end
        local filter = drv.hoverboard._raycastParams.FilterDescendantsInstances
        if type(filter) ~= "table" then return end
        for _, v in ipairs(filter) do
            if v == inst then return end
        end
        table.insert(filter, inst)
    end

    local function RefreshRaycastFilter()
        if not (drv and drv.hoverboard and drv.hoverboard._raycastParams) then return end
        for _, p in ipairs(pl:GetPlayers()) do
            if p ~= lp and p.Character then
                AddToRaycastFilter(p.Character)
            end
        end
    end

    local function RelCarry(oc)
        local rec = carried[oc]
        if not rec then return end
        carried[oc] = nil
        pcall(function() if rec.align then rec.align:Destroy() end end)
        pcall(function() if rec.force then rec.force:Destroy() end end)
        pcall(function() if rec.att then rec.att:Destroy() end end)
        if oc and oc.Parent then
            local h = oc:FindFirstChildOfClass("Humanoid")
            if h then
                pcall(function()
                    h.PlatformStand = false
                    h.AutoRotate = true
                end)
            end
        end
    end

    local function RelAllCarry()
        local lst = {}
        for oc in pairs(carried) do table.insert(lst, oc) end
        for _, oc in ipairs(lst) do RelCarry(oc) end
    end

    local function CarryTarget()
        local ch = lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        local best = nil
        local bestd = 99
        for _, p in ipairs(pl:GetPlayers()) do
            if p ~= lp then
                local oc = p.Character
                local oh = oc and oc:FindFirstChild("HumanoidRootPart")
                if oh and oh.Parent and oc:FindFirstChildOfClass("Humanoid") then
                    local d = (oh.Position - hrp.Position).Magnitude
                    if d <= 10 then
                        local linked = LinkedToMe(oc)
                        if (linked or d <= 5.5) and d < bestd then
                            best = oc
                            bestd = d
                        end
                    end
                end
            end
        end
        return best
    end

    local function HoldCarry(oc)
        local ch = lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local oh = oc and oc:FindFirstChild("HumanoidRootPart")
        local hum = oc and oc:FindFirstChildOfClass("Humanoid")
        if not (hrp and oh and hum) then return end
        AddToRaycastFilter(oc)
        local linked = LinkedToMe(oc)
        if linked then
            local rec = carried[oc]
            if not rec then
                rec = { linked = true }
                carried[oc] = rec
            end
            pcall(function()
                hum.PlatformStand = true
                hum.AutoRotate = false
            end)
            return
        end
        local rec = carried[oc]
        if not rec or not rec.force or not rec.force.Parent or not rec.align or not rec.align.Parent then
            if rec then RelCarry(oc) end
            local att = Instance.new("Attachment")
            att.Name = "LoveboardCarry"
            att.Parent = oh
            local f = Instance.new("VectorForce")
            f.Name = "LoveboardNoGrav"
            f.Attachment0 = att
            f.RelativeTo = Enum.ActuatorRelativeTo.World
            f.ApplyAtCenterOfMass = true
            f.Force = Vector3.new(0, oh.AssemblyMass * workspace.Gravity, 0)
            f.Parent = oh
            local a = Instance.new("AlignOrientation")
            a.Name = "LoveboardAngle"
            a.Attachment0 = att
            a.Mode = Enum.OrientationAlignmentMode.OneAttachment
            a.RigidityEnabled = true
            a.ReactionTorqueEnabled = false
            a.Parent = oh
            rec = { att = att, force = f, align = a }
            carried[oc] = rec
        end
        pcall(function()
            hum.PlatformStand = true
            hum.AutoRotate = false
        end)
        pcall(function()
            rec.force.Force = Vector3.new(0, oh.AssemblyMass * workspace.Gravity, 0)
        end)
        local base = hrp.CFrame
        local targetC = CFrame.new(oh.Position) * (base - base.Position)
        pcall(function() rec.align.CFrame = targetC end)
        local vy = hrp.AssemblyLinearVelocity.Y
        local v = oh.AssemblyLinearVelocity
        if math.abs(v.Y - vy) > 0.5 then
            pcall(function()
                oh.AssemblyLinearVelocity = Vector3.new(v.X, vy, v.Z)
            end)
        end
    end

    local function CheckCarry()
        if AttrSaysCarry() then return true end
        local near = NearChars(14)
        if #near == 0 then return false end
        local ch = lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if hrp then
            for _, oc in ipairs(near) do
                local oh = oc:FindFirstChild("HumanoidRootPart")
                if oh and (oh.Position - hrp.Position).Magnitude <= 5.5 then
                    return true
                end
            end
        end
        if MassSaysCarry() then return true end
        return ConstraintSaysCarry(near)
    end

    local function IsRagdollBlocked()
        local ch = lp.Character
        if not ch then return true end
        if ch:FindFirstChild("RagdollTrigger") or ch:FindFirstChild("Dead") or ch:FindFirstChild("BeingCarried") or ch:FindFirstChild("stunned") then
            return true
        end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not hum then return true end
        if hum.Health <= 0 then return true end
        local ok, rag = pcall(function()
            return hum:GetAttribute("Ragdoll") or ch:GetAttribute("Ragdoll") or lp:GetAttribute("Ragdoll")
        end)
        if ok and rag then return true end
        local state = hum:GetState()
        if state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.Dead then return true end
        return false
    end

    local function IsLoveboardBlockedByMap()
        if unableLock then return true end
        local ch = lp.Character
        if ch then
            for k, v in pairs(ch:GetAttributes()) do
                local s = string.lower(k)
                if (s:find("loveboard") or s:find("hover")) and (v == false or v == "false" or v == 0 or s:find("block") or s:find("disabl")) then
                    return true
                end
            end
        end
        for k, v in pairs(workspace:GetAttributes()) do
            local s = string.lower(k)
            if (s:find("loveboard") or s:find("hover")) and (v == false or v == "false" or v == 0 or s:find("block") or s:find("disabl")) then
                return true
            end
        end
        if drv and drv.hoverboard then
            local hb = drv.hoverboard
            if hb._blocked == true or hb._disabled == true or hb._canUse == false then
                return true
            end
        end
        return false
    end

    local function JumpDown()
        if jumpHeld or os.clock() < jumpLatch then return true end
        local ch = lp.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if hum and hum.Jump then return true end
        if uis:IsKeyDown(Enum.KeyCode.Space) or uis:IsKeyDown(Enum.KeyCode.ButtonA) then return true end
        return false
    end

    local function BindHum(ch)
        if humConn then
            humConn:Disconnect()
            humConn = nil
        end
        if not ch then return end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        humConn = hum:GetPropertyChangedSignal("Jump"):Connect(function()
            if hum.Jump then
                jumpLatch = os.clock() + 0.35
            end
        end)
    end

    local function TriggerJump(hb, now)
        hb._jumpRequested = true
        hb._jumpCooldown = true
        jumpAt = now
        boostOn = false
        task.delay(0.3, function()
            if drv and drv.hoverboard == hb then
                hb._jumpRequested = false
            end
        end)
        task.delay(1.5, function()
            if drv and drv.hoverboard == hb then
                hb._jumpCooldown = false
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
        if not board then return end
        if not (LoveboardRide and type(LoveboardRide) == "table" and type(LoveboardRide.GetBoardAnimations) == "function") then return end
        local ok, animator, idleAnim, rideAnim = pcall(LoveboardRide.GetBoardAnimations, board, CFG.sk)
        if not (ok and animator) then return end
        animatorRef = animator
        if idleAnim and idleAnim.AnimationId ~= "" then
            local ok2, tr = pcall(function() return animator:LoadAnimation(idleAnim) end)
            if ok2 and tr then
                tr.Looped = true
                tr.Priority = Enum.AnimationPriority.Idle
                idleTrack = tr
            end
        end
        if rideAnim and rideAnim.AnimationId ~= "" then
            local ok3, tr = pcall(function() return animator:LoadAnimation(rideAnim) end)
            if ok3 and tr then
                tr.Looped = true
                tr.Priority = Enum.AnimationPriority.Movement
                rideTrack = tr
            end
        end
        if rideTrack then pcall(function() rideTrack:Play(0) end) end
        if idleTrack and (not rideTrack or not rideTrack.IsPlaying) then
            pcall(function() idleTrack:Play(0) end)
        end
    end

    local function EnsureBoardAnims()
        if not animatorRef then return end
        if rideTrack and not rideTrack.IsPlaying then
            pcall(function() rideTrack:Play(0) end)
        end
        if idleTrack and not idleTrack.IsPlaying and (not rideTrack or not rideTrack.IsPlaying) then
            pcall(function() idleTrack:Play(0) end)
        end
    end

    local function SetToolHidden(hidden)
        if not htl then return end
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

    local function RevealBoard()
        if not drv or not cur or revealed then return end
        revealed = true
        cur.Transparency = 0
        EFX(cur)
        if LoveboardRide and type(LoveboardRide) == "table" and type(LoveboardRide.StartBoardEffects) == "function" then
            local holder = Instance.new("Folder")
            holder.Name = "LoveboardBaseModel"
            holder.Parent = workspace
            cur.Parent = holder
            local ok, list = pcall(LoveboardRide.StartBoardEffects, holder, CFG.sk)
            if ok and type(list) == "table" then
                realFx = list
            end
        end
        SetupBoardAnims(cur)
        SetToolHidden(true)
        local ch = lp.Character
        if ch then SND(ch) end
    end

    local function CarryTick()
        if drv and hideUntil > 0 and os.clock() >= hideUntil then
            hideUntil = 0
            RevealBoard()
        end
        if drv and IsLoveboardBlockedByMap() then
            unableLock = true
            DMT()
            return
        end
        if drv and IsRagdollBlocked() then
            DMT()
            return
        end
        if not drv then
            carryOn = false
            RelAllCarry()
            return
        end
        if hideUntil > 0 and drv.hoverboard then
            local hb = drv.hoverboard
            local bv = hb._bodyVelocity
            if bv and bv.Parent then
                local curV = bv.Velocity
                bv.Velocity = Vector3.new(curV.X, math.min(0, curV.Y), curV.Z)
            end
            hb._heightVal = 0
            hb._heightVel = 0
        end
        local nowA = os.clock()
        if nowA >= animCheckNext then
            animCheckNext = nowA + 0.25
            EnsureBoardAnims()
        end
        local now = os.clock()
        if now >= carryNext then
            carryNext = now + 0.15
            RefreshRaycastFilter()
            carryOn = CheckCarry()
        end
        if not carryOn then
            RelAllCarry()
            return
        end
        local tgt = CarryTarget()
        if tgt then HoldCarry(tgt) end
        local snap = {}
        for oc in pairs(carried) do table.insert(snap, oc) end
        local myhrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        for _, oc in ipairs(snap) do
            local oh = oc:FindFirstChild("HumanoidRootPart")
            if oc ~= tgt and ((not oh) or (not myhrp) or (oh.Position - myhrp.Position).Magnitude > 14) then
                RelCarry(oc)
            end
        end
        local hb = drv.hoverboard
        if not hb then return end
        local ch = lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if JumpDown() and not hb._jumpRequested and not hb._jumpCooldown then
            TriggerJump(hb, now)
        end
        if not hb._jumpRequested then
            boostOn = false
            return
        end
        local bv = hb._bodyVelocity
        if not bv or not bv.Parent then return end
        local vy = hrp.AssemblyLinearVelocity.Y
        if not boostOn and now > jumpAt + 0.12 and vy < 10 then
            boostOn = true
        end
        if boostOn then
            local tv = bv.Velocity
            local ny = math.min(45, math.max(tv.Y, vy) + 3.2)
            if ny > tv.Y then
                bv.Velocity = Vector3.new(tv.X, ny, tv.Z)
            end
        end
    end

    local function DMT()
        hideUntil = 0
        revealed = false
        mounting = false
        mountToken = mountToken + 1
        StopBoardAnims()
        SetToolHidden(false)
        SOF()
        if capc then
            capc:Disconnect()
            capc = nil
        end
        if drv then
            pcall(function() drv:dismount() end)
            drv = nil
        end
        if wld then
            wld:Destroy()
            wld = nil
        end
        if realFx then
            for _, fx in ipairs(realFx) do
                pcall(function() fx:Destroy() end)
            end
            realFx = nil
        end
        if cur then
            pcall(function() cs:RemoveTag(cur, "LoveboardBoard") end)
            local p = cur.Parent
            cur:Destroy()
            if p and p.Name == "LoveboardBaseModel" then
                p:Destroy()
            end
            cur = nil
        end
        carryOn = false
        RelAllCarry()
        boostOn = false
        local ch = lp.Character
        if ch then
            local hum = ch:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.PlatformStand = false
                pcall(function()
                    hum:ChangeState(Enum.HumanoidStateType.Freefall)
                end)
            end
            local hrp = ch:FindFirstChild("HumanoidRootPart")
            if hrp then
                local v = hrp.AssemblyLinearVelocity
                hrp.AssemblyLinearVelocity = Vector3.new(math.clamp(v.X, -18, 18), math.clamp(v.Y, -60, 6), math.clamp(v.Z, -18, 18))
            end
        end
    end

    local function DoMount()
        if drv or not hbc then return end
        if IsRagdollBlocked() then return end
        if IsLoveboardBlockedByMap() then
            unableLock = true
            return
        end
        local ch = lp.Character
        if not ch then return end
        local hrp = ch:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if not bmd then bmd = GMD() end
        if type(hbc.canUse) == "function" then
            local ok, can = pcall(hbc.canUse, hbc, bmd)
            if ok and can == false then
                unableLock = true
                return
            end
        end
        if type(hbc.CanUse) == "function" then
            local ok, can = pcall(hbc.CanUse, hbc, bmd)
            if ok and can == false then
                unableLock = true
                return
            end
        end
        if not hrp:FindFirstChildOfClass("Attachment") then
            local a = Instance.new("Attachment")
            a.Name = "RootAttachment"
            a.Parent = hrp
        end
        local b = bmd:Clone()
        b.Name = "Base"
        b.Anchored = false
        b.CanCollide = false
        b.Massless = true
        b.Parent = workspace
        b.CFrame = hrp.CFrame * CFrame.new(CFG.lx, CFG.oy, CFG.lz or 0) * CFrame.Angles(0, CFG.ry, 0)
        b.Transparency = 1
        local w = Instance.new("WeldConstraint")
        w.Part0 = b
        w.Part1 = hrp
        w.Parent = b
        local c = hbc.new(b)
        c:Init(b)
        drv = c
        cur = b
        wld = w
        if drv and drv.hoverboard and drv.hoverboard._bodyVelocity then
            drv.hoverboard._bodyVelocity.MaxForce = Vector3.new(1e7, 1e7, 1e7)
        end
        RefreshRaycastFilter()
        if not capc then
            capc = rvs.RenderStepped:Connect(VCP)
        end
        hideUntil = os.clock() + CFG.mountDelay
    end

    local function MNT()
        if mounting or drv or not hbc then return end
        if IsRagdollBlocked() then return end
        if IsLoveboardBlockedByMap() then
            unableLock = true
            return
        end
        DoMount()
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
        if not Client then return false end
        local ok, data = pcall(function() return Client:GetReplion("Data") end)
        if not ok or not data then return false end
        local ok2, inv = pcall(function() return data:Get("NewInventory.Items") end)
        if not ok2 or not inv then return false end
        for _, list in pairs(inv) do
            for _, item in pairs(list) do
                if item and item.Name == weaponName then return true end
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
                pcall(function() cs:AddTag(tool, tag) end)
            end
        end
    end

    local function IsLoveboardTool(tool)
        if not tool or not tool:IsA("Tool") then return false end
        local nm = tostring(tool.Name):lower()
        if nm == "loveboard" then return true end
        local orig = tool:GetAttribute("OriginalWeapon")
        if orig and tostring(orig):lower() == "loveboard" then return true end
        return false
    end

    local function FindLoveboardTool()
        local ch = lp.Character
        if ch then
            for _, c in ipairs(ch:GetChildren()) do
                if IsLoveboardTool(c) then return c end
            end
        end
        local bp = lp:FindFirstChild("Backpack")
        if bp then
            for _, c in ipairs(bp:GetChildren()) do
                if IsLoveboardTool(c) then return c end
            end
        end
        return nil
    end

    local function HasLoveboardToolNow()
        return FindLoveboardTool() ~= nil
    end

    local function RPL()
        if rpd then return true end
        local Modules = rp:FindFirstChild("Modules")
        local rm = Modules and Modules:FindFirstChild("Replion")
        if not rm then return false end
        local ok, res = pcall(require, rm)
        if not ok or type(res) ~= "table" then return false end
        Client = res.Client
        if not Client then return false end
        local dt = nil
        pcall(function()
            if Client.WaitReplion then dt = Client:WaitReplion("Data") end
        end)
        if not dt then
            pcall(function()
                if Client.GetReplion then dt = Client:GetReplion("Data") end
            end)
        end
        if not dt then return false end
        if not AlreadyOwns(CFG.nm) then
            local id = GenerateRealisticId()
            local ok3 = pcall(function()
                dt:_set("NewInventory.Items.Weapon." .. id, { Name = CFG.nm, Id = id, Equipped = false })
            end)
            if not ok3 then return false end
        end
        rpd = true
        return true
    end

    local function GiveWeapon(weaponName)
        if not Client then RPL() end
        if not Client then return nil end
        local Shared = rp:FindFirstChild("Shared")
        local WeaponsData = {}
        local w = Shared and Shared:FindFirstChild("Weapons")
        if w then
            local ok, res = pcall(require, w)
            if ok and type(res) == "table" then WeaponsData = res end
        end
        local weaponInfo = WeaponsData[weaponName]
        if not weaponInfo then return nil end
        local existing = FindLoveboardTool()
        if existing then return existing end
        local ok2, dataReplion = pcall(function() return Client:GetReplion("Data") end)
        if not ok2 or not dataReplion then return nil end
        local owns = AlreadyOwns(weaponName)
        if not owns then
            local newId = GenerateRealisticId()
            local newItem = { Name = weaponName, Id = newId, Equipped = false }
            local ok3 = pcall(function()
                dataReplion:_set("NewInventory.Items.Weapon." .. newId, newItem)
            end)
            if not ok3 then return nil end
        end
        local backpack = lp:FindFirstChildOfClass("Backpack")
        if not backpack then return nil end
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
            pcall(function() handle.MeshSize = CFG.ms end)
            handle.Parent = tool
        end
        AddWeaponTags(tool, weaponName, weaponInfo)
        if not tool:GetAttribute("AdminTemp") then tool:SetAttribute("AdminTemp", true) end
        if not tool:GetAttribute("OriginalWeapon") then tool:SetAttribute("OriginalWeapon", weaponName) end
        return tool
    end

    local function ApplyToolAppearance(t)
        if not t then return end
        local h = t:FindFirstChild("Handle")
        if not h then return end
        h.Anchored = false
        h.CanCollide = false
        h.Massless = true
        h.Transparency = 0
        h.Size = CFG.bs
        if h:IsA("MeshPart") then
            pcall(function() h.MeshSize = CFG.ms end)
        end
        local p, r = CFG.hp, CFG.hr
        t.Grip = CFrame.new(p.X, p.Y, p.Z) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
    end

    local wired = {}

    local function WireTool(tool)
        if not tool or wired[tool] then return end
        wired[tool] = true
        ApplyToolAppearance(tool)
        htl = tool
        pcall(function()
            tool.Activated:Connect(function()
                if IsRagdollBlocked() then
                    if drv then DMT() end
                    return
                end
                if drv then
                    DMT()
                else
                    MNT()
                end
            end)
            tool.Unequipped:Connect(function()
                if drv then DMT() end
            end)
            tool.Equipped:Connect(function()
                ApplyToolAppearance(tool)
            end)
        end)
    end

    local function MKT()
        local bp = lp:FindFirstChildOfClass("Backpack")
        if not bp then return end
        local t = FindLoveboardTool()
        if not t then t = GiveWeapon(CFG.nm) end
        if not t then return end
        if t.Parent ~= bp then t.Parent = bp end
        WireTool(t)
    end

    local function TGL()
        if unableLock then return end
        if IsRagdollBlocked() then
            if drv then DMT() end
            return
        end
        if drv then
            DMT()
            return
        end
        local ch = lp.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local tool = FindLoveboardTool()
        if tool and hum and tool.Parent ~= ch then
            pcall(function() hum:EquipTool(tool) end)
        end
        MNT()
    end

    uis.InputBegan:Connect(function(ip, gp)
        if gp then return end
        if ip.KeyCode == Enum.KeyCode.Space then
            jumpHeld = true
            jumpLatch = os.clock() + 0.35
        end
        if ip.KeyCode == Enum.KeyCode.G then
            TGL()
        end
    end)

    uis.InputEnded:Connect(function(ip)
        if ip.KeyCode == Enum.KeyCode.Space then
            jumpHeld = false
        end
    end)

    uis.JumpRequest:Connect(function()
        jumpLatch = os.clock() + 0.35
    end)

    rvs.Stepped:Connect(CarryTick)

    local function ScanTools()
        local ch = lp.Character
        if ch then
            for _, c in ipairs(ch:GetChildren()) do
                if IsLoveboardTool(c) then WireTool(c) end
            end
        end
        local bp = lp:FindFirstChild("Backpack")
        if bp then
            for _, c in ipairs(bp:GetChildren()) do
                if IsLoveboardTool(c) then WireTool(c) end
            end
        end
        if not HasLoveboardToolNow() then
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
        unableLock = false
        mounting = false
        hideUntil = 0
        revealed = false
        DMT()
        wired = {}
        jumpHeld = false
        jumpLatch = 0
        task.wait(0.5)
        BindHum(lp.Character)
        MKT()
        if not rpd then
            task.spawn(RPL)
        end
    end

    lp.CharacterAdded:Connect(RST)

    if lp.Character then
        task.spawn(RST)
    end

    lp.CharacterRemoving:Connect(function()
        DMT()
        if humConn then
            humConn:Disconnect()
            humConn = nil
        end
    end)

    task.spawn(function()
        while task.wait(3) do
            if not htl or not htl.Parent then MKT() end
            if not rpd then task.spawn(RPL) end
        end
    end)

    local function SetupRemoteTrigger()
        local Modules = rp:FindFirstChild("Modules")
        if not Modules then return end
        local function tryHook(remote)
            if not remote or remote:GetAttribute("__LB_Hooked") then return end
            remote:SetAttribute("__LB_Hooked", true)
            local oldFire
            oldFire = hookfunction(remote.FireServer, function(self, ...)
                local args = { ... }
                if args[1] == true and not drv then
                    local ch = lp.Character
                    local holding = false
                    if ch then
                        for _, c in ipairs(ch:GetChildren()) do
                            if IsLoveboardTool(c) then
                                holding = true
                                break
                            end
                        end
                    end
                    if holding and not IsRagdollBlocked() and not IsLoveboardBlockedByMap() then
                        task.delay(0.05, function()
                            if not drv and not IsRagdollBlocked() and not IsLoveboardBlockedByMap() then
                                DoMount()
                            end
                        end)
                    end
                end
                return oldFire(self, ...)
            end)
        end
        local function scan()
            local Net = Modules:FindFirstChild("Net")
            if not Net then return end
            local r = Net:FindFirstChild("RE/GetBoard")
            if r and r:IsA("RemoteEvent") then tryHook(r) end
        end
        scan()
        Modules.DescendantAdded:Connect(function(d)
            if d.Name == "RE/GetBoard" and d:IsA("RemoteEvent") then
                tryHook(d)
            end
        end)
    end

    task.spawn(SetupRemoteTrigger)

    GetBoardSignal.Event:Connect(function()
        if not drv then
            MNT()
        end
    end)

    _G.LoveboardCombo = {
        begin = function() end,
        ["end"] = function() end,
        isActive = function() return drv ~= nil end,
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
        InstallGetBoardSpy()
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
