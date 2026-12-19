--====================================================
-- NAMHUB v2.1 | Executor UI
-- Mobile + PC | Neon purple / blue | Illustrative game thumbnails
-- Note: Script entries are placeholders until you add your own Lua code.
--====================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer

local C = {
    bg = Color3.fromRGB(9, 10, 24),
    panel = Color3.fromRGB(17, 19, 42),
    panel2 = Color3.fromRGB(25, 27, 57),
    purple = Color3.fromRGB(139, 65, 255),
    blue = Color3.fromRGB(58, 133, 255),
    text = Color3.fromRGB(245, 243, 255),
    muted = Color3.fromRGB(166, 166, 199),
    line = Color3.fromRGB(75, 63, 145),
    green = Color3.fromRGB(69, 220, 155),
}

-- Roblox GameIcon thumbnails (fallback artwork appears if an icon cannot load).
local Games = {
    {name="Blox Fruits", desc="Auto Farm • Raid • Sea Events", emoji="🍎", placeId=2753915549, code=""},
    {name="Blade Ball", desc="Auto Parry • Match utilities", emoji="⚔️", placeId=13772394625, code=""},
    {name="Fisch", desc="Fishing • Sell • Explore", emoji="🎣", placeId=16732694052, code=""},
    {name="Pet Simulator 99", desc="Pets • Eggs • Collection", emoji="🐾", placeId=8737899170, code=""},
    {name="King Legacy", desc="Farm • Raid • Adventure", emoji="👑", placeId=4520749081, code=""},
    {name="Project Slayers", desc="Quest • Explore • Combat", emoji="⚡", placeId=5956785391, code=""},
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(obj, px)
    make("UICorner", {CornerRadius=UDim.new(0, px or 12)}, obj)
end

local function outline(obj, color, thickness, transparency)
    make("UIStroke", {Color=color or C.line, Thickness=thickness or 1, Transparency=transparency or 0.15}, obj)
end

local function tween(obj, props, duration)
    TweenService:Create(obj, TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
end

local parentGui
pcall(function()
    if typeof(gethui) == "function" then parentGui = gethui() end
end)
parentGui = parentGui or player:WaitForChild("PlayerGui")

local old = parentGui:FindFirstChild("NAMHUB_V21")
if old then old:Destroy() end

local gui = make("ScreenGui", {
    Name="NAMHUB_V21", ResetOnSpawn=false, IgnoreGuiInset=true,
    ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
}, parentGui)

local scale = make("UIScale", {Scale=1}, gui)
local camera = workspace.CurrentCamera
local function resize()
    local vp = camera and camera.ViewportSize or Vector2.new(900,600)
    scale.Scale = math.clamp(math.min(vp.X/920, vp.Y/650), 0.58, 1)
end
resize()
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end

local main = make("Frame", {
    Name="Main", AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5),
    Size=UDim2.fromOffset(860,570), BackgroundColor3=C.bg, BorderSizePixel=0,
}, gui)
round(main, 18); outline(main, C.purple, 2, 0.05)
make("UIGradient", {Color=ColorSequence.new({ColorSequenceKeypoint.new(0,C.bg),ColorSequenceKeypoint.new(1,Color3.fromRGB(20,13,48))}), Rotation=35}, main)

-- Soft neon edge glow
local glow = make("Frame", {Size=UDim2.new(1,10,1,10), Position=UDim2.fromOffset(-5,-5), BackgroundTransparency=1, ZIndex=0}, main)
round(glow, 22); outline(glow, C.blue, 2, 0.45)
main.ZIndex = 1

-- Header
local header = make("Frame", {Size=UDim2.new(1,-20,0,66), Position=UDim2.fromOffset(10,10), BackgroundColor3=C.panel, BorderSizePixel=0}, main)
round(header, 14); outline(header, C.line, 1)
local logo = make("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(16,6), Size=UDim2.fromOffset(205,30), Font=Enum.Font.GothamBlack, Text="✦ NAMHUB", TextColor3=C.text, TextSize=25, TextXAlignment=Enum.TextXAlignment.Left}, header)
local subtitle = make("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(18,36), Size=UDim2.fromOffset(220,18), Font=Enum.Font.Gotham, Text="SCRIPT HUB  •  v2.1", TextColor3=C.muted, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left}, header)

local search = make("TextBox", {Position=UDim2.new(0,235,0,14), Size=UDim2.new(1,-365,0,38), BackgroundColor3=C.bg, ClearTextOnFocus=false, PlaceholderText="⌕   Tìm game hoặc script...", PlaceholderColor3=C.muted, Text="", TextColor3=C.text, Font=Enum.Font.Gotham, TextSize=13}, header)
round(search, 10); outline(search, C.line, 1)

local minimize = make("TextButton", {Position=UDim2.new(1,-105,0,13), Size=UDim2.fromOffset(38,38), BackgroundColor3=C.panel2, Text="—", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=20}, header)
round(minimize, 10); outline(minimize, C.line, 1)
local close = make("TextButton", {Position=UDim2.new(1,-57,0,13), Size=UDim2.fromOffset(38,38), BackgroundColor3=Color3.fromRGB(65,26,86), Text="×", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=23}, header)
round(close, 10); outline(close, C.purple, 1)

-- Sidebar
local sidebar = make("Frame", {Position=UDim2.fromOffset(10,86), Size=UDim2.fromOffset(160,474), BackgroundColor3=C.panel, BorderSizePixel=0}, main)
round(sidebar, 14); outline(sidebar, C.line, 1)
local navTitle = make("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(15,15), Size=UDim2.new(1,-30,0,20), Text="ĐIỀU HƯỚNG", TextColor3=C.muted, Font=Enum.Font.GothamBold, TextSize=10, TextXAlignment=Enum.TextXAlignment.Left}, sidebar)

local content = make("Frame", {Position=UDim2.fromOffset(182,86), Size=UDim2.new(1,-192,1,-96), BackgroundTransparency=1}, main)
local pages = {}
for _, name in ipairs({"Trang chủ","Script","Công cụ"}) do
    pages[name] = make("ScrollingFrame", {Name=name, Size=UDim2.fromScale(1,1), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3, ScrollBarImageColor3=C.purple, CanvasSize=UDim2.new()}, content)
end

local activePage = "Trang chủ"
local navButtons = {}
local function switchPage(name)
    activePage = name
    for pageName,page in pairs(pages) do page.Visible = pageName == name end
    for pageName,btn in pairs(navButtons) do
        tween(btn, {BackgroundColor3 = pageName == name and Color3.fromRGB(68,34,125) or C.panel2}, 0.16)
        local st = btn:FindFirstChildOfClass("UIStroke")
        if st then st.Color = pageName == name and C.purple or C.line end
    end
end

for i,name in ipairs({"Trang chủ","Script","Công cụ"}) do
    local icon = ({"⌂","</>","⚙"})[i]
    local btn = make("TextButton", {Position=UDim2.fromOffset(10,48+(i-1)*52), Size=UDim2.new(1,-20,0,42), BackgroundColor3=C.panel2, Text=icon.."   "..name, TextColor3=C.text, Font=Enum.Font.GothamSemibold, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left}, sidebar)
    round(btn, 10); outline(btn, C.line, 1); navButtons[name]=btn
    make("UIPadding", {PaddingLeft=UDim.new(0,12)}, btn)
    btn.MouseButton1Click:Connect(function() switchPage(name) end)
end

local profile = make("Frame", {Position=UDim2.new(0,10,1,-72), Size=UDim2.new(1,-20,0,58), BackgroundColor3=C.panel2, BorderSizePixel=0}, sidebar)
round(profile, 11); outline(profile, C.line, 1)
make("TextLabel", {BackgroundColor3=Color3.fromRGB(54,38,104), Position=UDim2.fromOffset(8,8), Size=UDim2.fromOffset(40,40), Text="👑", TextSize=22, Font=Enum.Font.GothamBold}, profile)
round(profile:FindFirstChildOfClass("TextLabel"), 20)
make("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(56,9), Size=UDim2.new(1,-60,0,19), Text=player.DisplayName, TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left}, profile)
make("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(56,29), Size=UDim2.new(1,-60,0,16), Text="NAMHUB MEMBER", TextColor3=C.purple, Font=Enum.Font.GothamBold, TextSize=9, TextXAlignment=Enum.TextXAlignment.Left}, profile)

local function text(parent, value, pos, size, font, color, textSize, align)
    return make("TextLabel", {BackgroundTransparency=1, Position=pos, Size=size, Text=value, TextColor3=color or C.text, Font=font or Enum.Font.Gotham, TextSize=textSize or 13, TextXAlignment=align or Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Center, TextWrapped=true}, parent)
end

-- Home page
local home = pages["Trang chủ"]
local hero = make("Frame", {Position=UDim2.fromOffset(4,4), Size=UDim2.new(1,-8,0,150), BackgroundColor3=Color3.fromRGB(38,20,83), BorderSizePixel=0}, home)
round(hero, 15); outline(hero, C.purple, 1)
make("UIGradient", {Color=ColorSequence.new(C.purple, C.blue), Rotation=15}, hero)
text(hero, "WELCOME TO", UDim2.fromOffset(20,18), UDim2.fromOffset(250,20), Enum.Font.GothamBold, Color3.fromRGB(225,211,255), 11)
text(hero, "NAMHUB SCRIPT HUB", UDim2.fromOffset(18,43), UDim2.new(1,-35,0,42), Enum.Font.GothamBlack, C.text, 25)
text(hero, "Khám phá script và tiện ích Roblox trong một giao diện.", UDim2.fromOffset(20,91), UDim2.new(1,-40,0,28), Enum.Font.Gotham, C.text, 12)
local heroMark = text(hero, "✦", UDim2.new(1,-100,0,12), UDim2.fromOffset(75,110), Enum.Font.GothamBlack, Color3.fromRGB(255,255,255), 70, Enum.TextXAlignment.Center)
heroMark.TextTransparency = 0.78

text(home, "NỔI BẬT", UDim2.fromOffset(6,170), UDim2.new(1,-12,0,25), Enum.Font.GothamBold, C.text, 15)
local homeInfo = make("Frame", {Position=UDim2.fromOffset(4,202), Size=UDim2.new(1,-8,0,100), BackgroundColor3=C.panel, BorderSizePixel=0}, home)
round(homeInfo, 12); outline(homeInfo, C.line, 1)
text(homeInfo, "✧  6 GAME ĐƯỢC THÊM SẴN", UDim2.fromOffset(14,12), UDim2.new(1,-25,0,25), Enum.Font.GothamBold, C.text, 14)
text(homeInfo, "Blox Fruits  •  Blade Ball  •  Fisch\nPet Simulator 99  •  King Legacy  •  Project Slayers", UDim2.fromOffset(14,42), UDim2.new(1,-25,0,45), Enum.Font.Gotham, C.muted, 12)
local homeGo = make("TextButton", {Position=UDim2.fromOffset(4,316), Size=UDim2.fromOffset(180,40), BackgroundColor3=C.purple, Text="MỞ DANH SÁCH SCRIPT  →", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=11}, home)
round(homeGo, 10); homeGo.MouseButton1Click:Connect(function() switchPage("Script") end)
home.CanvasSize = UDim2.fromOffset(0,370)

-- Script page header + search results
local scriptPage = pages["Script"]
text(scriptPage, "Danh sách Script", UDim2.fromOffset(5,3), UDim2.new(1,-10,0,30), Enum.Font.GothamBold, C.text, 19)
text(scriptPage, "Chọn game để xem mục script tương ứng", UDim2.fromOffset(6,32), UDim2.new(1,-12,0,20), Enum.Font.Gotham, C.muted, 11)
local gridHolder = make("Frame", {Position=UDim2.fromOffset(3,62), Size=UDim2.new(1,-6,0,0), BackgroundTransparency=1}, scriptPage)
local grid = make("UIGridLayout", {CellSize=UDim2.new(0.5,-7,0,174), CellPadding=UDim2.fromOffset(10,10), SortOrder=Enum.SortOrder.LayoutOrder}, gridHolder)
local cardEntries = {}

for index,data in ipairs(Games) do
    local card = make("Frame", {BackgroundColor3=C.panel, BorderSizePixel=0, LayoutOrder=index}, gridHolder)
    round(card, 12); outline(card, C.line, 1)
    local thumbWrap = make("Frame", {Position=UDim2.fromOffset(8,8), Size=UDim2.new(1,-16,0,82), BackgroundColor3=Color3.fromRGB(41,26,86), BorderSizePixel=0, ClipsDescendants=true}, card)
    round(thumbWrap, 9)
    make("UIGradient", {Color=ColorSequence.new(C.purple, C.blue), Rotation=25}, thumbWrap)
    local fallback = make("TextLabel", {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Text=data.emoji, TextSize=44, Font=Enum.Font.GothamBlack, TextColor3=C.text}, thumbWrap)
    local thumb = make("ImageLabel", {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Image="rbxthumb://type=GameIcon&id="..tostring(data.placeId).."&w=256&h=256", ScaleType=Enum.ScaleType.Crop}, thumbWrap)
    round(thumb, 9)
    thumb:GetPropertyChangedSignal("IsLoaded"):Connect(function()
        if thumb.IsLoaded then fallback.Visible = false end
    end)
    task.delay(5, function() if thumb.Parent and not thumb.IsLoaded then thumb.Visible = false end end)

    text(card, data.name, UDim2.fromOffset(10,95), UDim2.new(1,-20,0,22), Enum.Font.GothamBold, C.text, 13)
    text(card, data.desc, UDim2.fromOffset(10,117), UDim2.new(1,-20,0,18), Enum.Font.Gotham, C.muted, 10)
    local run = make("TextButton", {Position=UDim2.new(0,9,1,-38), Size=UDim2.new(0.5,-13,0,29), BackgroundColor3=C.purple, Text="▶  Chạy", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=11}, card)
    round(run, 8)
    local copy = make("TextButton", {Position=UDim2.new(0.5,4,1,-38), Size=UDim2.new(0.5,-13,0,29), BackgroundColor3=C.panel2, Text="▣  Copy", TextColor3=C.text, Font=Enum.Font.GothamBold, TextSize=11}, card)
    round(copy, 8); outline(copy, C.purple, 1)
    run.MouseButton1Click:Connect(function()
        if data.code == "" then
            run.Text = "Chưa có code"
            task.delay(1.3, function() if run.Parent then run.Text = "▶  Chạy" end end)
            return
        end
        if type(loadstring) ~= "function" then return end
        local fn,err = loadstring(data.code)
        if not fn then warn("NAMHUB compile error:",err); return end
        local ok, result = pcall(fn)
        if not ok then warn("NAMHUB runtime error:",result) end
    end)
    copy.MouseButton1Click:Connect(function()
        if data.code == "" then
            copy.Text = "Chưa có code"
            task.delay(1.3, function() if copy.Parent then copy.Text = "▣  Copy" end end)
            return
        end
        if type(setclipboard) == "function" then
            setclipboard(data.code)
            copy.Text = "✓ Đã copy"
            task.delay(1.3, function() if copy.Parent then copy.Text = "▣  Copy" end end)
        end
    end)
    table.insert(cardEntries, {frame=card, data=data})
end

grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    gridHolder.Size = UDim2.new(1,-6,0,grid.AbsoluteContentSize.Y)
    scriptPage.CanvasSize = UDim2.fromOffset(0,grid.AbsoluteContentSize.Y+80)
end)

-- Search filters game cards
search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(search.Text)
    for _,entry in ipairs(cardEntries) do
        local hay = string.lower(entry.data.name.." "..entry.data.desc)
        entry.frame.Visible = (q == "" or string.find(hay,q,1,true) ~= nil)
    end
    task.defer(function()
        gridHolder.Size = UDim2.new(1,-6,0,grid.AbsoluteContentSize.Y)
        scriptPage.CanvasSize = UDim2.fromOffset(0,grid.AbsoluteContentSize.Y+80)
    end)
end)

-- Tools page: safe UI helpers / visual toggles
local toolsPage = pages["Công cụ"]
text(toolsPage, "Công cụ tiện ích", UDim2.fromOffset(5,4), UDim2.new(1,-10,0,30), Enum.Font.GothamBold, C.text, 19)
text(toolsPage, "Các nút giao diện mẫu có thể bật/tắt ngay.", UDim2.fromOffset(6,34), UDim2.new(1,-12,0,20), Enum.Font.Gotham, C.muted, 11)
local toolStatus = text(toolsPage, "Trạng thái: Sẵn sàng", UDim2.fromOffset(8,68), UDim2.new(1,-16,0,25), Enum.Font.GothamSemibold, C.green, 12)
local toolNames = {"Hiệu ứng UI", "Ẩn / hiện giao diện", "Đổi màu neon", "Thông tin phiên bản"}
for i,name in ipairs(toolNames) do
    local b = make("TextButton", {Position=UDim2.fromOffset(5,104+(i-1)*52), Size=UDim2.new(1,-10,0,42), BackgroundColor3=C.panel2, Text=name.."     →", TextColor3=C.text, Font=Enum.Font.GothamSemibold, TextSize=12}, toolsPage)
    round(b, 10); outline(b, C.line, 1)
    b.MouseButton1Click:Connect(function()
        if i == 1 then
            toolStatus.Text = "Trạng thái: Hiệu ứng UI đang bật"
            tween(main, {BackgroundColor3=Color3.fromRGB(15,10,34)}, 0.25)
        elseif i == 2 then
            main.Visible = false
            local reopen = gui:FindFirstChild("ReopenButton")
            if not reopen then
                reopen = make("TextButton", {Name="ReopenButton", AnchorPoint=Vector2.new(0,0.5), Position=UDim2.new(0,12,0.5,0), Size=UDim2.fromOffset(54,54), BackgroundColor3=C.purple, Text="N", TextColor3=C.text, Font=Enum.Font.GothamBlack, TextSize=24}, gui)
                round(reopen, 18); outline(reopen, C.blue, 2)
                reopen.MouseButton1Click:Connect(function() main.Visible=true; reopen:Destroy() end)
            end
        elseif i == 3 then
            C.purple, C.blue = C.blue, C.purple
            toolStatus.Text = "Trạng thái: Đã đổi màu nhấn"
            for _,obj in ipairs(gui:GetDescendants()) do
                if obj:IsA("UIStroke") and obj.Color ~= C.line then obj.Color = C.purple end
            end
        else
            toolStatus.Text = "NAMHUB v2.1 • Mobile + PC"
        end
    end)
end
toolsPage.CanvasSize = UDim2.fromOffset(0,330)

-- Window controls
local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _,child in ipairs(main:GetChildren()) do
        if child ~= header and child ~= glow then child.Visible = not minimized end
    end
    main.Size = minimized and UDim2.fromOffset(860,86) or UDim2.fromOffset(860,570)
    minimize.Text = minimized and "+" or "—"
end)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Drag window from header
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = main.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging=false end end)
    end
end)
header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput=input end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
    end
end)

switchPage("Trang chủ")
print("NAMHUB v2.1 loaded")
