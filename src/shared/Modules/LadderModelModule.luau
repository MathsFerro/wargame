--!strict
-- Modelo da escada vertical: dois trilhos e os degraus entre eles. Tudo colide e para tiros, e os
-- tiros passam entre os degraus.

local ConstructionConfig = require(script.Parent.Parent.ConstructionConfig)
local ConstructionPartModule = require(script.Parent.ConstructionPartModule)

local WOOD = Color3.fromRGB(143, 101, 62)

local RUNGS = ConstructionConfig.Rungs

local LadderModelModule = {}

function LadderModelModule.build(size: Vector3, cframe: CFrame): BasePart
	local main = Instance.new("Part")
	local rail = Vector3.new(RUNGS.RailWidth, size.Y, size.Z)
	ConstructionPartModule.setup(main, rail, WOOD, Enum.Material.Wood)
	local center = (size.X - RUNGS.RailWidth) / 2 -- do trilho principal ao meio da escada
	main.CFrame = cframe * CFrame.new(-center, 0, 0)

	ConstructionPartModule.addSolid(main, rail, CFrame.new(center * 2, 0, 0))

	local rung = Vector3.new(size.X - RUNGS.RailWidth * 2, RUNGS.Height, RUNGS.Depth)
	local spacing = size.Y / RUNGS.Count
	for index = 1, RUNGS.Count do
		-- Contado do topo, para o último ficar rente a ele
		local y = index * spacing - (size.Y + RUNGS.Height) / 2
		ConstructionPartModule.addSolid(main, rung, CFrame.new(center, y, 0))
	end

	return main
end

return table.freeze(LadderModelModule)
