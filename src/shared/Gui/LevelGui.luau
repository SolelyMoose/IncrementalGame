local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(ReplicatedStorage.Packages.DataService).client
local Tween = require(ReplicatedStorage.Shared.Modules.Effects.Tween)
local PlayerLevels = require(ReplicatedStorage.Shared.Modules.Math.PlayerLevels)

local player = Players.LocalPlayer
local ScreenGui = player:WaitForChild("PlayerGui"):WaitForChild("LevelGui")
local ProgressBar = ScreenGui.Background.ProgressBar
local ProgressBarFill = ProgressBar.Fill
local CurrentLevel = ScreenGui.Background.CurrentLevel
local NextLevel = ScreenGui.Background.NextLevel

local LevelGui = {}
LevelGui.__index = LevelGui

function LevelGui:update(xp)
	print("Updating")
	local level = PlayerLevels:GetLevelFromXP(xp)
	local progress = PlayerLevels:GetProgressPercent(xp)

	CurrentLevel.Text = tostring(level)

	if level < PlayerLevels.MaxLevel then
		NextLevel.Text = tostring(level + 1)
	else
		NextLevel.Text = "MAX"
	end

	Tween(
		ProgressBarFill,
		TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.fromScale(progress, 1) },
		true
	)
end

function LevelGui.init()
	local self = setmetatable({}, LevelGui)

	local currentXP = DataService:get({ "experience" }) or 0
	self:update(currentXP)

	DataService:getChangedSignal({ "experience" }):Connect(function(newXP)
		self:update(newXP)
	end)

	return self
end

return LevelGui
