--!strict
-- Modelos das construções, em Parts. A peça principal é a que colide e leva dano; os detalhes são
-- filhos dela, sem colisão nem raios, e somem junto. O server cria a construção e o client usa o
-- mesmo desenho no fantasma.

local BlockConfig = require(script.Parent.Parent.BlockConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)

local CELL = BlockConfig.BlockSize

local RUSTY_METAL = Color3.fromRGB(176, 164, 156)
local WOOD = Color3.fromRGB(143, 101, 62)
local DARK_WOOD = Color3.fromRGB(105, 72, 44)

local SHEET_THICKNESS = 0.3
-- Quanto o metal e a travessa ficam para dentro da madeira: faces no mesmo plano piscam
local INSET = 0.15
local RIB_INSET = INSET * 2 -- para dentro também da chapa, pelo mesmo motivo
local RIB_WIDTH = 0.5
local RIB_DEPTH = 0.6
local RIB_COUNT = 5
local POST = Vector3.new(0.5, 0, 0.9) -- a altura é a da parede
local BEAM = Vector3.new(0, 0.45, 0.35) -- a largura é a da parede

local PLANK_THICKNESS = 0.4
local SIDE_BEAM = Vector3.new(0.45, 0.6, 0) -- o comprimento é o da rampa
local CLEAT = Vector3.new(0, 0.2, 0.45)
local CLEAT_COUNT = 6

local ConstructionModelModule = {}

local function setup(part: BasePart, size: Vector3, color: Color3, material: Enum.Material)
	part.Size = size
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanTouch = false
end

-- offset é relativo ao centro da peça principal
local function addDetail(
	main: BasePart,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material
)
	local detail = Instance.new("Part")
	setup(detail, size, color, material)
	detail.Name = "Detail"
	detail.CFrame = main.CFrame * offset
	detail.CanCollide = false
	detail.CanQuery = false
	detail.CastShadow = false
	detail.Parent = main
end

-- Chapa ondulada entre dois postes de madeira, com uma travessa do lado de quem construiu
local function buildWall(footprint: Vector3, cframe: CFrame): BasePart
	local width, height = footprint.X * CELL, footprint.Y * CELL
	local main = Instance.new("Part")
	local sheet = Vector3.new(width - INSET * 2, height - INSET * 2, SHEET_THICKNESS)
	setup(main, sheet, RUSTY_METAL, Enum.Material.CorrodedMetal)
	main.CFrame = cframe

	local rib = Vector3.new(RIB_WIDTH, height - RIB_INSET * 2, RIB_DEPTH)
	local span = width - POST.X * 2
	for index = 1, RIB_COUNT do
		local x = ((index - 0.5) / RIB_COUNT - 0.5) * span
		addDetail(main, rib, CFrame.new(x, 0, 0), RUSTY_METAL, Enum.Material.CorrodedMetal)
	end

	local post = Vector3.new(POST.X, height, POST.Z)
	for _, side in { -1, 1 } do
		local x = side * (width - POST.X) / 2
		addDetail(main, post, CFrame.new(x, 0, 0), WOOD, Enum.Material.Wood)
	end

	-- O +Z da construção é o lado de quem a ergueu
	local beam = Vector3.new(width - INSET * 2, BEAM.Y, BEAM.Z)
	local behind = (RIB_DEPTH + BEAM.Z) / 2
	addDetail(main, beam, CFrame.new(0, -height / 8, behind), DARK_WOOD, Enum.Material.Wood)

	return main
end

-- Tábua inclinada, vazada por baixo, com vigas nas bordas e ripas para os pés
local function buildRamp(footprint: Vector3, cframe: CFrame): BasePart
	local size = footprint * CELL
	local length = math.sqrt(size.Y ^ 2 + size.Z ^ 2)
	local main = Instance.new("Part")
	local plank = Vector3.new(size.X - INSET * 2, PLANK_THICKNESS, length)
	setup(main, plank, WOOD, Enum.Material.WoodPlanks)
	-- Sobe na direção de construção, com a face de cima na diagonal do volume
	main.CFrame = cframe
		* CFrame.Angles(math.atan2(size.Y, size.Z), 0, 0)
		* CFrame.new(0, -PLANK_THICKNESS / 2, 0)

	local beam = Vector3.new(SIDE_BEAM.X, SIDE_BEAM.Y, length - INSET * 2)
	for _, side in { -1, 1 } do
		local x = side * (size.X - SIDE_BEAM.X) / 2
		addDetail(main, beam, CFrame.new(x, 0, 0), DARK_WOOD, Enum.Material.Wood)
	end

	local cleat = Vector3.new(size.X - SIDE_BEAM.X * 2, CLEAT.Y, CLEAT.Z)
	for index = 1, CLEAT_COUNT do
		local along = (index / (CLEAT_COUNT + 1) - 0.5) * length
		local offset = CFrame.new(0, PLANK_THICKNESS / 2, along)
		addDetail(main, cleat, offset, DARK_WOOD, Enum.Material.Wood)
	end

	return main
end

local BUILDERS: { [string]: (Vector3, CFrame) -> BasePart } = {
	Wall = buildWall,
	Ramp = buildRamp,
}

-- nil para o bloco de terra, que tem fábrica própria
function ConstructionModelModule.build(
	construction: ConstructionConfig.Construction,
	cframe: CFrame
): BasePart?
	local build = BUILDERS[construction.Id]
	if not build then
		return nil
	end

	local main = build(construction.Footprint, cframe)
	main.Name = construction.Id

	return main
end

return table.freeze(ConstructionModelModule)
