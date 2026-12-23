local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local ContentProvider = game:GetService("ContentProvider")

local LOGO_ASSET = "rbxthumb://type=Asset&id=93412362723378&w=150&h=150"

local player = Players.LocalPlayer

local BLACK = Color3.fromRGB(0, 0, 0)
local EDGE = Color3.fromRGB(12, 12, 12)
local DARK = Color3.fromRGB(20, 20, 20)
local BASE = Color3.fromRGB(24, 24, 24)
local RAISED = Color3.fromRGB(30, 30, 30)
local LINE = Color3.fromRGB(56, 56, 56)
local WHITE = Color3.fromRGB(255, 255, 255)
local ACCENT = Color3.fromRGB(225, 58, 81)

local Library = {}
Library.__index = Library
local Page = {}
Page.__index = Page
local Multi = {}
Multi.__index = Multi
local Section = {}
Section.__index = Section

local function new(class, props)
	local object = Instance.new(class)
	local parent = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function frame(parent, props)
	props.Parent = parent
	props.BorderSizePixel = props.BorderSizePixel or 0
	return new("Frame", props)
end

local function bordered(parent, fill, border, props)
	props = props or {}
	props.BackgroundColor3 = fill
	props.BorderColor3 = border
	props.BorderSizePixel = 1
	props.BorderMode = "Inset"
	props.Size = props.Size or UDim2.new(1, 0, 1, 0)
	return frame(parent, props)
end

local function gradient(parent)
	new("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(199, 191, 204), WHITE),
		Rotation = 90,
		Parent = parent,
	})
end

local function panel(parent, props)
	local outer = bordered(parent, BASE, EDGE, props)
	local inner = bordered(outer, BASE, LINE, { ZIndex = outer.ZIndex })
	local fill = frame(inner, { BackgroundColor3 = RAISED, Size = UDim2.new(1, 0, 1, 0), ZIndex = outer.ZIndex })
	gradient(fill)
	return outer, fill
end

local function list(parent, padding, direction)
	new("UIListLayout", {
		Padding = UDim.new(0, padding),
		FillDirection = direction or "Vertical",
		SortOrder = "LayoutOrder",
		Parent = parent,
	})
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local logoCache = {}

local function loadLogo(image, source)
	if logoCache[source] then
		image.Image = logoCache[source]
		return
	end
	task.spawn(function()
		local function try(url)
			image.Image = url
			pcall(function() ContentProvider:PreloadAsync({ image }) end)
			local started = os.clock()
			while not image.IsLoaded and os.clock() - started < 3 do
				task.wait(0.1)
			end
			if image.IsLoaded then
				logoCache[source] = url
			end
			return image.IsLoaded
		end

		if try(source) then return end

		local id = string.match(source, "[?&]id=(%d+)") or string.match(source, "(%d+)$")
		if id then
			if try("rbxassetid://" .. id) then return end

			-- A Decal ID is not an image ID: read the real texture out of the decal.
			-- GetObjects is not available to normal game scripts, so it is wrapped in pcall.
			local ok, texture = pcall(function()
				return game:GetObjects("rbxassetid://" .. id)[1].Texture
			end)
			if ok and try(texture) then return end

			if try("rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420") then return end
		end

		image.Image = source
		warn("[Paw.hub] logo did not load: " .. source .. " (check the asset is an approved image)")
	end)
end

function Library:connect(signal, fn)
	local connection = signal:Connect(fn)
	table.insert(self.connections, connection)
	return connection
end

function Library:paint(fn)
	table.insert(self.painters, fn)
	fn(self.accent)
	return fn
end

local function forget(array, value)
	local index = table.find(array, value)
	if index then table.remove(array, index) end
end

function Library:label(parent, text, props)
	props = props or {}
	props.Parent = parent
	props.Text = text
	props.BackgroundTransparency = 1
	props.Font = self.font
	props.TextSize = self.textsize
	props.TextColor3 = props.TextColor3 or WHITE
	props.TextStrokeTransparency = 0
	props.TextXAlignment = props.TextXAlignment or "Left"
	props.Size = props.Size or UDim2.new(1, 0, 1, 0)
	local class = props.ClassName or "TextLabel"
	props.ClassName = nil
	local label = new(class, props)
	table.insert(self.texts, label)
	return label
end

