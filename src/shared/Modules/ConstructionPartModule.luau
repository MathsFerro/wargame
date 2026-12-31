--!strict
-- Como montar as peças de uma construção: a principal colide e leva dano, e os detalhes são filhos
-- dela, sem colisão nem raios, e somem junto.

local ConstructionPartModule = {}

function ConstructionPartModule.setup(
	part: BasePart,
	size: Vector3,
	color: Color3,
	material: Enum.Material
)
	part.Size = size
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanTouch = false
end

-- offset é relativo ao centro da peça principal
function ConstructionPartModule.addPiece(
	main: BasePart,
	detail: BasePart,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material
)
	ConstructionPartModule.setup(detail, size, color, material)
	detail.Name = "Detail"
	detail.CFrame = main.CFrame * offset
	detail.CanCollide = false
	detail.CanQuery = false
	detail.CastShadow = false
	detail.Parent = main
end

function ConstructionPartModule.addDetail(
	main: BasePart,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material
): Part
	local detail = Instance.new("Part")
	ConstructionPartModule.addPiece(main, detail, size, offset, color, material)

	return detail
end

-- Continuação da peça principal, com o mesmo material: também colide e para tiros. Sem tag, porque
-- quem a atinge atinge a principal (ConstructionModule.findRoot)
function ConstructionPartModule.addSolid(main: BasePart, size: Vector3, offset: CFrame)
	local solid = Instance.new("Part")
	ConstructionPartModule.setup(solid, size, main.Color, main.Material)
	solid.Name = "Solid"
	solid.CFrame = main.CFrame * offset
	solid.Parent = main
end

return table.freeze(ConstructionPartModule)
