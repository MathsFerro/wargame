--!strict
-- Desenho transparente de uma construção, para o fantasma e para a obra: não colide, não dispara
-- toques e não para raios.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModelModule = require(ReplicatedStorage.Shared.Modules.ConstructionModelModule)

export type TransparentModel = {
	main: BasePart,
	pieces: { BasePart }, -- só as que aparecem
	offset: CFrame, -- o giro próprio de cada modelo em relação ao volume
}

local TransparentModel = {}

local function makeInert(part: BasePart)
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
end

function TransparentModel.create(
	construction: ConstructionConfig.Construction,
	name: string
): TransparentModel
	local main = ConstructionModelModule.build(construction, CFrame.identity)
	main.Name = name

	local pieces: { BasePart } = {}
	local function add(part: BasePart)
		makeInert(part)
		-- O volume invisível do arame continua invisível: só os anéis aparecem
		if part.Transparency < 1 then
			table.insert(pieces, part)
		end
	end

	add(main)
	for _, descendant in main:GetDescendants() do
		if descendant:IsA("BasePart") then
			add(descendant)
		end
	end

	return { main = main, pieces = pieces, offset = main.CFrame }
end

return table.freeze(TransparentModel)
