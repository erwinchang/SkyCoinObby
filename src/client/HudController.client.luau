--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local remotes = Remotes.GetAll()

-- Build ScreenGui programmatically so no manual Studio UI setup is required
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SkyCoinObbyHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.Parent = playerGui

-- Top-left stats container
local statsFrame = Instance.new("Frame")
statsFrame.Name = "StatsPanel"
statsFrame.Size = UDim2.fromOffset(250, 118)
statsFrame.Position = UDim2.new(0, 16, 0, 16)
statsFrame.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
statsFrame.BackgroundTransparency = 0.18
statsFrame.Parent = screenGui

local statsCorner = Instance.new("UICorner")
statsCorner.CornerRadius = UDim.new(0, 12)
statsCorner.Parent = statsFrame

local statsStroke = Instance.new("UIStroke")
statsStroke.Color = Color3.fromRGB(115, 165, 255)
statsStroke.Thickness = 1.5
statsStroke.Transparency = 0.35
statsStroke.Parent = statsFrame

local statsLayout = Instance.new("UIListLayout")
statsLayout.FillDirection = Enum.FillDirection.Vertical
statsLayout.Padding = UDim.new(0, 4)
statsLayout.Parent = statsFrame

local statsPadding = Instance.new("UIPadding")
statsPadding.PaddingLeft = UDim.new(0, 14)
statsPadding.PaddingRight = UDim.new(0, 14)
statsPadding.PaddingTop = UDim.new(0, 10)
statsPadding.PaddingBottom = UDim.new(0, 10)
statsPadding.Parent = statsFrame

local function makeStatLabel(name: string, text: string, color: Color3, textSize: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = UDim2.new(1, 0, 0, 22)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = color
	label.TextSize = textSize
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = statsFrame
	return label
end

makeStatLabel("TitleLabel", GameConfig.GameTitle, Color3.fromRGB(255, 255, 255), 18)
local stageLabel = makeStatLabel("StageLabel", "Stage: 1 / 4", Color3.fromRGB(130, 240, 165), 15)
local coinsLabel = makeStatLabel("CoinsLabel", "Coins: 0", Color3.fromRGB(255, 218, 85), 15)
local winsLabel = makeStatLabel("WinsLabel", "Wins: 0", Color3.fromRGB(145, 205, 255), 15)

-- Bottom-center action bar (Speed Boost & Checkpoint Respawn)
local actionBar = Instance.new("Frame")
actionBar.Name = "ActionBar"
actionBar.AnchorPoint = Vector2.new(0.5, 1)
actionBar.Size = UDim2.fromOffset(390, 56)
actionBar.Position = UDim2.new(0.5, 0, 1, -20)
actionBar.BackgroundTransparency = 1
actionBar.Parent = screenGui

local actionLayout = Instance.new("UIListLayout")
actionLayout.FillDirection = Enum.FillDirection.Horizontal
actionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
actionLayout.VerticalAlignment = Enum.VerticalAlignment.Center
actionLayout.Padding = UDim.new(0, 12)
actionLayout.Parent = actionBar

local function makeActionButton(name: string, text: string, bgColor: Color3, width: number): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.fromOffset(width, 48)
	btn.BackgroundColor3 = bgColor
	btn.Font = Enum.Font.GothamBold
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 15
	btn.AutoButtonColor = true
	btn.Parent = actionBar

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = 0.7
	stroke.Thickness = 1.5
	stroke.Parent = btn

	return btn
end

local boostButtonText = string.format("[E] Speed Boost (%d Coins)", GameConfig.SpeedBoostCost)
local boostButton = makeActionButton("SpeedBoostButton", boostButtonText, Color3.fromRGB(242, 139, 48), 220)
local respawnButton = makeActionButton("RespawnButton", "[R] Checkpoint", Color3.fromRGB(68, 128, 245), 156)

-- Top-center toast notification banner
local toastFrame = Instance.new("Frame")
toastFrame.Name = "ToastBanner"
toastFrame.AnchorPoint = Vector2.new(0.5, 0)
toastFrame.Size = UDim2.fromOffset(480, 44)
toastFrame.Position = UDim2.new(0.5, 0, 0, -60)
toastFrame.BackgroundColor3 = Color3.fromRGB(25, 30, 46)
toastFrame.BackgroundTransparency = 0.1
toastFrame.Parent = screenGui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 10)
toastCorner.Parent = toastFrame

