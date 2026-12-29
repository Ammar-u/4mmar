--[[ ==========================================================
     4mmar Scripts
     Blox Fruits | Visual Fruit Spawner  (100% CLIENT-SIDE)

     Type a fruit name -> press SPAWN.
     Spawned fruits render locally. Not pickable. Not storable.
     ========================================================== ]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Camera            = workspace.CurrentCamera
local LP                = Players.LocalPlayer

local BRAND   = "4mmar Scripts"
local ACCENT  = Color3.fromRGB(0, 255, 170)
local ACCENT2 = Color3.fromRGB(90, 200, 255)
local BASE    = Color3.fromRGB(17, 17, 22)

local RARITY_COLOR = {
    Common    = Color3.fromRGB(120, 205, 135),
    Uncommon  = Color3.fromRGB( 90, 170, 255),
    Rare      = Color3.fromRGB(160, 120, 255),
    Legendary = Color3.fromRGB(255, 180,  60),
    Mythical  = Color3.fromRGB(255,  80, 110),
}

local FRUITS = {
    Rocket="Common", Spin="Common", Chop="Common", Spring="Common", Bomb="Common",
    Smoke="Common", Spike="Common",
    Flame="Uncommon", Falcon="Uncommon", Ice="Uncommon", Sand="Uncommon", Dark="Uncommon",
    Diamond="Rare", Light="Rare", Rubber="Rare", Barrier="Rare", Magma="Rare",
    Door="Legendary", Quake="Legendary", Buddha="Legendary", Love="Legendary",
    Spider="Legendary", Sound="Legendary", Phoenix="Legendary", Rumble="Legendary",
    Paw="Legendary", Gravity="Legendary",
    Dough="Mythical", Shadow="Mythical", Venom="Mythical", Control="Mythical",
    Spirit="Mythical", Dragon="Mythical", Leopard="Mythical", Kitsune="Mythical",
    Yeti="Mythical", Gas="Mythical", ["T-Rex"]="Mythical", Mammoth="Mythical",
    Blizzard="Mythical", Portal="Mythical", Creation="Mythical", Eagle="Mythical",
    Lightning="Mythical",
}

local ALIAS = {
    tiger="Leopard", trex="T-Rex", t_rex="T-Rex", drag="Dragon",
    leo="Leopard", kits="Kitsune", buddha2="Buddha",
}

--// ---------- RESOLVE ----------
local function resolve(input)
    local raw = tostring(input or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if raw == "" then return nil end
    local key = raw:lower()
    if ALIAS[key] then
        local real = ALIAS[key]
        return real, FRUITS[real]
    end
    for name, rarity in pairs(FRUITS) do
        if name:lower() == key then return name, rarity end
    end
    for name, rarity in pairs(FRUITS) do
        if name:lower():find(key, 1, true) then return name, rarity end
    end
    return nil
end

--// ---------- STORAGE ----------
local Folder = workspace:FindFirstChild("VisualFruits")
if not Folder then
    Folder = Instance.new("Folder")
    Folder.Name = "VisualFruits"
    Folder.Parent = workspace
end

local templateCache, held, spawnIndex = {}, {}, 0

local function getTemplate(name)
    if templateCache[name] and templateCache[name].Parent then
        return templateCache[name]
    end
    for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
        if inst:IsA("Tool") and inst.Name == name and inst:FindFirstChild("Handle") then
            templateCache[name] = inst
            return inst
        end
    end
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("Tool") and inst.Name == name and inst:FindFirstChild("Handle")
           and not inst:IsDescendantOf(Folder) then
            return inst
        end
    end
    return nil
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function groundPos()
    spawnIndex += 1
    local lateral = ((spawnIndex % 5) - 2) * 3
    local origin  = Camera.CFrame.Position
                  + Camera.CFrame.LookVector * 7
                  + Camera.CFrame.RightVector * lateral
    rayParams.FilterDescendantsInstances = {Folder, LP.Character}
    local hit = workspace:Raycast(origin, Vector3.new(0, -60, 0), rayParams)
    return hit and hit.Position or (origin - Vector3.new(0, 4, 0))
end

local function addLabel(handle, name, rarity)
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromScale(6, 1.6)
    bb.StudsOffsetWorldSpace = Vector3.new(0, handle.Size.Y / 2 + 1.2, 0)
    bb.AlwaysOnTop = false
    bb.MaxDistance = 400
    bb.Parent = handle

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.fromScale(1, 1)
    txt.BackgroundTransparency = 1
    txt.Font = Enum.Font.GothamBold
    txt.TextScaled = true
    txt.TextColor3 = RARITY_COLOR[rarity] or Color3.new(1, 1, 1)
    txt.TextStrokeTransparency = 0.3
    txt.Text = string.upper(name)
    txt.Parent = bb
end

local function clearHeld()
    for obj in pairs(held) do
        if obj.Parent then obj:Destroy() end
    end
    table.clear(held)
end

local function spawnFruit(name, rarity, holdMode)
    local template = getTemplate(name)
    if not template then return false, "no model" end

    local ok, obj = pcall(function() return template:Clone() end)
    if not ok or not obj then return false, "clone failed" end

    obj.Name = "VF_" .. name
    local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
    if not handle then obj:Destroy() return false, "no handle" end

    handle.CanCollide = false
    handle.Anchored = false
    addLabel(handle, name, rarity)
    obj.Parent = Folder

    if holdMode then
        local char = LP.Character
        local hand = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
        if not hand then obj:Destroy() return false, "no hand" end

        local weld = Instance.new("Weld")
        weld.Part0 = hand
        weld.Part1 = handle
        weld.C0 = CFrame.new(0, -0.9, -0.2) * CFrame.Angles(math.rad(-90), 0, 0)
        weld.Parent = handle
        held[obj] = weld
    else
        local pos = groundPos()
        handle.Anchored = true
        handle.CFrame = CFrame.new(pos + Vector3.new(0, handle.Size.Y / 2 + 0.1, 0))
                  * CFrame.Angles(0, math.rad(math.random(0, 359)), 0)
    end
    return true
end

local function clearAll()
    clearHeld()
    for _, v in ipairs(Folder:GetChildren()) do v:Destroy() end
end

LP.CharacterAdded:Connect(function()
    task.wait(1)
    clearHeld()
end)

--// =========================================================
--//  GUI
--// =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "4mmarScripts"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = LP:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.AnchorPoint = Vector2.new(0, 0.5)
main.Size = UDim2.fromOffset(288, 212)
main.Position = UDim2.new(0, 42, 0.5, 0)
main.BackgroundColor3 = BASE
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = ACCENT
mainStroke.Thickness = 1.2
mainStroke.Transparency = 0.55
mainStroke.Parent = main

local mainGrad = Instance.new("UIGradient")
mainGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(26, 26, 33)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(14, 14, 18)),
}
mainGrad.Rotation = 90
mainGrad.Parent = main

