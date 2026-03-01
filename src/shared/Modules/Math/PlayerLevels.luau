local PlayerLevels = {}

PlayerLevels.Levels = {}

local MAX_LEVEL = 100
local BASE_XP = 100
local GROWTH_RATE = 1.12

local totalXP = 0

for level = 1, MAX_LEVEL do
	if level == 1 then
		PlayerLevels.Levels[level] = {
			requirement = 0,
			total = 0,
		}
	else
		local requirement = math.floor(BASE_XP * (GROWTH_RATE ^ (level - 2)))
		totalXP += requirement

		PlayerLevels.Levels[level] = {
			requirement = requirement,
			total = totalXP,
		}
	end
end

PlayerLevels.MaxLevel = MAX_LEVEL

-- LOOKUP FUNCTIONS

function PlayerLevels:GetLevelFromXP(xp)
	for level = self.MaxLevel, 1, -1 do
		if xp >= self.Levels[level].total then
			return level
		end
	end
	return 1
end

function PlayerLevels:GetXPForLevel(level)
	return self.Levels[level] and self.Levels[level].total or 0
end

function PlayerLevels:GetRequirement(level)
	return self.Levels[level] and self.Levels[level].requirement or 0
end

-- PROGRESSION

function PlayerLevels:GetXPIntoLevel(xp)
	local level = self:GetLevelFromXP(xp)
	return xp - self.Levels[level].total
end

function PlayerLevels:GetXPRemaining(xp)
	local level = self:GetLevelFromXP(xp)

	if level >= self.MaxLevel then
		return 0
	end

	local nextTotal = self.Levels[level + 1].total
	return nextTotal - xp
end

function PlayerLevels:GetProgressPercent(xp)
	local level = self:GetLevelFromXP(xp)

	if level >= self.MaxLevel then
		return 1
	end

	local into = xp - self.Levels[level].total
	local needed = self.Levels[level + 1].requirement

	return math.clamp(into / needed, 0, 1)
end

-- LEVEL UP LOGIC

function PlayerLevels:CheckLevelUp(oldXP, newXP)
	local oldLevel = self:GetLevelFromXP(oldXP)
	local newLevel = self:GetLevelFromXP(newXP)

	return newLevel > oldLevel, newLevel - oldLevel
end

function PlayerLevels:GrantXP(currentXP, amount)
	local newXP = currentXP + amount

	local leveledUp, levelsGained = self:CheckLevelUp(currentXP, newXP)

	return {
		xp = newXP,
		leveledUp = leveledUp,
		levelsGained = levelsGained,
		newLevel = self:GetLevelFromXP(newXP),
	}
end

-- ========================

function PlayerLevels:IsMaxLevel(xp)
	return self:GetLevelFromXP(xp) >= self.MaxLevel
end

function PlayerLevels:ClampXP(xp)
	local maxXP = self.Levels[self.MaxLevel].total
	return math.clamp(xp, 0, maxXP)
end

return PlayerLevels
