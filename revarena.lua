if not game:IsLoaded() then
	game.Loaded:Wait()
end

-- Loads the UI library from GitHub.
local URL = "https://raw.githubusercontent.com/sheenmuedev/pawui/refs/heads/main/pawui.lua"
local UI = loadstring(game:HttpGet(URL .. "?t=" .. os.time()))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local userGameSettings = nil
pcall(function()
	userGameSettings = UserSettings():GetService("UserGameSettings")
end)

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

local function createDrawing(kind, props)
	local ok, obj = pcall(function()
		local d = Drawing.new(kind)
		for k, v in pairs(props) do
			d[k] = v
		end
		return d
	end)
	return ok and obj or nil
end

local R15_BONES = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
}

local R6_BONES = {
	{ "Head", "Torso" },
	{ "Torso", "Left Arm" },
	{ "Torso", "Right Arm" },
	{ "Torso", "Left Leg" },
	{ "Torso", "Right Leg" },
}

local CLOSEST_PARTS = { "Head", "UpperTorso", "Torso", "HumanoidRootPart", "LeftUpperArm", "RightUpperArm" }

local function makeFileStorage(folder)
	if type(writefile) ~= "function" or type(readfile) ~= "function" or type(listfiles) ~= "function" then
		return nil
	end
	local function ensureDir()
		if type(isfolder) == "function" and type(makefolder) == "function" then
			local acc = ""
			for part in string.gmatch(folder, "[^/]+") do
				acc = acc == "" and part or (acc .. "/" .. part)
				if not isfolder(acc) then
					pcall(makefolder, acc)
				end
			end
		end
	end
	ensureDir()
	local function pathFor(name)
		local safe = string.gsub(tostring(name), "[^%w_%-%s]", "")
		safe = string.match(safe, "^%s*(.-)%s*$") or ""
		if safe == "" then safe = "config" end
		return folder .. "/" .. safe .. ".json"
	end
	return {
		list = function()
			ensureDir()
			local names = {}
			local ok, files = pcall(listfiles, folder)
			if ok and type(files) == "table" then
				for _, f in ipairs(files) do
					local name = string.match(f, "([^/\\]+)%.json$")
					if name then table.insert(names, name) end
				end
			end
			table.sort(names)
			return names
		end,
		read = function(name)
			local p = pathFor(name)
			if type(isfile) == "function" and not isfile(p) then return nil end
			local ok, data = pcall(readfile, p)
			return ok and data or nil
		end,
		write = function(name, data)
			ensureDir()
			pcall(writefile, pathFor(name), data)
		end,
		delete = function(name)
			if type(delfile) == "function" then
				pcall(delfile, pathFor(name))
			end
		end,
	}
end

