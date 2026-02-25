local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Networker = require(ReplicatedStorage.Packages.Networker).client
local IncrementalClass = require(ReplicatedStorage.Shared.Classes.Incremental)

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

	for _, incrementalFolder in ReplicatedStorage.Incrementals:GetChildren() do
		if not incrementalFolder:IsA("Folder") then
			continue
		end

		--print("CLIENT - Initting:", incrementalFolder.Name)
		self.incrementals[incrementalFolder.Name] = IncrementalClass.new(incrementalFolder)
	end

	return self
end

return IncrementalServiceClient
