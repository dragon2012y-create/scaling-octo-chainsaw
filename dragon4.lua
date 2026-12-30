---------------------------------------------------------------
-- โลกของเป๊ปซี่ (UI เขียนเอง ไม่ใช้ library)
-- มือถือ: แตะ 3 นิ้วพร้อมกัน 2 ครั้งเพื่อเปิด/ปิด UI
---------------------------------------------------------------
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local FONT = Enum.Font.Code
local TITLE = "โลกของเป๊ปซี่"
local COLORS = {
	Main = Color3.fromRGB(190, 30, 30),
	Background = Color3.fromRGB(24, 24, 24),
	Section = Color3.fromRGB(34, 34, 34),
	Stroke = Color3.fromRGB(70, 70, 70),
	Text = Color3.fromRGB(210, 210, 210),
	Off = Color3.fromRGB(45, 45, 45),
}

local Flags = {}        -- ค่าของทุก flag
local connections = {}  -- connection ทั้งหมด ไว้ตัดตอนปิดสคริปต์

local function getParent()
	if typeof(gethui) == "function" then
		local ok, result = pcall(gethui)
		if ok and result then
			return result
		end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function new(className, props, parent)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do
		obj[k] = v
	end
	if parent then
		obj.Parent = parent
	end
	return obj
end

local function makeLabel(parent, text, size, pos, align)
	return new("TextLabel", {
		Size = size,
		Position = pos or UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = COLORS.Text,
		Font = FONT,
		TextSize = 14,
		TextXAlignment = align or Enum.TextXAlignment.Left,
	}, parent)
end

---------------------------------------------------------------
-- โครงหน้าต่าง
---------------------------------------------------------------
local gui = new("ScreenGui", {
	Name = "PepsiWorldUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, getParent())

local main = new("Frame", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = isMobile and UDim2.new(0.92, 0, 0.8, 0) or UDim2.fromOffset(440, 480),
	BackgroundColor3 = COLORS.Background,
	BorderSizePixel = 0,
	Active = true,
}, gui)
new("UISizeConstraint", { MaxSize = Vector2.new(460, 560), MinSize = Vector2.new(260, 200) }, main)
new("UIStroke", { Color = COLORS.Main, Thickness = 2 }, main)

local titleBar = new("Frame", {
	Size = UDim2.new(1, 0, 0, 36),
	BackgroundColor3 = COLORS.Section,
	BorderSizePixel = 0,
}, main)
makeLabel(
	titleBar,
	TITLE .. "  |  ทั่วไป",
	UDim2.new(1, -100, 1, 0),
	UDim2.new(0, 10, 0, 0)
).TextColor3 = COLORS.Main

local closeButton = new("TextButton", {
	Size = UDim2.fromOffset(84, 26),
	Position = UDim2.new(1, -92, 0.5, -13),
	BackgroundColor3 = COLORS.Off,
	BorderSizePixel = 0,
	Text = "ปิดสคริปต์",
	TextColor3 = COLORS.Text,
	Font = FONT,
	TextSize = 12,
}, titleBar)

local content = new("ScrollingFrame", {
	Position = UDim2.new(0, 8, 0, 44),
	Size = UDim2.new(1, -16, 1, -52),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, main)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, content)

---------------------------------------------------------------
-- ตัวสร้างหมวด / แถว
---------------------------------------------------------------
local function newSection(title)
	local frame = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = COLORS.Section,
		BorderSizePixel = 0,
	}, content)
	new("UIStroke", { Color = COLORS.Stroke, Thickness = 1 }, frame)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 6),
		PaddingBottom = UDim.new(0, 8),
	}, frame)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
	local header = makeLabel(frame, title, UDim2.new(1, 0, 0, 22))
	header.TextColor3 = COLORS.Main
	header.TextSize = 15
	header.LayoutOrder = 0
	return { frame = frame, count = 0 }
end

local function newRow(sec, height, className)
	sec.count = sec.count + 1
	return new(className or "Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = sec.count,
	}, sec.frame)
end

---------------------------------------------------------------
-- Toggle
---------------------------------------------------------------
local function AddToggle(sec, opts)
	local state = opts.Value == true
	local cb = opts.Callback or function() end
	if opts.Flag then
		Flags[opts.Flag] = state
	end

	local row = newRow(sec, 30, "TextButton")
	makeLabel(row, opts.Name, UDim2.new(1, -30, 1, 0))
	local box = new("Frame", {
		Size = UDim2.fromOffset(20, 20),
		Position = UDim2.new(1, -20, 0.5, -10),
		BorderSizePixel = 0,
		BackgroundColor3 = state and COLORS.Main or COLORS.Off,
	}, row)

	row.Activated:Connect(function()
		state = not state
		box.BackgroundColor3 = state and COLORS.Main or COLORS.Off
		if opts.Flag then
			Flags[opts.Flag] = state
		end
		cb(state)
	end)
