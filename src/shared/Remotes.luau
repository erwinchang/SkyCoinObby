--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "Remotes"

export type RemoteMap = {
	RequestSpeedBoost: RemoteEvent,
	RequestRespawnAtCheckpoint: RemoteEvent,
	GameNotification: RemoteEvent,
	SpeedBoostState: RemoteEvent,
}

local REMOTE_NAMES = {
	"RequestSpeedBoost",
	"RequestRespawnAtCheckpoint",
	"GameNotification",
	"SpeedBoostState",
}

local Remotes = {}

function Remotes.GetAll(): RemoteMap
	local folder: Instance?
	if RunService:IsServer() then
		folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if not folder then
			local newFolder = Instance.new("Folder")
			newFolder.Name = FOLDER_NAME
			newFolder.Parent = ReplicatedStorage
			folder = newFolder
		end
	else
		folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
	end

	assert(folder ~= nil, "Remotes folder could not be created or found")

	local result: { [string]: RemoteEvent } = {}
	for _, remoteName in ipairs(REMOTE_NAMES) do
		local remote: Instance?
		if RunService:IsServer() then
			remote = folder:FindFirstChild(remoteName)
			if not remote then
				local newRemote = Instance.new("RemoteEvent")
				newRemote.Name = remoteName
				newRemote.Parent = folder
				remote = newRemote
			end
		else
			remote = folder:WaitForChild(remoteName)
		end

		result[remoteName] = remote :: RemoteEvent
	end

	return result :: any
end

return Remotes
