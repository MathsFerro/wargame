--!strict
-- Modelos das construções, em Parts. A peça principal é a que colide e leva dano; os detalhes são
-- filhos dela, sem colisão nem raios, e somem junto. O server cria a construção e o client usa o
-- mesmo desenho no fantasma.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BarbedWireConfig = require(script.Parent.Parent.BarbedWireConfig)
local BlockConfig = require(script.Parent.Parent.BlockConfig)
local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)

local CELL = BlockConfig.BlockSize

local RUSTY_METAL = Color3.fromRGB(176, 164, 156)
local WOOD = Color3.fromRGB(143, 101, 62)
local DARK_WOOD = Color3.fromRGB(105, 72, 44)

local SHEET_THICKNESS = ConstructionConfig.Catalog.Wall.Thickness :: number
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

local BURLAP = Color3.fromRGB(197, 165, 116)
local BURLAP_DARK = Color3.fromRGB(180, 148, 101) -- alternado, para separar um saco do outro
local BURLAP_SHADOW = Color3.fromRGB(122, 99, 66)
-- O miolo, que colide e leva o tiro, fica quase invisível. Com 1 de transparência, o tiro não
-- mostraria o impacto
local SANDBAG_CORE_TRANSPARENCY = 0.99
local SANDBAG_DEPTH = ConstructionConfig.Catalog.Sandbags.Thickness :: number
local SANDBAG_CORE_DEPTH = 1
-- Enchimento escuro atrás dos sacos, menor que eles: fecha as frestas sem passar das bordas
local SANDBAG_FILL_MARGIN = Vector2.new(1, 0.7) -- quanto é menor, na largura e na altura
local SANDBAG_FILL_DEPTH = 0.7
local SACK_PUFF = Vector2.new(1.06, 1.3) -- sobra sobre a largura e a altura, para se apertarem
local SACK_TILT = math.rad(5) -- alternado, para a pilha não parecer alinhada à régua
local SACK_SHIFT = 0.06 -- alternado para a frente e para trás, pelo mesmo motivo
-- Largura de cada saco em studs, de baixo para cima, com as emendas desencontradas
local SACK_ROWS = { { 2, 2, 2 }, { 1, 2, 2, 1 }, { 2, 2, 2 }, { 1, 2, 2, 1 } }

local WIRE_METAL = Color3.fromRGB(118, 122, 128)
local WIRE_THICKNESS = 0.1
local RING_SIDES = 10
local RING_TILT = math.rad(14) -- alternado, para os anéis parecerem um rolo
local RING_POSITIONS = { -2.4, -1.5, -0.6, 0.6, 1.5, 2.4 } -- ao longo do rolo, entre as estacas
local BARB_SIZE = Vector3.new(0.07, 0.07, 0.38) -- espinho que atravessa o fio
local RING_BARBS = 2 -- por anel; poucas, para pesar pouco no celular
local STRAND_BARBS = { -1.4, 1.4 } -- posição ao longo de cada fio, fora das estacas
local STAKE_WOOD = Color3.fromRGB(150, 104, 66)
local STAKE_DIAMETER = 0.35
local STAKE_HEIGHT = 2.3 -- passa um pouco do rolo
local STRAND_HEIGHTS = { -0.35, 0.85 } -- dos fios presos nas estacas, a partir do centro do rolo

local ConstructionModelModule = {}

local function setup(part: BasePart, size: Vector3, color: Color3, material: Enum.Material)
	part.Size = size
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanTouch = false
end

-- offset é relativo ao centro da peça principal
local function addPiece(
	main: BasePart,
	detail: BasePart,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material
)
	setup(detail, size, color, material)
	detail.Name = "Detail"
	detail.CFrame = main.CFrame * offset
	detail.CanCollide = false
	detail.CanQuery = false
	detail.CastShadow = false
	detail.Parent = main
end

local function addDetail(
	main: BasePart,
	size: Vector3,
	offset: CFrame,
	color: Color3,
	material: Enum.Material
): Part
	local detail = Instance.new("Part")
	addPiece(main, detail, size, offset, color, material)

	return detail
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

-- Malha importada no Studio a partir de assets/models/Sandbag.obj
local function findSackTemplate(): MeshPart?
	local models = ReplicatedStorage:FindFirstChild("Models")
	local template = models and models:FindFirstChild("Sandbag")

	-- O importador costuma embrulhar a malha em um Model
	if template and template:IsA("Model") then
		template = template:FindFirstChildWhichIsA("MeshPart")
	end

	return if template and template:IsA("MeshPart") then template else nil
end

-- Sem a malha no lugar, o saco é um elipsoide: a barricada continua utilizável
local function createSack(template: MeshPart?): BasePart
	if template then
		return template:Clone()
	end

	local sack = Instance.new("Part")
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = sack

	return sack
end