end

---------------------------------------------------------------
-- Slider (ลากหรือแตะได้ทั้งมือถือและ PC)
---------------------------------------------------------------
local function AddSlider(sec, opts)
	local min, max = opts.Min or 0, opts.Max or 100
	local mult = 10 ^ (opts.Precise or 0)
	local value = opts.Value or min
	local cb = opts.Callback or function() end
	local format = opts.Format or function(v)
		return opts.Name .. ": " .. tostring(v)
	end

	local row = newRow(sec, 52)
	local label = makeLabel(row, format(value), UDim2.new(1, 0, 0, 20))
	local bar = new("Frame", {
		Position = UDim2.new(0, 0, 0, 26),
		Size = UDim2.new(1, 0, 0, isMobile and 20 or 12),
		BackgroundColor3 = COLORS.Off,
		BorderSizePixel = 0,
		Active = true,
	}, row)
	local fill = new("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = COLORS.Main,
		BorderSizePixel = 0,
	}, bar)

	local function setValue(v, fire)
		v = math.clamp(v, min, max)
		v = math.floor(v * mult + 0.5) / mult
		local changed = v ~= value
		value = v
		local ratio = (max == min) and 0 or (v - min) / (max - min)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		label.Text = format(v)
		if opts.Flag then
			Flags[opts.Flag] = v
		end
		if fire and changed then
			cb(v)
		end
	end
	setValue(value, false)

	local dragging = false
	local function setFromInput(input)
		local width = bar.AbsoluteSize.X
		if width <= 0 then
			return
		end
		local ratio = math.clamp((input.Position.X - bar.AbsolutePosition.X) / width, 0, 1)
		setValue(min + ratio * (max - min), true)
	end

	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			content.ScrollingEnabled = false -- กันไม่ให้ลากแล้วหน้าเลื่อนไปด้วย
			setFromInput(input)
		end
	end)
	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			setFromInput(input)
		end
	end))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
			dragging = false
			content.ScrollingEnabled = true
		end
	end))
end

---------------------------------------------------------------
-- Button
---------------------------------------------------------------
local function AddButton(sec, opts)
	sec.count = sec.count + 1
	local btn = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = COLORS.Off,
		BorderSizePixel = 0,
		Text = opts.Name,
		TextColor3 = COLORS.Text,
		Font = FONT,
		TextSize = 14,
		LayoutOrder = sec.count,
	}, sec.frame)
	local cb = opts.Callback or function() end
	btn.Activated:Connect(cb)
end

---------------------------------------------------------------
-- หมวดและฟีเจอร์ (ชื่อ flag เหมือนเดิม)
---------------------------------------------------------------
local farming = newSection("การฟาร์ม")
AddToggle(farming, { Name = "ฟาร์ม EXP", Flag = "FarmingSection_EXPGrinder" })
AddToggle(farming, { Name = "สแปมท่า", Flag = "FarmingSection_TrickSpammer", Callback = print })
AddSlider(farming, { Name = "อัตราการทำท่า", Flag = "FarmingSection_TrickRate", Value = 0.15, Precise = 2, Min = 0, Max = 1 })
AddToggle(farming, { Name = "วาร์ปไปหาเหรียญ", Flag = "FarmingSection_TPCoins" })
AddToggle(farming, { Name = "เก็บเหรียญ", Flag = "FarmingSection_CollectCoins", Callback = print })
AddSlider(farming, {
	Name = "ระยะเก็บเหรียญ",
	Flag = "FarmingSection_CoinDistance",
	Value = 175,
	Min = 0,
	Max = 200,
	Format = function(v)
		if v == 0 then
			return "ระยะเก็บเหรียญ: ไม่จำกัด"
		end
		return "ระยะเก็บเหรียญ: " .. tostring(v)
	end,
})

local board = newSection("ควบคุมบอร์ด")
AddToggle(board, { Name = "กันล้ม (Ragdoll)", Flag = "BoardControlSection_AntiTripRagdoll", Callback = print })
AddToggle(board, { Name = "ไม่สึกหรอ", Flag = "BoardControlSection_NoWearTear" })
AddToggle(board, { Name = "ไม่มีคูลดาวน์ท่า", Flag = "BoardControlSection_NoTrickCooldown", Callback = print })
AddToggle(board, { Name = "ยืดเวลาคอมโบ", Flag = "BoardControlSection_ExtendComboTimeout" })
AddSlider(board, {
	Name = "ระยะยืดเวลาคอมโบ",
	Flag = "BoardControlSection_TimeoutExtension",
	Value = 3,
	Min = 0,
	Max = 20,
	Format = function(v)
		if v == 0 then
			return "เวลาคอมโบ: ไม่หมดเวลา"
		end
		return "เวลาคอมโบ: " .. tostring(v) .. " วินาที"
	end,
})

