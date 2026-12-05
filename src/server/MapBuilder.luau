--!strict

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local MapBuilder = {}

local function createPart(props: {
	Name: string,
	Size: Vector3,
	Position: Vector3,
	Color: Color3,
	Material: Enum.Material?,
	Anchored: boolean?,
	CanCollide: boolean?,
	Shape: Enum.PartType?,
	Transparency: number?,
	Parent: Instance,
}): Part
	local part = Instance.new("Part")
	part.Name = props.Name
	part.Size = props.Size
	part.Position = props.Position
	part.Color = props.Color
	part.Material = props.Material or Enum.Material.SmoothPlastic
	part.Anchored = if props.Anchored ~= nil then props.Anchored else true
	part.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
	part.Shape = props.Shape or Enum.PartType.Block
	part.Transparency = props.Transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = props.Parent
	return part
end

local function addLabelBillboard(parent: BasePart, text: string, textColor: Color3?, offsetY: number?)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "LabelBillboard"
	billboard.Size = UDim2.fromOffset(180, 42)
	billboard.StudsOffset = Vector3.new(0, offsetY or 4, 0)
	billboard.AlwaysOnTop = false
	billboard.MaxDistance = 120
	billboard.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
	label.BackgroundTransparency = 0.25
	label.Text = text
	label.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 8)
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 4)
	padding.Parent = label
end

local function configureAtmosphere()
	Lighting.ClockTime = 13.5
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(110, 125, 150)
	Lighting.OutdoorAmbient = Color3.fromRGB(140, 155, 180)
	Lighting.GlobalShadows = true

	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Density = 0.22
		atmosphere.Offset = 0.25
		atmosphere.Color = Color3.fromRGB(190, 220, 255)
		atmosphere.Decay = Color3.fromRGB(120, 165, 225)
		atmosphere.Glare = 0.15
		atmosphere.Haze = 0.4
		atmosphere.Parent = Lighting
	end
end

local function clearDefaultBaseplate()
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate and baseplate:IsA("BasePart") then
		baseplate:Destroy()
	end
end

