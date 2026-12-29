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

local function RunLoveboard()
    local __rp = game:GetService("ReplicatedStorage")
    local __cs = game:GetService("CollectionService")
    local __pl = game:GetService("Players")
    local __uis = game:GetService("UserInputService")
    local __tws = game:GetService("TweenService")
    local __rvs = game:GetService("RunService")
    local __lp = __pl.LocalPlayer

    local __CFG = {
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

    local __mod = __rp:WaitForChild("Modules", 20)
    local __hbc = nil
    if __mod and __mod:FindFirstChild("Flipper") then
        local __hm = __mod:FindFirstChild("HoverboardController")
        if __hm then
            local __ok, __r = pcall(require, __hm)
            if __ok then
                __hbc = __r
            end
        end
    end

    local __LoveboardRide = nil
    pcall(function()
        local __shared = __rp:FindFirstChild("Shared")
        local __ride = __shared and __shared:FindFirstChild("LoveboardRide")
        if __ride then
            __LoveboardRide = require(__ride)
        end
    end)

    if not workspace:FindFirstChild("Characters") then
        local __f = Instance.new("Folder")
        __f.Name = "Characters"
        __f.Parent = workspace
    end

    if not workspace:FindFirstChild("Debris") then
        local __f = Instance.new("Folder")
        __f.Name = "Debris"
        __f.Parent = workspace
    end

    local __bmd = nil
    local __tpl = nil
    local __tplIsModel = false
    local __drv = nil
    local __cur = nil
    local __wld = nil
    local __htl = nil
    local __snd = nil
    local __trn = {}
    local __capc = nil
    local __rpd = false
    local __jumpHeld = false
    local __jumpLatch = 0
    local __jumpAt = 0
    local __boostOn = false
    local __carryOn = false
    local __carryNext = 0
    local __humConn = nil
    local __realFx = nil
    local __unableLock = false
    local __animatorRef = nil
    local __idleTrack = nil
    local __rideTrack = nil
    local __animCheckNext = 0
    local __mounting = false
    local __mountToken = 0
    local __hideUntil = 0
    local __revealed = false
    local __Client = nil
    local __comboActive = false
    local __jumpQueued = false
    local __jumpQueueTime = 0
    local __lastJumpFire = 0
    local __toolActivated = false
    local __animMounted = false

    local function __NSQ(points)
        local __kps = {}
        for _, __p in ipairs(points) do
            table.insert(__kps, NumberSequenceKeypoint.new(__p[1], __p[2]))
        end
        return NumberSequence.new(__kps)
    end

    local function __CSQ(r, g, b)
        return ColorSequence.new(Color3.fromRGB(r, g, b))
    end

    local function __CLN(root)
        for _, __d in ipairs(root:GetDescendants()) do
            if __d:IsA("Script") or __d:IsA("LocalScript") or __d:IsA("ModuleScript") then
                __d:Destroy()
            elseif __d:IsA("BodyMover") or __d:IsA("AlignOrientation") or __d:IsA("AlignPosition") or __d:IsA("VectorForce") or __d:IsA("LinearVelocity") or __d:IsA("Torque") then
                __d:Destroy()
            elseif __d:IsA("WeldConstraint") or __d:IsA("Weld") or __d:IsA("Motor6D") or __d:IsA("Snap") then
                local __p0 = __d.Part0
                local __p1 = __d.Part1
                if not (__p0 and __p1 and __p0:IsDescendantOf(root) and __p1:IsDescendantOf(root)) then
                    __d:Destroy()
                end
            end
        end
    end

    local function __MSH()
        local __h = Instance.new("MeshPart")
        __h.Name = "Base"
        __h.Size = __CFG.bs
        __h.Material = __CFG.mt
        __h.Color = __CFG.cl
        __h.Anchored = false
        __h.CanCollide = false
        __h.Massless = true
        __h.Transparency = 0
        local __ok = pcall(function()
            __h.MeshContent = Content.fromUri(__CFG.mi)
            __h.TextureContent = Content.fromUri(__CFG.ti)
        end)
        if not __ok then
            pcall(function()
                __h.MeshId = __CFG.mi
                __h.TextureID = __CFG.ti
            end)
        end
        pcall(function()
            __h.MeshSize = __CFG.ms
        end)
        return __h
    end

    local function __FBP()
        if __tpl then
            local __ok, __c = pcall(function()
                return __tpl:Clone()
            end)
            if __ok and __c then
                return __c
            end
            __tpl = nil
        end
        local __exe = __rp:FindFirstChild("exe_storage")
        local __tools = __exe and __exe:FindFirstChild("tools")
        if __tools then
            for _, __c in ipairs(__tools:GetChildren()) do
                if __c:IsA("Tool") and ((__c:GetAttribute("ToolName") == "Loveboard") or (__c.Name:lower() == "loveboard")) then
                    local __h = __c:FindFirstChild("Handle")
                    if not (__h and __h:IsA("BasePart")) then
                        __h = __c:FindFirstChildWhichIsA("BasePart", true)
                    end
                    if __h then
                        local __ok, __cl = pcall(function()
                            return __h:Clone()
                        end)
                        if __ok and __cl then
                            __tpl = __cl
                            __tplIsModel = false
                            break
                        end
                    end
                end
            end
        end
        if __tpl then
            __CLN(__tpl)
            __tpl.Anchored = false
            __tpl.CanCollide = false
            __tpl.Massless = true
            local __ok, __c = pcall(function()
                return __tpl:Clone()
            end)
            if __ok and __c then
                return __c
            end
            __tpl = nil
        end
        return __MSH()
    end

    local function __GMD()
        local __b = __FBP()
        __b.Name = "Base"
        __b.Anchored = true
        __b.CanCollide = false
        __b.Massless = true
        if not __b:GetAttribute("LoveboardSkin") then
            __b:SetAttribute("LoveboardSkin", __CFG.sk)
        end
        return __b
    end

    local function __EFX(part)
        local __glow = Instance.new("ParticleEmitter")
        __glow.Name = "Glow"
        __glow.Texture = "rbxassetid://18189235524"
        __glow.Color = __CSQ(255, 143, 253)
        __glow.Size = __NSQ({ { 0, 1.8 }, { 1, 1.8 } })
        __glow.Transparency = __NSQ({ { 0, 1.0 }, { 0.3, 0.75 }, { 1, 1.0 } })
        __glow.Lifetime = NumberRange.new(0.4, 0.4)
        __glow.Rate = 8
        __glow.Speed = NumberRange.new(0.001, 0.001)
        __glow.SpreadAngle = Vector2.new(0, 0)
        __glow.Rotation = NumberRange.new(0, 0)
        __glow.RotSpeed = NumberRange.new(0, 0)
        __glow.Acceleration = Vector3.new(0, 0, 0)
        __glow.Drag = 0
        __glow.EmissionDirection = Enum.NormalId.Top
        __glow.LightEmission = 0.6
        __glow.LightInfluence = 0
        __glow.ZOffset = 0
        __glow.LockedToPart = true
        __glow.Orientation = Enum.ParticleOrientation.FacingCamera
        __glow.Enabled = true
        __glow.Parent = part

        local __stars = Instance.new("ParticleEmitter")
        __stars.Name = "Stars"
        __stars.Texture = "rbxassetid://18189333367"
        __stars.Color = __CSQ(132, 70, 255)
        __stars.Size = __NSQ({ { 0, 0 }, { 0.5, 0.18 }, { 1, 0 } })
        __stars.Transparency = __NSQ({ { 0, 0 }, { 1, 0 } })
        __stars.Lifetime = NumberRange.new(0.5, 0.7)
        __stars.Rate = 5
        __stars.Speed = NumberRange.new(0.8, 1.5)
        __stars.SpreadAngle = Vector2.new(20, 20)
        __stars.Rotation = NumberRange.new(0, 0)
        __stars.RotSpeed = NumberRange.new(0, 0)
        __stars.Acceleration = Vector3.new(0, 1.0, 0)
        __stars.Drag = 1.0
        __stars.EmissionDirection = Enum.NormalId.Top
        __stars.LightEmission = 0.8
        __stars.LightInfluence = 0
        __stars.ZOffset = 1
        __stars.LockedToPart = true
        __stars.Orientation = Enum.ParticleOrientation.FacingCamera
        __stars.Enabled = true
        __stars.Parent = part

        local __heartsMain = Instance.new("ParticleEmitter")
        __heartsMain.Name = "Hearts"
        __heartsMain.Texture = "rbxassetid://18189383435"
        __heartsMain.Color = __CSQ(255, 85, 238)
        __heartsMain.Size = __NSQ({ { 0, 0 }, { 0.501, 0.16 }, { 0.699, 0 }, { 1, 0.4 } })
        __heartsMain.Transparency = __NSQ({ { 0, 0 }, { 0.414, 0.65 }, { 0.699, 0 }, { 1, 1 } })
        __heartsMain.Lifetime = NumberRange.new(0.6, 0.9)
        __heartsMain.Rate = 10
        __heartsMain.Speed = NumberRange.new(0.8, 1.6)
        __heartsMain.SpreadAngle = Vector2.new(25, 25)
        __heartsMain.Rotation = NumberRange.new(0, 0)
        __heartsMain.RotSpeed = NumberRange.new(0, 0)
        __heartsMain.Acceleration = Vector3.new(0, 1.5, 0)
        __heartsMain.Drag = 1.0
        __heartsMain.EmissionDirection = Enum.NormalId.Top
        __heartsMain.LightEmission = 0.8
        __heartsMain.LightInfluence = 0
        __heartsMain.ZOffset = 1
        __heartsMain.LockedToPart = true
        __heartsMain.Orientation = Enum.ParticleOrientation.FacingCamera
        __heartsMain.Enabled = true
        __heartsMain.Parent = part

        local __attL = Instance.new("Attachment")
        __attL.Name = "HeartAttLeft"
        __attL.Position = Vector3.new(-1.150, -0.200, 0.025)
        __attL.Orientation = Vector3.new(0, 0, 0)
        __attL.Parent = part

        local __heartsL = Instance.new("ParticleEmitter")
        __heartsL.Name = "Hearts"
        __heartsL.Texture = "rbxassetid://18189383435"
        __heartsL.Color = __CSQ(255, 85, 238)
        __heartsL.Size = __NSQ({
            { 0.0, 0.0 }, { 0.1, 0.171 }, { 0.2, 0.308 }, { 0.3, 0.426 },
            { 0.4, 0.532 }, { 0.5, 0.628 }, { 0.6, 0.717 }, { 0.7, 0.799 },
            { 0.8, 0.875 }, { 0.9, 0.945 }, { 1.0, 1.0 }
        })
        __heartsL.Transparency = __NSQ({ { 0, 0 }, { 1, 1 } })
        __heartsL.Lifetime = NumberRange.new(0.25, 0.25)
        __heartsL.Rate = 20
        __heartsL.Speed = NumberRange.new(5, 5)
        __heartsL.SpreadAngle = Vector2.new(0, 0)
        __heartsL.Rotation = NumberRange.new(-360, 360)
        __heartsL.RotSpeed = NumberRange.new(0, 0)
        __heartsL.Acceleration = Vector3.new(0, 0, 0)
        __heartsL.Drag = 2
        __heartsL.EmissionDirection = Enum.NormalId.Bottom
        __heartsL.LightEmission = 1
        __heartsL.LightInfluence = 0
        __heartsL.ZOffset = 0
        __heartsL.LockedToPart = true
        __heartsL.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
        __heartsL.Enabled = true
        __heartsL.Parent = __attL

        local __attR = Instance.new("Attachment")
        __attR.Name = "HeartAttRight"
        __attR.Position = Vector3.new(1.350, -0.200, 0.025)
        __attR.Orientation = Vector3.new(0, 0, 0)
        __attR.Parent = part

        local __heartsR = Instance.new("ParticleEmitter")
        __heartsR.Name = "Hearts"
        __heartsR.Texture = "rbxassetid://18189383435"
        __heartsR.Color = __CSQ(255, 85, 238)
        __heartsR.Size = __heartsL.Size
        __heartsR.Transparency = __heartsL.Transparency
        __heartsR.Lifetime = NumberRange.new(0.25, 0.25)
        __heartsR.Rate = 20
        __heartsR.Speed = NumberRange.new(5, 5)
        __heartsR.SpreadAngle = Vector2.new(0, 0)
        __heartsR.Rotation = NumberRange.new(-360, 360)
        __heartsR.RotSpeed = NumberRange.new(0, 0)
        __heartsR.Acceleration = Vector3.new(0, 0, 0)
        __heartsR.Drag = 2
        __heartsR.EmissionDirection = Enum.NormalId.Bottom
        __heartsR.LightEmission = 1
        __heartsR.LightInfluence = 0
        __heartsR.ZOffset = 0
        __heartsR.LockedToPart = true
        __heartsR.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
        __heartsR.Enabled = true
        __heartsR.Parent = __attR

        local __mid = Instance.new("Attachment")
        __mid.Name = "Middle"
        __mid.Position = Vector3.new(0, 0, 0)
        __mid.Parent = part

        local __lt = Instance.new("PointLight")
        __lt.Name = "Light"
        __lt.Color = Color3.fromRGB(255, 180, 254)
        __lt.Brightness = 0.6
        __lt.Range = 4
        __lt.Enabled = true
        __lt.Parent = __mid
    end

    local function __SND(ch)
        if __snd and __snd.Parent then
            return
        end
        local __hrp = ch:FindFirstChild("HumanoidRootPart") or ch
        local __s = Instance.new("Sound")
        __s.Name = "LoveboardSoundPersistent"
        __s.SoundId = __CFG.sd
        __s.Looped = true
        __s.Volume = 0
        __s.Parent = __hrp
        __snd = __s
        if not __snd.IsPlaying then
            __snd.TimePosition = 0
            __snd.Volume = 0
            __snd:Play()
        end
        local __tw = __tws:Create(__snd, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Volume = 0.5 })
        __tw:Play()
    end

    local function __SOF()
        if not __snd or not __snd.Parent then
            return
        end
        local __tw = __tws:Create(__snd, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Volume = 0 })
        __tw:Play()
        task.delay(0.3, function()
            if __snd and __snd.Parent then
                pcall(function()
                    __snd:Stop()
                    __snd.TimePosition = 0
                    __snd.Volume = 0
                end)
            end
        end)
    end

    local function __VCP()
        if not __drv then
            return
        end
        local __ch = __lp.Character
        local __hrp = __ch and __ch:FindFirstChild("HumanoidRootPart")
        if not __hrp then
            return
        end
        local __v = __hrp.AssemblyLinearVelocity
        if __v.Y > __CFG.jm then
            __hrp.AssemblyLinearVelocity = Vector3.new(__v.X, __CFG.jm, __v.Z)
        end
    end

    local function __NameLooksCarry(k)
        local __s = string.lower(tostring(k))
        if __s:find("egg") then
            return false
        end
        return __s:find("carry") ~= nil or __s:find("grab") ~= nil or __s:find("drag") ~= nil or __s:find("hold") ~= nil or __s:find("pickup") ~= nil or __s:find("picked") ~= nil
    end

    local function __AttrSaysCarry()
        for _, __inst in ipairs({ __lp, __lp.Character }) do
            if __inst then
                local __ok, __at = pcall(function()
                    return __inst:GetAttributes()
                end)
                if __ok and type(__at) == "table" then
                    for __k, __v in pairs(__at) do
                        if __NameLooksCarry(__k) and __v ~= nil and __v ~= false and __v ~= 0 then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end

    local function __NearChars(rad)
        local __out = {}
        local __ch = __lp.Character
        local __hrp = __ch and __ch:FindFirstChild("HumanoidRootPart")
        if not __hrp then
            return __out
        end
        for _, __p in ipairs(__pl:GetPlayers()) do
            if __p ~= __lp then
                local __oc = __p.Character
                local __oh = __oc and __oc:FindFirstChild("HumanoidRootPart")
                if __oh and (__oh.Position - __hrp.Position).Magnitude <= rad then
                    table.insert(__out, __oc)
                end
            end
        end
        return __out
    end

    local function __MassSaysCarry()
        local __ch = __lp.Character
        local __hrp = __ch and __ch:FindFirstChild("HumanoidRootPart")
        if not __hrp then
            return false
        end
        local __ok, __asm = pcall(function()
            return __hrp.AssemblyMass
        end)
        if not __ok or type(__asm) ~= "number" then
            return false
        end
        local __own = 0
        for _, __d in ipairs(__ch:GetDescendants()) do
            if __d:IsA("BasePart") then
                local __ok2, __m = pcall(function()
                    return __d:GetMass()
                end)
                if __ok2 and type(__m) == "number" then
                    __own = __own + __m
                end
            end
        end
        if __own < 1 then
            return false
        end
        return __asm > __own * 1.45
    end

    local function __ConstraintSaysCarry(near)
        local __ch = __lp.Character
        if not __ch then
            return false
        end
        local __mine = {}
        for _, __d in ipairs(__ch:GetDescendants()) do
            __mine[__d] = true
        end
        if __cur then
            __mine[__cur] = true
        end
        for _, __oc in ipairs(near) do
            for _, __d in ipairs(__oc:GetDescendants()) do
                if __d:IsA("JointInstance") or __d:IsA("WeldConstraint") or __d:IsA("Constraint") then
                    local __hit = false
                    pcall(function()
                        if __d.Part0 and __mine[__d.Part0] then
                            __hit = true
                        end
                        if __d.Part1 and __mine[__d.Part1] then
                            __hit = true
                        end
                    end)
                    if not __hit then
                        pcall(function()
                            local __a0 = __d.Attachment0
                            local __a1 = __d.Attachment1
                            if __a0 and __mine[__a0.Parent] then
                                __hit = true
                            end
                            if __a1 and __mine[__a1.Parent] then
                                __hit = true
                            end
                        end)
                    end
                    if __hit then
                        return true
                    end
                end
            end
        end
        return false
    end

    local __carried = {}

    local function __LinkedToMe(oc)
        local __ch = __lp.Character
        if not __ch or not oc then
            return false
        end
        local __myHrp = __ch:FindFirstChild("HumanoidRootPart")
        local __oh = oc:FindFirstChild("HumanoidRootPart")
        if not __myHrp or not __oh then
            return false
        end
        local __pw = __myHrp:FindFirstChild("PlayerWeldCarry")
        if __pw and (__pw:IsA("Weld") or __pw:IsA("WeldConstraint") or __pw:IsA("JointInstance")) then
            local __p0, __p1 = __pw.Part0, __pw.Part1
            local function __isMe(x) return x == __myHrp or x:IsDescendantOf(__ch) end
            local function __isOh(x) return x == __oh or x:IsDescendantOf(oc) end
            if __p0 and __p1 then
                if (__isMe(__p0) and __isOh(__p1)) or (__isMe(__p1) and __isOh(__p0)) then
                    return true
                end
            end
        end
        local __mine = {}
        for _, __d in ipairs(__ch:GetDescendants()) do
            __mine[__d] = true
        end
        if __cur then
            __mine[__cur] = true
        end
        for _, __root in ipairs({ __ch, oc }) do
            for _, __d in ipairs(__root:GetDescendants()) do
                if __d:IsA("JointInstance") or __d:IsA("WeldConstraint") or __d:IsA("Constraint") then
                    local __p0, __p1 = __d.Part0, __d.Part1
                    if __p0 and __p1 then
                        local __p0Me = __mine[__p0] or __p0 == __myHrp
                        local __p1Me = __mine[__p1] or __p1 == __myHrp
                        local __p0Oh = __p0 == __oh or __p0:IsDescendantOf(oc)
                        local __p1Oh = __p1 == __oh or __p1:IsDescendantOf(oc)
                        if (__p0Me and __p1Oh) or (__p1Me and __p0Oh) then
                            return true
                        end
                    end
                    local __a0, __a1 = __d.Attachment0, __d.Attachment1
                    if __a0 and __a1 then
                        local __q0, __q1 = __a0.Parent, __a1.Parent
                        local __q0Me = __mine[__q0] or __q0 == __myHrp
                        local __q1Me = __mine[__q1] or __q1 == __myHrp
                        local __q0Oh = __q0 == __oh or __q0:IsDescendantOf(oc)
                        local __q1Oh = __q1 == __oh or __q1:IsDescendantOf(oc)
                        if (__q0Me and __q1Oh) or (__q1Me and __q0Oh) then
                            return true
                        end
                    end
                end
            end
        end
        return false
    end

    local function __AddToRaycastFilter(inst)
        if not (__drv and __drv.hoverboard and __drv.hoverboard._raycastParams) then
            return
        end
        local __filter = __drv.hoverboard._raycastParams.FilterDescendantsInstances
        if type(__filter) ~= "table" then
            return
        end
        for _, __v in ipairs(__filter) do
            if __v == inst then
                return
            end
        end
        table.insert(__filter, inst)
    end

    local function __RefreshRaycastFilter()
        if not (__drv and __drv.hoverboard and __drv.hoverboard._raycastParams) then
            return
        end
        for _, __p in ipairs(__pl:GetPlayers()) do
            if __p ~= __lp and __p.Character then
                __AddToRaycastFilter(__p.Character)
            end
        end
    end

    local function __RelCarry(oc)
        local __rec = __carried[oc]
        if not __rec then
            return
        end
        __carried[oc] = nil
        pcall(function()
            if __rec.align then
                __rec.align:Destroy()
            end
        end)
        pcall(function()
            if __rec.force then
                __rec.force:Destroy()
            end
        end)
        pcall(function()
            if __rec.att then
                __rec.att:Destroy()
            end
        end)
        if oc and oc.Parent then
            local __h = oc:FindFirstChildOfClass("Humanoid")
            if __h then
                pcall(function()
                    __h.PlatformStand = false
                    __h.AutoRotate = true
                end)
            end
        end
    end

    local function __RelAllCarry()
        local __lst = {}
        for __oc in pairs(__carried) do
            table.insert(__lst, __oc)
        end
        for _, __oc in ipairs(__lst) do
            __RelCarry(__oc)
        end
    end

    local function __CarryTarget()
        local __ch = __lp.Character
        local __hrp = __ch and __ch:FindFirstChild("HumanoidRootPart")
        if not __hrp then
            return nil
        end
        local __best = nil
        local __bestd = 99
        for _, __p in ipairs(__pl:GetPlayers()) do
            if __p ~= __lp then
                local __oc = __p.Character
                local __oh = __oc and __oc:FindFirstChild("HumanoidRootPart")
                if __oh and __oh.Parent and __oc:FindFirstChildOfClass("Humanoid") then
                    local __d = (__oh.Position - __hrp.Position).Magnitude
                    if __d <= 10 then
                        local __linked = __LinkedToMe(__oc)
                        if (__linked or __d <= 5.5) and __d < __bestd then
                            __best = __oc
                            __bestd = __d
                        end
                    end
                end
            end
        end
        return __best
    end

    local function __HoldCarry(oc)
        local __ch = __lp.Character
        local __hrp = __ch and __ch:FindFirstChild("HumanoidRootPart")
        local __oh = oc and oc:FindFirstChild("HumanoidRootPart")
        local __hum = oc and oc:FindFirstChildOfClass("Humanoid")
        if not (__hrp and __oh and __hum) then
            return
        end
        __AddToRaycastFilter(oc)
        local __linked = __LinkedToMe(oc)
        if __linked then
            local __rec = __carried[oc]
            if not __rec then
                __rec = { linked = true }
                __carried[oc] = __rec
            end
            pcall(function()
                __hum.PlatformStand = true
                __hum.AutoRotate = false
            end)
            return
        end
        local __rec = __carried[oc]
        if not __rec or not __rec.force or not __rec.force.Parent or not __rec.align or not __rec.align.Parent then
            if __rec then
                __RelCarry(oc)
            end
            local __att = Instance.new("Attachment")
            __att.Name = "LoveboardCarry"
            __att.Parent = __oh
            local __f = Instance.new("VectorForce")
            __f.Name = "LoveboardNoGrav"
            __f.Attachment0 = __att
            __f.RelativeTo = Enum.ActuatorRelativeTo.World
            __f.ApplyAtCenterOfMass = true
            __f.Force = Vector3.new(0, __oh.AssemblyMass * workspace.Gravity, 0)
            __f.Parent = __oh
            local __a = Instance.new("AlignOrientation")
            __a.Name = "LoveboardAngle"
            __a.Attachment0 = __att
            __a.Mode = Enum.OrientationAlignmentMode.OneAttachment
            __a.RigidityEnabled = true
            __a.ReactionTorqueEnabled = false
            __a.Parent = __oh
            __rec = { att = __att, force = __f, align = __a }
            __carried[oc] = __rec
        end
        pcall(function()
            __hum.PlatformStand = true
            __hum.AutoRotate = false
        end)
        pcall(function()
            __rec.force.Force = Vector3.new(0, __oh.AssemblyMass * workspace.Gravity, 0)
        end)
        local __base = __hrp.CFrame
        local __targetC = CFrame.new(__oh.Position) * (__base - __base.Position)
        pcall(function()
            __rec.align.CFrame = __targetC
        end)
        local __vy = __hrp.AssemblyLinearVelocity.Y
        local __v = __oh.AssemblyLinearVelocity
        if math.abs(__v.Y - __vy) > 0.5 then
            pcall(function()
                __oh.AssemblyLinearVelocity = Vector3.new(__v.X, __vy, __v.Z)
            end)
        end
    end

    local function __CheckCarry()
        if __AttrSaysCarry() then
            return true
        end
        local __near = __NearChars(14)
        if #__near == 0 then
            return false
        end
        local __ch = __lp.Character
        local __hrp = __ch and __ch:FindFirstChild("HumanoidRootPart")
        if __hrp then
            for _, __oc in ipairs(__near) do
                local __oh = __oc:FindFirstChild("HumanoidRootPart")
                if __oh and (__oh.Position - __hrp.Position).Magnitude <= 5.5 then
                    return true
                end
            end
        end
        if __MassSaysCarry() then
            return true
        end
        return __ConstraintSaysCarry(__near)
    end

    local function __IsRagdollBlocked()
        local __ch = __lp.Character
        if not __ch then
            return true
        end
        if __ch:FindFirstChild("RagdollTrigger") or __ch:FindFirstChild("Dead") or __ch:FindFirstChild("BeingCarried") or __ch:FindFirstChild("stunned") then
            return true
        end
        local __hum = __ch:FindFirstChildOfClass("Humanoid")
        if not __hum then
            return true
        end
        if __hum.Health <= 0 then
            return true
        end
        local __ok, __rag = pcall(function()
            return __hum:GetAttribute("Ragdoll") or __ch:GetAttribute("Ragdoll") or __lp:GetAttribute("Ragdoll")
        end)
        if __ok and __rag then
            return true
        end
        local __state = __hum:GetState()
        if __state == Enum.HumanoidStateType.Ragdoll or __state == Enum.HumanoidStateType.Dead then
            return true
        end
        return false
    end

    local function __IsLoveboardBlockedByMap()
        if __unableLock then
            return true
        end
        local __ch = __lp.Character
        if __ch then
            for __k, __v in pairs(__ch:GetAttributes()) do
                local __s = string.lower(__k)
                if (__s:find("loveboard") or __s:find("hover")) and (__v == false or __v == "false" or __v == 0 or __s:find("block") or __s:find("disabl")) then
                    return true
                end
            end
        end
        for __k, __v in pairs(workspace:GetAttributes()) do
            local __s = string.lower(__k)
            if (__s:find("loveboard") or __s:find("hover")) and (__v == false or __v == "false" or __v == 0 or __s:find("block") or __s:find("disabl")) then
                return true
            end
        end
        if __drv and __drv.hoverboard then
            local __hb = __drv.hoverboard
            if __hb._blocked == true or __hb._disabled == true or __hb._canUse == false then
                return true
            end
        end
        return false
    end

    local function __JumpDown()
        if __jumpHeld or os.clock() < __jumpLatch then
            return true
        end
        local __ch = __lp.Character
        local __hum = __ch and __ch:FindFirstChildOfClass("Humanoid")
        if __hum and __hum.Jump then
            return true
        end
        if __uis:IsKeyDown(Enum.KeyCode.Space) or __uis:IsKeyDown(Enum.KeyCode.ButtonA) then
            return true
        end
        return false
    end

    local function __BindHum(ch)
        if __humConn then
            __humConn:Disconnect()
            __humConn = nil
        end
        if not ch then
            return
        end
        local __hum = ch:FindFirstChildOfClass("Humanoid")
        if not __hum then
            return
        end
        __humConn = __hum:GetPropertyChangedSignal("Jump"):Connect(function()
            if __hum.Jump then
                __jumpLatch = os.clock() + 0.5
                if __drv and __drv.hoverboard then
                    local __hb = __drv.hoverboard
                    local __now = os.clock()
                    if __now - __lastJumpFire >= 0.03 then
                        __lastJumpFire = __now
                        __hb._jumpRequested = true
                        __hb._jumpCooldown = false
                        __jumpAt = __now
                        __boostOn = false
                        __jumpQueued = true
                        __jumpQueueTime = __now
                    end
                end
            end
        end)
    end

    local function __TriggerJump(hb, now)
        hb._jumpRequested = true
        hb._jumpCooldown = false
        __jumpAt = now
        __boostOn = false
        __jumpQueued = true
        __jumpQueueTime = now
        task.delay(0.2, function()
            if __drv and __drv.hoverboard == hb then
                hb._jumpRequested = false
                __jumpQueued = false
            end
        end)
    end

    local function __StopBoardAnims()
        if __rideTrack then
            pcall(function()
                __rideTrack:Stop(0)
            end)
            pcall(function()
                __rideTrack:Destroy()
            end)
        end
        if __idleTrack then
            pcall(function()
                __idleTrack:Stop(0)
            end)
            pcall(function()
                __idleTrack:Destroy()
            end)
        end
        __rideTrack = nil
        __idleTrack = nil
        __animatorRef = nil
    end

    local function __SetupBoardAnims(board)
        __StopBoardAnims()
        if not board then
            return
        end
        if not (__LoveboardRide and type(__LoveboardRide) == "table" and type(__LoveboardRide.GetBoardAnimations) == "function") then
            return
        end
        local __ok, __animator, __idleAnim, __rideAnim = pcall(__LoveboardRide.GetBoardAnimations, board, __CFG.sk)
        if not (__ok and __animator) then
            return
        end
        __animatorRef = __animator
        if __idleAnim and __idleAnim.AnimationId ~= "" then
            local __ok2, __tr = pcall(function()
                return __animator:LoadAnimation(__idleAnim)
            end)
            if __ok2 and __tr then
                __tr.Looped = true
                __tr.Priority = Enum.AnimationPriority.Idle
                __idleTrack = __tr
            end
        end
        if __rideAnim and __rideAnim.AnimationId ~= "" then
            local __ok3, __tr = pcall(function()
                return __animator:LoadAnimation(__rideAnim)
            end)
            if __ok3 and __tr then
                __tr.Looped = true
                __tr.Priority = Enum.AnimationPriority.Movement
                __rideTrack = __tr
            end
        end
        if __rideTrack then
            pcall(function()
                __rideTrack:Play(0)
            end)
        end
        if __idleTrack and (not __rideTrack or not __rideTrack.IsPlaying) then
            pcall(function()
                __idleTrack:Play(0)
            end)
        end
    end

    local function __EnsureBoardAnims()
        if not __animatorRef then
            return
        end
        if __rideTrack and not __rideTrack.IsPlaying then
            pcall(function()
                __rideTrack:Play(0)
            end)
        end
        if __idleTrack and not __idleTrack.IsPlaying and (not __rideTrack or not __rideTrack.IsPlaying) then
            pcall(function()
                __idleTrack:Play(0)
            end)
        end
    end

    local function __SetToolHidden(hidden)
        if not __htl then
            return
        end
        if hidden then
            local __h = __htl:FindFirstChild("Handle")
            if __h then
                __trn = {}
                table.insert(__trn, { __h, __h.Transparency })
                __h.Transparency = 1
                for _, __d in ipairs(__h:GetDescendants()) do
                    if __d:IsA("BasePart") then
                        table.insert(__trn, { __d, __d.Transparency })
                        __d.Transparency = 1
                    end
                end
            end
        else
            for _, __o in ipairs(__trn) do
                pcall(function()
                    __o[1].Transparency = __o[2]
                end)
            end
            __trn = {}
        end
    end

    local function __RevealBoard()
        if not __drv or not __cur or __revealed then
            return
        end
        __revealed = true
        __cur.Transparency = 0
        __EFX(__cur)
        if __LoveboardRide and type(__LoveboardRide) == "table" and type(__LoveboardRide.StartBoardEffects) == "function" then
            local __holder = Instance.new("Folder")
            __holder.Name = "LoveboardBaseModel"
            __holder.Parent = workspace
            __cur.Parent = __holder
            local __ok, __list = pcall(__LoveboardRide.StartBoardEffects, __holder, __CFG.sk)
            if __ok and type(__list) == "table" then
                __realFx = __list
            end
        end
        __SetupBoardAnims(__cur)
        __SetToolHidden(true)
        local __ch = __lp.Character
        if __ch then
            __SND(__ch)
        end
    end

    local function __DMT()
        __hideUntil = 0
        __revealed = false
        __mounting = false
        __mountToken = __mountToken + 1
        __animMounted = false
        __StopBoardAnims()
        __SetToolHidden(false)
        __SOF()
        if __capc then
            __capc:Disconnect()
            __capc = nil
        end
        if __drv then
            pcall(function()
                __drv:dismount()
            end)
            __drv = nil
        end
        if __wld then
            __wld:Destroy()
            __wld = nil
        end
        if __realFx then
            for _, __fx in ipairs(__realFx) do
                pcall(function() __fx:Destroy() end)
            end
            __realFx = nil
        end
        if __cur then
            pcall(function() __cs:RemoveTag(__cur, "LoveboardBoard") end)
            local __p = __cur.Parent
            __cur:Destroy()
            if __p and __p.Name == "LoveboardBaseModel" then
                __p:Destroy()
            end
            __cur = nil
        end
        __carryOn = false
        __RelAllCarry()
        __boostOn = false
        __jumpQueued = false
        local __ch = __lp.Character
        if __ch then
            local __hum = __ch:FindFirstChildOfClass("Humanoid")
            if __hum then
                __hum.PlatformStand = false
                pcall(function()
                    __hum:ChangeState(Enum.HumanoidStateType.Freefall)
                end)
            end
            local __hrp = __ch:FindFirstChild("HumanoidRootPart")
            if __hrp then
                local __v = __hrp.AssemblyLinearVelocity
                __hrp.AssemblyLinearVelocity = Vector3.new(math.clamp(__v.X, -18, 18), math.clamp(__v.Y, -60, 6), math.clamp(__v.Z, -18, 18))
            end
        end
    end

    local function __CarryTick()
        if __drv and __hideUntil > 0 and os.clock() >= __hideUntil then
            __hideUntil = 0
            __RevealBoard()
        end
        if __drv and __IsLoveboardBlockedByMap() then
            __unableLock = true
            __DMT()
            return
        end
        if __drv and __IsRagdollBlocked() then
            __DMT()
            return
        end
        if not __drv then
            __carryOn = false
            __RelAllCarry()
            return
        end
        if __hideUntil > 0 and __drv.hoverboard then
            local __hb = __drv.hoverboard
            local __bv = __hb._bodyVelocity
            if __bv and __bv.Parent then
                local __curV = __bv.Velocity
                __bv.Velocity = Vector3.new(__curV.X, math.min(0, __curV.Y), __curV.Z)
            end
            __hb._heightVal = 0
            __hb._heightVel = 0
        end
        local __nowA = os.clock()
        if __nowA >= __animCheckNext then
            __animCheckNext = __nowA + 0.25
            __EnsureBoardAnims()
        end
        local __now = os.clock()
        if __now >= __carryNext then
            __carryNext = __now + 0.15
            __RefreshRaycastFilter()
            __carryOn = __CheckCarry()
        end
        if not __carryOn then
            __RelAllCarry()
            return
        end
        local __tgt = __CarryTarget()
        if __tgt then
            __HoldCarry(__tgt)
        end
        local __snap = {}
        for __oc in pairs(__carried) do
            table.insert(__snap, __oc)
        end
        local __myhrp = __lp.Character and __lp.Character:FindFirstChild("HumanoidRootPart")
        for _, __oc in ipairs(__snap) do
            local __oh = __oc:FindFirstChild("HumanoidRootPart")
            if __oc ~= __tgt and ((not __oh) or (not __myhrp) or (__oh.Position - __myhrp.Position).Magnitude > 14) then
                __RelCarry(__oc)
            end
        end
        local __hb = __drv.hoverboard
        if not __hb then
            return
        end
        local __ch = __lp.Character
        local __hrp = __ch and __ch:FindFirstChild("HumanoidRootPart")
        if not __hrp then
            return
        end
        local __nowJ = os.clock()
        if __JumpDown() and not __hb._jumpRequested then
            if __nowJ - __lastJumpFire >= 0.03 then
                __lastJumpFire = __nowJ
                __TriggerJump(__hb, __nowJ)
            end
        end
        if __jumpQueued and __nowJ - __jumpQueueTime > 0.22 then
            __jumpQueued = false
            __hb._jumpRequested = false
        end
        if not __hb._jumpRequested then
            __boostOn = false
            return
        end
        local __bv = __hb._bodyVelocity
        if not __bv or not __bv.Parent then
            return
        end
        local __vy = __hrp.AssemblyLinearVelocity.Y
        if not __boostOn and __nowJ > __jumpAt + 0.08 and __vy < 10 then
            __boostOn = true
        end
        if __boostOn then
            local __tv = __bv.Velocity
            local __ny = math.min(45, math.max(__tv.Y, __vy) + 3.5)
            if __ny > __tv.Y then
                __bv.Velocity = Vector3.new(__tv.X, __ny, __tv.Z)
            end
        end
    end

    local function __DoMount()
        if not __hbc then
            return
        end
        if __drv then
            __DMT()
            task.wait(0.05)
        end
        if __IsRagdollBlocked() then
            return
        end
        if __IsLoveboardBlockedByMap() then
            __unableLock = true
            return
        end
        local __ch = __lp.Character
        if not __ch then
            return
        end
        local __hrp = __ch:FindFirstChild("HumanoidRootPart")
        if not __hrp then
            return
        end
        if not __bmd then
            __bmd = __GMD()
        end
        if type(__hbc.canUse) == "function" then
            local __ok, __can = pcall(__hbc.canUse, __hbc, __bmd)
            if __ok and __can == false then
                __unableLock = true
                return
            end
        end
        if type(__hbc.CanUse) == "function" then
            local __ok, __can = pcall(__hbc.CanUse, __hbc, __bmd)
            if __ok and __can == false then
                __unableLock = true
                return
            end
        end
        if not __hrp:FindFirstChildOfClass("Attachment") then
            local __a = Instance.new("Attachment")
            __a.Name = "RootAttachment"
            __a.Parent = __hrp
        end
        local __b = __bmd:Clone()
        __b.Name = "Base"
        __b.Anchored = false
        __b.CanCollide = false
        __b.Massless = true
        __b.Parent = workspace
        __b.CFrame = __hrp.CFrame * CFrame.new(__CFG.lx, __CFG.oy, __CFG.lz or 0) * CFrame.Angles(0, __CFG.ry, 0)
        __b.Transparency = 1
        local __w = Instance.new("WeldConstraint")
        __w.Part0 = __b
        __w.Part1 = __hrp
        __w.Parent = __b
        local __c = __hbc.new(__b)
        __c:Init(__b)
        __drv = __c
        __cur = __b
        __wld = __w
        if __drv and __drv.hoverboard and __drv.hoverboard._bodyVelocity then
            __drv.hoverboard._bodyVelocity.MaxForce = Vector3.new(1e7, 1e7, 1e7)
        end
        __RefreshRaycastFilter()
        if not __capc then
            __capc = __rvs.RenderStepped:Connect(__VCP)
        end
        __hideUntil = os.clock() + __CFG.mountDelay
    end

    local function __MNT()
        if __mounting or not __hbc then
            return
        end
        if __drv then
            __DMT()
            task.wait(0.05)
        end
        if __IsRagdollBlocked() then
            return
        end
        if __IsLoveboardBlockedByMap() then
            __unableLock = true
            return
        end
        __mounting = true
        __DoMount()
        __mounting = false
    end

    local function __GenerateRealisticId()
        local __chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
        local __out = {}
        for __i = 1, 16 do
            local __idx = math.random(1, #__chars)
            __out[__i] = __chars:sub(__idx, __idx)
        end
        return table.concat(__out)
    end

    local function __AlreadyOwns(weaponName)
        if not __Client then
            return false
        end
        local __ok, __data = pcall(function()
            return __Client:GetReplion("Data")
        end)
        if not __ok or not __data then
            return false
        end
        local __ok2, __inv = pcall(function()
            return __data:Get("NewInventory.Items")
        end)
        if not __ok2 or not __inv then
            return false
        end
        for _, __list in pairs(__inv) do
            for _, __item in pairs(__list) do
                if __item and __item.Name == weaponName then
                    return true
                end
            end
        end
        return false
    end

    local function __AddWeaponTags(tool, weaponName, weaponInfo)
        local __rawName = weaponName
        local __toolName = weaponInfo.ToolName or weaponName
        local __variants = {
            __rawName, __rawName:lower(), __rawName:gsub("%s+", ""), __rawName:gsub("%s+", ""):lower(),
            __toolName, __toolName:lower(), __toolName:gsub("%s+", ""), __toolName:gsub("%s+", ""):lower(),
        }
        for _, __tag in ipairs(__variants) do
            if __tag ~= "" then
                pcall(function()
                    __cs:AddTag(tool, __tag)
                end)
            end
        end
    end

    local function __IsLoveboardTool(tool)
        if not tool or not tool:IsA("Tool") then
            return false
        end
        local __nm = tostring(tool.Name):lower()
        if __nm == "loveboard" then
            return true
        end
        local __orig = tool:GetAttribute("OriginalWeapon")
        if __orig and tostring(__orig):lower() == "loveboard" then
            return true
        end
        return false
    end

    local function __FindLoveboardTool()
        local __ch = __lp.Character
        if __ch then
            for _, __c in ipairs(__ch:GetChildren()) do
                if __IsLoveboardTool(__c) then
                    return __c
                end
            end
        end
        local __bp = __lp:FindFirstChild("Backpack")
        if __bp then
            for _, __c in ipairs(__bp:GetChildren()) do
                if __IsLoveboardTool(__c) then
                    return __c
                end
            end
        end
        return nil
    end

    local function __HasLoveboardToolNow()
        return __FindLoveboardTool() ~= nil
    end

    local function __RPL()
        if __rpd then
            return true
        end
        local __Modules = __rp:FindFirstChild("Modules")
        local __rm = __Modules and __Modules:FindFirstChild("Replion")
        if not __rm then
            return false
        end
        local __ok, __res = pcall(require, __rm)
        if not __ok or type(__res) ~= "table" then
            return false
        end
        __Client = __res.Client
        if not __Client then
            return false
        end
        local __dt = nil
        pcall(function()
            if __Client.WaitReplion then
                __dt = __Client:WaitReplion("Data")
            end
        end)
        if not __dt then
            pcall(function()
                if __Client.GetReplion then
                    __dt = __Client:GetReplion("Data")
                end
            end)
        end
        if not __dt then
            return false
        end
        if not __AlreadyOwns(__CFG.nm) then
            local __id = __GenerateRealisticId()
            local __ok3 = pcall(function()
                __dt:_set("NewInventory.Items.Weapon." .. __id, { Name = __CFG.nm, Id = __id, Equipped = false })
            end)
            if not __ok3 then
                return false
            end
        end
        __rpd = true
        return true
    end

    local function __GiveWeapon(weaponName)
        if not __Client then
            __RPL()
        end
        if not __Client then
            return nil
        end
        local __Shared = __rp:FindFirstChild("Shared")
        local __WeaponsData = {}
        local __w = __Shared and __Shared:FindFirstChild("Weapons")
        if __w then
            local __ok, __res = pcall(require, __w)
            if __ok and type(__res) == "table" then
                __WeaponsData = __res
            end
        end
        local __weaponInfo = __WeaponsData[weaponName]
        if not __weaponInfo then
            return nil
        end
        local __existing = __FindLoveboardTool()
        if __existing then
            return __existing
        end
        local __ok2, __dataReplion = pcall(function()
            return __Client:GetReplion("Data")
        end)
        if not __ok2 or not __dataReplion then
            return nil
        end
        local __owns = __AlreadyOwns(weaponName)
        if not __owns then
            local __newId = __GenerateRealisticId()
            local __newItem = { Name = weaponName, Id = __newId, Equipped = false }
            local __ok3 = pcall(function()
                __dataReplion:_set("NewInventory.Items.Weapon." .. __newId, __newItem)
            end)
            if not __ok3 then
                return nil
            end
        end
        local __backpack = __lp:FindFirstChildOfClass("Backpack")
        if not __backpack then
            return nil
        end
        local __toolName = __weaponInfo.ToolName or weaponName
        local __toolStorage = __rp:FindFirstChild("exe_storage") and __rp.exe_storage:FindFirstChild("tools")
        local __realTool = nil
        if __toolStorage then
            for _, __child in pairs(__toolStorage:GetChildren()) do
                if __child:IsA("Tool") then
                    local __ctn = __child:GetAttribute("ToolName")
                    if __ctn == __toolName or __child.Name == __toolName or __child.Name:lower() == __toolName:lower() then
                        __realTool = __child
                        break
                    end
                end
            end
            if not __realTool then
                for _, __child in pairs(__toolStorage:GetChildren()) do
                    if __child:IsA("Tool") and __child.Name:lower() == weaponName:lower() then
                        __realTool = __child
                        break
                    end
                end
            end
        end
        local __tool
        if __realTool then
            __tool = __realTool:Clone()
            __tool.Parent = __backpack
        else
            __tool = Instance.new("Tool")
            __tool.Name = weaponName
            __tool.TextureId = __weaponInfo.Icon or ""
            __tool.RequiresHandle = true
            __tool.Parent = __backpack
            __tool:SetAttribute("AdminTemp", true)
            __tool:SetAttribute("OriginalWeapon", weaponName)
            __AddWeaponTags(__tool, weaponName, __weaponInfo)
            local __handle = Instance.new("MeshPart")
            __handle.Name = "Handle"
            __handle.Size = __CFG.bs
            __handle.Transparency = 0
            __handle.CanCollide = false
            __handle.Material = __CFG.mt
            __handle.Color = __CFG.cl
            local __ok = pcall(function()
                __handle.MeshContent = Content.fromUri(__CFG.mi)
                __handle.TextureContent = Content.fromUri(__CFG.ti)
            end)
            if not __ok then
                __handle.MeshId = __CFG.mi
                __handle.TextureID = __CFG.ti
            end
            pcall(function()
                __handle.MeshSize = __CFG.ms
            end)
            __handle.Parent = __tool
        end
        __AddWeaponTags(__tool, weaponName, __weaponInfo)
        if not __tool:GetAttribute("AdminTemp") then
            __tool:SetAttribute("AdminTemp", true)
        end
        if not __tool:GetAttribute("OriginalWeapon") then
            __tool:SetAttribute("OriginalWeapon", weaponName)
        end
        return __tool
    end

    local function __ApplyToolAppearance(t)
        if not t then
            return
        end
        local __h = t:FindFirstChild("Handle")
        if not __h then
            return
        end
        __h.Anchored = false
        __h.CanCollide = false
        __h.Massless = true
        __h.Transparency = 0
        __h.Size = __CFG.bs
        if __h:IsA("MeshPart") then
            pcall(function()
                __h.MeshSize = __CFG.ms
            end)
        end
        local __p, __r = __CFG.hp, __CFG.hr
        t.Grip = CFrame.new(__p.X, __p.Y, __p.Z) * CFrame.Angles(math.rad(__r.X), math.rad(__r.Y), math.rad(__r.Z))
    end

    local __wired = {}

    local function __WireTool(tool)
        if not tool or __wired[tool] then
            return
        end
        __wired[tool] = true
        __ApplyToolAppearance(tool)
        __htl = tool
        pcall(function()
            tool.Activated:Connect(function()
                if __IsRagdollBlocked() then
                    if __drv then
                        __DMT()
                    end
                    return
                end
                if __drv then
                    __DMT()
                    task.wait(0.05)
                end
                __MNT()
            end)
            tool.Unequipped:Connect(function()
                if __comboActive then
                    return
                end
                if __drv then
                    __DMT()
                end
            end)
            tool.Equipped:Connect(function()
                __ApplyToolAppearance(tool)
            end)
        end)
    end

    local function __MKT()
        local __bp = __lp:FindFirstChildOfClass("Backpack")
        if not __bp then
            return
        end
        local __t = __FindLoveboardTool()
        if not __t then
            __t = __GiveWeapon(__CFG.nm)
        end
        if not __t then
            return
        end
        if __t.Parent ~= __bp then
            __t.Parent = __bp
        end
        __WireTool(__t)
    end

    local function __TGL()
        if __unableLock then
            return
        end
        if __IsRagdollBlocked() then
            if __drv then
                __DMT()
            end
            return
        end
        if __drv then
            __DMT()
            return
        end
        local __ch = __lp.Character
        local __hum = __ch and __ch:FindFirstChildOfClass("Humanoid")
        local __tool = __FindLoveboardTool()
        if __tool and __hum and __tool.Parent ~= __ch then
            pcall(function()
                __hum:EquipTool(__tool)
            end)
        end
        __MNT()
    end

    __uis.InputBegan:Connect(function(ip, gp)
        if gp then
            return
        end
        if ip.KeyCode == Enum.KeyCode.Space or ip.KeyCode == Enum.KeyCode.ButtonA then
            __jumpHeld = true
            __jumpLatch = os.clock() + 0.5
            if __drv and __drv.hoverboard then
                local __hb = __drv.hoverboard
                local __now = os.clock()
                if __now - __lastJumpFire >= 0.03 then
                    __lastJumpFire = __now
                    __hb._jumpRequested = true
                    __hb._jumpCooldown = false
                    __jumpAt = __now
                    __boostOn = false
                    __jumpQueued = true
                    __jumpQueueTime = __now
                end
            end
        end
        if ip.KeyCode == Enum.KeyCode.G then
            __TGL()
        end
    end)

    __uis.InputEnded:Connect(function(ip)
        if ip.KeyCode == Enum.KeyCode.Space or ip.KeyCode == Enum.KeyCode.ButtonA then
            __jumpHeld = false
        end
    end)

    __uis.JumpRequest:Connect(function()
        __jumpLatch = os.clock() + 0.5
        if __drv and __drv.hoverboard then
            local __hb = __drv.hoverboard
            local __now = os.clock()
            if __now - __lastJumpFire >= 0.03 then
                __lastJumpFire = __now
                __hb._jumpRequested = true
                __hb._jumpCooldown = false
                __jumpAt = __now
                __boostOn = false
                __jumpQueued = true
                __jumpQueueTime = __now
            end
        end
    end)

    __rvs.Stepped:Connect(__CarryTick)

    local function __ScanTools()
        local __ch = __lp.Character
        if __ch then
            for _, __c in ipairs(__ch:GetChildren()) do
                if __IsLoveboardTool(__c) then
                    __WireTool(__c)
                end
            end
        end
        local __bp = __lp:FindFirstChild("Backpack")
        if __bp then
            for _, __c in ipairs(__bp:GetChildren()) do
                if __IsLoveboardTool(__c) then
                    __WireTool(__c)
                end
            end
        end
        if not __HasLoveboardToolNow() then
            if not __Client then
                task.spawn(__RPL)
            else
                __GiveWeapon(__CFG.nm)
            end
        end
    end

    task.spawn(function()
        while true do
            __ScanTools()
            task.wait(0.25)
        end
    end)

    local function __RST()
        __unableLock = false
        __mounting = false
        __hideUntil = 0
        __revealed = false
        __jumpQueued = false
        __DMT()
        __wired = {}
        __jumpHeld = false
        __jumpLatch = 0
        task.wait(0.5)
        __BindHum(__lp.Character)
        __MKT()
        if not __rpd then
            task.spawn(__RPL)
        end
    end

    __lp.CharacterAdded:Connect(__RST)

    if __lp.Character then
        task.spawn(__RST)
    end

    __lp.CharacterRemoving:Connect(function()
        __DMT()
        if __humConn then
            __humConn:Disconnect()
            __humConn = nil
        end
    end)

    task.spawn(function()
        while task.wait(3) do
            if not __htl or not __htl.Parent then
                __MKT()
            end
            if not __rpd then
                task.spawn(__RPL)
            end
        end
    end)

    _G.LoveboardCombo = {
        begin = function()
            __comboActive = true
        end,
        ["end"] = function()
            __comboActive = false
        end,
        isActive = function()
            return __comboActive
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
