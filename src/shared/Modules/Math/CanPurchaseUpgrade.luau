local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fibbonacci = require(script.Parent.Fibbonacci)
local isServer = game:GetService("RunService"):IsServer()
local DataService = isServer and require(ReplicatedStorage.Packages.DataService).server
	or require(ReplicatedStorage.Packages.DataService).client

return function(player, incremental, upgrade)
	local level = DataService:get(player, { incremental, upgrade })
	local cost = Fibbonacci.Get(level)
	local money = DataService:get(player, { incremental, "currency" })

	return money >= cost
end
