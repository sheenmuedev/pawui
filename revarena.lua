-- Loads the UI library from GitHub.
local URL = "https://raw.githubusercontent.com/sheenmuedev/pawui/refs/heads/main/pawui.lua"
local UI = loadstring(game:HttpGet(URL))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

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

local function openMenu()
	local window = UI.new({
		name = "PawHub",
		watermark = "PawHub 🐾",
		key = Enum.KeyCode.Delete,
		accent = Color3.fromRGB(255, 145, 180),
		textsize = 13,
	})
	keepOnTop(window)

	local home = window:page({ name = "Home" })
	local Combat = window:page({ name = "Combat" })
	local Visuals = window:page({ name = "Visuals" })

	local espSection = Visuals:section({ name = "ESP", side = "left", size = 295 })
	local overlaySection = Visuals:section({ name = "Overlay ESP", side = "right", size = 260 })

	local localPlayer = Players.LocalPlayer
	local espState = {
		highlight = false,
		depthMode = Enum.HighlightDepthMode.Occluded,
		outlineColor = Color3.fromRGB(255, 145, 180),
		fillColor = Color3.fromRGB(255, 145, 180),
		fillTransparency = 1,
		outlineTransparency = 0,
		teamCheck = false,
		teamColor = false,
		maxDistance = 1000,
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

	local function isTargetValid(player, checkTeam, ignoreForceField)
		if player == localPlayer then return false end
		local character = player.Character
		if not character then return false end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then return false end
		if ignoreForceField and character:FindFirstChildOfClass("ForceField") then
			return false
		end
		if checkTeam and localPlayer.Team and player.Team == localPlayer.Team then
			return false
		end
		return true
	end

	local function getRoot(character)
		return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
	end

	local function getEspColor(player, fallback)
		if espState.teamColor and player.Team and player.TeamColor then
			return player.TeamColor.Color
		end
		return fallback
	end

	local function applyHighlightProps(outline, player)
		local col = getEspColor(player, espState.outlineColor)
		outline.OutlineColor = col
		outline.FillColor = espState.teamColor and col or espState.fillColor
		outline.FillTransparency = espState.fillTransparency
		outline.OutlineTransparency = espState.outlineTransparency
		outline.DepthMode = espState.depthMode
	end

	local function removePlayerVisuals(player)
		if player.Character then
			local h = player.Character:FindFirstChild("PawHubHighlight")
			if h then h:Destroy() end
			local b = player.Character:FindFirstChild("PawHubESP")
			if b then b:Destroy() end
		end
		if tracerLines[player] then
			pcall(function() tracerLines[player]:Remove() end)
			tracerLines[player] = nil
		end
		if boxDrawings[player] then
			pcall(function() boxDrawings[player]:Remove() end)
			boxDrawings[player] = nil
		end
		if skeletonLines[player] then
			for _, line in ipairs(skeletonLines[player]) do
				pcall(function() line:Remove() end)
			end
			skeletonLines[player] = nil
		end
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
				if p1 and p2 then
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
		local localRoot = localPlayer.Character and getRoot(localPlayer.Character)

		for _, player in Players:GetPlayers() do
			if not isTargetValid(player, espState.teamCheck, false) then
				removePlayerVisuals(player)
				continue
			end

			local character = player.Character
			local root = getRoot(character)
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local dist = (localRoot and root) and (localRoot.Position - root.Position).Magnitude or 0
			local inRange = (not localRoot or not root) or (dist <= espState.maxDistance)
			local color = getEspColor(player, espState.overlayColor)

			-- Highlight
			local existingHighlight = character:FindFirstChild("PawHubHighlight")
			if espState.highlight and inRange then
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
							table.insert(parts, player.DisplayName)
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
				local line = getTracer(player)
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
			elseif tracerLines[player] then
				tracerLines[player].Visible = false
			end

			-- 2D Boxes
			if espState.boxes and inRange and camera and root then
				local head = character:FindFirstChild("Head")
				local topWorld = head and (head.Position + Vector3.new(0, 0.75, 0)) or (root.Position + Vector3.new(0, 2.5, 0))
				local botWorld = root.Position - Vector3.new(0, 3.1, 0)
				local topPos, topOn = camera:WorldToViewportPoint(topWorld)
				local botPos, botOn = camera:WorldToViewportPoint(botWorld)
				local box = getBox(player)
				if box then
					if (topOn or botOn) and topPos.Z > 0 and botPos.Z > 0 then
						local h = math.abs(botPos.Y - topPos.Y)
						local w = h * 0.6
						box.Size = Vector2.new(w, h)
						box.Position = Vector2.new(topPos.X - w / 2, topPos.Y)
						box.Color = color
						box.Visible = true
					else
						box.Visible = false
					end
				end
			elseif boxDrawings[player] then
				boxDrawings[player].Visible = false
			end

			-- Skeleton ESP
			if espState.skeleton and inRange and camera then
				updateSkeleton(player, character, camera, color)
			else
				hideSkeleton(player)
			end
		end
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
			for _, player in Players:GetPlayers() do
				removePlayerVisuals(player)
			end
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
		for _, player in Players:GetPlayers() do
			removePlayerVisuals(player)
		end
	end

	espSection:toggle({ name = "Player Highlight", def = false, callback = function(state)
		espState.highlight = state
		syncLoop()
	end })

	espSection:dropdown({ name = "Highlight Mode", options = { "Occluded", "AlwaysOnTop" }, def = "Occluded", callback = function(mode)
		espState.depthMode = mode == "AlwaysOnTop" and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
	end })

	espSection:colorpicker({ name = "Outline Color", def = espState.outlineColor, callback = function(c)
		espState.outlineColor = c
	end })

	espSection:colorpicker({ name = "Fill Color", def = espState.fillColor, callback = function(c)
		espState.fillColor = c
	end })

	espSection:slider({ name = "Fill Transparency", min = 0, max = 1, rounding = false, def = 1, callback = function(v)
		espState.fillTransparency = v
	end })

	espSection:slider({ name = "Outline Transparency", min = 0, max = 1, rounding = false, def = 0, callback = function(v)
		espState.outlineTransparency = v
	end })

	espSection:toggle({ name = "Team Check", def = false, callback = function(state)
		espState.teamCheck = state
	end })

	espSection:toggle({ name = "Use Team Color", def = false, callback = function(state)
		espState.teamColor = state
	end })

	espSection:slider({ name = "Max Distance", min = 50, max = 2000, def = 1000, measurement = "m", callback = function(v)
		espState.maxDistance = v
	end })

	overlaySection:toggle({ name = "Name Tags", def = false, callback = function(state)
		espState.nameTags = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Distance", def = false, callback = function(state)
		espState.showDistance = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Health Bar", def = false, callback = function(state)
		espState.healthBar = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Health Text", def = false, callback = function(state)
		espState.healthText = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "2D Boxes", def = false, callback = function(state)
		espState.boxes = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Skeleton ESP", def = false, callback = function(state)
		espState.skeleton = state
		syncLoop()
	end })

	overlaySection:toggle({ name = "Tracers", def = false, callback = function(state)
		espState.tracers = state
		syncLoop()
	end })

	overlaySection:dropdown({ name = "Tracer Origin", options = { "Bottom", "Center", "Mouse" }, def = "Bottom", callback = function(v)
		espState.tracerOrigin = v
	end })

	overlaySection:colorpicker({ name = "Overlay Color", def = espState.overlayColor, callback = function(c)
		espState.overlayColor = c
	end })

	-- Combat / Aimbot
	local aimSection = Combat:section({ name = "Aimbot", side = "left", size = 325 })
	local aimFilterSection = Combat:section({ name = "Targeting & Extras", side = "right", size = 310 })

	local aimState = {
		enabled = false,
		mode = "Hold Right Click",
		key = "Q",
		targetPart = "Head",
		priority = "Crosshair",
		smoothness = 0.25,
		fov = 150,
		fovCenter = "Mouse",
		showFov = false,
		fovColor = Color3.fromRGB(255, 145, 180),
		stickyTarget = true,
		teamCheck = false,
		wallCheck = false,
		ignoreForceField = true,
		targetSnapline = false,
		prediction = 0,
		maxDistance = 1000,
		triggerbot = false,
		triggerDelay = 0.05,
	}

	local aimBound = false
	local fovCircle = nil
	local snapLine = nil
	local lockedTarget = nil
	local lastTriggerTime = 0

	local function getFovCenter(camera)
		if aimState.fovCenter == "Screen Center" then
			local vp = camera.ViewportSize
			return Vector2.new(vp.X / 2, vp.Y / 2)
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

	local function hasLineOfSight(camera, targetPart, character)
		local origin = camera.CFrame.Position
		local direction = targetPart.Position - origin
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { camera }
		if localPlayer.Character then table.insert(ignore, localPlayer.Character) end
		params.FilterDescendantsInstances = ignore
		local result = Workspace:Raycast(origin, direction, params)
		return result == nil or result.Instance:IsDescendantOf(character)
	end

	local function pickTargetPart(character, camera, center)
		if aimState.targetPart ~= "Closest Part" then
			return character:FindFirstChild(aimState.targetPart) or getRoot(character)
		end
		local bestPart, bestScreen = nil, math.huge
		for _, name in ipairs(CLOSEST_PARTS) do
			local p = character:FindFirstChild(name)
			if p then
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

	local function isLockedStillValid(player, camera, center, localRoot)
		if not player or not isTargetValid(player, aimState.teamCheck, aimState.ignoreForceField) then
			return nil
		end
		local character = player.Character
		local part = pickTargetPart(character, camera, center)
		if not part then return nil end
		if localRoot and (localRoot.Position - part.Position).Magnitude > aimState.maxDistance then
			return nil
		end
		local sp, on = camera:WorldToViewportPoint(part.Position)
		if not on or sp.Z <= 0 then return nil end
		if (Vector2.new(sp.X, sp.Y) - center).Magnitude > aimState.fov * 1.25 then
			return nil
		end
		if aimState.wallCheck and not hasLineOfSight(camera, part, character) then
			return nil
		end
		return part
	end

	local function getBestTarget(camera, center)
		local localRoot = localPlayer.Character and getRoot(localPlayer.Character)

		if aimState.stickyTarget and lockedTarget then
			local stickyPart = isLockedStillValid(lockedTarget, camera, center, localRoot)
			if stickyPart then
				return lockedTarget, stickyPart
			end
		end

		local bestPlayer, bestPart, bestScore = nil, nil, math.huge

		for _, player in Players:GetPlayers() do
			if not isTargetValid(player, aimState.teamCheck, aimState.ignoreForceField) then continue end
			local character = player.Character
			local part = pickTargetPart(character, camera, center)
			if not part then continue end

			local worldDist = localRoot and (localRoot.Position - part.Position).Magnitude or 0
			if localRoot and worldDist > aimState.maxDistance then continue end

			local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
			if not onScreen or screenPos.Z <= 0 then continue end

			local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
			if screenDist > aimState.fov then continue end

			if aimState.wallCheck and not hasLineOfSight(camera, part, character) then continue end

			local score = screenDist
			if aimState.priority == "Lowest Health" then
				local hum = character:FindFirstChildOfClass("Humanoid")
				score = hum and hum.Health or math.huge
			elseif aimState.priority == "Closest Distance" then
				score = worldDist
			end

			if score < bestScore then
				bestScore = score
				bestPlayer = player
				bestPart = part
			end
		end

		return bestPlayer, bestPart
	end

	local function runTriggerbot(camera, center)
		if not aimState.triggerbot then return end
		local now = os.clock()
		if now - lastTriggerTime < aimState.triggerDelay then return end

		local ray = camera:ViewportPointToRay(center.X, center.Y)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { camera }
		if localPlayer.Character then table.insert(ignore, localPlayer.Character) end
		params.FilterDescendantsInstances = ignore

		local result = Workspace:Raycast(ray.Origin, ray.Direction * aimState.maxDistance, params)
		if not result or not result.Instance then return end

		local model = result.Instance:FindFirstAncestorOfClass("Model")
		local targetPlayer = model and Players:GetPlayerFromCharacter(model)
		if targetPlayer and isTargetValid(targetPlayer, aimState.teamCheck, aimState.ignoreForceField) then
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
		end

		local targetPlayer, targetPart = getBestTarget(camera, center)

		if aimState.targetSnapline and aimState.enabled and targetPart then
			if not snapLine then
				snapLine = createDrawing("Line", { Thickness = 1.2, Transparency = 1, Visible = false })
			end
			if snapLine then
				local sp, on = camera:WorldToViewportPoint(targetPart.Position)
				if on and sp.Z > 0 then
					snapLine.From = center
					snapLine.To = Vector2.new(sp.X, sp.Y)
					snapLine.Color = aimState.fovColor
					snapLine.Visible = true
				else
					snapLine.Visible = false
				end
			end
		elseif snapLine then
			snapLine.Visible = false
		end

		if not active then return end

		lockedTarget = targetPlayer
		if targetPart then
			local targetPos = targetPart.Position
			if aimState.prediction > 0 then
				targetPos = targetPos + targetPart.AssemblyLinearVelocity * aimState.prediction
			end
			local goal = CFrame.lookAt(camera.CFrame.Position, targetPos)
			if aimState.smoothness >= 1 then
				camera.CFrame = goal
			else
				local alpha = math.clamp(1 - math.exp(-aimState.smoothness * (dt or 1/60) * 60), 0.01, 1)
				camera.CFrame = camera.CFrame:Lerp(goal, alpha)
			end
		end
	end

	local function syncAimLoop()
		if aimState.enabled or aimState.showFov or aimState.triggerbot then
			if not aimBound then
				aimBound = true
				RunService:BindToRenderStep("PawHubAimbot", Enum.RenderPriority.Camera.Value + 1, updateAimbot)
			end
		else
			if aimBound then
				aimBound = false
				pcall(function() RunService:UnbindFromRenderStep("PawHubAimbot") end)
			end
			lockedTarget = nil
			if fovCircle then fovCircle.Visible = false end
			if snapLine then snapLine.Visible = false end
		end
	end

	local function cleanupAllAimbot()
		if aimBound then
			aimBound = false
			pcall(function() RunService:UnbindFromRenderStep("PawHubAimbot") end)
		end
		lockedTarget = nil
		if fovCircle then
			pcall(function() fovCircle:Remove() end)
			fovCircle = nil
		end
		if snapLine then
			pcall(function() snapLine:Remove() end)
			snapLine = nil
		end
	end

	aimSection:toggle({ name = "Aimbot", def = false, callback = function(state)
		aimState.enabled = state
		syncAimLoop()
	end })

	aimSection:dropdown({ name = "Aim Mode", options = { "Hold Right Click", "Hold Key", "Always On" }, def = "Hold Right Click", callback = function(mode)
		aimState.mode = mode
	end })

	aimSection:keybind({ name = "Aim Key", def = Enum.KeyCode.Q, callback = function(keyName)
		aimState.key = keyName
	end })

	aimSection:dropdown({ name = "Target Part", options = { "Head", "HumanoidRootPart", "UpperTorso", "Closest Part" }, def = "Head", callback = function(partName)
		aimState.targetPart = partName
	end })

	aimSection:dropdown({ name = "Target Priority", options = { "Crosshair", "Lowest Health", "Closest Distance" }, def = "Crosshair", callback = function(p)
		aimState.priority = p
	end })

	aimSection:slider({ name = "Smoothness", min = 0.05, max = 1, rounding = false, def = 0.25, callback = function(v)
		aimState.smoothness = v
	end })

	aimSection:slider({ name = "FOV Radius", min = 20, max = 500, def = 150, measurement = "px", callback = function(v)
		aimState.fov = v
	end })

	aimSection:toggle({ name = "Show FOV Circle", def = false, callback = function(state)
		aimState.showFov = state
		syncAimLoop()
	end })

	aimSection:colorpicker({ name = "FOV Color", def = aimState.fovColor, callback = function(c)
		aimState.fovColor = c
	end })

	aimFilterSection:dropdown({ name = "FOV Center", options = { "Mouse", "Screen Center" }, def = "Mouse", callback = function(v)
		aimState.fovCenter = v
	end })

	aimFilterSection:toggle({ name = "Sticky Target", def = true, callback = function(state)
		aimState.stickyTarget = state
	end })

	aimFilterSection:toggle({ name = "Team Check", def = false, callback = function(state)
		aimState.teamCheck = state
	end })

	aimFilterSection:toggle({ name = "Wall Check", def = false, callback = function(state)
		aimState.wallCheck = state
	end })

	aimFilterSection:toggle({ name = "Ignore ForceField", def = true, callback = function(state)
		aimState.ignoreForceField = state
	end })

	aimFilterSection:toggle({ name = "Target Snapline", def = false, callback = function(state)
		aimState.targetSnapline = state
	end })

	aimFilterSection:slider({ name = "Prediction", min = 0, max = 0.3, rounding = false, def = 0, callback = function(v)
		aimState.prediction = v
	end })

	aimFilterSection:slider({ name = "Max Distance", min = 50, max = 2000, def = 1000, measurement = "m", callback = function(v)
		aimState.maxDistance = v
	end })

	aimFilterSection:toggle({ name = "Triggerbot", def = false, callback = function(state)
		aimState.triggerbot = state
		syncAimLoop()
	end })

	aimFilterSection:slider({ name = "Trigger Delay", min = 0, max = 0.5, rounding = false, def = 0.05, measurement = "s", callback = function(v)
		aimState.triggerDelay = v
	end })

	local menu = home:section({ name = "Menu", side = "right", size = 60 })

	menu:button({ name = "Unload", callback = function()
		cleanupAllEsp()
		cleanupAllAimbot()
		window:destroy()
	end })

	window:notify({ title = "PawHub", description = "Press Del to hide the menu." })
end

openMenu()
