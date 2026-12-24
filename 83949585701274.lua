if not game:IsLoaded() then
	game.Loaded:Wait()
end

-- Key verification (prevents loading if hub key check was bypassed)
do
	local KEY_CACHE_FILE = "pawhub_key.json"
	local LINK_ID = nil
	local HttpService = game:GetService("HttpService")

	local function verifyHubKey()
		if type(isfile) ~= "function" or type(readfile) ~= "function" or not isfile(KEY_CACHE_FILE) then
			return false, "No saved key found. Run Paw.Hub loader first."
		end
		local readOk, raw = pcall(readfile, KEY_CACHE_FILE)
		if not readOk or type(raw) ~= "string" or raw == "" then
			return false, "Could not read saved key."
		end
		local decOk, cached = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not decOk or type(cached) ~= "table" or type(cached.key) ~= "string" then
			return false, "Invalid saved key format."
		end
		local key = string.gsub(cached.key, "%s", "")
		if key == "" then
			return false, "Empty key."
		end
		local apiOk, data = pcall(function()
			local url = "https://work.ink/_api/v2/token/isValid/" .. HttpService:UrlEncode(key)
			return HttpService:JSONDecode(game:HttpGet(url))
		end)
		if not apiOk or type(data) ~= "table" or data.valid ~= true then
			return false, "Key is invalid or expired on work.ink."
		end
		if LINK_ID and (type(data.info) ~= "table" or tostring(data.info.linkId) ~= tostring(LINK_ID)) then
			return false, "Key is for a different link."
		end
		return true
	end

	local function showKeyDeniedPopup(reason)
		warn("[PawHub WordBattle] Access denied: " .. tostring(reason))
		pcall(function()
			local sg = Instance.new("ScreenGui")
			sg.Name = "PawHubKeyDenied"
			sg.ResetOnSpawn = false
			sg.DisplayOrder = 2147483647
			sg.IgnoreGuiInset = true
			local target = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
			sg.Parent = target

			local card = Instance.new("Frame")
			card.Size = UDim2.new(0, 300, 0, 86)
			card.Position = UDim2.new(0.5, -150, 0.08, 0)
			card.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
			card.BorderColor3 = Color3.fromRGB(255, 145, 180)
			card.BorderSizePixel = 1
			card.Parent = sg

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, -20, 0, 24)
			title.Position = UDim2.new(0, 10, 0, 6)
			title.BackgroundTransparency = 1
			title.Font = Enum.Font.GothamBold
			title.TextSize = 14
			title.TextColor3 = Color3.fromRGB(255, 145, 180)
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Text = "Paw.Hub - Key Required"
			title.Parent = card

			local msg = Instance.new("TextLabel")
			msg.Size = UDim2.new(1, -20, 0, 44)
			msg.Position = UDim2.new(0, 10, 0, 32)
			msg.BackgroundTransparency = 1
			msg.Font = Enum.Font.Gotham
			msg.TextSize = 12
			msg.TextWrapped = true
			msg.TextColor3 = Color3.fromRGB(235, 235, 240)
			msg.TextXAlignment = Enum.TextXAlignment.Left
			msg.TextYAlignment = Enum.TextYAlignment.Top
			msg.Text = tostring(reason)
			msg.Parent = card

			local closeBtn = Instance.new("TextButton")
			closeBtn.Size = UDim2.new(1, 0, 1, 0)
			closeBtn.BackgroundTransparency = 1
			closeBtn.Text = ""
			closeBtn.Parent = card
			closeBtn.MouseButton1Click:Connect(function()
				sg:Destroy()
			end)

			task.delay(5, function()
				if sg and sg.Parent then
					sg:Destroy()
				end
			end)
		end)
	end

	local keyOk, keyErr = verifyHubKey()
	if not keyOk then
		showKeyDeniedPopup(keyErr)
		return
	end
end

if type(_G.PawHubUnload) == "function" then
	pcall(_G.PawHubUnload)
end

local UI_URL = "https://raw.githubusercontent.com/sheenmuedev/pawui/refs/heads/main/pawui.lua"
local DICT_URL = "https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt"
local DICT_CACHE_FILE = "pawhub_wordbattle_words.txt"

local UI
do
	local ok, result = pcall(function()
		return loadstring(game:HttpGet(UI_URL .. "?t=" .. os.time()))()
	end)
	if not ok or type(result) ~= "table" then
		warn("[PawHub WordBattle] Failed to load pawui.lua: " .. tostring(result))
		return
	end
	UI = result
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local GameRemote = Remotes:WaitForChild("Game")
local RequestRemote = Remotes:WaitForChild("Request")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local English = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("English"))

