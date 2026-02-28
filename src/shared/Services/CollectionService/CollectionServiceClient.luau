local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CollectObject = require(ReplicatedStorage.Shared.Modules.Effects.CollectObject)
local Networker = require(ReplicatedStorage.Packages.Networker).client
local DefaultIncrementalData = require(ReplicatedStorage.Shared.IncrementalData).DefaultData

local localPlayer = Players.LocalPlayer

local CollectionServiceClient = {}
CollectionServiceClient.__index = CollectionServiceClient

function CollectionServiceClient:handlePlatformEnter(zone, otherPart, state)
	if otherPart.Name ~= "HumanoidRootPart" then
		return
	end

	local plr = Players:GetPlayerFromCharacter(otherPart.Parent)
	if plr ~= localPlayer then
		return
	end

	zone.touching = state

	if state then
		zone.part.Parent = Workspace
	else
		zone.part.Parent = ReplicatedStorage
	end
end

function CollectionServiceClient:_collectObject(zone, part)
	if self.debouncingParts[part] then
		return
	end
	self.debouncingParts[part] = true

	local id = part.Name
	local position = part.Position - zone.spawnPad.Position

	CollectObject.collectObject(part, function()
		zone.collectionSound:Play()
		self.networker:fire("collectObject", zone.name, id, position)
	end)
end

function CollectionServiceClient:RegisterIncremental(incremental)
	local zone = {}

	zone.spawnPad = incremental.Model.SpawnPad
	zone.name = incremental.Name
	zone.collectionSound = incremental.CollectionSound
	zone.part = self.template:Clone()
	zone.touching = false
	zone.partYOffset = zone.part.Size.Y / 2

	zone.spawnPad.Touched:Connect(function(otherPart)
		self:handlePlatformEnter(zone, otherPart, true)
	end)

	zone.spawnPad.TouchEnded:Connect(function(otherPart)
		self:handlePlatformEnter(zone, otherPart, false)
	end)

	table.insert(self.activeZones, zone)
end

function CollectionServiceClient:startUpdateLoop()
	RunService.RenderStepped:Connect(function()
		if not localPlayer.Character then
			return
		end

		local charPos = localPlayer.Character.HumanoidRootPart.Position

		for _, zone in ipairs(self.activeZones) do
			if not zone.touching then
				continue
			end

			zone.part.Position = Vector3.new(charPos.X, zone.spawnPad.Position.Y + zone.partYOffset, charPos.Z)

			local touchingParts = Workspace:GetPartsInPart(zone.part)

			for _, part in ipairs(touchingParts) do
				if part.Parent and part.Parent.Name == "SpawnPad" then
					self:_collectObject(zone, part)
				end
			end
		end
	end)
end

function CollectionServiceClient.init()
	local self = setmetatable({}, CollectionServiceClient)

	self.activeZones = {}
	self.debouncingParts = {}

	self.networker = Networker.new("CollectionService", self, {})
	self.template = ReplicatedStorage.CollectionRadiusTemplate

	for _, incremental in DefaultIncrementalData do
		self:RegisterIncremental(incremental)
	end

	self:startUpdateLoop()

	return self
end

return CollectionServiceClient
