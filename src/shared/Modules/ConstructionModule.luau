--!strict
-- Geometria das construções na grade: para onde ficam viradas e que células ocupam.

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local BlockGridModule = require(script.Parent.BlockGridModule)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)

-- O índice é o que o client envia como direção
local FACINGS = table.freeze({
	-Vector3.zAxis,
	Vector3.xAxis,
	Vector3.zAxis,
	-Vector3.xAxis,
})

local ConstructionModule = {}

-- A entrada do catálogo de uma peça construída; nil para o que não é construção
function ConstructionModule.find(part: Instance): ConstructionConfig.Construction?
	local id = part:GetAttribute(ConstructionConfig.IdAttribute)

	return if id then ConstructionConfig.Catalog[id :: string] else nil
end

function ConstructionModule.isPassable(part: Instance): boolean
	local construction = ConstructionModule.find(part)

	return construction ~= nil and construction.IsPassable == true
end

function ConstructionModule.isFacing(value: number): boolean
	return FACINGS[value] ~= nil
end

-- A direção da grade mais próxima de para onde se olha
function ConstructionModule.toFacing(look: Vector3): number
	if math.abs(look.X) > math.abs(look.Z) then
		return if look.X > 0 then 2 else 4
	end

	return if look.Z > 0 then 3 else 1
end

-- A direção exata da grade, sem o erro de arredondamento de um CFrame
function ConstructionModule.getForward(facing: number): Vector3
	return FACINGS[facing]
end

local function getAxes(facing: number): (Vector3, Vector3)
	local forward = FACINGS[facing]

	return forward, forward:Cross(Vector3.yAxis)
end

-- Onde a peça se encaixa em outra igual já construída. nil se hit não for uma, ou se o giro
-- não permitir. facing é para onde o construtor olha
function ConstructionModule.findSnap(
	construction: ConstructionConfig.Construction,
	facing: number,
	hit: Instance
): (Vector3?, number)
	local stack = construction.Stack
	if not stack or hit:GetAttribute(ConstructionConfig.IdAttribute) ~= construction.Id then
		return nil, facing
	end

	local anchor = hit:GetAttribute(ConstructionConfig.AnchorAttribute) :: Vector3
	local hitFacing = hit:GetAttribute(ConstructionConfig.FacingAttribute) :: number
	if not stack.KeepsFacing and facing ~= hitFacing then
		return nil, facing
	end

	local forward = FACINGS[hitFacing]

	return anchor + Vector3.yAxis * construction.Footprint.Y + forward * stack.Advance, hitFacing
end

-- Quanto cada coluna da largura se afasta da âncora, da esquerda para a direita
function ConstructionModule.getSideOffsets(
	construction: ConstructionConfig.Construction,
	facing: number
): { Vector3 }
	local width = construction.Footprint.X
	local _, right = getAxes(facing)
	local first = -math.floor((width - 1) / 2)
	local offsets = {}
	for side = first, first + width - 1 do
		table.insert(offsets, right * side)
	end

	return offsets
end

-- A âncora do quadrado em que a célula está: a fileira mais próxima de quem constrói, no lado
-- em que a largura começa. A altura é a da própria célula
function ConstructionModule.getTileAnchor(cell: Vector3, facing: number): Vector3
	local tile = ConstructionConfig.TileCells
	local forward, right = getAxes(facing)
	local growth = forward + right -- para que lado a peça cresce em cada eixo
	local function align(value: number, direction: number): number
		local first = math.floor(value / tile) * tile

		return if direction < 0 then first + tile - 1 else first
	end

	return Vector3.new(align(cell.X, growth.X), cell.Y, align(cell.Z, growth.Z))
end

-- anchor fica na fileira de baixo, a mais próxima de quem constrói, no meio da largura (ou logo
-- à esquerda dele, se a largura for par)
function ConstructionModule.getCells(
	construction: ConstructionConfig.Construction,
	anchor: Vector3,
	facing: number
): { Vector3 }
	local footprint = construction.Footprint
	local forward = FACINGS[facing]
	local cells = {}
	for _, side in ConstructionModule.getSideOffsets(construction, facing) do
		for height = 0, footprint.Y - 1 do
			for depth = 0, footprint.Z - 1 do
				table.insert(cells, anchor + side + Vector3.yAxis * height + forward * depth)
			end
		end
	end

	return cells
end

-- Centro da peça, virado para a direção de construção
function ConstructionModule.getCFrame(
	construction: ConstructionConfig.Construction,
	anchor: Vector3,
	facing: number
): CFrame
	local cells = ConstructionModule.getCells(construction, anchor, facing)
	local first = BlockGridModule.toPosition(cells[1])
	local last = BlockGridModule.toPosition(cells[#cells])
	local center = (first + last) / 2
	if construction.IsOnGridLine then
		center -= FACINGS[facing] * (BlockConfig.BlockSize / 2)
	end

	return CFrame.lookAt(center, center + FACINGS[facing])
end

return table.freeze(ConstructionModule)
