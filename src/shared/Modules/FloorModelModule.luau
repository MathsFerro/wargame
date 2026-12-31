--!strict
-- Modelo do chão de madeira: a tábua lisa em que se anda, com vigas nas bordas e ripas por baixo.

local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionPartModule = require(script.Parent.ConstructionPartModule)

local WOOD = Color3.fromRGB(143, 101, 62)
local DARK_WOOD = Color3.fromRGB(105, 72, 44)

local PLANK = ConstructionConfig.FloorPlank
local BEAM_WIDTH = 0.45
local CLEAT_WIDTH = 0.45
local CLEAT_COUNT = 3
-- Recuos diferentes em cada tipo de viga: faces no mesmo plano piscam
local SIDE_INSET = 0.05
local END_INSET = 0.1
local END_LIFT = 0.03
local CLEAT_LIFT = 0.06

local FloorModelModule = {}

function FloorModelModule.build(size: Vector3, cframe: CFrame): BasePart
	local main = Instance.new("Part")
	-- Na largura inteira do volume, para dois chãos seguidos não deixarem fresta
	local plank = Vector3.new(size.X, PLANK.Thickness, size.Z)
	ConstructionPartModule.setup(main, plank, WOOD, Enum.Material.WoodPlanks)
	local plankHeight = (size.Y - PLANK.Thickness) / 2 - PLANK.Inset
	main.CFrame = cframe * CFrame.new(0, plankHeight, 0)

	-- Do pé do volume, mais o recuo, até o miolo da tábua
	local function addBeam(width: number, depth: number, x: number, z: number, lift: number)
		local height = plankHeight + size.Y / 2 - lift
		local center = CFrame.new(x, -height / 2, z)
		ConstructionPartModule.addDetail(
			main,
			Vector3.new(width, height, depth),
			center,
			DARK_WOOD,
			Enum.Material.Wood
		)
	end

	local innerWidth = size.X - (SIDE_INSET + BEAM_WIDTH) * 2
	for _, side in { -1, 1 } do
		local x = side * ((size.X - BEAM_WIDTH) / 2 - SIDE_INSET)
		addBeam(BEAM_WIDTH, size.Z - SIDE_INSET * 2, x, 0, 0)
		local z = side * ((size.Z - BEAM_WIDTH) / 2 - END_INSET)
		addBeam(innerWidth, BEAM_WIDTH, 0, z, END_LIFT)
	end
	for index = 1, CLEAT_COUNT do
		local z = (index / (CLEAT_COUNT + 1) - 0.5) * size.Z
		addBeam(innerWidth, CLEAT_WIDTH, 0, z, CLEAT_LIFT)
	end

	return main
end

return table.freeze(FloorModelModule)