--// header
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -66, 0, 18)
title.Position = UDim2.fromOffset(14, 8)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.new(1, 1, 1)
title.Text = BRAND
title.Parent = main

local titleGrad = Instance.new("UIGradient")
titleGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, ACCENT),
    ColorSequenceKeypoint.new(1, ACCENT2),
}
titleGrad.Parent = title

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -66, 0, 10)
subtitle.Position = UDim2.fromOffset(14, 25)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.GothamBold
subtitle.TextSize = 8
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.TextColor3 = Color3.fromRGB(115, 115, 132)
subtitle.Text = "F R U I T   S P A W N E R"
subtitle.Parent = main

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -28, 0, 1)
divider.Position = UDim2.fromOffset(14, 42)
divider.BackgroundColor3 = Color3.fromRGB(50, 50, 62)
divider.BorderSizePixel = 0
divider.Parent = main

local divGrad = Instance.new("UIGradient")
divGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, ACCENT),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(50, 50, 62)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 50, 62)),
}
divGrad.Parent = divider

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(24, 22)
closeBtn.Position = UDim2.new(1, -36, 0, 9)
closeBtn.BackgroundColor3 = Color3.fromRGB(44, 26, 30)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.fromRGB(255, 120, 130)
closeBtn.Text = "X"
closeBtn.AutoButtonColor = false
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

--// body
local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -28, 0, 34)
input.Position = UDim2.fromOffset(14, 52)
input.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
input.BorderSizePixel = 0
input.Font = Enum.Font.GothamMedium
input.TextSize = 13
input.TextColor3 = Color3.new(1, 1, 1)
input.PlaceholderText = "Type a fruit..."
input.PlaceholderColor3 = Color3.fromRGB(105, 105, 122)
input.Text = ""
input.ClearTextOnFocus = false
input.Parent = main
Instance.new("UICorner", input).CornerRadius = UDim.new(0, 7)

local inputStroke = Instance.new("UIStroke")
inputStroke.Color = Color3.fromRGB(50, 50, 62)
inputStroke.Transparency = 0.4
inputStroke.Parent = input

