--!strict
-- Como cada alvo reage ao golpe. O bloco de terra quica para baixo e a construção recua, sem mudar
-- de tamanho, porque isso faria a textura deslizar. Quem se move é uma cópia só visual, para não
-- mexer na colisão de quem está em cima.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)

local blockSpring = BlockConfig.HitSpring
local constructionSpring = ConstructionConfig.HitSpring

export type Spring = {
	Frequency: number,
	DampingRatio: number,
	Impulse: number,
	Distance: number, -- deslocamento com a mola em 1, em studs
}

export type BlockShape = {
	spring: Spring,
	render: (impact: number) -> (),
	reset: () -> (),
	destroy: () -> (),
}

type Piece = { part: BasePart, source: BasePart, offset: CFrame }

local function setHidden(main: BasePart, isHidden: boolean)
	local modifier = if isHidden then 1 else 0
	main.LocalTransparencyModifier = modifier
	for _, detail in main:GetDescendants() do
		if detail:IsA("BasePart") then
			detail.LocalTransparencyModifier = modifier
		end
	end
end

-- Sem as tags e sem colisão nem raios, para nada no jogo tratar a cópia como bloco ou construção
local function createCopy(main: BasePart): (BasePart, { Piece })
	local copy = main:Clone()
	for _, tag in CollectionService:GetTags(copy) do
		copy:RemoveTag(tag)
	end

	local pieces: { Piece } = {}
	local function addPiece(part: BasePart, source: BasePart)
		part.CanCollide = false
		part.CanQuery = false
		table.insert(pieces, {
			part = part,
			source = source,
			offset = copy.CFrame:ToObjectSpace(part.CFrame),
		})
	end

	addPiece(copy, main)
	-- O clone mantém a ordem dos descendentes
	local sources = main:GetDescendants()
	for index, detail in copy:GetDescendants() do
		if detail:IsA("BasePart") then
			addPiece(detail, sources[index] :: BasePart)
		end
	end

	return copy, pieces
end

-- O recuo é no eixo mais fino: a profundidade da parede e a normal da tábua da rampa
local function getPushAxis(size: Vector3): Vector3
	if size.Y < size.X and size.Y < size.Z then
		return Vector3.yAxis
	end

	return if size.Z < size.X then Vector3.zAxis else Vector3.xAxis
end

-- A cópia é criada no primeiro golpe e reaproveitada nos seguintes
local function createShape(main: BasePart, spring: Spring, pushAxis: Vector3): BlockShape
	local copy: BasePart? = nil
	local pieces: { Piece } = {}

	local function getCopy(): BasePart
		if copy then
			return copy
		end

		local newCopy, newPieces = createCopy(main)
		copy, pieces = newCopy, newPieces

		return newCopy
	end

	return {
		spring = spring,
		render = function(impact: number)
			local visual = getCopy()
			local pushed = main.CFrame * CFrame.new(-pushAxis * impact * spring.Distance)
			for _, piece in pieces do
				piece.part.CFrame = pushed * piece.offset
				-- O vermelho do dano é aplicado no original, depois de a cópia existir
				piece.part.Color = piece.source.Color
			end
			visual.Parent = workspace
			setHidden(main, true)
		end,
		reset = function()
			if copy then
				copy.Parent = nil
				setHidden(main, false)
			end
		end,
		destroy = function()
			if copy then
				copy:Destroy()
				copy = nil
				setHidden(main, false)
			end
		end,
	}
end

local BlockShape = {}

function BlockShape.new(block: BasePart): BlockShape
	if BlockHealthModule.isConstruction(block) then
		return createShape(block, constructionSpring, getPushAxis(block.Size))
	end

	return createShape(block, blockSpring, Vector3.yAxis)
end

return table.freeze(BlockShape)
