--!strict
-- O combate de um bot durante uma vida: junta alvo, mira e arma, e decide a cada frame se ele atira. O
-- movimento continua só com o BotNavigator, que lê daqui a intenção. Quem o cria chama Destroy no fim da
-- vida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BotAim = require(script.Parent.BotAim)
local BotBreach = require(script.Parent.BotBreach)
local BotCombatConfig = require(ReplicatedStorage.Shared.BotCombatConfig)
local BotTactics = require(script.Parent.BotTactics)
local BotTargeting = require(script.Parent.BotTargeting)
local BotWeapon = require(script.Parent.BotWeapon)
local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local MIN_FACING = math.cos(math.rad(BotCombatConfig.Facing.MaxShootingAngle))

export type Options = {
	identity: ParticipantModule.Participant,
	teamName: string,
	character: Model,
	humanoid: Humanoid,
	weaponId: string,
	difficulty: BotCombatConfig.Difficulty,
	-- Ferido por alguém que ele não vê
	onUnseenAttack: () -> (),
	-- Quem carrega a bandeira do time dele
	findEnemyCarrier: () -> Model?,
	-- O que a bandeira exige dele agora
	readDuty: () -> BotTactics.Duty,
	-- Sem a arma na mão, como ao construir: ele não atira nem recarrega
	isBusy: () -> boolean,
}

type State = {
	_options: Options,
	_head: BasePart,
	_root: BasePart,
	_fireRange: number,
	_targeting: BotTargeting.BotTargeting,
	_aim: BotAim.BotAim,
	_weapon: BotWeapon.BotWeapon,
	_tactics: BotTactics.BotTactics,
	_breach: BotBreach.BotBreach,
	_engaged: BotTargeting.Target?, -- o alvo em que a mira está assentando
	_connection: RBXScriptConnection?,
}

local random = Random.new()

local BotCombat = {}
BotCombat.__index = BotCombat

export type BotCombat = typeof(setmetatable({} :: State, BotCombat))

local function isMoving(part: BasePart): boolean
	local velocity = part.AssemblyLinearVelocity

	return Vector2.new(velocity.X, velocity.Z).Magnitude >= WeaponConfig.Spread.MinMovingSpeed
end

-- Não há fogo amigo, mas o tiro pararia no aliado. E o alvo pode ter acabado de se esconder, antes de a
-- próxima conferência notar
local function isLineBlocked(self: BotCombat, displacement: Vector3): boolean
	local options = self._options
	local result = ShotRayModule.cast(options.character, self._head.Position, displacement)
	if not result then
		return false
	end

	local humanoid, character = CharacterDamageModule.findHumanoid(result.Instance)
	if not humanoid or not character then
		return true
	end

	return humanoid.Health > 0 and CharacterDamageModule.isAlly(options.identity, character)
end

local function isInRange(self: BotCombat, point: Vector3): boolean
	return (point - self._head.Position).Magnitude <= self._fireRange
end

-- O corpo gira antes de atirar, para o tiro não sair de lado
local function canShootToward(self: BotCombat, point: Vector3): boolean
	local offset = point - self._head.Position
	local flatOffset = Vector3.new(offset.X, 0, offset.Z)
	local isFacing = flatOffset.Magnitude == 0
		or flatOffset.Unit:Dot(self._root.CFrame.LookVector) >= MIN_FACING

	return isFacing
		and isInRange(self, point)
		-- Quem nasceu há pouco espera a proteção acabar, em vez de abrir mão dela
		and not self._options.character:FindFirstChildOfClass("ForceField")
end

local function shootAt(self: BotCombat, target: BotTargeting.Target, now: number)
	local aim, weapon = self._aim, self._weapon
	if not aim:isReady(now) or not weapon:canFire(now) then
		return
	end

	local displacement = target.part.Position - self._head.Position
	if isLineBlocked(self, displacement) then
		aim:postpone(now + BotCombatConfig.Aim.BlockedRetryDelay)
		self._targeting:reportBlockedLine(target, now)
		return
	end
	self._targeting:reportClearLine(target)
	if aim:isBurstOver() then
		aim:startBurst()
	end

	local motion = { isTargetMoving = isMoving(target.part), isSelfMoving = isMoving(self._head) }
	local direction = aim:deflect(displacement.Unit, now, motion)
	aim:registerShot(now)
	if weapon:fire(direction) then
		self._tactics:restartStandoff(now)
	end
end

local function engage(self: BotCombat, target: BotTargeting.Target, now: number)
	self._breach:postpone(now)
	if target ~= self._engaged then
		self._engaged = target
		self._aim:engage(target.readyAt)
		self._tactics:restartStandoff(target.readyAt)
	end
	if now >= target.readyAt and canShootToward(self, target.part.Position) then
		shootAt(self, target, now)
	end
