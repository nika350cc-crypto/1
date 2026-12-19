--[[
    NAMHUB v3.0 - VISUAL ONLY
    Roblox LocalScript / Executor GUI mockup
    No script execution, clipboard, game automation, or data saving.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("NAMHUB_VISUAL")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(8, 9, 22),
    panel = Color3.fromRGB(17, 18, 39),
    panel2 = Color3.fromRGB(24, 23, 53),
    purple = Color3.fromRGB(139, 65, 255),
    violet = Color3.fromRGB(190, 91, 255),
    blue = Color3.fromRGB(58, 132, 255),
    white = Color3.fromRGB(246, 243, 255),
    muted = Color3.fromRGB(164, 161, 190),
    line = Color3.fromRGB(76, 61, 133),
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(obj, px)
    make("UICorner", {CornerRadius = UDim.new(0, px or 12)}, obj)
end

local function outline(obj, color, thickness, transparency)
    make("UIStroke", {
        Color = color or C.line,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
    }, obj)
end

local function gradient(obj, a, b, rotation)
    make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, a),
            ColorSequenceKeypoint.new(1, b),
        }),
        Rotation = rotation or 0,
    }, obj)
end

local function label(parent, text, size, pos, font, color, textSize, align)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        Size = size,
        Position = pos,
        Font = font or Enum.Font.Gotham,
        TextColor3 = color or C.white,
        TextSize = textSize or 14,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true,
    }, parent)
end

local gui = make("ScreenGui", {
    Name = "NAMHUB_VISUAL",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

-- Soft background glow
local glow = make("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
}, gui)
gradient(glow, Color3.fromRGB(12, 9, 34), Color3.fromRGB(5, 12, 30), 35)

local glowTop = make("Frame", {
    Size = UDim2.new(0.7, 0, 0, 3),
    Position = UDim2.new(0.15, 0, 0.08, 0),
    BackgroundColor3 = C.violet,
    BorderSizePixel = 0,
}, glow)
gradient(glowTop, C.purple, C.blue, 0)

-- Main window
local main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.51),
    Size = UDim2.new(0.92, 0, 0.82, 0),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
round(main, 20)
outline(main, C.purple, 1.7, 0.08)
gradient(main, Color3.fromRGB(15, 13, 37), Color3.fromRGB(7, 13, 29), 25)

local sizeLimit = make("UISizeConstraint", {
    MinSize = Vector2.new(320, 390),
    MaxSize = Vector2.new(1100, 760),
}, main)

-- Header
local header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 76),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
gradient(header, Color3.fromRGB(27, 19, 62), Color3.fromRGB(12, 22, 49), 0)

local logo = make("Frame", {
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.fromOffset(17, 14),
    BackgroundColor3 = C.purple,
    BorderSizePixel = 0,
}, header)
round(logo, 14)
gradient(logo, C.violet, C.blue, 45)
label(logo, "N", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
    Enum.Font.GothamBlack, C.white, 31, Enum.TextXAlignment.Center)

label(header, "NAMHUB", UDim2.new(0, 190, 0, 31), UDim2.fromOffset(76, 12),
    Enum.Font.GothamBlack, C.white, 24)
label(header, "SCRIPT HUB  •  VISUAL EDITION", UDim2.new(0, 230, 0, 20),
    UDim2.fromOffset(78, 43), Enum.Font.GothamMedium, C.muted, 10)

local search = make("Frame", {
    Size = UDim2.new(0.37, 0, 0, 40),
    Position = UDim2.new(0.47, 0, 0, 18),
    BackgroundColor3 = Color3.fromRGB(10, 13, 32),
    BorderSizePixel = 0,
}, header)
round(search, 12)
outline(search, C.line, 1, 0.2)
label(search, "⌕", UDim2.fromOffset(28, 38), UDim2.fromOffset(10, 0),
    Enum.Font.GothamBold, C.violet, 25, Enum.TextXAlignment.Center)
label(search, "Tìm kiếm game hoặc script...", UDim2.new(1, -48, 1, 0),
    UDim2.fromOffset(42, 0), Enum.Font.Gotham, C.muted, 12)

local moon = make("Frame", {
    Size = UDim2.fromOffset(38, 38),
    Position = UDim2.new(1, -91, 0, 19),
    BackgroundColor3 = C.panel2,
    BorderSizePixel = 0,
}, header)
round(moon, 11)
label(moon, "☾", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
    Enum.Font.GothamBold, C.white, 21, Enum.TextXAlignment.Center)

local close = make("Frame", {
    Size = UDim2.fromOffset(38, 38),
    Position = UDim2.new(1, -45, 0, 19),
    BackgroundColor3 = Color3.fromRGB(53, 28, 82),
    BorderSizePixel = 0,
}, header)
round(close, 11)
label(close, "×", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
    Enum.Font.GothamBold, C.white, 24, Enum.TextXAlignment.Center)

