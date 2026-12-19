--[[
    NAMHUB / DEX UI v6.1
    - Trang chủ: chỉ ảnh 122914559940763 bo góc, cắt bỏ phần chữ trên ảnh, KHÔNG viền
    - Cài đặt: 14 mục tùy biến màu sắc / nền / bo góc / độ mờ / hiệu ứng / ẩn hiện
    - Chống chồng đè: layout cố định, popup layer riêng, forward-declare biến
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local parentGui = playerGui
if type(gethui) == "function" then
    local ok, res = pcall(gethui)
    if ok and res then parentGui = res end
end

local old = parentGui:FindFirstChild("DexUI_Replica")
if old then old:Destroy() end

-- ============ ASSET ============
local LOGO_ID = "rbxassetid://122914559940763"

-- ============ THEMES ============
local Themes = {
    NamHub = {
        Bg=Color3.fromRGB(10,11,26), Panel=Color3.fromRGB(17,19,42),
        Card=Color3.fromRGB(20,22,48), Primary=Color3.fromRGB(138,92,255),
        Secondary=Color3.fromRGB(80,175,255), Text=Color3.fromRGB(240,244,255),
        SubText=Color3.fromRGB(155,165,205), Border=Color3.fromRGB(65,75,140),
        AccentBg=Color3.fromRGB(92,68,225), Danger=Color3.fromRGB(255,90,110),
        Success=Color3.fromRGB(70,235,140),
    },
    Ice = {
        Bg=Color3.fromRGB(10,20,24), Panel=Color3.fromRGB(14,26,32),
        Card=Color3.fromRGB(8,16,20), Primary=Color3.fromRGB(56,190,255),
        Secondary=Color3.fromRGB(90,255,200), Text=Color3.fromRGB(232,244,248),
        SubText=Color3.fromRGB(135,160,170), Border=Color3.fromRGB(40,78,90),
        AccentBg=Color3.fromRGB(18,46,58), Danger=Color3.fromRGB(255,90,110),
        Success=Color3.fromRGB(70,235,140),
    },
    Ocean = {
        Bg=Color3.fromRGB(8,18,35), Panel=Color3.fromRGB(12,30,55),
        Card=Color3.fromRGB(7,20,40), Primary=Color3.fromRGB(45,130,255),
        Secondary=Color3.fromRGB(40,220,255), Text=Color3.fromRGB(230,240,255),
        SubText=Color3.fromRGB(140,170,205), Border=Color3.fromRGB(35,75,130),
        AccentBg=Color3.fromRGB(15,50,90), Danger=Color3.fromRGB(255,90,110),
        Success=Color3.fromRGB(70,235,140),
    },
    Purple = {
        Bg=Color3.fromRGB(20,12,30), Panel=Color3.fromRGB(32,18,48),
        Card=Color3.fromRGB(19,12,30), Primary=Color3.fromRGB(180,100,255),
        Secondary=Color3.fromRGB(255,100,220), Text=Color3.fromRGB(245,235,255),
        SubText=Color3.fromRGB(175,150,195), Border=Color3.fromRGB(90,55,120),
        AccentBg=Color3.fromRGB(50,25,70), Danger=Color3.fromRGB(255,90,110),
        Success=Color3.fromRGB(70,235,140),
    },
    Sunset = {
        Bg=Color3.fromRGB(30,15,15), Panel=Color3.fromRGB(48,23,22),
        Card=Color3.fromRGB(27,13,15), Primary=Color3.fromRGB(255,130,90),
        Secondary=Color3.fromRGB(255,195,90), Text=Color3.fromRGB(255,240,230),
        SubText=Color3.fromRGB(190,155,145), Border=Color3.fromRGB(110,65,55),
        AccentBg=Color3.fromRGB(60,30,25), Danger=Color3.fromRGB(255,90,110),
        Success=Color3.fromRGB(70,235,140),
    },
    Mono = {
        Bg=Color3.fromRGB(15,15,17), Panel=Color3.fromRGB(27,27,30),
        Card=Color3.fromRGB(18,18,20), Primary=Color3.fromRGB(235,235,235),
        Secondary=Color3.fromRGB(170,170,170), Text=Color3.fromRGB(245,245,245),
        SubText=Color3.fromRGB(160,160,160), Border=Color3.fromRGB(75,75,75),
        AccentBg=Color3.fromRGB(45,45,48), Danger=Color3.fromRGB(255,90,110),
        Success=Color3.fromRGB(70,235,140),
    }
}

local BackgroundPresets = {
    Midnight = { Color3.fromRGB(20,22,50), Color3.fromRGB(9,10,24) },
    DeepSpace = { Color3.fromRGB(8,10,28), Color3.fromRGB(2,3,10) },
    Aurora = { Color3.fromRGB(18,36,48), Color3.fromRGB(8,14,26) },
    PureDark = { Color3.fromRGB(12,12,14), Color3.fromRGB(5,5,6) },
}

local C = {}
for k, v in pairs(Themes.NamHub) do C[k] = v end

local Settings = {
    Theme = "NamHub",
    PrimaryAccent = C.Primary,
    SecondaryAccent = C.Secondary,
    Background = "Midnight",
    Opacity = 1,
    CornerSize = 16,
    DualTone = true,
    Glow = true,
    Animations = true,
    BackgroundRings = true,
    CompactMode = false,
    ShowVip = true,
    ShowFooter = true,
}

local Bindings = {
    panels = {},
    cards = {},
    primaryTexts = {},
    subTexts = {},
    accentBtns = {},
    toggles = {},
    settingsCards = {},
}

-- Forward declare để callback không bị nil
local applyAllColors, applyTheme, applyBackground, applyWindowProps
local primarySwatch, secondarySwatch, bgBtn, opacityBtn, cornerBtn
local vipCard, footer, bgRingsFrame

-- ============ HELPERS ============
local function tween(obj, dur, props, style)
    if not Settings.Animations then
        for k, v in pairs(props) do
            pcall(function() obj[k] = v end)
        end
        return
    end
    local t = TweenService:Create(obj,
        TweenInfo.new(dur or 0.15, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        props)
    t:Play()
    return t
end

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = obj
    return c
end

local function outline(obj, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or C.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.4
    s.Parent = obj
    return s
end

local function label(parent, text, size, pos, textSize, color, font, bindType)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.Size = size
    l.Position = pos
    l.Font = font or Enum.Font.Gotham
    l.TextSize = textSize or 12
    l.TextColor3 = color or C.Text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    if bindType and Bindings[bindType] then
        table.insert(Bindings[bindType], l)
    end
    return l
end

local function button(parent, text, size, pos, isAccent)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = isAccent and C.AccentBg or C.Panel
    b.Text = text
    b.TextColor3 = C.Text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.AutoButtonColor = false
    b.Parent = parent
    corner(b, 7)
    local st = outline(b, isAccent and C.Primary or C.Border, 0.4)
    if isAccent then
        table.insert(Bindings.accentBtns, { btn = b, stroke = st })
    end
    return b
end

-- ============ VECTOR ICONS ============
local function makeIcon(parent, kind, color, sz)
    sz = sz or 16
    local holder = Instance.new("Frame")
    holder.Name = "Icon_" .. kind
    holder.Size = UDim2.fromOffset(sz, sz)
    holder.AnchorPoint = Vector2.new(0.5, 0.5)
    holder.Position = UDim2.fromScale(0.5, 0.5)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local col = color or C.Primary
    local s = sz / 20

    local function part(w, h, pos, rounded, isStroke)
        local f = Instance.new("Frame")
        f.Size = UDim2.fromOffset(w * s, h * s)
        f.Position = pos
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.BackgroundColor3 = col
        f.BackgroundTransparency = isStroke and 1 or 0
        f.BorderSizePixel = 0
        f.Parent = holder
        if rounded then corner(f, math.max(1, rounded * s)) end
        if isStroke then
            local st = Instance.new("UIStroke")
            st.Color = col
            st.Thickness = 1.5
            st.Parent = f
        end
        return f
    end

    if kind == "home" then
        part(13, 11, UDim2.new(0.5, 0, 0.62, 0), 2, false)
        local roof = part(14, 3, UDim2.new(0.5, 0, 0.3, 0), 1, false)
        roof.Rotation = 45
    elseif kind == "script" then
        part(13, 15, UDim2.new(0.5, 0, 0.5, 0), 2, true)
        part(7, 1.5, UDim2.new(0.5, 0, 0.34, 0), 0.8, false)
        part(7, 1.5, UDim2.new(0.5, 0, 0.5, 0), 0.8, false)
        part(5, 1.5, UDim2.new(0.42, 0, 0.66, 0), 0.8, false)
    elseif kind == "settings" then
        part(15, 15, UDim2.new(0.5, 0, 0.5, 0), 7, true)
        part(6, 6, UDim2.new(0.5, 0, 0.5, 0), 3, false)
        part(18, 2, UDim2.new(0.5, 0, 0.5, 0), 1, false)
    elseif kind == "search" then
        part(11, 11, UDim2.new(0.45, 0, 0.45, 0), 5, true)
        local h = part(5.5, 2, UDim2.new(0.7, 0, 0.7, 0), 1, false)
        h.Rotation = 45
    elseif kind == "close" then
        part(11, 2, UDim2.new(0.5, 0, 0.5, 0), 1, false).Rotation = 45
        part(11, 2, UDim2.new(0.5, 0, 0.5, 0), 1, false).Rotation = -45
    elseif kind == "minimize" then
        part(11, 2, UDim2.new(0.5, 0, 0.5, 0), 1, false)
    elseif kind == "warning" then
        part(15, 15, UDim2.new(0.5, 0, 0.5, 0), 7, true)
        part(2, 7, UDim2.new(0.5, 0, 0.42, 0), 1, false)
        part(2, 2, UDim2.new(0.5, 0, 0.66, 0), 1, false)
    elseif kind == "discord" then
        part(14, 10, UDim2.new(0.5, 0, 0.55, 0), 5, false)
        part(3, 3, UDim2.new(0.38, 0, 0.55, 0), 1.5, false).BackgroundColor3 = C.Bg
        part(3, 3, UDim2.new(0.62, 0, 0.55, 0), 1.5, false).BackgroundColor3 = C.Bg
    elseif kind == "youtube" then
        part(15, 11, UDim2.new(0.5, 0, 0.5, 0), 3, false)
        local tri = part(5, 5, UDim2.new(0.52, 0, 0.5, 0), 1, false)
        tri.BackgroundColor3 = C.Bg
        tri.Rotation = 45
    elseif kind == "palette" then
        part(15, 15, UDim2.new(0.5, 0, 0.5, 0), 7, true)
        part(3.5, 3.5, UDim2.new(0.35, 0, 0.35, 0), 2, false)
        part(3.5, 3.5, UDim2.new(0.65, 0, 0.35, 0), 2, false)
        part(3.5, 3.5, UDim2.new(0.5, 0, 0.68, 0), 2, false)
    elseif kind == "droplet" then
        part(11, 11, UDim2.new(0.5, 0, 0.55, 0), 5, true)
        local top = part(7, 7, UDim2.new(0.5, 0, 0.32, 0), 2, false)
        top.Rotation = 45
    elseif kind == "sparkle" then
        part(3.5, 15, UDim2.new(0.5, 0, 0.5, 0), 2, false)
        part(15, 3.5, UDim2.new(0.5, 0, 0.5, 0), 2, false)
        part(5, 5, UDim2.new(0.5, 0, 0.5, 0), 2.5, false)
    elseif kind == "layer" then
        part(13, 4, UDim2.new(0.5, 0, 0.35, 0), 2, false)
        part(13, 4, UDim2.new(0.5, 0, 0.55, 0), 2, false)
        part(13, 4, UDim2.new(0.5, 0, 0.75, 0), 2, false)
    elseif kind == "square" then
        part(14, 14, UDim2.new(0.5, 0, 0.5, 0), 3, true)
    end
    return holder
end

local function recolorIcon(holder, newColor)
    for _, d in ipairs(holder:GetDescendants()) do
        if d:IsA("Frame") then
            if d.BackgroundTransparency < 1 then
                d.BackgroundColor3 = newColor
            end
            local st = d:FindFirstChildWhichIsA("UIStroke")
            if st then st.Color = newColor end
        end
    end
end

-- ============ SCREEN GUI ============
local gui = Instance.new("ScreenGui")
gui.Name = "DexUI_Replica"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parentGui

-- ============ MAIN WINDOW ============
local BASE_W, BASE_H = 860, 510
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(BASE_W, BASE_H)
main.Position = UDim2.fromScale(0.5, 0.5)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.BackgroundColor3 = C.Bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
local mainCorner = corner(main, Settings.CornerSize)
local mainStroke = outline(main, C.Primary, 0.25, 2)

local mainGrad = Instance.new("UIGradient")
mainGrad.Color = ColorSequence.new(Color3.fromRGB(20,22,50), Color3.fromRGB(9,10,24))
mainGrad.Rotation = 45
mainGrad.Parent = main

-- Background rings layer (có thể tắt/bật trong Settings)
bgRingsFrame = Instance.new("Frame")
bgRingsFrame.Name = "BgRings"
bgRingsFrame.Size = UDim2.fromScale(1, 1)
bgRingsFrame.BackgroundTransparency = 1
bgRingsFrame.ZIndex = 0
bgRingsFrame.Parent = main
for i = 1, 10 do
    local ring = Instance.new("Frame")
    ring.Size = UDim2.fromOffset(260 + i * 45, 180 + i * 32)
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.Position = UDim2.fromScale(0.5, 0.5)
    ring.BackgroundTransparency = 1
    ring.BorderSizePixel = 0
    ring.ZIndex = 0
    ring.Parent = bgRingsFrame
    corner(ring, 999)
    local st = outline(ring, C.Primary, 0.94, 1)
    ring.Rotation = i * 5
end

local scale = Instance.new("UIScale")
scale.Parent = main

local minimized = false
local savedSize = UDim2.fromOffset(BASE_W, BASE_H)
local savedPos = UDim2.fromScale(0.5, 0.5)

local function fit()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local s = math.min(1, (vp.X - 20) / BASE_W, (vp.Y - 20) / BASE_H)
    scale.Scale = math.max(0.35, s)
end

local camConn
local function bindCamera()
    if camConn then camConn:Disconnect() end
    local cam = Workspace.CurrentCamera
    if cam then
        camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
    end
    fit()
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
bindCamera()

-- ============ TOP BAR ============
local top = Instance.new("Frame")
top.Name = "TopBar"
top.Size = UDim2.new(1, 0, 0, 58)
top.BackgroundTransparency = 1
top.ZIndex = 2
top.Parent = main

local topLogoImg = Instance.new("ImageLabel")
topLogoImg.Name = "TopLogo"
topLogoImg.BackgroundTransparency = 1
topLogoImg.Image = LOGO_ID
topLogoImg.ScaleType = Enum.ScaleType.Fit
topLogoImg.Size = UDim2.fromOffset(42, 42)
topLogoImg.Position = UDim2.fromOffset(14, 8)
topLogoImg.Parent = top
corner(topLogoImg, 10)

local brandTitle = label(top, "NAMHUB", UDim2.fromOffset(130, 22), UDim2.fromOffset(64, 8), 18, C.Text, Enum.Font.GothamBlack)
local brandGrad = Instance.new("UIGradient")
brandGrad.Color = ColorSequence.new(Color3.new(1,1,1), C.Primary)
brandGrad.Parent = brandTitle

label(top, "Script Hub • Make it better!", UDim2.fromOffset(220, 15), UDim2.fromOffset(64, 31), 10, C.SubText, Enum.Font.GothamMedium, "subTexts")

-- Search bar
local searchWrap = Instance.new("Frame")
searchWrap.Size = UDim2.fromOffset(280, 34)
searchWrap.Position = UDim2.new(0.5, -10, 0, 12)
searchWrap.BackgroundColor3 = C.Panel
searchWrap.BackgroundTransparency = 0.15
searchWrap.Parent = top
corner(searchWrap, 10)
outline(searchWrap, C.Border, 0.5)
table.insert(Bindings.panels, searchWrap)

local searchIconHolder = Instance.new("Frame")
searchIconHolder.Size = UDim2.fromOffset(16, 16)
searchIconHolder.Position = UDim2.fromOffset(10, 9)
searchIconHolder.BackgroundTransparency = 1
searchIconHolder.Parent = searchWrap
makeIcon(searchIconHolder, "search", C.SubText, 14)

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -36, 1, 0)
searchBox.Position = UDim2.fromOffset(32, 0)
searchBox.BackgroundTransparency = 1
searchBox.Text = ""
searchBox.PlaceholderText = "Tìm kiếm script..."
searchBox.PlaceholderColor3 = C.SubText
searchBox.TextColor3 = C.Text
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextXAlignment = Enum.TextXAlignment.Left
searchBox.ClearTextOnFocus = false
searchBox.Parent = searchWrap

local function windowBtn(iconKind, pos, hoverCol, iconCol)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(32, 32)
    b.Position = pos
    b.BackgroundColor3 = C.Panel
    b.BackgroundTransparency = 0.25
    b.Text = ""
    b.AutoButtonColor = false
    b.Parent = top
    corner(b, 9)
    local st = outline(b, C.Border, 0.5)
    table.insert(Bindings.panels, b)
    makeIcon(b, iconKind, iconCol or C.Text, 15)

    b.MouseEnter:Connect(function()
        tween(b, 0.12, { BackgroundTransparency = 0 })
        tween(st, 0.12, { Color = hoverCol or C.Primary })
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.12, { BackgroundTransparency = 0.25 })
        tween(st, 0.12, { Color = C.Border })
    end)
    return b
end

local minBtn = windowBtn("minimize", UDim2.new(1, -84, 0, 13))
local closeBtn = windowBtn("close", UDim2.new(1, -44, 0, 13), C.Danger, Color3.fromRGB(255, 110, 125))

-- ============ DYNAMIC ISLAND ============
local island = Instance.new("TextButton")
island.Name = "DynamicIsland"
island.Size = UDim2.fromOffset(148, 34)
island.Position = UDim2.new(0.5, 0, 0, 6)
island.AnchorPoint = Vector2.new(0.5, 0)
island.BackgroundColor3 = Color3.fromRGB(8, 9, 20)
island.BackgroundTransparency = 0.05
island.Text = ""
island.AutoButtonColor = false
island.Visible = false
island.Parent = gui
corner(island, 17)
outline(island, C.Primary, 0.25)

local islandPulse = Instance.new("Frame")
islandPulse.Size = UDim2.fromOffset(20, 20)
islandPulse.Position = UDim2.fromOffset(7, 7)
islandPulse.BackgroundColor3 = C.Primary
islandPulse.BackgroundTransparency = 0.5
islandPulse.BorderSizePixel = 0
islandPulse.Parent = island
corner(islandPulse, 6)

task.spawn(function()
    while island.Parent do
        if island.Visible then
            local t = TweenService:Create(islandPulse,
                TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(1, 1), BackgroundTransparency = 1 })
            t:Play()
            t.Completed:Wait()
            islandPulse.Size = UDim2.fromOffset(20, 20)
            islandPulse.Position = UDim2.fromOffset(7, 7)
            islandPulse.BackgroundTransparency = 0.5
        else
            task.wait(0.2)
        end
    end
end)

local islandLogo = Instance.new("ImageLabel")
islandLogo.BackgroundTransparency = 1
islandLogo.Image = LOGO_ID
islandLogo.ScaleType = Enum.ScaleType.Crop
islandLogo.Size = UDim2.fromOffset(20, 20)
islandLogo.Position = UDim2.fromOffset(7, 7)
islandLogo.ZIndex = 2
islandLogo.Parent = island
corner(islandLogo, 6)

local islandLbl = label(island, "NamHub", UDim2.new(1, -34, 1, 0), UDim2.fromOffset(32, 0), 12, C.Text, Enum.Font.GothamBold)
islandLbl.TextYAlignment = Enum.TextYAlignment.Center

local function restore()
    if not minimized then return end
    minimized = false
    island.Visible = false
    main.Visible = true
    main.Size = UDim2.fromOffset(0, 0)
    main.Position = UDim2.fromScale(0.5, 0.5)
    tween(main, 0.26, { Size = savedSize, Position = savedPos }, Enum.EasingStyle.Back)
end
island.MouseButton1Click:Connect(restore)

local function minimize()
    if minimized then return end
    minimized = true
    savedSize = UDim2.fromOffset(BASE_W, BASE_H)
    savedPos = main.Position
    tween(main, 0.2, { Size = UDim2.fromOffset(0, 0) })
    task.delay(0.22, function()
        if not gui.Parent then return end
        main.Visible = false
        island.Visible = true
        island.Size = UDim2.fromOffset(0, 34)
        tween(island, 0.22, { Size = UDim2.fromOffset(148, 34) }, Enum.EasingStyle.Back)
    end)
end
minBtn.MouseButton1Click:Connect(minimize)

-- ============ CLOSE CONFIRMATION ============
local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.new(0, 0, 0)
overlay.BackgroundTransparency = 0.45
overlay.Visible = false
overlay.ZIndex = 120
overlay.Parent = main

local confirm = Instance.new("Frame")
confirm.Size = UDim2.fromOffset(300, 165)
confirm.Position = UDim2.fromScale(0.5, 0.5)
confirm.AnchorPoint = Vector2.new(0.5, 0.5)
confirm.BackgroundColor3 = C.Panel
confirm.BorderSizePixel = 0
confirm.ZIndex = 121
confirm.Parent = overlay
corner(confirm, 14)
outline(confirm, C.Primary, 0.2, 1.5)
table.insert(Bindings.panels, confirm)

local warnHolder = Instance.new("Frame")
warnHolder.Size = UDim2.fromOffset(38, 38)
warnHolder.Position = UDim2.new(0.5, -19, 0, 14)
warnHolder.BackgroundColor3 = Color3.fromRGB(50, 20, 28)
warnHolder.BorderSizePixel = 0
warnHolder.ZIndex = 122
warnHolder.Parent = confirm
corner(warnHolder, 10)
outline(warnHolder, C.Danger, 0.4)
makeIcon(warnHolder, "warning", C.Danger, 22)

local confirmTitle = label(confirm, "Đóng NAMHUB?", UDim2.new(1, -20, 0, 24), UDim2.fromOffset(10, 58), 15, C.Text, Enum.Font.GothamBold)
confirmTitle.TextXAlignment = Enum.TextXAlignment.Center

local confirmDesc = label(confirm, "Bạn có chắc muốn đóng giao diện không?", UDim2.new(1, -20, 0, 24), UDim2.fromOffset(10, 84), 11, C.SubText)
confirmDesc.TextXAlignment = Enum.TextXAlignment.Center

local cancelConfirm = button(confirm, "Hủy", UDim2.fromOffset(115, 32), UDim2.new(0, 24, 1, -46))
local deleteConfirm = button(confirm, "Đóng", UDim2.fromOffset(115, 32), UDim2.new(1, -139, 1, -46))
deleteConfirm.BackgroundColor3 = Color3.fromRGB(170, 45, 65)
deleteConfirm.TextColor3 = Color3.fromRGB(255, 235, 235)

closeBtn.MouseButton1Click:Connect(function() overlay.Visible = true end)
cancelConfirm.MouseButton1Click:Connect(function() overlay.Visible = false end)
deleteConfirm.MouseButton1Click:Connect(function() gui:Destroy() end)

-- ============ DRAG ============
local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- ============ SIDEBAR ============
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 168, 1, -68)
sidebar.Position = UDim2.fromOffset(10, 60)
sidebar.BackgroundColor3 = C.Panel
sidebar.BackgroundTransparency = 0.15
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 2
sidebar.Parent = main
corner(sidebar, 12)
outline(sidebar, C.Border, 0.55)
table.insert(Bindings.panels, sidebar)

