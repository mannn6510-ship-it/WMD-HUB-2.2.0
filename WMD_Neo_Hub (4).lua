--[[
    WMD Neo Hub  |  West Malaysia Driving
    UI: draggable, tab, toggle, slider, notifikasi (sokong PC & Mobile / Arceus X Neo)
    Toggle UI: RightShift (PC) atau butang "WMD" di skrin (Mobile)
]]

----------------------------------------------------------------
-- SERVICES
----------------------------------------------------------------
local Players          = game:GetService("Players")
local UIS              = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local Lighting         = game:GetService("Lighting")
local TeleportService  = game:GetService("TeleportService")
local VirtualUser      = game:GetService("VirtualUser")

local LP  = Players.LocalPlayer
local Cam = workspace.CurrentCamera

----------------------------------------------------------------
-- THEME
----------------------------------------------------------------
local T = {
    Bg        = Color3.fromRGB(18, 20, 28),
    Panel     = Color3.fromRGB(26, 29, 40),
    Item      = Color3.fromRGB(34, 38, 52),
    ItemHover = Color3.fromRGB(44, 49, 67),
    Accent    = Color3.fromRGB(0, 170, 255),
    Accent2   = Color3.fromRGB(110, 90, 255),
    Text      = Color3.fromRGB(235, 238, 245),
    SubText   = Color3.fromRGB(150, 158, 178),
    Good      = Color3.fromRGB(70, 210, 130),
    Bad       = Color3.fromRGB(240, 85, 95),
}

----------------------------------------------------------------
-- STATE
----------------------------------------------------------------
local State = {
    WalkSpeed = 16, JumpPower = 50,
    Fly = false, FlySpeed = 60,
    Noclip = false, InfJump = false,
    Boost = false, BoostPower = 60,
    ESP = false, Fullbright = false,
    AntiAFK = true, FOV = 70,
    SavedCF = nil,
}
local Connections, Cleanup = {}, {}

----------------------------------------------------------------
-- GUI ROOT
----------------------------------------------------------------
local function getParent()
    local ok, ui = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
    return (ok and ui) or LP:WaitForChild("PlayerGui")
end

local Parent = getParent()
pcall(function()
    local old = Parent:FindFirstChild("WMD_NeoHub")
    if old then old:Destroy() end
end)

local Gui = Instance.new("ScreenGui")
Gui.Name = "WMD_NeoHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = Parent

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, c in ipairs(children or {}) do c.Parent = o end
    return o
end
local function corner(r) return new("UICorner", {CornerRadius = UDim.new(0, r or 8)}) end
local function stroke(c, t) return new("UIStroke", {Color = c, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}) end
local function tween(o, t, p) TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), p):Play() end

----------------------------------------------------------------
-- NOTIFICATIONS
----------------------------------------------------------------
local NotifHolder = new("Frame", {
    Parent = Gui, BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14),
    Size = UDim2.new(0, 260, 0, 300),
}, { new("UIListLayout", {VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}) })

local function notify(title, msg, color)
    local f = new("Frame", {
        Parent = NotifHolder, BackgroundColor3 = T.Panel, Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
    }, {
        corner(8), stroke(color or T.Accent, 1),
        new("Frame", {BackgroundColor3 = color or T.Accent, Size = UDim2.new(0, 4, 1, -12), Position = UDim2.new(0, 6, 0, 6), BorderSizePixel = 0}, {corner(2)}),
        new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0, 6), Size = UDim2.new(1, -24, 0, 18),
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = title}),
        new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 18, 0, 24), Size = UDim2.new(1, -24, 0, 22),
            Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.SubText, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Text = msg}),
    })
    tween(f, 0.25, {BackgroundTransparency = 0})
    task.delay(3, function()
        if f.Parent then
            tween(f, 0.25, {BackgroundTransparency = 1})
            task.wait(0.25)
            f:Destroy()
        end
    end)
end

----------------------------------------------------------------
-- MAIN WINDOW
----------------------------------------------------------------
local Main = new("Frame", {
    Parent = Gui, Name = "Main", BackgroundColor3 = T.Bg,
    Size = UDim2.new(0, 520, 0, 340), Position = UDim2.new(0.5, -260, 0.5, -170),
    ClipsDescendants = true,
}, {
    corner(12), stroke(Color3.fromRGB(50, 56, 78), 1),
})
new("UIGradient", {
    Parent = Main, Rotation = 90,
    Color = ColorSequence.new(Color3.fromRGB(22, 25, 36), Color3.fromRGB(14, 16, 24)),
})

-- Top bar
local Top = new("Frame", {Parent = Main, BackgroundColor3 = T.Panel, Size = UDim2.new(1, 0, 0, 40), BorderSizePixel = 0})
new("Frame", { -- accent line
    Parent = Top, Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BorderSizePixel = 0, BackgroundColor3 = T.Accent,
}, { new("UIGradient", {Color = ColorSequence.new(T.Accent, T.Accent2)}) })
new("TextLabel", {
    Parent = Top, BackgroundTransparency = 1, Position = UDim2.new(0, 14, 0, 0), Size = UDim2.new(0.6, 0, 1, 0),
    Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "WMD <font color='rgb(0,170,255)'>NEO HUB</font>  <font size='11' color='rgb(150,158,178)'>West Malaysia Driving</font>",
    RichText = true,
})

local function topBtn(txt, xoff, col)
    local b = new("TextButton", {
        Parent = Top, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = T.Text,
        BackgroundColor3 = col, Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, xoff, 0.5, -13), AutoButtonColor = false,
    }, {corner(6)})
    return b
end
local CloseBtn = topBtn("X", -34, T.Bad)
local MinBtn   = topBtn("–", -66, T.Item)

