local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local IncrementalData = require(ReplicatedStorage.Shared.IncrementalData)
local CollectObject = require(ReplicatedStorage.Shared.Modules.Effects.CollectObject)
local DataService = require(ReplicatedStorage.Packages.DataService).client

local player = Players.LocalPlayer
local ScreenGui = player:WaitForChild("PlayerGui"):WaitForChild("CurrenciesGui")
local Background = ScreenGui:WaitForChild("Background")
local Template = Background:WaitForChild("Template")

local DefaultIncrementalData = IncrementalData.DefaultData
local UpdateCounter = CollectObject.updateCounter

local CurrencyGui = {}
CurrencyGui.__index = CurrencyGui

function CurrencyGui.init()
	for _, incremental: Folder in DefaultIncrementalData do
		local unlocked = DataService:get({ incremental.Name, "unlocked" })
		local currentAmt = DataService:get({ incremental.Name, "currency" })

		local newFrame = Template:Clone()
		newFrame.Name = incremental.Name
		newFrame.Amount.Text = currentAmt
		newFrame.Parent = Background
		newFrame.Visible = unlocked and true or false

		DataService:getChangedSignal({ incremental.Name, "unlocked" }):Connect(function(isVisible)
			local currentAmt = DataService:get({ incremental.Name, "currency" })
			newFrame.Visible = isVisible and true or false
			newFrame.Amount.Text = currentAmt
		end)
		DataService:getChangedSignal({ incremental.Name, "currency" }):Connect(function(newValue)
			--print("Changed:", newValue)
			newFrame.Amount.Text = newValue
			local delta = newValue - currentAmt

			print(delta)
			if delta > 0 then
				UpdateCounter(delta)
			end

			newFrame.Amount.Text = newValue
			currentAmt = newValue
		end)
	end
end

return CurrencyGui
