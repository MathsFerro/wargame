--!strict
-- Monta as peças provisórias de um item em 1ª pessoa e os braços que o seguram.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

-- source é o braço do personagem, de onde vem a cor de pele
export type Arm = { part: BasePart, source: BasePart }

local ViewModelBuilder = {}

local function createPart(name: string, size: Vector3, offset: CFrame, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = offset
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = parent

	return part
end

local function createArm(spec: ViewModelConfig.ArmSpec, source: BasePart, parent: Model): Arm
	local arm = ViewModelConfig.Arm
	local size = Vector3.new(arm.Thickness, arm.Thickness, arm.Length)
	-- Começa na mão e se estende na direção do cotovelo
	local offset = CFrame.lookAt(spec.Hand, spec.Elbow) * CFrame.new(0, 0, -arm.Length / 2)
	local part = createPart(spec.Limb, size, offset, parent)
	part.Color = source.Color

	return { part = part, source = source }
end

-- Só as peças do item, sem braços, para quem o desenha sem personagem
function ViewModelBuilder.buildParts(item: ViewModelConfig.Item): Model
	local model = Instance.new("Model")

	for _, spec in item.Parts do
		local part = createPart(spec.Name, spec.Size, spec.Offset, model)
		part.Color = spec.Color
		part.Material = spec.Material or part.Material
		if spec.Shape then
			part.Shape = spec.Shape
			-- Trocar o formato pode ajustar o tamanho
			part.Size = spec.Size
		end
	end

	return model
end

-- O pivô do modelo é a posição de repouso do item
function ViewModelBuilder.build(item: ViewModelConfig.Item, character: Model): (Model, { Arm })
	local model = ViewModelBuilder.buildParts(item)
	model.Name = "ViewModel"

	local arms: { Arm } = {}
	for _, spec in item.Arms do
		local source = character:FindFirstChild(spec.Limb)
		if source and source:IsA("BasePart") then
			table.insert(arms, createArm(spec, source, model))
		end
	end
	model.WorldPivot = CFrame.identity

	return model, arms
end

return table.freeze(ViewModelBuilder)
