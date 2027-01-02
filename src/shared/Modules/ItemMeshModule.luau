--!strict
-- Malhas low poly dos itens (ver docs/refs/3d/modelos-low-poly.md). As MeshParts ficam no place,
-- em ReplicatedStorage.Models.Items.<Item>.<Peça>, publicadas por tools/models. Este módulo é o
-- único lugar que transforma uma peça do ViewModelConfig (PartSpec) em instância: a malha clonada
-- ou, se a peça não é de malha ou a malha não está no place, um bloco.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HolographicSightModule = require(script.Parent.HolographicSightModule)
local ItemMeshConfig = require(ReplicatedStorage.Shared.ItemMeshConfig)

type PartSpec = HolographicSightModule.PartSpec

export type SpecOptions = {
	Name: string?, -- sem ele, o nome da peça da malha
	Origin: CFrame?, -- onde fica a origem do item; sem ele, a empunhadura
	Scale: number?, -- tamanho em relação à malha; sem ele, 1
}

local MODELS_FOLDER = "Models"
local ITEMS_FOLDER = "Items"
-- A cor vem dos vértices da malha, e a da MeshPart a multiplica
local MESH_COLOR = Color3.new(1, 1, 1)
-- Ponto de pega: pequeno o bastante para ficar escondido dentro da malha. Não pode ser
-- transparente, porque a transparência do Handle é o sinal de item sumido da mão (HeldItemModule)
local GRIP_SIZE = Vector3.one * 0.02
local GRIP_COLOR = Color3.fromRGB(39, 48, 47)

local warnedKeys: { [string]: boolean } = {}

local ItemMeshModule = {}

local function findTemplate(key: string): MeshPart?
	local names = string.split(key, "/")
	local models = ReplicatedStorage:FindFirstChild(MODELS_FOLDER)
	local items = if models then models:FindFirstChild(ITEMS_FOLDER) else nil
	local item = if items then items:FindFirstChild(names[1]) else nil
	local piece = if item and names[2] then item:FindFirstChild(names[2]) else nil
	if piece and piece:IsA("MeshPart") then
		return piece
	end

	if not warnedKeys[key] then
		warnedKeys[key] = true
		warn(
			`ItemMeshModule: malha "{key}" fora de ReplicatedStorage.{MODELS_FOLDER}.{ITEMS_FOLDER}`
		)
	end

	return nil
end

-- Peça de malha, com o tamanho e a posição que a malha tem no item
function ItemMeshModule.spec(key: string, options: SpecOptions?): PartSpec
	local piece = ItemMeshConfig[key]
	assert(piece, `malha "{key}" fora do ItemMeshConfig`)

	local scale = if options and options.Scale then options.Scale else 1
	local origin = if options and options.Origin then options.Origin else CFrame.identity
	local name = if options and options.Name then options.Name else string.split(key, "/")[2]

	return {
		Name = name,
		Size = piece.Size * scale,
		Offset = origin * CFrame.new(piece.Center * scale),
		Color = piece.Color,
		Mesh = key,
	}
end

-- Ponto de pega: marca onde a mão segura o item (o Handle da Tool), escondido dentro da malha
function ItemMeshModule.grip(name: string, offset: CFrame): PartSpec
	return { Name = name, Size = GRIP_SIZE, Offset = offset, Color = GRIP_COLOR }
end

-- A instância da peça, solta: sem colisão, sombra nem raios, e sem peso. Quem a usa a posiciona
function ItemMeshModule.create(spec: PartSpec): BasePart
	local template = if spec.Mesh then findTemplate(spec.Mesh) else nil
	local part: BasePart
	if template then
		part = template:Clone()
		part.Color = MESH_COLOR
	else
		local block = Instance.new("Part")
		block.Shape = spec.Shape or Enum.PartType.Block
		block.Color = spec.Color
		part = block
	end

	part.Name = spec.Name
	part.Size = spec.Size
	part.Material = spec.Material or Enum.Material.SmoothPlastic
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CastShadow = false

	return part
end

return table.freeze(ItemMeshModule)
