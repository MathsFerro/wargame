--!strict
-- Cria as construções no mundo, repara e regenera a vida delas e devolve a terra quando o próprio
-- dono destrói uma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BlockInventoryService = require(script.Parent.Parent.BlockPlacement.BlockInventoryService)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModelModule = require(ReplicatedStorage.Shared.Modules.ConstructionModelModule)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local RepairModule = require(ReplicatedStorage.Shared.Modules.RepairModule)

-- O time é o de quando a peça foi posicionada: ela continua nele se o dono trocar de time ou sair
export type Owner = { userId: number, teamName: string? }
export type RepairResponse = { Success: boolean, Message: string, IsFull: boolean? }

type Wear = {
	health: number, -- a última vista, para reconhecer o dano
	damagedAt: number, -- em os.clock()
	regeneration: thread?,
}

local REGENERATION = ConstructionConfig.Regeneration

local wears: { [BasePart]: Wear } = {}

local ConstructionService = {}

local function regenerate(construction: BasePart)
	task.wait(REGENERATION.Delay)

	local maxHealth = BlockHealthModule.getMaxHealth(construction)
	-- A destruída fica sem pai, e o laço acaba
	while construction.Parent and BlockHealthModule.getHealth(construction) < maxHealth do
		local health = BlockHealthModule.getHealth(construction) + REGENERATION.Amount
		construction:SetAttribute(BlockConfig.HealthAttribute, math.min(health, maxHealth))
		task.wait(REGENERATION.Interval)
	end
end

local function cancelRegeneration(wear: Wear)
	local regeneration = wear.regeneration
	if regeneration and coroutine.status(regeneration) ~= "dead" then
		task.cancel(regeneration)
	end
end

-- Cada dano reinicia a espera da regeneração e a pausa do reparo; a cura, não
local function noteHealth(construction: BasePart)
	local wear = wears[construction]
	if not wear then
		return
	end

	local health = BlockHealthModule.getHealth(construction)
	local isDamage = health < wear.health
	wear.health = health
	if not isDamage then
		return
	end

	wear.damagedAt = os.clock()
	cancelRegeneration(wear)
	wear.regeneration = task.spawn(regenerate, construction)
end

-- As conexões acabam junto com a construção
local function watchDamage(construction: BasePart)
	local wear: Wear =
		{ health = BlockHealthModule.getMaxHealth(construction), damagedAt = -math.huge }
	wears[construction] = wear

	construction:GetAttributeChangedSignal(BlockConfig.HealthAttribute):Connect(function()
		noteHealth(construction)
	end)
	construction.Destroying:Once(function()
		wears[construction] = nil
		-- A espera é longa, e a thread manteria a peça destruída na memória
		cancelRegeneration(wear)
	end)
end

local function refundOwner(block: BasePart, attacker: Player?)
	local ownerUserId = block:GetAttribute(ConstructionConfig.OwnerAttribute)
	local cost = block:GetAttribute(ConstructionConfig.CostAttribute) :: number?
	if not attacker or not cost or ownerUserId ~= attacker.UserId then
		return
	end

	BlockInventoryService.add(attacker, math.floor(cost * ConstructionConfig.OwnerRefundRatio))
end

function ConstructionService.init()
	DestructibleBlockService.observeDestroyed(refundOwner)
end

-- Se ainda está na pausa do reparo. A vida é conferida na hora: o aviso de um dano deste mesmo frame
-- pode não ter chegado
function ConstructionService.isRecentlyDamaged(construction: BasePart): boolean
	noteHealth(construction)
	local wear = wears[construction]

	return wear ~= nil and os.clock() - wear.damagedAt < RepairConfig.DamagePause
end

-- Um hit de reparo. Quem chama já validou o jogador; aqui, só a peça: um hit não pode reviver a que
-- acabou de ser destruída
function ConstructionService.repair(construction: BasePart): RepairResponse
	if not RepairModule.isDamaged(construction) then
		return { Success = false, Message = "Nothing to repair" }
	end
	if ConstructionService.isRecentlyDamaged(construction) then
		return { Success = false, Message = "Damaged too recently" }
	end

	local maxHealth = BlockHealthModule.getMaxHealth(construction)
	local healed = BlockHealthModule.getHealth(construction) + maxHealth * RepairConfig.HealRatio
	local health = math.min(healed, maxHealth)
	construction:SetAttribute(BlockConfig.HealthAttribute, health)
	noteHealth(construction)
	-- Depois da vida, para o client já ver a cura quando o contador muda
	local count = construction:GetAttribute(RepairConfig.CountAttribute) :: number? or 0
	construction:SetAttribute(RepairConfig.CountAttribute, count + 1)

	return { Success = true, Message = "Repaired", IsFull = health >= maxHealth }
end

-- A posição e o custo já foram validados por quem chama. Retorna a peça, ainda sem pai
function ConstructionService.create(
	owner: Owner,
	construction: ConstructionConfig.Construction,
	cframe: CFrame
): BasePart
	local model = ConstructionModelModule.build(construction, cframe)

	model:SetAttribute(ConstructionConfig.MaxHealthAttribute, construction.MaxHealth)
	model:SetAttribute(ConstructionConfig.OwnerAttribute, owner.userId)
	model:SetAttribute(ConstructionConfig.TeamAttribute, owner.teamName)
	model:SetAttribute(ConstructionConfig.CostAttribute, construction.Cost)
	model:SetAttribute(ConstructionConfig.IdAttribute, construction.Id)
	model:SetAttribute(ConstructionConfig.VolumeAttribute, cframe)
	model:AddTag(ConstructionConfig.Tag)
	model:AddTag(BlockConfig.Tag)
	watchDamage(model)

	return model
end

return table.freeze(ConstructionService)
