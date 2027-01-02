--!strict
-- O que um bot faz para sair de onde travou: desviar, recalcular ou trocar de faixa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotPathFollower = require(script.Parent.BotPathFollower)
local BotPlanner = require(script.Parent.BotPlanner)
local BotProgress = require(script.Parent.BotProgress)
local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)

local STUCK = BotNavigationConfig.Stuck

type State = {
	_humanoid: Humanoid,
	_root: BasePart,
	_follower: BotPathFollower.BotPathFollower,
	_planner: BotPlanner.BotPlanner,
	_nextEscapeTime: number,
	_detourEnd: number,
}

local random = Random.new()

local BotRecovery = {}
BotRecovery.__index = BotRecovery

export type BotRecovery = typeof(setmetatable({} :: State, BotRecovery))

function BotRecovery.new(
	humanoid: Humanoid,
	root: BasePart,
	follower: BotPathFollower.BotPathFollower,
	planner: BotPlanner.BotPlanner
): BotRecovery
	return setmetatable({
		_humanoid = humanoid,
		_root = root,
		_follower = follower,
		_planner = planner,
		_nextEscapeTime = 0,
		_detourEnd = 0,
	}, BotRecovery)
end

function BotRecovery.isDetouring(self: BotRecovery): boolean
	return os.clock() < self._detourEnd
end

-- O ponto do desvio, de preferência no lado sorteado. nil com o vazio dos dois lados
local function findDetour(root: BasePart): Vector3?
	local side = if random:NextInteger(0, 1) == 0 then -1 else 1
	for _, direction in { side, -side } do
		local point = root.Position + root.CFrame.RightVector * direction * STUCK.DetourDistance
		if SceneryModule.castRay(point, -Vector3.yAxis * STUCK.DetourMaxDrop) then
			return point
		end
	end

	return nil
end

-- Um pulo para o lado, para soltar de uma quina
local function detour(self: BotRecovery)
	local root, humanoid = self._root, self._humanoid
	humanoid:MoveTo(findDetour(root) or root.Position)
	if self._follower:isGrounded() then
		humanoid.Jump = true
	end
	self._detourEnd = os.clock() + STUCK.DetourDuration
end

function BotRecovery.recover(self: BotRecovery, recovery: BotProgress.Recovery)
	if recovery == "ChangeLane" then
		self._planner:changeLane()
		return
	end
	if recovery == "Detour" then
		detour(self)
		return
	end

	self._follower:stop()
end

-- De um bot preso que não pode voltar à base, de tempos em tempos
function BotRecovery.tryEscape(self: BotRecovery)
	local now = os.clock()
	if now < self._nextEscapeTime then
		return
	end

	self._nextEscapeTime = now + BotNavigationConfig.Trapped.RetryInterval
	self._planner:retry()
	detour(self)
end

return BotRecovery
