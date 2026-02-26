local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectObject = require(ReplicatedStorage.Shared.Modules.Effects.CollectObject)
local Networker = require(ReplicatedStorage.Packages.Networker).client
local CollectionRadius = {}
CollectionRadius.__index = CollectionRadius

local localPlayer = Players.LocalPlayer
local debouncingParts = {}

function CollectionRadius:CollectObject(part: Part)
	if table.find(debouncingParts, part) then
		return
	end
	table.insert(debouncingParts, part)

	local id = part.Name
	local position = part.Position - self.spawnPad.Position

	CollectObject.collectObject(part, function()
		self.collectionSound:Play()
		self.networker:fire("collectObject", self.name, id, position)
	end)
end

function CollectionRadius:HandlePosition()
	RunService.RenderStepped:Connect(function()
		if not self.touching or not localPlayer.Character then
			return
		end

		local CharPos = localPlayer.Character.HumanoidRootPart.Position
		self.Part.Position = Vector3.new(CharPos.X, self.spawnPad.Position.Y, CharPos.Z)

		local touchingParts = Workspace:GetPartsInPart(self.Part)

		for _, part in ipairs(touchingParts) do
			if part ~= nil and part.Parent.Name == "SpawnPad" then
				self:CollectObject(part)
			end
		end
	end)
end

function CollectionRadius:HandlePlatformEnter(otherPart: BasePart, state: string)
	if otherPart.Name ~= "HumanoidRootPart" then
		return
	end
	local plr = Players:GetPlayerFromCharacter(otherPart.Parent)

	if not plr or plr ~= localPlayer then
		return
	end

	if state == "start" then
		self.touching = true

		self.Part.Parent = Workspace
	else
		self.touching = false

		self.Part.Parent = ReplicatedStorage
	end
end

function CollectionRadius.new(Config)
	print("New Collection Radius")
	local self = setmetatable({}, CollectionRadius)
	self.spawnPad = Config.Model.SpawnPad
	self.name = Config.Name
	self.collectionSound = Config.CollectionSound
	self.networker = Networker.new("CollectionService", self, {})
	self.Part = Instance.new("Part")
	self.Part.Shape = Enum.PartType.Cylinder
	self.Part.Anchored = true
	self.Part.CanCollide = false
	self.Part.Orientation = Vector3.new(0, 0, 90)
	self.Part.Size = Vector3.new(5, 2, 2)

	self.spawnPad.Touched:Connect(function(otherPart)
		self:HandlePlatformEnter(otherPart, "start")
	end)
	self.spawnPad.TouchEnded:Connect(function(otherPart)
		self:HandlePlatformEnter(otherPart, "stop")
	end)

	self:HandlePosition()

	return self
end

return CollectionRadius
