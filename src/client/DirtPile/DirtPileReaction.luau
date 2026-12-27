--!strict
-- Balanço da pilha a cada golpe, só na tela de quem bate.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtPileConfig = require(ReplicatedStorage.Shared.DirtPileConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local settings = DirtPileConfig.HitSpring

type Piece = {
	part: BasePart,
	size: Vector3,
	offset: CFrame, -- em relação à base da pilha
}

local activeSprings: { [Model]: SpringModule.Spring<number> } = {}

local function capturePieces(pile: Model, base: CFrame): { Piece }
	local pieces: { Piece } = {}
	for _, child in pile:GetChildren() do
		if child:IsA("BasePart") then
			table.insert(pieces, {
				part = child,
				size = child.Size,
				offset = base:ToObjectSpace(child.CFrame),
			})
		end
	end

	return pieces
end

-- Encolhe em direção à base, para a pilha não sair do chão
local function applyScale(pieces: { Piece }, base: CFrame, scale: number)
	for _, piece in pieces do
		piece.part.Size = piece.size * scale
		piece.part.CFrame = base * CFrame.new(piece.offset.Position * scale) * piece.offset.Rotation
	end
end

local function createSpring(pile: Model): SpringModule.Spring<number>?
	local base = pile:GetAttribute(DirtPileConfig.BaseAttribute)
	if typeof(base) ~= "CFrame" then
		return nil
	end

	-- Capturadas com a mola parada: são as medidas originais
	local pieces = capturePieces(pile, base)
	local spring = SpringModule.new(0, {
		Frequency = settings.Frequency,
		DampingRatio = settings.DampingRatio,
	})
	spring:Bind(function(value)
		local scale = math.clamp(1 - value * settings.Shrink, settings.MinScale, settings.MaxScale)
		applyScale(pieces, base, scale)

		if spring:IsAtRest() then
			activeSprings[pile] = nil
			spring:Destroy()
		end
	end)
	activeSprings[pile] = spring

	return spring
end

local DirtPileReaction = {}

function DirtPileReaction.play(pile: Model)
	local spring = activeSprings[pile] or createSpring(pile)
	if spring then
		spring:Impulse(settings.Impulse)
	end
end

return table.freeze(DirtPileReaction)
