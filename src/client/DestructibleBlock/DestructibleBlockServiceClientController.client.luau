--!strict
-- Observa a vida dos blocos destrutíveis e reage a cada golpe, de qualquer jogador.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BlockReaction = require(script.Parent.BlockReaction)

type Watch = {
	connection: RBXScriptConnection,
	health: number,
	reaction: BlockReaction.BlockReaction?,
}

local watches: { [Instance]: Watch } = {}

local function onHealthChanged(block: BasePart, watch: Watch)
	local health = BlockHealthModule.getHealth(block)
	local wasHit = health < watch.health
	watch.health = health
	if not wasHit then
		return
	end

	local reaction = watch.reaction or BlockReaction.new(block)
	watch.reaction = reaction
	reaction:play()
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

CollectionService:GetInstanceAddedSignal(BlockConfig.Tag):Connect(watchBlock)
CollectionService:GetInstanceRemovedSignal(BlockConfig.Tag):Connect(unwatchBlock)

for _, block in CollectionService:GetTagged(BlockConfig.Tag) do
	watchBlock(block)
end