-- Sidebar & content
local Side = new("Frame", {Parent = Main, BackgroundColor3 = T.Panel, Position = UDim2.new(0, 0, 0, 40), Size = UDim2.new(0, 120, 1, -40), BorderSizePixel = 0},
    { new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
      new("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}) })

local Content = new("Frame", {Parent = Main, BackgroundTransparency = 1, Position = UDim2.new(0, 128, 0, 48), Size = UDim2.new(1, -136, 1, -56)})

-- Dragging (mouse + touch)
do
    local dragging, startPos, startInput
    Top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startPos, startInput = true, Main.Position, i.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    table.insert(Connections, UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startInput
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
end

-- Floating open button (mobile friendly)
local Float = new("TextButton", {
    Parent = Gui, Text = "WMD", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = T.Text,
    BackgroundColor3 = T.Accent, Size = UDim2.new(0, 48, 0, 48), Position = UDim2.new(0, 14, 0.5, -24), Visible = false, AutoButtonColor = false,
}, { new("UICorner", {CornerRadius = UDim.new(1, 0)}), stroke(Color3.new(1, 1, 1), 1) })

local function setVisible(v)
    Main.Visible = v
    Float.Visible = not v
end
CloseBtn.MouseButton1Click:Connect(function() setVisible(false) end)
MinBtn.MouseButton1Click:Connect(function() setVisible(false) end)
Float.MouseButton1Click:Connect(function() setVisible(true) end)
table.insert(Connections, UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then setVisible(not Main.Visible) end
end))

----------------------------------------------------------------
-- TAB SYSTEM + COMPONENTS
----------------------------------------------------------------
local Pages, TabButtons = {}, {}

local function selectTab(name)
    for n, p in pairs(Pages) do p.Visible = (n == name) end
    for n, b in pairs(TabButtons) do
        tween(b, 0.15, {BackgroundColor3 = (n == name) and T.Accent or T.Item, TextColor3 = (n == name) and Color3.new(1, 1, 1) or T.SubText})
    end
end

local function addTab(name)
    local b = new("TextButton", {
        Parent = Side, Text = name, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.SubText,
        BackgroundColor3 = T.Item, Size = UDim2.new(1, 0, 0, 32), AutoButtonColor = false, LayoutOrder = #Side:GetChildren(),
    }, {corner(8)})
    local page = new("ScrollingFrame", {
        Parent = Content, Visible = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
        ScrollBarThickness = 3, ScrollBarImageColor3 = T.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
    }, {
        new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}),
        new("UIPadding", {PaddingRight = UDim.new(0, 6)}),
    })
    Pages[name], TabButtons[name] = page, b
    b.MouseButton1Click:Connect(function() selectTab(name) end)
    return page
end

local function section(page, text)
    new("TextLabel", {Parent = page, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = T.Accent, TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(text)})
end

local function toggle(page, text, default, cb)
    local state = default
    local f = new("TextButton", {Parent = page, Text = "", AutoButtonColor = false, BackgroundColor3 = T.Item, Size = UDim2.new(1, 0, 0, 36)}, {corner(8)})
    new("TextLabel", {Parent = f, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -70, 1, 0),
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text})
    local track = new("Frame", {Parent = f, BackgroundColor3 = state and T.Accent or Color3.fromRGB(60, 66, 88), Size = UDim2.new(0, 38, 0, 20), Position = UDim2.new(1, -50, 0.5, -10)},
        {new("UICorner", {CornerRadius = UDim.new(1, 0)})})
    local knob = new("Frame", {Parent = track, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(0, 16, 0, 16),
        Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)}, {new("UICorner", {CornerRadius = UDim.new(1, 0)})})
    local function render()
        tween(track, 0.15, {BackgroundColor3 = state and T.Accent or Color3.fromRGB(60, 66, 88)})
        tween(knob, 0.15, {Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)})
    end
    f.MouseButton1Click:Connect(function()
        state = not state; render(); cb(state)
        notify(text, state and "Enabled" or "Disabled", state and T.Good or T.Bad)
    end)
    f.MouseEnter:Connect(function() tween(f, 0.12, {BackgroundColor3 = T.ItemHover}) end)
    f.MouseLeave:Connect(function() tween(f, 0.12, {BackgroundColor3 = T.Item}) end)
    if default then cb(true) end
end

local function button(page, text, cb)
    local b = new("TextButton", {Parent = page, Text = text, AutoButtonColor = false, BackgroundColor3 = T.Item, Size = UDim2.new(1, 0, 0, 34),
        Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.Text}, {corner(8)})
    b.MouseEnter:Connect(function() tween(b, 0.12, {BackgroundColor3 = T.ItemHover}) end)
    b.MouseLeave:Connect(function() tween(b, 0.12, {BackgroundColor3 = T.Item}) end)
    b.MouseButton1Click:Connect(function()
        tween(b, 0.08, {BackgroundColor3 = T.Accent})
        task.delay(0.12, function() tween(b, 0.15, {BackgroundColor3 = T.Item}) end)
        cb()
    end)
    return b
end

local function slider(page, text, min, max, default, cb)
    local f = new("Frame", {Parent = page, BackgroundColor3 = T.Item, Size = UDim2.new(1, 0, 0, 50)}, {corner(8)})
    new("TextLabel", {Parent = f, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 4), Size = UDim2.new(1, -70, 0, 20),
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text})
    local val = new("TextLabel", {Parent = f, BackgroundTransparency = 1, Position = UDim2.new(1, -62, 0, 4), Size = UDim2.new(0, 50, 0, 20),
        Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = T.Accent, TextXAlignment = Enum.TextXAlignment.Right, Text = tostring(default)})
    local bar = new("TextButton", {Parent = f, Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(52, 58, 80),
        Size = UDim2.new(1, -24, 0, 6), Position = UDim2.new(0, 12, 0, 34)}, {new("UICorner", {CornerRadius = UDim.new(1, 0)})})
    local fill = new("Frame", {Parent = bar, BackgroundColor3 = T.Accent, Size = UDim2.new((default - min) / (max - min), 0, 1, 0), BorderSizePixel = 0},
        {new("UICorner", {CornerRadius = UDim.new(1, 0)}), new("UIGradient", {Color = ColorSequence.new(T.Accent, T.Accent2)})})
    local dragging = false
    local function setFromX(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max - min) * a + 0.5)
        fill.Size = UDim2.new(a, 0, 1, 0); val.Text = tostring(v); cb(v)
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; setFromX(i.Position.X)
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    table.insert(Connections, UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then setFromX(i.Position.X) end
    end))
end

----------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------
local function char() return LP.Character end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function root() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function seatPart() local h = hum(); return h and h.SeatPart end

----------------------------------------------------------------
-- TAB: PLAYER
----------------------------------------------------------------
local pPlayer = addTab("Player")
section(pPlayer, "Movement")
slider(pPlayer, "WalkSpeed", 16, 150, 16, function(v) State.WalkSpeed = v end)
slider(pPlayer, "JumpPower", 50, 200, 50, function(v) State.JumpPower = v end)
toggle(pPlayer, "Fly", false, function(v)
    State.Fly = v
    if not v then
        local r = root()
        if r then
            for _, n in ipairs({"WMD_FlyBV", "WMD_FlyBG"}) do local o = r:FindFirstChild(n); if o then o:Destroy() end end
        end
        local h = hum(); if h then h.PlatformStand = false end
    end
end)
slider(pPlayer, "Fly Speed", 20, 200, 60, function(v) State.FlySpeed = v end)
toggle(pPlayer, "Noclip", false, function(v) State.Noclip = v end)
toggle(pPlayer, "Infinite Jump", false, function(v) State.InfJump = v end)

----------------------------------------------------------------
-- TAB: VEHICLE
----------------------------------------------------------------
local pCar = addTab("Vehicle")
section(pCar, "Vehicle")
toggle(pCar, "Vehicle Boost (hold Shift / always on Mobile)", false, function(v) State.Boost = v end)
slider(pCar, "Boost Power", 10, 200, 60, function(v) State.BoostPower = v end)
button(pCar, "Flip Car Upright", function()
    local s = seatPart()
    if not s then return notify("Vehicle", "You are not in a vehicle.", T.Bad) end
    local r = s.AssemblyRootPart or s
    local _, yaw = r.CFrame:ToEulerAnglesYXZ()
    r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
    r.CFrame = CFrame.new(r.Position + Vector3.new(0, 4, 0)) * CFrame.Angles(0, yaw, 0)
    notify("Vehicle", "Vehicle flipped upright.", T.Good)
end)
button(pCar, "Instant Stop (Brake)", function()
    local s = seatPart()
    if not s then return notify("Vehicle", "You are not in a vehicle.", T.Bad) end
    local r = s.AssemblyRootPart or s
    r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
end)

