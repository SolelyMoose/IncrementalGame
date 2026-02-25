local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local DataService = require(ReplicatedStorage.Packages.DataService).server
local dataTemplate = require(ServerScriptService.Data.DataTemplate)

DataService:init({
	template = dataTemplate,
	profileStoreIndex = "Testing",
	useMock = true,
	resetData = true,
})

function DataService:onPlayerInit(player: Player, data)
	--print(player.Name .. " initted dataservice with data: ", data)
end

return {}