local MIN_GAME_LETTERS = (Config.Game and Config.Game.MinLetters) or 2
local MAX_GAME_LETTERS = (Config.Game and Config.Game.MaxLetters) or 45
local TIME_BOOST_LIMIT = (Config.Game and Config.Game.TimeBoostLimitPerTurn) or 2

local EXTRA_BLOCKED = {}
if type(Config.ExtraBlockedWords) == "table" then
	for _, w in ipairs(Config.ExtraBlockedWords) do
		if type(w) == "string" then
			EXTRA_BLOCKED[w:lower()] = true
		end
	end
end

-- Hard/rare ending letters that make chaining difficult for opponents
local HARD_END_SCORE = {
	q = 10, x = 9, z = 9, j = 8, v = 6, k = 5, w = 4, y = 4,
	b = 3, f = 3, g = 3, p = 3, u = 3,
}

local UNLOADED = false
local connections = {}

local function trackConn(conn)
	if conn then
		table.insert(connections, conn)
	end
	return conn
end

local function keepOnTop(uiObj)
	if not uiObj or not uiObj.screen then return end
	uiObj.screen.DisplayOrder = 2147483647
	uiObj.screen.IgnoreGuiInset = true
	pcall(function()
		local target = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
		if target then
			uiObj.screen.Parent = target
		end
	end)
end

-- ============================================================================
-- Dictionary Engine (1/2/3-char prefix + length buckets for O(1) lookup)
-- ============================================================================
local Dict = {
	loaded = false,
	loading = false,
	wordCount = 0,
	by1 = {},
	by2 = {},
	by3 = {},
}

