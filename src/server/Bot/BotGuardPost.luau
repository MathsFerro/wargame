--!strict
-- A ronda de um defensor: um ponto sorteado em volta da própria bandeira, uma pausa nele e o próximo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotFlagConfig = require(ReplicatedStorage.Shared.BotFlagConfig)
local BotRoutes = require(script.Parent.BotRoutes)

local GUARD = BotFlagConfig.Guard

type State = {
	_center: Vector3,
	_destination: BotRoutes.Destination,
	_count: number, -- cada ponto é outro destino
	_pauseEnd: number?, -- já no ponto
}

local random = Random.new()

local BotGuardPost = {}
BotGuardPost.__index = BotGuardPost

export type BotGuardPost = typeof(setmetatable({} :: State, BotGuardPost))

local function createDestination(center: Vector3, count: number): BotRoutes.Destination
	local angle = random:NextNumber(0, 2 * math.pi)
	local distance = random:NextNumber(GUARD.MinDistance, GUARD.MaxDistance)
	local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance

	return { id = `Guard{count}`, point = center + offset }
end

function BotGuardPost.new(center: Vector3): BotGuardPost
	return setmetatable({
		_center = center,
		_destination = createDestination(center, 1),
		_count = 1,
		_pauseEnd = nil :: number?,
	}, BotGuardPost)
end

local function hasArrived(self: BotGuardPost, position: Vector3): boolean
	local offset = position - self._destination.point

	return Vector2.new(offset.X, offset.Z).Magnitude <= GUARD.ArrivalDistance
end

-- A cada decisão. Retorna o ponto atual e se o bot está parado nele
function BotGuardPost.update(
	self: BotGuardPost,
	position: Vector3
): (BotRoutes.Destination, boolean)
	if not hasArrived(self, position) then
		return self._destination, false
	end

	local now = os.clock()
	local pauseEnd = self._pauseEnd or now + random:NextNumber(GUARD.MinPause, GUARD.MaxPause)
	self._pauseEnd = pauseEnd
	if now < pauseEnd then
		return self._destination, true
	end

	self._count += 1
	self._destination = createDestination(self._center, self._count)
	self._pauseEnd = nil

	return self._destination, false
end

return BotGuardPost