-- ============ CONTENT ============
local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -188, 1, -76)
content.Position = UDim2.fromOffset(186, 64)
content.BackgroundTransparency = 1
content.ZIndex = 2
content.Parent = main

-- ============ POPUP LAYER ============
local popupLayer = Instance.new("Frame")
popupLayer.Name = "PopupLayer"
popupLayer.Size = UDim2.fromScale(1, 1)
popupLayer.BackgroundTransparency = 1
popupLayer.ZIndex = 200
popupLayer.Parent = main

local activePopup = nil
local function closePopup()
    if activePopup then
        activePopup:Destroy()
        activePopup = nil
    end
end

-- ============ PAGES ============
local pageNames = {"Trang chủ", "Script", "Cài đặt"}
local pageIcons = {
    ["Trang chủ"] = "home",
    ["Script"] = "script",
    ["Cài đặt"] = "settings",
}
local pages = {}
local navRefs = {}
local currentPage = "Trang chủ"

-- Trang chủ
local homePage = Instance.new("Frame")
homePage.Name = "Trang chủ"
homePage.Size = UDim2.fromScale(1, 1)
homePage.BackgroundTransparency = 1
homePage.Visible = false
homePage.Parent = content
pages["Trang chủ"] = homePage

-- Script
local scriptPage = Instance.new("ScrollingFrame")
scriptPage.Name = "Script"
scriptPage.Size = UDim2.fromScale(1, 1)
scriptPage.BackgroundTransparency = 1
scriptPage.BorderSizePixel = 0
scriptPage.ScrollBarThickness = 3
scriptPage.ScrollBarImageColor3 = C.Primary
scriptPage.CanvasSize = UDim2.new(0, 0, 0, 0)
scriptPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
scriptPage.Visible = false
scriptPage.Parent = content
local spLayout = Instance.new("UIListLayout")
spLayout.Padding = UDim.new(0, 9)
spLayout.SortOrder = Enum.SortOrder.LayoutOrder
spLayout.Parent = scriptPage
local spPad = Instance.new("UIPadding")
spPad.PaddingLeft = UDim.new(0, 6)
spPad.PaddingRight = UDim.new(0, 10)
spPad.PaddingTop = UDim.new(0, 6)
spPad.PaddingBottom = UDim.new(0, 12)
spPad.Parent = scriptPage
pages["Script"] = scriptPage

