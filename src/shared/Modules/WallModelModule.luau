--!strict
-- Modelos das paredes de metal, inteira, com janela e com porta: chapa ondulada entre dois postes de madeira,
-- com uma travessa do lado de quem construiu.

local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionPartModule = require(script.Parent.ConstructionPartModule)

local addDetail = ConstructionPartModule.addDetail

local RUSTY_METAL = Color3.fromRGB(176, 164, 156)
local WOOD = Color3.fromRGB(143, 101, 62)
local DARK_WOOD = Color3.fromRGB(105, 72, 44)

-- Os postes e a travessa passam da chapa, dentro do volume da parede. O metal e a travessa ficam para
-- dentro da madeira: faces no mesmo plano piscam
local SHEET = ConstructionConfig.Sheet
local RIB_INSET = SHEET.Inset * 2 -- para dentro também da chapa, pelo mesmo motivo
local RIB_WIDTH = 0.5
local RIB_DEPTH = 0.6
local RIB_COUNT = 5
local POST = Vector3.new(0.5, 0, 0.9) -- a altura é a da parede
local BEAM = Vector3.new(0, 0.45, 0.35) -- a largura é a da parede

local WINDOW = ConstructionConfig.Window
local DOOR = ConstructionConfig.Door
local FRAME_WIDTH = 0.25
local FRAME_GAP = 0.03 -- do vão até a moldura: rente a ele, piscaria com a borda da chapa
-- As de pé ficam para dentro das deitadas, que passam um pouco delas
local FRAME_DEPTH = 0.7
local FRAME_SIDE_DEPTH = 0.65
local FRAME_OVERHANG = 0.05

local WallModelModule = {}

-- position é relativa ao centro do volume da parede
type Add = (size: Vector3, position: Vector3, color: Color3, material: Enum.Material) -> ()

local function getRibPosition(index: number, width: number): number
	return ((index - 0.5) / RIB_COUNT - 0.5) * (width - POST.X * 2)
end

local function addPosts(add: Add, size: Vector3)
	local width, height = size.X, size.Y
	local post = Vector3.new(POST.X, height, POST.Z)
	for _, side in { -1, 1 } do
		add(post, Vector3.new(side * (width - POST.X) / 2, 0, 0), WOOD, Enum.Material.Wood)
	end
end

-- Um trecho da travessa, de left a right na largura da parede
local function addBeam(add: Add, height: number, left: number, right: number)
	local beam = Vector3.new(right - left, BEAM.Y, BEAM.Z)
	-- O +Z da construção é o lado de quem a ergueu
	local behind = (RIB_DEPTH + BEAM.Z) / 2
	local position = Vector3.new((left + right) / 2, -height / 8, behind)
	add(beam, position, DARK_WOOD, Enum.Material.Wood)
end

local function addWood(add: Add, size: Vector3)
	addPosts(add, size)
	local reach = size.X / 2 - SHEET.Inset
	addBeam(add, size.Y, -reach, reach)
end

function WallModelModule.buildWall(size: Vector3, cframe: CFrame): BasePart
	local width, height = size.X, size.Y
	local main = Instance.new("Part")
	local sheet = Vector3.new(width - SHEET.Inset * 2, height - SHEET.Inset * 2, SHEET.Thickness)
	ConstructionPartModule.setup(main, sheet, RUSTY_METAL, Enum.Material.CorrodedMetal)
	main.CFrame = cframe

	local function add(
		detailSize: Vector3,
		position: Vector3,
		color: Color3,
		material: Enum.Material
	)
		addDetail(main, detailSize, CFrame.new(position), color, material)
	end

	local rib = Vector3.new(RIB_WIDTH, height - RIB_INSET * 2, RIB_DEPTH)
	for index = 1, RIB_COUNT do
		local position = Vector3.new(getRibPosition(index, width), 0, 0)
		add(rib, position, RUSTY_METAL, Enum.Material.CorrodedMetal)
	end
	addWood(add, size)

	return main
end

-- Em volta do vão, sem entrar nele. bottom e top são os limites do vão
local function addFrame(add: Add, bottom: number, top: number)
	local halfWidth = WINDOW.Width / 2 + FRAME_GAP
	local lying =
		Vector3.new((halfWidth + FRAME_WIDTH + FRAME_OVERHANG) * 2, FRAME_WIDTH, FRAME_DEPTH)
	local reach = FRAME_GAP + FRAME_WIDTH / 2
	add(lying, Vector3.new(0, bottom - reach, 0), DARK_WOOD, Enum.Material.Wood)
	add(lying, Vector3.new(0, top + reach, 0), DARK_WOOD, Enum.Material.Wood)

	local standing = Vector3.new(FRAME_WIDTH, top - bottom + reach * 2, FRAME_SIDE_DEPTH)
	for _, side in { -1, 1 } do
		local position = Vector3.new(side * (halfWidth + FRAME_WIDTH / 2), (bottom + top) / 2, 0)
		add(standing, position, DARK_WOOD, Enum.Material.Wood)
	end
end

-- As ondas na largura da janela param embaixo da moldura
local function addWindowRibs(add: Add, size: Vector3, bottom: number)
	local lowest = RIB_INSET - size.Y / 2
	local frameReach = WINDOW.Width / 2 + FRAME_GAP + FRAME_WIDTH
	for index = 1, RIB_COUNT do
		local x = getRibPosition(index, size.X)
		local isUnderWindow = math.abs(x) - RIB_WIDTH / 2 < frameReach
		local highest = if isUnderWindow then bottom - FRAME_GAP - FRAME_WIDTH / 2 else -lowest
		local rib = Vector3.new(RIB_WIDTH, highest - lowest, RIB_DEPTH)
		local position = Vector3.new(x, (lowest + highest) / 2, 0)
		add(rib, position, RUSTY_METAL, Enum.Material.CorrodedMetal)
	end
