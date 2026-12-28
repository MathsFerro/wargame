--!strict
-- Regra do arame farpado: quem está dentro de um arame inimigo anda devagar e toma dano, e a
-- eliminação conta para quem o construiu. Tudo é conferido aqui, sem nada vindo do client.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BarbedWireConfig = require(ReplicatedStorage.Shared.BarbedWireConfig)
local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local KillFeedService = require(script.Parent.Parent.KillFeed.KillFeedService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)

local WEAPON_ID = ConstructionConfig.Catalog.BarbedWire.Id

export type EnterObserver = (player: Player) -> ()

-- Quem já entrou em um arame nesta vida
type Victim = {
	character: Model,
	isInside: boolean,
	-- Sobrevive à saída, para sair e entrar de novo não acelerar o dano
	nextDamageTime: number,
}

local victims: { [Humanoid]: Victim } = {}
local wires: { [Instance]: true } = {}
local enterObservers: { EnterObserver } = {}

local wireParams = OverlapParams.new()
wireParams.FilterType = Enum.RaycastFilterType.Include
local isWireFilterOutdated = true

local BarbedWireService = {}

local function addWire(part: Instance)
	local construction = ConstructionModule.find(part)
	if construction and construction.Id == WEAPON_ID then
		wires[part] = true
		isWireFilterOutdated = true
	end
end

local function removeWire(part: Instance)
	if wires[part] then
		wires[part] = nil
		isWireFilterOutdated = true
	end
end

local function refreshWireFilter()
	if not isWireFilterOutdated then
		return
	end

	local parts = {}
	for part in wires do
		table.insert(parts, part)
	end
	wireParams.FilterDescendantsInstances = parts
	isWireFilterOutdated = false
end

local function findLivingHumanoid(character: Model): Humanoid?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not character:IsDescendantOf(workspace) or not humanoid or humanoid.Health <= 0 then
		return nil
	end

	return humanoid
end

-- Os arames inimigos em que alguma parte do corpo está. A raiz invisível fica de fora: deitado,
-- ela continua em pé sobre o corpo
local function findEnemyWires(character: Model): { BasePart }
	local found: { BasePart } = {}
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") or not next(wires) then
		return found
	end

	local reach = BarbedWireConfig.BodyReach
	if #workspace:GetPartBoundsInRadius(root.Position, reach, wireParams) == 0 then
		return found
	end

	local teamName = CharacterDamageModule.getTeamName(character)
	for _, limb in character:GetChildren() do
		if not limb:IsA("BasePart") or limb == root then
			continue
		end
		for _, wire in workspace:GetPartsInPart(limb, wireParams) do
			local wireTeam = wire:GetAttribute(ConstructionConfig.TeamAttribute)
			if wireTeam and wireTeam ~= teamName then
				table.insert(found, wire)
			end
		end
	end

	return found
end

local function setInside(humanoid: Humanoid, victim: Victim, isInside: boolean)
	if victim.isInside == isInside then
		return
	end

	victim.isInside = isInside
	victim.character:SetAttribute(BarbedWireConfig.CharacterAttribute, isInside)
	if not isInside then
		WalkSpeedService.release(humanoid, "BarbedWire")
		return
	end

	WalkSpeedService.request(humanoid, "BarbedWire", BarbedWireConfig.WalkSpeed)
	local player = Players:GetPlayerFromCharacter(victim.character)
	if player then
		for _, observer in enterObservers do
			observer(player)
		end
	end
end

-- O dono que ganha o crédito: ainda no servidor e inimigo de quem está no arame. Quem trocou de
-- time não ganha nada ao ferir um colega novo nem a si mesmo
local function findCreditedOwner(overlapped: { BasePart }, victim: Model): Player?
	for _, wire in overlapped do
		local userId = wire:GetAttribute(ConstructionConfig.OwnerAttribute) :: number
		local owner = Players:GetPlayerByUserId(userId)
		if owner and not CharacterDamageModule.isAlly(owner, victim) then
			return owner
		end
	end

	return nil
end

local function reportElimination(owner: Player, character: Model)
	KillFeedService.reportKill(owner, character, WEAPON_ID)
	StatsService.reportKill(owner, character, WEAPON_ID, false)
	CombatFeedbackService.reportElimination(owner, character)
end

local function applyDamage(humanoid: Humanoid, character: Model, overlapped: { BasePart })
	-- A proteção ao nascer e o escudo são tratados aqui dentro
	local result = CharacterDamageModule.apply(humanoid, BarbedWireConfig.Damage)
	if not result.HasHit then
		return
	end

	local player = Players:GetPlayerFromCharacter(character)
	if player then
		CombatFeedbackService.reportDamageTaken(player, result.Damage)
	end

	local owner = findCreditedOwner(overlapped, character)
	if not owner then
		return
	end

	StatsService.reportDamage(owner, character, result.Damage)
	if result.IsElimination then
		reportElimination(owner, character)
	end
end

local function update(humanoid: Humanoid, character: Model)
	local overlapped = findEnemyWires(character)
	local isInside = #overlapped > 0
	if not victims[humanoid] and not isInside then
		return
	end

	local victim = victims[humanoid]
		or { character = character, isInside = false, nextDamageTime = 0 }
	victims[humanoid] = victim
	setInside(humanoid, victim, isInside)

	local now = os.clock()
	if not isInside or now < victim.nextDamageTime then
		return
	end

	-- Somar ao horário previsto impede que o intervalo da conferência atrase o dano. Muito depois
	-- dele, como na entrada, conta de agora, para o dano seguinte não sair adiantado
	local isLate = now - victim.nextDamageTime > BarbedWireConfig.CheckInterval * 2
	local scheduled = if isLate then now else victim.nextDamageTime
	victim.nextDamageTime = scheduled + BarbedWireConfig.DamageInterval
	applyDamage(humanoid, character, overlapped)
end

local function checkCharacters()
	refreshWireFilter()

	local living: { [Humanoid]: true } = {}
	for _, character in CharacterModule.findAll() do
		local humanoid = findLivingHumanoid(character)
		if humanoid then
			living[humanoid] = true
			update(humanoid, character)
		end
	end

	-- Morte, corpo removido e saída do jogador
	for humanoid, victim in victims do
		if not living[humanoid] then
			setInside(humanoid, victim, false)
			victims[humanoid] = nil
		end
	end
end

-- Avisa cada jogador que entra em um arame inimigo
function BarbedWireService.observeEnter(observer: EnterObserver)
	table.insert(enterObservers, observer)
end

function BarbedWireService.init()
	CollectionService:GetInstanceAddedSignal(ConstructionConfig.Tag):Connect(addWire)
	CollectionService:GetInstanceRemovedSignal(ConstructionConfig.Tag):Connect(removeWire)
	for _, part in CollectionService:GetTagged(ConstructionConfig.Tag) do
		addWire(part)
	end

	task.spawn(function()
		while true do
			task.wait(BarbedWireConfig.CheckInterval)
			checkCharacters()
		end
	end)
end

return table.freeze(BarbedWireService)
