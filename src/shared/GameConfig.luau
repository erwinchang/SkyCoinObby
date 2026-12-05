--!strict

export type MovingPlatformConfig = {
	Name: string,
	StartPos: Vector3,
	EndPos: Vector3,
	Size: Vector3,
	Speed: number,
	Color: Color3,
}

export type JumpPadConfig = {
	Name: string,
	Position: Vector3,
	Size: Vector3,
	LaunchVelocity: number,
}

local GameConfig = {
	GameTitle = "Sky Coin Obby",
	DefaultWalkSpeed = 16,
	DefaultJumpPower = 50,

	-- Coin settings
	CoinValue = 1,
	CoinRespawnTime = 10,
	WinBonusCoins = 10,

	-- Speed Boost skill settings
	SpeedBoostCost = 5,
	BoostedWalkSpeed = 30,
	SpeedBoostDuration = 10,
	SpeedBoostCooldown = 12,

	-- Respawn shortcut debounce
	TeleportDebounce = 1.5,

	-- CollectionService tags
	Tags = {
		Coin = "SkyObby_Coin",
		KillBrick = "SkyObby_KillBrick",
		Checkpoint = "SkyObby_Checkpoint",
		JumpPad = "SkyObby_JumpPad",
		FinishPad = "SkyObby_FinishPad",
		ReturnPortal = "SkyObby_ReturnPortal",
		MovingPlatform = "SkyObby_MovingPlatform",
	},

	-- Visual theme colors
	Colors = {
		StartIsland = Color3.fromRGB(98, 189, 105),
		PlatformBlue = Color3.fromRGB(78, 154, 241),
		PlatformPurple = Color3.fromRGB(149, 117, 205),
		PlatformOrange = Color3.fromRGB(255, 167, 79),
		CheckpointInactive = Color3.fromRGB(240, 240, 245),
		CheckpointActive = Color3.fromRGB(76, 217, 100),
		Lava = Color3.fromRGB(255, 69, 58),
		Coin = Color3.fromRGB(255, 208, 45),
		JumpPad = Color3.fromRGB(52, 231, 150),
		FinishGold = Color3.fromRGB(255, 196, 0),
		ReturnPortal = Color3.fromRGB(88, 180, 255),
		MovingPlatform = Color3.fromRGB(255, 121, 198),
	},

	-- Checkpoints (Stage 1 is the start island)
	Checkpoints = {
		[1] = Vector3.new(0, 10, 0),
		[2] = Vector3.new(0, 14, -76),
		[3] = Vector3.new(0, 18, -162),
		[4] = Vector3.new(0, 32, -238),
	},

	-- Static platforms
	StaticPlatforms = {
		-- Stage 1 -> Stage 2: Basic jumping stones
		{ Name = "Step_1_1", Position = Vector3.new(0, 10.5, -24), Size = Vector3.new(10, 2, 10), Color = Color3.fromRGB(78, 154, 241) },
		{ Name = "Step_1_2", Position = Vector3.new(-6, 11.5, -38), Size = Vector3.new(9, 2, 9), Color = Color3.fromRGB(78, 154, 241) },
		{ Name = "Step_1_3", Position = Vector3.new(6, 12.5, -50), Size = Vector3.new(9, 2, 9), Color = Color3.fromRGB(78, 154, 241) },
		{ Name = "Step_1_4", Position = Vector3.new(0, 13.5, -62), Size = Vector3.new(10, 2, 10), Color = Color3.fromRGB(78, 154, 241) },

		-- Stage 2 -> Stage 3: Lava bridge platform
		{ Name = "LavaBridge", Position = Vector3.new(0, 14, -112), Size = Vector3.new(14, 2, 54), Color = Color3.fromRGB(149, 117, 205) },
		{ Name = "PreStage3Pad", Position = Vector3.new(0, 16, -148), Size = Vector3.new(12, 2, 10), Color = Color3.fromRGB(149, 117, 205) },

		-- Stage 3 -> Stage 4: High ledge after moving platforms & jump pad
		{ Name = "JumpLaunchBase", Position = Vector3.new(0, 18, -214), Size = Vector3.new(12, 2, 12), Color = Color3.fromRGB(255, 167, 79) },

		-- Stage 4 -> Finish: Final sky steps
		{ Name = "FinalStep_1", Position = Vector3.new(-8, 33, -258), Size = Vector3.new(8, 2, 8), Color = Color3.fromRGB(255, 167, 79) },
		{ Name = "FinalStep_2", Position = Vector3.new(8, 34, -272), Size = Vector3.new(8, 2, 8), Color = Color3.fromRGB(255, 167, 79) },
		{ Name = "FinalStep_3", Position = Vector3.new(0, 35, -286), Size = Vector3.new(10, 2, 10), Color = Color3.fromRGB(255, 167, 79) },
	},

	-- Lava obstacle strips on the Stage 2 bridge
	LavaStrips = {
		{ Name = "Lava_1", Position = Vector3.new(0, 15.5, -96), Size = Vector3.new(14, 1.2, 2.5) },
		{ Name = "Lava_2", Position = Vector3.new(0, 15.5, -108), Size = Vector3.new(14, 1.2, 2.5) },
		{ Name = "Lava_3", Position = Vector3.new(0, 15.5, -120), Size = Vector3.new(14, 1.2, 2.5) },
		{ Name = "Lava_4", Position = Vector3.new(0, 15.5, -132), Size = Vector3.new(14, 1.2, 2.5) },
	},

	-- Moving platforms between Stage 3 and JumpLaunchBase
	MovingPlatforms = {
		{
			Name = "Mover_1",
			StartPos = Vector3.new(-12, 18, -180),
			EndPos = Vector3.new(12, 18, -180),
			Size = Vector3.new(10, 2, 10),
			Speed = 1.1,
			Color = Color3.fromRGB(255, 121, 198),
		},
		{
			Name = "Mover_2",
			StartPos = Vector3.new(12, 18, -196),
			EndPos = Vector3.new(-12, 18, -196),
			Size = Vector3.new(10, 2, 10),
			Speed = 1.35,
			Color = Color3.fromRGB(255, 121, 198),
		},
	} :: { MovingPlatformConfig },

	-- Jump pads
	JumpPads = {
		{
			Name = "SkyJumpPad_1",
			Position = Vector3.new(0, 19.3, -214),
			Size = Vector3.new(6, 0.8, 6),
			LaunchVelocity = 95,
		},
	} :: { JumpPadConfig },

	-- Collectible coins across all stages
	CoinPositions = {
		-- Start island welcome coins
		Vector3.new(-6, 13.5, -6),
		Vector3.new(0, 13.5, -8),
		Vector3.new(6, 13.5, -6),
		-- Stage 1
		Vector3.new(0, 14, -24),
		Vector3.new(-6, 15, -38),
		Vector3.new(6, 16, -50),
		Vector3.new(0, 17, -62),
		-- Stage 2 (hovering above lava jumps)
		Vector3.new(0, 18.5, -96),
		Vector3.new(0, 18.5, -108),
		Vector3.new(0, 18.5, -120),
		Vector3.new(0, 18.5, -132),
		-- Stage 3
		Vector3.new(0, 21.5, -180),
		Vector3.new(0, 21.5, -196),
		Vector3.new(0, 28, -226),
		-- Stage 4
		Vector3.new(-8, 36.5, -258),
		Vector3.new(8, 37.5, -272),
		Vector3.new(0, 38.5, -286),
	},

	-- Finish island & return portal
	FinishIslandPos = Vector3.new(0, 35, -310),
	FinishPadPos = Vector3.new(0, 36.3, -306),
	ReturnPortalPos = Vector3.new(0, 38, -319),
}

return GameConfig
