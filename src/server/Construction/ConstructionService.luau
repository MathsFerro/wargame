--!strict
-- Cria as construções no mundo, regenera a vida delas e devolve a terra quando o próprio dono
-- destrói uma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BlockInventoryService = require(script.Parent.Parent.BlockPlacement.BlockInventoryService)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModelModule = require(ReplicatedStorage.Shared.Modules.ConstructionModelModule)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local DirtBlockFactory = require(script.Parent.Parent.DestructibleBlock.DirtBlockFactory)

local REGENERATION = ConstructionConfig.Regeneration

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

-- Cada dano reinicia a espera. A conexão acaba junto com a construção
local function watchDamage(construction: BasePart)
	local lastHealth = BlockHealthModule.getMaxHealth(construction)
	local regenerationThread: thread? = nil

	construction:GetAttributeChangedSignal(BlockConfig.HealthAttribute):Connect(function()
		local health = BlockHealthModule.getHealth(construction)
		local isDamage = health < lastHealth
		lastHealth = health
		if not isDamage then
			return
		end

		if regenerationThread and coroutine.status(regenerationThread) ~= "dead" then
			task.cancel(regenerationThread)
		end
		regenerationThread = task.spawn(regenerate, construction)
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

-- A posição e o custo já foram validados por quem chama. Retorna a peça, ainda sem pai
function ConstructionService.create(
	owner: Player,
	construction: ConstructionConfig.Construction,
	anchor: Vector3,
	facing: number
): BasePart
	local cframe = ConstructionModule.getCFrame(construction, anchor, facing)
	local model = ConstructionModelModule.build(construction, cframe)
	if not model then
		return DirtBlockFactory.create(cframe.Position)
	end

	model:SetAttribute(ConstructionConfig.MaxHealthAttribute, construction.MaxHealth)
	model:SetAttribute(ConstructionConfig.OwnerAttribute, owner.UserId)
	-- Gravado agora: a peça continua no time original se o dono trocar de time ou sair
	if owner.Team then
		model:SetAttribute(ConstructionConfig.TeamAttribute, owner.Team.Name)
	end
	model:SetAttribute(ConstructionConfig.CostAttribute, construction.Cost)
	model:SetAttribute(ConstructionConfig.IdAttribute, construction.Id)
	model:SetAttribute(ConstructionConfig.AnchorAttribute, anchor)
	model:SetAttribute(ConstructionConfig.FacingAttribute, facing)
	model:AddTag(ConstructionConfig.Tag)
	model:AddTag(BlockConfig.Tag)
	watchDamage(model)

	return model
end

return table.freeze(ConstructionService)
