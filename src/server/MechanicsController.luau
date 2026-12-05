--!strict

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))
local PlayerDataManager = require(script.Parent:WaitForChild("PlayerDataManager"))

local MechanicsController = {}

local function getPlayerFromHit(hit: BasePart): (Player?, Model?, Humanoid?)
	local character = hit.Parent
	if not character or not character:IsA("Model") then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil, nil, nil
	end
	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return nil, nil, nil
	end
	return player, character, humanoid
end

function MechanicsController.Start()
	local remotes = Remotes.GetAll()

	local jumpDebounce: { [Player]: number } = {}
	local killDebounce: { [Player]: number } = {}
	local finishDebounce: { [Player]: number } = {}
	local portalDebounce: { [Player]: number } = {}
	local speedBoostCooldownUntil: { [Player]: number } = {}
	local currentBoostEndAt: { [Player]: number } = {}
	local activeBoostToken: { [Player]: number } = {}
	local respawnDebounce: { [Player]: number } = {}

	Players.PlayerRemoving:Connect(function(player: Player)
		jumpDebounce[player] = nil
		killDebounce[player] = nil
		finishDebounce[player] = nil
		portalDebounce[player] = nil
		speedBoostCooldownUntil[player] = nil
		currentBoostEndAt[player] = nil
		activeBoostToken[player] = nil
		respawnDebounce[player] = nil
	end)

	-- Ensure respawned characters inherit active speed boost if still within duration
	local function bindCharacterSpeed(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			local humanoid = character:WaitForChild("Humanoid", 10)
			if humanoid and humanoid:IsA("Humanoid") then
				local boostEnd = currentBoostEndAt[player] or 0
				if os.clock() < boostEnd then
					humanoid.WalkSpeed = GameConfig.BoostedWalkSpeed
				end
			end
		end)
	end
	Players.PlayerAdded:Connect(bindCharacterSpeed)
	for _, existingPlayer in ipairs(Players:GetPlayers()) do
		bindCharacterSpeed(existingPlayer)
	end

	-- 1. Collectible Coins
	for _, coinInstance in ipairs(CollectionService:GetTagged(GameConfig.Tags.Coin)) do
		if coinInstance:IsA("BasePart") then
			coinInstance.Touched:Connect(function(hit: BasePart)
				if coinInstance:GetAttribute("Available") ~= true then
					return
				end

				local player = getPlayerFromHit(hit)
				if not player then
					return
				end

				coinInstance:SetAttribute("Available", false)
				coinInstance.Transparency = 1

				local newBalance = PlayerDataManager.AddCoins(player, GameConfig.CoinValue)
				remotes.GameNotification:FireClient(
					player,
					string.format("+%d Coin! (Total: %d)", GameConfig.CoinValue, newBalance),
					"Coin"
				)

				task.delay(GameConfig.CoinRespawnTime, function()
					if coinInstance.Parent then
						coinInstance.Transparency = 0
						coinInstance:SetAttribute("Available", true)
					end
				end)
			end)
		end
	end

	-- 2. Checkpoints
	for _, padInstance in ipairs(CollectionService:GetTagged(GameConfig.Tags.Checkpoint)) do
		if padInstance:IsA("BasePart") then
			padInstance.Touched:Connect(function(hit: BasePart)
				local player = getPlayerFromHit(hit)
				if not player then
					return
				end

				local stageIndex = padInstance:GetAttribute("StageIndex")
				if typeof(stageIndex) ~= "number" then
					return
				end

				if PlayerDataManager.SetStageIfHigher(player, stageIndex) then
					padInstance.Color = GameConfig.Colors.CheckpointActive
					remotes.GameNotification:FireClient(
						player,
						string.format("Checkpoint Reached: Stage %d!", stageIndex),
						"Checkpoint"
					)
				end
			end)
		end
	end

	-- 3. Kill Bricks & Void Safety Plane
	for _, killInstance in ipairs(CollectionService:GetTagged(GameConfig.Tags.KillBrick)) do
		if killInstance:IsA("BasePart") then
			killInstance.Touched:Connect(function(hit: BasePart)
				local player, character = getPlayerFromHit(hit)
				if not player or not character then
					return
				end

				local now = os.clock()
				if killDebounce[player] and now - killDebounce[player] < 0.75 then
					return
				end
				killDebounce[player] = now

				PlayerDataManager.TeleportToCheckpoint(player, character)
				remotes.GameNotification:FireClient(player, "Ouch! Back to your last checkpoint.", "Hazard")
			end)
		end
	end

	-- 4. Jump Pads
	for _, jumpPadInstance in ipairs(CollectionService:GetTagged(GameConfig.Tags.JumpPad)) do
		if jumpPadInstance:IsA("BasePart") then
			jumpPadInstance.Touched:Connect(function(hit: BasePart)
				local player, character = getPlayerFromHit(hit)
				if not player or not character then
					return
				end

				local now = os.clock()
				if jumpDebounce[player] and now - jumpDebounce[player] < 0.5 then
					return
				end
				jumpDebounce[player] = now

				local rootPart = character:FindFirstChild("HumanoidRootPart")
				if rootPart and rootPart:IsA("BasePart") then
					local launchVelocity = jumpPadInstance:GetAttribute("LaunchVelocity")
					local boostY = if typeof(launchVelocity) == "number" then launchVelocity else 90
					local currentVel = rootPart.AssemblyLinearVelocity
					rootPart.AssemblyLinearVelocity = Vector3.new(currentVel.X, boostY, currentVel.Z - 26)
				end
			end)
		end
	end

	-- 5. Finish Pad
	for _, finishInstance in ipairs(CollectionService:GetTagged(GameConfig.Tags.FinishPad)) do
		if finishInstance:IsA("BasePart") then
			finishInstance.Touched:Connect(function(hit: BasePart)
				local player = getPlayerFromHit(hit)
				if not player then
					return
				end

				local now = os.clock()
				if finishDebounce[player] and now - finishDebounce[player] < 6 then
					return
				end
				finishDebounce[player] = now

				local wins = PlayerDataManager.AddWin(player)
				local coins = PlayerDataManager.AddCoins(player, GameConfig.WinBonusCoins)
				remotes.GameNotification:FireClient(
					player,
					string.format(
						"YOU WIN! (+%d Bonus Coins | Total Wins: %d | Coins: %d)",
						GameConfig.WinBonusCoins,
						wins,
						coins
					),
					"Win"
				)
			end)
		end
	end

	-- 6. Return Portal (restart from Stage 1)
	for _, portalInstance in ipairs(CollectionService:GetTagged(GameConfig.Tags.ReturnPortal)) do
		if portalInstance:IsA("BasePart") then
			portalInstance.Touched:Connect(function(hit: BasePart)
				local player, character = getPlayerFromHit(hit)
				if not player or not character then
					return
				end

				local now = os.clock()
				if portalDebounce[player] and now - portalDebounce[player] < 2 then
					return
				end
				portalDebounce[player] = now

				PlayerDataManager.ResetStage(player)
				PlayerDataManager.TeleportToCheckpoint(player, character)
				remotes.GameNotification:FireClient(player, "New run started from Stage 1!", "Info")
			end)
		end
	end

	-- 7. Remote: Speed Boost Skill
	remotes.RequestSpeedBoost.OnServerEvent:Connect(function(player: Player)
		local now = os.clock()
		local readyAt = speedBoostCooldownUntil[player] or 0
		if now < readyAt then
			local remaining = math.ceil(readyAt - now)
			remotes.GameNotification:FireClient(
				player,
				string.format("Speed Boost cooling down (%ds left).", remaining),
				"Warning"
			)
			return
		end

		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if not humanoid or humanoid.Health <= 0 then
			return
		end

		if not PlayerDataManager.SpendCoins(player, GameConfig.SpeedBoostCost) then
			remotes.GameNotification:FireClient(
				player,
				string.format("Need %d Coins for Speed Boost!", GameConfig.SpeedBoostCost),
				"Warning"
			)
			return
		end

		speedBoostCooldownUntil[player] = now + GameConfig.SpeedBoostCooldown
		currentBoostEndAt[player] = now + GameConfig.SpeedBoostDuration
		local token = (activeBoostToken[player] or 0) + 1
		activeBoostToken[player] = token

		humanoid.WalkSpeed = GameConfig.BoostedWalkSpeed
		remotes.SpeedBoostState:FireClient(player, true, GameConfig.SpeedBoostDuration, GameConfig.SpeedBoostCooldown)
		remotes.GameNotification:FireClient(
			player,
			string.format("Speed Boost Active for %ds!", GameConfig.SpeedBoostDuration),
			"Boost"
		)

		task.delay(GameConfig.SpeedBoostDuration, function()
			if activeBoostToken[player] ~= token then
				return
			end

			currentBoostEndAt[player] = nil
			local currentChar = player.Character
			local currentHumanoid = if currentChar then currentChar:FindFirstChildOfClass("Humanoid") else nil
			if currentHumanoid then
				currentHumanoid.WalkSpeed = GameConfig.DefaultWalkSpeed
			end
			remotes.SpeedBoostState:FireClient(player, false, 0, 0)
		end)
	end)

	-- 8. Remote: Respawn at current checkpoint
	remotes.RequestRespawnAtCheckpoint.OnServerEvent:Connect(function(player: Player)
		local now = os.clock()
		if respawnDebounce[player] and now - respawnDebounce[player] < GameConfig.TeleportDebounce then
			return
		end
		respawnDebounce[player] = now

		PlayerDataManager.TeleportToCheckpoint(player)
		remotes.GameNotification:FireClient(player, "Returned to your current checkpoint.", "Info")
	end)

	-- 9. Heartbeat loop for moving platforms and coin bobbing/spin
	local movingPlatforms: { BasePart } = {}
	for _, instance in ipairs(CollectionService:GetTagged(GameConfig.Tags.MovingPlatform)) do
		if instance:IsA("BasePart") then
			table.insert(movingPlatforms, instance)
		end
	end

	local coins: { BasePart } = {}
	for _, instance in ipairs(CollectionService:GetTagged(GameConfig.Tags.Coin)) do
		if instance:IsA("BasePart") then
			table.insert(coins, instance)
		end
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt

		for _, mover in ipairs(movingPlatforms) do
			if mover.Parent then
				local startPos = mover:GetAttribute("StartPos")
				local endPos = mover:GetAttribute("EndPos")
				local speed = mover:GetAttribute("Speed")

				if typeof(startPos) == "Vector3" and typeof(endPos) == "Vector3" and typeof(speed) == "number" then
					local alpha = 0.5 + 0.5 * math.sin(elapsed * speed)
					local targetPos = startPos:Lerp(endPos, alpha)
					local previousPos = mover.Position
					mover.CFrame = CFrame.new(targetPos)
					if dt > 0 then
						mover.AssemblyLinearVelocity = (targetPos - previousPos) / dt
					end
				end
			end
		end

		for _, coin in ipairs(coins) do
			if coin.Parent and coin:GetAttribute("Available") == true then
				local baseY = coin:GetAttribute("BaseY")
				local phase = coin:GetAttribute("Phase")
				if typeof(baseY) == "number" and typeof(phase) == "number" then
					local yOffset = math.sin(elapsed * 2.5 + phase) * 0.55
					local currentPos = coin.Position
					local targetPos = Vector3.new(currentPos.X, baseY + yOffset, currentPos.Z)
					coin.CFrame = CFrame.new(targetPos) * CFrame.Angles(0, elapsed * 2.2 + phase, math.rad(90))
				end
			end
		end
	end)
end

return MechanicsController