local function hitbox(parent, zindex)
	return new("TextButton", {
		Parent = parent,
		Text = "",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = zindex or 3,
	})
end

-- One shared pair of input listeners serves every draggable element
function Library:drag(target, onStart, onMove)
	self:connect(target.InputBegan, function(input)
		if isPress(input) then
			self.active = { input = input, move = onMove }
			onStart(input)
		end
	end)
end

function Library:trackdrag()
	self:connect(UserInputService.InputChanged, function(input)
		local active = self.active
		if not active or not isMove(input) then return end
		-- on touch screens, ignore other fingers
		if input.UserInputType == Enum.UserInputType.Touch and input ~= active.input then return end
		active.move(input)
	end)
	self:connect(UserInputService.InputEnded, function(input)
		local active = self.active
		if not active or not isPress(input) then return end
		if input.UserInputType == Enum.UserInputType.Touch and input ~= active.input then return end
		self.active = nil
	end)
end

function Library:closepopups(except)
	for _, popup in ipairs(self.popups) do
		if popup.holder ~= except then
			popup.close()
		end
	end
end

function Library.new(a, b)
	local props = (a == Library and b) or a or {}
	local logo = nil
	if props.logo ~= false then
		logo = type(props.logo) == "string" and props.logo or LOGO_ASSET
	end
	local self = setmetatable({
		name = props.name or "Paw.hub",
		accent = props.accent or props.color or ACCENT,
		font = props.font or "RobotoMono",
		textsize = props.textsize or 12,
		key = props.key or Enum.KeyCode.RightShift,
		storage = props.storage,
		open = true,
		logo = logo,
		connections = {}, painters = {}, texts = {}, pages = {}, popups = {}, flags = {},
	}, Library)

	self.screen = new("ScreenGui", {
		Name = "Paw.hub",
		DisplayOrder = 100,
		ResetOnSpawn = false,
		ZIndexBehavior = "Global",
		Parent = player:WaitForChild("PlayerGui"),
	})

	local outline = bordered(self.screen, self.accent, EDGE, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 500, 0, 606),
	})
	self.outline = outline
	self:trackdrag()
	self:paint(function(c) outline.BackgroundColor3 = c end)

	local black = bordered(outline, BLACK, EDGE, { Position = UDim2.new(0, 2, 0, 2), Size = UDim2.new(1, -4, 1, -4) })
	local back = bordered(black, DARK, LINE)
	local titlebar = frame(back, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20) })
	if self.logo then
		local image = new("ImageLabel", {
			Parent = titlebar,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 5, 0.5, -1),
			Size = UDim2.new(0, 16, 0, 16),
			ScaleType = Enum.ScaleType.Fit,
			ImageColor3 = WHITE,
			ImageTransparency = 0,
			ZIndex = 5,
		})
		loadLogo(image, self.logo)
	end
	self:label(titlebar, self.name, { Position = UDim2.new(0, self.logo and 27 or 6, 0, 0) })

	local main = bordered(back, DARK, LINE, { Position = UDim2.new(0, 5, 0, 20), Size = UDim2.new(1, -10, 1, -25) })
	self.tabbar = frame(main, {
		BackgroundTransparency = 1, ZIndex = 2,
		Position = UDim2.new(0, 3, 0, 3), Size = UDim2.new(1, -6, 0, 21),
	})
	list(self.tabbar, 2, "Horizontal")
	self.body = bordered(main, DARK, LINE, { Position = UDim2.new(0, 3, 0, 23), Size = UDim2.new(1, -6, 1, -26) })

	local from, start
	self:drag(titlebar, function(input)
		from, start = input.Position, outline.Position
	end, function(input)
		local d = input.Position - from
		outline.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
	end)

	local open, busy, saved = true, false, outline.Position
	self:connect(UserInputService.InputBegan, function(input, processed)
		if processed or busy or input.KeyCode ~= self.key then return end
		busy = true
		if open then
			saved = outline.Position
			self:closepopups()
		else
			outline.Visible = true
		end
		open = not open
		self.open = open
		local goal = open and saved or UDim2.new(saved.X.Scale, saved.X.Offset, 1.6, 0)
		TweenService:Create(outline, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { Position = goal }):Play()
		task.delay(0.4, function()
			outline.Visible = open
			busy = false
		end)
	end)

	if props.watermark ~= false then
		self.mark = self:watermark({ text = type(props.watermark) == "string" and props.watermark or self.name })
	end

	return self