-- Cài đặt
local settingsPage = Instance.new("ScrollingFrame")
settingsPage.Name = "Cài đặt"
settingsPage.Size = UDim2.fromScale(1, 1)
settingsPage.BackgroundTransparency = 1
settingsPage.BorderSizePixel = 0
settingsPage.ScrollBarThickness = 3
settingsPage.ScrollBarImageColor3 = C.Primary
settingsPage.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsPage.Visible = false
settingsPage.Parent = content
local stLayout = Instance.new("UIListLayout")
stLayout.Padding = UDim.new(0, 10)
stLayout.SortOrder = Enum.SortOrder.LayoutOrder
stLayout.Parent = settingsPage
local stPad = Instance.new("UIPadding")
stPad.PaddingLeft = UDim.new(0, 6)
stPad.PaddingRight = UDim.new(0, 14)
stPad.PaddingTop = UDim.new(0, 6)
stPad.PaddingBottom = UDim.new(0, 18)
stPad.Parent = settingsPage
pages["Cài đặt"] = settingsPage

-- ============ SIDEBAR NAV ============
local function setNavActive(ref, active)
    tween(ref.btn, 0.15, {
        BackgroundColor3 = active and C.AccentBg or C.Panel,
        BackgroundTransparency = active and 0.05 or 1,
    })
    tween(ref.stroke, 0.15, {
        Color = active and C.Primary or C.Border,
        Transparency = active and 0.15 or 1,
    })
    tween(ref.label, 0.15, { TextColor3 = active and Color3.new(1,1,1) or C.SubText })
    recolorIcon(ref.icon, active and Color3.new(1,1,1) or C.SubText)