end

-- Sem erro e na cadência da arma: a peça é grande e não reage
local function shootBreach(self: BotCombat, point: Vector3, now: number)
	if not self._weapon:canFire(now) or not canShootToward(self, point) then
		return
	end

	local offset = point - self._head.Position
	local direction = offset.Unit
	if self._breach:isClear(offset + direction * BotCombatConfig.Breach.AimOvershoot, now) then
		self._weapon:fire(direction)
	end
end

local function step(self: BotCombat)
	if self._options.humanoid.Health <= 0 then
		return
	end

	local now = os.clock()
	local duty = self._options.readDuty()
	-- Tocando a bandeira ou correndo com ela, ninguém atira
	if duty == "Touch" or duty == "Run" then
		self._targeting:suspend()
	else
		self._targeting:update(now)
	end
	if duty == "Touch" or self._options.isBusy() then
		return
	end

	local target = self._targeting:getTarget()
	if target then
		engage(self, target, now)
		return
	end
	if self._targeting:getMemoryPoint(now) then
		self._breach:postpone(now)
		self._weapon:reloadIfLow(BotCombatConfig.IdleReloadRatio)
		return
	end

	local breachPoint = self._breach:getPoint(now)
	if breachPoint then
		shootBreach(self, breachPoint, now)
		return
	end

	self._weapon:reloadIfLow(BotCombatConfig.IdleReloadRatio)
end

-- Sorteada uma vez por bot, com as chances da config
function BotCombat.pickDifficulty(): BotCombatConfig.Difficulty
	local difficulties = BotCombatConfig.Difficulties
	local total = 0
	for _, difficulty in difficulties do
		total += difficulty.Weight
	end

	local roll = random:NextNumber(0, total)
	for _, difficulty in difficulties do
		roll -= difficulty.Weight
		if roll <= 0 then
			return difficulty
		end
	end

	return difficulties[#difficulties]
end

-- Com o corpo no mundo e a arma na mão
function BotCombat.new(options: Options): BotCombat
	local character = options.character
	local head = character:FindFirstChild("Head") :: BasePart
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart
	local identity = options.identity
	local fireRange = BotCombatConfig.FireRanges[options.weaponId]
	local self = setmetatable({
		_options = options,
		_head = head,
		_root = root,
		_fireRange = fireRange,
		_targeting = BotTargeting.new({
			identity = identity,
			teamName = options.teamName,
			head = head,
			root = root,
			weaponRange = fireRange,
			reaction = options.difficulty.Reaction,
			onUnseenAttack = options.onUnseenAttack,
			findEnemyCarrier = options.findEnemyCarrier,
		}),
		_aim = BotAim.new(options.difficulty, options.weaponId),
		_weapon = BotWeapon.new({
			identity = identity,
			character = character,
			head = head,
			weaponId = options.weaponId,
		}),
		_tactics = BotTactics.new(options.difficulty.IsAgile),
		_breach = BotBreach.new(character, head, options.teamName),
		_engaged = nil :: BotTargeting.Target?,
		_connection = nil :: RBXScriptConnection?,
	}, BotCombat)

	self._connection = RunService.Heartbeat:Connect(function()
		debug.profilebegin("BotCombat")
		step(self)
		debug.profileend()
	end)

	return self
end

-- Como o bot quer se mover agora, para o BotNavigator
function BotCombat.getIntent(self: BotCombat): BotTactics.Intent
	local now = os.clock()
	local target = self._targeting:getTarget()
	local targetPoint = if target then target.part.Position else nil
	local _, isReloading = self._weapon:getState()

	return self._tactics:decide({
		duty = self._options.readDuty(),
		position = self._root.Position,
		targetPoint = targetPoint,
		isInRange = targetPoint ~= nil and isInRange(self, targetPoint),
		isFiring = target ~= nil and not isReloading and not self._aim:isBurstOver(),
		isReloading = isReloading,
		memoryPoint = self._targeting:getMemoryPoint(now),
		breachPoint = self._breach:getPoint(now),
		hasGivenUpBreach = self._breach:hasGivenUp(now),
	}, now)
end

-- O bot não consegue seguir até target: se é uma construção inimiga que o impede, atira nela
function BotCombat.openPassage(self: BotCombat, target: Vector3)
	self._breach:search(target)
end

-- A arma voltou à mão depois de outro item
function BotCombat.drawWeapon(self: BotCombat)
	self._weapon:draw()
end

-- A arma e as balas que ele tem agora
function BotCombat.getLoadedWeapon(self: BotCombat): (string, number)
	local ammo = self._weapon:getState()

	return self._options.weaponId, ammo
end

function BotCombat.Destroy(self: BotCombat)
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	self._targeting:Destroy()
	self._weapon:Destroy()
	self._breach:Destroy()
end

return BotCombat
