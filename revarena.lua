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

local function openMenu()
	local window = UI.new({
		name = "PawHub",
		watermark = "PawHub 🐾", -- stays on screen when the menu is closed
		key = Enum.KeyCode.Delete, -- Del opens and closes the menu
		accent = Color3.fromRGB(255, 145, 180),
		textsize = 13,
	})
	keepOnTop(window)

	local home = window:page({ name = "Home" })
    local Combat = window:page({ name = "Combat" })
    local Visuals = window:page({ name = "Visuals" })

    local espSection = Visuals:section({ name = "ESP", side = "left", size = 275 })
    local overlaySection = Visuals:section({ name = "Overlay ESP", side = "right", size = 180 })

    local localPlayer = Players.LocalPlayer
    local espState = {
    	highlight = false,
    	depthMode = Enum.HighlightDepthMode.Occluded,
    	outlineColor = Color3.fromRGB(255, 145, 180),
    	fillColor = Color3.fromRGB(255, 145, 180),
    	fillTransparency = 1,
    	outlineTransparency = 0,
    	teamCheck = false,
    	maxDistance = 1000,
    	nameTags = false,
    	showDistance = false,
    	healthBar = false,
    	tracers = false,
    	boxes = false,
    	overlayColor = Color3.fromRGB(255, 145, 180),
    }

    local espConns = {}
    local tracerLines = {}
    local boxDrawings = {}
    local renderConn = nil

    local function anyEspEnabled()
    	return espState.highlight or espState.nameTags or espState.showDistance or espState.healthBar or espState.tracers or espState.boxes
    end

    local function isTargetValid(player, checkTeam)
    	if player == localPlayer then return false end
    	local character = player.Character
    	if not character then return false end
    	local humanoid = character:FindFirstChildOfClass("Humanoid")
    	if not humanoid or humanoid.Health <= 0 then return false end
    	if checkTeam and localPlayer.Team and player.Team == localPlayer.Team then
    		return false
    	end
    	return true
    end

    local function getRoot(character)
    	return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head")
    end

    local function applyHighlightProps(outline)
    	outline.OutlineColor = espState.outlineColor
    	outline.FillColor = espState.fillColor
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
    	gui.Size = UDim2.new(0, 160, 0, 36)
    	gui.StudsOffset = Vector3.new(0, 2.5, 0)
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
    	barBg.Size = UDim2.new(0, 64, 0, 4)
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
    	if tracerLines[player] then return tracerLines[player] end
    	local ok, line = pcall(function()
    		local l = Drawing.new("Line")
    		l.Thickness = 1.5
    		l.Transparency = 1
    		l.Visible = false
    		return l
    	end)
    	if ok and line then
    		tracerLines[player] = line
    		return line
    	end
    	return nil
    end

    local function getBox(player)
    	if boxDrawings[player] then return boxDrawings[player] end
    	local ok, sq = pcall(function()
    		local s = Drawing.new("Square")
    		s.Thickness = 1.5
    		s.Filled = false
    		s.Transparency = 1
    		s.Visible = false
    		return s
    	end)
    	if ok and sq then
    		boxDrawings[player] = sq
    		return sq
    	end
    	return nil
    end

    local function updateEsp()
    	local camera = Workspace.CurrentCamera
    	local localRoot = localPlayer.Character and getRoot(localPlayer.Character)

    	for _, player in Players:GetPlayers() do
    		if not isTargetValid(player, espState.teamCheck) then
    			removePlayerVisuals(player)
    			continue
    		end

    		local character = player.Character
    		local root = getRoot(character)
    		local humanoid = character:FindFirstChildOfClass("Humanoid")
    		local dist = (localRoot and root) and (localRoot.Position - root.Position).Magnitude or 0
    		local inRange = (not localRoot or not root) or (dist <= espState.maxDistance)

    		-- Highlight
    		local existingHighlight = character:FindFirstChild("PawHubHighlight")
    		if espState.highlight and inRange then
    			if not existingHighlight then
    				existingHighlight = Instance.new("Highlight")
    				existingHighlight.Name = "PawHubHighlight"
    				applyHighlightProps(existingHighlight)
    				existingHighlight.Parent = character
    			else
    				applyHighlightProps(existingHighlight)
    			end
    		elseif existingHighlight then
    			existingHighlight:Destroy()
    		end

    		-- Billboard (Name / Distance / Health)
    		local wantsOverlay = (espState.nameTags or espState.showDistance or espState.healthBar) and inRange
    		if wantsOverlay then
    			local gui = ensureBillboard(character)
    			if gui then
    				local info = gui:FindFirstChild("Info")
    				if info then
    					info.TextColor3 = espState.overlayColor
    					local parts = {}
    					if espState.nameTags then
    						table.insert(parts, player.DisplayName)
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
    					line.From = Vector2.new(vp.X / 2, vp.Y)
    					line.To = Vector2.new(screenPos.X, screenPos.Y)
    					line.Color = espState.overlayColor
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
    			local topWorld = head and (head.Position + Vector3.new(0, 0.7, 0)) or (root.Position + Vector3.new(0, 2.5, 0))
    			local botWorld = root.Position - Vector3.new(0, 3, 0)
    			local topPos, topOn = camera:WorldToViewportPoint(topWorld)
    			local botPos, botOn = camera:WorldToViewportPoint(botWorld)
    			local box = getBox(player)
    			if box then
    				if (topOn or botOn) and topPos.Z > 0 and botPos.Z > 0 then
    					local h = math.abs(botPos.Y - topPos.Y)
    					local w = h * 0.6
    					box.Size = Vector2.new(w, h)
    					box.Position = Vector2.new(topPos.X - w / 2, topPos.Y)
    					box.Color = espState.overlayColor
    					box.Visible = true
    				else
    					box.Visible = false
    				end
    			end
    		elseif boxDrawings[player] then
    			boxDrawings[player].Visible = false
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
    	for player, line in tracerLines do
    		pcall(function() line:Remove() end)
    		tracerLines[player] = nil
    	end
    	for player, box in boxDrawings do
    		pcall(function() box:Remove() end)
    		boxDrawings[player] = nil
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

    overlaySection:toggle({ name = "Tracers", def = false, callback = function(state)
    	espState.tracers = state
    	syncLoop()
    end })

    overlaySection:toggle({ name = "Boxes", def = false, callback = function(state)
    	espState.boxes = state
    	syncLoop()
    end })

    overlaySection:colorpicker({ name = "Overlay Color", def = espState.overlayColor, callback = function(c)
    	espState.overlayColor = c
    end })

    -- Combat / Aimbot
    local aimSection = Combat:section({ name = "Aimbot", side = "left", size = 285 })
    local aimFilterSection = Combat:section({ name = "Targeting", side = "right", size = 155 })

    local aimState = {
    	enabled = false,
    	mode = "Hold Right Click",
    	key = "Q",
    	targetPart = "Head",
    	smoothness = 0.25,
    	fov = 150,
    	showFov = false,
    	fovColor = Color3.fromRGB(255, 145, 180),
    	teamCheck = false,
    	wallCheck = false,
    	prediction = 0,
    	maxDistance = 1000,
    }

    local aimBound = false
    local fovCircle = nil

    local function ensureFovCircle()
    	if fovCircle then return fovCircle end
    	local ok, circle = pcall(function()
    		local c = Drawing.new("Circle")
    		c.Thickness = 1.5
    		c.NumSides = 64
    		c.Filled = false
    		c.Transparency = 1
    		c.Visible = false
    		return c
    	end)
    	if ok and circle then
    		fovCircle = circle
    		return circle
    	end
    	return nil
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

    local function getClosestTarget(camera)
    	local center = UserInputService:GetMouseLocation()
    	local localRoot = localPlayer.Character and getRoot(localPlayer.Character)
    	local bestPart, bestDist = nil, aimState.fov

    	for _, player in Players:GetPlayers() do
    		if not isTargetValid(player, aimState.teamCheck) then continue end
    		local character = player.Character
    		local part = character:FindFirstChild(aimState.targetPart) or getRoot(character)
    		if not part then continue end

    		if localRoot and (localRoot.Position - part.Position).Magnitude > aimState.maxDistance then
    			continue
    		end

    		local screenPos, onScreen = camera:WorldToViewportPoint(part.Position)
    		if not onScreen or screenPos.Z <= 0 then continue end

    		local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
    		if screenDist < bestDist then
    			if not aimState.wallCheck or hasLineOfSight(camera, part, character) then
    				bestDist = screenDist
    				bestPart = part
    			end
    		end
    	end

    	return bestPart
    end

    local function updateAimbot()
    	local camera = Workspace.CurrentCamera
    	if not camera then return end

    	if aimState.showFov then
    		local circle = ensureFovCircle()
    		if circle then
    			circle.Position = UserInputService:GetMouseLocation()
    			circle.Radius = aimState.fov
    			circle.Color = aimState.fovColor
    			circle.Visible = true
    		end
    	elseif fovCircle then
    		fovCircle.Visible = false
    	end

    	if not isAimActive() then return end

    	local targetPart = getClosestTarget(camera)
    	if targetPart then
    		local targetPos = targetPart.Position
    		if aimState.prediction > 0 then
    			targetPos = targetPos + targetPart.AssemblyLinearVelocity * aimState.prediction
    		end
    		local goal = CFrame.lookAt(camera.CFrame.Position, targetPos)
    		if aimState.smoothness >= 1 then
    			camera.CFrame = goal
    		else
    			camera.CFrame = camera.CFrame:Lerp(goal, aimState.smoothness)
    		end
    	end
    end

    local function syncAimLoop()
    	if aimState.enabled or aimState.showFov then
    		if not aimBound then
    			aimBound = true
    			RunService:BindToRenderStep("PawHubAimbot", Enum.RenderPriority.Camera.Value + 1, updateAimbot)
    		end
    	else
    		if aimBound then
    			aimBound = false
    			pcall(function() RunService:UnbindFromRenderStep("PawHubAimbot") end)
    		end
    		if fovCircle then
    			fovCircle.Visible = false
    		end
    	end
    end

    local function cleanupAllAimbot()
    	if aimBound then
    		aimBound = false
    		pcall(function() RunService:UnbindFromRenderStep("PawHubAimbot") end)
    	end
    	if fovCircle then
    		pcall(function() fovCircle:Remove() end)
    		fovCircle = nil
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

    aimSection:dropdown({ name = "Target Part", options = { "Head", "HumanoidRootPart", "UpperTorso" }, def = "Head", callback = function(partName)
    	aimState.targetPart = partName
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

    aimFilterSection:toggle({ name = "Team Check", def = false, callback = function(state)
    	aimState.teamCheck = state
    end })

    aimFilterSection:toggle({ name = "Wall Check", def = false, callback = function(state)
    	aimState.wallCheck = state
    end })

    aimFilterSection:slider({ name = "Prediction", min = 0, max = 0.3, rounding = false, def = 0, callback = function(v)
    	aimState.prediction = v
    end })

    aimFilterSection:slider({ name = "Max Distance", min = 50, max = 2000, def = 1000, measurement = "m", callback = function(v)
    	aimState.maxDistance = v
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