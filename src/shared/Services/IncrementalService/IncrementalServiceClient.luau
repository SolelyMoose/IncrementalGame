local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Networker = require(ReplicatedStorage.Packages.Networker).client
local IncrementalClass = require(ReplicatedStorage.Shared.Classes.Incremental)
local IncrementalData = require(ReplicatedStorage.Shared.IncrementalData)

local DefaultIncrementalData = IncrementalData.DefaultData

local IncrementalServiceClient = {}
IncrementalServiceClient.__index = IncrementalServiceClient

function IncrementalServiceClient:spawnObject(name, id, offset)
	local incrementalClass = self.incrementals[name]
	incrementalClass:spawnObject(id, offset)
end

function IncrementalServiceClient.init()
	local self = setmetatable({}, IncrementalServiceClient)
	self.networker = Networker.new("IncrementalService", self, { self.spawnObject })
	self.incrementals = {}

	for _, incremental in DefaultIncrementalData do
		--print("CLIENT - Initting:", incrementalFolder.Name)
		self.incrementals[incremental.Name] = IncrementalClass.new(incremental)
	end

	return self
end

return IncrementalServiceClient