----------------------------------------------------------------
-- TAB: TELEPORT
----------------------------------------------------------------
local pTp = addTab("Teleport")
section(pTp, "Saved Point")
button(pTp, "Save Current Location", function()
    local r = root()
    if r then State.SavedCF = r.CFrame; notify("Teleport", "Location saved.", T.Good) end
end)
button(pTp, "Teleport to Saved Location", function()
    if not State.SavedCF then return notify("Teleport", "No location saved.", T.Bad) end
    local s = seatPart()
    local target = (s and (s.AssemblyRootPart or s)) or root()
    if target then target.CFrame = State.SavedCF + Vector3.new(0, 3, 0) end
end)
section(pTp, "Players List")
local playerHolder = new("Frame", {Parent = pTp, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y},
    {new("UIListLayout", {Padding = UDim.new(0, 4)})})
local function refreshPlayers()
    for _, c in ipairs(playerHolder:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local b = new("TextButton", {Parent = playerHolder, Text = "  " .. p.DisplayName .. "  (@" .. p.Name .. ")", AutoButtonColor = false,
                BackgroundColor3 = T.Item, Size = UDim2.new(1, 0, 0, 30), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text,
                TextXAlignment = Enum.TextXAlignment.Left}, {corner(6)})
            b.MouseButton1Click:Connect(function()
                local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local s = seatPart()
                local me = (s and (s.AssemblyRootPart or s)) or root()
                if tr and me then me.CFrame = tr.CFrame * CFrame.new(0, 4, 6); notify("Teleport", "Ke " .. p.DisplayName, T.Good) end
            end)
        end
    end
end
button(pTp, "Refresh Player List", refreshPlayers)
refreshPlayers()

----------------------------------------------------------------
-- TAB: VISUAL
----------------------------------------------------------------
local pVis = addTab("Visual")
section(pVis, "Display")
slider(pVis, "Field of View", 40, 120, 70, function(v) State.FOV = v end)

local oldLight = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, Ambient = Lighting.Ambient, GlobalShadows = Lighting.GlobalShadows}
toggle(pVis, "Fullbright", false, function(v)
    State.Fullbright = v
    if not v then for k, val in pairs(oldLight) do Lighting[k] = val end end
end)

local espObjects = {}
local function clearESP() for _, o in pairs(espObjects) do pcall(function() o:Destroy() end) end table.clear(espObjects) end
local function applyESP(p)
    if p == LP or not p.Character then return end
    local c = p.Character
    if espObjects[p] then espObjects[p]:Destroy() end
    local hl = new("Highlight", {Adornee = c, FillColor = T.Accent, FillTransparency = 0.6, OutlineColor = Color3.new(1, 1, 1), DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Parent = Gui})
    espObjects[p] = hl
    local head = c:FindFirstChild("Head")
    if head then
        local bb = new("BillboardGui", {Adornee = head, Size = UDim2.new(0, 120, 0, 18), StudsOffset = Vector3.new(0, 2, 0), AlwaysOnTop = true, Parent = hl},
            {new("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.GothamBold, TextSize = 12,
                TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.4, Text = p.DisplayName})})
    end
end
toggle(pVis, "Player ESP", false, function(v)
    State.ESP = v
    clearESP()
    if v then for _, p in ipairs(Players:GetPlayers()) do applyESP(p) end end
end)

----------------------------------------------------------------
-- TAB: FISHING (Fishing Event) - left/right bar, auto follow fish
----------------------------------------------------------------
local VIM        = game:GetService("VirtualInputManager")
local RS         = game:GetService("ReplicatedStorage")

State.AutoFish     = false
State.AutoBar      = true
State.CastInterval = 12
State.FishDelay    = 0.25
State.FishKeywords = "reel,bar,fish,catch"

-- text input component
local function input(page, text, default, cb)
    local f = new("Frame", {Parent = page, BackgroundColor3 = T.Item, Size = UDim2.new(1, 0, 0, 52)}, {corner(8)})
    new("TextLabel", {Parent = f, BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 3), Size = UDim2.new(1, -24, 0, 18),
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Left, Text = text})
    local box = new("TextBox", {Parent = f, BackgroundColor3 = Color3.fromRGB(24, 27, 38), Position = UDim2.new(0, 12, 0, 24), Size = UDim2.new(1, -24, 0, 22),
        Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.Text, PlaceholderColor3 = T.SubText, Text = default, ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left}, {corner(5), new("UIPadding", {PaddingLeft = UDim.new(0, 8)})})
    box.FocusLost:Connect(function() cb(box.Text) end)
end

local function fishKeys()
    local t = {}
    for k in string.gmatch(string.lower(State.FishKeywords), "[^,%s]+") do t[#t + 1] = k end
    return t
end
local function matches(str, keys)
    str = string.lower(str or "")
    for _, k in ipairs(keys) do if string.find(str, k, 1, true) then return true end end
    return false
end

local PG = LP:WaitForChild("PlayerGui")
local function isShown(g)
    local o = g
    while o and o ~= PG do
        if o:IsA("GuiObject") and not o.Visible then return false end
        if o:IsA("ScreenGui") and not o.Enabled then return false end
        o = o.Parent
    end
    return g.AbsoluteSize.X > 0 and g.AbsoluteSize.Y > 0
end

-- input: mouse click & keys
local mouseDown, keyState = false, {}
local function setMouse(down)
    if down == mouseDown then return end
    mouseDown = down
    local c = Cam.ViewportSize / 2
    pcall(function() VIM:SendMouseButtonEvent(c.X, c.Y, 0, down, game, 0) end)
end
local function setKey(code, down)
    if keyState[code] == down then return end
    keyState[code] = down
    pcall(function() VIM:SendKeyEvent(down, code, false, game) end)
end
local function release()
    setMouse(false)
    for _, k in ipairs({Enum.KeyCode.A, Enum.KeyCode.D, Enum.KeyCode.Left, Enum.KeyCode.Right}) do setKey(k, false) end
end
local function clickCenter()
    local c = Cam.ViewportSize / 2
    pcall(function()
        VIM:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 0)
        task.wait(0.03)
        VIM:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 0)
    end)
end

local function cx(g) return g.AbsolutePosition.X + g.AbsoluteSize.X / 2 end

local function findRod()
    local c = char()
    local function isRod(t)
        local n = string.lower(t.Name)
        return t:IsA("Tool") and (n:find("rod", 1, true) or n:find("pancing", 1, true))
    end
    if c then for _, t in ipairs(c:GetChildren()) do if isRod(t) then return t, true end end end
    for _, t in ipairs(LP.Backpack:GetChildren()) do if isRod(t) then return t, false end end
