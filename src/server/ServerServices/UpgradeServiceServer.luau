local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fibbonacci = require(ReplicatedStorage.Shared.Modules.Math.Fibbonacci)
local Networker = require(ReplicatedStorage.Packages.Networker).server
local DataService = require(ReplicatedStorage.Packages.DataService).server

local UpgradeServiceServer = {}
UpgradeServiceServer.__index = UpgradeServiceServer

function UpgradeServiceServer:upgrade(player: Player, incremental, upgrade)
	local level = DataService:get(player, { incremental, upgrade })
	local cost = Fibbonacci.Get(level)
	local money = DataService:get(player, { incremental, "currency" })
	local isMaxLevel = level
		== ReplicatedStorage.Incrementals:FindFirstChild(incremental):FindFirstChild(upgrade).MaxLevel.Value

	if money >= cost and not isMaxLevel then
		-- decrease the money, increase the level
		DataService:set(player, { incremental, "currency" }, money - cost)
		DataService:set(player, { incremental, upgrade }, level + 1)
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
