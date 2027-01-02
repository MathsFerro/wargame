--!strict
-- Regra dos blocos destrutíveis: vida e quebra. Qualquer fonte de dano usa applyDamage.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local VolumeModule = require(ReplicatedStorage.Shared.Modules.VolumeModule)

export type Response = { Success: boolean, Message: string, HasBroken: boolean? }
export type BreakObserver = (brokenBlocks: { BlockConfig.BrokenBlock }) -> ()

-- attacker é quem deu o último dano
export type DestroyedObserver = (block: BasePart, attacker: Player?) -> ()

local breakObserver: BreakObserver? = nil
local destroyedObservers: { DestroyedObserver } = {}
-- As quebras de um groupBreaks, para um só aviso
local groupedBreaks: { BlockConfig.BrokenBlock }? = nil

local DestructibleBlockService = {}

local function registerBlock(block: Instance)
	if not block:IsA("BasePart") then
		warn(`{block:GetFullName()} tem a tag {BlockConfig.Tag}, mas não é uma Part`)
		return
	end

	-- O sinal volta a disparar se o bloco mudar de pai, e isso não pode curá-lo
	block:SetAttribute(BlockConfig.HealthAttribute, BlockHealthModule.getHealth(block))
end

local function reportBreak(brokenBlock: BlockConfig.BrokenBlock)
	if groupedBreaks then
		table.insert(groupedBreaks, brokenBlock)
	elseif breakObserver then
		breakObserver({ brokenBlock })
	end
end

local function breakBlock(block: BasePart, isDug: boolean, attacker: Player?)
	if breakObserver then
		local volume = ConstructionModule.findSolidVolume(block) or VolumeModule.fromPart(block)
		reportBreak({
			cframe = volume.cframe,
			size = volume.size,
			color = block.Color,
			material = block.Material,
			isHollow = block.Transparency >= 1,
			-- O som de terra é só dos blocos
			isDug = isDug and not BlockHealthModule.isConstruction(block),
		})
	end
	for _, observer in destroyedObservers do
		observer(block, attacker)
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

-- Junta em um só aviso tudo o que quebrar durante a ação, que não pode pausar a thread
function DestructibleBlockService.groupBreaks(action: () -> ())
	-- Dentro de outra junção, o aviso é o dela
	if groupedBreaks then
		action()
		return
	end

	local broken: { BlockConfig.BrokenBlock } = {}
	groupedBreaks = broken
	action()
	groupedBreaks = nil

	if breakObserver and #broken > 0 then
		breakObserver(broken)
	end
end

-- Chamado antes de o bloco sumir. O observador não pode pausar a thread
function DestructibleBlockService.observeDestroyed(observer: DestroyedObserver)
	table.insert(destroyedObservers, observer)
end

-- Só o efeito de quebra do cenário, que continua existindo
function DestructibleBlockService.reportSceneryBreak(scenery: Model)
	DestructibleBlockService.groupBreaks(function()
		for _, part in scenery:GetDescendants() do
			if part:IsA("BasePart") then
				reportBreak({
					cframe = part.CFrame,
					size = part.Size,
					color = part.Color,
					material = part.Material,
					isDug = false,
				})
			end
		end
	end)
end

-- Cenário que some junto com o apoio, sem vida nem quem ganhe algo por ele
function DestructibleBlockService.breakScenery(scenery: Model)
	DestructibleBlockService.reportSceneryBreak(scenery)
	scenery:Destroy()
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
