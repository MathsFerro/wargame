--!strict
-- Para onde um bot parado olha: de tempos em tempos, outro ponto em volta de para onde ele estava
-- virado ao parar, para vigiar o lugar em vez de ficar imóvel. Usado apenas pelo BotNavigator.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)

local LOOKOUT = BotCombatConfig.Lookout

type State = {
	_root: BasePart,
	_forward: Vector3?, -- para onde ele estava virado ao parar; nil fora de uma vigia
	_point: Vector3,
	_nextLookAt: number,
}

local random = Random.new()

local BotLookout = {}
BotLookout.__index = BotLookout

export type BotLookout = typeof(setmetatable({} :: State, BotLookout))

function BotLookout.new(root: BasePart): BotLookout
	return setmetatable({
		_root = root,
		_forward = nil :: Vector3?,
		_point = root.Position,
		_nextLookAt = 0,
	}, BotLookout)
end

local function readForward(root: BasePart): Vector3
	local look = root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)

	return if flat.Magnitude > 0 then flat.Unit else Vector3.zAxis
end

local function pickPoint(self: BotLookout, forward: Vector3): Vector3
	local turn = math.rad(random:NextNumber(-LOOKOUT.MaxTurn, LOOKOUT.MaxTurn))
	local direction = CFrame.Angles(0, turn, 0):VectorToWorldSpace(forward)

	return self._root.Position + direction * LOOKOUT.Distance
end

-- O ponto para olhar agora. A primeira chamada depois de rest começa outra vigia
function BotLookout.getFocus(self: BotLookout): Vector3
	local now = os.clock()
	local forward = self._forward or readForward(self._root)
	self._forward = forward
	if now >= self._nextLookAt then
		local interval = LOOKOUT.Interval
		self._point = pickPoint(self, forward)
		self._nextLookAt = now + random:NextNumber(interval.Min, interval.Max)
	end

	return self._point
end

-- O bot voltou a andar ou a lutar
function BotLookout.rest(self: BotLookout)
	self._forward = nil
	self._nextLookAt = 0
end

return BotLookout
