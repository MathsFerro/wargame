--!strict
-- A mira de um bot: em que ritmo ele atira e quanto erra. O erro é dele, e não da arma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local SpreadModule = require(ReplicatedStorage.Shared.Modules.SpreadModule)

local AIM = BotCombatConfig.Aim

export type Motion = { isTargetMoving: boolean, isSelfMoving: boolean }

type State = {
	_difficulty: BotCombatConfig.Difficulty,
	_burst: BotCombatConfig.Burst,
	_shotsLeft: number, -- da rajada em andamento
	_shotsFired: number, -- já dados nela
	_nextBurstAt: number,
	_engagedAt: number, -- quando pôde atirar no alvo atual
}

local random = Random.new()

local BotAim = {}
BotAim.__index = BotAim

export type BotAim = typeof(setmetatable({} :: State, BotAim))

function BotAim.new(difficulty: BotCombatConfig.Difficulty, weaponId: string): BotAim
	return setmetatable({
		_difficulty = difficulty,
		_burst = difficulty.Bursts[weaponId],
		_shotsLeft = 0,
		_shotsFired = 0,
		_nextBurstAt = 0,
		_engagedAt = 0,
	}, BotAim)
end

-- Um alvo novo: a mira precisa assentar de novo, e a pausa da rajada anterior continua valendo
function BotAim.engage(self: BotAim, readyAt: number)
	self._engagedAt = readyAt
	self._shotsLeft = 0
	self._nextBurstAt = math.max(self._nextBurstAt, readyAt)
end

function BotAim.isReady(self: BotAim, now: number): boolean
	return self._shotsLeft > 0 or now >= self._nextBurstAt
end

function BotAim.isBurstOver(self: BotAim): boolean
	return self._shotsLeft == 0
end

function BotAim.startBurst(self: BotAim)
	local shots = self._burst.Shots
	self._shotsLeft = random:NextInteger(shots.Min, shots.Max)
	self._shotsFired = 0
end

-- Segura o tiro, e com ele o resto da rajada
function BotAim.postpone(self: BotAim, untilTime: number)
	self._shotsLeft = 0
	self._nextBurstAt = untilTime
end

function BotAim.registerShot(self: BotAim, now: number)
	self._shotsLeft -= 1
	self._shotsFired += 1
	if self._shotsLeft == 0 then
		local pause = self._burst.Pause
		self._nextBurstAt = now + random:NextNumber(pause.Min, pause.Max)
	end
end

-- Quem segura o gatilho perde a mão da arma aos poucos
local function getSprayScale(self: BotAim): number
	local sprayed = math.min(self._shotsFired / AIM.SprayShots, 1)

	return 1 + (AIM.SprayScale - 1) * sprayed
end

local function getError(self: BotAim, now: number, motion: Motion): number
	local settled = math.clamp((now - self._engagedAt) / AIM.SettleTime, 0, 1)
	local angle = self._difficulty.Error * (AIM.FirstShotScale + (1 - AIM.FirstShotScale) * settled)
	angle *= getSprayScale(self)
	if motion.isTargetMoving then
		angle *= AIM.MovingTargetScale
	end
	if motion.isSelfMoving then
		angle *= AIM.MovingSelfScale
	end

	return math.min(angle, self._difficulty.MaxError)
end

-- A direção deste tiro. direction é a exata, unitária
function BotAim.deflect(self: BotAim, direction: Vector3, now: number, motion: Motion): Vector3
	return SpreadModule.deflect(direction, getError(self, now, motion), random)
end

return BotAim