local misc = newSection("เบ็ดเตล็ด")
AddToggle(misc, { Name = "ปลดล็อกเกมพาส", Flag = "MiscSection_UnlockGamepasses", Callback = print })
AddToggle(misc, { Name = "แข่งอัตโนมัติ", Flag = "MiscSection_AutoCompete", Callback = print })
AddButton(misc, { Name = "ซ่อมบอร์ด", Callback = function() print("ซ่อมแล้ว") end })

local fun = newSection("ตกแต่งสนุกๆ")
AddToggle(fun, { Name = "ราก็อดลอยตัว", Flag = "FunSection_AssumesFlight" })
AddToggle(fun, { Name = "ราก็อดเมื่อชนผู้เล่น", Flag = "FunSection_RagdollOnPlayerCollision" })
AddToggle(fun, { Name = "ลุกขึ้นเมื่อหยุดนิ่ง", Flag = "FunSection_UnRagdollWhenMotionless" })
AddToggle(fun, { Name = "ยืดระยะเวลาราก็อด", Flag = "FunSection_ExtendRagdollDuration" })
AddSlider(fun, {
	Name = "ระยะยืดราก็อด",
	Flag = "FunSection_RagdollExtension",
	Value = 4,
	Min = 0,
	Max = 60,
	Format = function(v)
		if v == 0 then
			return "ระยะยืดราก็อด: ไม่จำกัด"
		end
		return "ระยะยืดราก็อด: " .. tostring(v) .. " วินาที"
	end,
})

---------------------------------------------------------------
-- ปิดสคริปต์
---------------------------------------------------------------
local function shutdown()
	for _, c in ipairs(connections) do
		c:Disconnect()
	end
	gui:Destroy()
end
closeButton.Activated:Connect(shutdown)

---------------------------------------------------------------
-- เปิด/ปิด UI: แตะ 3 นิ้วพร้อมกัน 2 ครั้ง
-- 2 นิ้วหรือ 4 นิ้วขึ้นไปจะไม่นับ
-- นิ้วที่ลากจอย (เดิน) อยู่ก่อนแล้วจะไม่ถูกนับรวม จึงแตะ 3 นิ้วตอนเดินได้
---------------------------------------------------------------
local TRIPLE_WINDOW = 0.2     -- นิ้วทั้ง 3 ต้องลงภายในกี่วินาที
local TAP_MAX_TIME = 0.35     -- นิ้วต้องยกขึ้นภายในกี่วินาทีถึงนับว่าแตะ
local TAP_MAX_MOVE = 20       -- เลื่อนได้ไม่เกินกี่พิกเซล
local DOUBLE_TAP_GAP = 0.5    -- เวลาสูงสุดระหว่างการแตะ 3 นิ้วสองครั้ง

local touchRecs = {}
local currentGroup = nil
local lastTripleTap = -math.huge

local function evaluateGroup(g)
	g.done = true
	if #g.members ~= 3 then
		return
	end
	for _, rec in ipairs(g.members) do
		if rec.moved or (rec.endTime - rec.start) > TAP_MAX_TIME then
			return
		end
	end
	local now = os.clock()
	if now - lastTripleTap <= DOUBLE_TAP_GAP then
		lastTripleTap = -math.huge
		gui.Enabled = not gui.Enabled
	else
		lastTripleTap = now
	end
end

table.insert(connections, UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local t = os.clock()
	if not currentGroup or currentGroup.done or (t - currentGroup.startTime) > TRIPLE_WINDOW then
		currentGroup = { startTime = t, members = {}, ended = 0, done = false }
	end
	local rec = {
		start = t,
		startPos = input.Position,
		moved = false,
		endTime = nil,
		group = currentGroup,
	}
	table.insert(currentGroup.members, rec)
	touchRecs[input] = rec
end))

table.insert(connections, UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local rec = touchRecs[input]
	if rec and not rec.moved and (input.Position - rec.startPos).Magnitude > TAP_MAX_MOVE then
		rec.moved = true
	end
end))

table.insert(connections, UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local rec = touchRecs[input]
	if not rec then
		return
	end
	touchRecs[input] = nil
	rec.endTime = os.clock()
	local g = rec.group
	g.ended = g.ended + 1
	if g.ended == #g.members and not g.done then
		evaluateGroup(g)
	end
end))
