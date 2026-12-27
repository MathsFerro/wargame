--!strict
-- Regra dos blocos destrutíveis: vida e quebra. Qualquer fonte de dano usa applyDamage.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)

export type Response = { Success: boolean, Message: string, HasBroken: boolean? }
export type BreakObserver = (brokenBlock: BlockConfig.BrokenBlock) -> ()

-- attacker é quem deu o último dano
export type DestroyedObserver = (block: BasePart, attacker: Player?) -> ()

local breakObserver: BreakObserver? = nil
local destroyedObserver: DestroyedObserver? = nil

local DestructibleBlockService = {}

local function registerBlock(block: Instance)
	if not block:IsA("BasePart") then
		warn(`{block:GetFullName()} tem a tag {BlockConfig.Tag}, mas não é uma Part`)
		return
	end

	-- O sinal volta a disparar se o bloco mudar de pai, e isso não pode curá-lo
	block:SetAttribute(BlockConfig.HealthAttribute, BlockHealthModule.getHealth(block))
end

local function breakBlock(block: BasePart, isDug: boolean, attacker: Player?)
	if breakObserver then
		breakObserver({
			cframe = block.CFrame,
			size = block.Size,
			color = block.Color,
			material = block.Material,
			-- O som de terra é só dos blocos
			isDug = isDug and not BlockHealthModule.isConstruction(block),
		})
	end
	if destroyedObserver then
		destroyedObserver(block, attacker)
	end

	block:Destroy()
end

function DestructibleBlockService.init()
	CollectionService:GetInstanceAddedSignal(BlockConfig.Tag):Connect(registerBlock)

	for _, block in CollectionService:GetTagged(BlockConfig.Tag) do
		registerBlock(block)
	end
end

function DestructibleBlockService.observeBreak(observer: BreakObserver)
	breakObserver = observer
end

-- Chamado antes de o bloco sumir
function DestructibleBlockService.observeDestroyed(observer: DestroyedObserver)
	destroyedObserver = observer
end

DestructibleBlockService.canBeDamaged = BlockHealthModule.canBeDamaged

function DestructibleBlockService.applyDamage(
	block: BasePart,
	amount: number,
	isDigging: boolean?,
	attacker: Player?
): Response
	if not DestructibleBlockService.canBeDamaged(block) then
		return { Success = false, Message = "This block can't be damaged" }
	end

	-- A negação também recusa NaN
	if not (amount > 0) then
		return { Success = false, Message = "Invalid damage" }
	end

	local health = math.max(BlockHealthModule.getHealth(block) - amount, 0)
	block:SetAttribute(BlockConfig.HealthAttribute, health)

	if health == 0 then
		breakBlock(block, isDigging == true, attacker)
	end

	return { Success = true, Message = "Block damaged", HasBroken = health == 0 }
end

return table.freeze(DestructibleBlockService)
