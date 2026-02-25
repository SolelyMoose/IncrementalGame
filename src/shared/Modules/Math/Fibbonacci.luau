local Sequence = {}

-- cache for memoization (VERY important for performance)
local cache = {
	[1] = 1,
	[2] = 1,
}

function Sequence.Get(n: number): number
	if n == 0 then
		-- if num isnt positive
		return 1
	elseif n < 0 then
		error("Number must be positive!")
	end

	if cache[n] then
		return cache[n]
	end

	for i = 3, n do
		if not cache[i] then
			cache[i] = cache[i - 1] + cache[i - 2]
		end
	end

	return cache[n]
end

return Sequence
