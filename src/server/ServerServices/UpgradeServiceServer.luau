local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IncrementalData = require(ReplicatedStorage.Shared.IncrementalData)
local Fibbonacci = require(ReplicatedStorage.Shared.Modules.Math.Fibbonacci)
local Networker = require(ReplicatedStorage.Packages.Networker).server
local DataService = require(ReplicatedStorage.Packages.DataService).server

local DefaultIncrementalData = IncrementalData.DefaultData

local UpgradeServiceServer = {}
UpgradeServiceServer.__index = UpgradeServiceServer

function UpgradeServiceServer:upgrade(player: Player, incremental, upgrade)
	local level = DataService:get(player, { incremental, upgrade })
	local cost = Fibbonacci.Get(level)
	local money = DataService:get(player, { incremental, "currency" })
	local isMaxLevel = level == DefaultIncrementalData[incremental].upgrades[upgrade].MaxLevel

	if money >= cost and not isMaxLevel then
		-- decrease the money, increase the level
		DataService:update(player, { incremental, "currency" }, function(currentValue)
			return currentValue - cost
		end)
		DataService:update(player, { incremental, upgrade }, function(currentValue)
			return currentValue + 1
		end)
	else
		print("Broke!")
	end
end

function UpgradeServiceServer.init()
	local self = setmetatable({}, UpgradeServiceServer)

	self.networker = Networker.new("upgrades", self, { self.upgrade })

	return self
end

return UpgradeServiceServer
