-- language: Lua (Luau), file: ChanHub.lua
-- Liquid Glass UI · Blox Fruits · 9 tab: Combat/Player/Farm/Teleport/Visuals/Misc/Profile/Stats/Presets

local Players = game:GetService('Players')
local Run     = game:GetService('RunService')
local UIS     = game:GetService('UserInputService')

local CFG = { MascotAsset = '', MascotFPS = 7, NativeBlur = true }

local player = Players.LocalPlayer
local function resolve_parent()
    if type(gethui) == 'function' then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local lp = Players.LocalPlayer
    if lp then
        local pg = lp:FindFirstChild('PlayerGui') or lp:WaitForChild('PlayerGui', 5)
        if pg then return pg end
    end
    return game:GetService('CoreGui')
end
local parent = resolve_parent()

local function wipe_old()
    local lp = Players.LocalPlayer
    for _, host in ipairs({ parent, lp and lp:FindFirstChild('PlayerGui') }) do
        if host then
            for _, name in ipairs({ 'ChanHub', 'KhanhlyBF' }) do
                local o = host:FindFirstChild(name)
                if o then o:Destroy() end
            end
        end
    end
end
wipe_old()

local function new(class, p, par)
    local o = Instance.new(class)
    for k, v in pairs(p or {}) do o[k] = v end
    if par then o.Parent = par end
    return o
end
local function C(r, g, b) return Color3.fromRGB(r, g, b) end
local function pos(x, y) return UDim2.fromOffset(x, y) end
local white = C(246, 248, 255)
local muted = C(164, 177, 199)
local accent = C(132, 190, 255)
local accent2 = C(90, 140, 220)
local function round(o, r) return new('UICorner', { CornerRadius = UDim.new(0, r) }, o) end
local function frame(p, x, y, w, h, c, a, r)
    local o = new('Frame', {
        Position = pos(x, y), Size = pos(w, h),
        BackgroundColor3 = c or white, BackgroundTransparency = a or 0,
        BorderSizePixel = 0,
    }, p)
    if r then round(o, r) end
    return o
