--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local PlayerDataManager = {}

export type PlayerStats = {
	Leaderstats: Folder,
	Stage: IntValue,
	Coins: IntValue,
	Wins: IntValue,
}

local playerStatsMap: { [Player]: PlayerStats } = {}

function PlayerDataManager.InitPlayer(player: Player): PlayerStats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local stage = Instance.new("IntValue")
	stage.Name = "Stage"
	stage.Value = 1
	stage.Parent = leaderstats

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = 0
	coins.Parent = leaderstats

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Value = 0
	wins.Parent = leaderstats

	local stats: PlayerStats = {
		Leaderstats = leaderstats,
		Stage = stage,
		Coins = coins,
		Wins = wins,
	}

	playerStatsMap[player] = stats
	return stats
end

function PlayerDataManager.CleanupPlayer(player: Player)
	playerStatsMap[player] = nil
end

function PlayerDataManager.GetStats(player: Player): PlayerStats?
	return playerStatsMap[player]
end

function PlayerDataManager.AddCoins(player: Player, amount: number): number
	local stats = playerStatsMap[player]
	if not stats then
		return 0
	end
	stats.Coins.Value = math.max(0, stats.Coins.Value + amount)
	return stats.Coins.Value
end

function PlayerDataManager.SpendCoins(player: Player, cost: number): boolean
	local stats = playerStatsMap[player]
	if not stats or stats.Coins.Value < cost then
		return false
	end
	stats.Coins.Value -= cost
	return true
end

function PlayerDataManager.SetStageIfHigher(player: Player, stageIndex: number): boolean
	local stats = playerStatsMap[player]
	if not stats then
		return false
	end
	if stageIndex > stats.Stage.Value then
		stats.Stage.Value = stageIndex
		return true
	end
	return false
end

function PlayerDataManager.ResetStage(player: Player)
	local stats = playerStatsMap[player]
	if stats then
		stats.Stage.Value = 1
	end
end

function PlayerDataManager.AddWin(player: Player): number
	local stats = playerStatsMap[player]
	if not stats then
		return 0
	end
	stats.Wins.Value += 1
	return stats.Wins.Value
end

function PlayerDataManager.GetCheckpointPosition(player: Player): Vector3
	local stats = playerStatsMap[player]
	local stageIndex = if stats then stats.Stage.Value else 1
	local pos = GameConfig.Checkpoints[stageIndex]
	if pos then
		return pos
	end
	return GameConfig.Checkpoints[1]
end

function PlayerDataManager.TeleportToCheckpoint(player: Player, character: Model?)
	local targetChar = character or player.Character
	if not targetChar then
		return
	end

	local rootPart = targetChar:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		rootPart = targetChar:WaitForChild("HumanoidRootPart", 5)
	end
	if not rootPart or not rootPart:IsA("BasePart") then
		return
	end

	local checkpointPos = PlayerDataManager.GetCheckpointPosition(player)
	targetChar:PivotTo(CFrame.new(checkpointPos + Vector3.new(0, 5, 0)))
	rootPart.AssemblyLinearVelocity = Vector3.zero
end

return PlayerDataManager
