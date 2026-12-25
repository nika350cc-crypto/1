-- language: Lua (Luau), file: BloxMenuUI.lua, target: Roblox Studio / executor
-- Pure visual mockup. No remotes, no game hooks — every control only stores state in this script.

local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players          = game:GetService("Players")

local C = {
    bg      = Color3.fromRGB(10, 12, 19),
    card    = Color3.fromRGB(23, 27, 41),
    card2   = Color3.fromRGB(17, 21, 33),
    stroke  = Color3.fromRGB(255, 255, 255),
    text    = Color3.fromRGB(230, 234, 245),
    muted   = Color3.fromRGB(124, 132, 154),
    accent  = Color3.fromRGB(126, 92, 255),
    accent2 = Color3.fromRGB(64, 196, 255),
    danger  = Color3.fromRGB(255, 84, 112),
    ok      = Color3.fromRGB(80, 224, 168),
}

local function create(class, props)
    local inst = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else inst[k] = v end
    end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(parent, r)
    return create("UICorner", {CornerRadius = UDim.new(0, r), Parent = parent})
end

local function stroke(parent, color, thick, trans)
    return create("UIStroke", {
        Color = color, Thickness = thick or 1,
        Transparency = trans or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function grad(parent, seq, rot)
    local g = create("UIGradient", {Color = seq, Rotation = rot or 0, Parent = parent})
    return g
end

-- wipe any prior instance (safe to re-run)
local player = Players.LocalPlayer
local pg = player:FindFirstChild("PlayerGui")
if pg then
    local old = pg:FindFirstChild("BloxMenuUI")
    if old then old:Destroy() end
else
    pg = player:WaitForChild("PlayerGui")
end

local gui = create("ScreenGui", {
    Name = "BloxMenuUI",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 100,
    Parent = pg,
})

-- window + glow ----------------------------------------------------------
local window = create("Frame", {
    Size = UDim2.fromOffset(720, 460),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Parent = gui,
})

local glow = create("Frame", {
    Size = UDim2.new(1, 26, 1, 26),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.accent,
    BackgroundTransparency = 0.86,
    BorderSizePixel = 0,
    Parent = window,
})
corner(glow, 26)

local root = create("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Parent = window,
})
corner(root, 16)
stroke(root, C.stroke, 1, 0.9)
grad(root,
    ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(13, 15, 24)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(11, 13, 20)),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(20, 15, 34)),
    }), 118)

-- topbar -----------------------------------------------------------------
local topbar = create("Frame", {
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundTransparency = 1,
    Parent = root,
})
create("Frame", {
    Size = UDim2.new(1, -28, 0, 1),
    Position = UDim2.new(0, 14, 1, -1),
    BackgroundColor3 = C.stroke,
    BackgroundTransparency = 0.93,
    BorderSizePixel = 0,
    Parent = topbar,
})
local brand = create("Frame", {
    Size = UDim2.fromOffset(3, 18),
    Position = UDim2.fromOffset(18, 18),
    BackgroundColor3 = C.accent,
    BorderSizePixel = 0,
    Parent = topbar,
})
corner(brand, 2)
create("TextLabel", {
    Text = "OBSIDIAN",
    Font = Enum.Font.GothamBold, TextSize = 16,
    TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(160, 20),
    Position = UDim2.fromOffset(30, 10),
    Parent = topbar,
})
create("TextLabel", {
    Text = "Blox Fruits · Premium UI",
    Font = Enum.Font.Gotham, TextSize = 11,
    TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(220, 16),
    Position = UDim2.fromOffset(30, 29),
    Parent = topbar,
})

-- keybind pill
local pill = create("Frame", {
    Size = UDim2.fromOffset(24, 20),
    Position = UDim2.new(1, -54, 0.5, 0),
    AnchorPoint = Vector2.new(1, 0.5),
    BackgroundColor3 = C.card,
    Parent = topbar,
})
corner(pill, 6)
stroke(pill, C.accent, 1, 0.55)
create("TextLabel", {
    Text = "R", Font = Enum.Font.GothamBold, TextSize = 11,
    TextColor3 = C.accent, BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1), Parent = pill,
})