end

function Library:destroy()
	if self.destroyed then return end
	self.destroyed = true
	self.active = nil
	for _, connection in ipairs(self.connections) do
		connection:Disconnect()
	end
	self.screen:Destroy()
end

function Library:settheme(a, b)
	local color = b or a
	self.accent = color
	for _, fn in ipairs(self.painters) do
		fn(color)
	end
end

function Library:setkey(key) self.key = key end

function Library:setfont(font)
	self.font = font
	for _, label in ipairs(self.texts) do label.Font = font end
end

function Library:settextsize(size)
	self.textsize = size
	for _, label in ipairs(self.texts) do label.TextSize = size end
end

local SIDES = {
	topleft = { Vector2.new(0, 0), UDim2.new(0, 10, 0, 10) },
	topright = { Vector2.new(1, 0), UDim2.new(1, -10, 0, 10) },
	bottomleft = { Vector2.new(0, 1), UDim2.new(0, 10, 1, -10) },
	bottomright = { Vector2.new(1, 1), UDim2.new(1, -10, 1, -10) },
}

function Library:watermark(props)
	props = props or {}
	local mark = { text = props.text or self.name, live = true }

	local outline = bordered(self.screen, self.accent, EDGE, {
		AnchorPoint = SIDES.topright[1], Position = SIDES.topright[2],
		Size = UDim2.new(0, 200, 0, 28), ZIndex = 50,
	})
	self:paint(function(c) outline.BackgroundColor3 = c end)
	local black = bordered(outline, BLACK, EDGE, { Position = UDim2.new(0, 2, 0, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 51 })
	local inner = bordered(black, DARK, LINE, { ZIndex = 52 })
	if self.logo then
		local image = new("ImageLabel", {
			Parent = inner,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, -1),
			Size = UDim2.new(0, 14, 0, 14),
			ScaleType = Enum.ScaleType.Fit,
			ImageColor3 = WHITE,
			ImageTransparency = 0,
			ZIndex = 53,
		})
		loadLogo(image, self.logo)
	end
	local label = self:label(inner, mark.text, { Position = UDim2.new(0, self.logo and 27 or 8, 0, 0), ZIndex = 53 })

	self:connect(label:GetPropertyChangedSignal("TextBounds"), function()
		outline.Size = UDim2.new(0, label.TextBounds.X + (self.logo and 35 or 16), 0, 28)
	end)

	local wmFrom, wmStart, wmDragging
	self:drag(hitbox(inner, 54), function(input)
		if not self.open then
			wmDragging = false
			return
		end
		wmDragging = true
		wmFrom, wmStart = input.Position, outline.Position
	end, function(input)
		if not wmDragging or not self.open then return end
		local d = input.Position - wmFrom
		outline.Position = UDim2.new(wmStart.X.Scale, wmStart.X.Offset + d.X, wmStart.Y.Scale, wmStart.Y.Offset + d.Y)
	end)

	function mark:set(text)
		self.live = false
		label.Text = text
	end

	function mark:update(content)
		local keys, parts = {}, {}
		for key in pairs(content) do table.insert(keys, key) end
		table.sort(keys)
		for _, key in ipairs(keys) do table.insert(parts, key .. ": " .. tostring(content[key])) end
		self:set(table.concat(parts, "  "))
	end

	function mark:updateside(side)
		local data = SIDES[(string.gsub(string.lower(side), "%s", ""))]
		if data then
			outline.AnchorPoint, outline.Position = data[1], data[2]
		end
	end

	function mark:toggle(state)
		outline.Visible = state
	end

	local frames, elapsed = 0, 0
	self:connect(RunService.RenderStepped, function(dt)
		frames += 1
		elapsed += dt
		if elapsed < 0.5 or not mark.live then return end
		local ok, ping = pcall(function()
			return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		label.Text = string.format("%s | %d fps | %d ms | %s",
			mark.text, math.floor(frames / elapsed + 0.5), ok and math.floor(ping) or 0, os.date("%H:%M:%S"))
		frames, elapsed = 0, 0
	end)

	return mark
end

function Library:notify(props)
	if not self.toasts then
		self.toasts = frame(self.screen, {
			BackgroundTransparency = 1, Position = UDim2.new(0, 20, 0.45, 0), Size = UDim2.new(0, 280, 0.5, 0),
		})
		list(self.toasts, 8)
	end
	self.order = (self.order or 0) + 1
	local description = props.description or props.Description or ""
	local lines = math.max(1, math.ceil(#description / 36))
	local slot = frame(self.toasts, {
		BackgroundTransparency = 1, LayoutOrder = self.order,
		Size = UDim2.new(1, 0, 0, 30 + lines * (self.textsize + 3)),
	})
	local card = bordered(slot, DARK, LINE, { Position = UDim2.new(-1.2, 0, 0, 0), ZIndex = 60 })
	local strip = frame(card, { Size = UDim2.new(0, 2, 1, 0), BackgroundColor3 = self.accent, ZIndex = 61 })
	local painter = self:paint(function(c) strip.BackgroundColor3 = c end)
	local title = self:label(card, props.title or props.Title or self.name, {
		Position = UDim2.new(0, 10, 0, 3), Size = UDim2.new(1, -14, 0, 20), ZIndex = 61,
	})
	local body = self:label(card, description, {
		Position = UDim2.new(0, 10, 0, 24), Size = UDim2.new(1, -14, 1, -28), ZIndex = 61,
		TextWrapped = true, TextYAlignment = "Top",
	})
	TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Sine), { Position = UDim2.new(0, 0, 0, 0) }):Play()
	task.delay(props.duration or props.Duration or 5, function()
		TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Sine), { Position = UDim2.new(-1.2, 0, 0, 0) }):Play()
		task.wait(0.35)
		slot:Destroy()
		forget(self.painters, painter)
		forget(self.texts, title)
		forget(self.texts, body)
	end)
