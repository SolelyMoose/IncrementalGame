local TweenService = game:GetService("TweenService")

local TweenController = {}
TweenController.__index = TweenController

function TweenController.new(instance, tweenInfo)
	return setmetatable({
		instance = instance,
		tweenInfo = tweenInfo,
		tween = nil,
	}, TweenController)
end

function TweenController:play(goal)
	if self.tween then
		self.tween:Cancel()
	end

	self.tween = TweenService:Create(self.instance, self.tweenInfo, goal)
	self.tween:Play()
end

return TweenController