-- Sidebar
local side = make("Frame", {
    Size = UDim2.new(0, 158, 1, -88),
    Position = UDim2.fromOffset(10, 82),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, main)
round(side, 15)
outline(side, C.line, 1, 0.45)

label(side, "MENU", UDim2.new(1, -24, 0, 24), UDim2.fromOffset(14, 13),
    Enum.Font.GothamBold, C.muted, 10)

local function navItem(text, y, selected)
    local item = make("Frame", {
        Size = UDim2.new(1, -16, 0, 43),
        Position = UDim2.fromOffset(8, y),
        BackgroundColor3 = selected and Color3.fromRGB(69, 35, 139) or C.panel,
        BorderSizePixel = 0,
    }, side)
    round(item, 11)
    if selected then
        gradient(item, C.purple, Color3.fromRGB(74, 73, 235), 0)
        outline(item, C.violet, 1, 0.15)
    end
    label(item, text, UDim2.new(1, -18, 1, 0), UDim2.fromOffset(14, 0),
        Enum.Font.GothamBold, selected and C.white or C.muted, 13)
end

navItem("⌂    Trang chủ", 45, false)
navItem("</>   Script", 96, true)
navItem("⚙    Công cụ", 147, false)

local profile = make("Frame", {
    Size = UDim2.new(1, -16, 0, 66),
    Position = UDim2.new(0, 8, 1, -76),
    BackgroundColor3 = Color3.fromRGB(25, 22, 55),
    BorderSizePixel = 0,
}, side)
round(profile, 12)
outline(profile, C.line, 1, 0.35)
local avatar = make("Frame", {
    Size = UDim2.fromOffset(38, 38),
    Position = UDim2.fromOffset(9, 14),
    BackgroundColor3 = C.purple,
    BorderSizePixel = 0,
}, profile)
round(avatar, 19)
label(avatar, "N", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
    Enum.Font.GothamBlack, C.white, 20, Enum.TextXAlignment.Center)
label(profile, "NamHub  ♛", UDim2.new(1, -58, 0, 24), UDim2.fromOffset(54, 10),
    Enum.Font.GothamBold, C.white, 12)
label(profile, "VISITOR", UDim2.new(1, -58, 0, 18), UDim2.fromOffset(54, 34),
    Enum.Font.Gotham, C.violet, 9)

-- Content region
local content = make("Frame", {
    Size = UDim2.new(1, -181, 1, -94),
    Position = UDim2.fromOffset(174, 84),
    BackgroundTransparency = 1,
}, main)

-- Hero banner
local hero = make("Frame", {
    Size = UDim2.new(1, 0, 0, 112),
    BackgroundColor3 = Color3.fromRGB(37, 19, 86),
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, content)
round(hero, 15)
outline(hero, C.purple, 1, 0.15)
gradient(hero, Color3.fromRGB(70, 29, 142), Color3.fromRGB(17, 48, 105), 0)

-- Decorative light slashes
for i = 1, 5 do
    local slash = make("Frame", {
        Size = UDim2.fromOffset(3, 150),
        Position = UDim2.new(0.68 + i * 0.055, 0, -0.15, 0),
        Rotation = 28,
        BackgroundColor3 = C.violet,
        BackgroundTransparency = 0.78,
        BorderSizePixel = 0,
    }, hero)
end

label(hero, "NAMHUB SCRIPT HUB", UDim2.new(0.7, 0, 0, 35),
    UDim2.fromOffset(22, 18), Enum.Font.GothamBlack, C.white, 24)
label(hero, "Khám phá thư viện game trong một giao diện duy nhất",
    UDim2.new(0.76, 0, 0, 25), UDim2.fromOffset(24, 57),
    Enum.Font.Gotham, Color3.fromRGB(224, 214, 255), 12)
local heroTag = make("Frame", {
    Size = UDim2.fromOffset(112, 27),
    Position = UDim2.new(1, -132, 1, -40),
    BackgroundColor3 = Color3.fromRGB(12, 13, 38),
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
}, hero)
round(heroTag, 9)
label(heroTag, "✦  V2.0  ✦", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
    Enum.Font.GothamBold, C.white, 11, Enum.TextXAlignment.Center)

-- Section title and category chips
label(content, "✦  SCRIPT NỔI BẬT", UDim2.new(0.6, 0, 0, 31),
    UDim2.fromOffset(2, 122), Enum.Font.GothamBold, C.white, 16)

local chipRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 31),
    Position = UDim2.fromOffset(0, 155),
    BackgroundTransparency = 1,
}, content)