local toastStroke = Instance.new("UIStroke")
toastStroke.Color = Color3.fromRGB(255, 215, 90)
toastStroke.Thickness = 1.5
toastStroke.Parent = toastFrame

local toastLabel = Instance.new("TextLabel")
toastLabel.Size = UDim2.fromScale(1, 1)
toastLabel.BackgroundTransparency = 1
toastLabel.Font = Enum.Font.GothamBold
toastLabel.Text = ""
toastLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
toastLabel.TextSize = 16
toastLabel.TextWrapped = true
toastLabel.Parent = toastFrame

local toastAccentColors: { [string]: Color3 } = {
	Coin = Color3.fromRGB(255, 212, 65),
	Checkpoint = Color3.fromRGB(80, 230, 130),
	Hazard = Color3.fromRGB(255, 95, 90),
	Win = Color3.fromRGB(255, 224, 90),
	Boost = Color3.fromRGB(255, 165, 65),
	Warning = Color3.fromRGB(255, 135, 75),
	Info = Color3.fromRGB(115, 185, 255),
}

local toastId = 0
local function showToast(message: string, kind: string?)
	toastId += 1
	local currentId = toastId

	toastLabel.Text = message
	toastStroke.Color = toastAccentColors[kind or "Info"] or toastAccentColors.Info

	local showTween = TweenService:Create(
		toastFrame,
		TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Position = UDim2.new(0.5, 0, 0, 18) }
	)
	showTween:Play()

	task.delay(3.2, function()
		if toastId ~= currentId then
			return
		end
		local hideTween = TweenService:Create(
			toastFrame,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.new(0.5, 0, 0, -60) }
		)
		hideTween:Play()
	end)
end

-- Bind leaderstats updates
task.spawn(function()
	local totalStages = #GameConfig.Checkpoints
	local leaderstats = localPlayer:WaitForChild("leaderstats")
	local stageVal = leaderstats:WaitForChild("Stage") :: IntValue
	local coinsVal = leaderstats:WaitForChild("Coins") :: IntValue
	local winsVal = leaderstats:WaitForChild("Wins") :: IntValue

	local function refreshStats()
		stageLabel.Text = string.format("Stage: %d / %d", stageVal.Value, totalStages)
		coinsLabel.Text = string.format("Coins: %d", coinsVal.Value)
		winsLabel.Text = string.format("Wins: %d", winsVal.Value)
	end

	stageVal.Changed:Connect(refreshStats)
	coinsVal.Changed:Connect(refreshStats)
	winsVal.Changed:Connect(refreshStats)
	refreshStats()
end)

-- Button & hotkey interactions
boostButton.MouseButton1Click:Connect(function()
	remotes.RequestSpeedBoost:FireServer()
end)

respawnButton.MouseButton1Click:Connect(function()
	remotes.RequestRespawnAtCheckpoint:FireServer()
end)

UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.E then
		remotes.RequestSpeedBoost:FireServer()
	elseif input.KeyCode == Enum.KeyCode.R then
		remotes.RequestRespawnAtCheckpoint:FireServer()
	end
end)

-- Handle server notifications & speed boost UI state
remotes.GameNotification.OnClientEvent:Connect(function(message: string, kind: string?)
	showToast(message, kind)
end)

local boostCountdownToken = 0
remotes.SpeedBoostState.OnClientEvent:Connect(function(isActive: boolean, duration: number, cooldown: number)
	boostCountdownToken += 1
	local myToken = boostCountdownToken

	if isActive then
		boostButton.BackgroundColor3 = Color3.fromRGB(64, 200, 120)
		task.spawn(function()
			local endAt = os.clock() + cooldown
			local boostEndAt = os.clock() + duration
			while os.clock() < endAt and boostCountdownToken == myToken do
				local now = os.clock()
				if now < boostEndAt then
					boostButton.Text = string.format("BOOSTING! (%ds)", math.ceil(boostEndAt - now))
				else
					boostButton.BackgroundColor3 = Color3.fromRGB(110, 118, 138)
					boostButton.Text = string.format("Cooldown (%ds)", math.ceil(endAt - now))
				end
				task.wait(0.2)
			end
			if boostCountdownToken == myToken then
				boostButton.BackgroundColor3 = Color3.fromRGB(242, 139, 48)
				boostButton.Text = boostButtonText
			end
		end)
	end
end)
