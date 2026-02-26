local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IncrementalData = {}

IncrementalData.DefaultData = {
	basketball = {
		Name = "basketball",
		IconImageId = "rbxassetid://93354520570226",
		Model = workspace.BasketBall,
		CollectableModel = ReplicatedStorage.Models.CollectableModels.BasketBall,
		CollectionSound = ReplicatedStorage.Sounds.CollectionSounds.Basketball,
		upgrades = {
			MaxSpawns = {
				Name = "MaxSpawns",
				DataStorePath = { "basketball", "MaxSpawns" },
				UpgradeIncrement = 1,
				StartValue = 4,
				MaxLevel = 14,
				Suffix = "",
				ImageId = "rbxassetid://5975697871",
				Description = "Increase the max spawned balls.",
			},
			SpawnSpeed = {
				Name = "SpawnSpeed",
				DataStorePath = { "basketball", "SpawnSpeed" },
				UpgradeIncrement = -0.2,
				StartValue = 3,
				MaxLevel = 14,
				Suffix = "s",
				ImageId = "rbxassetid://93354520570226",
				Description = "Increase the ball spawn speed.",
			},
			ValueMultiplier = {
				Name = "ValueMultiplier",
				DataStorePath = { "basketball", "ValueMultiplier" },
				UpgradeIncrement = 1,
				StartValue = 1,
				MaxLevel = 99,
				Suffix = "x",
				ImageId = "rbxassetid://93354520570226",
				Description = "Increase the ball value.",
			},
		},
	},
}

return IncrementalData