-- close button
local closeBtn = create("TextButton", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(1, -14, 0.5, 0),
    AnchorPoint = Vector2.new(1, 0.5),
    BackgroundColor3 = C.card, BackgroundTransparency = 0,
    Text = "×", Font = Enum.Font.GothamBold, TextSize = 18,
    TextColor3 = C.muted, AutoButtonColor = false,
    Parent = topbar,
})
corner(closeBtn, 8)
closeBtn.MouseEnter:Connect(function()
    TweenService:Create(closeBtn, TweenInfo.new(0.12), {TextColor3 = C.danger, BackgroundColor3 = Color3.fromRGB(42, 22, 30)}):Play()
end)
closeBtn.MouseLeave:Connect(function()
    TweenService:Create(closeBtn, TweenInfo.new(0.12), {TextColor3 = C.muted, BackgroundColor3 = C.card}):Play()
end)
closeBtn.MouseButton1Click:Connect(function()
    window.Visible = false
end)

-- sidebar ----------------------------------------------------------------
local sidebar = create("Frame", {
    Size = UDim2.new(0, 170, 1, -90),
    Position = UDim2.fromOffset(0, 54),
    BackgroundTransparency = 1,
    Parent = root,
})

-- content ----------------------------------------------------------------
local content = create("Frame", {
    Size = UDim2.new(1, -170, 1, -90),
    Position = UDim2.fromOffset(170, 54),
    BackgroundTransparency = 1,
    Parent = root,
})

local search = create("TextBox", {
    Size = UDim2.new(1, -28, 0, 34),
    Position = UDim2.fromOffset(14, 12),
    BackgroundColor3 = C.card2,
    Text = "", PlaceholderText = "Search controls…",
    Font = Enum.Font.Gotham, TextSize = 13,
    TextColor3 = C.text, PlaceholderColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false, ClipsDescendants = true,
    Parent = content,
})
corner(search, 9)
stroke(search, C.stroke, 1, 0.94)
create("UIPadding", {PaddingLeft = UDim.new(0, 12), Parent = search})

local scroll = create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -56),
    Position = UDim2.fromOffset(0, 56),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = C.accent,
    ScrollBarImageTransparency = 0.25,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    Parent = content,
})
create("UIPadding", {
    PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
    PaddingTop = UDim.new(0, 4),  PaddingBottom = UDim.new(0, 14),
    Parent = scroll,
})
create("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 6),
    Parent = scroll,
})

-- footer -----------------------------------------------------------------
local footer = create("Frame", {
    Size = UDim2.new(1, 0, 0, 36),
    Position = UDim2.new(0, 0, 1, -36),
    BackgroundTransparency = 1,
    Parent = root,
})
create("Frame", {
    Size = UDim2.new(1, -28, 0, 1),
    Position = UDim2.fromOffset(14, 0),
    BackgroundColor3 = C.stroke, BackgroundTransparency = 0.93,
    BorderSizePixel = 0, Parent = footer,
})
local dot = create("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.fromOffset(16, 15),
    BackgroundColor3 = C.ok, BorderSizePixel = 0, Parent = footer,
})
corner(dot, 3)
create("TextLabel", {
    Text = "Connected", Font = Enum.Font.Gotham, TextSize = 11,
    TextColor3 = C.muted, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left,
    Size = UDim2.fromOffset(120, 16), Position = UDim2.fromOffset(28, 10),
    Parent = footer,
})
create("TextLabel", {
    Text = "v2.4.1 · OBSIDIAN", Font = Enum.Font.Gotham, TextSize = 11,
    TextColor3 = C.muted, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Right,
    Size = UDim2.fromOffset(160, 16),
    Position = UDim2.new(1, -16, 0, 10),
    AnchorPoint = Vector2.new(1, 0),
    Parent = footer,
})

-- drag -------------------------------------------------------------------
do
    local dragging, dragStart, startPos = false, nil, nil
    topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = window.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - dragStart
            window.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- data -------------------------------------------------------------------