local spawnBtn = Instance.new("TextButton")
spawnBtn.Size = UDim2.new(1, -28, 0, 34)
spawnBtn.Position = UDim2.fromOffset(14, 92)
spawnBtn.BackgroundColor3 = Color3.fromRGB(24, 66, 48)
spawnBtn.Font = Enum.Font.GothamBold
spawnBtn.TextSize = 13
spawnBtn.TextColor3 = Color3.fromRGB(150, 255, 205)
spawnBtn.Text = "SPAWN"
spawnBtn.AutoButtonColor = false
spawnBtn.Parent = main
Instance.new("UICorner", spawnBtn).CornerRadius = UDim.new(0, 7)

local spawnGrad = Instance.new("UIGradient")
spawnGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(22, 60, 44)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(32, 92, 66)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(22, 60, 44)),
}
spawnGrad.Parent = spawnBtn

local holdBtn = Instance.new("TextButton")
holdBtn.Size = UDim2.new(0.5, -21, 0, 28)
holdBtn.Position = UDim2.fromOffset(14, 132)
holdBtn.BackgroundColor3 = Color3.fromRGB(34, 34, 42)
holdBtn.Font = Enum.Font.GothamBold
holdBtn.TextSize = 10
holdBtn.TextColor3 = Color3.fromRGB(155, 155, 172)
holdBtn.Text = "HOLD: OFF"
holdBtn.AutoButtonColor = false
holdBtn.Parent = main
Instance.new("UICorner", holdBtn).CornerRadius = UDim.new(0, 6)

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(0.5, -21, 0, 28)
clearBtn.Position = UDim2.new(0.5, 7, 0, 132)
clearBtn.BackgroundColor3 = Color3.fromRGB(52, 26, 32)
clearBtn.Font = Enum.Font.GothamBold
clearBtn.TextSize = 10
clearBtn.TextColor3 = Color3.fromRGB(255, 130, 140)
clearBtn.Text = "CLEAR ALL"
clearBtn.AutoButtonColor = false
clearBtn.Parent = main
Instance.new("UICorner", clearBtn).CornerRadius = UDim.new(0, 6)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -90, 0, 16)
status.Position = UDim2.fromOffset(14, 168)
status.BackgroundTransparency = 1
status.Font = Enum.Font.GothamMedium
status.TextSize = 10
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextColor3 = Color3.fromRGB(130, 130, 148)
status.Text = "ready"
status.Parent = main

local footer = Instance.new("TextLabel")
footer.Size = UDim2.fromOffset(90, 16)
footer.Position = UDim2.new(1, -102, 0, 168)
footer.BackgroundTransparency = 1
footer.Font = Enum.Font.GothamBold
footer.TextSize = 9
footer.TextXAlignment = Enum.TextXAlignment.Right
footer.TextColor3 = Color3.fromRGB(70, 70, 86)
footer.Text = BRAND
footer.Parent = main

--// toasts
local toastHolder = Instance.new("Frame")
toastHolder.Size = UDim2.fromOffset(170, 220)
toastHolder.Position = UDim2.new(1, 10, 0, 8)
toastHolder.BackgroundTransparency = 1
toastHolder.Parent = main
local toastLayout = Instance.new("UIListLayout")
toastLayout.Padding = UDim.new(0, 6)
toastLayout.Parent = toastHolder

local function toast(text, color)
    local t = Instance.new("Frame")
    t.Size = UDim2.new(1, 0, 0, 26)
    t.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    t.BackgroundTransparency = 1
    t.Position = UDim2.fromOffset(18, 0)
    t.Parent = toastHolder
    Instance.new("UICorner", t).CornerRadius = UDim.new(0, 6)

    local s = Instance.new("UIStroke")
    s.Color = color
    s.Transparency = 1
    s.Parent = t

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, 0)
    bar.BackgroundColor3 = color
    bar.BorderSizePixel = 0
    bar.Parent = t
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = color
    lbl.TextTransparency = 1
    lbl.Text = text
    lbl.Parent = t

    TweenService:Create(t, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 0.12,
    }):Play()
    TweenService:Create(s, TweenInfo.new(0.28), {Transparency = 0.45}):Play()
    TweenService:Create(lbl, TweenInfo.new(0.28), {TextTransparency = 0}):Play()

    task.delay(1.5, function()
        TweenService:Create(t, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Position = UDim2.fromOffset(24, 0), BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(s, TweenInfo.new(0.3), {Transparency = 1}):Play()
        TweenService:Create(lbl, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
        task.wait(0.35)
        t:Destroy()
    end)
end

--// flash + hover helpers
local function flash(color)
    mainStroke.Color = color
    mainStroke.Transparency = 0.05
    TweenService:Create(mainStroke, TweenInfo.new(0.45), {
        Color = ACCENT, Transparency = 0.55,
    }):Play()
end

local function hover(btn, baseColor, hoverColor)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = hoverColor}):Play()
        TweenService:Create(btn, TweenInfo.new(0.15), {Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset + 2, btn.Size.Y.Scale, btn.Size.Y.Offset + 2)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = baseColor}):Play()
    end)
    btn.MouseButton1Down:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.08), {BackgroundColor3 = Color3.fromRGB(18, 18, 24)}):Play()
    end)