end

for i, name in ipairs(pageNames) do
    local yPos = (name == "Cài đặt") and 290 or (12 + (i - 1) * 46)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 38)
    b.Position = UDim2.fromOffset(8, yPos)
    b.BackgroundColor3 = C.Panel
    b.BackgroundTransparency = 1
    b.Text = ""
    b.AutoButtonColor = false
    b.ZIndex = 3
    b.Parent = sidebar
    corner(b, 8)
    local st = outline(b, C.Border, 1)

    local icon = makeIcon(b, pageIcons[name], C.SubText, 16)
    icon.Position = UDim2.new(0, 20, 0.5, 0)

    local lbl = label(b, name, UDim2.new(1, -42, 1, 0), UDim2.fromOffset(36, 0), 12, C.SubText, Enum.Font.GothamMedium)
    lbl.TextYAlignment = Enum.TextYAlignment.Center

    navRefs[name] = { btn = b, icon = icon, label = lbl, stroke = st }

    b.MouseButton1Click:Connect(function()
        closePopup()
        currentPage = name
        for n, ref in pairs(navRefs) do setNavActive(ref, n == name) end
        for n, p in pairs(pages) do p.Visible = n == name end
    end)
end

-- Thẻ VIP dưới cùng sidebar (avatar ảnh thuần bo tròn, không viền)
vipCard = Instance.new("Frame")
vipCard.Size = UDim2.new(1, -16, 0, 54)
vipCard.Position = UDim2.new(0, 8, 1, -62)
vipCard.BackgroundColor3 = C.Card
vipCard.BackgroundTransparency = 0.15
vipCard.BorderSizePixel = 0
vipCard.Parent = sidebar
corner(vipCard, 10)
outline(vipCard, C.Border, 0.5)
table.insert(Bindings.cards, vipCard)

