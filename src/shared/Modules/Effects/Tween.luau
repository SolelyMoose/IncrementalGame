local TweenService = game:GetService("TweenService")
return function(object, tweenInfo, properties, autoPlay)
	local tween = TweenService:Create(object, tweenInfo, properties)
	if autoPlay then
		tween:Play()
	end
	return tween
end
