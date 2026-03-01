export type DataTemplate = { [string]: any }

local DataTemplate: DataTemplate = {
	experience = 10,
	rebirths = 0,
	rebirthsCurrency = 0,
	basketball = {
		unlocked = true,
		currentLevel = 0,
		currency = 1,
		MaxSpawns = 10,
		SpawnSpeed = 10,
		ValueMultiplier = 10,
	},
}

return DataTemplate