end

local function catchShowing()
    local g = PG:FindFirstChild("FishingCatch")
    if not (g and g:IsA("ScreenGui") and g.Enabled) then return false end
    local root = g:FindFirstChild("Root")
    return (root and root:FindFirstChild("Card")) ~= nil
end

-- ===== FISHING ENGINE =====
-- Phases seen in the game's HUD (FishingHUD.Root):
--   1) ChargeBar : hold to cast, release when Fill reaches the Perfect zone
--   2) BitePrompt: "Tap anywhere" before Drain runs out
--   3) FightBlock.Catch.Track: keep Marker (fish) inside Zone; Reel.Track.Fill = progress
State.ZoneAccel = 1.4          -- zone acceleration, in track-widths per second^2
State.InvertHold = false       -- flip hold/release meaning if the zone runs the wrong way
State.InputMode = "Touch Hold"
State.Lead = 0.03             -- input latency compensation (seconds)
State.FightLog = false        -- write fight telemetry to WMD_Dump/Fight.txt
local INPUT_MODES = {"Touch Hold", "Mouse Hold"}

local holding, tapping = false, false
local function inPos() return Vector2.new(Cam.ViewportSize.X * 0.62, Cam.ViewportSize.Y * 0.35) end
local function holdDown()
    if holding then return end
    holding = true
    local p, ok = inPos(), false
    if State.InputMode == "Touch Hold" then ok = pcall(function() VIM:SendTouchEvent(1, 0, p.X, p.Y) end) end
    if not ok then pcall(function() VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0) end) end
end
local function holdUp()
    if not holding then return end
    holding = false
    local p, ok = inPos(), false
    if State.InputMode == "Touch Hold" then ok = pcall(function() VIM:SendTouchEvent(1, 2, p.X, p.Y) end) end
    if not ok then pcall(function() VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0) end) end
end
do
    local oldRelease = release
    release = function() oldRelease(); holdUp() end
end

local function hudRoot()
    local g = PG:FindFirstChild("FishingHUD")
    return g and g:FindFirstChild("Root")
end
local function sub(o, ...)
    for _, n in ipairs({...}) do o = o and o:FindFirstChild(n) end
    return o
end

local mg = {active = false}
local lastCast = 0
local castStart, holdingCast = 0, false
local biteSince, lastTap = nil, 0
local wasCatch = false
local fz = {zx = nil, mx = nil, zv = 0, mv = 0, t = 0, right = false, toggled = 0, logT = 0, aUp = 1.5, aDown = 1.3, ma = 0, inT = 0, totT = 0, lastScore = nil, tuneDir = 1}
local cast = {y = nil, t = 0}
local wasFighting, fightT0, fightLog = false, 0, {}

State.AutoTune = true
local endFight   -- defined after flushFight
local function flushFight()
    if #fightLog == 0 then return end
    pcall(function()
        if writefile then
            pcall(makefolder, "WMD_Dump")
            local old = ""
            if isfile and readfile and isfile("WMD_Dump/Fight.txt") then old = readfile("WMD_Dump/Fight.txt") end
            writefile("WMD_Dump/Fight.txt", old .. "# t,zoneX,markerX,zoneV,markerV,hold,progress,aUp,aDown,bang\n" .. table.concat(fightLog, "\n") .. "\n")
        end
    end)
    fightLog = {}
end

endFight = function()
    flushFight()
    if fz.totT > 1 then
        local score = fz.inT / fz.totT
        notify("Fight done", string.format("%.0f%% in zone over %.1fs (latency %d ms)", score * 100, fz.totT, State.Lead * 1000),
            score > 0.6 and T.Good or T.Bad)
        if State.AutoTune then      -- hill-climb the latency compensation across fights
            if fz.lastScore and score < fz.lastScore - 0.02 then fz.tuneDir = -fz.tuneDir end
            State.Lead = math.clamp(State.Lead + fz.tuneDir * 0.008, 0, 0.2)
            fz.lastScore = score
        end
    end
end