-- Sacos de areia empilhados e desencontrados
local function buildSandbags(footprint: Vector3, cframe: CFrame): BasePart
	local width, height = footprint.X * CELL, footprint.Y * CELL
	local main = Instance.new("Part")
	-- Pontas recuadas, como na parede: senão o miolo toca a linha da barricada em T
	local core = Vector3.new(width - INSET * 2, height, SANDBAG_CORE_DEPTH)
	setup(main, core, BURLAP, Enum.Material.Sand)
	main.Transparency = SANDBAG_CORE_TRANSPARENCY
	main.CFrame = cframe

	local fillSize = Vector3.new(
		width - SANDBAG_FILL_MARGIN.X,
		height - SANDBAG_FILL_MARGIN.Y,
		SANDBAG_FILL_DEPTH
	)
	local fill = addDetail(main, fillSize, CFrame.identity, BURLAP_SHADOW, Enum.Material.Fabric)
	fill.CastShadow = true -- o miolo transparente não faz sombra

	local template = findSackTemplate()
	local rowHeight = height / #SACK_ROWS
	for row, sackWidths in SACK_ROWS do
		local y = (row - 0.5) * rowHeight - height / 2
		local left = -width / 2
		for index, sackWidth in sackWidths do
			local side = if (row + index) % 2 == 1 then 1 else -1
			local size =
				Vector3.new(sackWidth * SACK_PUFF.X, rowHeight * SACK_PUFF.Y, SANDBAG_DEPTH)
			local offset = CFrame.new(left + sackWidth / 2, y, side * SACK_SHIFT)
				* CFrame.Angles(0, side * SACK_TILT, 0)
			local color = if side > 0 then BURLAP_DARK else BURLAP
			addPiece(main, createSack(template), size, offset, color, Enum.Material.Fabric)
			left += sackWidth
		end
	end

	return main
end

-- O eixo do cilindro do Roblox é o X da peça, e axis aponta esse eixo no -Z dela
local function addRod(
	main: BasePart,
	length: number,
	diameter: number,
	axis: CFrame,
	color: Color3,
	material: Enum.Material
)
	local size = Vector3.new(length, diameter, diameter)
	local rod = addDetail(main, size, axis * CFrame.Angles(0, math.pi / 2, 0), color, material)
	rod.Shape = Enum.PartType.Cylinder
end

local function addWire(main: BasePart, from: Vector3, to: Vector3, ring: CFrame)
	-- A sobra fecha a fresta na emenda de dois lados
	local length = (to - from).Magnitude + WIRE_THICKNESS / 2
	local axis = ring * CFrame.lookAt((from + to) / 2, to)
	addRod(main, length, WIRE_THICKNESS, axis, WIRE_METAL, Enum.Material.Metal)
end

local function addBarb(main: BasePart, position: Vector3, direction: Vector3, frame: CFrame)
	local axis = frame * CFrame.lookAt(position, position + direction)
	addDetail(main, BARB_SIZE, axis, WIRE_METAL, Enum.Material.Metal)
end

-- Anel de arame no plano da largura do rolo, oval se a espessura for maior que a altura
local function addRing(main: BasePart, center: CFrame, radii: Vector2, turn: number)
	local function getCorner(index: number): Vector3
		local angle = index / RING_SIDES * 2 * math.pi

		return Vector3.new(0, math.sin(angle) * radii.Y, math.cos(angle) * radii.X)
	end

	for side = 1, RING_SIDES do
		addWire(main, getCorner(side - 1), getCorner(side), center)
	end

	-- turn gira as farpas de um anel para o outro, para não ficarem alinhadas
	for index = 0, RING_BARBS - 1 do
		local corner = getCorner(turn + index * RING_SIDES // RING_BARBS)
		-- Inclinado entre a ponta para fora do anel e o lado, para aparecer de frente e de perfil
		addBarb(main, corner, corner.Unit + Vector3.xAxis, center)
	end
end

-- O rolo preso em estacas, da largura do volume
local function addCoil(main: BasePart, volume: Vector3)
	local length, radius = volume.X, volume.Y / 2
	local radii = Vector2.new(volume.Z / 2, radius) -- espessura e altura
	for index, x in RING_POSITIONS do
		local tilt = if index % 2 == 0 then RING_TILT else -RING_TILT
		addRing(main, CFrame.new(x, 0, 0) * CFrame.Angles(0, tilt, 0), radii, index)
	end

	-- Estacas nas duas pontas e no meio, fincadas no chão
	local stakeEnd = (length - STAKE_DIAMETER) / 2
	local upright = CFrame.Angles(math.pi / 2, 0, 0)
	for _, x in { -stakeEnd, 0, stakeEnd } do
		local center = CFrame.new(x, STAKE_HEIGHT / 2 - radius, 0)
		addRod(main, STAKE_HEIGHT, STAKE_DIAMETER, center * upright, STAKE_WOOD, Enum.Material.Wood)
	end

	for _, height in STRAND_HEIGHTS do
		local from = Vector3.new(-stakeEnd, height, 0)
		addWire(main, from, Vector3.new(stakeEnd, height, 0), CFrame.identity)
		for index, x in STRAND_BARBS do
			local lean = if index % 2 == 0 then 1 else -1
			addBarb(main, Vector3.new(x, height, 0), Vector3.new(lean, 1, 1), CFrame.identity)
		end
	end
end

-- Concertina presa em estacas de madeira: a peça principal é o volume invisível que a pá acerta,
-- e o resto é o desenho
local function buildBarbedWire(footprint: Vector3, cframe: CFrame): BasePart
	local volume = BarbedWireConfig.Size
	local main = Instance.new("Part")
	setup(main, volume, WIRE_METAL, Enum.Material.Metal)
	main.Transparency = 1
	main.CanCollide = false
	main.CastShadow = false
	-- cframe é o centro das células: o rolo desce até o chão delas
	main.CFrame = cframe * CFrame.new(0, (volume.Y - footprint.Y * CELL) / 2, 0)

	addCoil(main, volume)

	return main
end

local BUILDERS: { [string]: (Vector3, CFrame) -> BasePart } = {
	Wall = buildWall,
	Ramp = buildRamp,
	Sandbags = buildSandbags,
	BarbedWire = buildBarbedWire,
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
