--!strict
-- Cria um bloco de terra. O monte e os blocos colocados pelos jogadores são iguais.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)

local DirtBlockFactory = {}

function DirtBlockFactory.create(position: Vector3): Part
	local block = Instance.new("Part")
	block.Name = "DirtBlock"
	block.Anchored = true
	block.Size = Vector3.one * BlockConfig.BlockSize
	block.Position = position
	block.Color = BlockConfig.Mound.Color
	block.Material = BlockConfig.Mound.Material
	block:AddTag(BlockConfig.Tag)

	return block
end

return table.freeze(DirtBlockFactory)
