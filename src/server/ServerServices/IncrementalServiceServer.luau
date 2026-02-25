local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DataService = require(ReplicatedStorage.Packages.DataService).server
local Networker = require(ReplicatedStorage.Packages.Networker).server
local GetAffect = require(ReplicatedStorage.Shared.Modules.Math.GetAffect)

local SpawnServiceServer = {}
SpawnServiceServer.__index = SpawnServiceServer

function SpawnServiceServer:handlePlayer(player: Player)
	for _, incremental in ReplicatedStorage.Incrementals:GetChildren() do
		self.spawnerData[player] = {
			[incremental.Name] = {
				MaxSpawns = GetAffect(
					DataService:get(player, { incremental.Name, "MaxSpawns" }),
					incremental.MaxSpawns
				),
				SpawnSpeed = GetAffect(
					DataService:get(player, { incremental.Name, "SpawnSpeed" }),
					incremental.SpawnSpeed
				),
				SpawnProgress = 0,
				Spawned = 0,
				SpawnPlatform = incremental.Model.Value.SpawnPad,
				CollectableObjects = {},
			},
		}

		DataService:getChangedSignal(player, { incremental.Name, "MaxSpawns" }):Connect(function(newValue)
			self.spawnerData[player][incremental.Name].MaxSpawns = GetAffect(newValue, incremental.MaxSpawns)
		end)
		DataService:getChangedSignal(player, { incremental.Name, "SpawnSpeed" }):Connect(function(newValue)
			self.spawnerData[player][incremental.Name].SpawnSpeed = GetAffect(newValue, incremental.SpawnSpeed)
		end)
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

	local currentAmount = DataService:get(player, { name, "currency" })
	local valueMultiplier = DataService:get(player, { name, "ValueMultiplier" })
	local amountToAdd = 1
		* GetAffect(
			valueMultiplier,
			ReplicatedStorage.Incrementals:FindFirstChild(name):FindFirstChild("ValueMultiplier")
		)
	local newAmount = currentAmount + amountToAdd

	DataService:set(player, { name, "currency" }, newAmount)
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
