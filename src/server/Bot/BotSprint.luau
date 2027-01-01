--!strict
-- A corrida de um bot durante uma vida: enquanto ele se move, longe do meio ou com a bandeira. Quem o cria chama stop no
-- fim da vida, porque o WalkSpeedService guarda o pedido até ele ser liberado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local MovementConfig = require(ReplicatedStorage.Shared.MovementConfig)
local SprintBlockModule = require(ReplicatedStorage.Shared.Modules.SprintBlockModule)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)

local SPRINT = BotNavigationConfig.Sprint

type State = {
	_character: Model,
	_humanoid: Humanoid,
	_isSprinting: boolean,
	_lastMoveTime: number,
}

local BotSprint = {}
BotSprint.__index = BotSprint

export type BotSprint = typeof(setmetatable({} :: State, BotSprint))

function BotSprint.new(character: Model, humanoid: Humanoid): BotSprint
	return setmetatable({
		_character = character,
		_humanoid = humanoid,
		_isSprinting = false,
		_lastMoveTime = 0,
	}, BotSprint)
end

local function setSprinting(self: BotSprint, isSprinting: boolean)
	if self._isSprinting == isSprinting then
		return
	end

	self._isSprinting = isSprinting
	self._character:SetAttribute(MovementConfig.SprintingAttribute, isSprinting)
	if isSprinting then
		WalkSpeedService.request(self._humanoid, "Sprint", MovementConfig.SprintWalkSpeed)
	else
		WalkSpeedService.release(self._humanoid, "Sprint")
	end
end

-- isEverywhere libera a corrida também no meio
function BotSprint.update(
	self: BotSprint,
	position: Vector3,
	isMoving: boolean,
	isEverywhere: boolean
)
	local now = os.clock()
	if isMoving then
		self._lastMoveTime = now
	end

	local limit = if self._isSprinting then SPRINT.StopDistance else SPRINT.StartDistance
	setSprinting(
		self,
		(isEverywhere or math.abs(position.Z) > limit)
			and now - self._lastMoveTime < SPRINT.IdleGrace
			and not SprintBlockModule.isBlocked(self._character)
	)
end

function BotSprint.stop(self: BotSprint)
	setSprinting(self, false)
end

return BotSprint