local function addToBucket(root, key, len, word)
	local byLen = root[key]
	if not byLen then
		byLen = {}
		root[key] = byLen
	end
	local list = byLen[len]
	if not list then
		list = {}
		byLen[len] = list
	end
	list[#list + 1] = word
end

local function loadDictionaryAsync(onReady)
	if Dict.loaded or Dict.loading then return end
	Dict.loading = true

	task.spawn(function()
		local raw = nil
		if type(isfile) == "function" and type(readfile) == "function" and isfile(DICT_CACHE_FILE) then
			local ok, data = pcall(readfile, DICT_CACHE_FILE)
			if ok and type(data) == "string" and #data > 100000 then
				raw = data
			end
		end

		if not raw then
			local ok, data = pcall(function()
				return game:HttpGet(DICT_URL)
			end)
			if ok and type(data) == "string" and #data > 100000 then
				raw = data
				if type(writefile) == "function" then
					pcall(writefile, DICT_CACHE_FILE, raw)
				end
			end
		end

		if UNLOADED or not raw then
			Dict.loading = false
			return
		end

		local b1, b2, b3 = {}, {}, {}
		local count = 0

		for word in raw:gmatch("[^\r\n]+") do
			local len = #word
			if len >= MIN_GAME_LETTERS and len <= MAX_GAME_LETTERS and not EXTRA_BLOCKED[word] then
				addToBucket(b1, word:sub(1, 1), len, word)
				addToBucket(b2, word:sub(1, 2), len, word)
				if len >= 3 then
					addToBucket(b3, word:sub(1, 3), len, word)
				end

				count += 1
				if count % 30000 == 0 then
					task.wait()
					if UNLOADED then
						Dict.loading = false
						return
					end
				end
			end
		end

		Dict.by1 = b1
		Dict.by2 = b2
		Dict.by3 = b3
		Dict.wordCount = count
		Dict.loaded = true
		Dict.loading = false
		if onReady then
			pcall(onReady, count)
		end
	end)
end

-- ============================================================================
-- Match State Tracking
-- ============================================================================
local MatchState = {
	tableId = nil,
	activeUserId = nil,
	letters = nil,
	deadline = nil,
	duration = nil,
	tries = 0,
	boostsUsed = 0,
	iceUntil = nil,
	wordAccepted = false,
	choosing = false,
	usedWords = {},
	sessionBlacklist = {},
	turnToken = 0,
	lastTypedWord = nil,
	lastSubmittedWord = nil,
}

local function resetMatchTracking()
	MatchState.turnToken += 1
	MatchState.activeUserId = nil
	MatchState.letters = nil
	MatchState.deadline = nil
	MatchState.iceUntil = nil
	MatchState.wordAccepted = false
	MatchState.choosing = false
	table.clear(MatchState.usedWords)
end

local function normalizeWord(word)
	if type(word) ~= "string" then return "" end
	local ok, norm = pcall(English.fromLatin, word)
	if ok and type(norm) == "string" then
		return norm:lower()
	end
	return word:lower()
end

local function getTopCandidates(letters, strategy, minLen, maxLen, limit)
	if not Dict.loaded or type(letters) ~= "table" or #letters == 0 then
		return {}
	end

	limit = limit or 8
	minLen = math.max(MIN_GAME_LETTERS, minLen or 2)
	maxLen = math.min(MAX_GAME_LETTERS, maxLen or 20)
	if maxLen < minLen then maxLen = minLen end

	-- Build ordered list of lengths to check based on strategy
	local lenOrder = {}
	if strategy == "Shortest" then
		for l = minLen, maxLen do lenOrder[#lenOrder + 1] = l end
	elseif strategy == "Longest" then
		for l = maxLen, minLen, -1 do lenOrder[#lenOrder + 1] = l end
	elseif strategy == "Balanced" then
		local center = math.clamp(5, minLen, maxLen)
		lenOrder[#lenOrder + 1] = center
		for d = 1, (maxLen - minLen) do
			if center + d <= maxLen then lenOrder[#lenOrder + 1] = center + d end
			if center - d >= minLen then lenOrder[#lenOrder + 1] = center - d end
		end
	else
		for l = minLen, maxLen do lenOrder[#lenOrder + 1] = l end
		if strategy == "Random" then
			for i = #lenOrder, 2, -1 do
				local j = math.random(1, i)
				lenOrder[i], lenOrder[j] = lenOrder[j], lenOrder[i]
			end
		end
	end

	local pool = {}
	local seen = {}
	local targetPoolSize = (strategy == "Hard Ending (Trap)") and 180 or (strategy == "Random" and 60 or limit)

	for _, rawPrefix in ipairs(letters) do
		if type(rawPrefix) == "string" and rawPrefix ~= "" then
			local prefix = normalizeWord(rawPrefix)
			local pLen = #prefix
			local byLen
			if pLen >= 3 then
				byLen = Dict.by3[prefix:sub(1, 3)]
			elseif pLen == 2 then
				byLen = Dict.by2[prefix]
			elseif pLen == 1 then
				byLen = Dict.by1[prefix]
			end

			if byLen then
				for _, l in ipairs(lenOrder) do
					if l > pLen then
						local bucket = byLen[l]
						if bucket and #bucket > 0 then
							local n = #bucket
							-- Start at a random offset within this length bucket for variety, or scan all if pLen > 3
							local startIdx = (pLen <= 3 and strategy ~= "Hard Ending (Trap)") and math.random(1, n) or 1
							local checked = 0
							local maxCheck = (pLen > 3 or strategy == "Hard Ending (Trap)") and n or math.min(n, 40)
							for offset = 0, maxCheck - 1 do
								local idx = ((startIdx - 1 + offset) % n) + 1
								local w = bucket[idx]
								if (pLen <= 3 or w:sub(1, pLen) == prefix) then
									if not MatchState.usedWords[w] and not MatchState.sessionBlacklist[w] and not seen[w] then
										seen[w] = true
										pool[#pool + 1] = w
										if #pool >= targetPoolSize then
											break
										end
									end
								end
								checked += 1
							end
						end
					end
					if #pool >= targetPoolSize then break end
				end
			end
		end
		if #pool >= targetPoolSize then break end
	end

	if #pool == 0 then
		return {}
	end

	if strategy == "Hard Ending (Trap)" then
		table.sort(pool, function(a, b)
			local sa = HARD_END_SCORE[a:sub(-1)] or 0
			local sb = HARD_END_SCORE[b:sub(-1)] or 0
			if sa ~= sb then return sa > sb end
			if #a ~= #b then return #a < #b end
			return a < b
		end)
	elseif strategy == "Random" then
		for i = #pool, 2, -1 do
			local j = math.random(1, i)
			pool[i], pool[j] = pool[j], pool[i]
		end
	end

	local result = {}
	for i = 1, math.min(limit, #pool) do
		result[i] = pool[i]
	end
	return result
end

-- ============================================================================
-- MatchHUD Input Helpers
-- ============================================================================
local function getMatchInput()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then return nil, nil end
	local mh = pg:FindFirstChild("MatchHUD")
	if not mh then return nil, nil end
	local inputFolder = mh:FindFirstChild("Input")
	if not inputFolder then return nil, nil end
	local boxBack = inputFolder:FindFirstChild("BoxBack")
	local textBox = boxBack and boxBack:FindFirstChild("Word")
	local sendFolder = inputFolder:FindFirstChild("Send")
	local sendBtn = sendFolder and sendFolder:FindFirstChild("Button")
	return textBox, sendBtn
end

local function submitCurrentWord(textBox, sendBtn)
	if sendBtn and type(firesignal) == "function" then
		firesignal(sendBtn.Activated)
		return true
	end
	if textBox and type(firesignal) == "function" then
		firesignal(textBox.FocusLost, true)
		return true
	end
	return false
end

-- ============================================================================
-- UI Setup (pawui.lua)
-- ============================================================================
local window = UI.new({
	name = "Paw.Hub - Word Battle",
	watermark = "Paw.Hub | Word Battle",
	key = Enum.KeyCode.Delete,
	accent = Color3.fromRGB(255, 145, 180),
	textsize = 13,
})
keepOnTop(window)
window.outline.Size = UDim2.new(0, 520, 0, 410)

local pageTyper = window:page({ name = "Auto Typer" })
local pageMatch = window:page({ name = "Match & World" })
local pageSettings = window:page({ name = "Settings" })

local secTyper = pageTyper:section({ name = "Typer", side = "left", size = 340 })
local secFilter = pageTyper:section({ name = "Filter & Status", side = "right", size = 340 })

local secAssist = pageMatch:section({ name = "Match Assist", side = "left", size = 340 })
local secUtility = pageMatch:section({ name = "Utility", side = "right", size = 340 })

local secConfig = pageSettings:section({ name = "Config", side = "left", size = 280 })
local secTheme = pageSettings:section({ name = "Menu", side = "right", size = 280 })

-- Controls: Auto Typer
local fAutoType = secTyper:toggle({ name = "Enable Auto Typer", def = false, pointer = "auto_type" })
local fTypeMode = secTyper:dropdown({
	name = "Typing Mode",
	options = { "Humanized", "Instant" },
	def = "Humanized",
	pointer = "type_mode",
})
local fStrategy = secTyper:dropdown({
	name = "Word Strategy",
	options = { "Balanced", "Shortest", "Longest", "Hard Ending (Trap)", "Random" },
	def = "Balanced",
	pointer = "word_strategy",
})
local fWpm = secTyper:slider({
	name = "Typing Speed",
	min = 40,
	max = 260,
	def = 115,
	measurement = " WPM",
	pointer = "wpm",
})
local fThinkDelay = secTyper:slider({
	name = "Think Delay",
	min = 0.05,
	max = 2.0,
	def = 0.35,
	rounding = false,
	measurement = "s",
	pointer = "think_delay",
})
local fHumanJitter = secTyper:toggle({ name = "Humanized Keystroke Jitter", def = true, pointer = "human_jitter" })
local fTypoSim = secTyper:toggle({ name = "Occasional Typo + Fix", def = false, pointer = "typo_sim" })
local fAutoRetry = secTyper:toggle({ name = "Auto Retry on Strike", def = true, pointer = "auto_retry" })

-- Controls: Filter & Status
local fMinLen = secFilter:slider({ name = "Min Word Length", min = 2, max = 15, def = 3, pointer = "min_len" })
local fMaxLen = secFilter:slider({ name = "Max Word Length", min = 3, max = 25, def = 12, pointer = "max_len" })

local lblDict = window:label(secFilter:row(16), "Dictionary: Loading...")
local lblPrompt = window:label(secFilter:row(16), "Prompt: Idle")
local lblTurn = window:label(secFilter:row(16), "Turn: None")
local lblBest = window:label(secFilter:row(16), "Top Match: -")
local lblBlacklist = window:label(secFilter:row(16), "Session Blacklist: 0")

-- Forward declaration for manual trigger
local runAutoTypeForCurrentTurn

secTyper:keybind({
	name = "Manual Type Key",
	def = Enum.KeyCode.F1,
	pointer = "manual_type_key",
	onpress = function()
		if runAutoTypeForCurrentTurn then
			runAutoTypeForCurrentTurn(true)
		end
	end,
})

secFilter:button({
	name = "Type Best Word Now",
	callback = function()
		if runAutoTypeForCurrentTurn then
			runAutoTypeForCurrentTurn(true)
		end
	end,
})

secFilter:button({
	name = "Clear Session Blacklist",
	callback = function()
		table.clear(MatchState.sessionBlacklist)
		lblBlacklist.Text = "Session Blacklist: 0"
		window:notify({ title = "Word Battle", description = "Cleared session word blacklist.", duration = 2.5 })
	end,
})

-- Controls: Match Assist
local fSuggester = secAssist:toggle({ name = "Word Suggester Overlay", def = true, pointer = "suggester_overlay" })
local fAutoChoose = secAssist:toggle({ name = "Auto Choose Letter", def = false, pointer = "auto_choose" })
local fChooseStrat = secAssist:dropdown({
	name = "Choose Letter Strategy",
	options = { "Hardest", "Easiest", "Random" },
	def = "Hardest",
	pointer = "choose_strategy",
})
local fAutoBoost = secAssist:toggle({ name = "Auto Time Boost", def = false, pointer = "auto_boost" })
local fBoostThresh = secAssist:slider({
	name = "Boost Below Time",
	min = 1.0,
	max = 6.0,
	def = 2.5,
	rounding = false,
	measurement = "s",
	pointer = "boost_threshold",
})

-- Controls: Utility
local fAntiAfk = secUtility:toggle({ name = "Anti-AFK", def = true, pointer = "anti_afk" })

secUtility:button({
	name = "Copy PlaceId",
	callback = function()
		if type(setclipboard) == "function" then
			setclipboard(tostring(game.PlaceId))
			window:notify({ title = "Paw.Hub", description = "Copied PlaceId: " .. tostring(game.PlaceId), duration = 2.5 })
		end
	end,
})

secUtility:button({
	name = "Unload Script",
	callback = function()
		if type(_G.PawHubUnload) == "function" then
			_G.PawHubUnload()
		end
	end,
})

-- Controls: Settings
secConfig:configloader()
secTheme:colorpicker({
	name = "Accent Color",
	def = Color3.fromRGB(255, 145, 180),
	pointer = "accent_color",
	callback = function(c)
		window:settheme(c)
	end,
})
secTheme:keybind({
	name = "Menu Toggle Key",
	def = Enum.KeyCode.Delete,
	pointer = "menu_key",
	callback = function(keyName)
		local kc = Enum.KeyCode[keyName]
		if kc then
			window:setkey(kc)
		end
	end,
})
secTheme:toggle({
	name = "Show Watermark",
	def = true,
	pointer = "show_watermark",
	callback = function(v)
		if window.watermarkObj and window.watermarkObj.toggle then
			window.watermarkObj:toggle(v)
		end
	end,
})

-- ============================================================================
-- Compact Word Suggester Overlay (separate lightweight ScreenGui)
-- ============================================================================
local sugGui = Instance.new("ScreenGui")
sugGui.Name = "PawHubWordSuggester"
sugGui.ResetOnSpawn = false
sugGui.DisplayOrder = 2147483646
sugGui.IgnoreGuiInset = true
sugGui.Enabled = false
pcall(function()
	local target = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
	if target then
		sugGui.Parent = target
	else
		sugGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
end)

local sugFrame = Instance.new("Frame")
sugFrame.Size = UDim2.new(0, 210, 0, 154)
sugFrame.Position = UDim2.new(0.02, 0, 0.38, 0)
sugFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
sugFrame.BorderColor3 = Color3.fromRGB(255, 145, 180)
sugFrame.BorderSizePixel = 1
sugFrame.Active = true
sugFrame.Draggable = true
sugFrame.Parent = sugGui

local sugTitle = Instance.new("TextLabel")
sugTitle.Size = UDim2.new(1, -10, 0, 22)
sugTitle.Position = UDim2.new(0, 6, 0, 2)
sugTitle.BackgroundTransparency = 1
sugTitle.Font = Enum.Font.GothamBold
sugTitle.TextSize = 12
sugTitle.TextColor3 = Color3.fromRGB(255, 145, 180)
sugTitle.TextXAlignment = Enum.TextXAlignment.Left
sugTitle.Text = "Word Suggester"
sugTitle.Parent = sugFrame

local sugButtons = {}
for i = 1, 5 do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 22)
	btn.Position = UDim2.new(0, 6, 0, 24 + (i - 1) * 25)
	btn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	btn.BorderColor3 = Color3.fromRGB(52, 52, 62)
	btn.BorderSizePixel = 1
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 12
	btn.TextColor3 = Color3.fromRGB(235, 235, 240)
	btn.Text = "-"
	btn.AutoButtonColor = true
	btn.Parent = sugFrame
	sugButtons[i] = btn
end

local currentSuggestions = {}

local function refreshSuggester(candidates)
	currentSuggestions = candidates or {}
	if #currentSuggestions > 0 then
		lblBest.Text = "Top Match: " .. currentSuggestions[1] .. " (" .. #currentSuggestions[1] .. ")"
	else
		lblBest.Text = "Top Match: -"
	end

	for i = 1, 5 do
		local w = currentSuggestions[i]
		if w then
			sugButtons[i].Text = string.format("%d. %s  [%d]", i, w, #w)
			sugButtons[i].Visible = true
		else
			sugButtons[i].Text = "-"
			sugButtons[i].Visible = false
		end
	end
end

-- ============================================================================
-- Core Auto-Typer Execution
-- ============================================================================
local function typeAndSubmitWord(word, token)
	if UNLOADED or token ~= MatchState.turnToken then return false end
	if type(word) ~= "string" or word == "" then return false end

	-- Wait out ice lock if frozen
	while MatchState.iceUntil and Workspace:GetServerTimeNow() < MatchState.iceUntil do
		if UNLOADED or token ~= MatchState.turnToken or MatchState.activeUserId ~= LocalPlayer.UserId then
			return false
		end
		task.wait(0.05)
	end

	local textBox, sendBtn = getMatchInput()
	if not textBox then return false end

	MatchState.lastTypedWord = word
	local mode = fTypeMode:get()

	if mode == "Instant" then
		if UNLOADED or token ~= MatchState.turnToken or MatchState.activeUserId ~= LocalPlayer.UserId then
			return false
		end
		textBox.Text = word
		task.wait(0.04)
		if UNLOADED or token ~= MatchState.turnToken or MatchState.activeUserId ~= LocalPlayer.UserId then
			return false
		end
		MatchState.lastSubmittedWord = word
		submitCurrentWord(textBox, sendBtn)
		return true
	end

	-- Humanized typing
	local wpm = math.clamp(tonumber(fWpm:get()) or 115, 30, 300)
	local baseCharDelay = 60 / (wpm * 5) -- 5 chars per word average
	local useJitter = fHumanJitter:get()
	local useTypo = fTypoSim:get()

	local prefixLen = 0
	if type(MatchState.letters) == "table" and type(MatchState.letters[1]) == "string" then
		prefixLen = #MatchState.letters[1]
	end
	local startIdx = math.max(1, prefixLen + 1)

	-- Keep existing prefix if already populated in box
	local typed = word:sub(1, startIdx - 1)
	if textBox.Text:lower() ~= typed then
		textBox.Text = typed
	end

	local didTypo = false
	for i = startIdx, #word do
		if UNLOADED or token ~= MatchState.turnToken or MatchState.activeUserId ~= LocalPlayer.UserId or MatchState.wordAccepted then
			return false
		end

		-- Optional realistic typo + backspace once per word on longer words
		if useTypo and not didTypo and i > startIdx + 1 and i < #word and math.random() < 0.08 then
			didTypo = true
			local wrongChar = string.char(math.random(97, 122))
			if wrongChar ~= word:sub(i, i) then
				textBox.Text = typed .. wrongChar
				task.wait(baseCharDelay * (0.9 + math.random() * 0.6))
				if UNLOADED or token ~= MatchState.turnToken or MatchState.activeUserId ~= LocalPlayer.UserId then
					return false
				end
				textBox.Text = typed
				task.wait(baseCharDelay * (0.8 + math.random() * 0.5))
			end
		end

		typed = word:sub(1, i)
		textBox.Text = typed

		local delay = baseCharDelay
		if useJitter then
			delay = baseCharDelay * (0.65 + math.random() * 0.75)
		end
		task.wait(delay)
	end

	if UNLOADED or token ~= MatchState.turnToken or MatchState.activeUserId ~= LocalPlayer.UserId or MatchState.wordAccepted then
		return false
	end

	task.wait(0.04 + (useJitter and math.random() * 0.05 or 0))
	MatchState.lastSubmittedWord = word
	submitCurrentWord(textBox, sendBtn)
	return true
end

runAutoTypeForCurrentTurn = function(forceImmediate)
	if UNLOADED then return end
	if MatchState.activeUserId ~= LocalPlayer.UserId or MatchState.wordAccepted then
		return
	end
	if not Dict.loaded then
		return
	end

	local token = MatchState.turnToken
	local candidates = getTopCandidates(
		MatchState.letters,
		fStrategy:get(),
		fMinLen:get(),
		fMaxLen:get(),
		8
	)
	refreshSuggester(candidates)

	if #candidates == 0 then
		return
	end

	local chosen = candidates[1]
	task.spawn(function()
		if not forceImmediate then
			local think = tonumber(fThinkDelay:get()) or 0.35
			if fHumanJitter:get() then
				think = think * (0.8 + math.random() * 0.4)
			end
			if think > 0 then
				task.wait(think)
			end
		end
		typeAndSubmitWord(chosen, token)
	end)
end

for i = 1, 5 do
	trackConn(sugButtons[i].MouseButton1Click:Connect(function()
		local w = currentSuggestions[i]
		if w and MatchState.activeUserId == LocalPlayer.UserId and not MatchState.wordAccepted then
			MatchState.turnToken += 1
			local token = MatchState.turnToken
			task.spawn(function()
				typeAndSubmitWord(w, token)
			end)
		end
	end))
end

-- ============================================================================
-- Remote Event Listeners
-- ============================================================================
local CHOOSE_HARD_RANK = { q = 10, x = 10, z = 10, j = 9, v = 8, k = 7, y = 6, w = 6 }
local CHOOSE_EASY_RANK = { s = 10, c = 9, p = 9, a = 8, t = 8, b = 7, m = 7, r = 7, e = 6 }

local function pickBestChoiceIndex(options, strategy)
	if type(options) ~= "table" or #options == 0 then return 1 end
	if strategy == "Random" then
		return math.random(1, #options)
	end
	local ranks = (strategy == "Hardest") and CHOOSE_HARD_RANK or CHOOSE_EASY_RANK
	local bestIdx, bestScore = 1, -1
	for i, opt in ipairs(options) do
		local c = type(opt) == "string" and opt:sub(1, 1):lower() or ""
		local sc = ranks[c] or 1
		if sc > bestScore then
			bestScore = sc
			bestIdx = i
		end
	end
	return bestIdx
end

local function findSeatedTableId()
	local map = Workspace:FindFirstChild("Map")
	local tables = map and map:FindFirstChild("Tables")
	if not tables then return nil end
	local uidStr = tostring(LocalPlayer.UserId)
	for _, tbl in ipairs(tables:GetChildren()) do
		local occ = tbl:GetAttribute("Occupants")
		if type(occ) == "string" then
			for idStr in occ:gmatch("[^,]+") do
				if idStr == uidStr then
					return tbl.Name
				end
			end
		end
	end
	return nil
end

local function isMyTableEvent(data)
	if data.u == LocalPlayer.UserId then
		if data.t then
			MatchState.tableId = data.t
		end
		return true
	end
	local myTable = MatchState.tableId or findSeatedTableId()
	if myTable then
		MatchState.tableId = myTable
		if data.t and data.t ~= myTable then
			return false
		end
		return true
	end
	return false
end

trackConn(GameRemote.OnClientEvent:Connect(function(eventName, data)
	if UNLOADED or type(data) ~= "table" then return end
	if not isMyTableEvent(data) then return end

	if eventName == "TurnStart" then
		if data.t then
			MatchState.tableId = data.t
		end
		MatchState.turnToken += 1
		MatchState.activeUserId = data.u
		MatchState.letters = data.letters
		MatchState.deadline = data.deadline
		MatchState.duration = data.duration
		MatchState.tries = data.tries or 0
		MatchState.boostsUsed = data.boostsUsed or 0
		MatchState.wordAccepted = false
		MatchState.choosing = false
		MatchState.iceUntil = (data.u == LocalPlayer.UserId) and data.iceUntil or nil

		local letterStr = type(data.letters) == "table" and table.concat(data.letters, "/") or "?"
		lblPrompt.Text = "Prompt: " .. letterStr
		lblTurn.Text = (data.u == LocalPlayer.UserId) and "Turn: YOURS" or "Turn: Opponent"

		if data.u == LocalPlayer.UserId then
			local candidates = getTopCandidates(data.letters, fStrategy:get(), fMinLen:get(), fMaxLen:get(), 8)
			refreshSuggester(candidates)
			if fAutoType:get() then
				runAutoTypeForCurrentTurn(false)
			end
		else
			refreshSuggester({})
		end

	elseif eventName == "WordOk" or eventName == "WordAccepted" then
		if type(data.word) == "string" then
			MatchState.usedWords[normalizeWord(data.word)] = true
		end
		if data.u == LocalPlayer.UserId then
			MatchState.wordAccepted = true
			MatchState.turnToken += 1
			if MatchState.lastSubmittedWord then
				MatchState.usedWords[normalizeWord(MatchState.lastSubmittedWord)] = true
			end
		end
		if type(data.letters) == "table" then
			MatchState.letters = data.letters
		end

	elseif eventName == "Strike" then
		if data.u == LocalPlayer.UserId then
			if type(data.word) == "string" and data.word ~= "" then
				MatchState.sessionBlacklist[normalizeWord(data.word)] = true
			end
			if MatchState.lastSubmittedWord then
				MatchState.sessionBlacklist[normalizeWord(MatchState.lastSubmittedWord)] = true
			end
			local blCount = 0
			for _ in pairs(MatchState.sessionBlacklist) do blCount += 1 end
			lblBlacklist.Text = "Session Blacklist: " .. blCount

			if fAutoType:get() and fAutoRetry:get() and (data.tries or 0) > 0 then
				MatchState.turnToken += 1
				runAutoTypeForCurrentTurn(false)
			end
		end

	elseif eventName == "ChooseStart" then
		MatchState.choosing = true
		MatchState.activeUserId = data.u
		lblPrompt.Text = "Prompt: Choosing letter"
		lblTurn.Text = (data.u == LocalPlayer.UserId) and "Turn: CHOOSE" or "Turn: Opponent"
		if data.u == LocalPlayer.UserId and fAutoChoose:get() and type(data.options) == "table" then
			local idx = pickBestChoiceIndex(data.options, fChooseStrat:get())
			task.delay(0.35 + math.random() * 0.25, function()
				if not UNLOADED and MatchState.choosing then
					pcall(function()
						RequestRemote:InvokeServer("ChooseLetter", idx)
					end)
				end
			end)
		end

	elseif eventName == "LetterChosen" then
		MatchState.choosing = false
		if type(data.letter) == "string" then
			MatchState.letters = { data.letter }
			lblPrompt.Text = "Prompt: " .. data.letter
		end

	elseif eventName == "TimeUp" then
		if data.u == LocalPlayer.UserId then
			MatchState.turnToken += 1
		end

	elseif eventName == "MatchEnd" or eventName == "MatchExit" or eventName == "RewardRoll" then
		resetMatchTracking()
		lblPrompt.Text = "Prompt: Idle"
		lblTurn.Text = "Turn: None"
		refreshSuggester({})
	end
end))

-- ============================================================================
-- Background Loops (Overlay, Auto TimeBoost, Anti-AFK)
-- ============================================================================
local lastBoostAttempt = 0

trackConn(RunService.Heartbeat:Connect(function()
	if UNLOADED then return end

	local inMatch = LocalPlayer:GetAttribute("InMatch") ~= nil
	local showSug = fSuggester:get() and inMatch and (MatchState.activeUserId == LocalPlayer.UserId) and (#currentSuggestions > 0)
	if sugGui.Enabled ~= showSug then
		sugGui.Enabled = showSug
	end

	local now = Workspace:GetServerTimeNow()
	if fAutoBoost:get() and inMatch and MatchState.activeUserId == LocalPlayer.UserId and not MatchState.wordAccepted then
		if MatchState.deadline and MatchState.boostsUsed < TIME_BOOST_LIMIT then
			local rem = MatchState.deadline - now
			if rem > 0 and rem <= (tonumber(fBoostThresh:get()) or 2.5) and (os.clock() - lastBoostAttempt) > 1.2 then
				lastBoostAttempt = os.clock()
				MatchState.boostsUsed += 1
				task.spawn(function()
					pcall(function()
						RequestRemote:InvokeServer("TimeBoost")
					end)
				end)
			end
		end
	end
end))

trackConn(LocalPlayer.Idled:Connect(function()
	if not UNLOADED and fAntiAfk:get() then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end))

-- ============================================================================
-- Unload Hook & Startup
-- ============================================================================
_G.PawHubUnload = function()
	if UNLOADED then return end
	UNLOADED = true
	MatchState.turnToken += 1
	for _, conn in ipairs(connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(connections)
	pcall(function() sugGui:Destroy() end)
	pcall(function() window:destroy() end)
	if _G.PawHubUnload then
		_G.PawHubUnload = nil
	end
end

loadDictionaryAsync(function(count)
	if UNLOADED then return end
	lblDict.Text = string.format("Dictionary: %d words", count)
	window:notify({
		title = "Word Battle",
		description = string.format("Loaded %d English words.", count),
		duration = 3,
	})
end)
