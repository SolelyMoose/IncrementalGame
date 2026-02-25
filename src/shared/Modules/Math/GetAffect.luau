return function(level, Config)
	return Config.StartValue.Value + (level * Config.UpgradeIncrement.Value)
end
