--!strict
-- Observa os blocos destrutíveis: reage a cada dano e faz o pop de cada quebra, de qualquer jogador.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockBreakSound = require(script.Parent.BlockBreakSound)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BlockPop = require(script.Parent.BlockPop)
local BlockReaction = require(script.Parent.BlockReaction)
local DestructibleBlockServiceClient = require(script.Parent.DestructibleBlockServiceClient)

type Watch = {
	connection: RBXScriptConnection,
	health: number,
	reaction: BlockReaction.BlockReaction?,
}

local watches: { [Instance]: Watch } = {}

local function showDamage(block: BasePart, watch: Watch): BlockReaction.BlockReaction
	local reaction = watch.reaction or BlockReaction.new(block)
	watch.reaction = reaction
	reaction:setDamage(1 - watch.health / BlockConfig.MaxHealth)

	return reaction
end

local function onHealthChanged(block: BasePart, watch: Watch)
	local health = BlockHealthModule.getHealth(block)
	local wasHit = health < watch.health
	watch.health = health
	-- Na quebra não há quique nem vermelho: quem aparece é o pop
	if not wasHit or health <= 0 then
		return
	end

	showDamage(block, watch):play()
end

local function watchBlock(block: Instance)
	if not block:IsA("BasePart") or watches[block] then
		return
	end

	local watch: Watch
	local signal = block:GetAttributeChangedSignal(BlockConfig.HealthAttribute)
	watch = {
		health = BlockHealthModule.getHealth(block),
		connection = signal:Connect(function()
			onHealthChanged(block, watch)
		end),
	}
	watches[block] = watch

	-- Quem entra depois também vê o dano que o bloco já sofreu
	if watch.health < BlockConfig.MaxHealth then
		showDamage(block, watch)
	end
end

local function unwatchBlock(block: Instance)
	local watch = watches[block]
	if not watch then
		return
	end

	watches[block] = nil
	watch.connection:Disconnect()
	if watch.reaction then
		watch.reaction:Destroy()
	end
end

DestructibleBlockServiceClient.onBlockBroken(function(brokenBlock)
	BlockPop.play(brokenBlock)
	if brokenBlock.isDug then
		BlockBreakSound.play(brokenBlock.cframe.Position)
	end
end)

CollectionService:GetInstanceAddedSignal(BlockConfig.Tag):Connect(watchBlock)
CollectionService:GetInstanceRemovedSignal(BlockConfig.Tag):Connect(unwatchBlock)

for _, block in CollectionService:GetTagged(BlockConfig.Tag) do
	watchBlock(block)
end