end

hover(closeBtn, Color3.fromRGB(44, 26, 30), Color3.fromRGB(66, 34, 40))
hover(holdBtn, Color3.fromRGB(34, 34, 42), Color3.fromRGB(44, 44, 55))
hover(clearBtn, Color3.fromRGB(52, 26, 32), Color3.fromRGB(72, 34, 42))

--// ---------- LOGIC ----------
local holdMode = false
holdBtn.MouseButton1Click:Connect(function()
    holdMode = not holdMode
    holdBtn.Text = holdMode and "HOLD: ON" or "HOLD: OFF"
    holdBtn.TextColor3 = holdMode and ACCENT or Color3.fromRGB(155, 155, 172)
    holdBtn.BackgroundColor3 = holdMode and Color3.fromRGB(26, 52, 40) or Color3.fromRGB(34, 34, 42)
    flash(holdMode and ACCENT or ACCENT2)
end)

closeBtn.MouseButton1Click:Connect(function()
    local info = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    TweenService:Create(main, info, {Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1}):Play()
    task.wait(0.24)
    gui.Enabled = false
    main.Size = UDim2.fromOffset(288, 212)
    main.BackgroundTransparency = 0
end)

clearBtn.MouseButton1Click:Connect(function()
    clearAll()
    status.Text = "cleared"
    status.TextColor3 = Color3.fromRGB(130, 130, 148)
    toast("cleared all", ACCENT2)
    flash(ACCENT2)
end)

local function doSpawn()
    local name, rarity = resolve(input.Text)
    if not name then
        status.Text = "unknown: " .. input.Text
        status.TextColor3 = Color3.fromRGB(255, 110, 120)
        toast("unknown fruit", Color3.fromRGB(255, 110, 120))
        flash(Color3.fromRGB(255, 90, 100))
        return
    end
    local ok, err = spawnFruit(name, rarity, holdMode)
    if ok then
        status.Text = string.format("%s  [%s]", name, rarity)
        status.TextColor3 = RARITY_COLOR[rarity]
        toast(name .. " spawned", RARITY_COLOR[rarity])
        flash(RARITY_COLOR[rarity])
        input.Text = ""
    else
        status.Text = string.format("%s failed: %s", name, err)
        status.TextColor3 = Color3.fromRGB(255, 110, 120)
        toast(name .. " failed", Color3.fromRGB(255, 110, 120))
        flash(Color3.fromRGB(255, 90, 100))
    end
end

spawnBtn.MouseButton1Click:Connect(doSpawn)
spawnBtn.MouseEnter:Connect(function()
    TweenService:Create(spawnGrad, TweenInfo.new(0.25), {Offset = Vector2.new(0.25, 0)}):Play()
end)
spawnBtn.MouseLeave:Connect(function()
    TweenService:Create(spawnGrad, TweenInfo.new(0.25), {Offset = Vector2.new(0, 0)}):Play()
end)

input.FocusLost:Connect(function(enter)
    if enter then doSpawn() end
end)
input.Focused:Connect(function()
    TweenService:Create(inputStroke, TweenInfo.new(0.2), {Color = ACCENT, Transparency = 0}):Play()
end)
input.FocusLost:Connect(function()
    TweenService:Create(inputStroke, TweenInfo.new(0.2), {
        Color = Color3.fromRGB(50, 50, 62), Transparency = 0.4,
    }):Play()
end)

--// drag
local dragging, dragStart, startPos
main.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, i.Position, main.Position
        i.Changed:Connect(function()
            if i.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement
                 or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                  startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

--// keybind
UserInputService.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        gui.Enabled = not gui.Enabled
        if gui.Enabled then
            main.Size = UDim2.fromOffset(0, 0)
            TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                {Size = UDim2.fromOffset(288, 212)}):Play()
        end
    end
end)

--// ---------- OPEN ANIMATION ----------
main.Size = UDim2.fromOffset(0, 0)
mainStroke.Transparency = 1
TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    {Size = UDim2.fromOffset(288, 212)}):Play()
TweenService:Create(mainStroke, TweenInfo.new(0.5), {Transparency = 0.55}):Play()

--// title shimmer
task.spawn(function()
    while gui.Parent do
        titleGrad.Offset = Vector2.new(-1, 0)
        TweenService:Create(titleGrad, TweenInfo.new(2.4, Enum.EasingStyle.Sine),
            {Offset = Vector2.new(1, 0)}):Play()
        task.wait(3)
    end
end)