local TABS = {
    { name = "Combat", items = {
        { type = "header", text = "AIM" },
        { type = "toggle", text = "Aimbot", desc = "Smooth target lock, FOV clamped", on = true, key = "E" },
        { type = "slider", text = "FOV Radius", desc = "Degrees from crosshair", value = 90, min = 0, max = 360, suffix = "°" },
        { type = "slider", text = "Smoothing", desc = "Camera lerp factor", value = 0.35, min = 0, max = 1, suffix = "" },
        { type = "button", text = "Hitbox Priority", desc = "Target selection", value = "Head" },
        { type = "header", text = "COOLDOWN" },
        { type = "toggle", text = "Auto Ability", desc = "Cast on key press", on = false },
    }},
    { name = "Player", items = {
        { type = "header", text = "BODY" },
        { type = "toggle", text = "God Mode", desc = "Ignore incoming damage", on = true, key = "G" },
        { type = "slider", text = "Walk Speed", desc = "Studs per second", value = 16, min = 8, max = 200, suffix = "" },
        { type = "slider", text = "Jump Power", desc = "Jump force", value = 50, min = 50, max = 300, suffix = "" },
        { type = "header", text = "RECOVERY" },
        { type = "toggle", text = "Anti Ragdoll", desc = "Reset physics state", on = false },
        { type = "toggle", text = "Auto Heal", desc = "Regen below threshold", on = false },
    }},
    { name = "Farm", items = {
        { type = "header", text = "LOOT" },
        { type = "toggle", text = "Auto Farm", desc = "Clear nearby enemies", on = true, key = "F" },
        { type = "slider", text = "Farm Radius", desc = "Search range", value = 150, min = 10, max = 500, suffix = " st" },
        { type = "toggle", text = "Auto Collect", desc = "Pick up drops", on = true },
        { type = "button", text = "Auto Sell", desc = "Sell interval", value = "Every 60s" },
    }},
    { name = "Teleport", items = {
        { type = "header", text = "MOVEMENT" },
        { type = "toggle", text = "Teleport to Cursor", desc = "Jump to aim point", on = true },
        { type = "slider", text = "Jump Radius", desc = "Max distance", value = 400, min = 50, max = 1500, suffix = " st" },
        { type = "button", text = "Save Location", desc = "Store current position", value = "Slot 1" },
        { type = "button", text = "Teleport Island", desc = "Destination", value = "Random" },
    }},
    { name = "Visuals", items = {
        { type = "header", text = "OVERLAY" },
        { type = "toggle", text = "ESP", desc = "Highlight nearby players", on = true },
        { type = "slider", text = "ESP Distance", desc = "Render cutoff", value = 800, min = 100, max = 2000, suffix = " st" },
        { type = "toggle", text = "Tracers", desc = "Line from origin", on = true },
        { type = "toggle", text = "Name Tags", desc = "Show player names", on = true },
        { type = "toggle", text = "Team Check", desc = "Skip allies", on = false },
    }},
    { name = "Misc", items = {
        { type = "header", text = "SYSTEM" },
        { type = "toggle", text = "Anti AFK", desc = "Keep session alive", on = true },
        { type = "toggle", text = "FPS Booster", desc = "Trim effects", on = false },
        { type = "button", text = "Server Hop", desc = "Region", value = "SG" },
        { type = "toggle", text = "Hide UI", desc = "Toggle with keybind", on = false, key = "R" },
    }},
}

local draggingSlider = nil

local function fmt_value(v, def)
    local span = def.max - def.min
    local s
    if span <= 1 then
        s = string.format("%.2f", v)
    else
        s = string.format("%d", math.floor(v + 0.5))
    end
    return s .. (def.suffix or "")
end

-- row builders -----------------------------------------------------------
local function make_header(parent, def, order)
    return create("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        LayoutOrder = order,
        Parent = parent,
    }).Name = "Header" -- dummy; real build below
end

local function build_header(parent, def, order)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1, LayoutOrder = order, Parent = parent,
    })
    create("TextLabel", {
        Text = string.upper(def.text), Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = C.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1), Parent = row,
    })
    return row
end

