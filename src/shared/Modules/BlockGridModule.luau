--!strict
-- Grade dos blocos, alinhada ao chão em Y = 0. A célula (0, 0, 0) vai da origem até
-- uma aresta de bloco em cada eixo.

local BlockConfig = require(script.Parent.Parent.BlockConfig)

local SIZE = BlockConfig.BlockSize

local BlockGridModule = {}

-- Centro da célula no mundo
function BlockGridModule.toPosition(cell: Vector3): Vector3
	return (cell + Vector3.one / 2) * SIZE
end

function BlockGridModule.toCell(position: Vector3): Vector3
	return Vector3.new(
		math.floor(position.X / SIZE),
		math.floor(position.Y / SIZE),
		math.floor(position.Z / SIZE)
	)
end

-- A célula atingida por um raio, meio bloco para dentro da face: serve para um bloco e para uma
-- faixa do monte, que ocupa várias
function BlockGridModule.toStruckCell(point: Vector3, normal: Vector3): Vector3
	return BlockGridModule.toCell(point - normal * (SIZE / 2))
end

function BlockGridModule.isCell(value: Vector3): boolean
	return value.X % 1 == 0 and value.Y % 1 == 0 and value.Z % 1 == 0
end

return table.freeze(BlockGridModule)
