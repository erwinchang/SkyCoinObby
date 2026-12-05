--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))
local MapBuilder = require(script.Parent:WaitForChild("MapBuilder"))
local PlayerDataManager = require(script.Parent:WaitForChild("PlayerDataManager"))
local MechanicsController = require(script.Parent:WaitForChild("MechanicsController"))

-- 1. Ensure remotes exist before clients connect
local remotes = Remotes.GetAll()

-- 2. Build the sky obby course & start gameplay mechanics
MapBuilder.Build()
MechanicsController.Start()

local function setupPlayer(player: Player)
	PlayerDataManager.InitPlayer(player)

	player.CharacterAdded:Connect(function(character: Model)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and humanoid:IsA("Humanoid") then
			humanoid.WalkSpeed = GameConfig.DefaultWalkSpeed
			humanoid.UseJumpPower = true
			humanoid.JumpPower = GameConfig.DefaultJumpPower
		end

		-- Wait one frame so Roblox spawn finishes before placing player on checkpoint
		task.defer(function()
			PlayerDataManager.TeleportToCheckpoint(player, character)
		end)
	end)

	-- If character already spawned before listener was attached
	if player.Character then
		PlayerDataManager.TeleportToCheckpoint(player, player.Character)
	end

	task.delay(1.5, function()
		if player.Parent then
			remotes.GameNotification:FireClient(
				player,
				string.format("Welcome to %s! Collect coins & reach the gold Finish Island!", GameConfig.GameTitle),
				"Info"
			)
		end
	end)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player: Player)
	PlayerDataManager.CleanupPlayer(player)
end)

-- Handle players that joined before this script finished initializing (common in Studio Play Solo)
for _, existingPlayer in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, existingPlayer)
end