end

-- A chapa são quatro peças em volta do vão. A principal é a de baixo, a maior
function WallModelModule.buildWindowWall(size: Vector3, cframe: CFrame): BasePart
	local width = size.X - SHEET.Inset * 2
	local highest = size.Y / 2 - SHEET.Inset
	local bottom = WINDOW.Bottom - size.Y / 2
	local top = bottom + WINDOW.Height

	local main = Instance.new("Part")
	local below = Vector3.new(width, bottom + highest, SHEET.Thickness)
	ConstructionPartModule.setup(main, below, RUSTY_METAL, Enum.Material.CorrodedMetal)
	local mainOffset = Vector3.new(0, (bottom - highest) / 2, 0)
	main.CFrame = cframe * CFrame.new(mainOffset)

	local above = Vector3.new(width, highest - top, SHEET.Thickness)
	local aboveCenter = Vector3.new(0, (highest + top) / 2, 0)
	ConstructionPartModule.addSolid(main, above, CFrame.new(aboveCenter - mainOffset))

	local beside = Vector3.new((width - WINDOW.Width) / 2, WINDOW.Height, SHEET.Thickness)
	for _, side in { -1, 1 } do
		local center = Vector3.new(side * (WINDOW.Width + beside.X) / 2, (bottom + top) / 2, 0)
		ConstructionPartModule.addSolid(main, beside, CFrame.new(center - mainOffset))
	end

	local function add(
		detailSize: Vector3,
		position: Vector3,
		color: Color3,
		material: Enum.Material
	)
		addDetail(main, detailSize, CFrame.new(position - mainOffset), color, material)
	end
	addWindowRibs(add, size, bottom)
	addFrame(add, bottom, top)
	addWood(add, size)

	return main
end

-- As duas de pé até o chão e a de cima, sem soleira. top é o alto do vão
local function addDoorFrame(add: Add, size: Vector3, top: number)
	local halfWidth = DOOR.Width / 2 + FRAME_GAP
	local reach = FRAME_GAP + FRAME_WIDTH / 2
	local lying =
		Vector3.new((halfWidth + FRAME_WIDTH + FRAME_OVERHANG) * 2, FRAME_WIDTH, FRAME_DEPTH)
	add(lying, Vector3.new(0, top + reach, 0), DARK_WOOD, Enum.Material.Wood)

	local lowest = SHEET.Inset - size.Y / 2
	local standing = Vector3.new(FRAME_WIDTH, top + reach - lowest, FRAME_SIDE_DEPTH)
	for _, side in { -1, 1 } do
		local x = side * (halfWidth + FRAME_WIDTH / 2)
		add(standing, Vector3.new(x, (lowest + top + reach) / 2, 0), DARK_WOOD, Enum.Material.Wood)
	end
end

-- Só as ondas das laterais: as do meio atravessariam o vão
local function addDoorRibs(add: Add, size: Vector3)
	local rib = Vector3.new(RIB_WIDTH, size.Y - RIB_INSET * 2, RIB_DEPTH)
	for index = 1, RIB_COUNT do
		local x = getRibPosition(index, size.X)
		if math.abs(x) - RIB_WIDTH / 2 >= DOOR.Width / 2 then
			add(rib, Vector3.new(x, 0, 0), RUSTY_METAL, Enum.Material.CorrodedMetal)
		end
	end
end

-- A chapa são três peças em volta do vão, aberto até o pé. A principal é uma das laterais
function WallModelModule.buildDoorWall(size: Vector3, cframe: CFrame): BasePart
	local reach = size.X / 2 - SHEET.Inset
	local highest = size.Y / 2 - SHEET.Inset
	local top = DOOR.Height - size.Y / 2

	local main = Instance.new("Part")
	local beside = Vector3.new(reach - DOOR.Width / 2, highest * 2, SHEET.Thickness)
	ConstructionPartModule.setup(main, beside, RUSTY_METAL, Enum.Material.CorrodedMetal)
	local mainOffset = Vector3.new(-(reach + DOOR.Width / 2) / 2, 0, 0)
	main.CFrame = cframe * CFrame.new(mainOffset)

	ConstructionPartModule.addSolid(main, beside, CFrame.new(-mainOffset * 2))
	local above = Vector3.new(DOOR.Width, highest - top, SHEET.Thickness)
	local aboveCenter = Vector3.new(0, (highest + top) / 2, 0)
	ConstructionPartModule.addSolid(main, above, CFrame.new(aboveCenter - mainOffset))

	local function add(
		detailSize: Vector3,
		position: Vector3,
		color: Color3,
		material: Enum.Material
	)
		addDetail(main, detailSize, CFrame.new(position - mainOffset), color, material)
	end
	addDoorRibs(add, size)
	addDoorFrame(add, size, top)
	addPosts(add, size)
	-- A travessa para na moldura, para não atravessar o vão
	local inner = DOOR.Width / 2 + FRAME_GAP + FRAME_OVERHANG
	addBeam(add, size.Y, -reach, -inner)
	addBeam(add, size.Y, inner, reach)

	return main
end

return table.freeze(WallModelModule)