end

function Library:loader(props)
	local outline = bordered(self.screen, self.accent, EDGE, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 300, 0, 92), ZIndex = 80,
	})
	local back = bordered(outline, DARK, LINE, { Position = UDim2.new(0, 2, 0, 2), Size = UDim2.new(1, -4, 1, -4), ZIndex = 81 })
	local function line(text, y, color)
		self:label(back, text, {
			Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, 20),
			TextXAlignment = "Center", TextColor3 = color, ZIndex = 82,
		})
	end
	line(props.name or "Loader", 0, self.accent)
	line("Script: " .. (props.scriptname or "Universal"), 18)

	self.outline.Visible = false
	for index, item in ipairs({ { "login", props.login }, { "close", props.close } }) do
		local box = panel(back, {
			Position = UDim2.new(0.25, 0, 0, 20 + index * 22), Size = UDim2.new(0.5, 0, 0, 20), ZIndex = 82,
		})
		self:label(box, item[1], { TextXAlignment = "Center", ZIndex = 83 })
		self:connect(hitbox(box, 84).MouseButton1Click, function()
			outline:Destroy()
			self.outline.Visible = item[1] == "login"
			if item[2] then item[2]() end
		end)
	end
end

local function tabButton(window, bar, name, width)
	local holder = bordered(bar, DARK, EDGE, { Size = UDim2.new(0, width, 1, 0), ZIndex = 2 })
	holder.LayoutOrder = #bar:GetChildren()
	local face = bordered(holder, BASE, LINE, { ZIndex = 2 })
	window:label(face, name, { TextXAlignment = "Center", ZIndex = 3 })
	return face, hitbox(holder, 4)
end

local function addTab(window, group, bar, name, width, content)
	local face, click = tabButton(window, bar, name, width)
	local tab = { face = face, content = content }
	table.insert(group, tab)
	function tab.select()
		window:closepopups()
		for _, other in ipairs(group) do
			other.content.Visible = other == tab
			other.face.BackgroundColor3 = other == tab and DARK or BASE
		end
	end
	window:connect(click.MouseButton1Click, tab.select)
	content.Visible = false
	if #group == 1 then tab.select() end
	return tab
end

function Library:page(props)
	local holder = frame(self.body, {
		BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 10), Size = UDim2.new(1, -20, 1, -20),
	})
	local page = setmetatable({ window = self }, Page)
	for side, x in pairs({ left = 0, right = 1 }) do
		page[side] = new("ScrollingFrame", {
			Parent = holder, BackgroundTransparency = 1, BorderSizePixel = 0,
			AnchorPoint = Vector2.new(x, 0), Position = UDim2.new(x, 0, 0, 0), Size = UDim2.new(0.5, -5, 1, 0),
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = "Y", ScrollBarThickness = 0,
		})
		list(page[side], 10)
	end
	page.tab = addTab(self, self.pages, self.tabbar, props.name or "page", 75, holder)
	return page
