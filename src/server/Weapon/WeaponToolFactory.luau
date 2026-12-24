--!strict
-- Monta a Tool provisória de uma arma com as peças do item dela no ViewModelConfig.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HeldPoseModule = require(ReplicatedStorage.Shared.Modules.HeldPoseModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

-- A peça com este nome é a que fica na mão
local GRIP_PART_NAME = "Grip"

local WeaponToolFactory = {}

local function findGripSpec(parts: { ViewModelConfig.PartSpec }): ViewModelConfig.PartSpec?
	for _, spec in parts do
		if spec.Name == GRIP_PART_NAME then
			return spec
		end
	end

	return nil
end

-- Fora dos raios e sem peso, para não interceptar tiros nem atrapalhar o movimento
local function createPart(spec: ViewModelConfig.PartSpec): Part
	local part = Instance.new("Part")
	part.Name = spec.Name
	part.Size = spec.Size
	part.Color = spec.Color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CastShadow = false

	return part
end

local function weldToHandle(part: Part, handle: Part, offset: CFrame)
	local weld = Instance.new("Weld")
	weld.Part0 = handle
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = part
end

function WeaponToolFactory.create(weaponId: string): Tool
	local item = ViewModelConfig.Items[weaponId]
	local gripSpec = if item then findGripSpec(item.Parts) else nil
	assert(item and gripSpec, `arma "{weaponId}" sem item ou peça "Grip" no ViewModelConfig`)

	local tool = Instance.new("Tool")
	tool.Name = weaponId
	-- Soltar a arma deixaria outro jogador ficar com duas
	tool.CanBeDropped = false
	-- Só o giro do cabo, para as outras peças ficarem alinhadas com o tronco
	tool.Grip = HeldPoseModule.toolGrip(weaponId, gripSpec.Offset.Rotation)

	local handle = createPart(gripSpec)
	handle.Name = "Handle"
	handle.Parent = tool

	for _, spec in item.Parts do
		if spec ~= gripSpec then
			local part = createPart(spec)
			weldToHandle(part, handle, gripSpec.Offset:ToObjectSpace(spec.Offset))
			part.Parent = tool
		end
	end

	return tool
end

return table.freeze(WeaponToolFactory)