local vipAva = Instance.new("ImageLabel")
vipAva.BackgroundTransparency = 1
vipAva.Image = LOGO_ID
vipAva.ScaleType = Enum.ScaleType.Crop
vipAva.Size = UDim2.fromOffset(36, 36)
vipAva.Position = UDim2.fromOffset(9, 9)
vipAva.Parent = vipCard
corner(vipAva, 18)

label(vipCard, "NamHub", UDim2.fromOffset(90, 16), UDim2.fromOffset(52, 9), 12, C.Text, Enum.Font.GothamBold)
label(vipCard, "VIP", UDim2.fromOffset(60, 14), UDim2.fromOffset(52, 27), 10, C.Primary, Enum.Font.GothamBold, "primaryTexts")

-- ============ TRANG CHỦ: CHỈ ẢNH THUẦN BO GÓC (CẮT BỎ CHỮ TRÊN ẢNH) ============
local homeImageHolder = Instance.new("Frame")
homeImageHolder.Name = "HomeImageHolder"
homeImageHolder.AnchorPoint = Vector2.new(0.5, 0.5)
homeImageHolder.Position = UDim2.fromScale(0.5, 0.5)
homeImageHolder.Size = UDim2.fromOffset(440, 340)
homeImageHolder.BackgroundTransparency = 1
homeImageHolder.ClipsDescendants = true
homeImageHolder.Parent = homePage
corner(homeImageHolder, 20) -- Bo góc ảnh

local homeImage = Instance.new("ImageLabel")
homeImage.Name = "HomeImage"
homeImage.BackgroundTransparency = 1
homeImage.Image = LOGO_ID
homeImage.ScaleType = Enum.ScaleType.Crop
-- Phóng rộng ảnh gốc 2.05 lần và neo lệch trái để cắt bỏ phần chữ NAMHUB bên phải,
-- chỉ giữ lại phần nhân vật/hình ảnh bên trái, không có chữ nào đè lên.
homeImage.Size = UDim2.fromScale(2.05, 1)
homeImage.Position = UDim2.fromScale(0, 0)
homeImage.Parent = homeImageHolder

-- ============ FOOTER DISCORD / YOUTUBE ============
footer = Instance.new("Frame")
footer.Size = UDim2.fromOffset(190, 36)
footer.Position = UDim2.new(1, -202, 1, -46)
footer.BackgroundColor3 = C.Card
footer.BackgroundTransparency = 0.2
footer.BorderSizePixel = 0
footer.ZIndex = 3
footer.Parent = main
corner(footer, 9)
outline(footer, C.Border, 0.5)
table.insert(Bindings.cards, footer)

local discIcon = Instance.new("Frame")
discIcon.Size = UDim2.fromOffset(16, 16)
discIcon.Position = UDim2.fromOffset(10, 10)
discIcon.BackgroundTransparency = 1
discIcon.Parent = footer
makeIcon(discIcon, "discord", C.Primary, 14)

label(footer, "Tham gia Discord", UDim2.fromOffset(110, 16), UDim2.fromOffset(30, 10), 10, C.Text, Enum.Font.GothamMedium)

local sep = Instance.new("Frame")
sep.Size = UDim2.fromOffset(1, 16)
sep.Position = UDim2.new(1, -36, 0, 10)
sep.BackgroundColor3 = C.Border
sep.BorderSizePixel = 0
sep.Parent = footer

local ytIcon = Instance.new("Frame")
ytIcon.Size = UDim2.fromOffset(16, 16)
ytIcon.Position = UDim2.new(1, -26, 0, 10)
ytIcon.BackgroundTransparency = 1
ytIcon.Parent = footer
makeIcon(ytIcon, "youtube", C.Danger, 14)

-- ============ CARD & TOGGLE HELPERS ============
local function makeCard(parent, titleText, descText, order, height)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, height or 74)
    f.BackgroundColor3 = C.Card
    f.BackgroundTransparency = 0.1
    f.BorderSizePixel = 0
    f.LayoutOrder = order or 1
    f.Parent = parent
    corner(f, 10)
    outline(f, C.Border, 0.45)
    table.insert(Bindings.cards, f)
    table.insert(Bindings.settingsCards, f)

    -- Vùng chữ cố định, chừa 200px bên phải cho control để không bao giờ đè nhau
    local titleLbl = label(f, titleText, UDim2.new(1, -200, 0, 20), UDim2.fromOffset(14, 12), 13, C.Text, Enum.Font.GothamBold)
    local descLbl = label(f, descText, UDim2.new(1, -200, 0, 32), UDim2.fromOffset(14, 34), 10, C.SubText, Enum.Font.Gotham, "subTexts")
    descLbl.TextWrapped = true
    descLbl.TextYAlignment = Enum.TextYAlignment.Top

    return f, titleLbl, descLbl
end

