--!strict
-- Cria um bloco de terra. É usado pela terra do mapa.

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
	-- São centenas de blocos: sem sombra, o jogo fica mais leve no celular
	block.CastShadow = false
	block:AddTag(BlockConfig.Tag)

	return block
end

return table.freeze(DirtBlockFactory)
