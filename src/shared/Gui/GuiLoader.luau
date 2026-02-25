for _, otherScript in script.Parent:GetChildren() do
	if otherScript == script then
		continue
	end

	local module = require(otherScript)
	if module.init then
		module.init()
	end
end

return {}
