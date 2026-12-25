-- Blox Fruits menu v2: CHỈ GIAO DIỆN. RightShift hoặc nút "BF" để ẩn/hiện.
-- Chạy phía client: executor, hoặc LocalScript trong StarterPlayerScripts.

local function notify(text)
	print("[BF Menu] " .. text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = "BF Menu", Text = text, Duration = 8 })
	end)
end

local function main()
	if not game:IsLoaded() then game.Loaded:Wait() end

	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local player = Players.LocalPlayer
	if not player then
		error("không có LocalPlayer: script đang chạy phía server")
	end

	local rgb = Color3.fromRGB
	local C = {
		bg = rgb(11, 17, 30), panel = rgb(18, 27, 45), card = rgb(25, 36, 58),
		gold = rgb(245, 190, 75), goldLight = rgb(255, 226, 150),
		text = rgb(242, 244, 250), dim = rgb(135, 150, 178), off = rgb(52, 65, 94),
		white = rgb(255, 255, 255), black = rgb(0, 0, 0),
	}

	local function make(class, props, parent)
		local obj = Instance.new(class)
		if obj:IsA("GuiObject") then obj.BorderSizePixel = 0 end
		for k, v in pairs(props) do obj[k] = v end
		obj.Parent = parent
		return obj
	end
	local function round(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
	local function stroke(o, color, alpha)
		make("UIStroke", { Color = color, Transparency = alpha, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
	end
	local function gradient(o, a, b, angle)
		make("UIGradient", { Color = ColorSequence.new(a, b), Rotation = angle }, o)
	end
	local function tween(o, props, time)
		TweenService:Create(o, TweenInfo.new(time or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
	end
	local function text(parent, value, x, y, w, h, size, color, font)
		return make("TextLabel", {
			BackgroundTransparency = 1, Text = value, TextSize = size, TextColor3 = color,
			Font = font or Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		}, parent)
	end
	local function button(parent, props)
		props.AutoButtonColor = false
		props.Text = props.Text or ""
		props.Font = props.Font or Enum.Font.GothamBold
		props.TextSize = props.TextSize or 13
		props.TextColor3 = props.TextColor3 or C.text
		return make("TextButton", props, parent)
	end

	-- Chọn nơi chứa GUI: thử lần lượt, nơi nào gán được thì dùng
	local gui = Instance.new("ScreenGui")
	gui.Name = "BFMenuV2"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 999999 -- nằm trên màn hình chọn phe và HUD của game
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local getters = {
		function() return gethui() end,
		function() return game:GetService("CoreGui") end,
		function() return player:WaitForChild("PlayerGui", 10) end,
	}
	for _, get in ipairs(getters) do
		local ok, target = pcall(get)
		if ok and target then
			local attached = pcall(function()
				for _, name in ipairs({ "BFMenuV2", "BloxFruitsMenuUI" }) do
					local old = target:FindFirstChild(name)
					if old then old:Destroy() end
				end
				gui.Parent = target
			end)
			if attached and gui.Parent then break end
		end
	end
	if not gui.Parent then error("không gắn được ScreenGui vào đâu") end

	local W, H = 560, 350
	local window = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.white, Active = true,
	}, gui)
	round(window, 16)
	gradient(window, C.panel, C.bg, 60)
	stroke(window, C.gold, 0.45)

	local scale = make("UIScale", {}, window)
	local fitted = 1
	local function fit()
		local s = gui.AbsoluteSize
		if s.X > 100 and s.Y > 100 then
			fitted = math.min(1, (s.X - 24) / W, (s.Y - 24) / H)
			scale.Scale = fitted
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()

	-- Thanh tiêu đề
	local header = make("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, Active = true }, window)
	local logo = make("Frame", { Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = C.white }, header)
	round(logo, 10)
	gradient(logo, C.goldLight, C.gold, 90)
	local logoText = text(logo, "BF", 0, 0, 36, 36, 14, C.bg, Enum.Font.GothamBlack)
	logoText.TextXAlignment = Enum.TextXAlignment.Center
	text(header, "Blox Fruits", 60, 12, 250, 20, 18, C.text, Enum.Font.GothamBlack)
	text(header, "Bản giao diện, chưa có tính năng", 60, 32, 300, 16, 12, C.dim)
	local close = button(header, { Position = UDim2.new(1, -44, 0, 15), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = C.card, Text = "X" })
	round(close, 15)
	make("Frame", { Position = UDim2.fromOffset(14, 58), Size = UDim2.new(1, -28, 0, 1), BackgroundColor3 = C.gold, BackgroundTransparency = 0.75 }, window)

	local sidebar = make("Frame", { Position = UDim2.fromOffset(12, 70), Size = UDim2.fromOffset(132, H - 82), BackgroundTransparency = 1 }, window)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)
	local content = make("Frame", { Position = UDim2.fromOffset(156, 70), Size = UDim2.fromOffset(W - 168, H - 82), BackgroundTransparency = 1 }, window)

	local tabs, tabCount = {}, 0
	local function select(name)
		for n, tab in pairs(tabs) do
			local on = n == name
			tab.page.Visible = on
			tween(tab.button, { BackgroundTransparency = on and 0 or 1, TextColor3 = on and C.goldLight or C.dim })
			tween(tab.mark, { BackgroundTransparency = on and 0 or 1 })
		end
	end
	local function addTab(name)
		tabCount = tabCount + 1
		local b = button(sidebar, { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.card, BackgroundTransparency = 1, Text = name, TextColor3 = C.dim, LayoutOrder = tabCount })
		round(b, 9)
		local mark = make("Frame", { Position = UDim2.fromOffset(0, 9), Size = UDim2.fromOffset(3, 18), BackgroundColor3 = C.gold, BackgroundTransparency = 1 }, b)
		round(mark, 2)
		local page = make("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = C.gold,
		}, content)
		make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)
		make("UIPadding", { PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 9), PaddingTop = UDim.new(0, 1), PaddingBottom = UDim.new(0, 1) }, page)
		tabs[name] = { button = b, mark = mark, page = page }
		b.Activated:Connect(function() select(name) end)
		return page
	end

	local function card(page, height)
		local c = make("Frame", { Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = C.card, LayoutOrder = #page:GetChildren() }, page)
		round(c, 11)
		stroke(c, C.white, 0.92)
		return c
	end

	local function toggle(page, title, hint)
		local c = card(page, 52)
		text(c, title, 14, 9, 280, 18, 14, C.text, Enum.Font.GothamBold)
		text(c, hint, 14, 28, 290, 15, 11, C.dim)
		local track = button(c, { Position = UDim2.new(1, -58, 0, 14), Size = UDim2.fromOffset(44, 24), BackgroundColor3 = C.off })
		round(track, 12)
		local knob = make("Frame", { Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.white }, track)
		round(knob, 9)
		local on = false
		track.Activated:Connect(function()
			on = not on
			tween(track, { BackgroundColor3 = on and C.gold or C.off })
			tween(knob, { Position = UDim2.fromOffset(on and 23 or 3, 3) })
		end)
	end

	local function action(page, title)
		local b = button(page, { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.white, Text = title, TextColor3 = C.bg, LayoutOrder = #page:GetChildren() })
		round(b, 11)
		gradient(b, C.goldLight, C.gold, 90)
		b.Activated:Connect(function() notify(title .. ": chưa có tính năng") end)
	end

	local drag, dragInput, dragPage
	local function isPress(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end

	local function slider(page, title, lo, hi, value)
		local c = card(page, 60)
		text(c, title, 14, 9, 260, 18, 14, C.text, Enum.Font.GothamBold)
		local out = text(c, tostring(value), 0, 9, 60, 18, 13, C.gold, Enum.Font.GothamBold)
		out.Position = UDim2.new(1, -74, 0, 9)
		out.TextXAlignment = Enum.TextXAlignment.Right
		local hit = button(c, { Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -28, 0, 22), BackgroundTransparency = 1 })
		local bar = make("Frame", { Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = C.off }, hit)
		round(bar, 3)
		local fill = make("Frame", { Size = UDim2.fromScale((value - lo) / (hi - lo), 1), BackgroundColor3 = C.gold }, bar)
		round(fill, 3)
		local function update(pos)
			if bar.AbsoluteSize.X <= 0 then return end
			local a = math.clamp((pos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			fill.Size = UDim2.fromScale(a, 1)
			out.Text = tostring(math.floor(lo + (hi - lo) * a + 0.5))
		end
		hit.InputBegan:Connect(function(i)
			if isPress(i) then
				drag, dragInput, dragPage = update, i, page
				page.ScrollingEnabled = false
				update(i.Position)
			end
		end)
	end

	local farm = addTab("Farm")
	toggle(farm, "Auto farm level", "Đánh quái theo cấp hiện tại")
	toggle(farm, "Auto farm mastery", "Luyện độ thành thạo vũ khí")
	toggle(farm, "Auto nhiệm vụ", "Nhận nhiệm vụ phù hợp")
	slider(farm, "Khoảng cách đánh", 5, 60, 20)
	local fruit = addTab("Trái ác quỷ")
	toggle(fruit, "ESP trái ác quỷ", "Đánh dấu trái trên bản đồ")
	toggle(fruit, "Tự cất trái", "Đưa trái vào kho")
	action(fruit, "Random trái")
	local travel = addTab("Dịch chuyển")
	for i = 1, 3 do action(travel, "Đến Sea " .. i) end
	local stats = addTab("Chỉ số")
	toggle(stats, "Cộng Melee", "Tự cộng điểm cận chiến")
	toggle(stats, "Cộng Defense", "Tự cộng điểm phòng thủ")
	toggle(stats, "Cộng Sword", "Tự cộng điểm kiếm")
	local settings = addTab("Cài đặt")
	toggle(settings, "Chống AFK", "Giữ kết nối khi treo máy")
	slider(settings, "Số điểm mỗi lần cộng", 1, 100, 3)
	select("Farm")

	local open = button(gui, { Position = UDim2.new(0, 14, 0.5, -26), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = C.white, Text = "BF", TextColor3 = C.bg, Font = Enum.Font.GothamBlack, TextSize = 17 })
	round(open, 26)
	gradient(open, C.goldLight, C.gold, 90)
	stroke(open, C.black, 0.5)

	local function toggleWindow()
		window.Visible = not window.Visible
		if window.Visible then
			scale.Scale = fitted * 0.92
			tween(scale, { Scale = fitted }, 0.3)
		end
	end
	open.Activated:Connect(toggleWindow)
	close.Activated:Connect(toggleWindow)

	header.InputBegan:Connect(function(i)
		if not isPress(i) then return end
		local from, start = i.Position, window.Position
		drag, dragInput = function(pos)
			local d = pos - from
			window.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
		end, i
	end)

	local connections = {
		UserInputService.InputChanged:Connect(function(i)
			if drag and (i == dragInput or (i.UserInputType == Enum.UserInputType.MouseMovement
				and dragInput.UserInputType == Enum.UserInputType.MouseButton1)) then
				drag(i.Position)
			end
		end),
		UserInputService.InputEnded:Connect(function(i)
			if drag and (i == dragInput or (i.UserInputType == Enum.UserInputType.MouseButton1
				and dragInput.UserInputType == Enum.UserInputType.MouseButton1)) then
				drag = nil
				if dragPage then dragPage.ScrollingEnabled = true end
				dragPage = nil
			end
		end),
		UserInputService.InputBegan:Connect(function(i, processed)
			if not processed and i.KeyCode == Enum.KeyCode.RightShift then toggleWindow() end
		end),
	}
	gui.Destroying:Connect(function()
		for _, c in ipairs(connections) do c:Disconnect() end
	end)

	scale.Scale = fitted * 0.92
	tween(scale, { Scale = fitted }, 0.35)
	notify("Menu đã tải. Bấm nút BF để ẩn/hiện.")
end

local ok, err = xpcall(main, debug.traceback)
if not ok then
	warn("[BF Menu] " .. tostring(err))
	notify("Lỗi: " .. tostring(err):sub(1, 180))
end