function MapBuilder.Build(): Folder
	local existing = Workspace:FindFirstChild("SkyCoinObbyMap")
	if existing then
		existing:Destroy()
	end

	clearDefaultBaseplate()
	configureAtmosphere()

	local mapFolder = Instance.new("Folder")
	mapFolder.Name = "SkyCoinObbyMap"
	mapFolder.Parent = Workspace

	local checkpointsFolder = Instance.new("Folder")
	checkpointsFolder.Name = "Checkpoints"
	checkpointsFolder.Parent = mapFolder

	local platformsFolder = Instance.new("Folder")
	platformsFolder.Name = "Platforms"
	platformsFolder.Parent = mapFolder

	local hazardsFolder = Instance.new("Folder")
	hazardsFolder.Name = "Hazards"
	hazardsFolder.Parent = mapFolder

	local moversFolder = Instance.new("Folder")
	moversFolder.Name = "MovingPlatforms"
	moversFolder.Parent = mapFolder

	local jumpPadsFolder = Instance.new("Folder")
	jumpPadsFolder.Name = "JumpPads"
	jumpPadsFolder.Parent = mapFolder

	local coinsFolder = Instance.new("Folder")
	coinsFolder.Name = "Coins"
	coinsFolder.Parent = mapFolder

	local decorFolder = Instance.new("Folder")
	decorFolder.Name = "Decor"
	decorFolder.Parent = mapFolder

	-- 1. Start Island & SpawnLocation
	local startPos = GameConfig.Checkpoints[1]
	local startIsland = createPart({
		Name = "StartIsland",
		Size = Vector3.new(28, 3, 28),
		Position = startPos - Vector3.new(0, 1.5, 0),
		Color = GameConfig.Colors.StartIsland,
		Material = Enum.Material.Grass,
		Parent = platformsFolder,
	})
	addLabelBillboard(startIsland, "Sky Coin Obby - Start!", Color3.fromRGB(255, 240, 140), 7)

	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "MainSpawn"
	spawnLocation.Size = Vector3.new(8, 0.8, 8)
	spawnLocation.Position = startPos + Vector3.new(0, 0.4, 5)
	spawnLocation.Anchored = true
	spawnLocation.Neutral = true
	spawnLocation.Color = Color3.fromRGB(235, 245, 255)
	spawnLocation.Material = Enum.Material.SmoothPlastic
	spawnLocation.Parent = checkpointsFolder

	-- 2. Checkpoints (Stages 1..4)
	for stageIndex, checkpointPos in ipairs(GameConfig.Checkpoints) do
		if stageIndex > 1 then
			createPart({
				Name = string.format("CheckpointIsland_%d", stageIndex),
				Size = Vector3.new(18, 2.5, 18),
				Position = checkpointPos - Vector3.new(0, 1.25, 0),
				Color = Color3.fromRGB(220, 232, 245),
				Material = Enum.Material.SmoothPlastic,
				Parent = platformsFolder,
			})
		end

		local pad = createPart({
			Name = string.format("Checkpoint_%d", stageIndex),
			Size = Vector3.new(6, 0.6, 6),
			Position = checkpointPos + Vector3.new(0, 0.3, 0),
			Color = if stageIndex == 1
				then GameConfig.Colors.CheckpointActive
				else GameConfig.Colors.CheckpointInactive,
			Material = Enum.Material.Neon,
			Parent = checkpointsFolder,
		})
		pad:SetAttribute("StageIndex", stageIndex)
		CollectionService:AddTag(pad, GameConfig.Tags.Checkpoint)

		addLabelBillboard(pad, string.format("Stage %d", stageIndex), Color3.fromRGB(165, 255, 180), 4)
	end

	-- 3. Static Platforms
	for _, info in ipairs(GameConfig.StaticPlatforms) do
		createPart({
			Name = info.Name,
			Size = info.Size,
			Position = info.Position,
			Color = info.Color,
			Material = Enum.Material.SmoothPlastic,
			Parent = platformsFolder,
		})
	end

	-- 4. Lava Obstacles
	for _, lavaInfo in ipairs(GameConfig.LavaStrips) do
		local lava = createPart({
			Name = lavaInfo.Name,
			Size = lavaInfo.Size,
			Position = lavaInfo.Position,
			Color = GameConfig.Colors.Lava,
			Material = Enum.Material.Neon,
			Parent = hazardsFolder,
		})
		CollectionService:AddTag(lava, GameConfig.Tags.KillBrick)
	end

	-- Void safety kill zone far below the obby
	local voidKillPlane = createPart({
		Name = "VoidKillPlane",
		Size = Vector3.new(600, 4, 800),
		Position = Vector3.new(0, -35, -160),
		Color = Color3.fromRGB(255, 0, 0),
		Transparency = 1,
		CanCollide = false,
		Parent = hazardsFolder,
	})
	CollectionService:AddTag(voidKillPlane, GameConfig.Tags.KillBrick)

	-- 5. Moving Platforms
	for _, moverInfo in ipairs(GameConfig.MovingPlatforms) do
		local mover = createPart({
			Name = moverInfo.Name,
			Size = moverInfo.Size,
			Position = moverInfo.StartPos,
			Color = moverInfo.Color,
			Material = Enum.Material.SmoothPlastic,
			Parent = moversFolder,
		})
		mover:SetAttribute("StartPos", moverInfo.StartPos)
		mover:SetAttribute("EndPos", moverInfo.EndPos)
		mover:SetAttribute("Speed", moverInfo.Speed)
		CollectionService:AddTag(mover, GameConfig.Tags.MovingPlatform)
	end

	-- 6. Jump Pads
	for _, jumpInfo in ipairs(GameConfig.JumpPads) do
		local jumpPad = createPart({
			Name = jumpInfo.Name,
			Size = jumpInfo.Size,
			Position = jumpInfo.Position,
			Color = GameConfig.Colors.JumpPad,
			Material = Enum.Material.Neon,
			Parent = jumpPadsFolder,
		})
		jumpPad:SetAttribute("LaunchVelocity", jumpInfo.LaunchVelocity)
		CollectionService:AddTag(jumpPad, GameConfig.Tags.JumpPad)
		addLabelBillboard(jumpPad, "SUPER JUMP!", Color3.fromRGB(130, 255, 200), 3.8)
	end

	-- 7. Collectible Coins
	for idx, coinPos in ipairs(GameConfig.CoinPositions) do
		local coin = createPart({
			Name = string.format("Coin_%02d", idx),
			Size = Vector3.new(0.6, 2.4, 2.4),
			Position = coinPos,
			Color = GameConfig.Colors.Coin,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Cylinder,
			CanCollide = false,
			Parent = coinsFolder,
		})
		coin:SetAttribute("BaseY", coinPos.Y)
		coin:SetAttribute("Phase", idx * 0.65)
		coin:SetAttribute("Available", true)
		CollectionService:AddTag(coin, GameConfig.Tags.Coin)
	end

	-- 8. Finish Island, Goal Pad & Return Portal
	local finishIsland = createPart({
		Name = "FinishIsland",
		Size = Vector3.new(30, 3, 30),
		Position = GameConfig.FinishIslandPos,
		Color = Color3.fromRGB(255, 232, 133),
		Material = Enum.Material.SmoothPlastic,
		Parent = platformsFolder,
	})
	addLabelBillboard(finishIsland, "FINISH ISLAND!", Color3.fromRGB(255, 224, 92), 8)

	local finishPad = createPart({
		Name = "FinishPad",
		Size = Vector3.new(10, 0.8, 10),
		Position = GameConfig.FinishPadPos,
		Color = GameConfig.Colors.FinishGold,
		Material = Enum.Material.Neon,
		Parent = checkpointsFolder,
	})
	CollectionService:AddTag(finishPad, GameConfig.Tags.FinishPad)
	addLabelBillboard(
		finishPad,
		string.format("WIN! (+%d Coins)", GameConfig.WinBonusCoins),
		Color3.fromRGB(255, 230, 90),
		4.5
	)

	local returnPortal = createPart({
		Name = "ReturnPortal",
		Size = Vector3.new(7, 8, 1.5),
		Position = GameConfig.ReturnPortalPos,
		Color = GameConfig.Colors.ReturnPortal,
		Material = Enum.Material.Neon,
		CanCollide = false,
		Transparency = 0.25,
		Parent = checkpointsFolder,
	})
	CollectionService:AddTag(returnPortal, GameConfig.Tags.ReturnPortal)
	addLabelBillboard(returnPortal, "Play Again (Portal)", Color3.fromRGB(165, 225, 255), 5.5)

	-- 9. Floating Decorative Clouds
	local cloudPositions = {
		Vector3.new(-42, 26, -45),
		Vector3.new(48, 34, -95),
		Vector3.new(-46, 38, -165),
		Vector3.new(44, 46, -245),
		Vector3.new(-35, 52, -315),
	}
	for idx, pos in ipairs(cloudPositions) do
		createPart({
			Name = string.format("Cloud_%d", idx),
			Size = Vector3.new(26, 6, 16),
			Position = pos,
			Color = Color3.fromRGB(250, 252, 255),
			Material = Enum.Material.SmoothPlastic,
			CanCollide = false,
			Transparency = 0.15,
			Parent = decorFolder,
		})
	end

	return mapFolder
end

return MapBuilder
