--!strict
-- Balanço da pilha de terra e da Caixa de Terra a cada golpe, só na tela de quem bate.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtPileConfig = require(ReplicatedStorage.Shared.DirtPileConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local settings = DirtPileConfig.HitSpring

type Piece = {
	part: BasePart,
	size: Vector3,
	offset: CFrame, -- em relação à base da pilha
}

-- De onde o modelo encolhe; nil se ele não dá para ser animado
export type FindBase = (model: Model) -> CFrame?

local activeSprings: { [Model]: SpringModule.Spring<number> } = {}

local function capturePieces(model: Model, base: CFrame): { Piece }
	local pieces: { Piece } = {}
	for _, child in model:GetChildren() do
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

local function createSpring(model: Model, findBase: FindBase): SpringModule.Spring<number>?
	local base = findBase(model)
	if not base then
		return nil
	end

	-- Capturadas com a mola parada: são as medidas originais
	local pieces = capturePieces(model, base)
	local spring = SpringModule.new(0, {
		Frequency = settings.Frequency,
		DampingRatio = settings.DampingRatio,
	})
	local function finish()
		activeSprings[model] = nil
		spring:Destroy()
	end
	spring:Bind(function(value)
		-- A caixa pode cair ou sair do mapa no meio do balanço: a posição passa a ser a do
		-- server, e só o tamanho precisa voltar. Só a posição é comparada: a rotação lida das
		-- peças varia por arredondamento a cada escrita
		local current = findBase(model)
		if not current or current.Position ~= base.Position then
			for _, piece in pieces do
				piece.part.Size = piece.size
			end
			finish()
			return
		end

		local scale = math.clamp(1 - value * settings.Shrink, settings.MinScale, settings.MaxScale)
		applyScale(pieces, base, scale)

		if spring:IsAtRest() then
			finish()
		end
	end)
	activeSprings[model] = spring

	return spring
end

local DirtPileReaction = {}

function DirtPileReaction.play(model: Model, findBase: FindBase)
	local spring = activeSprings[model] or createSpring(model, findBase)
	if spring then
		spring:Impulse(settings.Impulse)
	end
end

return table.freeze(DirtPileReaction)
