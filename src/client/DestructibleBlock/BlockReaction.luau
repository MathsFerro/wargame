--!strict
-- Reação visual de um bloco ou construção ao golpe: o bloco de terra quica e a construção dá um
-- tranco. Os dois ficam mais vermelhos quanto menos vida têm, a construção bem menos. Só muda o que
-- o client vê.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local BlockShape = require(script.Parent.BlockShape)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

type State = {
	_shape: BlockShape.BlockShape,
	_originalColors: { [BasePart]: Color3 }, -- da peça principal e dos detalhes
	_maxTint: number,
	_spring: SpringModule.Spring<number>,
	_restoreThread: thread?,
}

local BlockReaction = {}
BlockReaction.__index = BlockReaction

export type BlockReaction = typeof(setmetatable({} :: State, BlockReaction))

local function cancelRestore(self: BlockReaction)
	local restoreThread = self._restoreThread
	if not restoreThread then
		return
	end

	task.cancel(restoreThread)
	self._restoreThread = nil
end

local function getColors(block: BasePart): { [BasePart]: Color3 }
	local colors = { [block] = block.Color }
	for _, detail in block:GetDescendants() do
		if detail:IsA("BasePart") then
			colors[detail] = detail.Color
		end
	end

	return colors
end

-- Criar antes de qualquer reação alterar o bloco: a cor atual vira a original
function BlockReaction.new(block: BasePart): BlockReaction
	local shape = BlockShape.new(block)
	local spring = SpringModule.new(0, {
		Frequency = shape.spring.Frequency,
		DampingRatio = shape.spring.DampingRatio,
	})
	local isConstruction = BlockHealthModule.isConstruction(block)
	local self = setmetatable({
		_shape = shape,
		_originalColors = getColors(block),
		_maxTint = if isConstruction then ConstructionConfig.MaxTint else BlockConfig.MaxTint,
		_spring = spring,
		_restoreThread = nil :: thread?,
	}, BlockReaction)

	spring:Bind(function(impact)
		shape.render(impact)
	end)

	return self
end

-- damageRatio vai de 0 (vida cheia) a 1 (quebrado)
function BlockReaction.setDamage(self: BlockReaction, damageRatio: number)
	local tint = math.clamp(damageRatio, 0, 1) * self._maxTint
	for part, color in self._originalColors do
		part.Color = color:Lerp(BlockConfig.DamageColor, tint)
	end
end

function BlockReaction.play(self: BlockReaction)
	cancelRestore(self)

	-- Zera posição e velocidade para golpes simultâneos não somarem força
	self._spring:SetPosition(0)
	self._spring:Impulse(self._shape.spring.Impulse)

	self._restoreThread = task.delay(BlockConfig.HitDuration, function()
		self._restoreThread = nil
		self._spring:SetPosition(0)
		self._shape.reset()
	end)
end

function BlockReaction.Destroy(self: BlockReaction)
	cancelRestore(self)
	self._spring:Destroy()
	self._shape.destroy()
	self:setDamage(0)
end

return BlockReaction