end

function Page:openpage()
	self.tab.select()
end

local function sectionShell(page, props)
	local window = page.window
	local column = page[string.lower(props.side or "left")]
	local holder = bordered(column, BASE, LINE, { Size = UDim2.new(1, 0, 0, props.size or 200) })
	holder.LayoutOrder = #column:GetChildren()
	local outline = bordered(holder, BASE, EDGE)
	local strip = frame(outline, { Position = UDim2.new(0, 1, 0, 0), Size = UDim2.new(1, -2, 0, 1) })
	window:paint(function(c) strip.BackgroundColor3 = c end)
	window:label(outline, props.name or "section", { Position = UDim2.new(0, 6, 0, 1), Size = UDim2.new(1, -6, 0, 20) })
	return outline
end

local function makeContent(window, parent, top)
	local content = new("ScrollingFrame", {
		Parent = parent, BackgroundTransparency = 1, BorderSizePixel = 0,
		Position = UDim2.new(0, 6, 0, top), Size = UDim2.new(1, -12, 1, -top - 5),
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = "Y", ScrollBarThickness = 0,
	})
	list(content, 5)
	return setmetatable({ window = window, content = content, count = 0 }, Section)
end

function Page:section(props)
	return makeContent(self.window, sectionShell(self, props), 22)
end

function Page:multisection(props)
	local outline = sectionShell(self, props)
	local bar = frame(outline, { BackgroundTransparency = 1, Position = UDim2.new(0, 5, 0, 22), Size = UDim2.new(1, -10, 0, 20) })
	list(bar, 2, "Horizontal")
	return setmetatable({ window = self.window, outline = outline, bar = bar, tabs = {} }, Multi)
end

function Multi:section(props)
	local section = makeContent(self.window, self.outline, 47)
	addTab(self.window, self.tabs, self.bar, props.name or "tab", 60, section.content)
	return section
end

function Section:row(height)
	self.count += 1
	return frame(self.content, { BackgroundTransparency = 1, Size = UDim2.new(1, -2, 0, height), LayoutOrder = self.count })
end

function Section:element(props, value, render)
	local element = { value = value }
	function element:set(new_value, silent)
		self.value = new_value
		render(new_value)
		if not silent and props.callback then
			task.spawn(props.callback, new_value)
		end
	end
	function element:get()
		return self.value
	end
	render(value)
	if props.pointer then
		self.window.flags[props.pointer] = element
	end
	return element
end

function Section:toggle(props)
	local window = self.window
	local row = self:row(15)
	local box, fill = panel(row, { Size = UDim2.new(0, 15, 0, 15) })
	window:label(row, props.name or "toggle", { Position = UDim2.new(0, 22, 0, 0), Size = UDim2.new(1, -22, 1, 0) })
	local on = props.def == true
	local function draw()
		fill.BackgroundColor3 = on and window.accent or DARK
	end
	local element = self:element(props, on, function(v)
		on = v == true
		draw()
	end)
	window:paint(draw)
	window:connect(hitbox(row).MouseButton1Click, function()
		element:set(not element.value)
	end)
	return element
end

function Section:button(props)
	local window = self.window
	local row = self:row(20)
	local box = panel(row)
	window:label(row, props.name or "button", { TextXAlignment = "Center", ZIndex = 2 })
	window:connect(hitbox(row).MouseButton1Click, function()
		box.BorderColor3 = window.accent
		task.delay(0.1, function() box.BorderColor3 = EDGE end)
		if props.callback then task.spawn(props.callback) end
	end)
end