table.insert(Connections, RunService.RenderStepped:Connect(function()
    if not State.AutoFish or State.Selling then
        if wasFighting then endFight(); wasFighting = false end
        mg.active, holdingCast = false, false
        holdUp()
        return
    end
    local root = hudRoot()
    if not root then mg.active = false return end

    -- recast ~1s after the catch card disappears
    local showing = catchShowing()
    if showing then wasCatch = true
    elseif wasCatch then
        wasCatch = false
        State.CatchCount = (State.CatchCount or 0) + 1
        lastCast = tick() - State.CastInterval + 1
    end

    local charge = root:FindFirstChild("ChargeBar")
    local bite   = root:FindFirstChild("BitePrompt")
    local catchF = sub(root, "FightBlock", "Catch")
    local fighting = catchF and isShown(catchF)
    local biting   = bite and isShown(bite)
    local charging = charge and isShown(charge)
    mg.active = (fighting or biting or charging or holdingCast) and true or false
    if fighting and not wasFighting then
        fightT0 = tick()
        fz.zx, fz.zv, fz.mv, fz.ma, fz.inT, fz.totT = nil, 0, 0, 0, 0, 0   -- every fight starts fresh
    end
    if wasFighting and not fighting then endFight() end
    wasFighting = fighting and true or false

    -- 3) FIGHT: adaptive + predictive controller (hold = zone accelerates right, release = left)
    if fighting then
        holdingCast = false
        lastCast = tick()
        local track  = catchF:FindFirstChild("Track")
        local zone   = track and track:FindFirstChild("Zone")
        local marker = track and track:FindFirstChild("Marker")
        if State.AutoBar and zone and marker then
            local now = tick()
            local W = track.AbsoluteSize.X
            local zx, mx = cx(zone), cx(marker)
            local bangL = marker:FindFirstChild("Bang")            -- "!" above the fish
            local alert = (bangL and bangL.Visible) and true or false
            local k = alert and 0.9 or 0.6                         -- trust the newest sample more when the fish may dash
            local dt = now - fz.t
            if fz.zx and dt > 0.001 and dt < 0.25 then
                local zvS = fz.zv * (1 - k) + ((zx - fz.zx) / dt) * k
                local mvS = fz.mv * (1 - k) + ((mx - fz.mx) / dt) * k
                -- learn the zone's real acceleration while it is free of walls and input transients
                local lo = track.AbsolutePosition.X + zone.AbsoluteSize.X / 2 + 4
                local hi = track.AbsolutePosition.X + W - zone.AbsoluteSize.X / 2 - 4
                if now - fz.toggled > 0.12 and zx > lo and zx < hi then
                    local aObs = (zvS - fz.zv) / dt / W
                    local accelRight = (holding ~= State.InvertHold)
                    if accelRight and aObs > 0.2 and aObs < 8 then
                        fz.aUp = math.clamp(fz.aUp * 0.96 + aObs * 0.04, 0.3, 6)
                    elseif (not accelRight) and aObs < -0.2 and aObs > -8 then
                        fz.aDown = math.clamp(fz.aDown * 0.96 - aObs * 0.04, 0.3, 6)
                    end
                end
                fz.ma = math.clamp(fz.ma * 0.6 + ((mvS - fz.mv) / dt) * 0.4, -8 * W, 8 * W)   -- fish acceleration
                fz.zv, fz.mv = zvS, mvS
            else
                fz.zv, fz.mv = 0, 0
            end
            fz.zx, fz.mx, fz.t = zx, mx, now
            if dt > 0.001 and dt < 0.25 then
                fz.totT = fz.totT + dt
                if math.abs(mx - zx) < zone.AbsoluteSize.X / 2 then fz.inT = fz.inT + dt end
            end

            local Au, Ad = fz.aUp * W, fz.aDown * W
            local tau = State.Lead + 0.04                       -- latency + short look-ahead
            local zxp = zx + fz.zv * tau                       -- where the zone will be after input latency
            local txp = mx + fz.mv * tau + 0.5 * fz.ma * tau * tau   -- where the fish will be (velocity + acceleration)
            local vr = fz.zv - fz.mv                           -- zone speed relative to the fish
            local stop = (vr > 0) and (vr * vr / (2 * Ad)) or -(vr * vr / (2 * Au))
            local s = txp - (zxp + stop)                       -- >0: need to go right
            local band = zone.AbsoluteSize.X * (alert and 0 or 0.02)
            if s > band then fz.right = true elseif s < -band then fz.right = false end
            local press = fz.right
            if State.InvertHold then press = not press end
            if press ~= holding and now - fz.toggled > 0.02 then
                fz.toggled = now
                if press then holdDown() else holdUp() end
            end

            if State.FightLog and now - fz.logT > 0.05 and #fightLog < 4000 then
                fz.logT = now
                local reel = sub(catchF.Parent, "Reel", "Track")
                local fillF = reel and reel:FindFirstChild("Fill")
                local prog = (fillF and reel.AbsoluteSize.X > 0) and fillF.AbsoluteSize.X / reel.AbsoluteSize.X or -1
                fightLog[#fightLog + 1] = string.format("%.3f,%.1f,%.1f,%.1f,%.1f,%d,%.2f,%.2f,%.2f,%d",
                    now - fightT0, zx, mx, fz.zv, fz.mv, holding and 1 or 0, prog, fz.aUp, fz.aDown, alert and 1 or 0)
            end
        elseif holding and not tapping then
            holdUp()
        end
        return
    end
    fz.zx = nil

    -- 2) BITE: tap before the drain bar runs out
    if biting then
        if holdingCast then holdUp(); holdingCast = false end
        biteSince = biteSince or tick()
        lastCast = tick()
        if not tapping and tick() - biteSince > 0.15 and tick() - lastTap > 0.4 then
            lastTap, tapping = tick(), true
            task.spawn(function()
                holdDown(); task.wait(0.06); holdUp()
                tapping = false
            end)
        end
        return
    end
    biteSince = nil

    -- 1) CAST: hold, then release when the fill reaches the Perfect zone
    if charging then
        if holdingCast then
            local fill = charge:FindFirstChild("Fill")
            local perf = charge:FindFirstChild("Perfect")
            if fill and perf then
                local target = perf.AbsolutePosition.Y + perf.AbsoluteSize.Y / 2
                local y, now = fill.AbsolutePosition.Y, tick()
                local vy = (cast.y and now > cast.t) and (y - cast.y) / (now - cast.t) or 0
                cast.y, cast.t = y, now
                -- release slightly early to cancel input latency
                if y + vy * State.Lead <= target or fill.AbsoluteSize.Y >= charge.AbsoluteSize.Y * 0.92 then
                    holdUp(); holdingCast = false; lastCast = tick(); cast.y = nil
                end
            end
            if holdingCast and tick() - castStart > 4 then holdUp(); holdingCast = false; lastCast = tick() end
        end
        return
    end

    -- idle
    if holding and not holdingCast and not tapping then holdUp() end
    if holdingCast then
        if tick() - castStart > 2.5 then holdUp(); holdingCast = false; lastCast = tick() end
        return
    end
    if showing then return end
    if State.AutoSell and State.BagFull and tick() > (State.SellCooldown or 0) then return end
    if tick() - lastCast > State.CastInterval then
        local rod, equipped = findRod()
        if not rod then return end
        if not equipped then
            local h = hum(); if h then h:EquipTool(rod) end
            lastCast = tick() - State.CastInterval + 1.2
            return
        end
        castStart, holdingCast = tick(), true
        cast.y = nil
        holdDown()
    end
end))

local pFish = addTab("Fishing")
section(pFish, "Auto Fishing")
toggle(pFish, "Auto Fish (cast + catch)", false, function(v)
    State.AutoFish = v
    lastCast = 0
    if not v then release() end
    if v and not findRod() then notify("Fishing", "Fishing rod not found in Backpack.", T.Bad) end
end)
toggle(pFish, "Auto Fight (follow the zone)", true, function(v) State.AutoBar = v; if not v then holdUp() end end)
local inputBtn
inputBtn = button(pFish, "Input: " .. INPUT_MODES[1], function()
    holdUp()
    State.InputMode = (State.InputMode == INPUT_MODES[1]) and INPUT_MODES[2] or INPUT_MODES[1]
    inputBtn.Text = "Input: " .. State.InputMode
end)
toggle(pFish, "Invert hold/release (if the zone runs the wrong way)", false, function(v) State.InvertHold = v end)
slider(pFish, "Cast Timeout (sec)", 3, 30, 12, function(v) State.CastInterval = v end)
slider(pFish, "Initial Zone Accel (x0.1 widths/s2, auto-learned)", 5, 40, 14, function(v) State.ZoneAccel = v / 10; fz.aUp, fz.aDown = State.ZoneAccel, State.ZoneAccel end)
slider(pFish, "Input Latency Compensation (ms)", 0, 200, 30, function(v) State.Lead = v / 1000 end)
toggle(pFish, "Auto-tune latency per fight", true, function(v) State.AutoTune = v end)
toggle(pFish, "Log fight data (WMD_Dump/Fight.txt)", false, function(v) State.FightLog = v end)

-- ===== AUTO SELL: walk to seller -> sell when bag is FULL -> return to fishing location =====
State.AutoSell     = false
State.Selling      = false
State.BagFull      = false
State.SellCooldown = 0
State.SellKeywords = "myako,fisherman,sell"
State.TpFallback   = false
State.FishCF, State.SellCF = nil, nil

local PathfindingService = game:GetService("PathfindingService")
local GuiService = game:GetService("GuiService")

