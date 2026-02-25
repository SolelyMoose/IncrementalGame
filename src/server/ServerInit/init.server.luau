local ServerScriptService = game:GetService("ServerScriptService")
local DataInit = ServerScriptService.Data.DataInit
local IncrementalServiceServer = require(ServerScriptService.ServerServices.IncrementalServiceServer)
local UpgradeServiceServer = require(script.Parent.ServerServices.UpgradeServiceServer)

require(DataInit)

UpgradeServiceServer.init()
IncrementalServiceServer.init()
