--!strict
-- Reação visual de um bloco ao golpe: encolhe e quica como desenho animado, e fica mais vermelho
-- quanto menos vida tem. Só muda a cópia do client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local settings = BlockConfig.HitSpring

type State = {
	_block: BasePart,
	_originalSize: Vector3,
	_originalColor: Color3,
	_spring: SpringModule.Spring<number>,
	_restoreThread: thread?,
}

local BlockReaction = {}
BlockReaction.__index = BlockReaction

export type BlockReaction = typeof(setmetatable({} :: State, BlockReaction))

local function render(self: BlockReaction, impact: number)
	-- A mola passa do alvo, então os limites são aplicados aqui
	local scale = math.clamp(1 - impact * settings.Shrink, settings.MinScale, settings.MaxScale)
	self._block.Size = self._originalSize * scale
end

local function cancelRestore(self: BlockReaction)
	local restoreThread = self._restoreThread
	if not restoreThread then
		return
	end

	task.cancel(restoreThread)
	self._restoreThread = nil
end

-- Criar antes de qualquer reação alterar o bloco: cor e tamanho atuais viram os originais
function BlockReaction.new(block: BasePart): BlockReaction
	local spring = SpringModule.new(0, {
		Frequency = settings.Frequency,
		DampingRatio = settings.DampingRatio,
	})
	local self = setmetatable({
		_block = block,
		_originalSize = block.Size,
		_originalColor = block.Color,
		_spring = spring,
		_restoreThread = nil :: thread?,
	}, BlockReaction)

	spring:Bind(function(impact)
		render(self, impact)
	end)

	return self
end

-- damageRatio vai de 0 (vida cheia) a 1 (quebrado)
function BlockReaction.setDamage(self: BlockReaction, damageRatio: number)
	local tint = math.clamp(damageRatio, 0, 1) * BlockConfig.MaxTint
	self._block.Color = self._originalColor:Lerp(BlockConfig.DamageColor, tint)
end

function BlockReaction.play(self: BlockReaction)
	cancelRestore(self)

	-- Zera posição e velocidade para golpes simultâneos não somarem força
	self._spring:SetPosition(0)
	self._spring:Impulse(settings.Impulse)

	self._restoreThread = task.delay(BlockConfig.HitDuration, function()
		self._restoreThread = nil
		self._spring:SetPosition(0)
		self._block.Size = self._originalSize
	end)
end

function BlockReaction.Destroy(self: BlockReaction)
	cancelRestore(self)
	self._spring:Destroy()
	self._block.Size = self._originalSize
	self._block.Color = self._originalColor
end

return BlockReaction
