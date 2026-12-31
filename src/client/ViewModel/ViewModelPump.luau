--!strict
-- Peças que recuam e voltam depois de cada tiro: a bomba da escopeta, junto com o braço que a
-- segura, e o ferrolho das pistolas. Só na 1ª pessoa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ViewModelParts = require(script.Parent.ViewModelParts)

type State = {
	_pump: ViewModelConfig.Pump,
	_model: Model,
	_moving: { ViewModelParts.Moving },
	_elapsed: number, -- segundos desde o último tiro
}

local ViewModelPump = {}
ViewModelPump.__index = ViewModelPump

export type ViewModelPump = typeof(setmetatable({} :: State, ViewModelPump))

-- O modelo precisa estar recém-montado, com o pivô na origem. nil se o item não tiver peça que recua
function ViewModelPump.new(item: ViewModelConfig.Item, model: Model): ViewModelPump?
	local pump = item.Pump
	if not pump then
		return nil
	end

	return setmetatable({
		_pump = pump,
		_model = model,
		_moving = ViewModelParts.collect(model, pump.PartNames),
		_elapsed = math.huge,
	}, ViewModelPump)
end

function ViewModelPump.cycle(self: ViewModelPump)
	self._elapsed = 0
end

-- Chamado depois de o item ser posicionado
function ViewModelPump.update(self: ViewModelPump, deltaTime: number)
	self._elapsed += deltaTime
	local pump = self._pump
	local progress = math.clamp((self._elapsed - pump.Delay) / pump.Duration, 0, 1)
	local slide = CFrame.new(0, 0, math.sin(progress * math.pi) * pump.Travel)

	ViewModelParts.move(self._moving, self._model:GetPivot(), slide)
end

return ViewModelPump
