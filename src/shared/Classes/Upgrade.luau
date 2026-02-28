local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fibbonacci = require(ReplicatedStorage.Shared.Modules.Math.Fibbonacci)
local GetAffect = require(ReplicatedStorage.Shared.Modules.Math.GetAffect)
local Networker = require(ReplicatedStorage.Packages.Networker).client
local DataService = require(ReplicatedStorage.Packages.DataService).client
local UpgradeFrameTemplate = ReplicatedStorage.Templates.UpgradeTemplateFrame

local Upgrade = {}
Upgrade.__index = Upgrade

function Upgrade:buy()
	self.networker:fire("upgrade", self.IncrementalConfig.Name, self.UpgradeConfig.Name)
end

function Upgrade:buyMax()
	print("Buying max")
end

function Upgrade:update()
	local level = DataService:get(self.UpgradeConfig.DataStorePath)
	local currentAffect = GetAffect(level, self.UpgradeConfig)
	local nextAffect = GetAffect(level + 1, self.UpgradeConfig)
	local cost = Fibbonacci.Get(level)

	self.lvlDisplay.Text = "Level: " .. level .. " / " .. self.UpgradeConfig.MaxLevel
	if level == self.maxLevel then
		self.affectDisplay.Text = currentAffect .. self.UpgradeConfig.Suffix
		self.costDisplay.Text = "Maxed!"
		self.buyBtn.Visible = false
		self.maxBtn.Visible = false
		return
	end

	self.affectDisplay.Text = currentAffect
		.. self.UpgradeConfig.Suffix
		.. " → "
		.. nextAffect
		.. self.UpgradeConfig.Suffix
	self.costDisplay.Text = cost
end

function Upgrade.new(IncrementalConfig, UpgradeConfig)
	local self = setmetatable({}, Upgrade)
	-- gui references
	self.maxLevel = UpgradeConfig.MaxLevel
	self.upgradeFrame = UpgradeFrameTemplate:Clone()
	self.buyBtn = self.upgradeFrame:WaitForChild("Buttons"):WaitForChild("Buy")
	self.maxBtn = self.upgradeFrame:WaitForChild("Buttons"):WaitForChild("Max")
	self.lvlDisplay = self.upgradeFrame.LevelDisplay
	self.imgDisplay = self.upgradeFrame.BallIcon
	self.description = self.upgradeFrame.Description
	self.affectDisplay = self.upgradeFrame.AffectDisplay
	self.costDisplay = self.upgradeFrame.CostDisplay
	self.model = IncrementalConfig.Model

	self.UpgradeConfig = UpgradeConfig
	self.IncrementalConfig = IncrementalConfig
	self.networker = Networker.new("upgrades", self)

	self.upgradeFrame.Parent = self.model:WaitForChild("UpgradesWall").UpgradesGui.MainFrame
	self.imgDisplay.Image = UpgradeConfig.ImageId
	self.description.Text = UpgradeConfig.Description

	self:update()

	DataService:getChangedSignal(self.UpgradeConfig.DataStorePath):Connect(function()
		self:update()
	end)
	self.buyBtn.Activated:Connect(function()
		self:buy()
	end)
	self.maxBtn.Activated:Connect(function()
		self:buyMax()
	end)

	return self
end

return Upgrade
