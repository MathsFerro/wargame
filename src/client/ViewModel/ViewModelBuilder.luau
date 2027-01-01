--!strict
-- Monta as peças provisórias de um item em 1ª pessoa e os braços que o seguram, com a manga do
-- uniforme e a faixa do time.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UniformConfig = require(ReplicatedStorage.Shared.UniformConfig)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)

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

-- Um trecho em volta do braço, com o centro a "distance" studs da ponta da mão
local function createCuff(arm: BasePart, distance: number, length: number, thickness: number): Part
	local offset = arm.CFrame * CFrame.new(0, 0, ViewModelConfig.Arm.Length / 2 - distance)
	local size = Vector3.new(thickness, thickness, length)

	-- Com o nome do braço, para a bomba movê-los juntos
	return createPart(arm.Name, size, offset, arm.Parent :: Instance)
end

-- O uniforme VIP só aparece com a camisa VIP cadastrada
local function hasVipShirt(character: Model): boolean
	return character:GetAttribute(VipConfig.CharacterAttribute) == true
		and UniformConfig.VipShirtTemplateId ~= ""
end

local function createSleeve(arm: BasePart, isVip: boolean)
	-- Sem a camisa do jogo, o personagem não tem manga
	if UniformConfig.ShirtTemplateId == "" then
		return
	end

	local sleeve = ViewModelConfig.Sleeve
	local length = ViewModelConfig.Arm.Length - sleeve.HandLength
	local part = createCuff(arm, sleeve.HandLength + length / 2, length, sleeve.Thickness)
	part.Color = if isVip then UniformConfig.VipSleeveColor else UniformConfig.SleeveColor

	if isVip then
		local distance = sleeve.HandLength + sleeve.CuffLength / 2
		local cuff = createCuff(arm, distance, sleeve.CuffLength, sleeve.CuffThickness)
		cuff.Color = UniformConfig.VipCuffColor
	end
end

local function createArmBand(arm: BasePart)
	local team = Players.LocalPlayer.Team
	if not team then
		return
	end

	local sleeve = ViewModelConfig.Sleeve
	local part = createCuff(arm, sleeve.BandDistance, sleeve.BandLength, sleeve.BandThickness)
	part.Color = team.TeamColor.Color
end

local function createArm(
	spec: ViewModelConfig.ArmSpec,
	source: BasePart,
	parent: Model,
	isVip: boolean
): Arm
	local arm = ViewModelConfig.Arm
	local size = Vector3.new(arm.Thickness, arm.Thickness, arm.Length)
	-- Começa na mão e se estende na direção do cotovelo
	local offset = CFrame.lookAt(spec.Hand, spec.Elbow) * CFrame.new(0, 0, -arm.Length / 2)
	local part = createPart(spec.Limb, size, offset, parent)
	part.Color = source.Color
	createSleeve(part, isVip)
	createArmBand(part)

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
			table.insert(arms, createArm(spec, source, model, hasVipShirt(character)))
		end
	end
	model.WorldPivot = CFrame.identity

	return model, arms
end

return table.freeze(ViewModelBuilder)