local function build_toggle(parent, def, order)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1, LayoutOrder = order, Parent = parent,
    })
    row:SetAttribute("s", string.lower(def.text))

    create("TextLabel", {
        Text = def.text, Font = Enum.Font.GothamMedium, TextSize = 14,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -96, 0, 20), Position = UDim2.fromOffset(0, 6),
        Parent = row,
    })
    create("TextLabel", {
        Text = def.desc or "", Font = Enum.Font.Gotham, TextSize = 12,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.new(1, -96, 0, 16), Position = UDim2.fromOffset(0, 28),
        Parent = row,
    })

    if def.key then
        local badge = create("Frame", {
            Size = UDim2.fromOffset(22, 18),
            Position = UDim2.new(1, -58, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = C.card2, Parent = row,
        })
        corner(badge, 5)
        create("TextLabel", {
            Text = def.key, Font = Enum.Font.GothamBold, TextSize = 10,
            TextColor3 = C.muted, BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1), Parent = badge,
        })
    end

    local switch = create("Frame", {
        Size = UDim2.fromOffset(42, 24),
        Position = UDim2.new(1, -4, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = C.card, Parent = row,
    })
    corner(switch, 12)
    stroke(switch, C.stroke, 1, 0.9)

    local knob = create("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = C.muted, BorderSizePixel = 0, Parent = switch,
    })
    corner(knob, 9)

    local on = def.on and true or false
    local function paint(animate)
        local target = on
        local info = TweenInfo.new(animate and 0.15 or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(knob, info, {
            Position = target and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = target and C.accent or C.muted,
        }):Play()
        TweenService:Create(switch, info, {
            BackgroundColor3 = target and Color3.fromRGB(30, 24, 56) or C.card,
        }):Play()
        TweenService:Create(switch.UIStroke, info, {
            Transparency = target and 0.55 or 0.9,
            Color = target and C.accent or C.stroke,
        }):Play()
    end
    paint(false)

    local hit = create("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, Parent = row,
    })
    hit.MouseButton1Click:Connect(function()
        on = not on
        paint(true)
    end)
    return row
end

local function build_slider(parent, def, order)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1, LayoutOrder = order, Parent = parent,
    })
    row:SetAttribute("s", string.lower(def.text))

    create("TextLabel", {
        Text = def.text, Font = Enum.Font.GothamMedium, TextSize = 14,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -70, 0, 20), Position = UDim2.fromOffset(0, 4),
        Parent = row,
    })
    create("TextLabel", {
        Text = def.desc or "", Font = Enum.Font.Gotham, TextSize = 12,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.new(1, -70, 0, 16), Position = UDim2.fromOffset(0, 24),
        Parent = row,
    })
    local valueLabel = create("TextLabel", {
        Text = "", Font = Enum.Font.GothamBold, TextSize = 13,
        TextColor3 = C.accent, TextXAlignment = Enum.TextXAlignment.Right,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 20), Position = UDim2.new(1, 0, 0, 4),
        AnchorPoint = Vector2.new(1, 0), Parent = row,
    })

    local track = create("Frame", {
        Size = UDim2.new(1, 0, 0, 4),
        Position = UDim2.fromOffset(0, 48),
        BackgroundColor3 = C.card, BorderSizePixel = 0, Parent = row,
    })
    corner(track, 2)

    local fill = create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = track,
    })
    corner(fill, 2)
    grad(fill, ColorSequence.new(C.accent, C.accent2), 0)

    local knob = create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C.text, BorderSizePixel = 0, Parent = track,
    })
    corner(knob, 6)
    stroke(knob, C.accent, 2, 0)

    local initial = math.clamp((def.value - def.min) / math.max(def.max - def.min, 1e-6), 0, 1)

    local function set_alpha(alpha)
        alpha = math.clamp(alpha, 0, 1)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        local v = def.min + (def.max - def.min) * alpha
        valueLabel.Text = fmt_value(v, def)
    end
    set_alpha(initial)

    local hit = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 22),
        Position = UDim2.fromOffset(0, 38),
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        Parent = row,
    })

    local function alpha_from_x(x)
        local abs = track.AbsolutePosition.X
        local width = math.max(track.AbsoluteSize.X, 1)
        return (x - abs) / width
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = { track = track, set = set_alpha }
            set_alpha(alpha_from_x(input.Position.X))
        end
    end)

    return row
end