function Section:slider(props)
	local window = self.window
	local min, max = props.min or 0, props.max or 100
	local suffix = props.measurement or ""
	local row = self:row(28)
	window:label(row, props.name or "slider", { Size = UDim2.new(1, 0, 0, 14) })
	local box = panel(row, { Position = UDim2.new(0, 0, 0, 15), Size = UDim2.new(1, 0, 0, 13) })
	local bar = frame(box, { ZIndex = 2, Size = UDim2.new(0, 0, 1, 0) })
	gradient(bar)
	window:paint(function(c) bar.BackgroundColor3 = c end)
	local text = window:label(box, "", { TextXAlignment = "Center", ZIndex = 3 })

	local function clean(v)
		v = math.clamp(tonumber(v) or min, min, max)
		if props.rounding == false then
			return math.floor(v * 100 + 0.5) / 100
		end
		return math.floor(v + 0.5)
	end
	local element = self:element(props, clean(props.def or min), function(v)
		bar.Size = UDim2.new(max > min and (v - min) / (max - min) or 0, 0, 1, 0)
		text.Text = v .. suffix .. "/" .. max .. suffix
	end)
	local set = element.set
	function element:set(v, silent)
		set(self, clean(v), silent)
	end

	local function move(input)
		local alpha = math.clamp((input.Position.X - box.AbsolutePosition.X) / math.max(box.AbsoluteSize.X, 1), 0, 1)
		local value = clean(min + (max - min) * alpha)
		if value ~= element.value then
			element:set(value)
		end
	end
	window:drag(hitbox(row), move, move)
	return element
end