local function openMenu()
	local window = UI.new({
		name = "PawHub",
		watermark = "PawHub",
		key = Enum.KeyCode.Delete,
		accent = Color3.fromRGB(255, 145, 180),
		textsize = 13,
		storage = makeFileStorage("PawHub/configs"),
	})
	keepOnTop(window)

	local home = window:page({ name = "Home" })
	local Combat = window:page({ name = "Combat" })
	local Visuals = window:page({ name = "Visuals" })

	local espSection = Visuals:section({ name = "ESP", side = "left", size = 315 })
	local overlaySection = Visuals:section({ name = "Overlay ESP", side = "right", size = 260 })

	local localPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
	local espState = {
		highlight = false,
		depthMode = Enum.HighlightDepthMode.Occluded,
		outlineColor = Color3.fromRGB(255, 145, 180),
		fillColor = Color3.fromRGB(255, 145, 180),
		fillTransparency = 1,
		outlineTransparency = 0,
		teamCheck = false,
		teamColor = false,
		targetNpcs = true,
		maxDistance = 5000,
		nameTags = false,
		showDistance = false,
		healthBar = false,
		healthText = false,
		boxes = false,
		skeleton = false,
		tracers = false,
		tracerOrigin = "Bottom",
		overlayColor = Color3.fromRGB(255, 145, 180),
	}

	local espConns = {}
	local tracerLines = {}
	local boxDrawings = {}
	local skeletonLines = {}
	local prevEspTargets = {}
	local npcCache = {}
	local npcConns = {}
	local renderConn = nil

	local function anyEspEnabled()
		return espState.highlight
			or espState.nameTags
			or espState.showDistance
			or espState.healthBar
			or espState.healthText
			or espState.boxes
			or espState.skeleton
			or espState.tracers
	end

	local function getRoot(character)
		return character:FindFirstChild("HumanoidRootPart")
			or character:FindFirstChild("Torso")
			or character:FindFirstChild("UpperTorso")
			or character:FindFirstChild("Head")
			or character.PrimaryPart
			or character:FindFirstChildWhichIsA("BasePart")
	end

	local function getCharacter(player)
		if not player or not player.Parent then return nil end
		local char = player.Character
		if char and char.Parent then return char end
		local inWs = Workspace:FindFirstChild(player.Name)
		if inWs and inWs:IsA("Model") and inWs:FindFirstChildOfClass("Humanoid") then
			return inWs
		end
		return nil
	end

	local function isAlive(humanoid, character)
		if not humanoid or not humanoid.Parent then return false end
		if humanoid.Health <= 0.05 or humanoid:GetState() == Enum.HumanoidStateType.Dead then
			return false
		end
		if character then
			if character:GetAttribute("Dead") == true or character:GetAttribute("IsDead") == true then
				return false
			end
			if character:FindFirstChild("Dead") then
				return false
			end
			if string.find(string.lower(character.Name), "corpse") then
				return false
			end
			local head = character:FindFirstChild("Head")
			local hrp = character:FindFirstChild("HumanoidRootPart")
			if head and hrp and (head.Position - hrp.Position).Magnitude > 6 then
				return false
			end
		end
		return true
	end

	local function isRagdolled(humanoid, character)
		if not humanoid or not character then return false end
		if humanoid.PlatformStand or humanoid:GetState() == Enum.HumanoidStateType.Physics then
			return true
		end
		if character:GetAttribute("Ragdoll") == true
			or character:GetAttribute("Ragdolled") == true
			or character:GetAttribute("Knocked") == true then
			return true
		end
		if character:FindFirstChild("Ragdoll")
			or character:FindFirstChild("Ragdolled")
			or character:FindFirstChild("RagdollConstraints")
			or character:FindFirstChildWhichIsA("BallSocketConstraint", true) then
			return true
		end
		return false
	end

	local function isCharacterInvisible(character)
		if not character then return true end
		if character:GetAttribute("Invisible") == true then return true end
		local checkPart = character:FindFirstChild("Head")
			or character:FindFirstChild("UpperTorso")
			or character:FindFirstChild("Torso")
		if checkPart and checkPart:IsA("BasePart") and checkPart.Transparency >= 0.95 then
			return true
		end
		return false
	end

	local function validatePlayerTarget(player, checkTeam, ignoreForceField)
		if player == localPlayer or not player.Parent then return nil end
		local character = getCharacter(player)
		if not character then return nil end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not isAlive(humanoid, character) then return nil end
		local root = getRoot(character)
		if not root then return nil end
		if ignoreForceField and character:FindFirstChildOfClass("ForceField") then
			return nil
		end
		if checkTeam and localPlayer.Team and player.Team == localPlayer.Team then
			return nil
		end
		return character, humanoid, root
	end

	local function isTargetValid(player, checkTeam, ignoreForceField)
		return validatePlayerTarget(player, checkTeam, ignoreForceField) ~= nil
	end

	local function registerNpc(obj)
		if obj:IsA("Humanoid") and obj.Parent and obj.Parent:IsA("Model") then
			npcCache[obj.Parent] = true
		end
	end

	for _, obj in ipairs(Workspace:GetDescendants()) do
		registerNpc(obj)
	end
	table.insert(npcConns, Workspace.DescendantAdded:Connect(registerNpc))
	table.insert(npcConns, Workspace.DescendantRemoving:Connect(function(obj)
		if npcCache[obj] then
			npcCache[obj] = nil
		elseif obj:IsA("Humanoid") and obj.Parent then
			npcCache[obj.Parent] = nil
		end
	end))

	local function getTargetEntities(includeNpcs, checkTeam, ignoreForceField)
		local results = {}
		local playerChars = {}
		local localChar = getCharacter(localPlayer)
		if localChar then playerChars[localChar] = true end

		for _, player in Players:GetPlayers() do
			local char, hum, root = validatePlayerTarget(player, checkTeam, ignoreForceField)
			if char then
				playerChars[char] = true
				table.insert(results, {
					key = player,
					player = player,
					character = char,
					name = player.DisplayName,
					humanoid = hum,
					root = root,
				})
			else
				local rawChar = getCharacter(player)
				if rawChar then playerChars[rawChar] = true end
			end
		end

		if includeNpcs then
			for model in pairs(npcCache) do
				if not model.Parent or playerChars[model] or Players:GetPlayerFromCharacter(model) then
					if not model.Parent then npcCache[model] = nil end
					continue
				end
				local hum = model:FindFirstChildOfClass("Humanoid")
				local root = getRoot(model)
				if hum and isAlive(hum, model) and root then
					if not (ignoreForceField and model:FindFirstChildOfClass("ForceField")) then
						table.insert(results, {
							key = model,
							player = nil,
							character = model,
							name = model.Name,
							humanoid = hum,
							root = root,
						})
					end
				end
			end
		end

		return results
	end

	local function getEspColor(player, fallback)
		if espState.teamColor and player and player.Team and player.TeamColor then
			return player.TeamColor.Color
		end
		return fallback
	end

	local function applyHighlightProps(outline, player)
		local col = getEspColor(player, espState.outlineColor)
		outline.OutlineColor = col
		outline.FillColor = (espState.teamColor and player) and col or espState.fillColor
		outline.FillTransparency = espState.fillTransparency
		outline.OutlineTransparency = espState.outlineTransparency
		outline.DepthMode = espState.depthMode
	end

	local function removeVisualsByKey(key, character)
		if not character and typeof(key) == "Instance" then
			if key:IsA("Player") then
				character = getCharacter(key)
			elseif key:IsA("Model") then
				character = key
			end
		end
		if character then
			local h = character:FindFirstChild("PawHubHighlight")
			if h then h:Destroy() end
			local b = character:FindFirstChild("PawHubESP")
			if b then b:Destroy() end
		end
		if tracerLines[key] then
			pcall(function() tracerLines[key]:Remove() end)
			tracerLines[key] = nil
		end
		if boxDrawings[key] then
			pcall(function() boxDrawings[key]:Remove() end)
			boxDrawings[key] = nil
		end
		if skeletonLines[key] then
			for _, line in ipairs(skeletonLines[key]) do
				pcall(function() line:Remove() end)
			end
			skeletonLines[key] = nil
		end
	end

	local function removePlayerVisuals(player)
		removeVisualsByKey(player, getCharacter(player))
	end

	local function ensureBillboard(character)
		local head = character:FindFirstChild("Head") or getRoot(character)
		if not head then return nil end

		local existing = character:FindFirstChild("PawHubESP")
		if existing then
			if existing.Adornee ~= head then existing.Adornee = head end
			return existing
		end

		local gui = Instance.new("BillboardGui")
		gui.Name = "PawHubESP"
		gui.Adornee = head
		gui.AlwaysOnTop = true
		gui.Size = UDim2.new(0, 200, 0, 38)
		gui.StudsOffset = Vector3.new(0, 2.6, 0)
		gui.Parent = character

		local label = Instance.new("TextLabel")
		label.Name = "Info"
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, 18)
		label.Font = Enum.Font.GothamBold
		label.TextSize = 13
		label.TextStrokeTransparency = 0.2
		label.TextColor3 = espState.overlayColor
		label.Text = ""
		label.Parent = gui

		local barBg = Instance.new("Frame")
		barBg.Name = "HealthBg"
		barBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
		barBg.BorderSizePixel = 0
		barBg.AnchorPoint = Vector2.new(0.5, 0)
		barBg.Position = UDim2.new(0.5, 0, 0, 20)
		barBg.Size = UDim2.new(0, 68, 0, 4)
		barBg.Visible = false
		barBg.Parent = gui

		local barFill = Instance.new("Frame")
		barFill.Name = "Fill"
		barFill.BackgroundColor3 = Color3.fromRGB(90, 235, 130)
		barFill.BorderSizePixel = 0
		barFill.Size = UDim2.new(1, 0, 1, 0)
		barFill.Parent = barBg

		return gui
	end

	local function getTracer(player)
		if not tracerLines[player] then
			tracerLines[player] = createDrawing("Line", { Thickness = 1.5, Transparency = 1, Visible = false })
		end
		return tracerLines[player]
	end

	local function getBox(player)
		if not boxDrawings[player] then
			boxDrawings[player] = createDrawing("Square", { Thickness = 1.5, Filled = false, Transparency = 1, Visible = false })
		end
		return boxDrawings[player]
	end

	local function hideSkeleton(player)
		if skeletonLines[player] then
			for _, line in ipairs(skeletonLines[player]) do
				line.Visible = false
			end
		end
	end

	local function updateSkeleton(player, character, camera, color)
		local bones = character:FindFirstChild("UpperTorso") and R15_BONES or R6_BONES
		if not skeletonLines[player] then
			skeletonLines[player] = {}
			for i = 1, #R15_BONES do
				local l = createDrawing("Line", { Thickness = 1.3, Transparency = 1, Visible = false })
				if l then skeletonLines[player][i] = l end
			end
		end

		local lines = skeletonLines[player]
		for i = 1, #lines do
			local pair = bones[i]
			local line = lines[i]
			if pair and line then
				local p1 = character:FindFirstChild(pair[1])
				local p2 = character:FindFirstChild(pair[2])
				if p1 and p2 and p1:IsA("BasePart") and p2:IsA("BasePart") then
					local s1, on1 = camera:WorldToViewportPoint(p1.Position)
					local s2, on2 = camera:WorldToViewportPoint(p2.Position)
					if (on1 or on2) and s1.Z > 0 and s2.Z > 0 then
						line.From = Vector2.new(s1.X, s1.Y)
						line.To = Vector2.new(s2.X, s2.Y)
						line.Color = color
						line.Visible = true
					else
						line.Visible = false
					end
				else
					line.Visible = false
				end
			elseif line then
				line.Visible = false
			end
		end
	end

	local function updateEsp()
		local camera = Workspace.CurrentCamera
		local localChar = getCharacter(localPlayer)
		local localRoot = localChar and getRoot(localChar)

		local entities = getTargetEntities(espState.targetNpcs, espState.teamCheck, false)
		local activeChars = {}
		local validEntries = {}

		for _, entity in ipairs(entities) do
			activeChars[entity.key] = entity.character
			local dist = (localRoot and entity.root) and (localRoot.Position - entity.root.Position).Magnitude or 0
			entity.dist = dist
			table.insert(validEntries, entity)
		end

		for key, prevChar in pairs(prevEspTargets) do
			if not activeChars[key] then
				removeVisualsByKey(key, prevChar)
			end
		end
		for key in pairs(tracerLines) do
			if not activeChars[key] then removeVisualsByKey(key) end
		end
		for key in pairs(boxDrawings) do
			if not activeChars[key] then removeVisualsByKey(key) end
		end
		for key in pairs(skeletonLines) do
			if not activeChars[key] then removeVisualsByKey(key) end
		end
		prevEspTargets = activeChars

		-- Sort closest-first so Roblox's 31-Highlight engine limit always prioritizes nearby targets
		table.sort(validEntries, function(a, b)
			return a.dist < b.dist
		end)

		local highlightCount = 0
		for _, entry in ipairs(validEntries) do
			local key = entry.key
			local player = entry.player
			local character = entry.character
			local root = entry.root
			local dist = entry.dist
			local humanoid = entry.humanoid
			local inRange = (espState.maxDistance >= 10000) or (not localRoot or not root) or (dist <= espState.maxDistance)
			local color = getEspColor(player, espState.overlayColor)

			-- Highlight (capped at closest 28 to stay under Roblox's 31-Highlight limit)
			local existingHighlight = character:FindFirstChild("PawHubHighlight")
			if espState.highlight and inRange and highlightCount < 28 then
				highlightCount += 1
				if not existingHighlight then
					existingHighlight = Instance.new("Highlight")
					existingHighlight.Name = "PawHubHighlight"
					applyHighlightProps(existingHighlight, player)
					existingHighlight.Parent = character
				else
					applyHighlightProps(existingHighlight, player)
				end
			elseif existingHighlight then
				existingHighlight:Destroy()
			end

			-- Billboard (Name / Distance / Health)
			local wantsOverlay = (espState.nameTags or espState.showDistance or espState.healthBar or espState.healthText) and inRange
			if wantsOverlay then
				local gui = ensureBillboard(character)
				if gui then
					local info = gui:FindFirstChild("Info")
					if info then
						info.TextColor3 = color
						local parts = {}
						if espState.nameTags then
							table.insert(parts, entry.name)
						end
						if espState.healthText and humanoid then
							table.insert(parts, string.format("[%dHP]", math.floor(humanoid.Health + 0.5)))
						end
						if espState.showDistance and root then
							table.insert(parts, string.format("[%dm]", math.floor(dist + 0.5)))
						end
						info.Text = table.concat(parts, " ")
						info.Visible = #parts > 0
					end

					local barBg = gui:FindFirstChild("HealthBg")
					if barBg then
						barBg.Visible = espState.healthBar
						if espState.healthBar and humanoid and humanoid.MaxHealth > 0 then
							local ratio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
							local fill = barBg:FindFirstChild("Fill")
							if fill then
								fill.Size = UDim2.new(ratio, 0, 1, 0)
								fill.BackgroundColor3 = Color3.fromRGB(255 * (1 - ratio), 235 * ratio, 80 * ratio)
							end
						end
					end
				end
			else
				local b = character:FindFirstChild("PawHubESP")
				if b then b:Destroy() end
			end

			-- Tracers
			if espState.tracers and inRange and camera and root then
				local screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
				local line = getTracer(key)
				if line then
					if onScreen and screenPos.Z > 0 then
						local vp = camera.ViewportSize
						local fromPos
						if espState.tracerOrigin == "Center" then
							fromPos = Vector2.new(vp.X / 2, vp.Y / 2)
						elseif espState.tracerOrigin == "Mouse" then
							fromPos = UserInputService:GetMouseLocation()
						else
							fromPos = Vector2.new(vp.X / 2, vp.Y)
						end
						line.From = fromPos
						line.To = Vector2.new(screenPos.X, screenPos.Y)
						line.Color = color
						line.Visible = true
					else
						line.Visible = false
					end
				end
			elseif tracerLines[key] then
				tracerLines[key].Visible = false
			end

			-- 2D Boxes
			if espState.boxes and inRange and camera and root then
				local head = character:FindFirstChild("Head")
				local topWorld = head and (head.Position + Vector3.new(0, 0.75, 0)) or (root.Position + Vector3.new(0, 2.5, 0))
				local botWorld = root.Position - Vector3.new(0, 3.1, 0)
				local topPos, topOn = camera:WorldToViewportPoint(topWorld)
				local botPos, botOn = camera:WorldToViewportPoint(botWorld)
				local box = getBox(key)
				if box then
					if (topOn or botOn) and topPos.Z > 0 and botPos.Z > 0 then
						local h = math.abs(botPos.Y - topPos.Y)
						local w = h * 0.6
						local cx = (topPos.X + botPos.X) * 0.5
						local topY = math.min(topPos.Y, botPos.Y)
						box.Size = Vector2.new(w, h)
						box.Position = Vector2.new(cx - w * 0.5, topY)
						box.Color = color
						box.Visible = true
					else
						box.Visible = false
					end
				end
			elseif boxDrawings[key] then
				boxDrawings[key].Visible = false
			end

			-- Skeleton ESP
			if espState.skeleton and inRange and camera then
				updateSkeleton(key, character, camera, color)
			else
				hideSkeleton(key)
			end
		end
	end

	local function clearAllEspVisuals()
		for key, prevChar in pairs(prevEspTargets) do
			removeVisualsByKey(key, prevChar)
		end
		table.clear(prevEspTargets)
		for _, player in Players:GetPlayers() do
			removePlayerVisuals(player)
		end
		for model in pairs(npcCache) do
			removeVisualsByKey(model, model)
		end
		for key in pairs(tracerLines) do removeVisualsByKey(key) end
		for key in pairs(boxDrawings) do removeVisualsByKey(key) end
		for key in pairs(skeletonLines) do removeVisualsByKey(key) end
	end

	local function syncLoop()
		if anyEspEnabled() then
			if not renderConn then
				renderConn = RunService.RenderStepped:Connect(updateEsp)
				if #espConns == 0 then
					table.insert(espConns, Players.PlayerRemoving:Connect(removePlayerVisuals))
				end
			end
		else
			if renderConn then
				renderConn:Disconnect()
				renderConn = nil
			end
			clearAllEspVisuals()
		end
	end

	local function cleanupAllEsp()
		if renderConn then
			renderConn:Disconnect()
			renderConn = nil
		end
		for _, conn in espConns do
			conn:Disconnect()
		end
		table.clear(espConns)
		for _, conn in npcConns do
			conn:Disconnect()
		end
		table.clear(npcConns)
		clearAllEspVisuals()
	end

	espSection:toggle({ name = "Player Highlight", pointer = "esp_highlight", def = false, callback = function(state)
		espState.highlight = state
		syncLoop()
	end })

	espSection:dropdown({ name = "Highlight Mode", pointer = "esp_depthMode", options = { "Occluded", "AlwaysOnTop" }, def = "Occluded", callback = function(mode)
		espState.depthMode = mode == "AlwaysOnTop" and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
	end })

	espSection:colorpicker({ name = "Outline Color", pointer = "esp_outlineColor", def = espState.outlineColor, callback = function(c)
		espState.outlineColor = c
	end })

	espSection:colorpicker({ name = "Fill Color", pointer = "esp_fillColor", def = espState.fillColor, callback = function(c)
		espState.fillColor = c
	end })

	espSection:slider({ name = "Fill Transparency", pointer = "esp_fillTrans", min = 0, max = 1, rounding = false, def = 1, callback = function(v)
		espState.fillTransparency = v
	end })

	espSection:slider({ name = "Outline Transparency", pointer = "esp_outlineTrans", min = 0, max = 1, rounding = false, def = 0, callback = function(v)
		espState.outlineTransparency = v
	end })

	espSection:toggle({ name = "Team Check", pointer = "esp_teamCheck", def = false, callback = function(state)
		espState.teamCheck = state
	end })

	espSection:toggle({ name = "Use Team Color", pointer = "esp_teamColor", def = false, callback = function(state)
		espState.teamColor = state
	end })

	espSection:toggle({ name = "Target NPCs", pointer = "esp_targetNpcs", def = true, callback = function(state)
		espState.targetNpcs = state
	end })

	espSection:slider({ name = "Max Distance", pointer = "esp_maxDist", min = 50, max = 10000, def = 5000, measurement = "m", callback = function(v)
		espState.maxDistance = v
	end })

	overlaySection:toggle({ name = "Name Tags", pointer = "esp_nameTags", def = false, callback = function(state)
		espState.nameTags = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Distance", pointer = "esp_distance", def = false, callback = function(state)
		espState.showDistance = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Health Bar", pointer = "esp_healthBar", def = false, callback = function(state)
		espState.healthBar = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Health Text", pointer = "esp_healthText", def = false, callback = function(state)
		espState.healthText = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "2D Boxes", pointer = "esp_boxes", def = false, callback = function(state)
		espState.boxes = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Skeleton ESP", pointer = "esp_skeleton", def = false, callback = function(state)
		espState.skeleton = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Tracers", pointer = "esp_tracers", def = false, callback = function(state)
		espState.tracers = state
		syncLoop()
	end })

	overlaySection:dropdown({ name = "Tracer Origin", pointer = "esp_tracerOrigin", options = { "Bottom", "Center", "Mouse" }, def = "Bottom", callback = function(v)
		espState.tracerOrigin = v
	end })

	overlaySection:colorpicker({ name = "Overlay Color", pointer = "esp_overlayColor", def = espState.overlayColor, callback = function(c)
		espState.overlayColor = c
	end })

	-- Combat / Aimbot
	local aimSection = Combat:section({ name = "Aimbot", side = "left", size = 365 })
	local hitboxSection = Combat:section({ name = "Hitbox Expander", side = "left", size = 155 })
	local aimFilterSection = Combat:section({ name = "Targeting & Extras", side = "right", size = 405 })
	local cameraSection = Visuals:section({ name = "Camera", side = "right", size = 90 })

	local aimState = {
		enabled = false,
		aimMethod = "Camera CFrame",
		mode = "Hold Right Click",
		key = "Q",
		targetPart = "Head",
		headChance = 100,
		priority = "Crosshair",
		smoothness = 1,
		fov = 150,
		fovCenter = "Auto",
		showFov = true,
		fovColor = Color3.fromRGB(255, 145, 180),
		stickyTarget = true,
		targetNpcs = true,
		teamCheck = false,
		wallCheck = true,
		ignoreForceField = true,
		ignoreRagdoll = true,
		ignoreInvisible = true,
		targetSnapline = false,
		prediction = 0,
		maxDistance = 1500,
		triggerbot = false,
		triggerDelay = 0.05,
		customFov = false,
		cameraFov = 70,
	}

	local hitboxState = {
		enabled = false,
		part = "Head",
		size = 6,
		transparency = 0.6,
	}
	local hitboxOriginals = {}
	local hitboxConn = nil

	local aimBound = false
	local fovCircle = nil
	local snapLine = nil
	local lockedTarget = nil
	local lockedPartName = nil
	local lastTriggerTime = 0
	local savedCameraFov = nil

	local function getFovCenter(camera)
		local vp = camera.ViewportSize
		local screenCenter = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		if aimState.fovCenter == "Screen Center" then
			return screenCenter
		elseif aimState.fovCenter == "Mouse" then
			return UserInputService:GetMouseLocation()
		end
		-- Auto mode:
		-- Camera CFrame always aligns targets to screen center, so using the unlocked cursor
		-- would eject the target from the FOV circle right after snapping.
		if aimState.aimMethod == "Camera CFrame" then
			return screenCenter
		end
		if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			return screenCenter
		end
		return UserInputService:GetMouseLocation()
	end

	local function isAimActive()
		if not aimState.enabled then return false end
		if aimState.mode == "Always On" then
			return true
		elseif aimState.mode == "Hold Right Click" then
			return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		elseif aimState.mode == "Hold Key" then
			local kc = Enum.KeyCode[aimState.key]
			return kc ~= nil and UserInputService:IsKeyDown(kc)
		end
		return false
	end

	local function safeLookAt(origin, targetPos, fallbackUp)
		local dir = targetPos - origin
		local mag = dir.Magnitude
		if mag < 0.05 then return nil end
		local up = Vector3.new(0, 1, 0)
		if math.abs(dir.Y / mag) > 0.998 then
			up = fallbackUp or Vector3.new(0, 0, 1)
		end
		return CFrame.lookAt(origin, targetPos, up)
	end

	local function computeAimCFrame(camera, targetPos)
		local camCF = camera.CFrame
		local focusPos = camera.Focus.Position
		local relWorld = camCF.Position - focusPos
		local zoom = relWorld.Magnitude
		-- First-person, huge/invalid Focus offset, or target closer than camera orbit distance
		if zoom < 1.5 or zoom > 30 or (targetPos - focusPos).Magnitude <= zoom + 1.0 then
			return safeLookAt(camCF.Position, targetPos, camCF.UpVector)
		end
		-- Third-person / shift-lock: keep exact orbit distance & shoulder offset around Focus
		-- while converging the camera look ray onto targetPos.
		local localRel = camCF:VectorToObjectSpace(relWorld)
		local cf = safeLookAt(focusPos, targetPos, camCF.UpVector)
		if not cf then return nil end
		for _ = 1, 2 do
			local camPos = focusPos + cf:VectorToWorldSpace(localRel)
			local nextCF = safeLookAt(camPos, targetPos, camCF.UpVector)
			if not nextCF then return safeLookAt(camCF.Position, targetPos, camCF.UpVector) end
			cf = nextCF
		end
		return cf
	end

	local function hasLineOfSight(camera, targetPart, character)
		local origin = camera.CFrame.Position
		local direction = targetPart.Position - origin
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.RespectCanCollide = true
		params.IgnoreWater = true
		local ignore = { camera }
		local localChar = getCharacter(localPlayer)
		if localChar then table.insert(ignore, localChar) end
		params.FilterDescendantsInstances = ignore
		local result = Workspace:Raycast(origin, direction, params)
		return result == nil or result.Instance:IsDescendantOf(character)
	end

	local function pickTargetPart(character, camera, center, preferredPartName)
		if preferredPartName then
			local preferred = character:FindFirstChild(preferredPartName)
			if preferred and preferred:IsA("BasePart") then
				return preferred
			end
		end
		if aimState.targetPart ~= "Closest Part" then
			local direct = character:FindFirstChild(aimState.targetPart)
			if direct and direct:IsA("BasePart") then
				return direct
			end
			return getRoot(character)
		end
		local bestPart, bestScreen = nil, math.huge
		for _, name in ipairs(CLOSEST_PARTS) do
			local p = character:FindFirstChild(name)
			if p and p:IsA("BasePart") then
				local sp, on = camera:WorldToViewportPoint(p.Position)
				if on and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d < bestScreen then
						bestScreen = d
						bestPart = p
					end
				end
			end
		end
		return bestPart or getRoot(character)
	end

	local function resolveTargetModel(instance)
		local cur = instance
		while cur and cur ~= Workspace do
			if cur:IsA("Model") and (Players:GetPlayerFromCharacter(cur) or cur:FindFirstChildOfClass("Humanoid")) then
				return cur
			end
			cur = cur.Parent
		end
		return nil
	end

	local function isEntityStillValid(target, camera, center, localRoot)
		if not target or not target.Parent then return nil end
		local character = target:IsA("Player") and getCharacter(target) or target
		if not character or not character.Parent then return nil end
		local hum = character:FindFirstChildOfClass("Humanoid")
		if target:IsA("Player") then
			if not isTargetValid(target, aimState.teamCheck, aimState.ignoreForceField) then
				return nil
			end
		else
			if not aimState.targetNpcs then return nil end
			if not isAlive(hum, character) then return nil end
			if aimState.ignoreForceField and character:FindFirstChildOfClass("ForceField") then return nil end
		end
		if aimState.ignoreRagdoll and isRagdolled(hum, character) then return nil end
		if aimState.ignoreInvisible and isCharacterInvisible(character) then return nil end

		local part = pickTargetPart(character, camera, center, lockedPartName)
		if not part or not part.Parent then return nil end
		if localRoot and (localRoot.Position - part.Position).Magnitude > aimState.maxDistance then
			return nil
		end
		local sp, on = camera:WorldToViewportPoint(part.Position)
		if not on or sp.Z <= 0 then return nil end
		if (Vector2.new(sp.X, sp.Y) - center).Magnitude > aimState.fov * 1.5 then
			return nil
		end
		if aimState.wallCheck and not hasLineOfSight(camera, part, character) then
			return nil
		end
		return part
	end

	local function getBestTarget(camera, center)
		local localChar = getCharacter(localPlayer)
		local localRoot = localChar and getRoot(localChar)

		if aimState.stickyTarget and lockedTarget then
			local stickyPart = isEntityStillValid(lockedTarget, camera, center, localRoot)
			if stickyPart then
				return lockedTarget, stickyPart
			else
				lockedTarget = nil
				lockedPartName = nil
			end
		end

		local bestTarget, bestPart, bestScore = nil, nil, math.huge
		local entities = getTargetEntities(aimState.targetNpcs, aimState.teamCheck, aimState.ignoreForceField)

		for _, entity in ipairs(entities) do
			local character = entity.character
			local worldDist = localRoot and (localRoot.Position - entity.root.Position).Magnitude or 0
			if localRoot and worldDist > aimState.maxDistance + 12 then continue end
			if aimState.ignoreInvisible and isCharacterInvisible(character) then continue end

			local part = pickTargetPart(character, camera, center, nil)
			if not part or not part.Parent then continue end

			if localRoot then
				worldDist = (localRoot.Position - part.Position).Magnitude
				if worldDist > aimState.maxDistance then continue end
			end

			local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
			if not onScreen or screenPos.Z <= 0 then continue end

			local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
			if screenDist > aimState.fov then continue end

			local score = screenDist
			if aimState.priority == "Lowest Health" then
				score = entity.humanoid and entity.humanoid.Health or math.huge
			elseif aimState.priority == "Closest Distance" then
				score = worldDist
			end

			if score >= bestScore then continue end
			if aimState.ignoreRagdoll and isRagdolled(entity.humanoid, character) then continue end
			if aimState.wallCheck and not hasLineOfSight(camera, part, character) then continue end

			bestScore = score
			bestTarget = entity.key
			bestPart = part
		end

		return bestTarget, bestPart
	end

	local function runTriggerbot(camera, center)
		if not aimState.triggerbot then return end
		local now = os.clock()
		if now - lastTriggerTime < aimState.triggerDelay then return end

		local ray = camera:ViewportPointToRay(center.X, center.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { camera }
		local localChar = getCharacter(localPlayer)
		if localChar then table.insert(ignore, localChar) end
		params.FilterDescendantsInstances = ignore

		local result = Workspace:Raycast(ray.Origin, ray.Direction * aimState.maxDistance, params)
		if not result or not result.Instance then return end

		local model = resolveTargetModel(result.Instance)
		if not model or model == localChar then return end
		local targetPlayer = Players:GetPlayerFromCharacter(model)
		local valid = false
		if targetPlayer then
			valid = isTargetValid(targetPlayer, aimState.teamCheck, aimState.ignoreForceField)
		elseif aimState.targetNpcs then
			local hum = model:FindFirstChildOfClass("Humanoid")
			valid = isAlive(hum, model) and not (aimState.ignoreForceField and model:FindFirstChildOfClass("ForceField"))
		end

		if valid then
			local hum = model:FindFirstChildOfClass("Humanoid")
			if (aimState.ignoreRagdoll and isRagdolled(hum, model))
				or (aimState.ignoreInvisible and isCharacterInvisible(model)) then
				valid = false
			end
		end
		if valid then
			lastTriggerTime = now
			pcall(function()
				if type(mouse1click) == "function" then
					mouse1click()
				elseif type(mouse1press) == "function" and type(mouse1release) == "function" then
					mouse1press()
					task.delay(0.02, mouse1release)
				end
			end)
		end
	end

	local function updateAimbot(dt)
		local camera = Workspace.CurrentCamera
		if not camera then return end

		if aimState.customFov then
			if not savedCameraFov then
				savedCameraFov = camera.FieldOfView
			end
			camera.FieldOfView = aimState.cameraFov
		elseif savedCameraFov then
			camera.FieldOfView = savedCameraFov
			savedCameraFov = nil
		end

		local center = getFovCenter(camera)

		if aimState.showFov then
			if not fovCircle then
				fovCircle = createDrawing("Circle", { Thickness = 1.5, NumSides = 64, Filled = false, Transparency = 1, Visible = false })
			end
			if fovCircle then
				fovCircle.Position = center
				fovCircle.Radius = aimState.fov
				fovCircle.Color = aimState.fovColor
				fovCircle.Visible = true
			end
		elseif fovCircle then
			fovCircle.Visible = false
		end

		runTriggerbot(camera, center)

		local active = isAimActive()
		if not active then
			lockedTarget = nil
			lockedPartName = nil
		end

		local targetPlayer, targetPart = getBestTarget(camera, center)
		if targetPlayer ~= lockedTarget then
			lockedPartName = nil
		end

		local hasTarget = targetPart ~= nil
		if fovCircle and fovCircle.Visible then
			fovCircle.Color = hasTarget and Color3.fromRGB(110, 245, 140) or aimState.fovColor
		end

		if aimState.targetSnapline and aimState.enabled and targetPart then
			if not snapLine then
				snapLine = createDrawing("Line", { Thickness = 1.2, Transparency = 1, Visible = false })
			end
			if snapLine then
				local sp, on = camera:WorldToViewportPoint(targetPart.Position)
				if on and sp.Z > 0 then
					snapLine.From = center
					snapLine.To = Vector2.new(sp.X, sp.Y)
					snapLine.Color = active and Color3.fromRGB(110, 245, 140) or aimState.fovColor
					snapLine.Visible = true
				else
					snapLine.Visible = false
				end
			end
		elseif snapLine then
			snapLine.Visible = false
		end

		if not active or not targetPart then return end

		local isNewLock = targetPlayer ~= lockedTarget or not lockedPartName
		lockedTarget = targetPlayer
		if isNewLock then
			if aimState.targetPart == "Head" and aimState.headChance < 100 then
				local roll = math.random(1, 100)
				if roll <= aimState.headChance then
					lockedPartName = "Head"
				else
					local char = targetPlayer:IsA("Player") and getCharacter(targetPlayer) or targetPlayer
					local body = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or getRoot(char))
					lockedPartName = body and body.Name or targetPart.Name
				end
			else
				lockedPartName = targetPart.Name
			end
		end

		local char = targetPlayer:IsA("Player") and getCharacter(targetPlayer) or targetPlayer
		if char and lockedPartName then
			local cached = char:FindFirstChild(lockedPartName)
			if cached and cached:IsA("BasePart") then
				targetPart = cached
			end
		end

		local targetPos = targetPart.Position
		if aimState.prediction > 0 then
			local velPart = (char and getRoot(char)) or targetPart
			local vel = velPart.AssemblyLinearVelocity
			-- Ignore extreme physics/ragdoll spikes so prediction never flings the camera
			if vel.Magnitude < 250 then
				targetPos = targetPos + vel * aimState.prediction
			end
		end

		local delta = targetPos - camera.CFrame.Position
		if delta.Magnitude < 0.1 then return end

		local clampedDt = math.clamp(dt or (1 / 60), 1 / 240, 0.1)
		local alpha = aimState.smoothness >= 1 and 1 or math.clamp(1 - math.pow(1 - aimState.smoothness, clampedDt * 60), 0.01, 1)

		local useMouse = aimState.aimMethod == "Mouse (mousemoverel)" and type(mousemoverel) == "function"
		if useMouse then
			local sp, on = camera:WorldToViewportPoint(targetPos)
			if on and sp.Z > 0 then
				local errX = sp.X - center.X
				local errY = sp.Y - center.Y
				local dx, dy
				if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
					dx = errX * alpha
					dy = errY * alpha
				else
					-- Convert viewport pixel error to Roblox mouse deltas using CameraInput's
					-- ROTATION_SPEED_MOUSE = Vector2.new(1, 0.77) * math.rad(0.5) * effective sensitivity
					local gameSens = (userGameSettings and userGameSettings.MouseSensitivity) or 1
					local sens = math.max(UserInputService.MouseDeltaSensitivity * gameSens, 0.05)
					local vfov = math.rad(math.clamp(camera.FieldOfView, 1, 170))
					local focal = (camera.ViewportSize.Y * 0.5) / math.max(math.tan(vfov * 0.5), 0.01)
					local yawErr = math.atan2(errX, focal)
					local pitchErr = math.atan2(errY, focal)
					local baseRad = math.rad(0.5) * sens
					dx = (yawErr / baseRad) * alpha
					dy = (pitchErr / (baseRad * 0.77)) * alpha
				end
				dx = math.clamp(dx, -250, 250)
				dy = math.clamp(dy, -250, 250)
				if alpha >= 1 or math.abs(dx) >= 0.35 or math.abs(dy) >= 0.35 then
					pcall(mousemoverel, dx, dy)
				end
			end
		else
			local goal = computeAimCFrame(camera, targetPos)
			if not goal then return end
			if alpha >= 1 then
				camera.CFrame = goal
			else
				local camCF = camera.CFrame
				local focusPos = camera.Focus.Position
				local relWorld = camCF.Position - focusPos
				local zoom = relWorld.Magnitude
				local rot = camCF.Rotation:Lerp(goal.Rotation, alpha)
				if zoom >= 1.5 and zoom < 30 and (targetPos - focusPos).Magnitude > zoom + 1.0 then
					local localRel = camCF:VectorToObjectSpace(relWorld)
					camera.CFrame = CFrame.new(focusPos + rot:VectorToWorldSpace(localRel)) * rot
				else
					camera.CFrame = CFrame.new(camCF.Position) * rot
				end
			end
		end
	end

	local function syncAimLoop()
		if not aimState.customFov and savedCameraFov and Workspace.CurrentCamera then
			Workspace.CurrentCamera.FieldOfView = savedCameraFov
			savedCameraFov = nil
		end
		if aimState.enabled or aimState.showFov or aimState.triggerbot or aimState.customFov then
			if not aimBound then
				aimBound = true
				RunService:BindToRenderStep("PawHubAimbot", Enum.RenderPriority.Last.Value + 1, updateAimbot)
			end
		else
			if aimBound then
				aimBound = false
				pcall(function() RunService:UnbindFromRenderStep("PawHubAimbot") end)
			end
			lockedTarget = nil
			lockedPartName = nil
			if fovCircle then fovCircle.Visible = false end
			if snapLine then snapLine.Visible = false end
		end
	end

	local function restorePartHitbox(part)
		local orig = hitboxOriginals[part]
		if orig then
			if part and part.Parent then
				pcall(function()
					part.Size = orig.Size
					part.Transparency = orig.Transparency
					part.CanCollide = orig.CanCollide
					part.Massless = orig.Massless
				end)
			end
			hitboxOriginals[part] = nil
		end
	end

	local function restoreHitboxes()
		for part in pairs(hitboxOriginals) do
			restorePartHitbox(part)
		end
	end

	local function updateHitboxes()
		local entities = getTargetEntities(aimState.targetNpcs, aimState.teamCheck, aimState.ignoreForceField)
		local activeParts = {}
		local targetSize = Vector3.new(hitboxState.size, hitboxState.size, hitboxState.size)
		for _, entity in ipairs(entities) do
			local character = entity.character
			local part = character and character:FindFirstChild(hitboxState.part)
			if part and part:IsA("BasePart") then
				activeParts[part] = true
				if not hitboxOriginals[part] then
					hitboxOriginals[part] = {
						Size = part.Size,
						Transparency = part.Transparency,
						CanCollide = part.CanCollide,
						Massless = part.Massless,
					}
				end
				if part.Size ~= targetSize then part.Size = targetSize end
				if part.Transparency ~= hitboxState.transparency then part.Transparency = hitboxState.transparency end
				if part.CanCollide then part.CanCollide = false end
				if not part.Massless then part.Massless = true end
			end
		end
		for part in pairs(hitboxOriginals) do
			if not activeParts[part] then
				restorePartHitbox(part)
			end
		end
	end

	local function syncHitboxLoop()
		if hitboxState.enabled then
			if not hitboxConn then
				hitboxConn = RunService.Heartbeat:Connect(updateHitboxes)
			end
		else
			if hitboxConn then
				hitboxConn:Disconnect()
				hitboxConn = nil
			end
			restoreHitboxes()
		end
	end

	local function cleanupAllAimbot()
		if aimBound then
			aimBound = false
			pcall(function() RunService:UnbindFromRenderStep("PawHubAimbot") end)
		end
		if hitboxConn then
			hitboxConn:Disconnect()
			hitboxConn = nil
		end
		restoreHitboxes()
		if savedCameraFov and Workspace.CurrentCamera then
			Workspace.CurrentCamera.FieldOfView = savedCameraFov
			savedCameraFov = nil
		end
		lockedTarget = nil
		lockedPartName = nil
		if fovCircle then
			pcall(function() fovCircle:Remove() end)
			fovCircle = nil
		end
		if snapLine then
			pcall(function() snapLine:Remove() end)
			snapLine = nil
		end
	end

	aimSection:toggle({ name = "Aimbot", pointer = "aim_enabled", def = false, callback = function(state)
		aimState.enabled = state
		syncAimLoop()
	end })

	aimSection:dropdown({ name = "Aim Method", pointer = "aim_method", options = { "Camera CFrame", "Mouse (mousemoverel)" }, def = "Camera CFrame", callback = function(m)
		aimState.aimMethod = m
	end })

	aimSection:dropdown({ name = "Aim Mode", pointer = "aim_mode", options = { "Hold Right Click", "Hold Key", "Always On" }, def = "Hold Right Click", callback = function(mode)
		aimState.mode = mode
	end })

	aimSection:keybind({ name = "Aim Key", pointer = "aim_key", def = Enum.KeyCode.Q, callback = function(keyName)
		aimState.key = keyName
	end })

	aimSection:dropdown({ name = "Target Part", pointer = "aim_targetPart", options = { "Head", "HumanoidRootPart", "UpperTorso", "Closest Part" }, def = "Head", callback = function(partName)
		aimState.targetPart = partName
	end })

	aimSection:dropdown({ name = "Target Priority", pointer = "aim_priority", options = { "Crosshair", "Lowest Health", "Closest Distance" }, def = "Crosshair", callback = function(p)
		aimState.priority = p
	end })

	aimSection:slider({ name = "Smoothness", pointer = "aim_smoothness", min = 0.05, max = 1, rounding = false, def = 1, callback = function(v)
		aimState.smoothness = v
	end })

	aimSection:slider({ name = "FOV Radius", pointer = "aim_fov", min = 20, max = 500, def = 150, measurement = "px", callback = function(v)
		aimState.fov = v
	end })

	aimSection:toggle({ name = "Show FOV Circle", pointer = "aim_showFov", def = true, callback = function(state)
		aimState.showFov = state
		syncAimLoop()
	end })

	aimSection:colorpicker({ name = "FOV Color", pointer = "aim_fovColor", def = aimState.fovColor, callback = function(c)
		aimState.fovColor = c
	end })

	aimFilterSection:dropdown({ name = "FOV Center", pointer = "aim_fovCenter", options = { "Auto", "Mouse", "Screen Center" }, def = "Auto", callback = function(v)
		aimState.fovCenter = v
	end })

	aimFilterSection:toggle({ name = "Sticky Target", pointer = "aim_sticky", def = true, callback = function(state)
		aimState.stickyTarget = state
	end })

	aimFilterSection:toggle({ name = "Target NPCs", pointer = "aim_targetNpcs", def = true, callback = function(state)
		aimState.targetNpcs = state
	end })

	aimFilterSection:toggle({ name = "Team Check", pointer = "aim_teamCheck", def = false, callback = function(state)
		aimState.teamCheck = state
	end })

	aimFilterSection:toggle({ name = "Wall Check", pointer = "aim_wallCheck", def = true, callback = function(state)
		aimState.wallCheck = state
	end })

	aimFilterSection:toggle({ name = "Ignore ForceField", pointer = "aim_ignoreFF", def = true, callback = function(state)
		aimState.ignoreForceField = state
	end })

	aimFilterSection:toggle({ name = "Ignore Ragdoll", pointer = "aim_ignoreRagdoll", def = true, callback = function(state)
		aimState.ignoreRagdoll = state
	end })

	aimFilterSection:toggle({ name = "Ignore Invisible", pointer = "aim_ignoreInvis", def = true, callback = function(state)
		aimState.ignoreInvisible = state
	end })

	aimFilterSection:toggle({ name = "Target Snapline", pointer = "aim_snapline", def = false, callback = function(state)
		aimState.targetSnapline = state
	end })

	aimFilterSection:slider({ name = "Prediction", pointer = "aim_prediction", min = 0, max = 0.3, rounding = false, def = 0, callback = function(v)
		aimState.prediction = v
	end })

	aimFilterSection:slider({ name = "Max Distance", pointer = "aim_maxDist", min = 50, max = 5000, def = 1500, measurement = "m", callback = function(v)
		aimState.maxDistance = v
	end })

	aimFilterSection:toggle({ name = "Triggerbot", pointer = "aim_triggerbot", def = false, callback = function(state)
		aimState.triggerbot = state
		syncAimLoop()
	end })

	aimFilterSection:slider({ name = "Trigger Delay", pointer = "aim_triggerDelay", min = 0, max = 0.5, rounding = false, def = 0.05, measurement = "s", callback = function(v)
		aimState.triggerDelay = v
	end })

	aimFilterSection:slider({ name = "Head Chance", pointer = "aim_headChance", min = 0, max = 100, def = 100, measurement = "%", callback = function(v)
		aimState.headChance = v
	end })

	hitboxSection:toggle({ name = "Hitbox Expander", pointer = "hitbox_enabled", def = false, callback = function(state)
		hitboxState.enabled = state
		syncHitboxLoop()
	end })

	hitboxSection:dropdown({ name = "Hitbox Part", pointer = "hitbox_part", options = { "Head", "HumanoidRootPart" }, def = "Head", callback = function(v)
		restoreHitboxes()
		hitboxState.part = v
	end })

	hitboxSection:slider({ name = "Hitbox Size", pointer = "hitbox_size", min = 2, max = 15, def = 6, callback = function(v)
		hitboxState.size = v
	end })

	hitboxSection:slider({ name = "Hitbox Transparency", pointer = "hitbox_trans", min = 0, max = 1, rounding = false, def = 0.6, callback = function(v)
		hitboxState.transparency = v
	end })

	cameraSection:toggle({ name = "Custom FOV", pointer = "cam_customFov", def = false, callback = function(state)
		aimState.customFov = state
		syncAimLoop()
	end })

	cameraSection:slider({ name = "Camera FOV", pointer = "cam_fov", min = 40, max = 120, def = 70, callback = function(v)
		aimState.cameraFov = v
	end })

	local configSection = home:section({ name = "Configs", side = "left", size = 215 })
	configSection:configloader()

	local menu = home:section({ name = "Menu", side = "right", size = 60 })

	menu:button({ name = "Unload", callback = function()
		cleanupAllEsp()
		cleanupAllAimbot()
		window:destroy()
	end })

	syncAimLoop()
	window:notify({ title = "PawHub", description = "Press Del to hide the menu." })
end

openMenu()