local function build_button(parent, def, order)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1, LayoutOrder = order, Parent = parent,
    })
    row:SetAttribute("s", string.lower(def.text))

    create("TextLabel", {
        Text = def.text, Font = Enum.Font.GothamMedium, TextSize = 14,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -160, 0, 20), Position = UDim2.fromOffset(0, 4),
        Parent = row,
    })
    create("TextLabel", {
        Text = def.desc or "", Font = Enum.Font.Gotham, TextSize = 12,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.new(1, -160, 0, 16), Position = UDim2.fromOffset(0, 24),
        Parent = row,
    })
    local btn = create("TextButton", {
        Size = UDim2.fromOffset(136, 28),
        Position = UDim2.new(1, -4, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = C.card2, Text = "",
        AutoButtonColor = false, Parent = row,
    })
    corner(btn, 8)
    stroke(btn, C.stroke, 1, 0.92)
    create("TextLabel", {
        Text = def.value or "—", Font = Enum.Font.GothamMedium, TextSize = 12,
        TextColor3 = C.text, BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0),
        Parent = btn,
    })
    create("TextLabel", {
        Text = "▾", Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = C.muted, BackgroundTransparency = 1,
        Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -14, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5), Parent = btn,
    })
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = C.card}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = C.card2}):Play()
    end)
    return row
end

-- tab rendering ----------------------------------------------------------
local tab_buttons = {}
local current_tab = 1

local function render_tab(index)
    for _, child in ipairs(scroll:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
    local def = TABS[index]
    if not def then return end
    local order = 0
    for _, item in ipairs(def.items) do
        order = order + 1
        if item.type == "header" then
            build_header(scroll, item, order)
        elseif item.type == "toggle" then
            build_toggle(scroll, item, order)
        elseif item.type == "slider" then
            build_slider(scroll, item, order)
        elseif item.type == "button" then
            build_button(scroll, item, order)
        end
    end
    scroll.CanvasPosition = Vector2.zero
end

local function select_tab(index)
    current_tab = index
    for i, b in ipairs(tab_buttons) do
        local on = (i == index)
        b.indicator.Visible = on
        TweenService:Create(b.label, TweenInfo.new(0.14), {
            TextColor3 = on and C.text or C.muted,
        }):Play()
        TweenService:Create(b.btn, TweenInfo.new(0.14), {
            BackgroundTransparency = on and 0 or 1,
            BackgroundColor3 = on and C.card or C.card2,
        }):Play()
    end
    render_tab(index)
end

-- build sidebar ----------------------------------------------------------
for i, def in ipairs(TABS) do
    local btn = create("TextButton", {
        Size = UDim2.new(1, -16, 0, 38),
        Position = UDim2.fromOffset(8, 8 + (i - 1) * 42),
        BackgroundColor3 = C.card2, BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, Parent = sidebar,
    })
    corner(btn, 9)

    local indicator = create("Frame", {
        Size = UDim2.fromOffset(3, 18),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
        Visible = false,
        Parent = btn,
    })
    corner(indicator, 2)

    local label = create("TextLabel", {
        Text = def.name, Font = Enum.Font.GothamMedium, TextSize = 13,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(14, 0),
        Parent = btn,
    })

    btn.MouseEnter:Connect(function()
        if current_tab ~= i then
            TweenService:Create(label, TweenInfo.new(0.12), {TextColor3 = C.text}):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if current_tab ~= i then
            TweenService:Create(label, TweenInfo.new(0.12), {TextColor3 = C.muted}):Play()
        end
    end)
    btn.MouseButton1Click:Connect(function()
        select_tab(i)
    end)

    tab_buttons[i] = { btn = btn, label = label, indicator = indicator }
end

-- search filter ----------------------------------------------------------
search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(search.Text or "")
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("Frame") then
            local tag = child:GetAttribute("s")
            if tag then
                child.Visible = (q == "" or string.find(tag, q, 1, true) ~= nil)
            end
        end
    end
end)

-- global slider drag -----------------------------------------------------
UserInputService.InputChanged:Connect(function(input)
    if not draggingSlider then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        local track = draggingSlider.track
        local abs = track.AbsolutePosition.X
        local width = math.max(track.AbsoluteSize.X, 1)
        draggingSlider.set((input.Position.X - abs) / width)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = nil
    end
end)

-- keybind R to reopen ----------------------------------------------------
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.R then
        window.Visible = not window.Visible
    end
end)

-- boot -------------------------------------------------------------------
select_tab(1)