local function attachIcon(card, kind)
    local ib = Instance.new("Frame")
    ib.Size = UDim2.fromOffset(36, 36)
    ib.Position = UDim2.fromOffset(12, 19)
    ib.BackgroundColor3 = C.Panel
    ib.BackgroundTransparency = 0.2
    ib.BorderSizePixel = 0
    ib.Parent = card
    corner(ib, 9)
    outline(ib, C.Primary, 0.5)
    makeIcon(ib, kind, C.Primary, 18)
    for _, d in ipairs(card:GetChildren()) do
        if d:IsA("TextLabel") then
            d.Position = UDim2.fromOffset(58, d.Position.Y.Offset)
            d.Size = UDim2.new(1, -252, d.Size.Y.Scale, d.Size.Y.Offset)
        end
    end
end

local function makeToggle(parent, titleText, descText, default, order, callback)
    local f = makeCard(parent, titleText, descText, order, 74)
    local on = default
    local bg = Instance.new("Frame")
    bg.Size = UDim2.fromOffset(44, 24)
    bg.AnchorPoint = Vector2.new(1, 0.5)
    bg.Position = UDim2.new(1, -14, 0.5, 0)
    bg.BackgroundColor3 = on and C.Primary or C.Panel
    bg.BorderSizePixel = 0
    bg.Parent = f
    corner(bg, 12)
    outline(bg, C.Border, 0.4)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.Position = on and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = bg
    corner(knob, 9)

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.fromScale(1, 1)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = bg

    local function set(v)
        on = v
        tween(bg, 0.16, { BackgroundColor3 = on and C.Primary or C.Panel })
        tween(knob, 0.16, {
            Position = on and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3),
        })
        if callback then callback(on) end
    end

    hit.MouseButton1Click:Connect(function() set(not on) end)

    local ref = { Set = set, Get = function() return on end, Bg = bg, Knob = knob }
    table.insert(Bindings.toggles, ref)
    return ref
end

-- ============ POPUP MENU ============
local function openPopup(anchorObj, width, height, builder)
    closePopup()
    local pop = Instance.new("Frame")
    pop.Size = UDim2.fromOffset(width, height)
    pop.BackgroundColor3 = C.Panel
    pop.BorderSizePixel = 0
    pop.ZIndex = 201
    pop.Parent = popupLayer
    corner(pop, 10)
    outline(pop, C.Primary, 0.2, 1.5)
    table.insert(Bindings.panels, pop)

    local mainAbs = main.AbsolutePosition
    local ancAbs = anchorObj.AbsolutePosition
    local ancSize = anchorObj.AbsoluteSize

    local relX = (ancAbs.X - mainAbs.X) / scale.Scale
    local relY = (ancAbs.Y - mainAbs.Y) / scale.Scale + (ancSize.Y / scale.Scale) + 6

    local x = relX + (ancSize.X / scale.Scale) - width
    x = math.clamp(x, 10, BASE_W - width - 10)
    if relY + height > BASE_H - 10 then
        relY = relY - (ancSize.Y / scale.Scale) - height - 12
    end

    pop.Position = UDim2.fromOffset(x, relY)
    builder(pop)
    activePopup = pop
    return pop
end

main.InputBegan:Connect(function(input)
    if activePopup and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        local pos = input.Position
        local pAbs = activePopup.AbsolutePosition
        local pSize = activePopup.AbsoluteSize
        if not (pos.X >= pAbs.X and pos.X <= pAbs.X + pSize.X and pos.Y >= pAbs.Y and pos.Y <= pAbs.Y + pSize.Y) then
            closePopup()
        end
    end
end)

-- ============ CÁC HÀM ÁP DỤNG ============
applyBackground = function()
    local preset = BackgroundPresets[Settings.Background] or BackgroundPresets.Midnight
    mainGrad.Color = ColorSequence.new(preset[1], preset[2])
end

applyWindowProps = function()
    mainCorner.CornerRadius = UDim.new(0, Settings.CornerSize)
    main.BackgroundTransparency = 1 - Settings.Opacity
    mainStroke.Color = C.Primary
    mainStroke.Transparency = Settings.Glow and 0.2 or 0.85
    mainStroke.Thickness = Settings.Glow and 2 or 1
    bgRingsFrame.Visible = Settings.BackgroundRings
    for _, ring in ipairs(bgRingsFrame:GetChildren()) do
        if ring:IsA("Frame") then
            local st = ring:FindFirstChildWhichIsA("UIStroke")
            if st then
                st.Color = C.Primary
                st.Transparency = 0.94
            end
        end
    end
    vipCard.Visible = Settings.ShowVip
    footer.Visible = Settings.ShowFooter
end

applyAllColors = function()
    main.BackgroundColor3 = C.Bg
    applyBackground()
    applyWindowProps()

    for _, p in ipairs(Bindings.panels) do
        p.BackgroundColor3 = C.Panel
    end
    for _, c in ipairs(Bindings.cards) do
        c.BackgroundColor3 = C.Card
    end
    for _, item in ipairs(Bindings.accentBtns) do
        item.btn.BackgroundColor3 = C.AccentBg
        item.stroke.Color = C.Primary
    end
    for _, lbl in ipairs(Bindings.primaryTexts) do
        lbl.TextColor3 = C.Primary
    end
    for _, lbl in ipairs(Bindings.subTexts) do
        lbl.TextColor3 = C.SubText
    end
    for _, t in ipairs(Bindings.toggles) do
        t.Bg.BackgroundColor3 = t.Get() and C.Primary or C.Panel
    end

    brandGrad.Color = ColorSequence.new(Color3.new(1,1,1), C.Primary)
    islandPulse.BackgroundColor3 = C.Primary

    for n, ref in pairs(navRefs) do
        setNavActive(ref, n == currentPage)
    end
end

applyTheme = function(themeName)
    local th = Themes[themeName]
    if not th then return end
    for k, v in pairs(th) do C[k] = v end
    Settings.Theme = themeName
    Settings.PrimaryAccent = C.Primary
    Settings.SecondaryAccent = C.Secondary
    applyAllColors()
end

-- ============ TRANG SCRIPT ============
local scriptData = {
    {name = "Blox Fruits", desc = "Auto Farm, Sea Beast, Raid"},
    {name = "Universal Script", desc = "Tổng hợp script phổ biến"},
    {name = "Blade Ball", desc = "Auto Parry, Auto Dodge"},
    {name = "Fisch", desc = "Auto Fishing, Auto Sell"},
    {name = "Arsenal", desc = "Aimbot, ESP, No Recoil"},
    {name = "Pet Simulator 99", desc = "Auto Hatch, Auto Farm"},
}

