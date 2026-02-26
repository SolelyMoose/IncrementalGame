local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local PlaySound = require(script.Parent.PlaySound)
local TweenController = require(script.Parent.TweenController)

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

player.CharacterAdded:Connect(function(newcharacter: Model)
	character = newcharacter
end)

local CollectObjectFunctions = {}

local decayTime = 1
local displayPart = ReplicatedStorage.IncomeDisplayPart
displayPart.Parent = Workspace
local textLabel = displayPart.BillboardGui.Label
local currentAmount = 0
local lastUpdateTime = nil
local upwardController =
	TweenController.new(displayPart, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
local textFadeController =
	TweenController.new(textLabel, TweenInfo.new(decayTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
local strokeFadeController =
	TweenController.new(textLabel.UIStroke, TweenInfo.new(decayTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
function CollectObjectFunctions.updateCounter(amount)
	local now = tick()

	if lastUpdateTime and now - lastUpdateTime > decayTime then
		currentAmount = 0
	end

	currentAmount += amount

	local headPos = character.Head.Position
	displayPart.Position = headPos

	textLabel.Text = currentAmount
	textLabel.TextTransparency = 0
	textLabel.UIStroke.Transparency = 0

	upwardController:play({
		Position = headPos + Vector3.new(0, 2, 0),
	})
	textFadeController:play({
		TextTransparency = 1,
	})
	strokeFadeController:play({
		Transparency = 1,
	})

	lastUpdateTime = now
end

-- tuning knobs:
local followTime = 1
local followSpeed = 3 -- higher = faster following
local accel = 12.5
local stopDistance = 1 -- when closer than this, we destroy the part

function CollectObjectFunctions.collectObject(part: Part, collectedCallback)
	if not character then
		return
	end

	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end

	-- so we dont accidentally recollect
	part.Parent = workspace

	-- random horizontal direction
	local angle = math.random() * math.pi * 2
	local horizontal = Vector3.new(math.cos(angle), 0, math.sin(angle))

	-- force 45° upward direction
	local direction = (horizontal + Vector3.new(0, 1, 0)).Unit

	local startPos = part.Position
	local endPos = startPos + (direction * 6.5)
	local newSize = part.Size / 2

	-- this is what creates the "arc height"
	local controlPoint = (startPos + endPos) / 2 + Vector3.new(0, 3, 0)

	local progress = Instance.new("NumberValue")

	local tween1 = TweenService:Create(
		progress,
		TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Value = 1 }
	)

	local connection
	connection = RunService.RenderStepped:Connect(function()
		local t = progress.Value

		-- quadratic bezier curve
		local p1 = startPos:Lerp(controlPoint, t)
		local p2 = controlPoint:Lerp(endPos, t)
		local curvePos = p1:Lerp(p2, t)

		part.Position = curvePos
		part.Size = part.Size:Lerp(newSize, 0.2)
	end)

	tween1:Play()
	tween1.Completed:Wait()

	connection:Disconnect()
	progress:Destroy()
	PlaySound({ "Woosh" }, 0.05, part)

	-- follow loop (runs on RenderStepped so it tracks player movement smoothly)
	while part and part.Parent and hrp and (part.Position - hrp.Position).Magnitude > stopDistance do
		local dt = RunService.RenderStepped:Wait()
		-- alpha is scaled by dt so followSpeed becomes roughly studs/sec
		local currentSpeed = followSpeed + (followTime * accel)
		local alpha = math.clamp(currentSpeed * dt, 0, 1)
		part.Position = part.Position:Lerp(hrp.Position, alpha)
		-- optional: keep shrinking slightly as it homes in
		part.Size = part.Size:Lerp(newSize, 0.12)
	end

	-- final snap and cleanup (only if part still exists)
	if part and part.Parent then
		-- snap to HRP so it doesn't hover just outside stopDistance
		if hrp and hrp.Parent then
			part.Position = hrp.Position
		end
		collectedCallback()
		part:Destroy()
	end
	part:Destroy()
end

return CollectObjectFunctions
