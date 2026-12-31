--!strict
-- Peças que recuam e voltam depois de cada tiro: a bomba da escopeta, junto com o braço que a
-- segura, e o ferrolho das pistolas. Só na 1ª pessoa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

-- base é a posição de repouso, a partir do pivô do item
type Moving = { part: BasePart, base: CFrame }

type State = {
	_pump: ViewModelConfig.Pump,
	_model: Model,
	_moving: { Moving },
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

	local moving: { Moving } = {}
	-- A manga e a faixa têm o nome do braço, e se movem com ele
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and table.find(pump.PartNames, part.Name) then
			table.insert(moving, { part = part, base = part.CFrame })
		end
	end

	return setmetatable({
		_pump = pump,
		_model = model,
		_moving = moving,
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
	local pivot = self._model:GetPivot()

	for _, moving in self._moving do
		moving.part.CFrame = pivot * slide * moving.base
	end
end

return ViewModelPump
