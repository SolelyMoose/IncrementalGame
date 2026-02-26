local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local SoundsFolder = ReplicatedStorage:WaitForChild("Sounds")

local function getSound(path)
	local current = SoundsFolder

	for i, obj in ipairs(path) do
		current = current:FindFirstChild(obj)

		if not current then
			warn("Couldn't find sound. Broke at:", obj)
			return nil
		end
	end

	-- If final result is a folder, pick random sound from it
	if current:IsA("Folder") then
		local children = current:GetChildren()
		if #children == 0 then
			warn("Sound folder is empty:", current:GetFullName())
			return nil
		end

		current = children[math.random(1, #children)]
	end

	if not current:IsA("Sound") then
		warn("Expected Sound, found:", current.ClassName)
		return nil
	end

	return current
end

return function(path, volume, parent)
	local soundTemplate = getSound(path)
	if not soundTemplate then
		return
	end

	local sound = soundTemplate:Clone()
	sound.Volume = volume
	sound.Parent = parent or workspace
	sound:Play()

	Debris:AddItem(sound, sound.TimeLength + 0.5)
end
