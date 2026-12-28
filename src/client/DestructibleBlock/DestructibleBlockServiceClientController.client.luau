--!strict
-- Observa os blocos destrutíveis: reage a cada dano e faz o pop de cada quebra, de qualquer jogador.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockBreakSound = require(script.Parent.BlockBreakSound)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockDamageTracker = require(script.Parent.BlockDamageTracker)
local BlockPop = require(script.Parent.BlockPop)
local DestructibleBlockServiceClient = require(script.Parent.DestructibleBlockServiceClient)

DestructibleBlockServiceClient.onBlocksBroken(function(brokenBlocks)
	for index, brokenBlock in brokenBlocks do
		BlockPop.play(brokenBlock, index)
		if brokenBlock.isDug then
			BlockBreakSound.play(brokenBlock.cframe.Position)
		end
	end
end)

CollectionService:GetInstanceAddedSignal(BlockConfig.Tag):Connect(BlockDamageTracker.watch)
CollectionService:GetInstanceRemovedSignal(BlockConfig.Tag):Connect(BlockDamageTracker.unwatch)

for _, block in CollectionService:GetTagged(BlockConfig.Tag) do
	BlockDamageTracker.watch(block)
end
