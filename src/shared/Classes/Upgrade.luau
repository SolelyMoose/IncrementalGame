local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fibbonacci = require(ReplicatedStorage.Shared.Modules.Math.Fibbonacci)
local GetAffect = require(ReplicatedStorage.Shared.Modules.Math.GetAffect)
local Networker = require(ReplicatedStorage.Packages.Networker).client
local DataService = require(ReplicatedStorage.Packages.DataService).client
local UpgradeFrameTemplate = ReplicatedStorage.Templates.UpgradeTemplateFrame

local Upgrade = {}
Upgrade.__index = Upgrade

function Upgrade:buy()
	print("Buying 1")
	self.networker:fire("upgrade", self.Config.Parent.Name, self.Config.Name)
end

function Upgrade:buyMax()
	print("Buying max")
end

function Upgrade:update()
	local Config = self.Config
	local level = DataService:get(self.dataPath)
	local currentAffect = GetAffect(level, Config)
	local nextAffect = GetAffect(level + 1, Config)
	local cost = Fibbonacci.Get(level)

	if level == self.maxLevel then
		self.affectDisplay.Text = currentAffect .. Config.Suffix.Value
		self.costDisplay.Text = "Maxed!"
		self.buyBtn.Visible = false
		self.maxBtn.Visible = false
		return
	end

	self.lvlDisplay.Text = "Level: " .. level .. " / " .. Config.MaxLevel.Value
	self.affectDisplay.Text = currentAffect .. Config.Suffix.Value .. " → " .. nextAffect .. Config.Suffix.Value
	self.costDisplay.Text = cost
end

function Upgrade.new(Config)
	local self = setmetatable({}, Upgrade)
	-- gui references
	self.dataPath = { Config.Parent.Name, Config.Name }
	self.maxLevel = Config.MaxLevel.Value
	self.upgradeFrame = UpgradeFrameTemplate:Clone()
	self.buyBtn = self.upgradeFrame:WaitForChild("Buttons"):WaitForChild("Buy")
	self.maxBtn = self.upgradeFrame:WaitForChild("Buttons"):WaitForChild("Max")
	self.lvlDisplay = self.upgradeFrame.LevelDisplay
	self.imgDisplay = self.upgradeFrame.BallIcon
	self.description = self.upgradeFrame.Description
	self.affectDisplay = self.upgradeFrame.AffectDisplay
	self.costDisplay = self.upgradeFrame.CostDisplay
	self.model = Config.Parent.Model.Value

	self.Config = Config
	self.networker = Networker.new("upgrades", self)

	self.upgradeFrame.Parent = self.model:WaitForChild("UpgradesWall").UpgradesGui.MainFrame
	self.imgDisplay.Image = Config.ImageId.Value
	self.description.Text = Config.Description.Value

	self:update()

	DataService:getChangedSignal(self.dataPath):Connect(function()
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