local function chooser(section, props, mode)
	local window = section.window
	local options = props.options or {}
	local row = section:row(35)
	window:label(row, props.name or mode, { Size = UDim2.new(1, 0, 0, 14) })
	local box = panel(row, { Position = UDim2.new(0, 0, 0, 15), Size = UDim2.new(1, 0, 0, 20) })
	local shown = window:label(box, "", { Position = UDim2.new(0, 5, 0, 0), Size = UDim2.new(1, -22, 1, 0), ZIndex = 2, ClipsDescendants = true })
	local sign = window:label(box, "+", { Position = UDim2.new(0, -6, 0, 0), TextXAlignment = "Right", ZIndex = 2 })

	local menu = new("ScrollingFrame", {
		Parent = row, Visible = false, ZIndex = 20, BackgroundColor3 = DARK, BorderColor3 = LINE,
		Position = UDim2.new(0, 0, 0, 37), ScrollBarThickness = 4,
	})
	list(menu, 0)

	local start = props.def
	if mode == "multibox" then
		start = table.clone(props.def or {})
	end

	local titles, items, current = {}, {}, nil
	local function selected(option)
		if mode == "multibox" then
			return table.find(current, option) ~= nil
		end
		return mode == "dropdown" and current == option
	end
	local function draw()
		for option, title in pairs(titles) do
			title.TextColor3 = selected(option) and window.accent or WHITE
		end
	end

	local element = section:element(props, start or (options[1] or ""), function(v)
		current = v
		if mode == "multibox" then
			shown.Text = table.concat(v, ", ")
		else
			shown.Text = mode == "buttonbox" and "select..." or tostring(v)
		end
		draw()
	end)

	local function close()
		menu.Visible = false
		sign.Text = "+"
	end
	table.insert(window.popups, { holder = menu, close = close })

	-- builds the option list; calling it again reuses the same dropdown
	local function build(newOptions)
		for _, item in ipairs(items) do
			item.connection:Disconnect()
			forget(window.connections, item.connection)
			forget(window.texts, item.title)
			item.button:Destroy()
		end
		table.clear(items)
		table.clear(titles)

		menu.Size = UDim2.new(1, 0, 0, math.clamp(#newOptions, 1, props.max or 4) * 18)
		menu.CanvasSize = UDim2.new(0, 0, 0, #newOptions * 18)

		for index, option in ipairs(newOptions) do
			local button = new("TextButton", {
				Parent = menu, Text = "", BackgroundTransparency = 1, LayoutOrder = index,
				Size = UDim2.new(1, 0, 0, 18), ZIndex = 21,
			})
			local title = window:label(button, option, { Position = UDim2.new(0, 5, 0, 0), ZIndex = 21 })
			titles[option] = title
			local connection = window:connect(button.MouseButton1Click, function()
				if mode == "multibox" then
					local picked = table.clone(element.value)
					local at = table.find(picked, option)
					if at then table.remove(picked, at) else table.insert(picked, option) end
					element:set(picked)
				else
					element:set(option)
					close()
				end
			end)
			table.insert(items, { button = button, title = title, connection = connection })
		end
		draw()
	end
	build(options)

	function element:refresh(newOptions)
		close()
		build(newOptions)
	end
	window:paint(draw)

	window:connect(hitbox(box, 4).MouseButton1Click, function()
		window:closepopups(menu)
		menu.Visible = not menu.Visible
		sign.Text = menu.Visible and "-" or "+"
	end)
	return element
end

function Section:dropdown(props) return chooser(self, props, "dropdown") end
function Section:multibox(props) return chooser(self, props, "multibox") end
function Section:buttonbox(props) return chooser(self, props, "buttonbox") end

local function input_box(window, parent, props, placeholder, zindex)
	local box = panel(parent, props)
	box.ZIndex = zindex
	for _, child in ipairs(box:GetDescendants()) do
		if child:IsA("GuiObject") then child.ZIndex = zindex end
	end
	local input = window:label(box, "", {
		ClassName = "TextBox", Position = UDim2.new(0, 5, 0, 0), Size = UDim2.new(1, -10, 1, 0),
		PlaceholderText = placeholder, ClearTextOnFocus = false, ZIndex = zindex + 1,
	})
	window:connect(input.Focused, function() box.BorderColor3 = window.accent end)
	window:connect(input.FocusLost, function() box.BorderColor3 = EDGE end)
	return input
end

function Section:textbox(props)
	local window = self.window
	local row = self:row(35)
	window:label(row, props.name or "textbox", { Size = UDim2.new(1, 0, 0, 14) })
	local input = input_box(window, row, { Position = UDim2.new(0, 0, 0, 15), Size = UDim2.new(1, 0, 0, 20) }, props.placeholder or "", 1)
	local element = self:element(props, props.def or "", function(v) input.Text = tostring(v) end)
	window:connect(input.FocusLost, function() element:set(input.Text) end)
	return element
end

function Section:keybind(props)
	local window = self.window
	local row = self:row(17)
	window:label(row, props.name or "keybind")
	local box = panel(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 60, 1, 0) })
	local text = window:label(box, "", { TextXAlignment = "Center", ZIndex = 2 })
	local waiting = false

	local def = props.def and props.def.Name or "None"
	local element = self:element(props, def, function(v) text.Text = v end)

	local click = hitbox(row)
	window:connect(click.MouseButton1Click, function()
		waiting = true
		text.Text = "..."
		box.BorderColor3 = window.accent
	end)
	window:connect(click.MouseButton2Click, function()
		waiting = false
		box.BorderColor3 = EDGE
		element:set("None")
	end)
	window:connect(UserInputService.InputBegan, function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if waiting then
			waiting = false
			box.BorderColor3 = EDGE
			element:set(input.KeyCode.Name)
		elseif not processed and input.KeyCode.Name == element.value and props.onpress then
			task.spawn(props.onpress)
		end
	end)
	return element
end

function Section:colorpicker(props)
	local window = self.window
	local row = self:row(15)
	window:label(row, props.name or "color")
	local swatch, fill = panel(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 30, 1, 0) })

	local popup = bordered(row, BASE, LINE, { Position = UDim2.new(0, 0, 1, 5), Size = UDim2.new(1, 0, 0, 158), ZIndex = 30 })
	popup.Visible = false
	local square = frame(popup, { Position = UDim2.new(0, 5, 0, 5), Size = UDim2.new(1, -28, 0, 120), ZIndex = 31 })
	local white = frame(square, { BackgroundColor3 = WHITE, Size = UDim2.new(1, 0, 1, 0), ZIndex = 32 })
	new("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })
	local shade = frame(square, { BackgroundColor3 = BLACK, Size = UDim2.new(1, 0, 1, 0), ZIndex = 33 })
	new("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90, Parent = shade })
	local cursor = bordered(square, WHITE, BLACK, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 6, 0, 6), ZIndex = 34 })

	local hue = frame(popup, { BackgroundColor3 = WHITE, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -5, 0, 5), Size = UDim2.new(0, 12, 0, 120), ZIndex = 31 })
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 1, 1)))
	end
	new("UIGradient", { Color = ColorSequence.new(keys), Rotation = 90, Parent = hue })
	local marker = bordered(hue, WHITE, BLACK, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), ZIndex = 32 })

	local hex = input_box(window, popup, { Position = UDim2.new(0, 5, 0, 131), Size = UDim2.new(1, -10, 0, 20) }, "#RRGGBB", 31)

	local h, s, v = 0, 0, 1
	local function draw()
		local color = Color3.fromHSV(h, s, v)
		fill.BackgroundColor3 = color
		square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		cursor.Position = UDim2.new(s, 0, 1 - v, 0)
		marker.Position = UDim2.new(0.5, 0, h, 0)
		hex.Text = string.format("#%02X%02X%02X",
			math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
	end

	local start = props.def or WHITE
	h, s, v = start:ToHSV()
	local internal = false
	local element = self:element(props, start, function(color)
		if not internal then h, s, v = color:ToHSV() end
		draw()
	end)
	local function push()
		internal = true
		element:set(Color3.fromHSV(h, s, v))
		internal = false
	end

	local function ratio(position, origin, size)
		return math.clamp((position - origin) / math.max(size, 1), 0, 1)
	end
	local function pickSquare(input)
		s = ratio(input.Position.X, square.AbsolutePosition.X, square.AbsoluteSize.X)
		v = 1 - ratio(input.Position.Y, square.AbsolutePosition.Y, square.AbsoluteSize.Y)
		push()
	end
	local function pickHue(input)
		h = ratio(input.Position.Y, hue.AbsolutePosition.Y, hue.AbsoluteSize.Y)
		push()
	end
	window:drag(hitbox(square, 35), pickSquare, pickSquare)
	window:drag(hitbox(hue, 35), pickHue, pickHue)

	window:connect(hex.FocusLost, function()
		local r, g, b = string.match(hex.Text, "^#?(%x%x)(%x%x)(%x%x)$")
		if r then
			element:set(Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)))
		else
			draw()
		end
	end)

	table.insert(window.popups, { holder = popup, close = function() popup.Visible = false end })
	window:connect(hitbox(row).MouseButton1Click, function()
		window:closepopups(popup)
		popup.Visible = not popup.Visible
	end)
	return element