local scriptCards = {}
for i, data in ipairs(scriptData) do
    local f = makeCard(scriptPage, data.name, data.desc, i, 72)
    local runBtn = button(f, "Chạy ▶", UDim2.fromOffset(86, 30), UDim2.new(1, -100, 0.5, -15), true)
    runBtn.AnchorPoint = Vector2.new(1, 0.5)
    runBtn.Position = UDim2.new(1, -14, 0.5, 0)
    runBtn.TextColor3 = Color3.new(1,1,1)
    runBtn.Font = Enum.Font.GothamBold
    runBtn.MouseButton1Click:Connect(function()
        runBtn.Text = "Đã chạy!"
        task.delay(1.2, function()
            if runBtn.Parent then runBtn.Text = "Chạy ▶" end
        end)
        print("[NamHub] Run:", data.name)
    end)
    table.insert(scriptCards, { card = f, name = data.name })
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(searchBox.Text)
    for _, item in ipairs(scriptCards) do
        local match = (q == "") or (string.find(string.lower(item.name), q, 1, true) ~= nil)
        item.card.Visible = match
    end
end)

-- ============ TRANG CÀI ĐẶT (NHIỀU TÙY CHỌN, CHỐNG ĐÈ) ============
local setTitle = label(settingsPage, "Cài đặt giao diện & Màu sắc", UDim2.new(1, 0, 0, 26), UDim2.fromOffset(4, 0), 15, C.Text, Enum.Font.GothamBold)
setTitle.LayoutOrder = 1

-- 1. Theme
local themeCard = makeCard(settingsPage, "Bảng màu (Theme)", "Chọn bộ màu tổng thể cho giao diện.", 2, 74)
attachIcon(themeCard, "palette")
local themeBtn = button(themeCard, "NamHub  ▾", UDim2.fromOffset(116, 32), UDim2.new(1, -14, 0.5, 0))
themeBtn.AnchorPoint = Vector2.new(1, 0.5)

themeBtn.MouseButton1Click:Connect(function()
    if activePopup and activePopup.Name == "ThemePop" then closePopup(); return end
    openPopup(themeBtn, 136, 180, function(pop)
        pop.Name = "ThemePop"
        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 4)
        list.Parent = pop
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 6)
        pad.PaddingLeft = UDim.new(0, 6)
        pad.PaddingRight = UDim.new(0, 6)
        pad.Parent = pop
        for name in pairs(Themes) do
            local b = button(pop, name, UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 0))
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.MouseButton1Click:Connect(function()
                applyTheme(name)
                themeBtn.Text = name .. "  ▾"
                if primarySwatch then primarySwatch.BackgroundColor3 = C.Primary end
                if secondarySwatch then secondarySwatch.BackgroundColor3 = C.Secondary end
                closePopup()
            end)
        end
    end)
end)

-- 2. Primary Accent
local primaryCard = makeCard(settingsPage, "Màu nhấn chính (Primary)", "Đổi màu viền, nút, icon và điểm nhấn.", 3, 74)
attachIcon(primaryCard, "droplet")
primarySwatch = Instance.new("TextButton")
primarySwatch.Size = UDim2.fromOffset(32, 32)
primarySwatch.AnchorPoint = Vector2.new(1, 0.5)
primarySwatch.Position = UDim2.new(1, -14, 0.5, 0)
primarySwatch.BackgroundColor3 = C.Primary
primarySwatch.Text = ""
primarySwatch.AutoButtonColor = false
primarySwatch.Parent = primaryCard
corner(primarySwatch, 8)
outline(primarySwatch, Color3.new(1, 1, 1), 0.4)

local presets = {
    Color3.fromRGB(138, 92, 255),
    Color3.fromRGB(56, 190, 255),
    Color3.fromRGB(90, 255, 200),
    Color3.fromRGB(255, 130, 160),
    Color3.fromRGB(255, 190, 90),
    Color3.fromRGB(120, 255, 130),
    Color3.fromRGB(255, 90, 90),
    Color3.fromRGB(235, 235, 235),
}

primarySwatch.MouseButton1Click:Connect(function()
    if activePopup and activePopup.Name == "PrimaryPop" then closePopup(); return end
    openPopup(primarySwatch, 190, 68, function(pop)
        pop.Name = "PrimaryPop"
        local grid = Instance.new("UIGridLayout")
        grid.CellSize = UDim2.fromOffset(28, 24)
        grid.CellPadding = UDim2.fromOffset(6, 6)
        grid.Parent = pop
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 7)
        pad.PaddingLeft = UDim.new(0, 7)
        pad.Parent = pop
        for _, col in ipairs(presets) do
            local sw = Instance.new("TextButton")
            sw.BackgroundColor3 = col
            sw.Text = ""
            sw.AutoButtonColor = false
            sw.Parent = pop
            corner(sw, 5)
            sw.MouseButton1Click:Connect(function()
                C.Primary = col
                C.AccentBg = Color3.new(
                    math.clamp(col.R * 0.72, 0, 1),
                    math.clamp(col.G * 0.72, 0, 1),
                    math.clamp(col.B * 0.85, 0, 1)
                )
                primarySwatch.BackgroundColor3 = col
                closePopup()
                applyAllColors()
            end)
        end
    end)
end)

-- 3. Secondary Accent
local secondaryCard = makeCard(settingsPage, "Màu nhấn phụ (Secondary)", "Màu gradient đồng hành cùng màu chính.", 4, 74)
attachIcon(secondaryCard, "sparkle")
secondarySwatch = Instance.new("TextButton")
secondarySwatch.Size = UDim2.fromOffset(32, 32)
secondarySwatch.AnchorPoint = Vector2.new(1, 0.5)
secondarySwatch.Position = UDim2.new(1, -14, 0.5, 0)
secondarySwatch.BackgroundColor3 = C.Secondary
secondarySwatch.Text = ""
secondarySwatch.AutoButtonColor = false
secondarySwatch.Parent = secondaryCard
corner(secondarySwatch, 8)
outline(secondarySwatch, Color3.new(1, 1, 1), 0.4)

secondarySwatch.MouseButton1Click:Connect(function()
    if activePopup and activePopup.Name == "SecondaryPop" then closePopup(); return end
    openPopup(secondarySwatch, 190, 68, function(pop)
        pop.Name = "SecondaryPop"
        local grid = Instance.new("UIGridLayout")
        grid.CellSize = UDim2.fromOffset(28, 24)
        grid.CellPadding = UDim2.fromOffset(6, 6)
        grid.Parent = pop
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 7)
        pad.PaddingLeft = UDim.new(0, 7)
        pad.Parent = pop
        for _, col in ipairs(presets) do
            local sw = Instance.new("TextButton")
            sw.BackgroundColor3 = col
            sw.Text = ""
            sw.AutoButtonColor = false
            sw.Parent = pop
            corner(sw, 5)
            sw.MouseButton1Click:Connect(function()
                C.Secondary = col
                secondarySwatch.BackgroundColor3 = col
                closePopup()
                applyAllColors()
            end)
        end
    end)
end)

-- 4. Background Preset
local bgCard = makeCard(settingsPage, "Phong cách nền (Background)", "Đổi tông màu nền của cửa sổ.", 5, 74)
attachIcon(bgCard, "layer")
bgBtn = button(bgCard, "Midnight  ▾", UDim2.fromOffset(116, 32), UDim2.new(1, -14, 0.5, 0))
bgBtn.AnchorPoint = Vector2.new(1, 0.5)

