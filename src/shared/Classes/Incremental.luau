local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataService = require(ReplicatedStorage.Packages.DataService).client
local Networker = require(ReplicatedStorage.Packages.Networker).client
local CollectionRadius = require(script.Parent.CollectionRadius)
local UpgradeClass = require(ReplicatedStorage.Shared.Classes.Upgrade)
local GetAffect = require(ReplicatedStorage.Shared.Modules.Math.GetAffect)

local player = Players.LocalPlayer

local Incremental = {}
Incremental.__index = Incremental

function Incremental:spawnObject(id, Position)
	--print("Spawning object at:", Position)
	local clone = self.objectTemplate:Clone()
	-- we handle the y axis local-ly
	clone.Position = self.spawnPad.Position + Position + Vector3.new(0, self.objectTemplate.Size.Y / 2 + 0.25, 0)
	clone.Name = id
	clone.Parent = self.spawnPad
end

function Incremental.new(Config)
	local self = setmetatable({}, Incremental)
	self.Config = Config
	self.worldModel = Config.Model.Value
	self.objectTemplate = Config.CollectableObject
	self.spawnPad = self.worldModel:WaitForChild("SpawnPad")
	self.maxSpawnedObjects = DataService:get({ Config.Name, "MaxSpawns" })
	self.collectionRadius = CollectionRadius.new(Config) -- BADD!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
	self.upgrades = {}

	DataService:getChangedSignal({ Config.Name, "MaxSpawns" }):Connect(function(newValue)
		self.maxSpawnedObjects = newValue
	end)
	DataService:getChangedSignal({ self.Config.Name, "SpawnSpeed" }):Connect(function(newValue)
		self.spawnDelay = newValue
	end)

	for _, UpgradeFolder in Config:GetChildren() do
		if not UpgradeFolder:IsA("Folder") then
			continue
		end

		table.insert(self.upgrades, UpgradeClass.new(UpgradeFolder))
	end

	return self
end

return Incremental