end

function Library:saveconfig()
	local data = {}
	for pointer, element in pairs(self.flags) do
		local value = element.value
		if typeof(value) == "Color3" then
			value = { color = { value.R, value.G, value.B } }
		end
		data[pointer] = value
	end
	return HttpService:JSONEncode(data)
end

function Library:loadconfig(json)
	local ok, data = pcall(function() return HttpService:JSONDecode(json) end)
	if not ok or type(data) ~= "table" then return false end
	for pointer, value in pairs(data) do
		local element = self.flags[pointer]
		if element then
			if type(value) == "table" and value.color then
				value = Color3.new(value.color[1], value.color[2], value.color[3])
			end
			element:set(value)
		end
	end
	return true
end

local function memory()
	local files = {}
	return {
		list = function()
			local names = {}
			for name in pairs(files) do table.insert(names, name) end
			table.sort(names)
			return names
		end,
		read = function(name) return files[name] end,
		write = function(name, data) files[name] = data end,
		delete = function(name) files[name] = nil end,
	}
end

function Section:configloader()
	local window = self.window
	local storage = window.storage or memory()
	local typed = self:textbox({ name = "config name", placeholder = "Name" })
	local holder = self:row(36)
	local scratch = setmetatable({ window = window, content = holder, count = 0 }, Section)
	local picker = scratch:dropdown({ name = "saved configs", options = {}, def = "none" })

	local function refresh(select)
		local names = storage.list()
		picker:refresh(names)
		picker:set(select or names[1] or "none", true)
	end
	refresh()

	local function chosen()
		local name = picker.value
		if table.find(storage.list(), name) then return name end
		window:notify({ description = "No config selected" })
		return nil
	end

	self:button({ name = "Create", callback = function()
		local name = typed.value
		if #name < 1 then
			window:notify({ description = "Type a config name first" })
			return
		end
		storage.write(name, window:saveconfig())
		refresh(name)
	end })
	self:button({ name = "Save", callback = function()
		local name = chosen()
		if name then storage.write(name, window:saveconfig()) end
	end })
	self:button({ name = "Load", callback = function()
		local name = chosen()
		if name then window:loadconfig(storage.read(name)) end
	end })
	self:button({ name = "Delete", callback = function()
		local name = chosen()
		if name then
			storage.delete(name)
			refresh()
		end
	end })
end

return Library