bgBtn.MouseButton1Click:Connect(function()
    if activePopup and activePopup.Name == "BgPop" then closePopup(); return end
    openPopup(bgBtn, 136, 150, function(pop)
        pop.Name = "BgPop"
        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 4)
        list.Parent = pop
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 6)
        pad.PaddingLeft = UDim.new(0, 6)
        pad.PaddingRight = UDim.new(0, 6)
        pad.Parent = pop
        for name in pairs(BackgroundPresets) do
            local b = button(pop, name, UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 0))
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.MouseButton1Click:Connect(function()
                Settings.Background = name
                bgBtn.Text = name .. "  ▾"
                applyBackground()
                closePopup()
            end)
        end
    end)
end)

-- 5. Window Opacity
local opacCard = makeCard(settingsPage, "Độ trong suốt cửa sổ", "Điều chỉnh độ mờ của nền chính.", 6, 74)
attachIcon(opacCard, "droplet")
opacityBtn = button(opacCard, "100%  ▾", UDim2.fromOffset(116, 32), UDim2.new(1, -14, 0.5, 0))
opacityBtn.AnchorPoint = Vector2.new(1, 0.5)

local opacityOptions = {"100%", "95%", "90%", "85%"}
local opacityValues = {1, 0.95, 0.9, 0.85}

opacityBtn.MouseButton1Click:Connect(function()
    if activePopup and activePopup.Name == "OpacPop" then closePopup(); return end
    openPopup(opacityBtn, 120, 130, function(pop)
        pop.Name = "OpacPop"
        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 4)
        list.Parent = pop
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 6)
        pad.PaddingLeft = UDim.new(0, 6)
        pad.PaddingRight = UDim.new(0, 6)
        pad.Parent = pop
        for i, txt in ipairs(opacityOptions) do
            local b = button(pop, txt, UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 0))
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.MouseButton1Click:Connect(function()
                Settings.Opacity = opacityValues[i]
                opacityBtn.Text = txt .. "  ▾"
                applyWindowProps()
                closePopup()
            end)
        end
    end)
end)

-- 6. Corner Radius
local cornerCard = makeCard(settingsPage, "Độ bo góc cửa sổ", "Chọn độ cong viền ngoài của giao diện.", 7, 74)
attachIcon(cornerCard, "square")
cornerBtn = button(cornerCard, "Vừa (16px)  ▾", UDim2.fromOffset(116, 32), UDim2.new(1, -14, 0.5, 0))
cornerBtn.AnchorPoint = Vector2.new(1, 0.5)

local cornerOptions = {
    {"Nhỏ (8px)", 8},
    {"Vừa (16px)", 16},
    {"Lớn (24px)", 24},
}

cornerBtn.MouseButton1Click:Connect(function()
    if activePopup and activePopup.Name == "CornerPop" then closePopup(); return end
    openPopup(cornerBtn, 130, 105, function(pop)
        pop.Name = "CornerPop"
        local list = Instance.new("UIListLayout")
        list.Padding = UDim.new(0, 4)
        list.Parent = pop
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 6)
        pad.PaddingLeft = UDim.new(0, 6)
        pad.PaddingRight = UDim.new(0, 6)
        pad.Parent = pop
        for _, opt in ipairs(cornerOptions) do
            local b = button(pop, opt[1], UDim2.new(1, 0, 0, 24), UDim2.fromOffset(0, 0))
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.MouseButton1Click:Connect(function()
                Settings.CornerSize = opt[2]
                cornerBtn.Text = opt[1] .. "  ▾"
                applyWindowProps()
                closePopup()
            end)
        end
    end)
end)

-- 7. Toggles
makeToggle(settingsPage, "Dual-Tone Gradients", "Bật/tắt gradient pha màu Primary & Secondary.", true, 8, function(v)
    Settings.DualTone = v
    applyAllColors()
end)

makeToggle(settingsPage, "Neon Glow Border", "Bật/tắt viền phát sáng quanh cửa sổ.", true, 9, function(v)
    Settings.Glow = v
    applyWindowProps()
end)

makeToggle(settingsPage, "UI Animations", "Bật/tắt chuyển động mượt.", true, 10, function(v)
    Settings.Animations = v
end)

makeToggle(settingsPage, "Background Rings", "Hiển thị họa tiết vòng tròn nền.", true, 11, function(v)
    Settings.BackgroundRings = v
    applyWindowProps()
end)

makeToggle(settingsPage, "Compact Mode", "Thu nhỏ khoảng cách giữa các thẻ.", false, 12, function(v)
    Settings.CompactMode = v
    stLayout.Padding = UDim.new(0, v and 6 or 10)
end)

makeToggle(settingsPage, "Hiện thẻ VIP (Sidebar)", "Ẩn hoặc hiện thẻ tài khoản VIP dưới sidebar.", true, 13, function(v)
    Settings.ShowVip = v
    applyWindowProps()
end)

makeToggle(settingsPage, "Hiện Footer Discord / YouTube", "Ẩn hoặc hiện thanh liên kết góc dưới phải.", true, 14, function(v)
    Settings.ShowFooter = v
    applyWindowProps()
end)

-- 15. Reset
local resetCard = makeCard(settingsPage, "Khôi phục mặc định", "Đưa toàn bộ màu sắc và cài đặt về ban đầu.", 15, 74)
attachIcon(resetCard, "settings")
local resetBtn = button(resetCard, "Reset", UDim2.fromOffset(86, 32), UDim2.new(1, -14, 0.5, 0), true)
resetBtn.AnchorPoint = Vector2.new(1, 0.5)
resetBtn.TextColor3 = Color3.new(1,1,1)
resetBtn.Font = Enum.Font.GothamBold
resetBtn.MouseButton1Click:Connect(function()
    Settings.Background = "Midnight"
    Settings.Opacity = 1
    Settings.CornerSize = 16
    Settings.DualTone = true
    Settings.Glow = true
    Settings.Animations = true
    Settings.BackgroundRings = true
    Settings.CompactMode = false
    Settings.ShowVip = true
    Settings.ShowFooter = true

    themeBtn.Text = "NamHub  ▾"
    bgBtn.Text = "Midnight  ▾"
    opacityBtn.Text = "100%  ▾"
    cornerBtn.Text = "Vừa (16px)  ▾"
    stLayout.Padding = UDim.new(0, 10)

    for _, t in ipairs(Bindings.toggles) do
        if t.Set then t.Set(true) end
    end

    applyTheme("NamHub")
    primarySwatch.BackgroundColor3 = C.Primary
    secondarySwatch.BackgroundColor3 = C.Secondary
end)

-- ============ KHỞI TẠO ============
currentPage = "Trang chủ"
for n, ref in pairs(navRefs) do
    setNavActive(ref, n == "Trang chủ")
end
for n, p in pairs(pages) do
    p.Visible = (n == "Trang chủ")
end

applyAllColors()

print("[NamHub] v6.1 loaded — ảnh bo góc không chữ + 15 tùy chọn Cài đặt.")