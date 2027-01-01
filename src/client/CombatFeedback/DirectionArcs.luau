--!strict
-- Arcos que apontam quem atingiu o jogador: um por atacante, acompanhando o giro da câmera.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CombatFeedbackConfig = require(ReplicatedStorage.Shared.CombatFeedbackConfig)
local DirectionArc = require(script.Parent.DirectionArc)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)

local CONFIG = CombatFeedbackConfig.DirectionArc

type Participant = ParticipantModule.Participant

type Active = {
	arc: DirectionArc.DirectionArc,
	attackerPosition: Vector3, -- no momento do acerto
	startedAt: number,
}

type State = {
	_pool: ObjectPoolModule.ObjectPool<DirectionArc.DirectionArc>,
	_created: { DirectionArc.DirectionArc }, -- todos os do pool, para o Destroy
	_active: { [Participant]: Active },
	_connection: RBXScriptConnection?,
}

local DirectionArcs = {}
DirectionArcs.__index = DirectionArcs

export type DirectionArcs = typeof(setmetatable({} :: State, DirectionArcs))

function DirectionArcs.new(parent: Instance): DirectionArcs
	local created: { DirectionArc.DirectionArc } = {}
	local pool = ObjectPoolModule.new({
		Create = function()
			local arc = DirectionArc.new(parent)
			table.insert(created, arc)
			return arc
		end,
		OnAcquire = function(arc: DirectionArc.DirectionArc)
			arc:setVisible(true)
		end,
		OnRelease = function(arc: DirectionArc.DirectionArc)
			arc:setVisible(false)
		end,
		InitialSize = CONFIG.MaxActive,
	})

	return setmetatable(
		{ _pool = pool, _created = created, _active = {} :: { [Participant]: Active } },
		DirectionArcs
	)
end

-- Ângulo do atacante em relação à frente da câmera, no plano do chão. A frente sai do vetor
-- da direita, que continua horizontal com a câmera olhando para cima ou para baixo
local function findScreenAngle(camera: Camera, position: Vector3): number
	local right = camera.CFrame.RightVector
	local forward = -right:Cross(Vector3.yAxis)
	local toPosition = position - camera.CFrame.Position

	return math.atan2(toPosition:Dot(right), toPosition:Dot(forward))
end

local function release(self: DirectionArcs, attacker: Participant)
	local active = self._active[attacker]
	if not active then
		return
	end

	self._active[attacker] = nil
	self._pool:Release(active.arc)
end

local function stopUpdating(self: DirectionArcs)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
end

local function update(self: DirectionArcs)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local now = os.clock()
	for attacker, active in self._active do
		local remaining = active.startedAt + CONFIG.Duration - now
		if remaining <= 0 then
			release(self, attacker)
			continue
		end

		local angle = findScreenAngle(camera, active.attackerPosition)
		active.arc:point(angle, math.min(remaining / CONFIG.FadeDuration, 1))
	end

	if not next(self._active) then
		stopUpdating(self)
	end
end

-- Abre espaço quando o teto é atingido
local function releaseOldestAtLimit(self: DirectionArcs)
	local oldest: Participant? = nil
	local oldestStartedAt = math.huge
	local count = 0

	for attacker, active in self._active do
		count += 1
		if active.startedAt < oldestStartedAt then
			oldest = attacker
			oldestStartedAt = active.startedAt
		end
	end

	if oldest and count >= CONFIG.MaxActive then
		release(self, oldest)
	end
end

local function createActive(self: DirectionArcs, attacker: Participant, position: Vector3): Active
	releaseOldestAtLimit(self)

	local active = { arc = self._pool:Acquire(), attackerPosition = position, startedAt = 0 }
	self._active[attacker] = active

	return active
end

function DirectionArcs.show(self: DirectionArcs, attacker: Participant, attackerPosition: Vector3)
	local active = self._active[attacker] or createActive(self, attacker, attackerPosition)
	active.attackerPosition = attackerPosition
	active.startedAt = os.clock()
	update(self)

	if not self._connection then
		self._connection = RunService.RenderStepped:Connect(function()
			update(self)
		end)
	end
end

function DirectionArcs.clear(self: DirectionArcs)
	for attacker in table.clone(self._active) do
		release(self, attacker)
	end
	stopUpdating(self)
end

function DirectionArcs.Destroy(self: DirectionArcs)
	self:clear()
	for _, arc in self._created do
		arc:Destroy()
	end
	table.clear(self._created)
end

return DirectionArcs