-- save / load locations (persists after rejoin if writefile is supported)
local LOCFILE = "WMD_Dump/locations.txt"
local function cfToStr(cf) local t = {} for i, v in ipairs({cf:GetComponents()}) do t[i] = tostring(v) end return table.concat(t, ",") end
local function strToCF(s)
    local n = {}
    for v in string.gmatch(s, "[^,]+") do n[#n + 1] = tonumber(v) end
    if #n == 12 then return CFrame.new(table.unpack(n)) end
end
local function saveLocs()
    pcall(function()
        if writefile then
            writefile(LOCFILE, "fish=" .. (State.FishCF and cfToStr(State.FishCF) or "") .. "\nsell=" .. (State.SellCF and cfToStr(State.SellCF) or ""))
        end
    end)
end
pcall(function()
    if readfile and isfile and isfile(LOCFILE) then
        local txt = readfile(LOCFILE)
        local f = string.match(txt, "fish=([^\n]*)")
        local s = string.match(txt, "sell=([^\n]*)")
        if f and f ~= "" then State.FishCF = strToCF(f) end
        if s and s ~= "" then State.SellCF = strToCF(s) end
    end
end)
if not State.SellCF then State.SellCF = CFrame.new(879.6, -66.0, -257.5) end   -- default: in front of Myako

local function sellKeys()
    local t = {}
    for k in string.gmatch(string.lower(State.SellKeywords), "[^,%s]+") do t[#t + 1] = k end
    return t
end
local function flat(a, b) return ((a - b) * Vector3.new(1, 0, 1)).Magnitude end

-- ---- read bag "BAG 2/20" (falls back to counting catch cards) ----
State.BagMax = 20
State.CatchCount = 0
local bagLabel, lastLabelSearch, warnedNoLabel = nil, 0, 0
local function parseBag(o)
    local txt = (o.ContentText ~= "" and o.ContentText) or o.Text
    local c, m = string.match(txt, "^%s*BAG%s*(%d+)%s*/%s*(%d+)")
    if c then return tonumber(c), tonumber(m) end
    c, m = string.match(txt, "^%s*(%d+)%s*/%s*(%d+)%s*$")
    if c then
        local p = o
        for _ = 1, 4 do
            p = p and p.Parent
            if p and string.find(string.lower(p.Name), "bag", 1, true) then return tonumber(c), tonumber(m) end
        end
        if o.Parent then
            for _, sib in ipairs(o.Parent:GetChildren()) do
                if sib ~= o and sib:IsA("TextLabel") and string.upper(sib.ContentText) == "BAG" then return tonumber(c), tonumber(m) end
            end
        end
    end
end
local function bagCount()
    if bagLabel and bagLabel.Parent then
        local c, m = parseBag(bagLabel)
        if c then
            State.CatchCount = c
            return c, m
        end
    end
    if tick() - lastLabelSearch > 4 then
        lastLabelSearch = tick()
        for _, o in ipairs(PG:GetDescendants()) do
            if o:IsA("TextLabel") and not o:IsDescendantOf(Gui) then
                local c, m = parseBag(o)
                if c then
                    bagLabel = o
                    State.CatchCount = c
                    return c, m
                end
            end
        end
    end
    return nil
end
local function effBag()
    local c, m = bagCount()
    if c then return c, m, true end
    return State.CatchCount, State.BagMax, false
end

local moneyLabel
local function money()
    if not (moneyLabel and moneyLabel.Parent) then
        moneyLabel = nil
        for _, o in ipairs(PG:GetDescendants()) do
            if o:IsA("TextLabel") and string.find(o:GetFullName(), "FishingMoney", 1, true) and string.find(o.ContentText, "RM", 1, true) then
                moneyLabel = o
                break
            end
        end
    end
    if moneyLabel then return tonumber((moneyLabel.ContentText:gsub("[^%d]", ""))) end
end

-- ---- sell prompt & button ----
local function promptPos(pr)
    local p = pr.Parent
    if p:IsA("BasePart") then return p.Position end
    if p:IsA("Attachment") then return p.WorldPosition end
    if p:IsA("Model") then return p:GetPivot().Position end
    local part = p:FindFirstAncestorOfClass("BasePart")
    return part and part.Position
end
local function findSellPrompts()
    local keys, list = sellKeys(), {}
    for _, o in ipairs(workspace:GetDescendants()) do
        if o:IsA("ProximityPrompt") then
            local s = string.lower(o.ActionText .. " " .. o.ObjectText .. " " .. o.Name .. " " .. (o.Parent and o.Parent.Name or "")
                .. " " .. ((o.Parent and o.Parent.Parent and o.Parent.Parent.Name) or ""))
            for _, k in ipairs(keys) do
                if string.find(s, k, 1, true) then list[#list + 1] = o break end
            end
        end
    end
    return list
end
local function clickGuiBtn(g)
    local inset = GuiService:GetGuiInset()
    local p = g.AbsolutePosition + g.AbsoluteSize / 2
    local x, y = p.X, p.Y + inset.Y
    pcall(function() VIM:SendTouchEvent(3, 0, x, y); task.wait(0.05); VIM:SendTouchEvent(3, 2, x, y) end)
    task.wait(0.1)
    pcall(function()
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
        task.wait(0.04)
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end)
    pcall(function()
        if getconnections then
            for _, sig in ipairs({g.MouseButton1Click, g.Activated}) do
                for _, c in ipairs(getconnections(sig)) do c:Fire() end
            end
        end
    end)
end
local function findSellButton()
    local keys, first, withAll = sellKeys(), nil, nil
    for _, g in ipairs(PG:GetDescendants()) do
        if g:IsA("GuiButton") and not g:IsDescendantOf(Gui) and isShown(g) then
            local s = string.lower(g.Name .. " " .. ((g:IsA("TextButton") and g.Text) or ""))
            for _, k in ipairs(keys) do
                if string.find(s, k, 1, true) then
                    first = first or g
                    if string.find(s, "all", 1, true) or string.find(s, "semua", 1, true) then withAll = withAll or g end
                    break
                end
            end
        end
    end
    return withAll or first
end

-- ---- walking (PathfindingService) ----
local function walkTo(pos, timeout)
    local h, r = hum(), root()
    if not (h and r) then return false end
    if h.SeatPart then h.Sit = false; h.Jump = true; task.wait(0.4) end
    local path = PathfindingService:CreatePath({AgentRadius = 2, AgentHeight = 5, AgentCanJump = true})
    local ok = pcall(function() path:ComputeAsync(r.Position, pos) end)
    if not ok or path.Status ~= Enum.PathStatus.Success then return false end
    local t0 = tick()
    for _, wp in ipairs(path:GetWaypoints()) do
        if not State.Selling or tick() - t0 > timeout then return false end
        r = root(); h = hum()
        if not (r and h) then return false end
        if wp.Action == Enum.PathWaypointAction.Jump then h.Jump = true end
        h:MoveTo(wp.Position)
        local t1 = tick()
        while flat(r.Position, wp.Position) > 3 and tick() - t1 < 2.5 do task.wait(0.1) end
        if flat(r.Position, wp.Position) > 3 then h.Jump = true end
    end
    return flat(root().Position, pos) < 8
end
local function goTo(cf)
    for _ = 1, 3 do
        if not State.Selling then return false end
        local r = root()
        if r and flat(r.Position, cf.Position) < 6 then return true end
        walkTo(cf.Position, 90)
    end
    local r = root()
    if r and flat(r.Position, cf.Position) < 6 then return true end
    if State.TpFallback and r then r.CFrame = cf; task.wait(0.6) return true end
    return false
end

local function firePrompt(pr)
    pcall(function()
        if fireproximityprompt then fireproximityprompt(pr)
        else pr:InputHoldBegin(); task.wait((pr.HoldDuration or 0) + 0.15); pr:InputHoldEnd() end
    end)
end

-- WMD seller: Workspace.Fishing.Fisherman (Myako) -> FishingPrompt (Talk) -> FishingPanel.Root.Talk.Row_SellAll.SellAll
local function myakoPrompt()
    local fishing = workspace:FindFirstChild("Fishing")
    local f = fishing and fishing:FindFirstChild("Fisherman")
    local hrp = f and f:FindFirstChild("HumanoidRootPart")
    local pr = hrp and hrp:FindFirstChild("FishingPrompt")
    if pr and pr:IsA("ProximityPrompt") then return pr end
    return findSellPrompts()[1]
end
local function panelButton(name)
    local panel = PG:FindFirstChild("FishingPanel")
    if not panel then return nil end
    for _, d in ipairs(panel:GetDescendants()) do
        if d:IsA("GuiButton") and d.Name == name and isShown(d) then return d end
    end
end

local function talkAndSell()
    local pr, r = myakoPrompt(), root()
    if not (pr and r) then return false end
    local pos = promptPos(pr)
    if pos and (r.Position - pos).Magnitude > (pr.MaxActivationDistance or 10) - 1 then
        walkTo(pos, 25)
    end
    for _ = 1, 3 do                                   -- open the talk panel
        if panelButton("SellAll") then break end
        firePrompt(pr)
        local t0 = tick()
        repeat task.wait(0.15) until panelButton("SellAll") or tick() - t0 > 2.5
    end
    local b = panelButton("SellAll")
    if not b then return false end
    local m0, c0 = money(), bagCount()
    local sold = false
    for _ = 1, 3 do
        clickGuiBtn(b)
        local t0 = tick()
        repeat
            task.wait(0.3)
            local m1, c1 = money(), bagCount()
            if (m0 and m1 and m1 > m0) or (c0 and c1 and c1 < c0) then sold = true end
        until sold or tick() - t0 > 3
        if sold then break end
        b = panelButton("SellAll") or b
    end
    local d = panelButton("Done")                      -- close the panel
    if d then clickGuiBtn(d); task.wait(0.6) end
    return sold
end

local function sellCycle()
    if State.Selling then return end
    if not State.FishCF then
        State.SellCooldown = tick() + 60
        return notify("Auto Sell", "Save the fishing location first.", T.Bad)
    end
    State.Selling = true
    release()
    local sold, backOK = false, false
    local ok, err = pcall(function()
        local target = State.SellCF
        if not target then notify("Auto Sell", "Seller location not saved yet.", T.Bad) return end
        notify("Auto Sell", "Bag full. Walking to Myako...", T.Accent)
        if not goTo(target) then notify("Auto Sell", "Failed to reach the seller.", T.Bad) return end
        for _ = 1, 2 do
            if talkAndSell() then sold = true break end
        end
        notify("Auto Sell", sold and "Sold successfully." or "Sale failed (could not confirm).", sold and T.Good or T.Bad)
    end)
    if not ok then warn("[WMD] sellCycle:", err) end
    -- return to the fishing location (even if the sale failed)
    local back = pcall(function() backOK = goTo(State.FishCF) end) and backOK
    if backOK then
        local r = root(); if r then r.CFrame = State.FishCF end   -- fix exact position & facing
        notify("Auto Sell", "Back at the fishing spot.", T.Good)
    else
        State.AutoFish = false
        notify("Auto Sell", "Could not return to the fishing spot. Auto Fish stopped.", T.Bad)
    end
    if sold then State.CatchCount = 0 else State.SellCooldown = tick() + 60 end
    State.Selling = false
    lastCast = 0
end

-- bag watcher
task.spawn(function()
    while Gui.Parent do
        task.wait(0.5)
        if State.AutoSell then
            local c, m, real = effBag()
            State.BagFull = (c and m and c >= m) and true or false
            if not real and tick() > warnedNoLabel then
                warnedNoLabel = tick() + 120
                notify("Auto Sell", "Bag label not found. Counting catches instead (capacity " .. State.BagMax .. ").", T.Accent)
            end
            if State.BagFull and not State.Selling and not mg.active and not catchShowing() and tick() > State.SellCooldown then
                task.spawn(sellCycle)
            end
        else
            State.BagFull = false
        end
    end
end)

-- ---- UI ----
local function locStr(cf) local p = cf.Position return string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z) end
section(pFish, "Locations (important)")
button(pFish, "Save Fishing Location (stand at the fishing spot)", function()
    local r = root(); if not r then return end
    State.FishCF = r.CFrame; saveLocs()
    print("[WMD] Fishing location: Vector3.new(" .. locStr(r.CFrame) .. ")")
    notify("Fishing Location", "Saved: " .. locStr(r.CFrame), T.Good)
end)
button(pFish, "Save Seller Location (stand in front of the seller)", function()
    local r = root(); if not r then return end
    State.SellCF = r.CFrame; saveLocs()
    print("[WMD] Seller location: Vector3.new(" .. locStr(r.CFrame) .. ")")
    notify("Seller Location", "Saved: " .. locStr(r.CFrame), T.Good)
end)
local function testGo(cf, name)
    if not cf then return notify("Test", name .. " not saved yet.", T.Bad) end
    if State.Selling then return end
    task.spawn(function()
        State.Selling = true
        local ok = goTo(cf)
        State.Selling = false
        notify("Test", ok and ("Reached " .. name) or ("Failed to reach " .. name), ok and T.Good or T.Bad)
    end)
end
button(pFish, "Test: Walk to Seller", function() testGo(State.SellCF, "seller") end)
button(pFish, "Test: Walk to Fishing Location", function() testGo(State.FishCF, "fishing location") end)

section(pFish, "Auto Sell (only when bag is FULL)")
toggle(pFish, "Auto Sell when bag is full", false, function(v)
    State.AutoSell = v
    if v and not State.FishCF then notify("Auto Sell", "Save the fishing and seller locations first.", T.Bad) end
end)
slider(pFish, "Bag capacity (used only if the BAG label is not found)", 5, 60, 20, function(v) State.BagMax = v end)
toggle(pFish, "Teleport if walking fails (higher risk)", false, function(v) State.TpFallback = v end)
input(pFish, "Sell prompt / button keywords (comma-separated)", State.SellKeywords, function(t) State.SellKeywords = t end)
button(pFish, "Scan Sell Prompt & Bag", function()
    local list = findSellPrompts()
    for _, pr in ipairs(list) do
        print("[WMD] Prompt:", pr:GetFullName(), "| Action:", pr.ActionText, "| Object:", pr.ObjectText, "| Pos:", promptPos(pr))
    end
    local b = findSellButton()
    local c, m = bagCount()
    print("[WMD] Sell button:", b and b:GetFullName() or "none", "| Bag:", c, m)
    notify("Scan", #list .. " prompts | button: " .. (b and b.Name or "-") .. " | bag: " .. tostring(c) .. "/" .. tostring(m), (#list > 0 or b) and T.Good or T.Bad)
end)
button(pFish, "Sell Now (one full cycle)", function() task.spawn(sellCycle) end)

section(pFish, "Diagnostics")
button(pFish, "Scan Fishing HUD (live state)", function()
    local root = hudRoot()
    if not root then return notify("Scan", "FishingHUD not found.", T.Bad) end
    local charge, bite = root:FindFirstChild("ChargeBar"), root:FindFirstChild("BitePrompt")
    local catchF = sub(root, "FightBlock", "Catch")
    local zone, marker = sub(catchF, "Track", "Zone"), sub(catchF, "Track", "Marker")
    print("[WMD] ChargeBar shown:", charge and isShown(charge))
    print("[WMD] BitePrompt shown:", bite and isShown(bite))
    print("[WMD] Fight shown:", catchF and isShown(catchF))
    print("[WMD] Zone X:", zone and cx(zone), "| Marker X:", marker and cx(marker))
    print("[WMD] Rod:", (findRod()) and findRod().Name or "none", "| Input:", State.InputMode)
    notify("Scan", "HUD found. See console (F9).", T.Good)
end)
button(pFish, "Scan Fishing Remotes", function()
    local keys, n = fishKeys(), 0
    for _, o in ipairs(RS:GetDescendants()) do
        if (o:IsA("RemoteEvent") or o:IsA("RemoteFunction")) and matches(o.Name, keys) then
            n += 1; print("[WMD] Remote:", o:GetFullName(), o.ClassName)
        end
    end
    notify("Scan Remotes", n .. " remotes found (see console / F9).", n > 0 and T.Good or T.Bad)
end)



----------------------------------------------------------------
-- TAB: MISC
----------------------------------------------------------------
local pMisc = addTab("Misc")
section(pMisc, "Utilities")
toggle(pMisc, "Anti-AFK", true, function(v) State.AntiAFK = v end)
button(pMisc, "Rejoin Server", function()
    TeleportService:Teleport(game.PlaceId, LP)
end)
button(pMisc, "Copy Current Coordinates", function()
    local r = root()
    if r and setclipboard then
        local p = r.Position
        setclipboard(string.format("Vector3.new(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z))
        notify("Misc", "Coordinates copied.", T.Good)
    else
        notify("Misc", "Executor does not support clipboard.", T.Bad)
    end
end)
section(pMisc, "Info")
new("TextLabel", {Parent = pMisc, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), Font = Enum.Font.Gotham, TextSize = 12,
    TextColor3 = T.SubText, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    Text = "WMD Neo Hub v1.1  •  Toggle UI: RightShift / WMD button."})
button(pMisc, "Unload Script", function()
    State.Fly, State.Noclip, State.Boost, State.AutoFish, State.AutoSell = false, false, false, false, false
    release()
    clearESP()
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    local r = root()
    if r then for _, n in ipairs({"WMD_FlyBV", "WMD_FlyBG"}) do local o = r:FindFirstChild(n); if o then o:Destroy() end end end
    local h = hum(); if h then h.PlatformStand = false end
    Gui:Destroy()
end)

----------------------------------------------------------------
-- RUNTIME LOOPS
----------------------------------------------------------------
table.insert(Connections, RunService.Stepped:Connect(function()
    if State.Noclip and char() then
        for _, p in ipairs(char():GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end
end))

table.insert(Connections, RunService.RenderStepped:Connect(function(dt)
    local h, r = hum(), root()
    Cam.FieldOfView = State.FOV

    if h and not h.SeatPart then
        if h.WalkSpeed ~= State.WalkSpeed and State.WalkSpeed ~= 16 then h.WalkSpeed = State.WalkSpeed end
        h.UseJumpPower = true
        if State.JumpPower ~= 50 then h.JumpPower = State.JumpPower end
    end

    -- Fly
    if State.Fly and h and r then
        local bv = r:FindFirstChild("WMD_FlyBV") or new("BodyVelocity", {Name = "WMD_FlyBV", MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero, Parent = r})
        local bg = r:FindFirstChild("WMD_FlyBG") or new("BodyGyro", {Name = "WMD_FlyBG", MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4, Parent = r})
        h.PlatformStand = true
        local d = Cam.CFrame:VectorToObjectSpace(h.MoveDirection)
        bv.Velocity = (Cam.CFrame.LookVector * -d.Z + Cam.CFrame.RightVector * d.X) * State.FlySpeed
        bg.CFrame = Cam.CFrame
    end

    -- Vehicle boost
    if State.Boost then
        local s = seatPart()
        if s then
            local rootPart = s.AssemblyRootPart or s
            local throttle = 0
            if s:IsA("VehicleSeat") then throttle = s.ThrottleFloat end
            local shift = UIS:IsKeyDown(Enum.KeyCode.LeftShift)
            if shift or throttle ~= 0 then
                local dir = (throttle < 0 and -1 or 1) * s.CFrame.LookVector
                rootPart.AssemblyLinearVelocity = rootPart.AssemblyLinearVelocity + dir * (State.BoostPower * dt * 3)
            end
        end
    end

    -- Fullbright
    if State.Fullbright then
        Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false; Lighting.Ambient = Color3.fromRGB(200, 200, 200)
    end
end))

table.insert(Connections, UIS.JumpRequest:Connect(function()
    if State.InfJump then local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end))

table.insert(Connections, LP.Idled:Connect(function()
    if State.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end))

table.insert(Connections, Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function() task.wait(1); if State.ESP then applyESP(p) end end)
    refreshPlayers()
end))
table.insert(Connections, Players.PlayerRemoving:Connect(function(p)
    if espObjects[p] then espObjects[p]:Destroy(); espObjects[p] = nil end
    task.defer(refreshPlayers)
end))
for _, p in ipairs(Players:GetPlayers()) do
    p.CharacterAdded:Connect(function() task.wait(1); if State.ESP then applyESP(p) end end)
end

----------------------------------------------------------------
-- START
----------------------------------------------------------------
selectTab("Player")
Main.Size = UDim2.new(0, 0, 0, 0)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
tween(Main, 0.35, {Size = UDim2.new(0, 520, 0, 340), Position = UDim2.new(0.5, -260, 0.5, -170)})
task.delay(0.4, function() notify("WMD Neo Hub", "Loaded successfully. Drive safe!", T.Accent) end)