end
local function text(p, s, x, y, w, h, size, color, bold)
    return new('TextLabel', {
        Position = pos(x, y), Size = pos(w, h), BackgroundTransparency = 1,
        Text = s, TextColor3 = color or white, TextSize = size,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, p)
end

local icons = {
    dashboard = 139929981863901, settings = 80758916183665, bell = 97392696311902,
    image = 112751259236831, next = 92473583511724, close = 110786993356448,
    minus = 118026365011536, expand = 73085922906397, refresh = 138133190015277,
    activity = 94212016861936, play = 135609604299893, sparkles = 138635884129147,
    check = 93898873302694, sliders = 85538382643347, arrow = 113692007244654,
}
local function icon(p, n, x, y, s, color)
    return new('ImageLabel', {
        Position = pos(x, y), Size = pos(s, s), BackgroundTransparency = 1,
        Image = 'rbxassetid://' .. icons[n], ImageColor3 = color or white,
        ScaleType = Enum.ScaleType.Fit,
    }, p)
end

local connections = {}
local alive = true
local function on(sig, fn)
    local c = sig:Connect(fn)
    table.insert(connections, c)
    return c
end

local gui = new('ScreenGui', {
    Name = 'ChanHub', ResetOnSpawn = false, IgnoreGuiInset = false,
    DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent)
if type(syn) == 'table' and type(syn.protect_gui) == 'function' then
    pcall(syn.protect_gui, gui)
end

local root = new('Frame', { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, gui)

local function spring(x, z, w) return { x = x, v = 0, t = x, z = z or .8, w = w or 24 } end
local function step(s, dt)
    local x, v, w, z = s.x - s.t, s.v, s.w, s.z
    if z >= .999 then
        local j = v + w * x
        local e = math.exp(-w * dt)
        s.x = s.t + (x + j * dt) * e
        s.v = (v - w * j * dt) * e
    else
        local d = w * math.sqrt(1 - z * z)
        local e = math.exp(-z * w * dt)
        local c, b = math.cos(d * dt), math.sin(d * dt)
        s.x = s.t + e * (x * c + (v + z * w * x) / d * b)
        s.v = e * (v * c - (z * w * v + w * w * x) / d * b)
    end
    if math.abs(s.x - s.t) < .0005 and math.abs(s.v) < .005 then s.x = s.t; s.v = 0 end
    return s.x
end
local function smooth(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function mix(a, b, t) return a + (b - a) * t end

local blurs = {}
local function glass(p, x, y, w, h, r, alpha, blur)
    local o = frame(p, x, y, w, h, C(20, 26, 39), alpha, r)
    new('UIStroke', { Color = C(198, 221, 255), Transparency = .76, Thickness = 1 }, o)
    new('UIGradient', { Rotation = 125, Color = ColorSequence.new(C(132, 153, 184), C(29, 38, 56)) }, o)
    new('ImageLabel', {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Image = 'rbxassetid://131126436897551', ImageColor3 = white,
        ImageTransparency = .85, ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(512, 512, 512, 512), SliceScale = r / 310,
    }, o)
    if blur and CFG.NativeBlur then
        local b
        local ok = pcall(function()
            b = Instance.new('UIBlur')
            b.Strength = Enum.UIBlurStrength.Medium
            b.Color = C(255, 255, 255)
            b.Transparency = .3
            b.Parent = o
        end)
        if ok then table.insert(blurs, b)
        else if b then b:Destroy() end; o.BackgroundTransparency = math.min(alpha, .18) end
    end
    return o
end

local anims = {}
local function button(p, label, n, x, y, w, h, fn, primary)
    local b = new('TextButton', {
        Position = pos(x, y), Size = pos(w, h), Text = '', AutoButtonColor = false,
        BackgroundColor3 = primary and C(205, 225, 255) or C(99, 123, 155),
        BackgroundTransparency = primary and .05 or .73, BorderSizePixel = 0,
    }, p)
    round(b, 11)
    local sc = new('UIScale', { Scale = 1 }, b)
    local sp = spring(1, .72, 30)
    table.insert(anims, { scale = sc, s = sp })
    local col = primary and C(20, 35, 55) or white
    if n then icon(b, n, 10, (h - 16) / 2, 16, col) end
    if label ~= '' then text(b, label, n and 33 or 10, 0, w - (n and 37 or 15), h, 12, col, true) end
    on(b.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1 then sp.t = .94 end
    end)
    on(b.InputEnded, function() sp.t = 1 end)
    on(b.MouseLeave, function() sp.t = 1 end)
    on(b.Activated, function() sp.t = 1; fn() end)
    return b
end

local holder = new('Frame', {
    AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .55),
    Size = pos(620, 420), BackgroundTransparency = 1,
}, root)
local fit = new('UIScale', { Scale = 1 }, holder)
local motion = new('Frame', {
    AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
}, holder)
local zoom = new('UIScale', { Scale = .8 }, motion)
local openSpring = spring(.8, .76, 19); openSpring.t = 1

local mascot = new('ImageLabel', {
    Name = 'Mascot', AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -24, 0, 7), Size = pos(126, 140),
    BackgroundTransparency = 1, Image = CFG.MascotAsset,
    ScaleType = Enum.ScaleType.Stretch, ZIndex = 1,
}, motion)
local function validAsset(s) return type(s) == 'string' and s:match('^rbxassetid://%d+$') ~= nil end
local sprite = validAsset(CFG.MascotAsset)
if sprite then
    mascot.ImageRectSize = Vector2.new(192, 214)
else
    mascot.Image = 'rbxthumb://type=AvatarBust&id=' .. player.UserId .. '&w=150&h=150'
    mascot.ScaleType = Enum.ScaleType.Fit
end

local win = glass(motion, 0, 0, 620, 420, 24, .25, true)
win.ZIndex = 2

text(win, 'CHAN HUB', 24, 10, 220, 28, 16, white, true)
text(win, 'LIQUID GLASS EDITION', 24, 37, 260, 16, 10, muted, false)

local status = frame(win, 250, 14, 100, 25, C(91, 190, 165), .81, 13)
frame(status, 9, 9, 7, 7, C(113, 242, 178), 0, 4)
text(status, 'ONLINE', 22, 0, 74, 25, 10, white, true)

local notify
local visible = true
local reopen
local function setOpen(v)
    visible = v
    openSpring.t = v and 1 or .78
    if v then holder.Visible = true; reopen.Visible = false
    else reopen.Visible = true end
end

button(win, '', 'bell', 474, 13, 38, 34, function()
    if notify then notify('Notification', 'Your Chan Hub dashboard is ready.') end
end)
button(win, '', 'minus', 516, 13, 38, 34, function() setOpen(false) end)
button(win, '', 'close', 558, 13, 38, 34, function() setOpen(false) end)

local nav = glass(win, 14, 64, 144, 336, 18, .60, false)
local pane = frame(win, 171, 64, 435, 336, white, 1)
pane.ClipsDescendants = true

local TABS = {
    { name = 'Combat',   icon = 'activity',  items = {
        { type = 'header', text = 'AIM' },
        { type = 'toggle', text = 'Aimbot', desc = 'Smooth target lock, FOV clamped', on = true, key = 'E' },
        { type = 'slider', text = 'FOV Radius', desc = 'Degrees from crosshair', value = 90, min = 0, max = 360, suffix = '°' },
        { type = 'slider', text = 'Smoothing', desc = 'Camera lerp factor', value = 0.35, min = 0, max = 1, suffix = '' },
        { type = 'button', text = 'Hitbox Priority', desc = 'Target selection', value = 'Head' },
        { type = 'header', text = 'COOLDOWN' },
        { type = 'toggle', text = 'Auto Ability', desc = 'Cast on key press', on = false },
    }},
    { name = 'Player',   icon = 'dashboard', items = {
        { type = 'header', text = 'BODY' },
        { type = 'toggle', text = 'God Mode', desc = 'Ignore incoming damage', on = true, key = 'G' },
        { type = 'slider', text = 'Walk Speed', desc = 'Studs per second', value = 16, min = 8, max = 200, suffix = '' },
        { type = 'slider', text = 'Jump Power', desc = 'Jump force', value = 50, min = 50, max = 300, suffix = '' },
        { type = 'header', text = 'RECOVERY' },
        { type = 'toggle', text = 'Anti Ragdoll', desc = 'Reset physics state', on = false },
        { type = 'toggle', text = 'Auto Heal', desc = 'Regen below threshold', on = false },
    }},
    { name = 'Farm',     icon = 'sparkles',  items = {
        { type = 'header', text = 'LOOT' },
        { type = 'toggle', text = 'Auto Farm', desc = 'Clear nearby enemies', on = true, key = 'F' },
        { type = 'slider', text = 'Farm Radius', desc = 'Search range', value = 150, min = 10, max = 500, suffix = ' st' },
        { type = 'toggle', text = 'Auto Collect', desc = 'Pick up drops', on = true },
        { type = 'button', text = 'Auto Sell', desc = 'Sell interval', value = 'Every 60s' },
    }},
    { name = 'Teleport', icon = 'next',      items = {
        { type = 'header', text = 'MOVEMENT' },
        { type = 'toggle', text = 'Teleport to Cursor', desc = 'Jump to aim point', on = true },
        { type = 'slider', text = 'Jump Radius', desc = 'Max distance', value = 400, min = 50, max = 1500, suffix = ' st' },
        { type = 'button', text = 'Save Location', desc = 'Store current position', value = 'Slot 1' },
        { type = 'button', text = 'Teleport Island', desc = 'Destination', value = 'Random' },
    }},
    { name = 'Visuals',  icon = 'image',     items = {
        { type = 'header', text = 'OVERLAY' },
        { type = 'toggle', text = 'ESP', desc = 'Highlight nearby players', on = true },
        { type = 'slider', text = 'ESP Distance', desc = 'Render cutoff', value = 800, min = 100, max = 2000, suffix = ' st' },
        { type = 'toggle', text = 'Tracers', desc = 'Line from origin', on = true },
        { type = 'toggle', text = 'Name Tags', desc = 'Show player names', on = true },
        { type = 'toggle', text = 'Team Check', desc = 'Skip allies', on = false },
    }},
    { name = 'Misc',     icon = 'settings',  items = {
        { type = 'header', text = 'SYSTEM' },
        { type = 'toggle', text = 'Anti AFK', desc = 'Keep session alive', on = true },
        { type = 'toggle', text = 'FPS Booster', desc = 'Trim effects', on = false },
        { type = 'button', text = 'Server Hop', desc = 'Region', value = 'SG' },
        { type = 'toggle', text = 'Hide UI', desc = 'Toggle with keybind', on = false, key = 'R' },
    }},
    { name = 'Profile',  icon = 'dashboard' },
    { name = 'Stats',    icon = 'activity' },
    { name = 'Presets',  icon = 'sparkles' },
}

local pages = {}
local tabs = {}
local active = 1
local pageSpring = spring(0, .82, 25)
local oldPage = nil
local direction = 1
local TAB_H = 28
local TAB_GAP = 4
local TAB_STEP = TAB_H + TAB_GAP
local highlight = frame(nav, 7, 9, 130, TAB_H, C(138, 185, 250), .77, 10)
local highlightSpring = spring(9, .77, 25)

local function selectPage(i)
    if i == active then return end
    if oldPage then oldPage.Visible = false; oldPage = nil end
    oldPage = pages[active]
    direction = i > active and 1 or -1
    active = i
    highlightSpring.t = 9 + (i - 1) * TAB_STEP
    pageSpring.x = 0; pageSpring.v = 0; pageSpring.t = 1
    pages[i].Position = pos(direction * 435, 0)
    pages[i].Visible = true
end

local draggingSlider = nil

local function fmt(v, def)
    local span = def.max - def.min
    local s = (span <= 1) and string.format('%.2f', v) or string.format('%d', math.floor(v + 0.5))
    return s .. (def.suffix or '')
end

local CARD_W = 415

local function build_header(page, def, order)
    local row = new('Frame', {
        Size = pos(CARD_W, 22), BackgroundTransparency = 1, LayoutOrder = order,
    }, page)
    text(row, string.upper(def.text), 4, 0, CARD_W, 22, 10, muted, true)
    return row
end

local function build_toggle(page, def, order)
    local card = glass(page, 0, 0, CARD_W, 52, 14, .65, false)
    card.LayoutOrder = order
    card:SetAttribute('s', string.lower(def.text))
    text(card, def.text, 13, 0, 300, 52, 14, white, true)

    if def.key then
        local badge = frame(card, 300, 17, 22, 18, C(70, 84, 104), .55, 5)
        new('TextLabel', {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Text = def.key, TextColor3 = white, TextSize = 10,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, badge)
    end

    local track = new('TextButton', {
        Text = '', AutoButtonColor = false,
        Position = pos(348, 11), Size = pos(52, 30),
        BackgroundColor3 = C(70, 84, 104), BorderSizePixel = 0,
    }, card)
    round(track, 15)

    local knob = frame(track, 3, 3, 24, 24, white, 0, 12)
    local gs = new('ImageLabel', {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Image = 'rbxassetid://77297718671545',
        ImageRectSize = Vector2.new(102, 128), ImageTransparency = 1,
    }, knob)
    round(gs, 12)

    local state = def.on and true or false
    local sp = spring(state and 1 or 0, .72, 25)
    local press = spring(0, .75, 28)
    local input
    on(track.InputBegan, function(i)
        if not input and (i.UserInputType == Enum.UserInputType.Touch
        or i.UserInputType == Enum.UserInputType.MouseButton1) then
            input = i; press.t = 1
        end
    end)
    on(UIS.InputEnded, function(i) if i == input then input = nil; press.t = 0 end end)
    on(track.Activated, function()
        state = not state
        sp.t = state and 1 or 0
    end)

    table.insert(anims, { update = function(dt)
        local t = math.clamp(step(sp, dt), 0, 1)
        local p = math.clamp(step(press, dt), 0, 1)
        local w = 24 + 9 * p
        knob.Size = pos(w, 24)
        knob.Position = pos(3 + (46 - w) * t, 3)
        track.BackgroundColor3 = C(70, 84, 104):Lerp(C(57, 190, 139), t)
        knob.BackgroundTransparency = p * .7
        gs.ImageTransparency = 1 - p
        local f = t <= .4 and math.floor(t / .4 * 79) or t < .6 and 79 or 79 - math.floor((t - .6) / .4 * 79)
        gs.Image = t >= .6 and 'rbxassetid://92258969882244' or 'rbxassetid://77297718671545'
        gs.ImageRectOffset = Vector2.new(f % 10 * 102, math.floor(f / 10) * 128)
    end})
    return card
end

local function build_slider(page, def, order)
    local card = glass(page, 0, 0, CARD_W, 66, 14, .65, false)
    card.LayoutOrder = order
    card:SetAttribute('s', string.lower(def.text))
    text(card, def.text, 13, 6, 280, 20, 14, white, true)
    text(card, def.desc or '', 13, 26, 280, 16, 11, muted)

    local valLabel = new('TextLabel', {
        Size = pos(80, 20), Position = pos(CARD_W - 13 - 80, 6),
        BackgroundTransparency = 1, Text = '', TextColor3 = accent,
        TextSize = 13, Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, card)

    local track = frame(card, 13, 52, CARD_W - 26, 4, C(38, 44, 60), 0, 2)
    local fill = frame(track, 0, 0, 0, 4, accent, 0, 2)
    new('UIGradient', { Color = ColorSequence.new(accent, accent2) }, fill)
    local knob = frame(track, 0, -4, 12, 12, white, 0, 6)

    local valueSpring = spring(def.value or def.min, .75, 22)
    local function paint(v)
        local alpha = math.clamp((v - def.min) / math.max(def.max - def.min, 1e-6), 0, 1)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, .5, 0)
        valLabel.Text = fmt(v, def)
    end
    paint(valueSpring.x)

    local hit = new('TextButton', {
        Size = UDim2.new(1, 0, 0, 26), Position = pos(0, 40),
        BackgroundTransparency = 1, Text = '', AutoButtonColor = false,
    }, card)

    local function alpha_from_x(x)
        local abs = track.AbsolutePosition.X
        local w = math.max(track.AbsoluteSize.X, 1)
        return math.clamp((x - abs) / w, 0, 1)
    end

    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = { track = track, set = function(alpha)
                valueSpring.t = def.min + (def.max - def.min) * alpha
            end }
            valueSpring.t = def.min + (def.max - def.min) * alpha_from_x(i.Position.X)
        end
    end)

    table.insert(anims, { update = function(dt) paint(step(valueSpring, dt)) end })
    return card
end

local function build_button(page, def, order)
    local card = glass(page, 0, 0, CARD_W, 48, 14, .65, false)
    card.LayoutOrder = order
    card:SetAttribute('s', string.lower(def.text))
    text(card, def.text, 13, 6, 240, 20, 14, white, true)
    text(card, def.desc or '', 13, 25, 240, 16, 11, muted)

    local btn = new('TextButton', {
        Position = pos(CARD_W - 4 - 130, 10), Size = pos(130, 28),
        BackgroundColor3 = C(70, 84, 104), BackgroundTransparency = .3,
        Text = '', AutoButtonColor = false,
    }, card)
    round(btn, 8)
    text(btn, def.value or '—', 12, 0, 92, 28, 12, white, true)
    icon(btn, 'arrow', 108, 8, 12, muted)
    return card
end

-- special pages ---------------------------------------------------------
local SPECIAL_PAGES = {}

SPECIAL_PAGES.Profile = function(page)
    local headerCard = glass(page, 0, 0, CARD_W, 110, 16, .62, false)
    headerCard.LayoutOrder = 1

    frame(headerCard, 14, 14, 80, 80, C(40, 48, 68), .55, 16)
    new('ImageLabel', {
        Position = pos(16, 16), Size = pos(76, 76), BackgroundTransparency = 1,
        Image = 'rbxthumb://type=AvatarBust&id=' .. player.UserId .. '&w=150&h=150',
        ScaleType = Enum.ScaleType.Fit,
    }, headerCard)

    text(headerCard, player.DisplayName or player.Name, 108, 18, 280, 26, 18, white, true)
    text(headerCard, '@' .. player.Name, 108, 46, 280, 20, 12, muted)

    local pill = frame(headerCard, 108, 74, 96, 22, C(91, 190, 165), .8, 11)
    frame(pill, 8, 8, 6, 6, C(113, 242, 178), 0, 3)
    new('TextLabel', {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Text = 'PREMIUM', TextColor3 = white, TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, pill)

    local function statBar(label, value, max, order, col)
        local card = glass(page, 0, 0, CARD_W, 52, 14, .65, false)
        card.LayoutOrder = order
        text(card, label, 13, 6, 200, 20, 13, white, true)
        new('TextLabel', {
            Size = pos(120, 20), Position = pos(CARD_W - 13 - 120, 6),
            BackgroundTransparency = 1, Text = value .. ' / ' .. max,
            TextColor3 = col or accent, TextSize = 12, Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Right,
        }, card)

        local track = frame(card, 13, 36, CARD_W - 26, 6, C(38, 44, 60), 0, 3)
        local fill = frame(track, 0, 0, 0, 6, col or accent, 0, 3)
        new('UIGradient', { Color = ColorSequence.new(col or accent, accent2) }, fill)
        local sp = spring(0, .75, 22)
        sp.t = math.clamp(value / max, 0, 1)
        table.insert(anims, { update = function(dt)
            fill.Size = UDim2.new(step(sp, dt), 0, 1, 0)
        end })
    end

    statBar('Level', 2450, 2600, 2, C(132, 190, 255))
    statBar('Playtime', 142, 500, 3, C(57, 190, 139))
    statBar('Bounty', 125400, 200000, 4, C(255, 154, 60))

    local infoCard = glass(page, 0, 0, CARD_W, 56, 14, .62, false)
    infoCard.LayoutOrder = 5
    text(infoCard, 'Member since', 13, 8, 200, 18, 11, muted)
    text(infoCard, 'January 2024', 13, 26, 200, 20, 14, white, true)
    icon(infoCard, 'check', CARD_W - 40, 18, 20, C(57, 190, 139))
end

SPECIAL_PAGES.Stats = function(page)
    local grid = new('Frame', {
        Size = pos(CARD_W, 212), BackgroundTransparency = 1, LayoutOrder = 1,
    }, page)

    local function statCard(x, y, label, value, iconName, col)
        local card = glass(grid, x, y, 200, 100, 14, .65, false)
        icon(card, iconName, 14, 14, 22, col)
        text(card, label, 44, 14, 140, 22, 11, muted, true)
        text(card, value, 14, 46, 180, 44, 32, white, true)
        local trend = frame(card, 14, 92, 40, 4, col, .35, 2)
        frame(trend, 0, 0, 28, 4, col, 0, 2)
    end

    statCard(0, 0, 'KILLS', '1,247', 'activity', C(255, 84, 112))
    statCard(215, 0, 'DEATHS', '89', 'close', C(255, 154, 60))
    statCard(0, 108, 'WINS', '342', 'check', C(57, 190, 139))
    statCard(215, 108, 'STREAK', '12', 'sparkles', C(132, 190, 255))
end

SPECIAL_PAGES.Presets = function(page)
    local function presetCard(order, name, desc, iconName, col, badge)
        local card = glass(page, 0, 0, CARD_W, 80, 14, .65, false)
        card.LayoutOrder = order

        frame(card, 12, 18, 44, 44, col, .25, 22)
        icon(card, iconName, 25, 31, 18, col)

        text(card, name, 68, 14, 200, 22, 15, white, true)
        text(card, desc, 68, 38, 220, 18, 11, muted)

        local badgeBg = frame(card, CARD_W - 12 - 72, 12, 72, 22, col, .35, 11)
        new('TextLabel', {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Text = badge, TextColor3 = white, TextSize = 10,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, badgeBg)

        button(card, 'LOAD', nil, CARD_W - 12 - 84, 46, 84, 26, function()
            if notify then notify('Preset', name .. ' loaded — ' .. desc) end
        end, true)
    end

    presetCard(1, 'Rage Mode', 'Maximum aggression', 'activity', C(255, 84, 112), 'POWER')
    presetCard(2, 'Stealth', 'Low profile, low noise', 'sparkles', C(57, 190, 139), 'SILENT')
    presetCard(3, 'Balanced', 'Everything in moderation', 'dashboard', C(132, 190, 255), 'DEFAULT')
end

local function render_page(page, def)
    if SPECIAL_PAGES[def.name] then
        SPECIAL_PAGES[def.name](page)
        return
    end
    local order = 0
    for _, item in ipairs(def.items or {}) do
        order = order + 1
        if item.type == 'header' then build_header(page, item, order)
        elseif item.type == 'toggle' then build_toggle(page, item, order)
        elseif item.type == 'slider' then build_slider(page, item, order)
        elseif item.type == 'button' then build_button(page, item, order)
        end
    end
end

for i, def in ipairs(TABS) do
    local idx = i
    tabs[i] = button(nav, def.name, def.icon, 7, 9 + (i - 1) * TAB_STEP, 130, TAB_H, function()
        selectPage(idx)
    end)
    tabs[i].BackgroundTransparency = 1

    local page = new('ScrollingFrame', {
        Position = pos(0, 0), Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = accent,
        ScrollBarImageTransparency = .3,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = i == 1,
    }, pane)
    new('UIPadding', {
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 20),
    }, page)
    new('UIListLayout', {
        FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
    }, page)
    pages[i] = page
    render_page(page, def)
end

text(nav, 'CHAN ENGINE', 13, 300, 125, 20, 9, muted, true)

reopen = button(root, 'Chan Hub', 'sparkles', 0, 0, 130, 42, function()
    setOpen(true)
end, true)
reopen.AnchorPoint = Vector2.new(.5, 1)
reopen.Position = UDim2.new(.5, 0, 1, -15)
reopen.Visible = false

-- notification ----------------------------------------------------------
local ns = new('Frame', {
    AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(.5, 0, 0, -40),
    Size = pos(28, 28), BackgroundColor3 = C(19, 24, 35),
    BackgroundTransparency = .08, BorderSizePixel = 0,
    Visible = false, ZIndex = 30, ClipsDescendants = true,
}, root)
round(ns, 999)
new('UIStroke', { Color = C(194, 218, 255), Transparency = .6, Thickness = 1 }, ns)
local ni = icon(ns, 'bell', 18, 16, 22, accent)
local nt = text(ns, '', 52, 9, 252, 23, 14, white, true)
local nd = text(ns, '', 52, 33, 252, 20, 11, muted)

local trail = {}
for i = 1, 12 do
    local o = frame(root, 0, 0, 1, 1, C(19, 24, 35), .12, 999)
    o.AnchorPoint = Vector2.new(.5, .5)
    o.ZIndex = 29
    o.Visible = false
    trail[i] = { o = o, y = -40 }
end

local ny = spring(-45, .78, 18)
local nw = spring(28, .72, 22)
local nh = spring(28, .78, 22)
local nstate = 'idle'
local clock = 0
local queue = {}
local lastY = -45

local function begin(msg)
    ns.Visible = true
    nt.Text = msg[1]
    nd.Text = msg[2]
    ny.x = -45; ny.v = 0; ny.t = root.AbsoluteSize.Y * .40
    nw.x = 28; nw.v = 0; nw.t = 28
    nh.x = 28; nh.v = 0; nh.t = 28
    lastY = -45
    for _, t in ipairs(trail) do t.y = -45 end
    nstate = 'fall'; clock = 0
end

notify = function(a, b)
    if #queue < 5 then table.insert(queue, { tostring(a), tostring(b) }) end
    if nstate == 'idle' and #queue > 0 then begin(table.remove(queue, 1)) end
end

-- drag ------------------------------------------------------------------
local drag = new('TextButton', {
    Text = '', BackgroundTransparency = 1, AutoButtonColor = false,
    Position = pos(13, 5), Size = pos(230, 49),
}, win)
local pointer, origin, base
local offset = Vector2.zero
on(drag.InputBegan, function(i)
    if not pointer and (i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch) then
        pointer = i; origin = Vector2.new(i.Position.X, i.Position.Y); base = offset
    end
end)
on(UIS.InputChanged, function(i)
    if pointer and (i == pointer or (pointer.UserInputType == Enum.UserInputType.MouseButton1
    and i.UserInputType == Enum.UserInputType.MouseMovement)) then
        offset = base + Vector2.new(i.Position.X, i.Position.Y) - origin
    end
end)
on(UIS.InputEnded, function(i) if i == pointer then pointer = nil end end)
on(UIS.WindowFocusReleased, function() pointer = nil end)

on(UIS.InputBegan, function(i, processed)
    if not processed and i.KeyCode == Enum.KeyCode.RightControl then
        setOpen(not visible)
    end
end)

on(UIS.InputChanged, function(i)
    if not draggingSlider then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement
    or i.UserInputType == Enum.UserInputType.Touch then
        local track = draggingSlider.track
        local abs = track.AbsolutePosition.X
        local w = math.max(track.AbsoluteSize.X, 1)
        draggingSlider.set(math.clamp((i.Position.X - abs) / w, 0, 1))
    end
end)
on(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = nil
    end
end)

-- render loop -----------------------------------------------------------
local time = 0

on(Run.RenderStepped, function(dt)
    time += dt
    local d = math.min(dt, .1)
    local vp = root.AbsoluteSize
    if vp.X < 1 or vp.Y < 1 then return end
    fit.Scale = math.max(.1, math.min(1, (vp.X - 24) / 620, (vp.Y - 32) / 500))
    local sx, sy = 620 * fit.Scale / 2, 420 * fit.Scale / 2
    local cy = vp.Y * .55
    offset = Vector2.new(
        math.clamp(offset.X, -math.max(0, vp.X / 2 - sx - 4), math.max(0, vp.X / 2 - sx - 4)),
        math.clamp(offset.Y, math.min(0, sy + 4 - cy), math.max(0, vp.Y - sy - 4 - cy))
    )
    holder.Position = UDim2.new(.5, offset.X, .55, offset.Y)
    zoom.Scale = step(openSpring, d)
    if not visible and openSpring.x == openSpring.t then
        holder.Visible = false; reopen.Visible = true
    end
    if holder.Visible then
        local bob = math.sin(time * 2.5) * 3
        mascot.Position = UDim2.new(1, -24, 0, 7 + bob)
        mascot.Rotation = math.sin(time * 1.6) * 1.3
        highlight.Position = pos(7, step(highlightSpring, d))
        if oldPage then
            local t = math.clamp(step(pageSpring, d), 0, 1)
            pages[active].Position = pos(direction * 435 * (1 - t), 0)
            oldPage.Position = pos(-direction * 435 * t, 0)
            if pageSpring.x == 1 then oldPage.Visible = false; oldPage = nil end
        end
        for _, a in ipairs(anims) do
            if a.update then a.update(d) else a.scale.Scale = step(a.s, d) end
        end
    end

    if nstate ~= 'idle' then
        clock += dt
        local center = vp.Y * .40
        local width = math.min(330, vp.X - 20)
        if nstate == 'fall' then
            ny.t = center
            if clock > .40 then nstate = 'expand'; clock = 0; nw.t = width; nh.t = 68 end
        elseif nstate == 'expand' then
            ny.t = center
            if clock > .42 then nstate = 'hold'; clock = 0 end
        elseif nstate == 'hold' then
            ny.t = center
            if clock > 2.4 then nstate = 'collapse'; clock = 0; nw.t = 28; nh.t = 28 end
        elseif nstate == 'collapse' then
            ny.t = center
            if clock > .36 then nstate = 'shoot'; clock = 0; ny.t = -65 end
        elseif nstate == 'shoot' and clock > .65 then
            nstate = 'idle'; ns.Visible = false
            for _, t in ipairs(trail) do t.o.Visible = false end
            if #queue > 0 then begin(table.remove(queue, 1)) end
            return
        end
        if nstate == 'expand' or nstate == 'hold' then nw.t = width end
        local y = step(ny, d)
        local w = math.max(1, step(nw, d))
        local h = math.max(1, step(nh, d))
        local speed = (y - lastY) / math.max(d, .001)
        lastY = y
        local moving = nstate == 'fall' or nstate == 'shoot'
        local stretch = moving and math.min(math.abs(speed) / 1700, .35) or 0
        ns.Position = UDim2.new(.5, 0, 0, y)
        ns.Size = pos(w * (1 - stretch * .25), h * (1 + stretch))
        local opacity = smooth((w - 100) / 170)
        ni.ImageTransparency = 1 - opacity
        nt.TextTransparency = 1 - opacity
        nd.TextTransparency = 1 - opacity
        local prev = y
        for i, t in ipairs(trail) do
            t.y = mix(t.y, prev, 1 - math.exp(-(35 - i * .8) * d))
            prev = t.y
            local r = math.max(1, 12 * (1 - i / 13) * math.min(math.abs(speed) / 350, 1))
            t.o.Visible = moving and r > 1.5 and math.abs(t.y - y) > 4
            t.o.Position = UDim2.new(.5, 0, 0, t.y)
            t.o.Size = pos(r * 2, r * 2)
        end
    end
end)

on(gui.Destroying, function()
    alive = false
    for _, c in ipairs(connections) do c:Disconnect() end
    table.clear(connections)
end)

task.defer(function()
    if alive then notify('Welcome to Chan Hub', 'Liquid Glass · 9 pages loaded') end
end)

print('[ChanHub] booted · 9 tabs ·', #tabs, 'nav items')