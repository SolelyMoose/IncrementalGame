local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionServiceClient = require(ReplicatedStorage.Shared.Services.CollectionService.CollectionServiceClient)
local DataServiceClient = require(ReplicatedStorage.Shared.Services.DataService.DataServiceClient)
local IncrementalServiceClient = require(ReplicatedStorage.Shared.Services.IncrementalService.IncrementalServiceClient)
require(ReplicatedStorage.Shared.Gui.GuiLoader)

IncrementalServiceClient.init()
CollectionServiceClient.init()