local chipNames = {"Tất cả", "Blox Fruits", "Blade Ball", "Fisch"}
local chipX = 0
for i, name in ipairs(chipNames) do
    local widths = {70, 105, 95, 65}
    local chip = make("Frame", {
        Size = UDim2.fromOffset(widths[i], 28),
        Position = UDim2.fromOffset(chipX, 0),
        BackgroundColor3 = i == 1 and C.purple or C.panel2,
        BorderSizePixel = 0,
    }, chipRow)
    round(chip, 9)
    if i == 1 then gradient(chip, C.purple, C.blue, 0) end
    label(chip, name, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
        Enum.Font.GothamBold, C.white, 10, Enum.TextXAlignment.Center)
    chipX = chipX + widths[i] + 7
end

-- Game cards with illustrative placeholder art (not real game artwork)
local games = {
    {name="Blox Fruits", desc="Adventure  •  Fighting", icon="🍎", a=Color3.fromRGB(170,48,45), b=Color3.fromRGB(74,22,110), tag="HOT"},
    {name="Blade Ball", desc="Action  •  Competitive", icon="⚔️", a=Color3.fromRGB(27,117,204), b=Color3.fromRGB(30,39,105), tag="POPULAR"},
    {name="Fisch", desc="Fishing  •  Exploration", icon="🎣", a=Color3.fromRGB(19,143,166), b=Color3.fromRGB(22,54,118), tag="NEW"},
    {name="Pet Simulator 99", desc="Pets  •  Collection", icon="🐾", a=Color3.fromRGB(40,153,124), b=Color3.fromRGB(31,75,146), tag="POPULAR"},
    {name="King Legacy", desc="Adventure  •  RPG", icon="👑", a=Color3.fromRGB(190,105,28), b=Color3.fromRGB(95,35,117), tag="HOT"},
    {name="Project Slayers", desc="Anime  •  RPG", icon="⚡", a=Color3.fromRGB(126,45,185), b=Color3.fromRGB(34,45,115), tag="FEATURED"},
}

local grid = make("Frame", {
    Size = UDim2.new(1, 0, 1, -198),
    Position = UDim2.fromOffset(0, 191),
    BackgroundTransparency = 1,
}, content)
local gridLayout = make("UIGridLayout", {
    CellPadding = UDim2.fromOffset(10, 10),
    CellSize = UDim2.new(0.5, -5, 0, 124),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)

for index, game in ipairs(games) do
    local card = make("Frame", {
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        LayoutOrder = index,
        ClipsDescendants = true,
    }, grid)
    round(card, 13)
    outline(card, C.line, 1, 0.22)

    local art = make("Frame", {
        Size = UDim2.new(0, 88, 1, -14),
        Position = UDim2.fromOffset(7, 7),
        BackgroundColor3 = game.a,
        BorderSizePixel = 0,
    }, card)
    round(art, 10)
    gradient(art, game.a, game.b, 45)
    label(art, game.icon, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
        Enum.Font.Gotham, C.white, 37, Enum.TextXAlignment.Center)

    local badge = make("Frame", {
        Size = UDim2.fromOffset(62, 19),
        Position = UDim2.new(1, -69, 0, 7),
        BackgroundColor3 = Color3.fromRGB(80, 38, 150),
        BorderSizePixel = 0,
    }, card)
    round(badge, 7)
    label(badge, game.tag, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
        Enum.Font.GothamBold, C.white, 8, Enum.TextXAlignment.Center)

    label(card, game.name, UDim2.new(1, -172, 0, 25),
        UDim2.fromOffset(103, 12), Enum.Font.GothamBold, C.white, 13)
    label(card, game.desc, UDim2.new(1, -112, 0, 19),
        UDim2.fromOffset(103, 38), Enum.Font.Gotham, C.muted, 9)

    local runBtn = make("Frame", {
        Size = UDim2.new(0.43, -5, 0, 27),
        Position = UDim2.new(0, 103, 1, -36),
        BackgroundColor3 = C.purple,
        BorderSizePixel = 0,
    }, card)
    round(runBtn, 8)
    gradient(runBtn, C.purple, Color3.fromRGB(91, 69, 240), 0)
    label(runBtn, "▶  Chạy", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
        Enum.Font.GothamBold, C.white, 10, Enum.TextXAlignment.Center)

    local copyBtn = make("Frame", {
        Size = UDim2.new(0.43, -5, 0, 27),
        Position = UDim2.new(0.55, 0, 1, -36),
        BackgroundColor3 = Color3.fromRGB(29, 25, 60),
        BorderSizePixel = 0,
    }, card)
    round(copyBtn, 8)
    outline(copyBtn, C.violet, 1, 0.15)
    label(copyBtn, "▢  Copy", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0),
        Enum.Font.GothamBold, C.white, 10, Enum.TextXAlignment.Center)
end

-- Footer note
label(content, "NAMHUB  •  VISUAL MOCKUP  •  BUTTONS ARE DECORATIVE",
    UDim2.new(1, 0, 0, 17), UDim2.new(0, 0, 1, -17),
    Enum.Font.Gotham, C.muted, 8, Enum.TextXAlignment.Center)

-- Decorative only: no button click handlers and no script actions.
