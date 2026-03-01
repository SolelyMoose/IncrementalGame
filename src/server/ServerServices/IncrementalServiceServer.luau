local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local DataService = require(ReplicatedStorage.Packages.DataService).server
local Networker = require(ReplicatedStorage.Packages.Networker).server
local IncrementalData = require(ReplicatedStorage.Shared.IncrementalData)
local GetAffect = require(ReplicatedStorage.Shared.Modules.Math.GetAffect)

local DefaultIncrementalData = IncrementalData.DefaultData

local SpawnServiceServer = {}
SpawnServiceServer.__index = SpawnServiceServer

function SpawnServiceServer:handlePlayer(player: Player)
	local playerData = {}
	self.spawnerData[player] = playerData

	for _, incremental in DefaultIncrementalData do
		local name = incremental.Name
		local upgrades = incremental.upgrades

		local function computeStat(statName)
			local baseValue = DataService:get(player, { name, statName })
			print("BaseValue:", baseValue)
			return GetAffect(baseValue, upgrades[statName])
		end

		local incrementalData = {
			MaxSpawns = computeStat("MaxSpawns"),
			SpawnSpeed = computeStat("SpawnSpeed"),
			SpawnProgress = 0,
			Spawned = 0,
			SpawnPlatform = incremental.Model.SpawnPad,
			CollectableObjects = {},
		}

		playerData[name] = incrementalData

		-- Connect stat updates dynamically
		for _, statName in { "MaxSpawns", "SpawnSpeed" } do
			DataService:getChangedSignal(player, { name, statName }):Connect(function(newValue)
				local newAffect = GetAffect(newValue, upgrades[statName])
				print("Updated affect:", name, "to:", newAffect)
				incrementalData[statName] = newAffect
			end)
		end
	end
end

function SpawnServiceServer:spawnCollectable(player, name)
	local spawnPad = self.spawnerData[player][name].SpawnPlatform

	local id = HttpService:GenerateGUID(false)
	local offset = Vector3.new(
		math.random(-spawnPad.Size.X / 2, spawnPad.Size.X / 2),
		0,
		math.random(-spawnPad.Size.Y / 2, spawnPad.Size.Y / 2)
	)

	self.spawnerData[player][name]["CollectableObjects"][id] = { Offset = offset }
	self.spawningnetworker:fire({ player }, "spawnObject", name, id, offset)
end

function SpawnServiceServer:collectObject(player, name, id, position)
	position = Vector3.new(position.X, 0, position.Z)

	local collectableObjects = self.spawnerData[player][name]["CollectableObjects"]
	position = collectableObjects[id]

	if position == nil then
		print("Not found!", position, collectableObjects)
		return
	end

	self.spawnerData[player][name].Spawned -= 1
	collectableObjects[id] = nil

	local valueMultiplier = DataService:get(player, { name, "ValueMultiplier" })
	local valueMultiplierConfig = DefaultIncrementalData[name].upgrades["ValueMultiplier"]
	local reward = 1 * GetAffect(valueMultiplier, valueMultiplierConfig)
	local xpGain = math.floor(reward * 0.1) -- 10% of currency as XP

	DataService:update(player, { name, "currency" }, function(currentAmt)
		return currentAmt + reward
	end)
	DataService:update(player, { "experience" }, function(currentXP)
		return currentXP + xpGain
	end)
	--print("Collected")
end

function SpawnServiceServer.init()
	local self = setmetatable({}, SpawnServiceServer)
	self.spawningnetworker = Networker.new("IncrementalService", self, {})
	self.collectiomnetworker = Networker.new("CollectionService", self, { self.collectObject })
	self.spawnerData = {}

	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(function()
			DataService:waitForData(player)
			self:handlePlayer(player)
		end)
	end)

	-- Runs every frame (~60 times per second)
	RunService.Heartbeat:Connect(function(dt)
		-- Loop through each player that currently has incremental spawners
		for player, incrementals in pairs(self.spawnerData) do
			-- Loop through each incremental type for that player
			for name, data in pairs(incrementals) do
				-- If we've already spawned the max allowed objects for this incremental,
				-- skip it until something gets collected
				if data.Spawned >= data.MaxSpawns then
					continue
				end

				-- Accumulate time passed since the last frame.
				-- This allows us to spawn based on time instead of frame rate.
				data.SpawnProgress += dt

				-- How long (in seconds) it should take to spawn ONE object
				local spawnTime = data.SpawnSpeed

				-- If enough time has accumulated to spawn one (or more) objects...
				-- use a while loop in case lag causes us to miss multiple spawn intervals.
				while data.SpawnProgress >= spawnTime do
					-- Remove one spawn interval worth of progress
					data.SpawnProgress -= spawnTime

					-- Track that we've spawned another object
					data.Spawned += 1

					-- Actually spawn the collectable object for this player/incremental
					self:spawnCollectable(player, name)

					-- Stop spawning if we reached the maximum allowed
					if data.Spawned >= data.MaxSpawns then
						break
					end
				end
			end
		end
	end)

	return self
end

return SpawnServiceServer
