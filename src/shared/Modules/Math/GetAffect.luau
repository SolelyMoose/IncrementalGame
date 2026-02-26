return function(level, Config)
	--print("Level:", level, "Config:", Config)
	return Config.StartValue + (level * Config.UpgradeIncrement)
end
