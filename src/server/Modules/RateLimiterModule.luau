--!strict
-- Limite de pedidos por jogador: permite uma rajada curta e repõe aos poucos, para pedidos
-- que a rede entrega juntos não serem descartados.

type Bucket = { tokens: number, updatedAt: number }

export type RateLimiter = {
	allow: (player: Player) -> boolean,
	forget: (player: Player) -> (),
}

local RateLimiterModule = {}

function RateLimiterModule.new(burst: number, refillPerSecond: number): RateLimiter
	local buckets: { [Player]: Bucket } = {}

	local function allow(player: Player): boolean
		local now = os.clock()
		local bucket = buckets[player] or { tokens = burst, updatedAt = now }
		buckets[player] = bucket

		bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.updatedAt) * refillPerSecond)
		bucket.updatedAt = now
		if bucket.tokens < 1 then
			return false
		end

		bucket.tokens -= 1

		return true
	end

	local function forget(player: Player)
		buckets[player] = nil
	end

	return table.freeze({ allow = allow, forget = forget })
end

return table.freeze(RateLimiterModule)
